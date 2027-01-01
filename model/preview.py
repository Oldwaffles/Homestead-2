"""Plays one of our swings on a soldier without starting the game: side, front and the player's own eyes in one clip, at real speed and then four times slower.
blender --background --python preview.py -- <swing.rtm> <tool.p3d or -> <out.mp4> [seconds] [picture frames, like 0,16,26]
Needs the A3OB add-on (changed for Blender 5, see README) and Arma 3 Samples. Bohemia's soldier is only for looking at: it never goes into the mod."""
import bpy, math, os, sys
from mathutils import Matrix, Vector
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import anims as A
a = sys.argv[sys.argv.index("--") + 1:]; RTM, TOOL, OUT = a[:3]; LONG = float(a[3]) if len(a) > 3 else 0.9; STILLS = [int(x) for x in a[4].split(",")] if len(a) > 4 else []
S = r"E:\Program Files (x86)\Steam\steamapps\common\Arma 3 Samples\Addons"
bpy.ops.object.select_all(action="SELECT"); bpy.ops.object.delete()
def p3d(f):
    old = set(bpy.data.objects); bpy.ops.a3ob.import_p3d(filepath=f, first_lod_only=True, additional_data={"PROPS", "SELECTIONS", "UV"}, validate_meshes=False); return [o for o in bpy.data.objects if o not in old]
names, frames = A.load(open(RTM, "rb").read())
UP = dict(A.CHAIN) # the fingers and the face hang on the hand and the head
for s in ("left", "right"):
    h = s + "hand"; UP[h + "ring"] = h
    for f in ("thumb", "index", "middle", "ring", "pinky"): UP[h + f + "1"] = h + "ring" if f in ("ring", "pinky") else h; UP[h + f + "2"] = h + f + "1"; UP[h + f + "3"] = h + f + "2"
for n in names:
    if n.startswith("face_"): UP[n] = "head"
piv = p3d(S + r"\TemplateRTM\ManSkeleton_Pivots.p3d")[0]; at = {}
for v in piv.data.vertices:
    for g in v.groups: at[piv.vertex_groups[g.group].name.lower()] = piv.matrix_world @ v.co
bpy.data.objects.remove(piv)
body = p3d(S + r"\Test_Character_01\A3_character_example.p3d"); man = next(o for o in body if not o.parent); proxies = [o for o in body if o is not man]
missing = [n for n in names if n not in at]; print("T joints without a place:", missing[:12], "| hand", tuple(round(c, 3) for c in at.get("righthand", (0, 0, 0))))
arm = bpy.data.armatures.new("rig"); rig = bpy.data.objects.new("rig", arm); bpy.context.collection.objects.link(rig); bpy.context.view_layer.objects.active = rig; rig.select_set(True)
bpy.ops.object.mode_set(mode="EDIT"); e = {}
for n in names: b = e[n] = arm.edit_bones.new(n); b.head = at.get(n, Vector((0, 0, 1))); b.tail = b.head + Vector((0, 0, 0.1))
for n in names:
    if UP.get(n) in e: e[n].parent = e[UP[n]]
bpy.ops.object.mode_set(mode="OBJECT"); bpy.ops.a3ob.import_rtm(filepath=RTM, mapping_mode="DIRECT")
def follow(o):
    for g in o.vertex_groups: g.name = g.name.lower()
    m = o.modifiers.new("rig", "ARMATURE"); m.object = rig
follow(man)
pistol = [o for o in proxies if "pistol" in o.name.lower()]; print("T pistol places:", [(o.name, [g.name for g in o.vertex_groups]) for o in pistol])
parts = [man]
if TOOL != "-" and pistol:
    place = pistol[0].matrix_world.copy(); tool = next(o for o in p3d(TOOL) if o.type == "MESH" and not o.parent); tool.matrix_world = place; bone = next((g.name.lower() for g in pistol[0].vertex_groups if g.name.lower() in names), "weapon")
    bpy.context.view_layer.update(); tool.vertex_groups.clear(); tool.vertex_groups.new(name=bone).add(range(len(tool.data.vertices)), 1, "REPLACE"); tool.data.transform(tool.matrix_world); tool.matrix_world = Matrix(); m = tool.modifiers.new("rig", "ARMATURE"); m.object = rig; parts.append(tool); print("T tool on bone", bone)
