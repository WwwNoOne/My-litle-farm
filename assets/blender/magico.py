"""Blender 5, en segundo plano: --background --factory-startup -P assets/blender/magico.py
Cuarto lote: Árbol Mágico y su claro, según docs/references/arbol_magico.jpeg. Medidas en studs, exportadas a 0.28 m por stud.
El frente del árbol (raíces arqueadas sobre el estanque) mira hacia +X."""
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
rng = random.Random(41)

# Paleta de 4 x 6 pigmentos. Cada banda aclara de la base a la punta.
BARKDEEP, BARK, BARKLIGHT, TWIG, MOSSDEEP, MOSS, MOSSLIGHT, VINE, \
    LEAFDEEP, LEAFTEAL, LEAF, LEAFLIGHT, LEAFGOLD, IVORY, IVORYDARK, STONE, \
    STONELIGHT, LILY, LILYLIGHT, PETAL, PETALPINK, YOLK, REED, SHADE = range(24)
colors = ("5a3b2b 875a3a b08350 6b4a30 41703a 6d9f40 a8cb55 5c8a3c "
          "2c7a58 3f9762 66b150 9fd052 d6e76a f4ead2 cdb68e 87908f "
          "b3bab0 4a9558 86c265 fff6f4 f7b4cf ffd04f 5f9a58 2c5a4c").split()
