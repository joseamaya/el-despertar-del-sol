"""Builds one kit piece headless and exports it (F12 task 2).

    blender --background --factory-startup --python tools/blender/build_piece.py -- \
        <piece> [<out.glb>]

<piece> is a module in tools/blender/pieces/ with a `build()` function. The default
output is assets/environment/kit/<piece>.glb. Prints the triangle count.
"""

import importlib
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import kit_common  # noqa: E402


def main() -> None:
    args = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    if not args:
        raise SystemExit("usage: build_piece.py -- <piece> [<out.glb>]")
    piece = args[0]
    root = os.path.dirname(os.path.dirname(HERE))
    out = args[1] if len(args) > 1 else os.path.join(root, "assets", "environment", "kit", piece + ".glb")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    kit_common.reset_scene()
    importlib.import_module("pieces." + piece).build()
    print(f"[kit] {piece}: {kit_common.triangle_count()} triangles -> {out}")
    kit_common.export_glb(out)


main()
