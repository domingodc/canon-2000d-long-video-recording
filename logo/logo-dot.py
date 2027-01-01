#!/usr/bin/env python3
"""Two pictures of the same size -> LOGO.BMP with a recording dot.
usage: logo-dot.py idle.png recording.png LOGO.BMP
Draw the dot white in the first picture and red in the second; the camera makes it blink."""
import sys
from PIL import Image
import logo
w, h, a = logo.convert(Image.open(sys.argv[1]))
w2, h2, b = logo.convert(Image.open(sys.argv[2]))
if (w, h) != (w2, h2):
    sys.exit('The two pictures must have the same size')
out = [[(254 if b[y][x] == 8 else 2) if a[y][x] != b[y][x] else a[y][x] for x in range(w)] for y in range(h)]
logo.PAL[254] = (255, 255, 255)
logo.save(w, h, out, sys.argv[3])
