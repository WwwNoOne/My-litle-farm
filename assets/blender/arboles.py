"""Blender 5, en segundo plano: --background --factory-startup -P assets/blender/arboles.py
Tercer lote: cerezo, abedul, sauce y versiones ligeras de los adornos más repetidos. Medidas en studs, exportadas a 0.28 m por stud."""
import bpy, json, random
from math import sin, cos, pi, tau
from mathutils import Vector as V, Matrix
from pathlib import Path
assert bpy.app.background and not bpy.data.filepath
bpy.ops.wm.read_factory_settings(use_empty=True)
root = Path(__file__).resolve().parent
out = root.parent/'exports'
scene = bpy.context.scene
bpy.context.preferences.filepaths.save_version = 0
rng = random.Random(77)

# Paleta de 4 x 8 pigmentos. Cada banda aclara de la base a la punta.
BARK, BARKLIGHT, BIRCH, BIRCHDARK, PINKDEEP, PINK, PINKLIGHT, PETAL, \
    LIME, LIMELIGHT, GOLD, GREEN, WILLOWDEEP, WILLOW, WILLOWLIGHT, MOSS, \
    WOOD, SOIL, STONE, WHITE, YELLOW, RED, CORAL, LEAFDEEP, LEAF, LEAFLIGHT, \
    PINEDEEP, PINE, PINELIGHT, ORANGE, IVORY, GRAPE = range(32)
colors = ("7a4632 a4633f f4ead8 4b4048 d9688f ee8fae f9b4c8 ffe0e6 "
          "8fb83e b5d04a f0c94a 6ba847 3f7d4f 5f9f55 93c265 527241 "
          "a9633a 6b4430 cfc6c6 fffaf0 ffc93c e2483a ff8a7a 37805a 5fa348 a6cf4e "
          "256957 33815c 518f49 ff8832 fff3c2 6248a2").split()
