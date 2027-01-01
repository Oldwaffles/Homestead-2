"""The things you see up close: bevelled parts with their own painted texture (grain, worn edges, dirt in the corners).
blender --background --factory-startup --python heroes.py -- <addon data folder> <png folder> <icon folder> <name,name,...> [preview]
Coordinates are those of models.py: x right, y away from you, z up. Every part is made lying along x, then turned and moved."""
import bpy, bmesh, math, os, random, sys
from mathutils import Matrix, Vector, Euler, noise
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import models

DATA, PNG, ICONS, NAMES = sys.argv[sys.argv.index("--") + 1:][:4]
PREVIEW = "preview" in sys.argv
for q in (PNG, ICONS): os.makedirs(q, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
sc.render.engine = "CYCLES"
sc.cycles.use_denoising = False
rnd = random.Random(5)

# colour dark, colour light, worn edge colour, wear, shine, kind
MATS = {
    "pine": ((0.20, 0.12, 0.065), (0.43, 0.30, 0.18), (0.55, 0.42, 0.28), 0.5, 0.10, "wood"),
    "oak": ((0.13, 0.07, 0.035), (0.30, 0.175, 0.09), (0.45, 0.30, 0.17), 0.5, 0.12, "wood"),
    "grey": ((0.15, 0.115, 0.085), (0.34, 0.275, 0.205), (0.48, 0.38, 0.27), 0.45, 0.06, "wood"),
    "bark": ((0.035, 0.024, 0.017), (0.17, 0.12, 0.085), (0.24, 0.17, 0.12), 0.3, 0.03, "bark"),
    "steel": ((0.17, 0.175, 0.18), (0.30, 0.305, 0.31), (0.62, 0.62, 0.61), 0.9, 0.65, "metal"),
    "iron": ((0.045, 0.043, 0.042), (0.10, 0.095, 0.09), (0.36, 0.34, 0.32), 0.8, 0.45, "metal"),
    "rust": ((0.10, 0.032, 0.012), (0.27, 0.105, 0.04), (0.33, 0.27, 0.23), 0.6, 0.15, "metal"),
    "red": ((0.24, 0.02, 0.014), (0.36, 0.035, 0.022), (0.33, 0.31, 0.29), 0.8, 0.40, "paint"),
    "olive": ((0.06, 0.07, 0.028), (0.10, 0.112, 0.048), (0.30, 0.28, 0.25), 0.85, 0.32, "paint"),
    "blue": ((0.018, 0.05, 0.13), (0.03, 0.085, 0.20), (0.32, 0.31, 0.30), 0.7, 0.40, "paint"),
    "yellow": ((0.42, 0.24, 0.02), (0.58, 0.35, 0.035), (0.30, 0.28, 0.26), 0.5, 0.40, "paint"),
    "black": ((0.014, 0.014, 0.015), (0.03, 0.03, 0.032), (0.10, 0.10, 0.10), 0.5, 0.25, "plain"),
    "key": ((0.20, 0.20, 0.19), (0.27, 0.27, 0.26), (0.40, 0.40, 0.38), 0.5, 0.30, "plain"),
    "ink": ((0.008, 0.008, 0.009), (0.012, 0.012, 0.012), (0.02, 0.02, 0.02), 0.0, 0.10, "plain"),
    "screen": ((0.10, 0.15, 0.07), (0.13, 0.19, 0.09), (0.13, 0.19, 0.09), 0.0, 0.85, "plain"),
    "shut": ((0.42, 0.03, 0.015), (0.55, 0.045, 0.02), (0.55, 0.045, 0.02), 0.0, 0.85, "plain"),
    "open": ((0.05, 0.40, 0.07), (0.07, 0.52, 0.10), (0.07, 0.52, 0.10), 0.0, 0.85, "plain"),
    "green": ((0.02, 0.42, 0.05), (0.03, 0.55, 0.07), (0.03, 0.55, 0.07), 0.0, 0.8, "plain"),
    "go": ((0.02, 0.10, 0.035), (0.035, 0.16, 0.055), (0.30, 0.36, 0.30), 0.5, 0.30, "plain"),
    "lamp": ((0.50, 0.02, 0.01), (0.65, 0.03, 0.015), (0.65, 0.03, 0.015), 0.0, 0.8, "plain"),
    "board": ((0.012, 0.10, 0.04), (0.02, 0.15, 0.06), (0.10, 0.20, 0.10), 0.3, 0.45, "plain"),
    "copper": ((0.32, 0.12, 0.045), (0.55, 0.23, 0.09), (0.75, 0.42, 0.22), 0.5, 0.7, "metal"),
    "brass": ((0.30, 0.19, 0.05), (0.48, 0.33, 0.10), (0.68, 0.52, 0.22), 0.6, 0.7, "metal"),
    "rope": ((0.17, 0.115, 0.055), (0.38, 0.28, 0.15), (0.45, 0.35, 0.20), 0.3, 0.03, "rope"),
    "card": ((0.24, 0.165, 0.095), (0.34, 0.24, 0.145), (0.42, 0.33, 0.22), 0.6, 0.04, "plain"),
    "glass": ((0.05, 0.085, 0.06), (0.085, 0.13, 0.095), (0.20, 0.26, 0.21), 0.3, 0.95, "plain"),
    "stone": ((0.10, 0.10, 0.105), (0.24, 0.24, 0.235), (0.42, 0.42, 0.41), 0.9, 0.15, "stone"),
}


class Thing:
    def __init__(self):
        self.bm = bmesh.new()
        self.pc = self.bm.verts.layers.float_vector.new("pc")          # each part's own coordinates, so the grain follows the part
        self.mats = []

    def put(self, part, mat, at=(0, 0, 0), rot=(0, 0, 0), along=None):
        """rot: degrees round x, y, z, in that order. along: turns the part's own coordinates so that its length lies on x, for the grain."""
        if mat not in self.mats: self.mats.append(mat)
        i = self.mats.index(mat)
        off = Vector((rnd.uniform(-9, 9), 0, 0)) + (Vector((0, rnd.uniform(-0.12, 0.12), rnd.choice((-1, 1)) * rnd.uniform(0.02, 0.14))) if MATS[mat][5] == "wood" else Vector())
        m = Matrix.Translation(at) @ Euler([math.radians(a) for a in rot]).to_matrix().to_4x4()
        new = {}
        for v in part.verts:
            n = self.bm.verts.new(m @ v.co); n[self.pc] = (along @ v.co if along else v.co) + off; new[v] = n
        for f in part.faces:
            g = self.bm.faces.new([new[v] for v in f.verts]); g.material_index = i; g.smooth = True
        part.free()


def bev(bm, w, seg=1):
    if w > 0: bmesh.ops.bevel(bm, geom=[e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > 0.6], offset=w, segments=seg, profile=0.6, affect="EDGES", clamp_overlap=True)
    return bm


def box(x, y, z, b=0.004, seg=1, taper=1.0):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        k = taper if v.co.x > 0 else 1.0
        v.co = Vector((v.co.x * x, v.co.y * y * k, v.co.z * z * k))
    return bev(bm, min(b, x * 0.3, y * 0.3, z * 0.3), seg)


def plank(x, y, z):
    """A board that is not quite straight."""
    bm = box(x, y, z, 0.005)
    bend, tw = rnd.uniform(-0.004, 0.004), rnd.uniform(-0.01, 0.01)
    for v in bm.verts: v.co.z += bend * (1 - (2 * v.co.x / x) ** 2) + tw * v.co.y * v.co.x / x
    return bm


def cyl(r, l, seg=16, r2=None, b=0.0):
    bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r, radius2=r if r2 is None else r2, depth=l)
    bmesh.ops.rotate(bm, verts=bm.verts, matrix=Matrix.Rotation(math.pi / 2, 3, "Y"))
    return bev(bm, b)


