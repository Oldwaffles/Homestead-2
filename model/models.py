"""Write every Homestead model (.p3d source files) and model.cfg.
python models.py <addon folder>       also used by icons.py for the pictures

Here x is right, y is forward (outside), z is up, in metres. The file wants (x, z, y).
Grid: walls are 4 m wide and 3 m high, floors 4 x 4 m and 0.2 m thick, so a storey is 3.2 m.
A floor's origin is the middle of its top; a wall's is the middle of its bottom edge.
"""
import math, os, random, struct, sys

DATA = "hs\\main\\data\\"
PEN = "a3\\data_f\\penetration\\"
W, H, T = 4.0, 3.0, 0.2
TEX = {"wood1": ("wood1_co.paa", "wood.rvmat"), "wood2": ("wood2_co.paa", "wood.rvmat"), "bark": ("bark_co.paa", "bark.rvmat"),
       "felt": ("felt_co.paa", "felt.rvmat"), "iron": ("iron_co.paa", "iron.rvmat")}
HERO = ("hs_workbench", "hs_codelock", "hs_lock_shut", "hs_lock_open", "hs_axe", "hs_hammer", "hs_log", "hs_planks", "hs_kit", "hs_nails", "hs_scrap", "hs_parts", "hs_can", "hs_crate")    # looks come from heroes.py; here only what you bump into
GEO, MEM, ROAD, VIEW, FIRE = 1e13, 1e15, 3e15, 6e15, 7e15


def sub(a, b): return tuple(p - q for p, q in zip(a, b))
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def unit(a):
    n = math.sqrt(sum(p * p for p in a)) or 1.0
    return tuple(p / n for p in a)


class Lod:
    def __init__(self, res, **props):
        self.res, self.props = res, {k.rstrip("_"): v for k, v in props.items()}
        self.P, self.N, self.F, self.sel, self.mass, self.nidx = [], [], [], {}, {}, {}

    def point(self, v, *sels):
        self.P.append((v[0], v[2], v[1]))
        for s in sels:
            self.sel.setdefault(s, (set(), set()))[0].add(len(self.P) - 1)
        return len(self.P) - 1

    def face(self, idx, n, uvs, tex, mat, sels):
        k = tuple(round(-q, 4) for q in (n[0], n[2], n[1]))        # the file keeps normals pointing inwards
        if k not in self.nidx:
            self.nidx[k] = len(self.N)
            self.N.append(k)
        self.F.append(([(i, self.nidx[k], u[0], u[1]) for i, u in zip(idx, uvs)], tex, mat))
        for s in sels:
            g = self.sel.setdefault(s, (set(), set()))
            g[1].add(len(self.F) - 1)
            g[0].update(idx)

    def write(self, f):
        w = f.write
        w(b"P3DM" + struct.pack("<6I", 28, 0x100, len(self.P), len(self.N), len(self.F), 0))
        for p in self.P: w(struct.pack("<3fI", *p, 0))
        for n in self.N: w(struct.pack("<3f", *n))
        for v, tex, mat in self.F:
            w(struct.pack("<I", len(v)))
            for q in (v + [(0, 0, 0.0, 0.0)] * 4)[:4]: w(struct.pack("<IIff", *q))
            w(struct.pack("<I", 0) + tex.encode() + b"\0" + mat.encode() + b"\0")
        w(b"TAGG")

        def tag(name, data): w(b"\1" + name.encode() + b"\0" + struct.pack("<I", len(data)) + data)
        for s, (ps, fs) in self.sel.items():
            a, b = bytearray(len(self.P)), bytearray(len(self.F))
            for i in ps: a[i] = 1
            for i in fs: b[i] = 1
            tag(s, bytes(a + b))
        if self.mass:
            tag("#Mass#", struct.pack(f"<{len(self.P)}f", *(self.mass.get(i, 0.0) for i in range(len(self.P)))))
        for k, v in self.props.items():
            tag("#Property#", k.encode().ljust(64, b"\0") + str(v).encode().ljust(64, b"\0"))
        tag("#EndOfFile#", b"")
        w(struct.pack("<f", self.res))


