"""Run lune run assets/blender/recipes first, then Blender 5 in background."""
import bpy, json, math, random
from math import sin, cos, tau, pi, radians
from mathutils import Vector as V, Matrix
from pathlib import Path
assert bpy.app.background and not bpy.data.filepath
bpy.ops.wm.read_factory_settings(use_empty=True)
root=Path(__file__).resolve().parent
out=root.parent/'exports'
recipes=json.loads((root.parent.parent/'build/recipes.json').read_text())
bpy.context.preferences.filepaths.save_version=0
rng=random.Random(42)
# Shared pigment strips, including warm bounce light at the base.
colors=dict(zip('Wood WoodLight WoodDark Cream Red Brick Stone StoneDark Metal Black Sage Leaf LeafDark Pink Yellow Glow Fire Glass Water Earth Soil Clay Blue White Fabric Coral Honey Ink Teal Pine Wine Peach Plum Sun Rust Sand Surf Tile Slate Copper Moss Gold Cocoa Cherry Denim Sea Lime Olive Violet Petal Rose Apricot Jade Bread Chalk Snow Aqua AquaLight Foam Shade Ocean Ivory Dusk Grape'.split(),
'aa6139 db9654 74402f ffe4b6 c34237 b86142 a8a0a0 706477 465368 30283d 83b461 65a943 307254 f08092 ffc345 ffe592 ff8832 84cdd1 47b9c6 b58351 603929 cc6039 4870a5 fff5d9 f4c891 e25848 ffba52 29354d 268f8a 2d635e 9b3644 f6af72 794460 ffc956 a7452d f7d68d 88e2d3 dc6544 4c607a b16a38 87ae50 e8a53d 53302e d33345 396e82 328caa a5cf4c 568a3c 8050a7 f6b4dc ed5883 ff9472 2e9f86 e19a4a f4d7ab fffbea 29bace 65e4da e0fff2 268997 2f86ab fff3c2 766994 6248a2'.split()))
pal=list(colors)
assert len(pal)==64
im=bpy.data.images.new("AldeaPaleta",256,256,alpha=False)
px=[]
for y in range(256):
 for x in range(256):
  tone=bytes.fromhex(colors[pal[8*(y//32)+x//32]])
  k=(y%32)/31
  px.extend([min(1,c/255*(.70+.44*k)+(.015 if i==2 else 0)) for i,c in enumerate(tone)]+[1])
im.pixels[:]=px
im.filepath_raw=str(out/'AldeaPaleta.png')
im.file_format='PNG'
im.save()
im.pack()
mat=bpy.data.materials.new('Pigmentos')
mat.use_nodes=True
tree=mat.node_tree
tex=tree.nodes.new('ShaderNodeTexImage')
tex.image=im
shader=tree.nodes.get('Principled BSDF')
shader.inputs['Roughness'].default_value=.9
tree.links.new(tex.outputs['Color'],shader.inputs['Base Color'])
vs,faces,uv,smooth=[],[],[],[]
catalog={}
def save(name,category='Scenery'):
 assert name not in catalog
 lo=V([min(p[i] for p in vs) for i in range(3)])
 hi=V([max(p[i] for p in vs) for i in range(3)])
 mid=(lo+hi)*.5
 m=bpy.data.meshes.new(name)
 m.from_pydata([(x*.28,-z*.28,y*.28) for x,y,z in vs],[],faces)
 m.update()
 assert not m.validate(),name
 u=m.uv_layers.new()
 for f in m.polygons:
  f.use_smooth=smooth[f.index]
  for k in f.loop_indices:u.data[k].uv=uv[m.loops[k].vertex_index]
 m.materials.append(mat)
 o=bpy.data.objects.new(name,m)
 bpy.context.scene.collection.objects.link(o)
 i=len(catalog)
 o.location=((i%10)*16,(i//10)*16,0)
 tris=sum(len(f)-2 for f in faces)
 assert tris<20000
 catalog[name]=dict(size=[round(x,4) for x in hi-lo],center=[round(x,4) for x in mid],tris=tris,folder=category)
 vs.clear();faces.clear();uv.clear();smooth.clear()
I=Matrix.Identity(3)
def rot(a,axis='Y'):return Matrix.Rotation(a,3,axis)
def vertex(p,c,t):
 n=pal.index(c)
 vs.append(V(p))
 uv.append(((n%8+.5)/8,(n//8+.14+.75*t)/8))
def face(indices,soft=False):
 faces.append(indices);smooth.append(soft)
# A section follows the XZ contour in clockwise order as seen from above.
def loft(p,c,sections,path,r=I,soft=False):
 start=len(vs);n=len(path)
 for j,(y,w,d) in enumerate(sections):
  for x,z in path:vertex(V(p)+r@V((x*w,y,z*d)),c,j/(len(sections)-1))
  if j:
   for i in range(n):
    a=start+(j-1)*n+i;b=start+(j-1)*n+(i+1)%n
    face([a,a+n,b+n,b],soft)
 face(list(range(start,start+n)))
 face(list(reversed(range(len(vs)-n,len(vs)))))
def box(p,size,c,b=0,r=I):
 w,h,d=[a/2 for a in size]; b=min(b,w*.58,h*.65,d*.58)
 if b:
  x,z=1-b/w,1-b/d
  contour=[(-x,-1),(x,-1),(1,-z),(1,z),(x,1),(-x,1),(-1,z),(-1,-z)]
  layers=[(-h,w-b*.55,d-b*.55),(-h+b*.6,w,d),(h-b*.6,w,d),(h,w-b*.55,d-b*.55)]
  if b<.18:layers=[(-h,w,d),(h,w,d)]
 else:
  contour=[(-1,-1),(1,-1),(1,1),(-1,1)]
  layers=[(-h,w,d),(h,w,d)]
 loft(p,c,layers,contour,r)
def roundpart(p,c,layers,n=10,r=I,soft=True):
 loft(p,c,layers,[(cos(tau*i/n),sin(tau*i/n)) for i in range(n)],r,soft)
def oval(p,s,c,n=7,r=I):
 w,h,d=s
 roundpart(p,c,[(a*h,k*w,k*d) for a,k in [(-1,.34),(-.39,.94),(.32,1),(.83,.65),(1,.24)]],n,r)
def cyl(p,w,h,c,n=10,r=I,top=1):
 roundpart(p,c,[(-h/2,w,w),(h/2,w*top,w*top)],n,r)
def axis(d):return V((0,1,0)).rotation_difference(V(d).normalized()).to_matrix()
def bar(a,b,w,c,depth=None):
 a,b=V(a),V(b)
 box((a+b)*.5,(w,(b-a).length,depth or w),c,r=axis(b-a))
def bloom(p,c,scale=1):
 x,y,z=p
 for i in range(5):
  a=tau*i/5
  oval((x+.31*scale*cos(a),y+.31*scale*sin(a),z),(.25*scale,.25*scale,.15*scale),c,5)
 oval((x,y,z-.14*scale),(.23*scale,.23*scale,.18*scale),'Yellow',5)
def roof(w,d,y,h,c,rows=5):
 # Eaves, overlapping rows of shingles, ridge caps and fascia.
 for sign in (-1,1):
  ang=sign*math.atan2(h,d/2)
  length=math.hypot(h,d/2)
  rr=rot(ang,'X')
  for j in range(rows):
   t=(j+.5)/rows
   pp=V((0,y+h*t,sign*d*.5*(1-t)))
   box(pp,(w,.44,length/rows+.24),c,r=rr)
   count=max(4,round(w/2.55))
   for k in range(count):
    x=w*((k+.5)/count-.5)
    box(pp+rr@V((x,.21,sign*.11)),(w/count-.06,.20,length/rows+.11),rng.choice([c,c,c,{'Red':'Coral','Teal':'Pine','Clay':'Tile','Slate':'Denim','Wine':'Red'}.get(c,c)]),r=rr)
  for side in (-1,1):
   box((side*w*.5,y+h*.5,sign*d*.25),(.54,.81,length+.35),'WoodDark',r=rr)
  box((0,y-.18,sign*d*.5),(w+.59,.69,.61),'WoodDark')
 cyl((0,y+h+.12,0),.54,w+1,'WoodDark',8,rot(pi/2,'Z'))
def window(x,y,z,w,h,trim='WoodDark',shutters=True):
 box((x,y,z),(w+.52,h+.57,.36),trim,.12)
 box((x,y,z-.2),(w,h,.15),'Glass')
 box((x,y+.18*h,z-.29),(w,.2,.18),'Cream')
 box((x,y,z-.29),(.2,h,.18),'Cream')
 box((x,y-h/2-.31,z-.28),(w+.99,.44,.89),'Wood')
 if shutters:
  for a in (-1,1):
   box((x+a*(w*.5+.71),y,z),(.87,h+.24,.39),'Teal',.09)
   for j in (-1,1):box((x+a*(w*.5+.71),y+j*h*.34,z-.21),(.87,.16,.14),'Pine')
def home(name,c,wall,glass=False):
 w,d=24,19
 box((0,6.4,0),(w,12.8,d),wall,.26)
 box((0,.76,0),(24.6,1.54,19.58),'StoneDark',.24)
 for a in (-1,1):
  for b in (-1,1):
   box((a*11.69,6.8,b*9.31),(.89,13.2,.85),'WoodDark')
  box((0,11.57,a*9.49),(24.3,.68,.58),'Wood')
  box((0,2,a*9.49),(24.3,.46,.58),'Wood')
  for t in (-5,0,5):
   box((a*12,6.5,t),(.46,11.8,.46),'Wood')
   if t:
    box((a*12.01,6.7,t),(.55,4.8,3.7),'WoodDark')
    box((a*12.06,6.7,t),(.56,4.2,3.17),'Glass')
    box((a*12.1,6.7,t),(.59,.24,3.17),'Ivory')
  for z in (-9.75,9.75):
   if z>0:box((a*6.71,6,z),(5.2,4.85,.5),'WoodLight',.2)
   else:window(a*7.13,5.8,z,4.4,4.1,'WoodDark',not glass)
  # Filled gables with a circular attic window.
  if a==1:
   for j in range(6):box((0,13+j,0),(24,1.03,(5.80-j)*3.04),wall)
  cyl((a*12.2,14.84,0),1.68,.5,'WoodDark',12,rot(pi/2,'Z'))
  cyl((a*12.5,14.84,0),1.22,.18,'Glow',12,rot(pi/2,'Z'))
  box((a*12.58,14.84,0),(.24,2.54,.2),'Wood')
 box((0,4,-9.61),(5.79,8.25,.53),'WoodDark',.23)
 for j in range(6):box(((j-2.5)*.82,3.74,-9.93),(.78,7.48,.33),'Wood' if j%2 else 'WoodLight')
 box((0,5.38,-10.14),(3.21,2.57,.22),'WoodDark')
 box((0,5.38,-10.28),(2.71,2.13,.12),'Glow')
 for j in (-1,1):box((j*.71,5.38,-10.36),(.14,2.18,.15),'WoodDark')
 oval((1.68,3.2,-10.32),(.27,.27,.29),'Gold')
 box((0,.26,-10.24),(6.4,.52,2),'Stone',.18)
 if glass:
  for j in range(-4,5):box((j*2.6,6.6,-9.57),(.24,12,.35),'Ivory')
  for side in (-1,1):
   a=side*math.atan2(6,11)
   box((0,15.9,side*5.5),(26.2,.5,12.59),'Surf',r=rot(a,'X'))
   for j in range(-5,6):box((j*2.56,16.22,side*5.5),(.27,.45,12.94),'Ivory',r=rot(a,'X'))
   box((0,13.12,side*10.97),(26.56,.61,.64),'Pine')
 else:
  roof(26,22,12.7,6,c)
  box((7.2,17,3.1),(2.65,7.4,2.7),'Brick',.17)
  for j in range(3):box((7.2,20-j*.51,3.1),(3.13,.37,3.17),'Cream' if j==1 else 'Rust',.1)
 save(name)
for name,c,wall in [('Teja','Red','Cream'),('Bosque','Teal','Sand'),('Trigo','Clay','Ivory'),('Pizarra','Slate','Peach'),('Ciruela','Wine','Chalk')]:home(name,c,wall)
home('Cristal','Teal','Glass',True)
for c in ['Red','Teal','Yellow','Blue']:
 for j in range(11):
  x=(j-5)*1.86;k=c if j%2==0 else 'Ivory'
  box((x,0,0),(1.87,.32,5.2),k,r=rot(-.24,'X'))
  box((x,-.92,-2.5),(1.87,.8,.32),k)
  cyl((x,-1.27,-2.5),.93,.31,k,10,rot(pi/2,'X'))
 for x in (-9,9):bar((x,-2.6,2.3),(x,-.55,-1.88),.31,'WoodDark')
 save('Toldo'+c)
# Shop fittings.
def crate(x,z,y):
 box((x,y+1,z),(4,2,3),'WoodDark',.13)
 for j in range(3):
  box((x,y+.39+j*.64,z),(4.13,.54,3.14),'WoodLight')
 for a in (-1,1):
  for b in (-1,1):box((x+a*1.89,y+1.24,z+b*1.43),(.42,2.48,.44),'Wood',.06)
for i,c in enumerate(['Red','Leaf','Fire']):
 x=(i-1)*4.55
 crate(x,0,0)
 for a in range(4):
  for b in range(3):
   oval((x-1.39+a*.9,2.15+rng.random()*.33,b*.88-.88),(.5,.51,.51),c,5)
save('Mercancia')
for i in range(3):
 x=(i-1)*2.81
 cyl((x,1,0),.87,2,'Clay',9,top=1.28)
 cyl((x,1.82,0),1.26,.33,'Peach',9)
 for a in range(5):
  b=tau*a/5
  oval((x+.66*cos(b),2.58,.6*sin(b)),(.46,.98,.33),'Leaf',5,rot(-b)@rot(-.78,'Z'))
 bloom((x,3.52,-.41),['Coral','White','Pink'][i],1.26)
save('Macetas')
crate(-1,0,0);crate(3.8,0,0);crate(2.9,0,2.51)
for i in range(4):box((-1+i*.59,3.3,0),(.68,6+i*.48,.7),'Wood' if i%2 else 'Honey',r=rot(.23,'Z'))
save('Tablas')
# Clock tower doubles as a bell tower, with a copper finial.
box((0,6,0),(7,12,7),'Ivory',.38)
for a in (-1,1):
 for b in (-1,1):box((a*3.32,6,b*3.32),(.64,12.4,.67),'Wood')
for j in range(4):
 rr=rot(j*pi/2)
 cyl(rr@V((0,7.32,-3.57)),2.58,.42,'WoodDark',16,rr@rot(pi/2,'X'))
 cyl(rr@V((0,7.32,-3.85)),2.18,.25,'Cream',16,rr@rot(pi/2,'X'))
 for h in range(12):
  a=tau*h/12
  box(rr@V((1.85*cos(a),7.32+1.85*sin(a),-4)),(.17,.25,.15),'Cocoa',r=rr)
 for x,y in [(1.18,.92),(-.98,.55)]:bar(rr@V((0,7.32,-4.14)),rr@V((x,7.32+y,-4.14)),.2,'Ink')
for j in range(4):cyl((0,12.68+j*1.65,0),6.5-j*1.45,2.1,'Teal',8,top=.45)
cyl((0,20,0),.26,4,'Copper')
oval((0,21.1,0),(.81,.94,.81),'Gold')
save('Reloj')
# Fountain. Stone lips, stepped water, central blossom and jets.
for rad,y,h,c in [(10.7,.5,1,'StoneDark'),(10,1.4,1.35,'Stone'),(11,2.2,.6,'Chalk'),(10,2.58,.24,'Aqua'),(3.4,3.19,1.16,'StoneDark'),(2.42,5.65,4.9,'Chalk'),(4.74,7.98,1,'Stone'),(5.53,8.72,.69,'Chalk'),(5.14,9.08,.18,'AquaLight'),(1.41,10.2,2.4,'Stone')]:
 cyl((0,y,0),rad,h,c,24)
for j in range(8):
 r=rot(j*tau/8)
 oval(r@V((0,12.41,-1.12)),(.91,1.83,.48),'Gold',6,r@rot(-.84,'X'))
 for i in range(6):
  def jet(t):return r@V((0,9.1+3.3*t-9.85*t*t,-5.03-t*3.17))
  bar(jet(i/6),jet((i+1)/6),.34,'Surf')
 oval(r@V((0,2.73,-8.24)),(.77,.29,.8),'Foam',6)
oval((0,13,0),(1.38,1.63,1.38),'Yellow')
save('Fuente')
# Deck, handrails, paved inclines and tunnel.
for i in range(18):
 z=(i-8.5)*3
 box((0,-.39,z),(14,.78,2.96),rng.choice(['WoodLight','Wood','WoodLight']),.09)
 for x in (-5.4,5.4):cyl((x,0,z),.12,.06,'Metal',6)
for x in (-5.7,5.7):box((x,-1,0),(1.8,1.2,54),'WoodDark')
save('Pasarela')
for y in (.84,2.77):box((0,y,0),(.53,.57,54),'Wood',.07)
for i in range(7):
 z=(i-3)*8.78
 box((0,1.72,z),(.96,3.93,.94),'WoodDark',.09)
 box((0,3.74,z),(1.2,.42,1.2),'Honey',.15)
 if i<6:bar((0,.8,z),(0,2.86,z+8.78),.24,'WoodLight')
save('Barandal')
for j in range(14):
 for i in range(4):
  box(((i-1.5)*6.5,-.36,(j-6.5)*4),(6.46,.74,3.95),rng.choice(['Stone','Stone','StoneDark']),.12)
save('Calzada')
for a in (-1,1):
 box((a*7.4,7,0),(3,14,5),'WoodDark',.28)
 for j in (1,9,12):box((a*7.4,j,0),(3.33,1.03,5.33),'Metal',.13)
 bar((a*5.9,9,-2.78),(a*2.41,13.71,-2.78),1.46,'Wood')
 box((a*7.4,7.21,-3.02),(1.16,1.62,1.12),'Glow',.18)
box((0,6,1),(13,12,1),'Ink')
box((0,14,0),(19,3.36,5.24),'Wood',.27)
for j in range(9):
 a=(j-4)*pi/10
 box((9*sin(a),9.1+8*cos(a),.5),(3.5,2.57,5.45),'Stone' if j%2 else 'StoneDark',.22,rot(-a,'Z'))
save('Bocamina')
for a in (-1,1):
 for x in (-3,3):
  cyl((x,1.34,a*3.23),1.34,.8,'Metal',10,rot(pi/2,'X'))
  cyl((x,1.34,a*3.71),.57,.19,'Honey',8,rot(pi/2,'X'))
for j in range(4):box((0,2.5+j*.94,0),(8.41+j*.57,.9,5.85+j*.29),'Wood' if j%2 else 'WoodLight')
for x in (-3,3):box((x,3.9,0),(.82,4.55,6.98),'Metal',.14)
for j in range(13):oval((rng.uniform(-3.6,3.6),rng.uniform(5,6.1),rng.uniform(-2,2)),(1.33,1.5,1.46),'Slate' if j%3 else 'Copper',5)
save('Vagon')
roundpart((0,0,0),'WoodDark',[(0,5,1.7),(2,7.2,3.55),(3.8,8,4)],12,soft=False)
cyl((0,8,0),.25,12,'Wood')
for i in range(12):
 w=6.3-i*.49
 box((w/2+.33,5.8+i*.64,.57*sin(i*.24)),(w,.67,.18),'Cream' if i<10 else 'Coral')
for z in (-3.62,3.62):box((0,3.81,z),(9,.59,.51),'Teal')
for x in (-4,0,4):box((x,3.93,0),(1,.42,6.48),'WoodLight')
save('Velero')
# Twill basket, open so cargo can be seen inside.
cyl((0,.09,0),1.07,.18,'Honey',12)
for i in range(5):
 for j in range(12):
  a=j*tau/12
  box((sin(a)*(1.06+.045*i),.23+i*.25,cos(a)*(1.06+.045*i)),(.79,.27,.15),'Wood' if (j+i)%2 else 'WoodLight',r=rot(a))
for i in range(10):
 def handle(a):return (1.26*cos(a),1.25+1.42*sin(a),0)
 bar(handle(i*pi/10),handle((i+1)*pi/10),.14,'Wood')
save('Canasta')
# Crop assemblies. Fruits are separate for regrowth.
for key,c in [('Nabo','Ivory'),('Zanahoria','Fire'),('Calabaza','Fire'),('Fresa','Red'),('Tomate','Coral'),('Arandano','Grape')]:
 large=key in ['Calabaza','Arandano']
 for i in range(1 if large else 4):
  x,z=(0,0) if large else ((i%2-.5)*2.72,(i//2-.5)*2.73)
  h={'Tomate':3.28,'Arandano':2.63,'Fresa':1.16}.get(key,.89)
  cyl((x,h/2,z),.12,h,'LeafDark',6)
  for j in range(8):
   a=j*tau/8
   r=1.23 if large else .59
   oval((x+r*sin(a),h*(.71+.13*(j%3)),z+r*cos(a)),(.34*r+.24,.85*r+.54,.23*r+.15),'Leaf' if j%2 else 'Lime',5,rot(a)@rot(.94,'X'))
 save('Hoja'+key)
 for i in range(1 if large else 4):
  x,z=(0,0) if large else ((i%2-.5)*2.72,(i//2-.5)*2.73)
  if key=='Calabaza':
   for j in range(10):
    a=j*tau/10
    oval((x+1.09*sin(a),1.32,z+1.09*cos(a)),(.82,1.38,.99),c if j%2 else 'Apricot',7,rot(a))
   cyl((0,2.48,0),.29,1.43,'Pine',7,rot(.24,'Z'))
  elif key in ['Zanahoria','Nabo']:
   roundpart((x,0,z),c,[(-.32,.32,.32),(.54,.7,.7),(.9,.56,.56),(1,.26,.26)],8)
   if key=='Nabo':cyl((x,.78,z),.68,.35,'Pink',8,top=.88)
  else:
   for j in range(12 if large else 3):
    a=j*tau/(12 if large else 3)
    s=.32 if large else .48
    rr=1.79 if large else .84
    pos=V((x+rr*sin(a),h*(.62+(j%3)*.16),z+rr*cos(a)))
    oval(pos,(s,s*1.12,s),c,6)
    cyl(pos+V((0,.98*s,0)),s*.61,.13,'LeafDark',6)
 save('Fruto'+key)
# Additional farm and landscape details.
for j in range(4):
 for a in (-1,1):
  box((0,.25+j*.45,a*1.09),(3.05,.39,.14),'WoodLight' if j%2 else 'Wood',.04)
  box((a*1.46,.25+j*.45,0),(.14,.39,2.07),'Wood',.04)
for i in [-1,1]:
 for j in [-1,1]:box((i*1.48,.93,j*1.08),(.26,1.89,.26),'WoodDark')
box((0,.09,0),(3.04,.18,2.24),'Wood')
save('Caja')
roundpart((0,0,0),'StoneDark',[(0,5.33,4.95),(5,5.88,6),(14,5.16,4.45),(21,5.95,4.75),(22,4.63,4.3)],9,soft=False)
box((0,14.91,-4.32),(11.51,2.52,3.3),'StoneDark',.74)
box((0,10.82,-5.69),(2.95,8.42,3.91),'Stone',.96,rot(.26,'X'))
box((0,3.34,-5.4),(6.73,1.32,1.68),'Slate',.5)
for a in (-1,1):
 box((a*3.1,12.62,-4.23),(3.66,1.82,1.73),'Metal',.41)
 box((a*5.41,11.71,.37),(1.28,7.36,3.01),'Stone',.59)
for i in range(8):oval((rng.uniform(-3,3),21.44,rng.uniform(-2,2)),(2.3,1.41,2.17),'Moss' if i%2 else 'Olive',6)
save('Moai')
for i in range(12):
 x=(i-5.5)*3.42
 depth=rng.random()*.66
 for j in range(6):
  def falls(t):return (x,20-20*t*t,depth+7*t)
  bar(falls(j/6),falls((j+1)/6),3.61,['Aqua','Surf','AquaLight','Aqua'][i%4],3.6)
 oval((x,0,7.26),(2.9,rng.uniform(1,2),3.8),'Foam',6)
save('Cascada')
# Construction pieces follow the same base planes and footprints as the server.
# Glass, gameplay lights and collision primitives stay separate in Studio.
for key,item in sorted(recipes.items()):
 if key.startswith(('Terraza','Cuarto')):continue
 for p in item['spec']:
  name,c=p['Name'],p['Color']
  x,y,z=p['At'];w,h,d=p['Size']
  rr=rot(radians(p['Yaw']))@rot(radians(p['Pitch']),'X')@rot(radians(p['Roll']),'Z')
  center=V((x,y+h/2,z))
  def detail(a,b,e,size,color,bevel=.04):
   box(center+rr@V((a,b,e)),size,color,bevel,rr)
  if name=='Glass' and key=='Muro_Ventana':
   for side in [-1,1]:
    detail(0,0,.18*side,(.22,h,.15),'Wood')
    detail(0,.8,.18*side,(w,.21,.15),'Wood')
   continue
  if name=='RoofBack':continue
  if name=='RoofFront':
   roof(w-.98,d*2-.76,y+.48,h-1.2,{'Granero_1':'Slate','Invernadero_1':'Teal','Establo_1':'Clay','Garaje_1':'Slate'}.get(key,'Red'))
   for a in [-1,1]:
    for j in range(6):
     box((a*(w/2-1.14),y+h*(j+.33)/7,0),(.38,h/6,1.74*d*(1-j/7)),'Wood')
   continue
  if name.startswith('Books'):
   for j in range(10):
    size=h*rng.uniform(.68,1)
    detail((j-4.5)*w/10,(size-h)/2,0,(w/10-.04,size,d),rng.choice(['Honey','Wine','Teal','Cream','Red']))
   continue
  if p['Shape']=='Cylinder':
   a=p['Axis']
   dims={'X':(h,w,d),'Y':(w,h,d),'Z':(w,d,h)}[a]
   axisTurn={'X':rot(pi/2,'Z'),'Y':I,'Z':rot(pi/2,'X')}[a]
   u,v,f=dims
   roundpart(center,c,[(-v/2,u*.46,f*.46),(-v*.4,u*.5,f*.5),(v*.4,u*.5,f*.5),(v/2,u*.46,f*.46)],12,rr@axisTurn)
   if name=='Wheel':
    cyl(center,.29*w,d+.12,'StoneDark',10,rot(pi/2,'X'))
    cyl(center,.17*w,d+.21,'Honey',8,rot(pi/2,'X'))
    for j in range(6):
     a=tau*j/6
     cyl(center+V((cos(a)*.22*w,sin(a)*.22*w,0)),w*.026,d+.2,'Ivory',5,rot(pi/2,'X'))
   if name in ['Tower','Body','Barrel']:
    for t in (-.41,-.32,.36,.44):cyl(center+V((0,t*h,0)),w*.515,.22,'Metal' if name!='Tower' else 'WoodDark',14)
   continue
  if p['Shape']=='Ball':
   oval(center,(w/2,h/2,d/2),c,9 if w>3 else 6)
   if name=='Blossom':bloom(center,'Ivory',w*.59)
   continue
  if name=='Pad' and key.startswith('Camino'):
   for i in range(3):
    for j in range(3):
     detail((i-1)*w/3,0,(j-1)*d/3,(w/3-.03,h,d/3-.03),rng.choice([c,c,'StoneDark' if key=='CaminoPiedra_1' else 'Bread']),.17)
   continue
  if name=='BladeA' or name=='BladeB':
   for t in (-1,1):
    for j in range(6):detail(t*.5,t*(j*.83+3),0,(2.38,.75,d*.9),'Ivory')
  # Chamfered silhouettes and secondary materials.
  soft=name in ('Quilt','Mattress','Pillow','Back','Seat','ArmL','ArmR','Hedge','Cabin','Hood')
  if name in ('Quilt','Back','Seat','ArmL','ArmR') and key.startswith(('Sillon','Sofa','Cama')):c='Teal'
  box(center,(w,h,d),c,min(.42 if soft else .13,min(w,h,d)*.34),rr)
  if name=='Body' and p['Shape']=='Block' and key in ['Establo_1','Granero_1','Cobertizo_1','Gallinero_1']:
   for a in (-1,1):
    for b in (-1,1):
     detail(a*(w/2-.3),0,b*(d/2-.24),(.86,h,.85),'Cream')
     detail(0,b*(h/2-.57),a*d/2,(w,.54,.37),'Cream')
    for j in range(3):
     zz=(j-1)*d*.28
     detail(a*w/2,1,zz,(.42,3.6,3.37),'WoodDark')
     detail(a*(w/2+.16),1,zz,(.22,3.11,2.87),'Glow')
     detail(a*(w/2+.28),1,zz,(.16,3.11,.21),'Cream')
    if w>25:window(a*w*.32,y+h*.6,-d/2-.19,3.55,3.7,'WoodDark',False)
  if name in ('Door','Stall','Leaf','LeafL','LeafR','Box','CrateA','CrateB'):
   for a in (-1,1):
    detail(0,a*h*.39,-d/2,(w,.28,.15),'Honey')
    bar((x-a*w*.4,y+.12*h,z-d/2-.13),(x+a*w*.4,y+.88*h,z-d/2-.13),.18,'WoodDark')
   if w>4:detail(0,0,-d/2,(.19,h,.21),'Wood')
  if name in ('DoorL','DoorR','Oven','Counter','Hatch'):
   detail(0,.24*h,-d/2,(w*.8,.28*h,.1),'WoodDark')
   detail(0,-.06*h,-d*.5-.09,(w*.4,.22,.23),'Gold')
  if name in ('Cabin','Hood'):
   for a in (-1,1):
    if name=='Cabin':detail(0,.16*h,a*d*.5,(w*.75,h*.43,.12),'Glass')
    detail(-w/2,-h*.24,a*d*.33,(.19,h*.15,d*.14),'Glow')
   for j in range(4):detail(-w/2,.09*h*j-.38*h,0,(.15,h*.052,d*.42),'Metal')
  if name in ('Top','Seat','Quilt','Center','Table','Board','Pad','Floor'):
   for side in (-1,1):detail(0,h/2,side*d*.38,(w*.96,.04,.12),'Honey' if name!='Quilt' else 'Ivory',0)
  if name in ['Header','Panel','Bottom']:
   for side in [-1,1]:
    detail(0,-h*.5+.42,side*.49,(w,.72,.2),'Wood')
    if name=='Header':detail(0,.97,side*.49,(w,.68,.25),'WoodDark')
  if name=='Lamp':
   for t in [-1,1]:
    detail(0,t*h*.45,0,(w*1.07,.19,d*1.07),'Metal')
    for a in [-1,1]:detail(w*t*.42,0,d*a*.42,(.16,h,.16),'Metal')
  if name in ('Headboard','Frame') and key=='CamaCasa_1':
   for a in (-1,1):
    detail(a*(w/2-.26),0,0,(.5,h+.25,.56),'WoodLight')
  if name in ('Quilt','Center') and key.startswith(('Cama','Alfombra')):
   for i in (-1,0,1):
    box((x+i*w*.28,y+h+.032,z),(.75,.035,.75),'Ivory',r=rot(pi/4))
    box((x+i*w*.28,y+h+.06,z),(.43,.031,.43),'Honey',r=rot(pi/4))
  if name=='Blossom':bloom(center,'Pink',.72)
  if name=='Sky':oval(center+V((.51,.41,-d/2)),(.46,.46,.06),'Yellow')
  if name=='Shade':cyl(center,w*.58,h,'Honey',10,top=.51)
 save(key,item['folder'])
bpy.context.view_layer.update()
assert len(catalog)<=100
bpy.ops.wm.save_as_mainfile(filepath=str(root/'Aldea.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(out/'Aldea.glb'),export_format='GLB',export_yup=True,export_cameras=False,export_lights=False)
(out/'Aldea.json').write_text(json.dumps(catalog,indent=2)+'\n')
print(len(catalog),sum(v['tris'] for v in catalog.values()))
