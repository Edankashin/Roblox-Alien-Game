# Generated-mesh route (2026-12-03)

A free way to get an alien's shape from its concept sheet, found when the Blender add-on's trial key ran out of credit.

1. `hunyuan_shape.py IMAGE OUT.glb tencent/Hunyuan3D-2` asks the public Hunyuan3D-2 Space on Hugging Face for a shape from one picture (needs `gradio_client`; run it from a throwaway venv). It sends the picture to that service. Anonymous use has a small daily GPU quota (about one shape a day; a textured model needs more than the anonymous quota allows). The file arrives in the client's temp folder as `white_mesh.glb`.
2. `blender -b --python voxelize.py -- IN.glb SHELL.npz 60` turns the mesh into a shell of block cells, 60 cells tall.
3. `paint.py SHELL.npz CUT.png WORK Species` fills the shell, fits an orthographic camera to the cut-out hero picture, carves away cells outside its silhouette (this removes junk such as a slab from the sheet's panel edge), paints the cells the picture can see, mirrors onto the far flank, and writes `WORK/parts/body.json` for `tools/voxel/preview.py` and `assemble.py`.
4. `render_glb.py` renders any GLB from four sides for a look.

Use a clean cut-out as the input picture: the first run was given the hero crop with the sheet's panel edge in it and grew a slab beside the head.

## Cube rebuild from a generated model plus the reference picture (Zapfinch round 12, 2026-12-03)

`zap_round.sh` runs a full round; see `media/models-v2/Zapfinch/round12/README.md` for the order of `zap_*.py` scripts (export, sample, clean the base by colour, fit camera, flow-warp onto the reference, voxelise, carve and fill, paint cubes from the reference through the camera, Cycles render, three checks, GLB export with `zap_glb.py`).
