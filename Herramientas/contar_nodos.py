#!/usr/bin/env python3
"""Cuenta los nodos activados de un tablero de Paragon en una captura o foto.

Uso:   python3 contar_nodos.py captura1.png captura2.jpg ...
Pide: pip install opencv-python numpy
Crea  <nombre>_marcado.jpg  con los nodos activados en verde y los apagados en rojo.
REVISA ese archivo: si hay círculos de más o de menos, el número no es fiable.
Ajustes:  --umbral 190 (sube si marca apagados como activos; baja si se deja activos)
"""
import argparse, os, sys
import cv2
import numpy as np


def detectar(im, gris, rmin, rmax):
    c = cv2.HoughCircles(gris, cv2.HOUGH_GRADIENT, dp=1.2, minDist=int(rmin * 1.4),
                         param1=100, param2=28, minRadius=rmin, maxRadius=rmax)
    return [] if c is None else [tuple(int(v) for v in p) for p in np.round(c[0])]


def circulos(im):
    gris = cv2.medianBlur(cv2.cvtColor(im, cv2.COLOR_BGR2GRAY), 5)
    ancho = im.shape[1]
    # 1.º paso: tamaño aproximado del nodo (un nodo mide cerca del 2,5 % del ancho de la imagen)
    previos = detectar(im, gris, int(ancho * 0.016), int(ancho * 0.032))
    if not previos:
        return []
    r0 = float(np.median([c[2] for c in previos]))
    # 2.º paso: solo círculos parecidos a ese tamaño
    cs = detectar(im, gris, int(r0 * 0.85), int(r0 * 1.15))
    # Se quitan los duplicados: dos círculos casi en el mismo sitio son el mismo nodo
    finales = []
    for x, y, r in cs:  # HoughCircles los devuelve de más a menos fiable
        if all(np.hypot(x - a, y - b) > 0.8 * r0 for a, b, _ in finales):
            finales.append((x, y, r))
    return finales


def clasifica(im_hsv, x, y, r):
    """Tipo de nodo por el color del fondo (entre el icono y el aro): normal, magico, raro o glifo."""
    H, W = im_hsv.shape[:2]
    y0, y1, x0, x1 = max(0, y - r), min(H, y + r + 1), max(0, x - r), min(W, x + r + 1)
    yy, xx = np.mgrid[y0:y1, x0:x1]
    sub = im_hsv[y0:y1, x0:x1].astype(int)
    d = np.hypot(xx - x, yy - y)
    anillo = (d > r * 0.55) & (d < r * 0.8)
    h, s, v = (np.median(sub[..., i][anillo]) for i in range(3))
    if s > 115 and (h < 13 or h > 165): return "glifo"
    if s > 85 and 100 < h < 130: return "magico"
    if s > 65 and 12 <= h <= 35: return "raro"
    return "normal"


def procesar(ruta, umbral):
    im = cv2.imread(ruta)
    if im is None:
        print(f"{ruta}: no se puede abrir"); return
    f = im.astype(float)
    hsv = cv2.cvtColor(im, cv2.COLOR_BGR2HSV)
    H, W = im.shape[:2]
    salida = im.copy()
    cuenta = {"normal": 0, "magico": 0, "raro": 0, "glifo": 0}
    total = activos = 0
    for x, y, r in circulos(im):
        y0, y1, x0, x1 = max(0, y - r - 6), min(H, y + r + 7), max(0, x - r - 6), min(W, x + r + 7)
        yy, xx = np.mgrid[y0:y1, x0:x1]
        d = np.hypot(xx - x, yy - y)
        aro = (d > r * 0.8) & (d < r * 1.12)
        rojo = f[y0:y1, x0:x1, 2][aro]
        if len(rojo) < 30:
            continue
        # Los nodos activados tienen el aro rojo muy brillante; los apagados, gris.
        brillo = np.sort(rojo)[-len(rojo) // 5:].mean()
        total += 1
        activo = brillo > umbral
        if activo:
            activos += 1
            cuenta[clasifica(hsv, x, y, r)] += 1
        cv2.circle(salida, (x, y), r, (0, 255, 0) if activo else (0, 0, 255), 3)
    base = os.path.splitext(ruta)[0]
    cv2.imwrite(base + "_marcado.jpg", salida)
    print(f"{os.path.basename(ruta)}: {activos} activados de {total} nodos vistos  "
          f"(normales {cuenta['normal']}, mágicos {cuenta['magico']}, raros {cuenta['raro']}, glifo {cuenta['glifo']})")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("imagenes", nargs="+")
    ap.add_argument("--umbral", type=float, default=190)
    a = ap.parse_args()
    for r in a.imagenes:
        procesar(r, a.umbral)