class Solid:
    """A closed convex shape: points, faces (corners anticlockwise seen from outside), texture, direction of the grain."""
    def __init__(self, pts, faces, tex, grain, sel=()):
        self.pts, self.faces, self.tex, self.grain, self.sel = pts, faces, tex, unit(grain), tuple(sel)
        self.off = (random.random(), random.random())

    def add(self, lod, plain=None, extra=()):
        ids = [lod.point(p) for p in self.pts]
        out = []
        for f in self.faces:
            q = [self.pts[i] for i in f]
            n = unit(cross(sub(q[1], q[0]), sub(q[2], q[1])))
            g = self.grain
            if abs(sum(a * b for a, b in zip(g, n))) > 0.9:                     # the end of a board
                g = (0, 0, 1) if abs(n[2]) < 0.7 else (1, 0, 0)
            side = unit(cross(n, g))
            uv = [(sum(a * b for a, b in zip(p, g)), sum(a * b for a, b in zip(p, side))) for p in q]
            if self.tex.startswith("wood"):                                     # a sheet of ten boards, 4 m long and 0.2 m wide: one for each plank
                u0, v0 = min(u for u, v in uv), min(v for u, v in uv)
                wide = max(v for u, v in uv) - v0
                k = int(self.off[0] * 10)
                if wide > 0.3: uv = [((u - u0) / 4, (v - v0) / 2 + k / 10) for u, v in uv]
                else:                                                           # broad faces fill their board, so its worn edges are the plank's edges; thin ones lie in the middle
                    fill = 0.196 if wide > 0.09 else wide
                    uv = [((u - u0) / 4 + 0.002, (k + 0.5) / 10 + ((v - v0) / max(wide, 1e-6) - 0.5) * fill / 2) for u, v in uv]
            else: uv = [(u + self.off[0], v + self.off[1]) for u, v in uv]
            if plain is None:
                t, m = TEX[self.tex]
                lod.face([ids[i] for i in f], n, uv, DATA + t, DATA + m, ("t_" + self.tex,) + self.sel + tuple(extra))
            else:                                                               # shadows want triangles
                for k in range(1, len(f) - 1):
                    lod.face([ids[f[0]], ids[f[k]], ids[f[k + 1]]], n, [(0, 0)] * 3, "", plain, self.sel + tuple(extra))
        out = ids
        return out


BOX = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]


def box(c, s, tex="wood1", grain=None, rot=0.0, axis="y", sel=()):
    """A board: middle, size, turned by rot degrees round an axis through its middle."""
    a, b, d = (q / 2 for q in s)
    p = [(-a, -b, -d), (a, -b, -d), (a, b, -d), (-a, b, -d), (-a, -b, d), (a, -b, d), (a, b, d), (-a, b, d)]
    if grain is None:
        k = max(range(3), key=lambda i: s[i])
        grain = tuple(1.0 if i == k else 0.0 for i in range(3))
    if rot:
        co, si = math.cos(math.radians(rot)), math.sin(math.radians(rot))
        turn = {"y": lambda v: (v[0] * co + v[2] * si, v[1], -v[0] * si + v[2] * co), "x": lambda v: (v[0], v[1] * co - v[2] * si, v[1] * si + v[2] * co),
                "z": lambda v: (v[0] * co - v[1] * si, v[0] * si + v[1] * co, v[2])}[axis]
        p, grain = [turn(v) for v in p], turn(grain)
    return Solid([tuple(u + v for u, v in zip(q, c)) for q in p], BOX, tex, grain, sel)


def stake(x, y, z0, z1, w, t, tex, sel=()):
    """An upright board with a pointed top."""
    a, b, tip = w / 2, t / 2, w * 0.55
    out = [(x - a, z0), (x + a, z0), (x + a, z1 - tip), (x, z1), (x - a, z1 - tip)]
    p = [(u, y - b, v) for u, v in out] + [(u, y + b, v) for u, v in out]
    f = [(0, 1, 2, 4), (4, 2, 3), (6, 5, 9, 7), (7, 9, 8), (1, 0, 5, 6), (2, 1, 6, 7), (3, 2, 7, 8), (4, 3, 8, 9), (0, 4, 9, 5)]
    return Solid(p, f, tex, (0, 0, 1), sel)


def rod(a, b, r, tex, n=8, sel=(), r2=None):
    """A round bar from a to b."""
    d = unit(sub(b, a))
    u = unit(cross(d, (0, 0, 1) if abs(d[2]) < 0.9 else (1, 0, 0)))
    v = cross(d, u)
    ring = lambda c, q: [tuple(c[i] + q * (math.cos(k * 2 * math.pi / n) * u[i] + math.sin(k * 2 * math.pi / n) * v[i]) for i in range(3)) for k in range(n)]
    p = ring(a, r) + ring(b, r2 or r) + [a, b]
    f = [(k, (k + 1) % n, n + (k + 1) % n, n + k) for k in range(n)]
    f += [((k + 1) % n, k, 2 * n) for k in range(n)] + [(n + k, n + (k + 1) % n, 2 * n + 1) for k in range(n)]
    return Solid(p, f, tex, d, sel)


def wood(i=0): return "wood1" if (i * 7 + 3) % 5 < 3 else "wood2"