for o in proxies: bpy.data.objects.remove(o)
def paint(o, c): o.data.materials.clear(); k = bpy.data.materials.new(o.name); k.diffuse_color = c; o.data.materials.append(k); [setattr(p, "material_index", 0) for p in o.data.polygons]
paint(man, (0.42, 0.45, 0.36, 1)); [paint(o, (0.75, 0.45, 0.2, 1)) for o in parts[1:]]
# the sample has no head; and something to hit, where the hammer lands
bpy.ops.mesh.primitive_uv_sphere_add(radius=0.11, segments=32, ring_count=20, location=at["head"] + Vector((0, -0.02, 0.09))); skull = bpy.context.object; skull.scale = (0.72, 0.9, 1.15); bpy.ops.object.transform_apply(location=True, rotation=False, scale=True); skull.vertex_groups.new(name="head").add(range(len(skull.data.vertices)), 1, "REPLACE"); m = skull.modifiers.new("rig", "ARMATURE"); m.object = rig; [setattr(f, "use_smooth", True) for f in skull.data.polygons]; paint(skull, (0.6, 0.47, 0.38, 1))
if len(parts) > 1:
    low = 9
    for i in range(len(frames)): bpy.context.scene.frame_set(i + 1); o = parts[1].evaluated_get(bpy.context.evaluated_depsgraph_get()); low = min(low, min(v.co.y for v in o.data.vertices))
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, low - 0.03, 1.2)); board = bpy.context.object; board.scale = (1.6, 0.05, 2.4); paint(board, (0.36, 0.26, 0.17, 1))
sc = bpy.context.scene; r = sc.render; r.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "STUDIO"; sh.color_type = "MATERIAL"; sh.show_cavity = True; sh.show_shadows = True; sc.view_settings.view_transform = "Standard"
sc.world = sc.world or bpy.data.worlds.new("w"); sh.background_type = "VIEWPORT"; sh.background_color = (0.16, 0.17, 0.18)
head = rig.pose.bones["head"]; face = Vector((0, -1, 0)) # the soldier looks along -Y here
def camera(name, pos, to, lens): c = bpy.data.cameras.new(name); c.lens = lens; c.clip_start = 0.03; o = bpy.data.objects.new(name, c); bpy.context.collection.objects.link(o); o.location = pos; o.rotation_euler = (Vector(to) - Vector(pos)).to_track_quat("-Z", "Y").to_euler(); return o
sc.frame_set(1); eye0 = (head.matrix @ head.bone.matrix_local.inverted()) @ (at["head"] + Vector((0, -0.10, 0.09)))
cams = [camera("side", (-3.2, -0.5, 1.25), (0, -0.3, 1.0), 50), camera("front", (-0.9, -3.4, 1.4), (0, -0.1, 1.0), 50), camera("eyes", eye0, eye0 + face, 20)]
import tempfile; tmp = tempfile.mkdtemp(prefix="hs_view_"); r.resolution_x, r.resolution_y = 640, 720; n = len(frames)
for c in cams:
    sc.camera = c; r.image_settings.file_format = "PNG"; skull.hide_render = c.name == "eyes"
    if len(parts) > 1: board.hide_render = c.name == "front"
    for i in range(n):
        sc.frame_set(i + 1)
        if c.name == "eyes": c.location = (head.matrix @ head.bone.matrix_local.inverted()) @ (at["head"] + Vector((0, -0.10, 0.09)))
        r.filepath = os.path.join(tmp, "%s_%03d.png" % (c.name, i)); bpy.ops.render.render(write_still=True)
# the three views beside each other
new = bpy.data.scenes.new("film"); ed = new.sequence_editor_create().strips; times = [0] * 12 + [round(min(1, k / (LONG * 60)) * (n - 1)) for k in range(round(LONG * 60) + 1)] * 3; times += [x for x in times[12:12 + round(LONG * 60) + 1] for _ in range(4)]
for k, c in enumerate(cams):
    st = ed.new_image(c.name, os.path.join(tmp, "%s_%03d.png" % (c.name, times[0])), k + 1, 1)
    for t in times[1:]: st.elements.append("%s_%03d.png" % (c.name, t))
    st.frame_final_duration = len(times); st.transform.offset_x = (k - 1) * 640; st.blend_type = "ALPHA_OVER"
q = new.render; q.resolution_x, q.resolution_y, q.fps = 1920, 720, 60; new.frame_end = len(times); new.view_settings.view_transform = "Standard"; bpy.context.window.scene = new
for i in STILLS: new.frame_set(13 + i); q.image_settings.file_format = "PNG"; q.filepath = OUT[:-4] + "_%d.png" % i; bpy.ops.render.render(write_still=True, scene="film")
if hasattr(q.image_settings, "media_type"): q.image_settings.media_type = "VIDEO"
q.image_settings.file_format = "FFMPEG"; q.ffmpeg.format = "MPEG4"; q.ffmpeg.codec = "H264"; q.ffmpeg.constant_rate_factor = "LOW"; q.filepath = OUT; q.use_file_extension = False; bpy.ops.render.render(animation=True, scene="film")
import shutil; shutil.rmtree(tmp); print("T clip", OUT, len(times), "frames")