def sweep(pts, r, seg=8, flat=1.0, close=False):
    """A tube through points. r: one radius, or one for each point. flat squashes it sideways."""
    bm = bmesh.new(); P = [Vector(p) for p in pts]; n = len(P); rs = r if isinstance(r, (list, tuple)) else [r] * n; rings, side = [], None
    for i, p in enumerate(P):
        d = ((P[(i + 1) % n] if close or i < n - 1 else p) - (P[i - 1] if close or i else p)).normalized()
        side = (side - d * side.dot(d)).normalized() if side else d.cross(Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((1, 0, 0))).normalized()
        up = side.cross(d)
        rings.append([bm.verts.new(p + side * math.cos(a) * rs[i] * flat + up * math.sin(a) * rs[i]) for a in (k * 2 * math.pi / seg for k in range(seg))])
    for i in range(n if close else n - 1):
        a, b = rings[i], rings[(i + 1) % n]
        for k in range(seg): bm.faces.new((a[k], a[(k + 1) % seg], b[(k + 1) % seg], b[k]))
    if not close: bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def ring(r, t, seg=16, s2=6, sx=1.0): return sweep([(math.cos(a) * r * sx, math.sin(a) * r, 0) for a in (k * 2 * math.pi / seg for k in range(seg))], t, s2, close=True)


def text(s, size, deep=0.0012):
    c = bpy.data.curves.new("t", "FONT"); c.body, c.size, c.extrude, c.align_x, c.align_y, c.resolution_u = s, size, deep, "CENTER", "CENTER", 2
    o = bpy.data.objects.new("t", c); sc.collection.objects.link(o)
    me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); bm = bmesh.new(); bm.from_mesh(me)
    bpy.data.objects.remove(o)
    return bm


def screw(t, at, r=0.005, rot=(0, 0, 90), mat="steel"):
    t.put(cyl(r, r * 0.8, 8, b=r * 0.2), mat, at, rot)