def boards(x0, x1, z0, z1, y, t=0.045, w=0.2, sel=()):
    """Upright boards side by side."""
    n = max(1, round((x1 - x0) / w))
    s = (x1 - x0) / n
    return [box((x0 + (i + 0.5) * s, y + random.uniform(-0.004, 0.004), (z0 + z1) / 2), (s - 0.008, t, z1 - z0 - random.uniform(0, 0.006)), wood(i + int(x0 * 10)), sel=sel) for i in range(n)]


class Model:
    """looks: what you see.  solid: simple blocks you bump into and that stop bullets.  walk: tops you can stand on (x0, y0, x1, y1, z)."""
    def __init__(self, name, looks, solid=(), walk=(), mem=None, bones=(), anims="", item=False, fire="wood_plate", simple=None, shadow=None, mass=400):
        self.name, self.looks, self.solid, self.walk, self.mem = name, looks, list(solid), walk, mem or {}
        self.bones, self.anims, self.item, self.fire, self.mass = bones, anims, item, fire, mass
        self.simple = simple if simple is not None else (self.solid or looks)
        self.shadow = shadow if shadow is not None else (self.solid or looks)

    def lods(self):
        out = list(getattr(self, "baked", ()))
        for res, what in (() if out else ((1.0, self.looks), (6.0, self.simple))):
            l = Lod(res)
            for s in what: s.add(l)
            out.append(l)
        s = Lod(10000.0)
        for q in self.shadow: q.add(s, plain="")
        out.append(s)
        if not self.item:
            for res, mat in ((GEO, ""), (VIEW, ""), (FIRE, PEN + self.fire + ".rvmat")):
                l = Lod(res, **({"autocenter": 0, "class_": "house", "map_": "hide", "damage": "building", "sbsource": "shadowvolume"} if res == GEO else {}))
                for i, q in enumerate(self.solid):
                    ids = q.add(l, plain=mat, extra=("Component%02d" % (i + 1),))
                    if res == GEO:
                        for k in ids: l.mass[k] = self.mass / len(self.solid) / len(ids)
                out.append(l)
            if self.walk:
                r = Lod(ROAD)
                for x0, y0, x1, y1, z in self.walk:
                    ids = [r.point(p) for p in ((x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z))]
                    r.face(ids, (0, 0, 1), [(0, 0), (1, 0), (1, 1), (0, 1)], "a3\\data_f\\surfaces\\surfint_wood_co.paa", "", ())
                out.append(r)
        else:
            g = Lod(GEO, autocenter=0)
            xs, ys, zs = zip(*[p for q in self.looks for p in q.pts])
            c = [(min(v) + max(v)) / 2 for v in (xs, ys, zs)]
            b = box(c, [max(0.05, max(v) - min(v)) for v in (xs, ys, zs)])
            for k in b.add(g, plain="", extra=("Component01",)): g.mass[k] = 1.0
            out.append(g)
        if self.mem:
            m = Lod(MEM)
            for n, ps in self.mem.items():
                for p in ps: m.point(p, n)
            out.append(m)
        return sorted(out, key=lambda q: q.res)

    def save(self, folder):
        ls = self.lods()
        with open(os.path.join(folder, self.name + ".p3d"), "wb") as f:
            f.write(b"MLOD" + struct.pack("<2I", 0x101, len(ls)))
            for l in ls: l.write(f)

    def cfg(self):
        bones = ",".join('"%s","%s"' % b for b in self.bones)
        sk = "\tclass %s_skeleton: Default\n\t{\n\t\tskeletonBones[]={%s};\n\t};\n" % (self.name, bones) if self.bones else ""
        md = "\tclass %s: Default\n\t{\n\t\tskeletonName=\"%s\";\n\t\tsections[]={\"t_wood1\",\"t_wood2\",\"t_bark\",\"t_felt\",\"t_iron\"};\n\t\tclass Animations\n\t\t{\n%s\t\t};\n\t};\n" % (self.name, self.name + "_skeleton" if self.bones else "", self.anims)
        return sk, md


def spin(name, sel, source, a, b, turn):
    return '\t\t\tclass %s\n\t\t\t{\n\t\t\t\ttype="rotation";\n\t\t\t\tsource="%s";\n\t\t\t\tselection="%s";\n\t\t\t\tbegin="%s";\n\t\t\t\tend="%s";\n\t\t\t\tmemory=1;\n\t\t\t\tminValue=0;\n\t\t\t\tmaxValue=1;\n\t\t\t\tangle0=0;\n\t\t\t\tangle1=%.4f;\n\t\t\t};\n' % (name, source, sel, a, b, turn)


