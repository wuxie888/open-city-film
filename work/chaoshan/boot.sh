#!/bin/bash
set -e 
clang++ -std=c++17 -fobjc-arc -O3 -framework Foundation -framework CoreGraphics -framework ImageIO -framework Metal run.mm -o run
