"""Offline checks for the asset installer and the ten render inputs."""
import hashlib
import json
import re
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
import assets
import render
sys.path.pop(0)


class InstallerTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name).resolve() / "project"
        self.root.mkdir()
        self.archive = self.root.parent / "assets.zip"
        self.files = {"work/harbin/plates/01.png": b"picture", "work/harbin/effects.wav": b"sound"}
        self.info = self.make_zip(self.files)
        for guard in (patch.object(assets, "ROOT", self.root),
                      patch.dict(assets.MANIFEST["cities"], harbin=self.info),
                      patch.object(assets.subprocess, "run", side_effect=AssertionError("offline test")),
                      patch("builtins.print")):
            guard.start()
            self.addCleanup(guard.stop)

    def make_zip(self, files):
        with zipfile.ZipFile(self.archive, "w") as z:
            for name, data in files.items():
                z.writestr(name, data)
        raw = self.archive.read_bytes()
        return {"archive": self.archive.name, "bytes": len(raw),
                "sha256": hashlib.sha256(raw).hexdigest(),
                "files": {k: hashlib.sha256(v).hexdigest() for k, v in files.items()}}

    def test_offline_install_and_check(self):
        self.assertFalse(assets.install("harbin", check=True))
        self.assertTrue(assets.install("harbin", archive=self.archive))
        self.assertTrue(assets.install("harbin", check=True))
        for name, data in self.files.items():
            self.assertEqual((self.root / name).read_bytes(), data)

    def test_preserve_local_edit_and_stop_before_install(self):
        picture, sound = [self.root / name for name in self.files]
        picture.parent.mkdir(parents=True)
        picture.write_bytes(b"my edit")
        self.assertFalse(assets.install("harbin", archive=self.archive))
        self.assertEqual(picture.read_bytes(), b"my edit")
        self.assertFalse(sound.exists())

    def test_changed_archive_same_size(self):
        raw = self.archive.read_bytes()
        self.archive.write_bytes(b"X" + raw[1:])
        with self.assertRaises(ValueError):
            assets.unpack(self.archive, self.info, self.root)
        self.assertEqual(list(self.root.iterdir()), [])

    def test_bad_last_member_leaves_no_partial_install(self):
        self.info["files"]["work/harbin/effects.wav"] = "0" * 64
        with self.assertRaises(ValueError):
            assets.unpack(self.archive, self.info, self.root)
        self.assertEqual(list(self.root.iterdir()), [])

    def test_unlisted_member(self):
        info = self.make_zip(dict(self.files, extra=b"unexpected"))
        del info["files"]["extra"]
        with self.assertRaises(ValueError):
            assets.unpack(self.archive, info, self.root)
        self.assertEqual(list(self.root.iterdir()), [])

    def test_reject_unsafe_member_even_if_listed(self):
        outside = self.root.parent / "outside.png"
        for path in ("../outside.png", str(outside), "scripts/render.py"):
            with self.subTest(path=path):
                info = self.make_zip({path: b"unused"})
                with self.assertRaises(ValueError):
                    assets.unpack(self.archive, info, self.root)
                self.assertFalse(outside.exists())
                self.assertEqual(list(self.root.iterdir()), [])

    def test_destination_symlink_cannot_redirect_install(self):
        (self.root / "work").symlink_to(self.root.parent, target_is_directory=True)
        with self.assertRaises(ValueError):
            assets.install("harbin", archive=self.archive)
        self.assertFalse((self.root.parent / "harbin").exists())


class ManifestTests(unittest.TestCase):
    def test_every_city_has_code_plates_titles_and_foley(self):
        cities = assets.MANIFEST["cities"]
        self.assertEqual(len(cities), 10)
        self.assertEqual(cities.keys(), render.CITIES.keys())
        for slug, (_, code) in render.CITIES.items():
            with self.subTest(city=slug):
                info = cities[slug]
                self.assertEqual(info["archive"], f"assets-{slug}.zip")
                self.assertGreater(info["bytes"], 0)
                self.assertRegex(info["sha256"], r"^[0-9a-f]{64}$")
                paths = set(info["files"])
                base = f"work/{code}"
                folder = ROOT / base
                self.assertEqual({p for p in paths if p.endswith(".wav")}, {base + "/effects.wav"})
                for name, sha in info["files"].items():
                    self.assertRegex(sha, r"^[0-9a-f]{64}$")
                    assets.destination(ROOT, name)
                self.assertIn("0:00:20.00", (folder / "titles.ass").read_text(encoding="utf-8"))
                script = "reproduce.sh" if code.endswith("-real") else "render.sh"
                self.assertTrue((folder / script).is_file())
                if slug == "chongqing":
                    continue
                # Some editors store shot numbers in JSON, others in the shell timeline.
                plan = folder / "plan.json"
                if plan.exists():
                    plates = {f"{row[1]:02d}" for row in json.loads(plan.read_text())["shots"]}
                else:
                    plates = set(re.findall(r"^shot \d+ \d+ (\w+)", (folder / "render.sh").read_text(), re.M))
                self.assertTrue(plates)
                for plate in plates:
                    self.assertIn(f"{base}/plates/{plate}.png", paths)

    def test_special_shots_and_complete_animation_sequences(self):
        cities = assets.MANIFEST["cities"]
        for city, names in {
            "hangzhou": ["plates/lake"], "shanghai": ["clock/src", "finale/pudong"],
            "beijing": ["drums/tower", "drums/opera", "pigeons/roof"],
            "dunhuang": ["caravan/src", "ribbon/src"],
        }.items():
            for name in names:
                self.assertIn(f"work/{render.CITIES[city][1]}/{name}.png", cities[city]["files"])
        for number in (1, 2, 4, 8, 9, 11, 12, 13, 14, 15, 17, 18, 19, 24, 26, 27, 28, 30):
            self.assertIn(f"cities/chongqing/stills/{number:02d}.png", cities["chongqing"]["files"])
        for city, folder, start, stop in (
            ("chongqing", "cq-real/layers/swifts", 0, 42),
            ("chongqing", "cq-real/layers/mace", 309, 318),
            ("chongqing", "jiang20/cross/layers", 158, 224),
            ("shanghai", "sh-real/birds/out", 60, 91),
        ):
            for f in range(start, stop):
                self.assertIn(f"work/{folder}/{f:03d}.png", cities[city]["files"])