S = 128
H = 256
im = bpy.data.images.new("ArbolesPaleta", S, H, alpha=False)
px = []
for y in range(H):
    for x in range(S):
        c = bytes.fromhex(colors[(y//32)*4 + x//32])
        k = .68 + .44*(y % 32)/31
        px.extend([min(1, v*k/255) for v in c] + [1])
im.pixels[:] = px
im.filepath_raw = str(out/'ArbolesPaleta.png')
im.file_format = 'PNG'
im.save()
im.pack()
mat = bpy.data.materials.new('ArbolesMate')
mat.use_nodes = True
nodes = mat.node_tree.nodes
tex = nodes.new('ShaderNodeTexImage')
tex.image = im
shader = next(n for n in nodes if n.type == 'BSDF_PRINCIPLED')
shader.inputs['Roughness'].default_value = .88
mat.node_tree.links.new(tex.outputs['Color'], shader.inputs['Base Color'])

vs, uv, fs, flat, catalog = [], [], [], [], {}

def add_uv(c, t):
    uv.append(((c % 4 + .5)/4, (c//4 + .12 + .76*max(0, min(1, t)))/8))

def rings(pos, profile, n, c, scale=(1, 1, 1), rot=None, phase=0):
    """Superficie cerrada a partir de anillos (altura, radio)."""
    start, (z0, z1) = len(vs), (profile[0][0], profile[-1][0])
    for j, (z, r) in enumerate(profile):
        for i in range(n):
            a = i*tau/n + phase
            p = V((cos(a)*r*scale[0], sin(a)*r*scale[1], z*scale[2]))
            vs.append(V(pos) + (rot @ p if rot is not None else p))
            add_uv(c, (z - z0)/(z1 - z0))
            if j:
                k, q = start + j*n, (i + 1) % n
                fs.append([k - n + i, k - n + q, k + q, k + i])
                flat.append(False)
    fs.append(list(reversed(range(start, start + n))))
    fs.append(list(range(len(vs) - n, len(vs))))
    flat.extend([True, True])

def ball(p, s, c, n=8, rot=None):
    prof = [(-1, .42), (-.35, .97), (.42, .93), (1, .36)] if n > 6 else [(-1, .45), (0, 1), (1, .4)]
    rings(p, prof, n, c, s, rot, phase=rng.random())

def limb(points, radii, c, n=7):
    """Rama curva continua que pasa por varios puntos."""
    start = len(vs)
    pts = [V(p) for p in points]
    for j, p in enumerate(pts):
        d = (pts[min(j + 1, len(pts) - 1)] - pts[max(j - 1, 0)]).normalized()
        q = V((0, 0, 1)).rotation_difference(d).to_matrix()
        for i in range(n):
            a = i*tau/n
            vs.append(p + q @ V((cos(a)*radii[j], sin(a)*radii[j], 0)))
            add_uv(c, j/(len(pts) - 1))
            if j:
                k, m = start + j*n, (i + 1) % n
                fs.append([k - n + i, k - n + m, k + m, k + i])
                flat.append(False)
    fs.append(list(reversed(range(start, start + n))))
    fs.append(list(range(len(vs) - n, len(vs))))
    flat.extend([True, True])

def roots(r, reach, c):
    for i in range(5):
        a = i*tau/5 + .3
        limb([(cos(a)*r*.3, sin(a)*r*.3, 1.3), (cos(a)*reach, sin(a)*reach, .05)], [r*.55, .16], c, 5)

def save(name, x):
    m = bpy.data.meshes.new(name)
    m.from_pydata([p*.28 for p in vs], [], fs)
    m.update()
    assert not m.validate(), name
    layer = m.uv_layers.new()
    for f in m.polygons:
        f.use_smooth = not flat[f.index]
        for l in f.loop_indices:
            layer.data[l].uv = uv[m.loops[l].vertex_index]
    m.materials.append(mat)
    o = bpy.data.objects.new(name, m)
    scene.collection.objects.link(o)
    o.location.x = x*.28
    lo = V([min(p[i] for p in vs) for i in range(3)])
    hi = V([max(p[i] for p in vs) for i in range(3)])
    ax = lambda v: [round(k, 3) for k in (v.x, v.z, v.y)]
    catalog[name] = dict(tris=sum(len(f) - 2 for f in fs), size=ax(hi - lo), center=ax((lo + hi)*.5))
    for arr in (vs, uv, fs, flat):
        arr.clear()

# Cerezo: tronco inclinado y copa ancha en nubes de flor.
roots(1.3, 2.3, BARK)
limb([(0, 0, 0), (.35, .1, 2.6), (-.25, 0, 5), (.3, 0, 7.4)], [1.3, .92, .8, .55], BARK, 8)
for a, r, z in [(.3, 4.4, 9.2), (2.3, 4.6, 8.6), (4.4, 4.2, 9.6)]:
    limb([(0, 0, 4.6), (cos(a)*r*.5, sin(a)*r*.5, 6.6), (cos(a)*r, sin(a)*r, z)], [.62, .48, .26], BARK, 6)
for i in range(6):
    a = i*tau/6 + .2
    ball((cos(a)*4.7, sin(a)*4.5, 9.4 + .8*sin(i*2.1)), (3.3, 3.2, 2.35), [PINKDEEP, PINK][i % 2], 8)
for i in range(4):
    a = i*tau/4 + .6
    ball((cos(a)*2.7, sin(a)*2.6, 11.9 + .4*(i % 2)), (3, 2.9, 2.2), [PINK, PINKLIGHT][i % 2], 8)
ball((.2, 0, 13.7), (2.8, 2.7, 1.8), PINKLIGHT, 8)
# Racimos claros, aplanados y orientados hacia fuera de la copa.
for i in range(9):
    a = i*2.4
    r, z, up = [(7.3, 9.9, .15), (5.1, 12.6, .7), (2.5, 14.9, 1.7)][i % 3]
    d = V((cos(a), sin(a), up)).normalized()
    ball((cos(a)*r, sin(a)*r, z), (1.35, 1.35, .5), PETAL, 5, V((0, 0, 1)).rotation_difference(d).to_matrix())
save('Cerezo', -20)

# Abedul: tres troncos claros con anillos oscuros y copas altas.
for x, y, h, lean, w in [(0, 0, 21, .5, 1), (2.1, .9, 17, 1.5, .8), (-1.7, 1.1, 15, -1.4, .74)]:
    base = V((x*.55, y*.55, 0))
    tip = V((x + lean, y*1.3, h*.72))
    limb([base, base.lerp(tip, .5) + V((.15, 0, 0)), tip], [.62*w, .46*w, .22*w], BIRCH, 7)
    for t in (.14, .3, .47):
        p = base.lerp(tip, t) + V((.15*min(1, 2*t), 0, 0))
        rings(p, [(0, .64*w*(1 - .5*t)), (.22, .66*w*(1 - .5*t))], 7, BIRCHDARK)
    for k, (t, r, c) in enumerate([(.56, 2.5, GREEN), (.72, 2.7, LIME), (.86, 2.1, LIMELIGHT), (.95, 1.45, GOLD)]):
        a = k*2.2 + x
        q = base.lerp(tip, t/.8) if t < .8 else tip + V((0, 0, h*(t - .72)))
        ball((q.x + cos(a)*.75*w, q.y + sin(a)*.75*w, h*t), (r*w, r*w, h*.115), c, 7)
save('Abedul', 0)

# Sauce: cúpula baja con cortinas de hojas que caen hacia el agua.
roots(1.8, 3.1, BARK)
limb([(0, 0, 0), (-.3, 0, 3), (.3, 0, 6), (0, 0, 9)], [1.75, 1.3, 1.15, .8], BARK, 8)
for i in range(4):
    a = i*tau/4 + .5
    limb([(0, 0, 6), (cos(a)*2.7, sin(a)*2.7, 9.3), (cos(a)*4.8, sin(a)*4.8, 10.4)], [.72, .5, .28], BARK, 5)
ball((0, 0, 12.7), (5.4, 5.4, 3.2), WILLOWLIGHT, 9)
for i in range(6):
    a = i*tau/6
    ball((cos(a)*4.4, sin(a)*4.4, 11), (3.2, 3.2, 2.4), [WILLOW, WILLOWDEEP][i % 2], 8)
for ring, (n, r, top) in enumerate([(14, 7, 11.6), (5, 5.3, 10.4)]):
    for i in range(n):
        a = i*tau/n + ring*.3
        low = 3.1 + 1.9*rng.random() + ring*.7
        c = [WILLOW, WILLOWLIGHT, WILLOWDEEP][(i*2 + ring) % 3]
        turn = Matrix.Rotation(a, 3, 'Z')
        start = len(vs)
        # Láminas anchas que se solapan. La caída termina en punta redondeada.
        for j, (t, push, half) in enumerate([(0, -1.4, 1.1), (.2, .35, 1.8), (.72, .7, 1.6), (1, .4, .6)]):
            for dx, dy in ((.34, 0), (0, 1), (-.34, 0), (0, -1)):
                vs.append(turn @ V((r + push + dx, dy*half, top + (low - top)*t - .25*abs(dy)*(j == 0))))
                add_uv(c, 1 - t*.85)
            if j:
                k = start + j*4
                for m in range(4):
                    q = (m + 1) % 4
                    fs.append([k + m, k + q, k - 4 + q, k - 4 + m])
                    flat.append(False)
        fs.append([start + m for m in range(4)])
        fs.append([len(vs) - 1 - m for m in range(4)])
        flat.extend([True, True])
save('Sauce', 22)

# Versiones ligeras de los adornos que más se repiten.
def leaf(p, a, tilt, size, c):
    """Hoja de cuatro caras: base, dos lados y punta."""
    q = Matrix.Rotation(a, 3, 'Z') @ Matrix.Rotation(tilt, 3, 'Y')
    start = len(vs)
    l, w = size
    for v, k in (((0, 0, 0), 0), ((.12*l, w, .5*l), .5), ((-.1*l, 0, .52*l), .7), ((.12*l, -w, .5*l), .5), ((0, 0, l), 1)):
        vs.append(V(p) + q @ V(v))
        add_uv(c, k)
    for tri in ((0, 1, 2), (1, 4, 2), (0, 2, 3), (2, 4, 3), (0, 3, 1), (1, 3, 4)):
        fs.append([start + m for m in tri])
        flat.append(False)

def flower(x, y, h, r, c):
    limb([(x, y, h*.35), (x, y, h)], [.09, .06], LEAF, 3)
    ball((x, y, h), (r, r, r*.55), c, 5)

def slab(lo, hi, c):
    start = len(vs)
    for i in range(8):
        vs.append(V((hi[0] if i & 1 else lo[0], hi[1] if i & 2 else lo[1], hi[2] if i & 4 else lo[2])))
        add_uv(c, i >> 2)
    for f in ((0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)):
        fs.append([start + m for m in f])
        flat.append(True)

roots(1.2, 2.2, BARK)
limb([(0, 0, 0), (.2, 0, 4), (0, 0, 9.5)], [1.15, .8, .6], BARK, 7)
for i in range(5):
    a = i*tau/5
    ball((cos(a)*3.1, sin(a)*3.1, 11 + sin(a*2)), (3.7, 3.6, 4), [LEAFDEEP, LEAF][i % 2], 8)
ball((0, 0, 14.2), (4.5, 4.4, 3.9), LEAFLIGHT, 8)
save('FrondosoLigero', 44)

rings((0, 0, 0), [(0, 3.9), (.75, 3.75)], 12, STONE)
rings((0, 0, .5), [(0, 3.3), (.5, 2.9)], 12, SOIL)
ball((0, 0, 2), (1.7, 1.7, 1.5), LEAF, 7)
for i in range(9):
    a = i*tau/9
    r = 2.5 if i % 2 else 2.2
    flower(cos(a)*r, sin(a)*r, 1.7 + .3*(i % 3), .5, [RED, PINKLIGHT, YELLOW][i % 3])
for i in range(3):
    a = i*tau/3 + .5
    ball((cos(a)*.9, sin(a)*.9, 3.3), (.45, .45, .35), [WHITE, YELLOW, CORAL][i], 5)
save('MacizoLigero', 58)

slab((-3.5, -1, 0), (3.5, 1, 1.6), WOOD)
slab((-3.2, -.75, 1.5), (3.2, .75, 1.75), SOIL)
for i in range(6):
    x = -2.7 + i*1.08
    leaf((x, 0, 1.6), i*1.3, .5, (1.5, .4), LEAFLIGHT)
    leaf((x, 0, 1.6), i*1.3 + pi, .5, (1.4, .4), LEAF)
    flower(x, .3*(-1)**i, 2.9 + .25*(i % 2), .46, [CORAL, YELLOW, WHITE, RED][i % 4])
save('JardineraLigera', 68)

for i in range(6):
    leaf((0, 0, 0), i*tau/6, 1, (1.9, .42), [LEAF, LEAFLIGHT][i % 2])
for x, y, h, c in [(-.9, .2, 1.9, WHITE), (.4, .8, 2.5, YELLOW), (.6, -.8, 1.5, PINKLIGHT)]:
    limb([(x*.3, y*.3, 0), (x, y, h)], [.1, .06], LEAF, 3)
    for k in range(5):
        a = k*tau/5
        leaf((x, y, h), a, 1.25, (.85, .3), c)
    ball((x, y, h + .08), (.27, .27, .2), GOLD if c != YELLOW else CORAL, 5)
save('FloresLigeras', 76)

rings((0, 0, 0), [(0, 2.5), (.45, 1.9)], 8, SOIL)
for i in range(9):
    leaf((0, 0, .3), i*tau/9, .45 + .35*(i % 2), (2.7 - .5*(i % 2), .6), [LEAFDEEP, LEAF, LEAFLIGHT][i % 3])
for i in range(4):
    a = i*tau/4 + .4
    ball((cos(a)*1.35, sin(a)*1.35, .95), (.5, .5, .55), [RED, CORAL][i % 2], 6)
save('MataLigera', 82)

# Manzano: la misma silueta de valle.py con menos hojas sueltas.
roots(1.3, 2.4, BARK)
limb([(0, 0, 0), (.1, 0, 3.5), (.2, 0, 9.6)], [1.4, .95, .6], BARK, 8)
for i in range(3):
    a = i*tau/3 + .4
    limb([(.1, 0, 5), (cos(a)*3.4, sin(a)*3.4, 9.4)], [.6, .3], BARK, 5)
for i in range(6):
    a = i*tau/6
    ball((3.2*cos(a), 3*sin(a), 10.4 + .5*sin(2*a)), (3.05, 3, 2.9), [LEAF, MOSS, LEAFLIGHT][i % 3], 8)
ball((0, 0, 12.9), (4.4, 4.3, 3), LIMELIGHT, 8)
for i in range(12):
    a = i*tau/12
    leaf((5.1*cos(a), 4.9*sin(a), 12 + .5*sin(2*a)), a, 2.25, (2.4, .85), [LEAFLIGHT, LIME][i % 2])
for i in range(8):
    a = i*tau/8 + .2
    leaf((2.6*cos(a), 2.6*sin(a), 15.3), a, 1.9, (2.6, .9), [LIMELIGHT, LIME][i % 2])
save('ManzanoLigero', -40)

def pine(x, y, h, w, c, n, trunk):
    if trunk:
        rings((x, y, -2), [(0, w*.19), (.63*h, w*.08)], 4, BARK)
    for j, (z, r, d) in enumerate([(.24, 1, .43), (.435, .81, .4), (.625, .61, .375)]):
        rings((x, y, h*z), [(0, .72), (.1, 1), (1, .05)] if not trunk else [(0, 1), (1, .05)], n,
              min(c + j, PINELIGHT), (w*r, w*r, d*h), phase=j*.52)

# Grupo de fondo con las mismas posiciones y alturas que el Pinar de valle.py.
for i in range(2):
    for j in range(4):
        h = ([31, 39, 29, 34], [39, 33, 47, 40])[i][j]
        pine((j - 1.5)*14 + i*4, -5 + i*12, h, 9 + h*.055, PINEDEEP + i, 8, True)
    for j in range(4):
        ball(((j - 1.5)*18, -9 + i*12, 2), (8, 5, 6), [PINE, PINELIGHT][j % 2], 5)
save('PinarLigero', 150)
pine(0, 0, 22, 5.5, PINEDEEP, 10, False)
save('PinoLigero', -56)

# Cultivos ligeros. Mismo marco de siembra que aldea.py: cuatro matas o una grande.
PLOT = [((i % 2 - .5)*2.72, (i//2 - .5)*2.73) for i in range(4)]
for key, h, c1, c2 in [('Nabo', .89, LEAF, LEAFLIGHT), ('Zanahoria', .89, LEAFDEEP, LEAF),
                       ('Fresa', 1.16, LEAF, LEAFLIGHT), ('Tomate', 3.28, LEAFDEEP, LEAF)]:
    tall = key == 'Tomate'
    for x, y in PLOT:
        limb([(x, y, 0), (x, y, h)], [.13, .08], LEAFDEEP, 3)
        for j in range(8 if tall else 6):
            a = j*tau/(8 if tall else 6) + x
            z = h*(.35 + .6*(j % 4)/3) if tall else h*.25
            tilt = 1.15 if tall else (.55 if key == 'Zanahoria' else .95) + .2*(j % 2)
            leaf((x, y, z), a, tilt, (1.6, .5 if key != 'Zanahoria' else .32), [c1, c2][j % 2])
    save('Hoja' + key + 'Ligera', 90)
for key, h in [('Fresa', 1.16), ('Tomate', 3.28)]:
    for x, y in PLOT:
        for j in range(3):
            a = j*tau/3
            ball((x + .84*sin(a), y + .84*cos(a), h*(.62 + j*.16)), (.48, .48, .52), [RED, CORAL][j % 2] if key == 'Tomate' else RED, 6)
    save('Fruto' + key + 'Ligero', 90)
for i in range(12):
    a = i*tau/12
    ball((1.79*sin(a), 1.79*cos(a), 2.63*(.62 + (i % 3)*.16)), (.34, .34, .36), GRAPE, 5)
save('FrutoArandanoLigero', 90)
# Calabaza de una pieza: el contorno alterna gajos y surcos.
start = len(vs)
for j, (z, r) in enumerate([(0, .9), (.55, 1.95), (1.7, 2.02), (2.55, 1.1)]):
    for i in range(16):
        a = i*tau/16
        k = r*(1 if i % 2 else .86)
        vs.append(V((cos(a)*k, sin(a)*k, z)))
        add_uv(ORANGE, z/2.55)
        if j:
            b, q = start + j*16, (i + 1) % 16
            fs.append([b - 16 + i, b - 16 + q, b + q, b + i])
            flat.append(False)
fs.append(list(reversed(range(start, start + 16))))
fs.append(list(range(len(vs) - 16, len(vs))))
flat.extend([True, True])
limb([(0, 0, 2.4), (.25, 0, 3.25)], [.32, .22], PINEDEEP, 5)
save('FrutoCalabazaLigero', 90)

bpy.ops.wm.save_as_mainfile(filepath=str(root/'Arboles.blend'), compress=True)
bpy.ops.export_scene.gltf(filepath=str(out/'Arboles.glb'), export_format='GLB', export_yup=True,
                          export_cameras=False, export_lights=False)
(out/'Arboles.json').write_text(json.dumps(catalog, indent=2) + '\n')
print('CATALOGO', json.dumps(catalog))

# Vista previa local: los cultivos se guardan en el mismo sitio, así que aquí se separan.
row = [o for o in scene.objects if o.type == 'MESH' and o.location.x > 89*.28 and o.name != 'PinarLigero']
for i, o in enumerate(row):
    o.location = ((-52 + i*11)*.28, -14*.28, 0)
bpy.data.objects['PinarLigero'].location = (20*.28, 45*.28, 0)
bpy.ops.mesh.primitive_plane_add(size=160)
grass = bpy.data.materials.new('Prado')
grass.use_nodes = True
next(n for n in grass.node_tree.nodes if n.type == 'BSDF_PRINCIPLED').inputs['Base Color'].default_value = (.24, .45, .1, 1)
bpy.context.object.data.materials.append(grass)
bpy.ops.object.light_add(type='SUN', location=(-6, -4, 14))
sun = bpy.context.object
sun.rotation_euler = (.6, -.6, -.45)
sun.data.energy, sun.data.angle, sun.data.color = 3.6, .16, (1, .9, .72)
scene.world = bpy.data.worlds.new('Luz')
scene.world.color = (.62, .76, .92)
bpy.ops.object.camera_add(location=(3, -46, 14))
cam = bpy.context.object
cam.rotation_euler = (V((3, 0, 2)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
cam.data.lens = 50
scene.camera = cam
scene.render.engine = 'CYCLES'
scene.cycles.samples = 12
scene.cycles.use_denoising = True
scene.render.resolution_x, scene.render.resolution_y = 1800, 640
scene.render.filepath = str(root/'Arboles.png')
bpy.ops.render.render(write_still=True)
