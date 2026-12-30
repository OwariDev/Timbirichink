#!/usr/bin/env python3
"""Icono de Timbiriche: papel cuadriculado, puntos con anillo,
lineas solida/doble y cuadros con trama de puntos y cruzada.
Genera app/icon.png (96) y publish/icon-512.png (512)."""
import pathlib
from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent

def draw(size):
    img = Image.new("L", (size, size), 255)
    d = ImageDraw.Draw(img)
    s = size / 96.0
    def X(v): return v * s
    # fondo papel: trama de puntos fina
    for y in range(0, size, max(2, int(6 * s))):
        for x in range(0, size, max(2, int(6 * s))):
            if (x // max(2, int(6 * s)) + y // max(2, int(6 * s))) % 2 == 0:
                d.point((x, y), fill=0)
    # hoja con sombra cruzada
    d.rectangle([X(14), X(14), X(88), X(88)], fill=255)
    for i in range(int(X(14)), int(X(90)), max(2, int(4 * s))):
        d.line([i, X(84), i, X(90)], fill=0, width=max(1, int(s)))
        d.line([X(84), i, X(90), i], fill=0, width=max(1, int(s)))
    d.rectangle([X(10), X(10), X(84), X(84)], fill=255,
                outline=0, width=max(2, int(2.5 * s)))
    # cuadros capturados: puntos (J1) y cruzada (J2)
    for y in range(int(X(20)), int(X(42)), max(2, int(4 * s))):
        for x in range(int(X(20)), int(X(42)), max(2, int(4 * s))):
            d.ellipse([x, y, x + 2 * s, y + 2 * s], fill=0)
    for i in range(int(X(44)), int(X(66)), max(2, int(5 * s))):
        d.line([i, X(44), i, X(66)], fill=0, width=max(1, int(s)))
        d.line([X(44), i, X(66), i], fill=0, width=max(1, int(s)))
    # lineas: solida gruesa arriba, doble a la derecha
    d.line([X(18), X(18), X(42), X(18)], fill=0, width=max(3, int(5 * s)))
    d.line([X(66), X(42), X(66), X(66)], fill=0, width=max(2, int(2.5 * s)))
    d.line([X(72), X(42), X(72), X(66)], fill=0, width=max(2, int(2.5 * s)))
    d.line([X(18), X(42), X(42), X(42)], fill=0, width=max(3, int(5 * s)))
    d.line([X(18), X(18), X(18), X(42)], fill=0, width=max(3, int(5 * s)))
    # puntos con anillo 3x3
    for r in range(3):
        for c in range(3):
            cx, cy = X(18 + c * 24), X(18 + r * 24)
            d.ellipse([cx - X(5), cy - X(5), cx + X(5), cy + X(5)],
                      fill=255, outline=0, width=max(2, int(2.5 * s)))
            d.ellipse([cx - X(1.5), cy - X(1.5), cx + X(1.5), cy + X(1.5)],
                      fill=0)
    return img.convert("1")

if __name__ == "__main__":
    draw(96).save(ROOT / "app" / "icon.png")
    draw(512).save(ROOT / "publish" / "icon-512.png")
    print("iconos generados")
