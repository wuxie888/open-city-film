"use strict";
const cities = [
  ["chongqing","重庆","一呼过江","Chongqing","One Call Across the River",
    "朝天门的红桥拱起，索道从江面划过。沿着缆绳望过去，洪崖洞亮灯了。",
    "A red arch rises at Chaotianmen. Follow the cable car across the river to the lights of Hongyadong."],
  ["hangzhou","杭州","湖上初晴","Hangzhou","After Rain on West Lake",
    "一滴雨从伞沿滑进茶盏。扇子一开，纸上的小船就驶进了西湖。",
    "A raindrop slips from an umbrella into a teacup. A fan opens and a painted boat sails onto West Lake."],
  ["xian","西安","长安月出","Xi’an","Moonrise over Chang’an",
    "隔着一层薄纸，看皮影马跑过拱桥。桥背的弧线，后来成了城楼上的满月。",
    "Behind a paper screen, a shadow horse crosses a bridge. Its arch returns as a full moon above the city gate."],
  ["shanghai","上海","浦江圆舞曲","Shanghai","A Waltz on the Huangpu",
    "唱针落下，黑胶转了起来。钟面也跟着转，浦江两岸入了夜。",
    "A needle drops into a groove. The record spins, the clock turns and night falls on both banks of the Huangpu."],
  ["chaoshan","潮汕","潮声入席","Chaoshan","Tides at the Table",
    "南澳的浪拍在船舷上。循着英歌的鼓点走，桌上已经沏好了工夫茶。",
    "Waves drum against a boat off Nan’ao. Follow the beat of the Yingge dancers to a table set for gongfu tea."],
  ["chengdu","成都","留把竹椅","Chengdu","A Chair for You",
    "竹林里打个盹，巷子里吃碗面。慢慢走，茶馆还给你留着一把椅子。",
    "A nap in the bamboo, noodles in an alley. Take your time. There’s still a chair for you at the teahouse."],
  ["beijing","北京","鼓楼听京","Beijing","The Drum Tower Calls",
    "鸽子从屋脊掠过。更鼓响了三下，戏鼓又接了三下，一把折扇应声展开。",
    "Pigeons sweep over the rooftops. Three beats from the watch drum, three in reply from the stage. A fan snaps open."],
  ["shenzhen","深圳","潮起鹏城","Shenzhen","Rising Tide",
    "渔网的经纬接进华强北的电路。海面上的一点微光，一路亮到前海。",
    "The threads of a fishing net turn into circuits in Huaqiangbei. A glint on the water travels all the way to Qianhai."],
  ["dunhuang","敦煌","沙中一色","Dunhuang","A Grain of Colour",
    "顺着驼队走过沙脊，听见一声琵琶。石青落进水里，飞天的衣带就有了颜色。",
    "Beyond the dune, a pipa rings out. Azurite falls into water and paints the ribbons of a flying apsara."],
  ["harbin","哈尔滨","江心一盏灯","Harbin","A Lamp on the Songhua",
    "雪落在松花江上。琴弓走过四根弦，一点烛火留在了冰灯里。",
    "Snow settles on the Songhua. A bow crosses four strings and a candle burns inside a lantern of ice."]
];
const base = "https://github.com/wuxie888/open-city-film/releases/download/v1.0.0/";
const el = id => document.getElementById(id);
const video = el("film");
const selected = () => Math.max(0, cities.findIndex(c => c[0] === location.hash.slice(1)));
let active = -1, english = new URLSearchParams(location.search).get("lang") === "en";
const tr = (zh, en) => english ? en : zh;
const number = n => String(n + 1).padStart(2, "0");

function caption() {
  const [slug, cn, name, city, title, story, description] = cities[active];
  document.title = tr(cn + " · " + name + " | 十城一弧", city + " · " + title + " | Open City Film");
  el("number").textContent = number(active) + " / 10";
  el("place").textContent = tr(cn, city);
  el("title").textContent = tr(name, title);
  el("title").classList.toggle("long", name.length > 4);
  el("subtitle").textContent = tr(title, name);
  el("subtitle").lang = tr("en", "zh-CN");
  el("summary").textContent = tr(story, description);
  el("download").href = base + slug + ".mp4";
  el("materials").href = base + "assets-" + slug + ".zip";
  el("start").setAttribute("aria-label", tr("播放" + name, "Play " + title));
  video.setAttribute("aria-label", tr(name + "，合成拟音", title + ", synthesized sound effects"));
  Array.from(el("cities").children).forEach((item, i) => item.setAttribute("aria-current", i === active));
}

