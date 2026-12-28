"""Saves the native scene that tools/alien3d/blender_build.py builds from a species spec, without changing that file.

  /opt/homebrew/bin/blender -b -P tools/alien3d/save_native_blend.py -- <species module> <out dir> <out.blend>

Runs blender_build.py in "mesh" mode (the spec's blocks joined into one mesh per animated group, no lights or cameras; it exits
when it is done), catches that exit, packs nothing (the spec uses flat material colours, no images) and saves the open scene.
"""
import bpy, sys, os, runpy

argv = sys.argv[sys.argv.index("--") + 1:]
module, out_dir, blend = argv[0], argv[1], os.path.abspath(argv[2])
here = os.path.dirname(os.path.abspath(__file__))
sys.argv = [sys.argv[0], "--", module, out_dir, "mesh"]
try:
    runpy.run_path(os.path.join(here, "blender_build.py"), run_name="__main__")
except SystemExit:
    pass
os.makedirs(os.path.dirname(blend), exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=blend)
print("NATIVE_BLEND", blend, [o.name for o in bpy.data.objects])
