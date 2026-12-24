import bpy
from pathlib import Path
from mathutils import Vector as V
from math import pi
assert bpy.app.background
root=Path(__file__).resolve().parent
bpy.ops.wm.open_mainfile(filepath=str(root/'Aldea.blend'))
scene=bpy.context.scene
for obj in list(scene.objects):obj.hide_render=True
def show(key,x,z,y=0,a=0,s=1):
 o=bpy.data.objects[key].copy()
 scene.collection.objects.link(o)
 o.hide_render=False
 o.location=V((x,-z,y))*.28
 o.rotation_euler.z=a
 o.scale=(s,)*3
show('Teja',0,0)
show('ToldoRed',0,-12,9)
show('Mercancia',0,-12)
show('Cristal',-29,0)
show('Macetas',-34,-12)
show('Bosque',29,0)
show('Tablas',36,-12)
show('Reloj',28,1,15)
show('Fuente',-11,-31)
show('Tractor_1',13,-28,0,.6)
show('FarolExterior_1',-29,-23)
show('FarolExterior_1',4,-23)
for x in [3,10,17,24,31]:
 for a in ['Hoja','Fruto']:show(a+['Fresa','Nabo','Tomate','Calabaza','Arandano'][int((x-3)/7)],x,-40)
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
bpy.ops.object.camera_add(location=(16,37,20))
cam=bpy.context.object
cam.rotation_euler=(V((0,4,2))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.lens=48
scene.camera=cam
scene.render.engine='CYCLES'
scene.cycles.samples=5
scene.cycles.use_denoising=True
scene.render.resolution_x=1280
scene.render.resolution_y=800
scene.render.resolution_percentage=100
scene.render.filepath=str(root/'Aldea.png')
scene.view_settings.view_transform='AgX'
scene.view_settings.look='AgX - Medium Low Contrast'
bpy.ops.render.render(write_still=True)
