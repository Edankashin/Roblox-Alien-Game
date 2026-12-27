"""python3 -I tools/alien3d/glb_report.py <file.glb> [out.json]: what a GLB really contains, read from the file itself (no Blender):
the spec module recorded in its scene extras, every mesh node with its triangle and vertex counts and bounds, the total, and the materials."""
import json, struct, sys


def report(path):
    with open(path, "rb") as fh:
        data = fh.read()
    magic, version, length = struct.unpack_from("<4sII", data, 0)
    assert magic == b"glTF" and length == len(data), "not a complete GLB"
    off, doc = 12, None
    while off < len(data):
        clen, ctype = struct.unpack_from("<II", data, off)
        if ctype == 0x4E4F534A:
            doc = json.loads(data[off + 8: off + 8 + clen])
        off += 8 + clen
    acc = doc["accessors"]
    meshes = []
    total_tris = 0
    for node in doc["nodes"]:
        if "mesh" not in node:
            continue
        mesh = doc["meshes"][node["mesh"]]
        tris = verts = 0
        lo, hi = [1e9] * 3, [-1e9] * 3
        for prim in mesh["primitives"]:
            tris += acc[prim["indices"]]["count"] // 3
            pos = acc[prim["attributes"]["POSITION"]]
            verts += pos["count"]
            lo = [min(a, b) for a, b in zip(lo, pos["min"])]
            hi = [max(a, b) for a, b in zip(hi, pos["max"])]
        total_tris += tris
        meshes.append(dict(node=node["name"], translation=[round(v, 3) for v in node.get("translation", [0, 0, 0])], triangles=tris, vertices=verts,
                           primitives=len(mesh["primitives"]), bounds_min=[round(v, 3) for v in lo], bounds_max=[round(v, 3) for v in hi]))
    extras = {}
    for scene in doc.get("scenes", []):
        extras.update(scene.get("extras", {}))
    return dict(file=path.split("/")[-1], generator=doc["asset"].get("generator"), scene_extras=extras, mesh_nodes=len(meshes), triangles_total=total_tris,
                materials=len(doc.get("materials", [])), meshes=meshes)


if __name__ == "__main__":
    r = report(sys.argv[1])
    text = json.dumps(r, indent=1)
    if len(sys.argv) > 2:
        open(sys.argv[2], "w").write(text + "\n")
    print(text)
