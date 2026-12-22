"""The curacas' headdresses over the UAL1 mannequin (F13 task 8): a wound turban, a tall hat
with a silver plaque and a llautu with feathers. The three are a design interpretation
(HISTORICAL_REFERENCES.md, F9 task 5). Each is fitted over the skull and the hair, as the
Inca llautu (head.py); `tree` is head.body_tree. Blender axes: the face looks to -Y.
"""

import math

import bmesh
from mathutils import Matrix, Vector

import head

BASE_Z = head.HEAD_CENTRE.z + head.BAND_Z


def turban(bm, tree, cloth: int, fold: int, hair: float) -> None:
    """A long cloth wound three times, each turn tilted its own way, over a cloth crown, with
    its end tucked in at the front."""
    head.hair_cap(bm, tree, cloth, low=0.0, ears=head.BAND_Z - 0.01, hair=hair + 0.012)
    for z, tube, tilt, material in ((0.0, 0.021, -0.35, cloth), (0.03, 0.023, 0.1, fold), (0.058, 0.02, -0.2, cloth)):
        head.band(bm, tree, BASE_Z + z, tube, material, tilt=tilt, hair=hair)
    y = -(head.surface_distance(tree, Vector((0.0, 0.0, BASE_Z)), Vector((0.0, -1.0, 0.0)), 0.09) + hair + 0.032)
    _slab(bm, [(-0.045, 0.062), (0.0, 0.07), (0.05, -0.012), (0.012, -0.024)], y, 0.014, fold)


def tall_hat(bm, tree, cloth: int, band: int, plaque: int, hair: float) -> None:
    """A stiff, square-shouldered hat, flaring to the top, with a woven band at its foot and
    another at its rim, and a round silver plaque on the front. Low and open, so that it does
    not read as a top hat."""
    sides = 16
    rows = []
    # (height over the band, how far it opens over the skull's outline)
    for z, k in ((-0.004, 1.0), (0.03, 1.02), (0.031, 1.0), (0.118, 1.13), (0.119, 1.15), (0.148, 1.2), (0.148, 1.05), (0.125, 0.0)):
        row = []
        for i in range(sides):
            a = 2.0 * math.pi * i / sides
            out = Vector((math.cos(a), math.sin(a), 0.0))
            centre = Vector((0.0, head.HEAD_CENTRE.y, BASE_Z))
            r = head.surface_distance(tree, centre, out, 0.09) + hair + 0.006
            row.append(centre + out * (r * k) + Vector((0.0, 0.0, z)))
        rows.append([bm.verts.new(p) for p in row] if k > 0.0 else [bm.verts.new(sum(row, Vector()) / sides)])
    for r in range(len(rows) - 1):
        for i in range(sides):
            j = (i + 1) % sides
            if len(rows[r + 1]) == 1:
                f = bm.faces.new([rows[r][i], rows[r][j], rows[r + 1][0]])
            else:
                f = bm.faces.new([rows[r][i], rows[r][j], rows[r + 1][j], rows[r + 1][i]])
            f.material_index = band if r in (0, 4) else cloth
    front = rows[2][(sides * 3) // 4].co.lerp(rows[3][(sides * 3) // 4].co, 0.5)
    lean = Matrix.Rotation(math.radians(100.0), 4, "X")
    _cone(bm, Matrix.Translation(front + Vector((0.0, -0.004, 0.0))) @ lean, 0.038, 0.032, 0.012, 12, plaque)


def feathers(bm, tree, material: int, tip: int, hair: float) -> None:
    """Three feathers standing in the llautu over the brow, fanned out."""
    y = -(head.surface_distance(tree, Vector((0.0, 0.0, BASE_Z)), Vector((0.0, -1.0, 0.0)), 0.09) + hair + 0.004)
    for lean, length in ((-24.0, 0.17), (0.0, 0.21), (24.0, 0.17)):
        root = Vector((math.sin(math.radians(lean)) * 0.05, y, BASE_Z))
        turn = Matrix.Translation(root) @ Matrix.Rotation(math.radians(lean), 4, "Y") @ Matrix.Rotation(math.radians(-8.0), 4, "X")
        # A quill, a vane widest two thirds up and a tip of another colour.
        spine = [(0.0, 0.004), (0.3, 0.015), (0.68, 0.021), (0.86, 0.016), (1.0, 0.0)]
        for side in (-1.0, 1.0):
            rows = []
            for t, w in spine:
                z = t * length
                # The vane is folded a little along the quill, so it is not a flat card.
                pts = [Vector((-w, 0.0, z)), Vector((0.0, -0.006, z)), Vector((w, 0.0, z))]
                rows.append([bm.verts.new(turn @ (p + Vector((0.0, side * 0.0015, 0.0)))) for p in pts])
            for r in range(len(rows) - 1):
                for c in range(2):
                    quad = [rows[r][c], rows[r][c + 1], rows[r + 1][c + 1], rows[r + 1][c]]
                    f = bm.faces.new(quad if side < 0.0 else list(reversed(quad)))
                    f.material_index = tip if r >= 2 else material


def _slab(bm, outline: list, y: float, depth: float, material: int) -> None:
    """A flat piece of cloth, `outline` in (x, z over the band), standing off to the front."""
    before = set(bm.faces)
    front = [bm.verts.new((x, y, BASE_Z + z)) for x, z in outline]
    back = [bm.verts.new((x * 1.1, y + depth + 0.02, BASE_Z + z)) for x, z in outline]
    bm.faces.new(front)
    for i in range(len(outline)):
        j = (i + 1) % len(outline)
        bm.faces.new([front[i], front[j], back[j], back[i]])
    faces = [f for f in bm.faces if f not in before]
    middle = sum((v.co for v in front + back), Vector()) / (2 * len(outline))
    for f in faces:
        f.material_index = material
        f.normal_update()
        if f.normal.dot(f.calc_center_median() - middle) < 0.0:
            f.normal_flip()


def _cone(bm, matrix, r0: float, r1: float, depth: float, sides: int, material: int) -> None:
    before = set(bm.faces)
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=True, segments=sides, radius1=r0, radius2=r1, depth=depth, matrix=matrix)
    for f in set(bm.faces) - before:
        f.material_index = material
