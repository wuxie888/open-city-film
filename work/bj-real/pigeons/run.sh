#!/bin/bash
set -eu
cd "$(dirname "$0")"
mkdir -p out
clang++ -std=c++17 -O3 -ffast-math -framework CoreGraphics -framework CoreFoundation -framework ImageIO pigeons.cpp -o .render
./.render "$@"
