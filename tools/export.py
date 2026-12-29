"""Run in Blender's Text Editor with mesh objects selected."""
import bpy
from pathlib import Path

def export_selected(destination):
    objects = bpy.context.selected_objects
    if not objects or not any(obj.type == 'MESH' for obj in objects):
        raise ValueError("Select at least one mesh")
    path = Path(destination).resolve()
    if path.exists():
        raise FileExistsError(path)
    result = bpy.ops.export_scene.gltf(filepath=str(path), export_format='GLB',
        use_selection=True, export_apply=True, export_yup=True, export_animations=False)
    if 'FINISHED' not in result or not path.is_file():
        raise RuntimeError("GLB export failed")
    print("Saved", path)

if __name__ == '__main__':
    if not bpy.data.filepath:
        raise RuntimeError("Save the blend file first")
    export_selected(bpy.path.abspath("//Alumni.glb"))
