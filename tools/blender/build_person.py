"""Builds people headless and exports them (F15).

    blender --background --factory-startup --python tools/blender/build_person.py -- <name>...
"""

import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import bpy  # noqa: E402
import kit_common  # noqa: E402
import people  # noqa: E402

for person in sys.argv[sys.argv.index("--") + 1 :]:
    kit_common.reset_scene()
    people.build(person)
    count = {o.name: sum(len(p.vertices) - 2 for p in o.data.polygons) for o in bpy.data.objects if o.type == "MESH"}
    out = os.path.join(os.path.dirname(os.path.dirname(HERE)), people.OUT_DIR, person + ".glb")
    people.export(out)
    print("[person] %s: %s, %d triangles" % (person, count, sum(count.values())))
