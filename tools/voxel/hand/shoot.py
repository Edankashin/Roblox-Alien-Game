"""Blender side: render the named root from a direction to a PNG (orthographic, warm key, soft shadows).
shoot.shot("Bob", (-0.6, -1, 0.3), "/path/out.png", px=900)"""
import bpy, math
from mathutils import Vector


def _bounds(root):
    pts = []
    for o in root.children_recursive:
        if o.type == "MESH":
            pts += [o.matrix_world @ Vector(c) for c in o.bound_box]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    return lo, hi


def shot(name, direction, path, px=900, margin=1.08, persp=False):
    sc = bpy.context.scene
    root = bpy.data.objects[name]
    lo, hi = _bounds(root)
    c = (lo + hi) / 2
    size = (hi - lo).length
    cam = bpy.data.objects.get("ShootCam")
    if not cam:
        cam = bpy.data.objects.new("ShootCam", bpy.data.cameras.new("ShootCam")); sc.collection.objects.link(cam)
    d = Vector(direction).normalized()
    cam.location = c + d * size * 3
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    cam.data.type = "PERSP" if persp else "ORTHO"
    if persp:
        cam.data.lens = 85
        cam.location = c + d * size * 2.6
    else:
        cam.data.ortho_scale = size * margin
    cam.data.clip_end = size * 10
    sc.camera = cam
    sc.render.resolution_x = sc.render.resolution_y = px
    sc.render.film_transparent = True
    sc.render.filepath = path
    sc.render.image_settings.file_format = "PNG"
    try:
        sc.eevee.taa_render_samples = 32
        sc.eevee.use_gtao = True
    except Exception:
        pass
    bpy.ops.render.render(write_still=True)
    return path
