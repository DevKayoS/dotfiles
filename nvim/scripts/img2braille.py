#!/usr/bin/env python3
"""Converte uma imagem em art braille para o dashboard (lua/art/pieces/<nome>.lua).

  img2braille.py <imagem> <nome> [--crop x0,y0,x1,y1] [--cols 80] [--threshold 80] [--light]

--crop usa fracoes da imagem (0..1). Por padrao cada ponto aceso e um pixel
escuro (tinta); --light inverte, para imagens de fundo escuro.
"""
import argparse
from pathlib import Path

from PIL import Image, ImageOps

DOTS = [(0, 0, 0x01), (0, 1, 0x02), (0, 2, 0x04), (1, 0, 0x08),
        (1, 1, 0x10), (1, 2, 0x20), (0, 3, 0x40), (1, 3, 0x80)]
PIECES = Path(__file__).resolve().parent.parent / "lua" / "art" / "pieces"


def load(path, crop):
    img = Image.open(path).convert("L")
    if crop:
        x0, y0, x1, y1 = (float(v) for v in crop.split(","))
        w, h = img.size
        img = img.crop((int(x0 * w), int(y0 * h), int(x1 * w), int(y1 * h)))
    return ImageOps.autocontrast(img, cutoff=1)


def to_braille(img, cols, threshold, light):
    width = cols * 2
    height = int(img.height * width / img.width) // 4 * 4
    px = img.resize((width, height), Image.LANCZOS).load()

    def lit(x, y):
        return px[x, y] > threshold if light else px[x, y] < threshold

    lines = []
    for y in range(0, height, 4):
        row = ""
        for x in range(0, width, 2):
            code = sum(bit for dx, dy, bit in DOTS if lit(x + dx, y + dy))
            row += chr(0x2800 + code) if code else " "
        lines.append(row.rstrip())
    while lines and not lines[0]:
        lines.pop(0)
    while lines and not lines[-1]:
        lines.pop()
    return lines


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("image")
    parser.add_argument("name")
    parser.add_argument("--crop")
    parser.add_argument("--cols", type=int, default=80)
    parser.add_argument("--threshold", type=int, default=80)
    parser.add_argument("--light", action="store_true")
    args = parser.parse_args()

    lines = to_braille(load(args.image, args.crop), args.cols, args.threshold, args.light)
    body = "\n".join(f'  "{line}",' for line in lines)
    target = PIECES / f"{args.name}.lua"
    target.write_text(f"-- Gerado por scripts/img2braille.py\nreturn {{\n{body}\n}}\n")
    print(f"{target} ({len(lines)} linhas)")


if __name__ == "__main__":
    main()