S = 128
H = 192
im = bpy.data.images.new("MagicoPaleta", S, H, alpha=False)
px = []
for y in range(H):
    for x in range(S):
        c = bytes.fromhex(colors[(y//32)*4 + x//32])
        k = .68 + .44*(y % 32)/31
        px.extend([min(1, v*k/255) for v in c] + [1])
im.pixels[:] = px
im.filepath_raw = str(out/'MagicoPaleta.png')
im.file_format = 'PNG'
im.save()
im.pack()

def material(name, image=None):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    sh = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    sh.inputs['Roughness'].default_value = .88
    if image:
        t = m.node_tree.nodes.new('ShaderNodeTexImage')
        t.image = image
        m.node_tree.links.new(t.outputs['Color'], sh.inputs['Base Color'])
    return m
mat = material('MagicoMate', im)
plain = material('MagicoLiso')  # Sin textura: Roblox lo tiñe con MeshPart.Color.

vs, uv, fs, flat, catalog = [], [], [], [], {}

def add_uv(c, t):
    uv.append(((c % 4 + .5)/4, (c//4 + .12 + .76*max(0, min(1, t)))/6))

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

def save(name, x, y=0, tint=False):
    m = bpy.data.meshes.new(name)
    m.from_pydata([p*.28 for p in vs], [], fs)
    m.update()
    assert not m.validate(), name
    layer = m.uv_layers.new()
    for f in m.polygons:
        f.use_smooth = not flat[f.index]
        for l in f.loop_indices:
            layer.data[l].uv = uv[m.loops[l].vertex_index]
    m.materials.append(plain if tint else mat)
    o = bpy.data.objects.new(name, m)
    scene.collection.objects.link(o)
    o.location = (x*.28, y*.28, 0)
    lo = V([min(p[i] for p in vs) for i in range(3)])
    hi = V([max(p[i] for p in vs) for i in range(3)])
    ax = lambda v: [round(k, 3) for k in (v.x, v.z, v.y)]
    catalog[name] = dict(tris=sum(len(f) - 2 for f in fs), size=ax(hi - lo), center=ax((lo + hi)*.5))
    for arr in (vs, uv, fs, flat):
        arr.clear()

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


def disc(pos, d, r, h, c, n=6):
    """Mancha aplanada que sigue la normal d."""
    rings(pos, [(-h, .8), (h*.4, 1), (h, .55)], n, c, (r, r, 1), V((0, 0, 1)).rotation_difference(V(d).normalized()).to_matrix(), rng.random())

def along(pts, t):
    pts = [V(p) for p in pts]
    k = min(int(t*(len(pts) - 1)), len(pts) - 2)
    return pts[k].lerp(pts[k + 1], t*(len(pts) - 1) - k)

# Tronco acanalado con contrafuertes, raíces arqueadas y ramas largas.
N = 22
levels = [(-3, 12.6, .3), (0, 11.6, .28), (3, 9.6, .24), (7, 7.8, .19), (12, 6.7, .15), (17, 6.4, .13), (21, 7, .13), (24.5, 7.4, .14), (27, 5.2, .1)]
start = len(vs)
for j, (z, r, f) in enumerate(levels):
    for i in range(N):
        a = i*tau/N
        k = r*(1 + f*cos(a*5 + z*.05 - .5) + f*.45*cos(a*9 + 1 - z*.04))
        vs.append(V((cos(a)*k, sin(a)*k, z)))
        # Franja clara al frente, como la luz cálida de la referencia.
        add_uv(BARKLIGHT if i % 11 in (0, 4, 7) else BARK, .1 + .8*j/len(levels))
        if j:
            b, q = start + j*N, (i + 1) % N
            fs.append([b - N + i, b - N + q, b + q, b + i])
            flat.append(False)
fs.append(list(reversed(range(start, start + N))))
fs.append(list(range(len(vs) - N, len(vs))))
flat.extend([True, True])

def moss(pts, radii, spans, c=None):
    """Manto de musgo pegado al lomo de una rama o raíz."""
    for t0, t1 in spans:
        ps, rs = [], []
        for j in range(5):
            t = t0 + (t1 - t0)*j/4
            k = t*(len(radii) - 1)
            m = min(int(k), len(radii) - 2)
            w = radii[m] + (radii[m + 1] - radii[m])*(k - m)
            f = [.35, .8, .9, .82, .3][j]
            ps.append(along(pts, t) + V((0, 0, w*(1.12 - f*.72))))
            rs.append(w*f)
        limb(ps, rs, c if c is not None else [MOSS, MOSSLIGHT, MOSSDEEP][rng.randrange(3)], 7)

for i, a in enumerate([-1.12, -.42, .3, 1.02]):          # Frente: arcos sobre el agua.
    far = 28 + 2*(i % 2)
    d, side = V((cos(a), sin(a), 0)), V((-sin(a), cos(a), 0))
    pts = [d*5.5 + V((0, 0, 8.4)), d*11.5 + V((0, 0, 5.2)), d*17.5 + side*.8 + V((0, 0, 5.6 - 1.2*(i % 2))), d*23 + side*1.6 + V((0, 0, 2.6)), d*far + side*1 + V((0, 0, -6))]
    rad = [3.6, 2.7, 2.1, 1.6, .8]
    limb(pts, rad, [BARK, BARKLIGHT][i % 2], 8)
    moss(pts, rad, [(.18, .62)])
    for s in (-1, 1):                                               # Dedos que se abren hacia el fondo.
        limb([along(pts, .5), along(pts, .7) + side*s*3.4 + V((0, 0, .4)), d*(far - 3) + side*s*6.6 + V((0, 0, -6))], [1.35, 1, .5], BARK, 6)
for i, a in enumerate([1.72, 2.35, 2.95, 3.6, 4.15, 4.62]):         # Detrás: raíces apoyadas en la tierra.
    d, side = V((cos(a), sin(a), 0)), V((-sin(a), cos(a), 0))
    w = 1.4*(-1)**i
    pts = [d*5 + V((0, 0, 6)), d*10.5 + V((0, 0, 3.2)), d*16 + side*w + V((0, 0, 2.2)), d*21 + side*w*2 + V((0, 0, .6)), d*25 + side*w*2.4 + V((0, 0, -1.6))]
    rad = [2.9, 2.3, 1.7, 1.2, .5]
    limb(pts, rad, BARK, 7)
    moss(pts, rad, [(.25, .7)])
for i in range(7):                                                  # Musgo que sube por el tronco.
    a = i*tau/7 + .25*sin(i*3)
    z0, z1 = 1 + 2*(i % 3), 9 + 3.4*(i % 3)
    ps = []
    for j in range(5):
        z = z0 + (z1 - z0)*j/4
        k = 10.4 - z*.36 if z < 9 else 7.1
        ps.append(V((cos(a + .1*sin(j*2))*k, sin(a + .1*sin(j*2))*k, z)))
    limb(ps, [.5, 1.25, 1.1, .8, .2], [MOSSDEEP, MOSS][i % 2], 6)

hang = []
for i in range(8):
    a = i*tau/8 + .22
    d, side = V((cos(a), sin(a), 0)), V((-sin(a), cos(a), 0))
    w = 2.2*(-1)**i
    up = 2.4*(i % 2)
    pts = [d*2.5 + V((0, 0, 20)), d*8.5 + V((0, 0, 26.5 + up*.4)), d*17 + side*w + V((0, 0, 29.5 + up)), d*25 + side*w*.4 + V((0, 0, 32 + up)), d*31 + V((0, 0, 32.5 + up*1.4))]
    limb(pts, [3.5, 2.6, 1.7, 1, .4], [BARK, BARKLIGHT][i % 2], 8)
    moss(pts, [3.5, 2.6, 1.7, 1, .4], [(.22, .6)])
    hang += [(along(pts, .62), i), (along(pts, .86), i)]
    for s in (-1, 1):
        q = [along(pts, .42), along(pts, .6) + side*s*4 + V((0, 0, -.6)), along(pts, .8) + side*s*7.5 + V((0, 0, .4 + s))]
        limb(q, [1.25, .85, .3], TWIG, 6)
        hang.append((along(q, .8), i))
save('TroncoMagico', 0)

# Copa en nubes: oscura y azulada por debajo, dorada arriba.
def cloud(n, r, z, s, cols, off=0):
    for i in range(n):
        a = i*tau/n + off
        k = 1 + .1*sin(i*2.7)
        ball((cos(a)*r*k, sin(a)*r*k, z + 1.3*sin(i*1.9)), (s[0]*k, s[0]*k, s[1]), cols[i % len(cols)], 9)
cloud(13, 29.5, 35.5, (6.2, 4.2), [LEAFDEEP, LEAF, LEAFTEAL, LEAFLIGHT], .1)
cloud(10, 23, 41, (8.8, 6), [LEAFTEAL, LEAF], .3)
cloud(7, 14, 46.5, (9.2, 6.2), [LEAF, LEAFLIGHT])
cloud(4, 6.5, 51.5, (8.4, 5.6), [LEAFLIGHT, LEAFGOLD], .5)
ball((0, 0, 38), (15, 15, 4), LEAFDEEP, 10)
for i in range(46):                                                 # Hojas sueltas en el borde de la copa.
    a = i*2.4
    r, z, t = [(34.5, 35.5, 2.2), (31, 40.5, 1.9), (22, 47.3, 1.7)][i % 3]
    leaf((cos(a)*r, sin(a)*r, z + sin(i*1.7)), a, t + .3*sin(i), (2.8, 1), [LEAFLIGHT, LEAF, LEAFGOLD][i % 3])
for i in range(14):                                                 # Lianas con hojas.
    a = i*2.4 + .5
    r = 21 + 9*((i*.37) % 1)
    low = 24 + 6*((i*.61) % 1)
    p = [(cos(a)*r, sin(a)*r, 36), (cos(a)*r + .5, sin(a)*r, (36 + low)/2), (cos(a)*r, sin(a)*r, low)]
    limb(p, [.2, .16, .08], VINE, 3)
    for j in range(5):
        leaf(along(p, .25 + j*.18), a + j*2.1, 2.1, (1.5, .5), [LEAFLIGHT, MOSS][j % 2])
save('CopaMagica', 0)

# Fruto de luz: cáliz con su liana (5 de alto) y gema facetada que se tiñe.
limb([(0, 0, 0), (.12, 0, 2.5), (0, 0, 5)], [.11, .09, .09], VINE, 4)
for i in range(5):
    leaf((0, 0, .1), i*tau/5, 2.05, (1.25, .42), [LEAF, MOSS][i % 2])
leaf((.08, 0, 2.7), 1, 1.2, (.9, .3), LEAFLIGHT)
leaf((.08, 0, 3.6), 4, 1.2, (.9, .3), LEAFLIGHT)
save('CalizOrbe', 60)
rings((0, 0, 0), [(-1, .3), (-.55, .82), (.1, 1), (.65, .74), (1, .28)], 7, IVORY)
flat[:] = [True]*len(flat)
save('GemaOrbe', 60, 0, True)

# Hongo de 10 de alto en cuatro mallas alineadas: tallo, sombrero, láminas y motas.
limb([(.5, 0, -.8), (.25, 0, 2), (-.05, 0, 5), (0, 0, 8)], [1.25, .95, .72, .8], IVORY, 9)
rings((0, 0, 5.4), [(0, 1.45), (.5, 1.2), (1.1, .72)], 9, IVORYDARK)
save('HongoTallo', 74)
dome = [(6.75, 4.75), (7.05, 5), (8.2, 4.35), (9.3, 2.9), (9.95, 1.2)]
rings((0, 0, 0), dome, 14, IVORY)
save('HongoSombrero', 74, 0, True)
start = len(vs)
for j, (z, r) in enumerate([(7.7, .6), (6.85, 3), (6.7, 4.65)]):    # Pliegues radiales bajo el sombrero.
    for i in range(24):
        a = i*tau/24
        vs.append(V((cos(a)*r, sin(a)*r, z + (.16 if i % 2 else -.12)*(j > 0))))
        add_uv(IVORY, j/2)
        if j:
            b, q = start + j*24, (i + 1) % 24
            fs.append([b - 24 + i, b + i, b + q, b - 24 + q])
            flat.append(True)
fs.append(list(range(start, start + 24)))
flat.append(True)
save('HongoLaminas', 74, 0, True)
for i in range(11):
    a = i*2.4
    t = [.3, .62, .88][i % 3]
    p, q = along([(z, r, 0) for z, r in dome[1:]], t), along([(z, r, 0) for z, r in dome[1:]], min(1, t + .1))
    nrm = V((q.x - p.x, p.y - q.y, 0))
    disc((cos(a)*p.y, sin(a)*p.y, p.x), (cos(a)*nrm.x, sin(a)*nrm.x, nrm.y), [.5, .72, .36][i % 3]*(1.1 - .2*(i % 2)), .13, IVORY, 5)
save('HongoMotas', 74, 0, True)

# Roca de Flora: asiento plano con musgo.
rings((0, 0, 0), [(-2, 7.6), (1.2, 7.8), (4, 6.6), (5.6, 4.8)], 10, STONE, (1, .72, 1), None, .2)
flat[:] = [True]*len(flat)
rings((-5.4, 3, 0), [(-2, 3.4), (1, 3.3), (2.3, 2)], 7, STONELIGHT)
rings((.1, .1, 5.1), [(0, 5.3), (.55, 5), (.95, 3.4)], 11, MOSS, (1, .72, 1), None, .2)
for i in range(7):
    a = i*tau/7 + .3
    disc((cos(a)*5.9, sin(a)*4.3, 4.3 - .5*(i % 2)), (cos(a), sin(a), 1.4), 1.5 + .3*(i % 3), .35, [MOSSDEEP, MOSSLIGHT, MOSS][i % 3], 7)
save('RocaMusgo', 92)

# Tronco caído en arco, con musgo y una rama rota.
pts = [(-11, 0, -1.4), (-7, .6, 1.3), (-1, 0, 2.7), (5, -.8, 1.9), (11, 0, -1.6)]
limb(pts, [1.9, 1.75, 1.6, 1.3, .7], BARK, 9)
limb([(1, -.2, 2.8), (2.6, -1.2, 5), (2.4, -2.4, 6.4)], [.75, .5, .25], TWIG, 6)
limb([(-5, .4, 2), (-6.4, 1.8, 3.8)], [.6, .25], TWIG, 5)
moss(pts, [1.9, 1.75, 1.6, 1.3, .7], [(.08, .44), (.52, .86)])
save('TroncoCaido', 118)

# Nenúfares: hoja con muesca y otra con flor.
def pad(x, y, r, turn, c):
    s0 = len(vs)
    n = 11
    for z, k in ((0, .96), (.14, 1)):
        for i in range(n):
            a = turn + .32 + i*(tau - .64)/(n - 1)
            vs.append(V((x + cos(a)*r*k, y + sin(a)*r*k, z)))
            add_uv(c, .8 if i % 2 else .4)
        vs.append(V((x, y, z)))
        add_uv(c, .1)
    m = n + 1
    fs.append([s0 + i for i in reversed(range(m))])
    fs.extend([s0 + m + n, s0 + m + i, s0 + m + i + 1] for i in range(n - 1))
    fs.extend([s0 + i, s0 + (i + 1) % m, s0 + m + (i + 1) % m, s0 + m + i] for i in range(m))
    flat.extend([True]*(1 + n - 1 + m))
pad(0, 0, 2.2, .4, LILY)
pad(3.1, 1.3, 1.4, 2.5, LILYLIGHT)
pad(1.2, -2.8, 1.1, 4.4, LILY)
save('Nenufar', 138)
pad(0, 0, 2.3, 1, LILY)
for k, (n, tilt, l, c) in enumerate([(8, 1.15, 1.7, PETALPINK), (7, .7, 1.55, PETAL), (4, .25, 1.2, PETAL)]):
    for i in range(n):
        leaf((0, 0, .15), i*tau/n + k*.3, tilt, (l, .42), c)
ball((0, 0, .8), (.35, .35, .4), YOLK, 6)
save('NenufarFlor', 146)

for i in range(9):                                                  # Helecho.
    a = i*tau/9 + .2*(i % 2)
    d = V((cos(a), sin(a), 0))
    h = 2.7 + .8*(i % 3)
    p = [(0, 0, 0), d*1.5 + V((0, 0, h*.8)), d*3.6 + V((0, 0, h*.62))]
    limb(p, [.13, .09, .04], VINE, 3)
    for j in range(3):
        for s in (-1, 1):
            leaf(along(p, .45 + j*.22), a + s*1.15, 1.35, (1.7 - .35*j, .34), [LEAFTEAL, LEAF, LEAFLIGHT][(i + j) % 3])
save('Helecho', 156)
for i in range(9):                                                  # Juncos.
    a = i*2.4
    leaf((cos(a)*.7, sin(a)*.7, 0), a, .1 + .22*(i % 3), (4.6 + (i*1.3) % 2, .2), [REED, LEAFLIGHT][i % 2])
for i in range(2):
    limb([(.4 - i, .3*i, 0), (.6 - 1.5*i, .3, 5)], [.09, .07], REED, 3)
    rings((.6 - 1.5*i, .3, 4.7), [(0, .22), (.15, .3), (1.5, .26)], 6, TWIG)
save('Juncos', 164)

# Árbol antiguo que enmarca el claro: tronco torcido, raíces abiertas y copa sombría.
limb([(0, 0, -1.5), (.9, 0, 6), (-.7, .5, 14), (1, 0, 22), (.4, 0, 30)], [3.2, 2.2, 1.8, 1.5, 1], BARKDEEP, 9)
for i in range(5):
    a = i*tau/5 + .4
    limb([(cos(a)*1.4, sin(a)*1.4, 3.4), (cos(a)*3.8, sin(a)*3.8, 1.2), (cos(a)*6.4, sin(a)*6.4, -1.4)], [1.4, .95, .4], BARKDEEP, 5)
for i in range(4):
    a = i*tau/4 + .9
    limb([(0, .2, 17 + i), (cos(a)*5, sin(a)*5, 23 + i), (cos(a)*9.5, sin(a)*9.5, 27 + i)], [1.1, .7, .3], BARKDEEP, 5)
disc((1.2, 1.6, 7), (.5, 1, .2), 1.6, .35, MOSSDEEP, 7)
disc((-1.6, -.8, 12), (-1, -.5, .2), 1.4, .35, MOSS, 7)
for i in range(7):
    a = i*tau/7
    ball((cos(a)*8.6, sin(a)*8.4, 28 + 1.6*sin(i*2.1)), (6, 5.8, 4.6), [SHADE, LEAFDEEP, LEAFTEAL][i % 3], 8)
for i in range(4):
    a = i*tau/4 + .4
    ball((cos(a)*4.4, sin(a)*4.4, 33.5), (6, 6, 4.6), [LEAFTEAL, LEAFDEEP][i % 2], 8)
ball((0, 0, 38), (5, 5, 3.6), LEAF, 8)
save('ArbolAntiguo', -75)

# Puntos de los que cuelgan los frutos, ya en ejes de Roblox (x, alto, -y).
catalog['_colgantes'] = [[round(p.x, 2), round(p.z, 2), round(-p.y, 2), i] for p, i in hang]
bpy.ops.wm.save_as_mainfile(filepath=str(root/'Magico.blend'), compress=True)
bpy.ops.export_scene.gltf(filepath=str(out/'Magico.glb'), export_format='GLB', export_yup=True,
                          export_cameras=False, export_lights=False)
(out/'Magico.json').write_text(json.dumps(catalog, indent=1) + '\n')
for k, v in catalog.items():
    print('CATALOGO', k, v if k[0] != '_' else len(v))

# Vista previa: el claro montado como en la referencia.
def glow(name, rgb, power):
    m = material(name)
    sh = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    sh.inputs['Base Color'].default_value = (*rgb, 1)
    sh.inputs['Emission Color'].default_value = (*rgb, 1)
    sh.inputs['Emission Strength'].default_value = power
    return m
def put(name, p, s=1, turn=0, m=None):
    o = bpy.data.objects[name].copy()
    scene.collection.objects.link(o)
    o.location, o.scale, o.rotation_euler = V(p)*.28, (s, s, s) if isinstance(s, (int, float)) else s, (0, 0, turn)
    if m:
        o.data = o.data.copy()
        o.data.materials[0] = m
    return o
for o in [o for o in scene.objects if o.name not in ('TroncoMagico', 'CopaMagica')]:
    o.hide_render = True
def show(*a, **k):
    put(*a, **k).hide_render = False
tints = [glow('Verde', (.1, .8, .12), 1.1), glow('Ambar', (1, .4, .04), 1.3), glow('Rosa', (1, .16, .4), 1.1), glow('Azul', (.05, .45, 1), 1.2), glow('Violeta', (.35, .12, 1), 1.2)]
for k, (p, i) in enumerate(hang):
    s = [1.5, .9, 1.1, .75][k % 4]
    drop = [5, 3, 7, 4][(k + i) % 4]
    show('CalizOrbe', (p.x, p.y, p.z - drop), (s*.8, s*.8, drop/5))
    show('GemaOrbe', (p.x, p.y, p.z - drop - s), (s, s, s*1.15), 0, tints[k % 5])
caps = [(.02, .3, .25), (.12, .1, .5), (.5, .05, .18), (.6, .2, .05)]
for x, y, s, c in [(38, 27, 1.7, 0), (45, 22, 1, 2), (34, 32, 1.1, 1), (40, -27, 1.6, 1), (47, -23, 1, 2), (33, -31, 1.1, 3), (13, 17, .55, 3), (10, -18, .6, 1), (48, 26, .5, 3), (50, -26, .5, 3)]:
    show('HongoTallo', (x, y, 0), s)
    show('HongoSombrero', (x, y, 0), s, 0, glow('Sombrero', caps[c], .12))
    show('HongoLaminas', (x, y, 0), s, 0, glow('Laminas', [(.2, .9, .8), (1, .75, .4)][c % 2], 1.2))
    show('HongoMotas', (x, y, 0), s, 0, glow('Motas', [(.4, 1, .8), (.8, .8, 1)][c % 2], .8))
show('RocaMusgo', (45, -10, -1.5), .9, .5)
show('TroncoCaido', (50, 9, -.6), .9, 1.9)
for x, y, t in [(35, 4, 0), (41, 1, 2), (31, -8, 4), (36, 13, 1)]:
    show('Nenufar', (x, y, -1.35), 1, t)
for x, y in [(39, 5), (38, -4)]:
    show('NenufarFlor', (x, y, -1.3), 1)
for x, y in [(44, 16), (28, 25), (30, -26), (52, 18), (52, -18)]:
    show('Helecho', (x, y, 0), 1.1, x)
for x, y in [(26, 20), (43, 13), (28, -21)]:
    show('Juncos', (x, y, -1), 1, x)
for x, y, s in [(-18, 48, 1.3), (-22, -48, 1.4), (12, 56, 1.1), (10, -58, 1.2), (-45, 20, 1.3), (-45, -18, 1.4)]:
    show('ArbolAntiguo', (x, y, 0), s, x)
bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 0, 0))
g = material('Prado')
next(n for n in g.node_tree.nodes if n.type == 'BSDF_PRINCIPLED').inputs['Base Color'].default_value = (.1, .22, .06, 1)
bpy.context.object.data.materials.append(g)
bpy.ops.mesh.primitive_cylinder_add(radius=1, depth=.02, vertices=40, location=(33*.28, 0, .0))
bpy.context.object.scale = (17*.28, 23*.28, 1)
w = material('Agua')
sh = next(n for n in w.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
sh.inputs['Base Color'].default_value = (.03, .3, .32, 1)
sh.inputs['Roughness'].default_value = .12
bpy.context.object.data.materials.append(w)
bpy.ops.object.light_add(type='SUN', location=(0, 0, 20))
sun = bpy.context.object
sun.rotation_euler = (.35, .5, .3)
sun.data.energy, sun.data.angle, sun.data.color = 2.6, .2, (1, .93, .75)
scene.world = bpy.data.worlds.new('Luz')
scene.world.use_nodes = True
next(n for n in scene.world.node_tree.nodes if n.type == 'BACKGROUND').inputs['Color'].default_value = (.13, .42, .4, 1)
bpy.ops.object.camera_add(location=V((86, 3, 15))*.28)
cam = bpy.context.object
cam.rotation_euler = (V((0, 0, 21))*.28 - cam.location).to_track_quat('-Z', 'Y').to_euler()
cam.data.lens = 28
scene.camera = cam
scene.render.engine = 'CYCLES'
scene.cycles.samples = 12
scene.cycles.use_denoising = True
scene.render.resolution_x, scene.render.resolution_y = 1200, 680
scene.render.filepath = str(root/'Magico.png')
bpy.ops.render.render(write_still=True)
