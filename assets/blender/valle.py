"""Blender 5, run in background with --factory-startup -P assets/blender/valle.py"""
import bpy, math, random, json
from mathutils import Vector as V, Matrix
from math import sin, cos, pi, tau
from pathlib import Path
assert bpy.app.background and not bpy.data.filepath
bpy.ops.wm.read_factory_settings(use_empty=True)
root = Path(__file__).resolve().parent
out = root.parent/'exports'
scene=bpy.context.scene
rng=random.Random(148)
bpy.context.preferences.filepaths.save_version=0
# One UV strip per pigment. Root-to-tip gradients keep shade readable on mobile.
colors = "955637 c18448 fac779 744533 256957 33815c 518f49 70a740 91bd43 b3cf4b 97bf5a 6ba847 ff4538 ff7751 fff3be ffc42e 82899a a1a1ab bcb9b3 cc6c31 e9a741 627d49 37725d 355e58 e8a1aa f67a25 527241 447943 fff7e7 70493b cc955a c8cf68".split()
im=bpy.data.images.new("VallePaleta",128,256,alpha=False)
pixels=[]
for y in range(256):
    for x in range(128):
        v=bytes.fromhex(colors[(y//32)*4+x//32])
        k=.66+.48*(y%32)/31+.04*cos((x%32)*pi/16)
        pixels.extend([min(1,c*k/255) for c in v]+[1])
im.pixels[:]=pixels
im.filepath_raw=str(out/'VallePaleta.png')
im.file_format="PNG"
im.save()
im.pack()
mat=bpy.data.materials.new("BosqueMate")
mat.use_nodes=True
nodes=mat.node_tree.nodes
tex=nodes.new("ShaderNodeTexImage")
tex.image=im
tex.location=(-620,250)
shader=nodes.get('Principled BSDF')
shader.inputs["Roughness"].default_value=.87
mat.node_tree.links.new(tex.outputs["Color"],shader.inputs["Base Color"])
vs,uv,fs,flat=[],[],[],[]
catalog={}
def mesh(name,x,y):
    m=bpy.data.meshes.new(name)
    m.from_pydata([p*.28 for p in vs],[],fs)
    m.update()
    u=m.uv_layers.new()
    for face in m.polygons:
        face.use_smooth=not flat[face.index]
        for l in face.loop_indices:
            u.data[l].uv=uv[m.loops[l].vertex_index]
    m.materials.append(mat)
    o=bpy.data.objects.new(name,m)
    scene.collection.objects.link(o)
    o.location=(x*.28,y*.28,0)
    lo=V([min(p[i] for p in vs) for i in range(3)])
    hi=V([max(p[i] for p in vs) for i in range(3)])
    def axes(v): return [round(a,3) for a in (v.x,v.z,v.y)]
    catalog[name]=dict(tris=sum(len(f)-2 for f in fs),size=axes(hi-lo),center=axes((lo+hi)*.5))
    for arr in vs,uv,fs,flat: arr.clear()
    return o

def face(ids,hard=False):
    fs.append(ids)
    flat.append(hard)

# A closed surface from rings along a local axis. Alternate the hem to scallop foliage.
def rings(pos,profile,n,c,scale=(1,1,1),rot=None,phase=0,hem=0,bend=0,hard=False):
    start=len(vs)
    for j,(z,r) in enumerate(profile):
        for i in range(n):
            a=i*tau/n+phase
            h=hem if j in (0,1) and i%2 else 0
            rr=r*(1-.14*bool(h))
            p=V(((cos(a)*rr+bend*z*z)*scale[0],sin(a)*rr*scale[1],(z+h)*scale[2]))
            vs.append(V(pos)+(rot@p if rot is not None else p))
            t=(z-profile[0][0])/(profile[-1][0]-profile[0][0])
            uv.append(((c%4+.47+.21*cos(a))/4,(c//4+.19+.66*t)/8))
            if j:
                k=start+j*n
                q=(i+1)%n
                face([k-n+i,k-n+q,k+q,k+i],hard)
    face(list(reversed(range(start,start+n))),True)
    face(list(range(len(vs)-n,len(vs))),True)

def ball(p,s,c,n=7,rot=None,hard=False):
    rings(p,[(-1,.37),(-.39,.94),(.32,1),(.85,.64),(1,.25)] if n>6 else [(-1,.24),(-.38,.84),(.33,1),(1,.22)] if n==6 else [(-1,.45),(.05,1),(1,.36)],n,c,s,rot,hard=hard)

def rod(a,b,r,s,c,n=7):
    d=V(b)-V(a)
    rings(a,[(0,r),(d.length,s)],n,c,rot=d.to_track_quat('Z','Y').to_matrix())

def turn(a,t):
    return Matrix.Rotation(a,3,'Z')@Matrix.Rotation(t,3,'Y')

def leaves(p,r,count,c,tilt=.72):
    for i in range(count):
        a=tau*i/count
        ball(V(p)+V((.42*r*cos(a),.42*r*sin(a),.35*r)),(.24*r,.12*r,.62*r),c+i%2,5,turn(a,tilt))

def pine(x,y,h,w,c,near=False):
    if not near:
        rod((x,y,-2),(x,y,.63*h),w*.19,w*.07,3,6)
    for j,(z,r,d) in enumerate([(.24,1,.43),(.435,.81,.4),(.625,.61,.375)]):
        rings((x,y,h*z),[(0,.71),(.07,1),(.48,.57),(.88,.20),(1,.062)] if near else [(0,.94),(.12,1),(1,.04)],20 if near else 10,c+j,(w*r,w*r,d*h),phase=j*.52,hem=.062 if near else .093,bend=.07)

pine(0,0,22,5.5,4,True)
mesh("PinoCopa",-18,4)
for i in range(2):
    for j in range(4):
        x=(j-1.5)*14
        h=[31,39,29,34][j] if i==0 else [39,33,47,40][j]
        pine(x+i*4,-5+i*12,h,9+h*.055,4+i)
    for j in range(7):
        x=(j-3)*9
        ball((x,-9+i*12,2),(6,5,5+rng.random()*3),[5,6,7,11][j%4],5)
mesh("Pinar",0,42)

def tree(shade=False):
    rings((0,0,0),[(0,1.65),(.85,1.33),(3,.98),(6,1.09),(10,.56)],9,0,bend=.006)
    for i in range(5):
        a=i*tau/5
        rod((.22,0,4+i*.4),(3.6*cos(a),3.6*sin(a),9+i*.26),.72,.36,0)
        rod((.12,0,1.25),(2.1*cos(a),2.1*sin(a),.13),.68,.19,0,5)
    if shade:
        for i in range(6):
            a=i*tau/6
            ball((cos(a)*3,sin(a)*3,11+sin(a*2)),(3.8,3.8,4.2),[5,6,7,6,7,5][i],8)
        ball((0,0,14.2),(4.6,4.6,4.1),7,9)
        for i in range(8):
            a=i*tau/8
            ball((cos(a)*3.9,sin(a)*3.9,15.4),(1.38,.66,1.95),7+i%2,6,turn(a,-.83)@Matrix.Rotation(pi/2,3,'Z'))
        return
    ball((0,0,12.9),(4.3,4.3,3.1),8,9)
    for j in range(6):
        a=j*tau/6
        ball((3.18*cos(a),3.18*sin(a),10.4+.51*sin(2*a)),(3,3,2.9),[7,6,7,8,7,6][j],8)
        for k in range(4):
            b=a+(k-1.5)*.27
            rr=5.84 if k in (1,2) else 5.33
            ball((rr*cos(b),rr*sin(b),11.38+.47*sin(2*a)+k%2*.53),(.97,.39,1.5),7+k%2,6,turn(b,-.66)@Matrix.Rotation(pi/2,3,'Z'))
    for i in range(10):
        a=i*tau/10
        ball((3.78*cos(a),3.78*sin(a),14.2),(.99,.35,1.55),8+i%2,6,turn(a,-.8)@Matrix.Rotation(pi/2,3,'Z'))
tree()
mesh('Manzano',-3,3)
tree(True)
mesh('Frondoso',-31,4)
rings((0,0,.82),[(-.78,.25),(-.6,.66),(-.1,.87),(.43,.88),(.75,.58),(.61,.15)],10,12)
rod((0,0,1.42),(.12,0,1.93),.082,.054,3,5)
ball((-.24,0,1.81),(.17,.08,.44),8,5,turn(0,-1.27))
mesh("Manzana",0,-6)
for i in range(6):
    a=i*tau/6
    ball((1.4*cos(a),1.4*sin(a),1.39), (1.33,1.37,1.34+.38*sin(2*a)),6+i%2)
ball((0,0,2.13),(1.8,1.8,1.72),7,8)
leaves((0,0,2.93),1.45,6,8,1.17)
mesh("Arbusto",10,4)
for i in range(8):
    a=i*tau/8
    for j in range(2):
        ball(((2.63-j*.21)*cos(a+j*.16),(2.63-j*.21)*sin(a+j*.16),2.02+.37*sin(2*a)+j*.41),(.32,)*3,12+j,5)
mesh("Bayas",8,-3)
def daisy(x,y,h,c,r):
    rod((x,y,.04),(x,y,h),.08,.054,6,5)
    leaves((x,y,.09),h*.57,5,7,1.16)
    rot=turn(x*.44,-.17)@Matrix.Rotation(.63,3,'X')
    for j in range(6):
        a=tau*j/6
        ball(V((x,y,h))+rot@V((cos(a)*r*.64,sin(a)*r*.64,0)),(.25*r,.14*r,.5*r),c,5,rot@turn(a,1.36)@Matrix.Rotation(pi/2,3,'Z'))
    ball(V((x,y,h))+rot@V((0,0,.12)),(.4*r,.39*r,.25*r),15,6,rot)
daisy(0,0,2.5,20,1)
mesh("Hierba",4,-4)
for x,y,h,c in [(-1,.1,1.72,14),(.3,.74,2.3,28),(.6,-.7,1.28,15)]:
    daisy(x,y,h,c,.77)
mesh("Flores",13,-3)
for i in range(3):
    leaves((i-1,i%2-.5,0),2.8-i*.29,6,6+i)
mesh('Maleza',17,-3)
for i in range(12):
    a=i*tau/12
    ball((cos(a)*1.59,sin(a)*1.25,.27+i%3*.12),(.65,.14,1.22),[19,20,30,1][i%4],5,turn(a+.5,1.31)@Matrix.Rotation(pi/2,3,'Z'))
ball((0,0,.37),(1.64,1.45,.29),19,6)
mesh('Hojas',22,-3)
for i,(x,y,z,s) in enumerate([(-.5,0,1.13,1.84),(1.32,.83,.52,1.23),(1.13,-1,.29,.94)]):
    rings((x,y,z),[(-.68,.75),(-.26,1),(.64,.83),(1,.44)],7,16+i,(s,s*.85,s),phase=i,hard=True)
mesh("Rocas",18,4)
rod((-4,0,1.26),(4,0,1.26),1.29,1.19,0,10)
for sign in [-1,1]:
    for idx,(r,c) in enumerate([(1,2),(.73,1),(.61,2),(.29,1)]):
        rod((sign*(4+idx*.02),0,1.26),(sign*(4.02+idx*.02),0,1.26),r,r,c,10)
rod((1,0,1.74),(1.96,.06,3.27),.51,.34,0)
for i in range(5):
    ball((-2.8+i*1.14,.04+sin(i)*.3,2.4),(1.01,.77,.33),7+i%2,6)
mesh("Tronco",26,5)
for i in range(3):
    a=(i-1)*.63
    v=V((cos(a),sin(a),.03))
    p=V((0,i*.48-.45,.19+.27*i))
    rod(p-v*2.46,p+v*2.5,.19,.12,0,6)
    rod(p+v*.6,p+v*1.5+V((0,.83,.24)),.14,.06,1,5)
mesh("Ramas",27,-3)
rings((0,0,0),[(0,1.1),(5,.77),(9,.71),(12,1)],8,1,bend=.009)
for i in range(7):
    a=i*tau/7
    for j in range(4):
        r=1.21+j*1.42
        ball((1.3+cos(a)*r,sin(a)*r,13+j*.45-j*j*.34+i%2), (1.07,.23,1.93),6+i%3,6,turn(a,1.11+j*.34)@Matrix.Rotation(pi/2,3,'Z'))
mesh("Palmera",33,3)

bpy.context.view_layer.update()
bpy.ops.wm.save_as_mainfile(filepath=str(root/'Valle.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(out/'Valle.glb'), export_format='GLB',export_yup=True,export_cameras=False,export_lights=False)
(out/'Valle.json').write_text(json.dumps(catalog,indent=2)+'\n')
print(catalog)
