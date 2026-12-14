"""Re-bake existing UV layouts at 2K. Run in Blender from the project root."""
import sys
from pathlib import Path
import bpy

root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(root / "tools"))
import texture_model

out = root / "build" / "unprinted2k"
out.mkdir(parents=True, exist_ok=True)
texture_model.SIZE = 2048
for name in ("SoldierArms", "M57", "SoldierBody", "Longscope", "EnergyPistol"):
    source = next((root / "assets").glob(f"*/textured/{name}_textured.blend"))
    bpy.ops.wm.open_mainfile(filepath=str(source), load_ui=False)
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH" and o.data.uv_layers
              and o.material_slots and all(s.material and s.material.node_tree and
              s.material.node_tree.nodes.get("BakeTarget") for s in o.material_slots)]
    assert meshes, name
    # Saved equipment shaders can contain lettering in all three finish channels.
    # Recreate the procedural material on the existing UVs without print layers.
    if not name.startswith("Soldier"):
        texture_model.DECALS = None
        for index, obj in enumerate(meshes):
            look = texture_model.look_for(obj.name, "gun")
            assert look, obj.name
            material, _ = texture_model.build_material("Plain_" + obj.name, look, index * 1.7)
            obj.data.materials.clear()
            obj.data.materials.append(material)
    print(name, len(meshes), flush=True)
    # Bake one UV atlas in a single pass. Preserve each mesh's procedural coordinates across the join.
    bpy.ops.object.select_all(action="DESELECT")
    for obj in meshes:
        obj.select_set(True)
        attr = obj.data.attributes.new("BakeLocal", "FLOAT_VECTOR", "POINT")
        for vertex in obj.data.vertices:
            attr.data[vertex.index].vector = vertex.co
        for slot in obj.material_slots:
            tree = slot.material.node_tree
            for node in list(tree.nodes):
                if node.type == "TEX_COORD":
                    local = tree.nodes.new("ShaderNodeAttribute")
                    local.attribute_name = "BakeLocal"
                    for link in list(node.outputs["Object"].links):
                        tree.links.new(local.outputs["Vector"], link.to_socket)
                if node.type == "AMBIENT_OCCLUSION":
                    node.samples = 4
    bpy.context.view_layer.objects.active = meshes[0]
    bpy.ops.object.join()
    maps = texture_model.bake([bpy.context.object], str(out), name, None, samples=2)
    for path in maps.values():
        assert tuple(bpy.data.images.load(path, check_existing=False).size) == (2048, 2048)
