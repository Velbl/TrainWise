"""Joins the tour screenshots into a looping GIF.
Usage: python3 tool/gif/make_gif.py <frames dir> <out.gif>  (needs Pillow)"""
import sys
from PIL import Image

src, out = sys.argv[1:3]
frames = [Image.open(f"{src}/p{i}.png").convert("RGB") for i in range(5)]
pal = [f.quantize(colors=64, method=Image.Quantize.MEDIANCUT) for f in frames]
pal[0].save(out, save_all=True, append_images=pal[1:], loop=0, optimize=True,
            duration=[2600, 2600, 2600, 2600, 3200])