let bufferTimer;
function buffering(waiting) {
  clearTimeout(bufferTimer);
  el("buffer").hidden = !waiting;
  if (!waiting) return;
  el("buffer").textContent = tr("正在缓冲…", "Buffering…");
  bufferTimer = setTimeout(() => {
    el("buffer").textContent = tr("网络较慢，也可下载单片", "Slow connection. Download available below.");
  }, 8000);
}
function controls(on) {
  buffering(false);
  el("theatre").classList.toggle("on", on);
  video.controls = on;
}
function errorMessage() {
  controls(false);
  el("error").textContent = tr("预览加载失败。请重试或下载单片。", "Preview unavailable. Retry or download this film.");
  el("error").hidden = false;
}
async function play() {
  const id = active;
  el("error").hidden = true;
  if (video.error) video.load();
  controls(true);
  buffering(true);
  try {
    await video.play();
    if (id === active && !video.paused && video.readyState >= 3) buffering(false);
  } catch (e) {
    if (active !== id || e.name === "AbortError") return;
    if (e.name === "NotAllowedError") controls(false);
    else errorMessage();
  }
}
function select(i, autoplay = false) {
  if (active !== i) {
    active = i;
    video.pause();
    controls(false);
    el("error").hidden = true;
    const source = "films/" + cities[i][0] + ".mp4";
    if (video.getAttribute("src") !== source) {
      video.poster = "images/" + cities[i][0] + ".jpg";
      video.src = source;
    }
    caption();
  }
  if (autoplay) {
    history.replaceState(null, "", "#" + cities[i][0]);
    video.currentTime = 0;
    play();
  }
}

function menu() {
  document.documentElement.lang = tr("zh-CN", "en");
  el("lang").textContent = tr("EN", "中文");
  el("lang").lang = tr("en","zh-CN");
  el("listlabel").textContent = tr("十城放映", "All ten films");
  el("whole").textContent = tr("下载合辑", "Download all 3:20");
  el("mobilefilm").textContent = tr("下载合辑 ↓", "Download all ten films ↓");
  el("download").textContent = tr("下载单片 1080p", "Film · 1080p");
  el("materials").textContent = tr("创作素材 ZIP", "Assets · ZIP");
  el("continuous").querySelector("b").textContent = tr("连续播放", "Play next");
  el("credit").textContent = tr("生成原画 · 程序动画 · 合成拟音", "AI-generated artwork · Programmed animation · Synthesized foley") + "　/　Open City Film contributors";
  el("cities").replaceChildren();
  cities.forEach(([slug, cn, name, city, title], i) => {
    const tile = document.createElement("button");
    tile.type = "button";
    tile.className = "tile";
    tile.setAttribute("aria-label", tr("播放 " + cn + " " + name, "Play " + city + " · " + title));
    tile.innerHTML = '<figure><img loading="lazy" fetchpriority="low" alt="" src="images/' + slug + '-sm.jpg"><img alt="" class="cut" data-src="images/' + slug + '-cut.jpg"></figure>' +
      '<span class="info"><span class="index">' + number(i) + '</span><strong>' + tr(cn,city) + '</strong><em>' + name + '</em></span>';
    tile.addEventListener("pointerenter", e => {
      if (e.pointerType === "touch" || matchMedia("(prefers-reduced-motion: reduce)").matches) return;
      const cut = tile.querySelector(".cut");
      if (!cut.src) cut.src = cut.dataset.src;
    });
    tile.addEventListener("click", () => {
      select(i, true);
      const box = video.getBoundingClientRect();
      if (box.top < 0 || box.bottom > innerHeight) el("stage").scrollIntoView({block:"start"});
    });
    el("cities").appendChild(tile);
  });
}

el("start").addEventListener("click", play);
el("continuous").addEventListener("click", e => {
  const button = e.currentTarget;
  button.setAttribute("aria-pressed", button.getAttribute("aria-pressed") !== "true");
});
video.addEventListener("playing", () => controls(true));
video.addEventListener("waiting", () => { if (!video.paused) buffering(true); });
video.addEventListener("pause", () => buffering(false));
video.addEventListener("error", errorMessage);
video.addEventListener("ended", () => {
  if (el("continuous").getAttribute("aria-pressed") === "true" && active + 1 < cities.length) {
    select(active + 1, true);
  } else {
    controls(false);
    video.load();
  }
});
window.addEventListener("hashchange", () => select(selected()));
el("lang").addEventListener("click", () => {
  english = !english;
  history.replaceState(null, "", location.pathname + tr("", "?lang=en") + location.hash);
  menu();
  caption();
});
menu();
select(selected());
