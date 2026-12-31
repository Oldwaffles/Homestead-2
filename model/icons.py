"""Pictures of the models for the menus and inventory, and one contact sheet to check their looks.
blender --background --factory-startup --python icons.py -- <texture png folder> <out folder> [sheet]"""
import bpy, math, os, sys
from mathutils import Vector
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
import models

args = sys.argv[sys.argv.index("--") + 1:]
TEX, OUT, SHEET = args[0], args[1], len(args) > 2
os.makedirs(OUT, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
sc.render.engine = "CYCLES"
sc.cycles.samples = 24
sc.cycles.use_denoising = True
sc.render.film_transparent = not SHEET
sc.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("w")
sc.world = w
w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.75, 0.82, 0.95, 1)
w.node_tree.nodes["Background"].inputs[1].default_value = 0.75
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
sun.data.energy = 3.2
sun.rotation_euler = (math.radians(48), 0, math.radians(-28))
sc.collection.objects.link(sun)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
sc.collection.objects.link(cam)
sc.camera = cam
MAT = {}
for k in models.TEX:
    m = bpy.data.materials.new(k)
    m.use_nodes = True
    n = m.node_tree.nodes
    b = next(q for q in n if q.type == "BSDF_PRINCIPLED")
    b.inputs["Roughness"].default_value = 0.8
    t = n.new("ShaderNodeTexImage")
    t.image = bpy.data.images.load(os.path.join(TEX, k + "_co.png"))
    m.node_tree.links.new(t.outputs[0], b.inputs["Base Color"])
    MAT[k] = m


def mesh(model, at=(0, 0, 0), turn=0.0):
    keys = list(MAT)
    P, F, U, S = [], [], [], []
    for s in model.looks:
        l = models.Lod(1)
        s.add(l)
        o = len(P)
        P += [(p[0], p[2], p[1]) for p in l.P]
        for v, _, _ in l.F:
            F.append([o + q[0] for q in v])
            U += [(q[2], 1 - q[3]) for q in v]
            S.append(keys.index(s.tex))
    me = bpy.data.meshes.new(model.name)
    me.from_pydata(P, [], F)
    uv = me.uv_layers.new()
    for i, q in enumerate(U): uv.data[i].uv = q
    for k in keys: me.materials.append(MAT[k])
    for i, p in enumerate(me.polygons): p.material_index = S[i]
    ob = bpy.data.objects.new(model.name, me)
    ob.location, ob.rotation_euler = at, (0, 0, math.radians(turn))
    sc.collection.objects.link(ob)
    return ob


def look(at, dist, yaw, pitch, lens=60):
    a, b = math.radians(yaw), math.radians(pitch)
    cam.location = Vector(at) + dist * Vector((math.sin(a) * math.cos(b), -math.cos(a) * math.cos(b), math.sin(b)))
    cam.rotation_euler = (Vector(at) - cam.location).to_track_quat("-Z", "Y").to_euler()
    cam.data.lens = lens


M = {m.name: m for m in models.build()}
if SHEET:
    G = lambda n, x, y, z=0, t=0: mesh(M[n], (x, y, z), t)
    G("hs_foundation", 0, 0, 0.35); G("hs_foundation", 4, 0, 0.35)
    G("hs_doorway", 0, -2, 0.35, 180); G("hs_door", 0, -2, 0.35, 180); G("hs_wall", 4, -2, 0.35, 180); G("hs_wall", 6, 0, 0.35, -90); G("hs_wall", -2, 0, 0.35, 90); G("hs_wall", 0, 2, 0.35)
    G("hs_roof", 0, 0, 3.55)
    for i in range(2): G("hs_palisade", -10, -4 + i * 4, 0, 90)
    G("hs_gate", -4, -9, 0, 180)
    G("hs_workbench", 4.6, 1.2, 0.35); G("hs_crate", 3, 0.6, 0.35, 20)
    G("hs_log", 3, -6); G("hs_planks", 5, -6); G("hs_kit", 7, -6); G("hs_axe", 4, -7, 0, 30)
    bpy.ops.mesh.primitive_plane_add(size=200)
    sc.render.resolution_x, sc.render.resolution_y = 1500, 850
    look((-1, -3, 1.2), 24, 24, 22, 42)
    sc.render.filepath = os.path.join(OUT, "sheet.png")
    bpy.ops.render.render(write_still=True)
else:
    sc.render.resolution_x = sc.render.resolution_y = 256
    for n, m in ((n, m) for n, m in M.items() if n not in models.HERO and n != "hs_chip"):
        ob = mesh(m)
        pts = [Vector(c) for c in ob.bound_box]
        lo = Vector([min(p[i] for p in pts) for i in range(3)]); hi = Vector([max(p[i] for p in pts) for i in range(3)])
        flat = n in ("hs_floor", "hs_roof", "hs_foundation", "hs_log", "hs_planks", "hs_kit", "hs_nails", "hs_scrap", "hs_parts")
        look((lo + hi) / 2, (hi - lo).length * (1.95 if n != "hs_axe" else 1.9), 205 if n in ("hs_wall", "hs_doorway", "hs_door", "hs_palisade", "hs_gate") else 30, 32 if flat else 14)
        if n == "hs_axe": look((lo + hi) / 2, 1.5, 0, 0)
        sc.render.filepath = os.path.join(OUT, n + "_ca.png")
        bpy.ops.render.render(write_still=True)
        bpy.data.objects.remove(ob)
print("PICTURES done")
