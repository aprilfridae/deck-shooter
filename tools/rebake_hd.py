"""Re-bake existing UV layouts at 2K. Run in Blender from the project root."""
import sys
from pathlib import Path
import bpy

root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(root / "tools"))
import texture_model

out = root / "build" / "surfaces2k"
out.mkdir(parents=True, exist_ok=True)
texture_model.SIZE = 2048
for name in ("SoldierArms", "M57", "SoldierBody", "Longscope", "EnergyPistol"):
    source = next((root / "assets").glob(f"*/textured/{name}_textured.blend"))
    bpy.ops.wm.open_mainfile(filepath=str(source), load_ui=False)
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH" and o.data.uv_layers
              and o.material_slots and all(s.material and s.material.node_tree and
              s.material.node_tree.nodes.get("BakeTarget") for s in o.material_slots)]
    assert meshes, name
    print(name, len(meshes), flush=True)
    maps = texture_model.bake(meshes, str(out), name, None)
    for path in maps.values():
        assert tuple(bpy.data.images.load(path, check_existing=False).size) == (2048, 2048)
