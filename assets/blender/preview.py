"""Render a local lighting test from the original meshes, after valle.py."""
import bpy
from mathutils import Vector as V
from pathlib import Path
root = Path(__file__).resolve().parent
assert bpy.app.background
bpy.ops.wm.open_mainfile(filepath=str(root/'Valle.blend'))
scene=bpy.context.scene
for o in list(scene.objects):
    o.hide_render=True
def put(name,x,y,z=0,s=1,a=0):
    o=bpy.data.objects[name].copy()
    scene.collection.objects.link(o)
    o.hide_render=False
    o.location=V((x,y,z))*.28
    o.scale=(s,)*3
    o.rotation_euler.z=a
put("Manzano",-4,0)
for x,y,z in [(-8.27,-3.65,8.8),(-4.7,-5.52,8.52),(.72,-3.56,8.77)]:
    put('Manzana',x,y,z)
for x,y,s in [(6,5,.84),(13,7,.66),(-15,6,.79)]:
    put('PinoCopa',x,y,0,s)
    bpy.ops.mesh.primitive_cylinder_add(vertices=9,radius=.32*s,depth=2.52*s,location=V((x,y,4.5*s))*.28)
    wood=bpy.data.materials.new('Corteza')
    wood.node_tree.nodes.get('Principled BSDF').inputs['Base Color'].default_value=(.23,.097,.04,1)
    bpy.context.object.data.materials.append(wood)
put('Pinar',0,36,0,.68)
put('Frondoso',-10,15,0,.85)
put('Frondoso',14,16,0,1)
put('Pinar',-34,40,0,.86)
put('Arbusto',1.6,-.8)
put('Bayas',1.6,-.8)
put('Rocas',-10,-3.2)
put('Tronco',8,-4,0,.94,-.33)
put('Maleza',-14,-.2,0,.71)
put('Flores',-7,-5)
put('Flores',3,-6.8,0,.78,-.3)
put('Hierba',11,-7)
put('Hojas',-2,-6)
put('Ramas',-10,-9)
bpy.ops.mesh.primitive_plane_add(size=160)
grass=bpy.data.materials.new('Prado')
grass.node_tree.nodes.get('Principled BSDF').inputs['Base Color'].default_value=(.37,.56,.116,1)
bpy.context.object.data.materials.append(grass)
bpy.ops.object.light_add(type='SUN',location=(-6,-4,14))
sun=bpy.context.object
sun.rotation_euler=(.53,-.67,-.45)
sun.data.energy=3.3
sun.data.angle=.18
sun.data.color=(1,.85,.61)
bpy.ops.object.light_add(type='AREA',location=(4,-6,7))
fill=bpy.context.object
fill.rotation_euler=(-fill.location).to_track_quat('-Z','Y').to_euler()
fill.data.energy=630
fill.data.shape='DISK'
fill.data.size=8
scene.world=bpy.data.worlds.new('Luz')
scene.world.color=(1.14,1.38,1.65)
bpy.ops.object.camera_add(location=(5,-21,11))
cam=bpy.context.object
cam.rotation_euler=(V((0,0,1.94))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.lens=71
scene.camera=cam
scene.render.engine='CYCLES'
scene.cycles.samples=5
scene.cycles.use_denoising=True
scene.render.resolution_x=1280
scene.render.resolution_y=800
scene.render.resolution_percentage=100
scene.render.filepath=str(root/'Prado.png')
scene.view_settings.view_transform='AgX'
scene.view_settings.look='AgX - Medium Low Contrast'
bpy.ops.render.render(write_still=True)