def post(x, z1=H, z0=0.0, s=0.2, y=0.0): return box((x, y, (z0 + z1) / 2), (s, s, z1 - z0), "wood2")
def rail(x0, x1, z, y=-0.035, w=0.07, h=0.11): return box(((x0 + x1) / 2, y, z), (x1 - x0, w, h), "wood2")


def build():
    random.seed(4)
    M = []
    e = W / 2 - 0.1                                                    # inside face of the end posts
    ends = [post(-W / 2), post(W / 2, H - 0.004, 0.004, 0.194)]
    slab = lambda x0, x1, z0, z1: box(((x0 + x1) / 2, 0, (z0 + z1) / 2), (x1 - x0, 0.14, z1 - z0), "wood1", grain=(0, 0, 1))

    tilt = math.degrees(math.atan2(2 * e, 1.25))
    M.append(Model("hs_wall", ends + boards(-e, e, 0, H, 0.045) + [rail(-e, e, z) for z in (0.1, 1.5, 2.9)]
                   + [box((0, -0.03, 0.8), (0.11, 0.05, math.hypot(2 * e, 1.25) - 0.12), "wood2", rot=tilt)], ends + [slab(-e, e, 0, H)]))

    dw, dh = 0.6, 2.2                                                  # half the doorway's width, and its height
    M.append(Model("hs_doorway", ends + boards(-e, -dw - 0.08, 0, H, 0.045) + boards(dw + 0.08, e, 0, H, 0.045) + boards(-dw - 0.08, dw + 0.08, dh + 0.08, H, 0.045)
                   + [rail(-e, -dw - 0.08, z) for z in (0.1, 1.5)] + [rail(dw + 0.08, e, z) for z in (0.1, 1.5)] + [rail(-e, e, 2.9)]
                   + [box((s * (dw + 0.04), 0, dh / 2 + 0.04), (0.08, 0.17, dh + 0.08), "wood2") for s in (-1, 1)] + [box((0, 0, dh + 0.04), (2 * dw, 0.17, 0.08), "wood2")],
                   ends + [slab(-e, -dw, 0, H), slab(dw, e, 0, H), slab(-dw, dw, dh, H)]))

    d = ("door",)
    leaf = boards(-dw + 0.01, dw - 0.01, 0.02, dh - 0.01, 0.02, 0.04, 0.2, d)
    leaf += [box((0, -0.02, z), (2 * dw - 0.1, 0.04, 0.14), "wood2", sel=d) for z in (0.35, 1.85)]
    leaf += [box((0, -0.02, 1.1), (0.12, 0.036, 1.62), "wood2", rot=34, sel=d)]
    leaf += [box((-dw + 0.24, 0.048, z), (0.42, 0.012, 0.05), "iron", sel=d) for z in (0.35, 1.85)]
    leaf += [box((dw - 0.12, y, 1.05), (0.03, 0.05, 0.2), "iron", sel=d) for y in (0.065, -0.06)]
    M.append(Model("hs_door", leaf, [box((0, 0, dh / 2), (2 * dw - 0.02, 0.07, dh - 0.02), "wood1", sel=d)], mass=60,
                   mem={"door_axis": [(-dw, 0, 0), (-dw, 0, 1)], "door_a": [(-dw, 0, 0)], "door_b": [(-dw, 0, 1)], "door_action": [(0.3, 0, 1.1)], "door": [(0.46, 0, 1.22)]},
                   bones=[("door", "")], anims=spin("Door_1_rot", "door", "Door_1_source", "door_a", "door_b", 1.75)))

    deck = lambda tex=None, top=0.0: [box((-W / 2 + (i + 0.5) * 0.2, random.uniform(-0.002, 0.002), top - 0.02 - random.uniform(0, 0.003)), (0.193, W, 0.04), tex or wood(i)) for i in range(20)]
    joists = [box((0, y, -0.12), (W, 0.08, 0.16), "wood2") for y in (-1.0, 0.0, 1.0)]
    # beams all round, wide enough to sit on the walls and close the gap to them
    joists += [box((0, s * 1.995, -0.12 + 0.002 * s), (W + 0.13, 0.13, 0.155), "wood2") for s in (-1, 1)] + [box((s * 1.995, 0, -0.121 + 0.003 * s), (0.13, W - 0.14, 0.15), "wood2") for s in (-1, 1)]
    plate = box((0, 0, -T / 2), (W, W, T), "wood1", grain=(0, 1, 0))
    top = [(-W / 2, -W / 2, W / 2, W / 2, 0.0)]
    M.append(Model("hs_floor", deck() + joists, [plate], top, fire="wood", mass=500))

    legs = [box((x, y, -1.3), (0.2, 0.2, 2.2), "wood2") for x in (-1.88, 0, 1.88) for y in (-1.88, 0, 1.88) if x or y]
    skirt = [box((0, s * 1.985, z), (W, 0.03, 0.19), wood(i)) for s in (-1, 1) for i, z in enumerate((-0.3, -0.5, -0.7, -0.9))]
    skirt += [box((s * 1.985, 0, z), (0.03, W - 0.06, 0.19), wood(i + 1)) for s in (-1, 1) for i, z in enumerate((-0.3, -0.5, -0.7, -0.9))]
    M.append(Model("hs_foundation", deck() + joists + legs + skirt, [box((0, 0, -0.6), (W, W, 1.2), "wood1", grain=(1, 0, 0))], top, fire="wood", mass=900))

    felt = [box((0, -1.5 + i, -0.012 - 0.004 * (i % 2)), (W, 1.0, 0.024), "felt", grain=(1, 0, 0)) for i in range(4)]
    batten = [box((0, -1.0 + i, 0.004), (W, 0.05, 0.022), "wood2") for i in range(3)]
    under = [box((-W / 2 + (i + 0.5) * 0.2, 0, -0.045), (0.193, W, 0.035), wood(i)) for i in range(20)]
    M.append(Model("hs_roof", felt + batten + under + joists, [box((0, 0, -T / 2), (W, W, T), "felt", grain=(1, 0, 0))], top, fire="wood", mass=500))

    n = 18
    s = W / n
    stakes = [stake(-W / 2 + (i + 0.5) * s, 0.05 + random.uniform(-0.01, 0.01), -1.2, 3.0 - random.uniform(0, 0.16), s - 0.012, 0.06, wood(i)) for i in range(n)]
    pp = [box((x, -0.07, 0.75), (0.2, 0.18, 3.9), "wood2") for x in (-W / 2, W / 2)]
    M.append(Model("hs_palisade", stakes + pp + [rail(-W / 2, W / 2, z, -0.03, 0.09, 0.13) for z in (0.35, 1.45, 2.45)],
                   [box((0, 0, 0.85), (W, 0.16, 4.1), "wood1", grain=(0, 0, 1))], fire="wood", mass=700))

    gp = [box((s * 3.9, 0, 0.9), (0.3, 0.3, 4.4), "wood2") for s in (-1, 1)] + [box((s * 3.9, 0, 3.13), (0.38, 0.38, 0.06), "iron") for s in (-1, 1)]
    gl, gs, mem, anim = [], [], {}, ""
    for s, nm in ((-1, "leaf_l"), (1, "leaf_r")):
        se = (nm,)
        x0, x1 = (-3.73, -0.02) if s < 0 else (0.02, 3.73)
        n = 17
        k = (x1 - x0) / n
        gl += [stake(x0 + (i + 0.5) * k, 0.045, 0.1, 2.75 - random.uniform(0, 0.1), k - 0.01, 0.05, wood(i), se) for i in range(n)]
        gl += [box(((x0 + x1) / 2, -0.02, z), (x1 - x0, 0.08, 0.14), "wood2", sel=se) for z in (0.4, 2.2)]
        gl += [box(((x0 + x1) / 2, -0.025, 1.3), (math.hypot(x1 - x0, 1.6) - 0.15, 0.06, 0.13), "wood2", rot=s * math.degrees(math.atan2(1.6, x1 - x0)), sel=se)]
        gl += [box((s * 3.4, 0.078, z), (0.75, 0.014, 0.08), "iron", sel=se) for z in (0.4, 2.2)]
        gs.append(box(((x0 + x1) / 2, 0, 1.4), (x1 - x0, 0.12, 2.6), "wood1", grain=(0, 0, 1), sel=se))
        mem[nm + "_a"], mem[nm + "_b"] = [(s * 3.75, 0, 0)], [(s * 3.75, 0, 1)]
        anim += spin(nm + "_rot", nm, "Door_1_source", nm + "_a", nm + "_b", -s * 1.7)
    mem["door_action"] = [(0, 0, 1.2)]; mem["leaf_r"] = [(0.25, 0, 1.3)]                 # swings along, to show where the code lock goes
    M.append(Model("hs_gate", gp + gl, gp[:2] + gs, mem=mem, bones=[("leaf_l", ""), ("leaf_r", "")], anims=anim, fire="wood", mass=900))

    # workbench: thick top, shelf, tool board, iron vice
    wb = [box((0, -0.3 + i * 0.2, 0.86), (1.9, 0.193, 0.07), wood(i)) for i in range(4)]
    wb += [box((x, y, 0.41), (0.1, 0.1, 0.83), "wood2") for x in (-0.86, 0.86) for y in (-0.32, 0.32)] + [box((0, y, 0.72), (1.62, 0.05, 0.13), "wood2") for y in (-0.33, 0.33)]
    wb += [box((0, -0.25 + i * 0.25, 0.22), (1.8, 0.24, 0.035), wood(i + 2)) for i in range(3)]
    wb += [box((0, 0.385, 1.0 + i * 0.16), (1.9, 0.03, 0.155), wood(i)) for i in range(5)] + [box((x, 0.415, 1.2), (0.08, 0.03, 0.95), "wood2") for x in (-0.8, 0.8)]
    wb += [box((-0.7, -0.3, 0.97), (0.16, 0.2, 0.13), "iron"), box((-0.7, -0.45, 0.98), (0.18, 0.05, 0.13), "iron"), rod((-0.7, -0.56, 0.95), (-0.7, -0.36, 0.95), 0.015, "iron"), rod((-0.8, -0.55, 0.95), (-0.6, -0.55, 0.95), 0.008, "iron", 6)]
    wb += [box((0.1, 0.355, 1.42), (0.03, 0.025, 0.32), "wood1"), box((0.1, 0.35, 1.59), (0.14, 0.035, 0.045), "iron")]                         # hammer
    wb += [box((0.48, 0.36, 1.5), (0.42, 0.006, 0.09), "iron", rot=8), box((0.27, 0.355, 1.47), (0.11, 0.025, 0.1), "wood1")]                 # saw
    M.append(Model("hs_workbench", wb, [box((0, 0, 0.45), (1.9, 0.8, 0.9), "wood1"), box((0, 0.4, 1.33), (1.9, 0.06, 0.86), "wood1")], fire="wood", mass=80))

    cr = [box((0, s * 0.36, 0.09 + i * 0.17), (1.2, 0.03, 0.163), wood(i)) for s in (-1, 1) for i in range(3)] + [box((s * 0.585, 0, 0.09 + i * 0.17), (0.03, 0.69, 0.163), wood(i + 1)) for s in (-1, 1) for i in range(3)]
    cr += [box((0, 0, 0.02), (1.14, 0.69, 0.03), "wood2")] + [box((0, -0.3 + i * 0.15, 0.545), (1.24, 0.146, 0.035), wood(i)) for i in range(5)]
    cr += [box((x, 0, 0.568), (0.07, 0.77, 0.012), "iron") for x in (-0.4, 0.4)] + [box((x, s * 0.381, 0.28), (0.07, 0.012, 0.5), "iron") for x in (-0.4, 0.4) for s in (-1, 1)]
    cr += [box((0, -0.388, 0.46), (0.12, 0.025, 0.13), "iron")]
    M.append(Model("hs_crate", cr, [box((0, 0, 0.28), (1.24, 0.78, 0.56), "wood1")], [(-0.62, -0.39, 0.62, 0.39, 0.565)], fire="wood", mass=60))

    dice = random.getstate()                                           # so that the older models keep their grain
    # bare frames (Matt's choice: timber studs). "b1" and "b2" are boards that show after the first and second blow; the last blow puts the real piece there.
    # They cost nothing, so they must be no use as cover or as a bridge: only thin posts and beams are solid, and nobody can stand in the middle.
    hide = lambda k: '\t\t\tclass hs_%s\n\t\t\t{\n\t\t\t\ttype="hide";\n\t\t\t\tsource="hs_%s";\n\t\t\t\tselection="%s";\n\t\t\t\tminValue=0;\n\t\t\t\tmaxValue=1;\n\t\t\t\thideValue=0.5;\n\t\t\t};\n' % (k, k, k)
    def frame(name, looks, solid, *steps):
        for k, part in enumerate(steps):
            for q in part: q.sel = q.sel + ("b%d" % (k + 1),)
        ks = ["b%d" % (k + 1) for k in range(len(steps))]
        M.append(Model("hs_frame_" + name, looks + [q for part in steps for q in part], solid, simple=looks, shadow=solid, bones=[(k, "") for k in ks], anims="".join(hide(k) for k in ks), mass=100))
    up = lambda x, z1=H, s=0.14, z0=0.0, y=0.0: box((x, y, (z0 + z1) / 2), (s, s, z1 - z0), "wood2")
    bar = lambda x0, x1, z, h=0.1, y=-0.01: box(((x0 + x1) / 2, y, z), (x1 - x0, 0.09, h), "wood2")
    stud = lambda x, z0, z1, y=-0.02: box((x, y, (z0 + z1) / 2), (0.09, 0.08, z1 - z0), "wood2")
    a = W / 2
    side = [up(-a + 0.02), up(a - 0.02)]
    frame("wall", side + [bar(-a + 0.09, a - 0.09, z) for z in (0.06, 1.5, 2.94)] + [stud(x, 0.11, 2.89) for x in (-1, 0, 1)] + [box((0, -0.075, 1.5), (0.1, 0.03, 4.45), "wood1", rot=52)], side, boards(-e, 0, 0, H, 0.045))
    jamb = [stud(s * (dw + 0.05), 0, H - 0.1) for s in (-1, 1)]
    frame("doorway", side + jamb + [bar(-a + 0.09, a - 0.09, 2.94), bar(-dw, dw, dh + 0.05)] + [bar(s * (dw + 0.1), s * (a - 0.09), z) if s > 0 else bar(-a + 0.09, -dw - 0.1, z) for s in (-1, 1) for z in (0.06, 1.5)], side + jamb, boards(-e, -dw - 0.08, 0, H, 0.045))
    rim = lambda z: [box((0, s * 1.93, z), (W, 0.12, 0.16), "wood2") for s in (-1, 1)] + [box((s * 1.93, 0, z), (0.12, W - 0.24, 0.16), "wood2") for s in (-1, 1)]
    inner = [box((0, y, -0.12), (W - 0.24, 0.08, 0.14), "wood2") for y in (-1.0, 0.0, 1.0)]
    half = lambda: [box((-a + (i + 0.5) * 0.2, 0, -0.02), (0.193, W, 0.04), wood(i)) for i in range(10)]
    frame("floor", rim(-0.12) + inner, rim(-0.12), half())
    frame("roof", rim(-0.12) + inner, rim(-0.12), half())
    frame("foundation", rim(-0.12) + inner + [box((x, y, -1.3), (0.18, 0.18, 2.2), "wood2") for x in (-1.86, 0, 1.86) for y in (-1.86, 0, 1.86) if x or y], rim(-0.12), half())
    frame("door", [stud(s * (dw - 0.06), 0.03, dh - 0.02, 0) for s in (-1, 1)] + [bar(-dw + 0.1, dw - 0.1, z, 0.09, 0) for z in (0.08, 1.1, dh - 0.07)], [stud(s * (dw - 0.06), 0.03, dh - 0.02, 0) for s in (-1, 1)], boards(-dw + 0.02, 0, 0.03, dh - 0.02, 0.05, 0.03))
    tall = [up(x, 2.7, 0.18, -1.2, -0.07) for x in (-a, a)]
    third = lambda k: [stake(-a + (i + 0.5) * W / 18, 0.05, -0.2, 2.9, W / 18 - 0.012, 0.06, wood(i)) for i in range(6 * k, 6 * k + 6)]
    frame("palisade", tall + [stud(0, -1.0, 2.6, -0.07)] + [bar(-a, a, z, 0.12, -0.03) for z in (0.35, 1.45, 2.45)], tall, third(0), third(1))
    wide = [up(s * 3.9, 3.1, 0.26, -1.3) for s in (-1, 1)]
    leaf3 = lambda k: [stake(-3.73 + (i + 0.5) * 7.46 / 34, 0.045, 0.1, 2.7, 7.46 / 34 - 0.01, 0.05, wood(i)) for i in range(*((0, 11), (11, 22))[k])]
    frame("gate", wide + [bar(-3.77, 3.77, z, 0.12) for z in (0.4, 1.3, 2.2)] + [stud(x, 0.1, 2.5) for x in (-3.7, -1.9, -0.06, 0.06, 1.9, 3.7)], wide, leaf3(0), leaf3(1))
    random.setstate(dice)
    # things you carry
    # the axe is held like a pistol: the hand is at the origin, -x is forwards. heroes.py makes the one you see.
    on = lambda k, x=0.0: (0.062 - 0.391 * k + x, -0.022 + 0.276 * k, -0.045 + 0.878 * k)
    M.append(Model("hs_axe", [rod(on(-0.16), on(0.44), 0.017, "wood1", 6), rod(on(0.375, -0.11), on(0.375, 0.05), 0.04, "iron", 6)], item=True,
                   mem={"usti hlavne": [(-0.3, -0.02, 0.05)], "konec hlavne": [(0, -0.02, 0.05)], "nabojnicestart": [(0, 0, 0)], "nabojniceend": [(0, 0.1, 0)], "eye": [(0.42, -0.02, 0.09)], "op_eye": [(0.42, -0.02, 0.09)]}))
    dice = random.getstate()
    M.append(Model("hs_hammer", [rod(on(-0.16), on(0.27), 0.017, "wood1", 6), rod(on(0.263, -0.08), on(0.263, 0.10), 0.018, "iron", 6)], item=True,
                   mem={"usti hlavne": [(-0.3, -0.02, 0.05)], "konec hlavne": [(0, -0.02, 0.05)], "nabojnicestart": [(0, 0, 0)], "nabojniceend": [(0, 0.1, 0)], "eye": [(0.42, -0.02, 0.09)], "op_eye": [(0.42, -0.02, 0.09)]}))
    random.setstate(dice)
    M.append(Model("hs_chip", [box((0, 0, 0), (0.05, 0.022, 0.006), "wood1", rot=12)], item=True))        # flies off when the axe lands
    M.append(Model("hs_log", [rod((-0.6, 0, 0.13), (0.6, 0, 0.13), 0.13, "bark", 12, r2=0.12)] + [rod((x, 0, 0.13), (x + 0.004, 0, 0.13), 0.112, "wood1", 12) for x in (-0.605, 0.601)], item=True))
    M.append(Model("hs_planks", [box((0, -0.11 + 0.22 * (i % 2), 0.02 + 0.04 * (i // 2)), (1.5, 0.2, 0.035), wood(i), rot=(-1) ** i, axis="z") for i in range(6)], item=True))
    kit = [box((0, -0.24 + 0.16 * (i % 4), 0.025 + 0.05 * (i // 4)), (1.2, 0.15, 0.045), wood(i)) for i in range(8)] + [box((x, 0, 0.05), (0.05, 0.68, 0.115), "bark", grain=(0, 1, 0)) for x in (-0.38, 0.38)]
    M.append(Model("hs_kit", kit, item=True))
    nails = [rod((random.uniform(-0.05, 0.05), random.uniform(-0.05, 0.05), 0.006 + 0.004 * i), (random.uniform(-0.06, 0.06), random.uniform(-0.06, 0.06), 0.008 + 0.004 * i), 0.0028, "iron", 6) for i in range(12)]
    M.append(Model("hs_nails", nails + [box((0, 0, 0.002), (0.16, 0.16, 0.004), "wood1")], item=True))
    scrap = [box((0.02, 0, 0.03), (0.42, 0.3, 0.008), "iron", rot=6), box((-0.05, 0.04, 0.06), (0.34, 0.22, 0.008), "iron", rot=-14), box((0.08, -0.06, 0.09), (0.3, 0.1, 0.03), "iron", rot=20, axis="z")]
    M.append(Model("hs_scrap", scrap + [rod((-0.22, -0.12, 0.09), (0.2, 0.13, 0.12), 0.018, "iron")], item=True))
    parts = [box((0, 0, 0.01), (0.2, 0.14, 0.008), "felt")] + [rod((x, y, 0.014), (x, y, 0.05), 0.014, "iron", 10) for x, y in ((-0.06, -0.03), (-0.02, -0.03), (0.06, 0.03))] + [box((0.05, -0.03, 0.025), (0.06, 0.04, 0.02), "iron"), box((-0.04, 0.035, 0.022), (0.07, 0.03, 0.014), "bark")]
    M.append(Model("hs_parts", parts, item=True))
    can = [box((0, 0, 0.21), (0.34, 0.16, 0.42), "iron", grain=(0, 0, 1)), box((0, 0, 0.47), (0.2, 0.03, 0.025), "iron")] + [box((x, 0, 0.44), (0.02, 0.03, 0.06), "iron") for x in (-0.09, 0.09)]
    can += [rod((0.13, 0, 0.42), (0.13, 0, 0.47), 0.026, "felt", 10)] + [box((0, y, 0.21), (0.33, 0.01, 0.035), "iron", grain=(1, 0, 0), rot=a) for y in (-0.082, 0.082) for a in (45, -45)]
    M.append(Model("hs_can", can, item=True))
    lock = [box((0, 0, 0.09), (0.11, 0.035, 0.18), "iron")] + [box((x, -0.022, z), (0.022, 0.012, 0.022), "felt") for x in (-0.03, 0, 0.03) for z in (0.04, 0.07, 0.1)] + [box((0, -0.02, 0.145), (0.08, 0.01, 0.03), "bark")]
    for n in ("hs_codelock", "hs_lock_shut", "hs_lock_open"): M.append(Model(n, lock, item=True))
    return M


if __name__ == "__main__":
    out = sys.argv[1]
    models = build()
    sk = "class CfgSkeletons\n{\n\tclass Default\n\t{\n\t\tisDiscrete=1;\n\t\tskeletonInherit=\"\";\n\t\tskeletonBones[]={};\n\t};\n"
    md = "class CfgModels\n{\n\tclass Default\n\t{\n\t\tsections[]={};\n\t\tsectionsInherit=\"\";\n\t\tskeletonName=\"\";\n\t};\n"
    for m in models:
        m.save(out)
        a, b = m.cfg()
        sk, md = sk + a, md + b
        print("%-14s %5d faces" % (m.name, sum(len(s.faces) for s in m.looks)))
    open(os.path.join(out, "model.cfg"), "w").write(sk + "};\n" + md + "};\n")