# ------------------------------------------------------------------ the things
def workbench():
    t = Thing()
    for i in range(4): t.put(plank(1.9 + rnd.uniform(-0.015, 0.015), 0.192, 0.07), "pine", (rnd.uniform(-0.006, 0.006), -0.3 + i * 0.2, 0.86))
    for x in (-0.86, 0.86):
        for y in (-0.32, 0.32):
            t.put(box(0.83, 0.1, 0.1, 0.008), "oak", (x, y, 0.415), (0, 90, 0))
            for z in (0.72, 0.17): screw(t, (x, y + math.copysign(0.054, y), z), 0.014, (0, 0, 90), "iron")
        t.put(box(0.6, 0.05, 0.1), "oak", (x, 0, 0.17), (0, 0, 90)); t.put(box(0.6, 0.05, 0.12), "oak", (x, 0, 0.75), (0, 0, 90))
        t.put(box(0.62, 0.035, 0.07), "grey", (x * 1.035, 0, 0.46), (0, 40 if x > 0 else -40, 90))
    for y in (-0.34, 0.34): t.put(box(1.64, 0.045, 0.14), "oak", (0, y, 0.745))
    for i in range(4): t.put(plank(1.78, 0.145, 0.028), "grey", (0, -0.24 + i * 0.158, 0.235))
    # a drawer
    t.put(box(0.5, 0.03, 0.125, 0.006), "pine", (0.38, -0.372, 0.748)); t.put(sweep([(-0.06, 0, 0), (-0.05, -0.03, 0), (0.05, -0.03, 0), (0.06, 0, 0)], 0.007, 8), "iron", (0.38, -0.386, 0.748))
    # the tool board
    for i in range(5): t.put(plank(1.9, 0.153, 0.028), "grey" if i % 2 else "pine", (0, 0.385, 0.985 + i * 0.158), (90, 0, 0))
    for x in (-0.8, 0.8): t.put(box(0.95, 0.08, 0.035), "oak", (x, 0.417, 1.24), (0, 90, 0))
    t.put(box(1.94, 0.15, 0.025), "oak", (0, 0.33, 1.785))
    for x in (-0.7, 0.7): t.put(sweep([(0, 0, 0), (0, -0.02, -0.03), (0, -0.09, -0.07)][::-1] + [(0, 0, -0.1)], 0.008, 6), "iron", (x, 0.365, 1.772))
    # jars, a tin and a box on the shelf
    for x, r, h, a in ((-0.62, 0.042, 0.11, "glass"), (-0.5, 0.036, 0.09, "glass"), (-0.4, 0.042, 0.12, "glass")):
        t.put(cyl(r, h, 14, b=0.008), a, (x, 0.33, 1.798 + h / 2), (0, 90, 0)); t.put(cyl(r * 0.9, 0.018, 14, b=0.003), "brass", (x, 0.33, 1.806 + h), (0, 90, 0))
    t.put(cyl(0.062, 0.13, 18, b=0.003), "blue", (0.2, 0.33, 1.863), (0, 90, 0)); t.put(cyl(0.065, 0.012, 18, b=0.003), "steel", (0.2, 0.33, 1.925), (0, 90, 0)); t.put(ring(0.06, 0.0025, 16, 4), "steel", (0.2, 0.31, 1.88), (75, 0, 0))
    t.put(box(0.2, 0.11, 0.09, 0.003), "card", (0.5, 0.33, 1.843), (0, 0, 8)); t.put(box(0.16, 0.1, 0.06, 0.003), "card", (0.5, 0.33, 1.918), (0, 0, -6))
    # vice
    v = (-0.66, -0.37)
    t.put(box(0.17, 0.17, 0.035, 0.008), "blue", (v[0], v[1] + 0.05, 0.912)); t.put(box(0.10, 0.12, 0.07, 0.012), "blue", (v[0], v[1] + 0.05, 0.955))
    t.put(box(0.17, 0.045, 0.075, 0.01), "blue", (v[0], v[1] + 0.03, 1.01)); t.put(box(0.17, 0.045, 0.075, 0.01), "blue", (v[0], v[1] - 0.06, 1.01))
    for y in (0.004, -0.034): t.put(box(0.16, 0.008, 0.035, 0.002), "steel", (v[0], v[1] + y, 1.03))
    t.put(box(0.2, 0.06, 0.05, 0.008), "iron", (v[0], v[1] - 0.02, 0.965), (0, 0, 90)); t.put(cyl(0.014, 0.16, 12), "steel", (v[0], v[1] - 0.13, 0.965), (0, 0, 90))
    t.put(cyl(0.022, 0.03, 12, b=0.004), "steel", (v[0], v[1] - 0.2, 0.965), (0, 0, 90)); t.put(cyl(0.007, 0.2, 8), "steel", (v[0], v[1] - 0.2, 0.965), (0, 25, 0))
    for s in (-1, 1): t.put(cyl(0.012, 0.018, 10, b=0.004), "steel", (v[0] + s * 0.1 * math.cos(math.radians(25)), v[1] - 0.2, 0.965 - s * 0.1 * math.sin(math.radians(25))), (0, 25, 0))
    # tools on the board: hammer, saw, spanners, screwdrivers, rope
    y = 0.355
    t.put(sweep([(-0.15, 0, 0), (-0.05, 0, 0), (0.05, 0, 0), (0.16, 0, 0)], [0.017, 0.015, 0.012, 0.012], 10, 0.7), "oak", (-0.62, y, 1.38), (0, 90, 0))
    t.put(box(0.05, 0.034, 0.034, 0.005), "steel", (-0.585, y, 1.55)); t.put(cyl(0.019, 0.025, 12, b=0.003), "steel", (-0.548, y, 1.55)); t.put(sweep([(0, 0, 0), (-0.04, 0, 0.004), (-0.075, 0, -0.018)], [0.015, 0.012, 0.004], 8, 1.2), "steel", (-0.605, y, 1.55))
    s = bmesh.new(); pts = [(-0.24, -0.02), (0.21, -0.055), (0.21, 0.055), (-0.24, 0.03)]
    lo = [s.verts.new((a, b, -0.0012)) for a, b in pts]; hi = [s.verts.new((a, b, 0.0012)) for a, b in pts]
    s.faces.new(lo[::-1]); s.faces.new(hi)
    for i in range(4): s.faces.new((lo[i], lo[(i + 1) % 4], hi[(i + 1) % 4], hi[i]))
    t.put(s, "steel", (-0.12, y + 0.004, 1.5), (90, 0, 0))
    t.put(sweep([(0.0, 0, -0.055), (0.05, 0, -0.06), (0.085, 0, -0.03), (0.075, 0, 0.03), (0.03, 0, 0.06), (-0.01, 0, 0.05), (0.005, 0, 0)], 0.014, 8, 0.75, close=True), "oak", (0.12, y, 1.5))
    for i, (x, l) in enumerate(((0.38, 0.2), (0.45, 0.17), (0.52, 0.145), (0.58, 0.12))):
        t.put(box(l, 0.016, 0.006, 0.002), "steel", (x, y + 0.008, 1.62 - l / 2), (0, 90, 90)); t.put(ring(0.014, 0.0045, 10, 5), "steel", (x, y + 0.008, 1.62), (90, 0, 0)); t.put(ring(0.013, 0.005, 9, 5), "steel", (x, y + 0.008, 1.62 - l), (90, 0, 0))
    for x, c in ((0.68, "red"), (0.73, "yellow"), (0.78, "black")):
        t.put(cyl(0.013, 0.09, 8, b=0.004), c, (x, y, 1.56), (0, 90, 0)); t.put(cyl(0.0035, 0.11, 6), "steel", (x, y, 1.46), (0, 90, 0))
    for k in range(4): t.put(ring(0.085 + 0.004 * (k % 2), 0.009, 20, 6), "rope", (0.38 + 0.004 * k, y - 0.006 * k + 0.008, 1.2), (90, 6 * k, 0))
    t.put(box(0.03, 0.05, 0.012, 0.002), "iron", (0.38, y, 1.29))
    # on the top: a half-sawn board, a mallet, a pencil. underneath: a toolbox, a bucket, offcuts
    t.put(plank(0.75, 0.16, 0.026), "pine", (0.28, -0.12, 0.91), (0, 0, 7)); t.put(cyl(0.004, 0.17, 6), "yellow", (0.25, -0.13, 0.927), (0, 0, 40))
    t.put(cyl(0.045, 0.13, 14, b=0.006), "oak", (0.8, -0.1, 0.942), (0, 0, 70)); t.put(cyl(0.014, 0.24, 10), "pine", (0.67, -0.055, 0.942), (0, 0, 160))
    t.put(box(0.46, 0.2, 0.17, 0.01), "red", (-0.45, 0, 0.336)); t.put(box(0.47, 0.21, 0.02, 0.006), "red", (-0.45, 0, 0.405)); t.put(sweep([(-0.1, 0, 0), (-0.09, 0, 0.045), (0.09, 0, 0.045), (0.1, 0, 0)], 0.009, 8), "steel", (-0.45, 0, 0.415))
    for x in (-0.57, -0.33): t.put(box(0.03, 0.012, 0.05, 0.002), "steel", (x, -0.106, 0.39))
    t.put(cyl(0.1, 0.23, 18, 0.13, b=0.003), "steel", (0.1, 0.02, 0.365), (0, -90, 0)); t.put(ring(0.13, 0.006, 20, 6), "steel", (0.1, 0.02, 0.48)); t.put(sweep([(-0.13, 0, 0), (-0.09, -0.09, 0.02), (0, -0.135, 0.03), (0.09, -0.09, 0.02), (0.13, 0, 0)], 0.004, 6), "iron", (0.1, 0.02, 0.475))
    for i in range(6): t.put(plank(0.5 + rnd.uniform(-0.1, 0.05), 0.09, 0.035), ("pine", "grey", "oak")[i % 3], (0.58, -0.08 + 0.1 * (i % 2) + rnd.uniform(-0.02, 0.02), 0.268 + 0.037 * (i // 2)), (0, 0, rnd.uniform(-5, 5)))
    return t, 2048


def codelock(state=""):
    t = Thing()
    t.put(box(0.184, 0.114, 0.012, 0.004, 2), "steel", (0, 0.012, 0.092), (90, 90, 0))
    t.put(box(0.170, 0.098, 0.024, 0.008, 3), "black", (0, -0.002, 0.092), (90, 90, 0))
    for x in (-0.05, 0.05):
        for z in (0.008, 0.176): screw(t, (x, 0.0035, z), 0.0042)
    t.put(box(0.078, 0.004, 0.036, 0.0015), "steel", (0, -0.0145, 0.148)); t.put(box(0.068, 0.004, 0.027, 0.001), state or "screen", (0, -0.0162, 0.148))
    t.put(text({"shut": "LOCKED", "open": "OPEN"}.get(state, "* * * *"), 0.0165 if state else 0.019, 0.0006), "ink", (0, -0.0186, 0.145), (90, 0, 0))
    for i, c in enumerate("123456789*0#"):
        x, z = -0.027 + 0.027 * (i % 3), 0.108 - 0.0255 * (i // 3)
        t.put(box(0.0215, 0.008, 0.0195, 0.0028, 2), {"*": "red", "#": "go"}.get(c, "key"), (x, -0.0165, z)); t.put(text(c, 0.0145, 0.0005), "ink", (x, -0.0207, z), (90, 0, 0))
    for x, c in ((-0.036, "lamp"), (0.036, "green")): t.put(cyl(0.0032, 0.005, 10, b=0.001), c, (x, -0.0155, 0.1255 + 0.0445), (0, 0, 90))
    if state: return t, 1024                                                  # on a door: no bolt sticking out
    # the bolt that goes into the door frame
    t.put(box(0.05, 0.016, 0.034, 0.003), "steel", (0.07, 0.008, 0.092)); t.put(box(0.03, 0.01, 0.022, 0.002), "brass", (0.105, 0.008, 0.092))
    return t, 1024


def axe():
    """A stone lashed to a branch. The hand holds it at the origin; -x is where the barrel of a pistol would point."""
    t = Thing()
    c = Matrix.Translation((0.062, -0.022, -0.045)) @ Euler((math.radians(-16), math.radians(-24), 0)).to_matrix().to_4x4()
    spot = lambda x, y, z: tuple(c @ Vector((x, y, z)))
    n = 14
    pts = [spot(0.010 * math.sin(i * 0.9) - 0.012 * (i / n) ** 2, 0.005 * math.sin(i * 1.7), -0.16 + 0.60 * i / n) for i in range(n + 1)]
    t.put(sweep(pts, [0.0185 if i == 0 else 0.0155 + 0.0022 * math.sin(i * 2.1) for i in range(n + 1)], 10, 0.88), "oak", along=Matrix.Rotation(math.pi / 2, 4, "Y") @ c.inverted())
    t.put(sweep([spot(0.012, 0.0, 0.17), spot(0.026, 0.004, 0.182)], [0.009, 0.006], 7), "oak")
    # the stone: thick at the back, thin at the edge
    b = bmesh.new(); bmesh.ops.create_icosphere(b, subdivisions=3, radius=1.0)
    for v in b.verts:
        p = v.co.copy(); k = 0.5 - 0.5 * p.x                                  # 1 at the cutting edge
        q = Vector((p.x * 0.093 - 0.018, p.y * (0.030 - 0.026 * k ** 1.5), p.z * (0.040 + 0.026 * k)))
        q += 0.0085 * noise.cell_vector(q * 38 + Vector((3, 1, 7))) * (1 - 0.6 * k) - Vector((0.004, 0.004, 0.004)) * (1 - 0.6 * k)
        v.co = q
    bmesh.ops.dissolve_limit(b, angle_limit=0.16, verts=b.verts, edges=b.edges); bmesh.ops.triangulate(b, faces=b.faces)
    e = c.to_euler(); t.put(b, "stone", spot(-0.028, 0, 0.375), [math.degrees(a) for a in e])
    for s in (-1, 1):                                                         # crossed lashings, then turns round the handle
        for k in range(4):
            z = 0.352 + 0.014 * k
            loop = [(-0.052 * math.cos(a) - 0.018, 0.031 * math.sin(a), s * 0.032 * math.cos(a) + z) for a in (j * 2 * math.pi / 14 for j in range(14))]
            t.put(sweep([spot(*p) for p in loop], 0.0042, 6, close=True), "rope")
    for z0, n2 in ((0.312, 4), (0.425, 2), (-0.075, 11)):
        for k in range(n2):
            m = spot(-0.004, 0, z0 + 0.0082 * k); t.put(ring(0.0195, 0.0042, 14, 6), "rope", m, [math.degrees(a) for a in e])
    return t, 1024


def hammer():
    """A claw hammer with a rubber grip, held like the axe (Matt's choice: the handle must not come out of the top)."""
    t = Thing()
    c = Matrix.Translation((0.062, -0.022, -0.045)) @ Euler((math.radians(-16), math.radians(-24), 0)).to_matrix().to_4x4()
    spot = lambda x, y, z: tuple(c @ Vector((x, y, z)))
    e = [math.degrees(a) for a in c.to_euler()]; grain = Matrix.Rotation(math.pi / 2, 4, "Y") @ c.inverted()
    n = 12; z = 0.263
    thick = [0.0155 + 0.0035 * math.cos(i / n * 2 * math.pi) * (1 if i < n / 2 else 0.3) for i in range(n + 1)]
    t.put(sweep([spot(0, 0, -0.14 + 0.411 * i / n) for i in range(n + 1)], thick, 12, 0.85), "oak", along=grain)
    t.put(box(0.050, 0.030, 0.036, 0.005, 2), "steel", spot(0, 0, z), e)                                   # the eye
    t.put(cyl(0.0125, 0.040, 16), "steel", spot(-0.040, 0, z), e)
    t.put(cyl(0.0185, 0.022, 20, b=0.003), "steel", spot(-0.066, 0, z), e)                                 # the face
    for s in (-1, 1):                                                                                      # two claws, curving down
        t.put(sweep([spot(0.020 + 0.085 * u, s * (0.005 + 0.007 * u), z + 0.006 - 0.040 * u * u) for u in (0, 0.25, 0.5, 0.75, 1)], [0.0115, 0.0105, 0.009, 0.007, 0.0035], 8, 0.62), "steel")
    t.put(sweep([spot(0, 0, q) for q in (-0.143, -0.06, 0.035)], [0.0215, 0.0190, 0.0185], 14, 0.85), "black", along=grain)
    for k in range(7): t.put(ring(0.0190, 0.0022, 14, 6), "black", spot(0, 0, -0.12 + 0.022 * k), e)
    return t, 1024

def log():
    t = Thing(); n = 14; bm = bmesh.new(); rings = []
    for i in range(n + 1):
        x = -0.6 + 1.2 * i / n
        rings.append([bm.verts.new((x, *( (0.128 - 0.012 * i / n + 0.012 * noise.noise(Vector((x * 5, math.cos(a) * 2, math.sin(a) * 2))) + 0.005 * (k % 2)) * q + o for q, o in ((math.cos(a), 0.012 * math.sin(x * 3)), (math.sin(a), 0.0))))) for k, a in enumerate(j * 2 * math.pi / 18 for j in range(18))])
    for i in range(n):
        for k in range(18): bm.faces.new((rings[i][k], rings[i + 1][k], rings[i + 1][(k + 1) % 18], rings[i][(k + 1) % 18]))
    ends = [[v.co.copy() for v in rings[i]] for i in (0, n)]
    bm.faces.new(rings[0]); bm.faces.new(rings[-1][::-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    t.put(bm, "bark", (0, 0, 0.128))
    for e, x in zip(ends, (-0.002, 0.002)):
        b = bmesh.new(); mid = sum(e, Vector()) / len(e); vs = [b.verts.new(mid + (v - mid) * 0.90 + Vector((x, 0, 0))) for v in e]; b.faces.new(vs if x > 0 else vs[::-1]); t.put(b, "pine", (0, 0, 0.128))
    for x, a in ((-0.22, 50), (0.31, 140)): t.put(cyl(0.028, 0.09, 10, 0.021), "bark", (x, 0.11 * math.cos(math.radians(a)), 0.128 + 0.11 * math.sin(math.radians(a))), (0, -a if a < 90 else -a, 90 if a < 90 else 90));
    return t, 1024


def wrap(t, x, y, z0, z1, r=0.007, mat="rope"):
    """String round a bundle, with a knot."""
    a = [(x, -y, z0), (x, 0, z0 - 0.002), (x, y, z0), (x, y + 0.006, (z0 + z1) / 2), (x, y, z1), (x, 0, z1 + 0.004), (x, -y, z1), (x, -y - 0.006, (z0 + z1) / 2)]
    for d in (-0.008, 0.008): t.put(sweep([(p[0] + d, p[1], p[2]) for p in a], r, 6, close=True), mat)
    t.put(box(0.035, 0.028, 0.02, 0.007), mat, (x, 0.02, z1 + 0.012), (0, 0, 30))
    for s in (-1, 1): t.put(sweep([(x, 0.02, z1 + 0.012), (x + s * 0.03, 0.045, z1 + 0.014), (x + s * 0.035, 0.08, z1 + 0.006)], r * 0.8, 6), mat)


def planks():
    t = Thing()
    for i in range(6): t.put(plank(1.5 + rnd.uniform(-0.04, 0.03), 0.196, 0.034), ("pine", "pine", "grey")[i % 3], (rnd.uniform(-0.015, 0.015), -0.105 + 0.21 * (i % 2), 0.02 + 0.038 * (i // 2)), (0, 0, rnd.uniform(-0.8, 0.8)))
    for x in (-0.45, 0.45): wrap(t, x, 0.212, 0.0, 0.12)
    return t, 1024


def kit():
    t = Thing()
    for i in range(8): t.put(plank(1.2 + rnd.uniform(-0.05, 0.02), 0.148, 0.042), ("pine", "grey", "pine", "oak")[(i * 3) % 4], (rnd.uniform(-0.02, 0.02), -0.24 + 0.16 * (i % 4), 0.024 + 0.047 * (i // 4)), (0, 0, rnd.uniform(-0.8, 0.8)))
    for i in range(3): t.put(box(1.05, 0.07, 0.045, 0.005), "oak", (0.02 * i, -0.09 + 0.09 * i, 0.121), (0, 0, rnd.uniform(-2, 2)))
    for x in (-0.36, 0.36): wrap(t, x, 0.325, 0.0, 0.148, 0.009)
    t.put(box(0.17, 0.11, 0.07, 0.012, 2), "card", (0.06, 0.2, 0.132), (0, 0, 12)); t.put(ring(0.05, 0.006, 14, 6), "iron", (-0.1, 0.22, 0.104))
    return t, 1024


def nails():
    t = Thing()
    t.put(box(0.10, 0.07, 0.045, 0.002), "card", (-0.02, 0.035, 0.023), (0, 0, 14)); t.put(box(0.07, 0.0015, 0.024, 0), "red", (-0.012, -0.001, 0.024), (0, 0, 14))
    for i in range(18):
        a, x, y, z = rnd.uniform(0, 360), rnd.uniform(-0.05, 0.07), rnd.uniform(-0.065, -0.015), 0.004 + 0.0022 * (i // 4)
        l = 0.06; d = Vector((math.cos(math.radians(a)), math.sin(math.radians(a)), 0)); p = Vector((x, y, z))
        t.put(cyl(0.0019, l, 6), "steel", p, (0, 0, a)); t.put(cyl(0.0019, 0.008, 6, 0.0002), "steel", p + d * (l / 2 + 0.004), (0, 0, a)); t.put(cyl(0.0048, 0.0016, 8), "steel", p - d * l / 2, (0, 0, a))
    return t, 512


def scrap():
    t = Thing()
    def sheet(x, y, bend):
        bm = bmesh.new(); bmesh.ops.create_grid(bm, x_segments=7, y_segments=5, size=0.5)
        for v in bm.verts:
            u, w = v.co.x, v.co.y
            k = 1 + 0.16 * noise.noise(Vector((u * 7, w * 7, bend * 50)))
            v.co = Vector((u * x * k, w * y * k, bend * math.sin(u * 5) + 0.02 * noise.noise(Vector((u * 4, w * 4, bend * 90)))))
        r = bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.004); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        return bm
    t.put(sheet(0.46, 0.32, 0.02), "olive", (0, 0, 0.035), (4, 3, 8)); t.put(sheet(0.34, 0.24, -0.03), "rust", (-0.05, 0.05, 0.075), (-8, 6, -25)); t.put(sheet(0.24, 0.2, 0.035), "steel", (0.10, -0.05, 0.10), (12, -8, 40))
    t.put(cyl(0.02, 0.44, 12), "rust", (0, -0.09, 0.115), (0, -6, 24)); t.put(cyl(0.024, 0.03, 12, b=0.003), "iron", (0.19, -0.005, 0.138), (0, -6, 24))
    g = bmesh.new(); prof = [((0.062 if k % 4 in (0, 1) else 0.05) * math.cos(a), (0.062 if k % 4 in (0, 1) else 0.05) * math.sin(a)) for k, a in enumerate(j * 2 * math.pi / 40 for j in range(40))]
    lo, hi = [g.verts.new((x, y, -0.009)) for x, y in prof], [g.verts.new((x, y, 0.009)) for x, y in prof]
    li, hl = [g.verts.new((x * 0.018 / math.hypot(x, y), y * 0.018 / math.hypot(x, y), -0.009)) for x, y in prof], [g.verts.new((x * 0.018 / math.hypot(x, y), y * 0.018 / math.hypot(x, y), 0.009)) for x, y in prof]
    for k in range(40):
        j = (k + 1) % 40
        for f in ((lo[k], lo[j], hi[j], hi[k]), (hi[k], hi[j], hl[j], hl[k]), (hl[k], hl[j], li[j], li[k]), (li[k], li[j], lo[j], lo[k])): g.faces.new(f)
    t.put(g, "iron", (-0.12, -0.03, 0.128), (14, 10, 0))
    t.put(sweep([(0.022 * math.cos(a), 0.022 * math.sin(a), a * 0.0032) for a in (k * math.pi / 5 for k in range(56))], 0.0034, 5), "steel", (0.04, 0.10, 0.115), (80, 0, 35))
    for x, y in ((0.16, 0.09), (-0.17, 0.10)): t.put(cyl(0.014, 0.012, 6, b=0.001), "steel", (x, y, 0.068), (0, 80, 20))
    return t, 1024


def parts():
    t = Thing()
    t.put(box(0.17, 0.11, 0.003, 0.0005), "board", (0, 0, 0.012), (0, 3, 6))
    for x, y, w, h in ((-0.045, 0.02, 0.036, 0.016), (0.012, 0.022, 0.024, 0.024), (0.052, -0.022, 0.03, 0.012)):
        t.put(box(w, h, 0.006, 0.001), "black", (x, y, 0.017))
        for s in (-1, 1): t.put(box(w * 0.9, 0.003, 0.003, 0), "steel", (x, y + s * (h / 2 + 0.0015), 0.0146))
    for x, y, r in ((-0.06, -0.025, 0.009), (-0.036, -0.028, 0.009), (-0.012, -0.024, 0.0065)): t.put(cyl(r, 0.03, 14, b=0.0015), "blue", (x, y, 0.029), (0, 90, 0)); t.put(cyl(r * 0.8, 0.001, 12), "steel", (x, y, 0.0445), (0, 90, 0))
    for i in range(5): t.put(cyl(0.0028, 0.011, 8), ("yellow", "card", "red")[i % 3], (0.022 + 0.0095 * i, 0.0, 0.017), (0, 0, 90))
    for k in range(5): t.put(ring(0.028, 0.0045, 18, 6), "copper", (0.105, 0.05, 0.006 + 0.0075 * k))
    t.put(cyl(0.021, 0.04, 14), "black", (0.105, 0.05, 0.022), (0, 90, 0))
    t.put(box(0.05, 0.028, 0.045, 0.002), "yellow", (-0.105, 0.045, 0.024), (0, 0, 20));
    for x in (-0.115, -0.095): t.put(cyl(0.005, 0.006, 8), "brass", (x, 0.045 + (x + 0.105) * 0.36, 0.049), (0, 90, 0))
    for c, o in (("red", 0.0), ("black", 0.012)): t.put(sweep([(-0.115 + o * 1.6, 0.043 + o * 0.5, 0.052), (-0.12 + o, 0.0, 0.05), (-0.11, -0.05 - o, 0.006), (-0.05, -0.075 - o, 0.004), (0.03, -0.07 - o, 0.004), (0.06, -0.045, 0.014)], 0.0024, 6), c)
    return t, 512


def can():
    t = Thing()
    t.put(box(0.42, 0.155, 0.34, 0.03, 4), "olive", (0, 0, 0.215), (0, 90, 0))
    for y in (-1, 1):                                                          # the pressed cross and frame
        for a in (50, -50): t.put(box(0.36, 0.012, 0.022, 0.0055), "olive", (0, y * (0.0775 + a * 0.00001), 0.205), (0, a, 0))
        for x in (-0.135, 0.135): t.put(box(0.31, 0.012, 0.016, 0.005), "olive", (x, y * 0.0775, 0.205), (0, 90, 0))
        for z in (0.055, 0.355): t.put(box(0.28, 0.012, 0.016, 0.005), "olive", (0, y * 0.0769, z))
    for y in (-0.045, 0, 0.045): t.put(sweep([(-0.10, y, 0.415), (-0.095, y, 0.465), (-0.075, y, 0.478), (0.055, y, 0.478), (0.07, y, 0.462), (0.072, y, 0.415)], 0.0095, 8), "olive")
    t.put(cyl(0.032, 0.035, 16, b=0.004), "olive", (0.125, 0, 0.44), (0, 78, 0)); t.put(cyl(0.037, 0.018, 16, b=0.004), "steel", (0.13, 0, 0.463), (0, 78, 0)); t.put(box(0.05, 0.022, 0.008, 0.002), "steel", (0.152, 0, 0.452), (0, 60, 0))
    t.put(text("FUEL", 0.055, 0.0008), "yellow", (0, -0.0855, 0.29), (90, 0, 0))
    return t, 1024


def crate():
    t = Thing()
    for i in range(3):
        for s in (-1, 1): t.put(plank(1.18, 0.162, 0.028), ("pine", "grey")[(i + (s > 0)) % 2], (0, s * 0.36, 0.095 + i * 0.168), (90, 0, 0)); t.put(plank(0.69, 0.162, 0.028), ("grey", "pine")[(i + (s > 0)) % 2], (s * 0.585, 0, 0.095 + i * 0.168), (90, 0, 90))
    t.put(box(1.14, 0.69, 0.025), "grey", (0, 0, 0.03))
    for i in range(5): t.put(plank(1.24, 0.146, 0.034), ("pine", "grey", "pine")[i % 3], (0, -0.302 + i * 0.151, 0.54))
    for x in (-0.6, 0.6):
        for y in (-0.375, 0.375): t.put(box(0.5, 0.055, 0.055, 0.004), "oak", (x * 0.97, y * 0.99, 0.265), (0, 90, 0))
    for x in (-0.38, 0.38):
        t.put(box(0.77, 0.055, 0.006, 0.002), "iron", (x, 0, 0.560), (0, 0, 90))
        for s in (-1, 1):
            t.put(box(0.42, 0.055, 0.006, 0.002), "iron", (x, s * 0.378, 0.29), (90, 90, 0)); t.put(box(0.05, 0.055, 0.006, 0.002), "iron", (x, s * 0.388, 0.542), (90, 90, 0))
            for z in (0.13, 0.27, 0.41): screw(t, (x, s * 0.382, z), 0.009, (0, 0, 90), "iron")
        for y in (-0.24, 0, 0.24): screw(t, (x, y, 0.565), 0.009, (0, 90, 0), "iron")
    t.put(box(0.15, 0.09, 0.008, 0.002), "iron", (0, -0.392, 0.47), (90, 90, 0)); t.put(ring(0.022, 0.006, 14, 6), "steel", (0, -0.408, 0.425), (90, 0, 0)); t.put(box(0.05, 0.02, 0.045, 0.006), "brass", (0, -0.412, 0.385))
    for s in (-1, 1): t.put(sweep([(s * 0.60, -0.13, 0.42), (s * 0.635, -0.11, 0.37), (s * 0.645, 0, 0.335), (s * 0.635, 0.11, 0.37), (s * 0.60, 0.13, 0.42)], 0.014, 8), "rope")
    return t, 2048


THINGS = {"hs_workbench": workbench, "hs_codelock": codelock, "hs_lock_shut": lambda: codelock("shut"), "hs_lock_open": lambda: codelock("open"), "hs_axe": axe, "hs_log": log, "hs_planks": planks, "hs_kit": kit, "hs_nails": nails, "hs_scrap": scrap, "hs_parts": parts, "hs_can": can, "hs_crate": crate, "hs_hammer": hammer}


# ------------------------------------------------------------------ paint
def shader(name):
    dark, light, worn, wear, shine, kind = MATS[name]
    m = bpy.data.materials.new(name); m.use_nodes = True
    T = m.node_tree; N, K = T.nodes, T.links; N.clear()
    def node(kind_, **kw):
        n = N.new(kind_)
        for k, v in kw.items():
            if k.startswith("i_"): n.inputs[int(k[2:]) if k[2:].isdigit() else k[2:]].default_value = v
            else: setattr(n, k, v)
        return n
    def math_(op, a, b=0.0, clamp=False):
        n = node("ShaderNodeMath", operation=op, use_clamp=clamp)
        for i, v in enumerate((a, b)):
            if hasattr(v, "links"): K.new(v, n.inputs[i])
            else: n.inputs[i].default_value = v
        return n.outputs[0]
    def ramp(v, lo, hi):
        n = node("ShaderNodeMapRange"); K.new(v, n.inputs[0]); n.inputs[1].default_value, n.inputs[2].default_value = lo, hi
        return n.outputs[0]
    def blend(f, a, b):
        n = node("ShaderNodeMix", data_type="RGBA")
        for i, v in ((0, f), (6, a), (7, b)):
            if hasattr(v, "links"): K.new(v, n.inputs[i])
            else: n.inputs[i].default_value = v if i == 0 else (*v, 1)
        return n.outputs[2]
    pc = node("ShaderNodeAttribute", attribute_name="pc").outputs[1]
    def grain(scale, stretch=(1, 1, 1), detail=4):
        mp = node("ShaderNodeMapping"); mp.inputs[3].default_value = stretch; K.new(pc, mp.inputs[0])
        n = node("ShaderNodeTexNoise"); n.inputs["Scale"].default_value, n.inputs["Detail"].default_value = scale, detail; K.new(mp.outputs[0], n.inputs[0])
        return n.outputs[0]
    if kind == "wood":                                                         # growth rings round the middle of the tree, so the ends look right too
        sep = node("ShaderNodeSeparateXYZ"); K.new(pc, sep.inputs[0])
        r = math_("SQRT", math_("ADD", math_("POWER", math_("ABSOLUTE", sep.outputs[1]), 2), math_("POWER", math_("ABSOLUTE", sep.outputs[2]), 2)))
        rings = math_("SINE", math_("ADD", math_("MULTIPLY", r, 620), math_("MULTIPLY", grain(3, (0.5, 3, 3)), 26)))
        h = math_("ADD", math_("MULTIPLY", math_("ADD", math_("MULTIPLY", rings, 0.5), 0.5), 0.42), math_("ADD", math_("MULTIPLY", grain(1, (4, 160, 160), 3), 0.38), math_("MULTIPLY", grain(2, (1, 4, 4)), 0.22)))
        f, height, rough = ramp(h, 0.22, 0.78), h, 0.0009
    elif kind == "bark":
        a = math_("ABSOLUTE", math_("SUBTRACT", grain(9, (0.35, 1.6, 1.6), 5), 0.5)); f = ramp(a, 0.0, 0.13); height, rough = f, 0.010
    elif kind == "rope":
        w = node("ShaderNodeTexWave", bands_direction="DIAGONAL"); w.inputs["Scale"].default_value = 60; w.inputs["Distortion"].default_value = 1.5; K.new(pc, w.inputs[0]); f = ramp(math_("ADD", math_("MULTIPLY", w.outputs[1], 0.6), math_("MULTIPLY", grain(200), 0.4)), 0.1, 0.8); height, rough = f, 0.0015
    elif kind == "stone": f = ramp(math_("ADD", math_("MULTIPLY", grain(28, detail=6), 0.6), math_("MULTIPLY", grain(260), 0.4)), 0.3, 0.7); height, rough = f, 0.0015
    else: f = ramp(math_("ADD", math_("MULTIPLY", grain(14, detail=5), 0.6), math_("MULTIPLY", grain(150, (0.15, 1, 1)), 0.4)), 0.3, 0.7); height, rough = f, 0.0002
    col = blend(f, dark, light)
    if name in ("steel", "iron", "olive", "red", "blue"):                      # patches of rust
        rusty = ramp(grain(11, detail=6), 0.60, 0.70); rusty = math_("MULTIPLY", rusty, 0.55 if name in ("steel", "iron") else 0.4); col = blend(rusty, col, (0.13, 0.055, 0.024))
    # worn edges: where a rounded normal differs from the real one
    size = models_size[0]
    bv = node("ShaderNodeBevel", samples=6); bv.inputs[0].default_value = 0.0035 * size; ge = node("ShaderNodeNewGeometry")
    dot = node("ShaderNodeVectorMath", operation="DOT_PRODUCT"); K.new(bv.outputs[0], dot.inputs[0]); K.new(ge.outputs["Normal"], dot.inputs[1])
    ao = node("ShaderNodeAmbientOcclusion", samples=12); ao.inputs["Distance"].default_value = 0.10 * size
    edge = math_("MULTIPLY", ramp(dot.outputs[1], 0.995, 0.90), ramp(grain(30 / size, detail=5), 0.38, 0.58)); edge = math_("MULTIPLY", edge, math_("MULTIPLY", ramp(ao.outputs[1], 0.5, 0.9), wear))
    col = blend(edge, col, worn)
    dirt = math_("MULTIPLY", math_("SUBTRACT", 1.0, ramp(ao.outputs[1], 0.25, 0.95)), 0.75); col = blend(dirt, col, tuple(0.16 * c + 0.012 for c in dark))
    bump = node("ShaderNodeBump"); bump.inputs["Strength"].default_value = 1.0; bump.inputs["Distance"].default_value = rough; K.new(height, bump.inputs["Height"]); K.new(bv.outputs[0], bump.inputs["Normal"])
    em = node("ShaderNodeEmission"); em.name = "em"; bs = node("ShaderNodeBsdfPrincipled"); bs.name = "bs"; out = node("ShaderNodeOutputMaterial"); out.name = "out"
    K.new(col, bs.inputs["Base Color"]); K.new(bump.outputs[0], bs.inputs["Normal"]); bs.inputs["Roughness"].default_value = 0.85 - 0.6 * shine; bs.inputs["Metallic"].default_value = 0.0
    gloss = math_("MULTIPLY", math_("ADD", shine * 0.8, math_("MULTIPLY", edge, 0.35 if kind in ("metal", "paint") else 0.03)), math_("SUBTRACT", 1.0, dirt))
    cb = node("ShaderNodeCombineColor"); cb.inputs[0].default_value = 1.0; K.new(gloss, cb.inputs[1]); K.new(math_("ADD", math_("MULTIPLY", gloss, 0.6), 0.12), cb.inputs[2])
    dim = node("ShaderNodeVectorMath", operation="SCALE"); K.new(col, dim.inputs[0]); dim.inputs["Scale"].default_value = 0.5      # the game lights its world brightly and keeps its paint dark
    m["col"], m["spec"] = dim.name + "|0", cb.name + "|0"
    im = node("ShaderNodeTexImage"); im.name = "bake"; K.new(bs.outputs[0], out.inputs[0])
    return m


def bake(ob, name, res):
    sc.render.bake.margin = max(4, res // 128)
    for what, end, spc in (("col", "_co", "sRGB"), ("spec", "_smdi", "Non-Color"), ("nor", "_nohq", "Non-Color")):
        r = res if what != "spec" else res // 2
        img = bpy.data.images.new(name + end, r, r, alpha=False); img.colorspace_settings.name = spc
        for m in ob.data.materials:
            T = m.node_tree; T.nodes["bake"].image = img; T.nodes.active = T.nodes["bake"]
            if what == "nor": T.links.new(T.nodes["bs"].outputs[0], T.nodes["out"].inputs[0])
            else:
                n, i = m[what].split("|"); T.links.new(T.nodes[n].outputs[int(i)], T.nodes["em"].inputs[0]); T.links.new(T.nodes["em"].outputs[0], T.nodes["out"].inputs[0])
        sc.cycles.samples = 6 if what != "col" else 10
        if what == "nor": bpy.ops.object.bake(type="NORMAL", normal_space="TANGENT", normal_g="NEG_Y")
        else: bpy.ops.object.bake(type="EMIT")
        img.filepath_raw = os.path.join(PNG, name + end + ".png"); img.file_format = "PNG"; img.save()
    for m in ob.data.materials: T = m.node_tree; T.links.new(T.nodes["bs"].outputs[0], T.nodes["out"].inputs[0])


# ------------------------------------------------------------------ into the game's format
def lod(ob, res, keep, name):
    """One level of detail with real corner normals."""
    c = ob.copy(); c.data = ob.data.copy(); sc.collection.objects.link(c)
    if keep < 1: d = c.modifiers.new("d", "DECIMATE"); d.ratio = keep
    t = c.modifiers.new("t", "TRIANGULATE"); t.min_vertices = 5
    e = c.evaluated_get(bpy.context.evaluated_depsgraph_get()); me = e.to_mesh(); l = models.Lod(res)
    for v in me.vertices: l.point(v.co)
    uv, cn, seen = me.uv_layers[0].data, me.corner_normals, {}
    tex, mat = models.DATA + name + "_co.paa", models.DATA + name + ".rvmat"
    for p in me.polygons:
        row = []
        for i in p.loop_indices:
            n = cn[i].vector; k = (round(-n.x, 3), round(-n.z, 3), round(-n.y, 3))
            if k not in seen: seen[k] = len(l.N); l.N.append(k)
            row.append((me.loops[i].vertex_index, seen[k], uv[i].uv.x, 1 - uv[i].uv.y))
        l.F.append((row, tex, mat))
    e.to_mesh_clear(); bpy.data.objects.remove(c)
    return l


def rvmat(name):
    st = lambda n, tex: 'class Stage%d { texture = "%s"; uvSource = "tex"; class uvTransform { aside[] = {1,0,0}; up[] = {0,1,0}; dir[] = {0,0,0}; pos[] = {0,0,0}; }; };\n' % (n, tex)
    s = "ambient[] = {1,1,1,1};\ndiffuse[] = {1,1,1,1};\nforcedDiffuse[] = {0,0,0,0};\nemmisive[] = {0,0,0,1};\nspecular[] = {0.7,0.7,0.7,1};\nspecularPower = 70;\nPixelShaderID = \"Super\";\nVertexShaderID = \"Super\";\n"
    s += st(1, "hs\\main\\data\\" + name + "_nohq.paa") + st(2, "#(argb,8,8,3)color(0.5,0.5,0.5,0.5,DT)") + st(3, "#(argb,8,8,3)color(0,0,0,0,MC)") + st(4, "#(argb,8,8,3)color(1,1,1,1,AS)") + st(5, "hs\\main\\data\\" + name + "_smdi.paa")
    s += 'class Stage6 { texture = "#(ai,64,64,1)fresnel(1.6,0.9)"; uvSource = "none"; };\nclass Stage7 { texture = "a3\\data_f\\env_land_co.paa"; uvSource = "none"; };\n'
    open(os.path.join(DATA, name + ".rvmat"), "w").write(s)


def picture(ob, path, yaw, pitch, px, clear=True, roll=0):
    pts = [ob.matrix_world @ Vector(c) for c in ob.bound_box]; lo = Vector([min(p[i] for p in pts) for i in range(3)]); hi = Vector([max(p[i] for p in pts) for i in range(3)])
    a, b = math.radians(yaw), math.radians(pitch); at = (lo + hi) / 2; d = (hi - lo).length
    cam.location = at + d * 1.95 * Vector((math.sin(a) * math.cos(b), -math.cos(a) * math.cos(b), math.sin(b)))
    cam.rotation_euler = (at - cam.location).to_track_quat("-Z", "Y").to_euler(); cam.data.lens = 62; cam.data.clip_start = 0.01
    sc.render.film_transparent = clear; sc.render.resolution_x = sc.render.resolution_y = px; sc.cycles.samples = 32; sc.cycles.use_denoising = True
    sc.render.filepath = path; bpy.ops.render.render(write_still=True); sc.cycles.use_denoising = False


w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
bg = next(q for q in w.node_tree.nodes if q.type == "BACKGROUND"); bg.inputs[0].default_value = (0.75, 0.82, 0.95, 1); bg.inputs[1].default_value = 0.8
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sun.data.energy = 3.4; sun.rotation_euler = (math.radians(48), 0, math.radians(-28)); sc.collection.objects.link(sun)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
sc.view_settings.view_transform = "Standard"
base = {m.name: m for m in models.build()}
models_size = [1.0]
HELD = ("hs_axe", "hs_hammer")
for name in NAMES.split(","):
    thing, res = THINGS[name]()
    bmesh.ops.triangulate(thing.bm, faces=[f for f in thing.bm.faces if len(f.verts) > 4])
    me = bpy.data.meshes.new(name); thing.bm.to_mesh(me); thing.bm.free()
    ob = bpy.data.objects.new(name, me); sc.collection.objects.link(ob)
    models_size[0] = max(0.18, min(1.0, max(ob.dimensions) / 1.2))
    for k in thing.mats: me.materials.append(shader(k))
    bpy.ops.object.select_all(action="DESELECT"); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(35))
    ws = ob.modifiers.new("wn", "WEIGHTED_NORMAL"); ws.keep_sharp = True; bpy.ops.object.modifier_apply(modifier="wn")
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.0025); bpy.ops.object.mode_set(mode="OBJECT")
    n = len(me.polygons)
    flat = name in ("hs_log", "hs_planks", "hs_kit", "hs_nails", "hs_scrap", "hs_parts")
    if PREVIEW: picture(ob, os.path.join(ICONS, name + "_look.png"), 90 - 65 if name not in HELD else 8, 34 if flat else 14, 560, False); print("LOOK", name, n); bpy.data.objects.remove(ob); continue
    bake(ob, name, res); rvmat(name)
    m = base[name]
    m.baked = [lod(ob, 1.0, 1.0, name), lod(ob, 3.0, 0.45, name), lod(ob, 6.0, 0.16, name)]
    m.save(DATA)
    picture(ob, os.path.join(ICONS, name + "_ca.png"), 25 if name not in HELD else 0, 34 if flat else 14 if name not in HELD else 0, 256)
    print("HERO", name, n, "faces")
    bpy.data.objects.remove(ob)
print("HEROES done")
