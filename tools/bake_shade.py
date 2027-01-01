"""Compute three spatial occlusion terms from the campus plan (Godot X and Z, metres)."""
import json
from pathlib import Path
import sys

import cv2
import numpy as np

# 1,200 by 800 metres. Keep the mapping in sync with surface.gdshader.
SCALE = 2.56
SIZE = (2048, 3072)
CENTER = np.array([SIZE[1] / 2, SIZE[0] / 2])
def pixel(points):
    return np.rint(np.array(points) * SCALE + CENTER).astype(np.int32)

def spread(field, radius):
    # Subsample before integrating distant obstructions. This is an area integral.
    shrink = max(1, int(radius * SCALE / 3.0))
    small = cv2.resize(field, (SIZE[1] // shrink, SIZE[0] // shrink), interpolation=cv2.INTER_AREA)
    blurred = cv2.GaussianBlur(small, (0, 0), sigmaX=radius * SCALE / shrink)
    return cv2.resize(blurred, (SIZE[1], SIZE[0]), interpolation=cv2.INTER_LINEAR)

def bake(source, target):
    blocks, foliage, posts = json.loads(Path(source).read_text(encoding="utf8"))
    walls = np.zeros(SIZE, np.float32)
    crown = np.zeros_like(walls)
    feet = np.zeros(SIZE, np.uint8)
    for height, ring in sorted(blocks):
        # At similar distances, the upper portion obscures progressively less of the sky.
        weight = min(1.0, (height / 24.0) ** 0.52)
        cv2.fillPoly(walls, [pixel(ring)], weight)
    for x, z, span, depth, yaw in posts:
        box = (tuple(pixel([x, z]).astype(float)), (span * SCALE, depth * SCALE), -np.degrees(yaw))
        cv2.fillConvexPoly(feet, np.rint(cv2.boxPoints(box)).astype(np.int32), 255)
    for x, z, radius, kind in sorted(foliage, key=lambda row: -row[3]):
        at = tuple(pixel([x, z]))
        cv2.circle(crown, at, round(radius * SCALE), (0.24 if kind == 4 else 1.0), -1)
        if kind == 4:
            cv2.circle(feet, at, max(1, round(radius * SCALE * 0.63)), 255, -1)
    canopy = 0.49*spread(crown, 1.42) + 0.35*spread(crown, 3.1) + 0.16*spread(crown, 7.0)
    contact = feet.astype(np.float32) / 255.0
    close = 0.59*spread(contact, 0.36) + 0.41*spread(contact, 1.1)
    density = 0.36*spread(walls, 3.1) + 0.39*spread(walls, 8.0) + 0.25*spread(walls, 17.0)
    # OpenCV encodes BGR. The three channels are linear data, not sRGB.
    packed = np.dstack((np.sqrt(close), density, canopy))
    result = np.clip(packed*255.0 + 0.5, 0, 255).astype(np.uint8)
    assert cv2.imwrite(str(target), result, [cv2.IMWRITE_PNG_COMPRESSION, 7])
    print("Wrote", target, result.shape, Path(target).stat().st_size)

if __name__ == "__main__":
    bake(*sys.argv[1:])
