"""Write Homestead's surfaces as Material Maker projects (.ptex), one for each picture. python recipes.py <out folder>
All of the pattern is our own shader code below; Material Maker runs it. paint.ps1 turns the projects into the PNGs in model/painted.

The wood sheet is 4 m along the grain and 2 m across: ten different boards, 0.2 m each. models.py fits every plank to one of them.
Colour files end in _co, bump in _nohq, shine in _smdi. x runs along the picture, y down it, both 0 to 1."""
import json, os, sys

OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)

COMMON = """
float hs_h(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float hs_n(vec2 p, vec2 per) {
    vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
    vec2 a = mod(i, per), b = mod(i + 1.0, per);
    return mix(mix(hs_h(a), hs_h(vec2(b.x, a.y)), f.x), mix(hs_h(vec2(a.x, b.y)), hs_h(b), f.x), f.y);
}
float hs_f(vec2 uv, vec2 s, int oct, float fall) {
    float v = 0.0, a = 1.0, t = 0.0;
    for (int i = 0; i < oct; i++) { v += a * hs_n(uv * s + 17.0 * float(i), s); t += a; a *= fall; s *= 2.0; }
    return v / t;
}
"""

# hs_board: x = growth ring 0..1, y = knot, z = crack, w = height in millimetres. hs_more: x = edge dirt, y = nail, z = rust round the nail, w = fibres
WOOD = """
void hs_wood(vec2 uv, out vec4 A, out vec4 B) {
    float k = floor(uv.y * 10.0), y = fract(uv.y * 10.0), x = uv.x * 4.0, ym = y * 0.2;
    vec2 r1 = vec2(hs_h(vec2(k, 3.1)), hs_h(vec2(k, 7.7))), r2 = vec2(hs_h(vec2(k, 11.3)), hs_h(vec2(k, 19.9)));
    float bend = 0.030 * (hs_n(vec2(x * 0.8, k * 9.0 + 0.5), vec2(999.0)) - 0.5) + 0.006 * (hs_n(vec2(x * 4.0, k * 5.0 + 0.5), vec2(999.0)) - 0.5);
    // knots push the rings aside
    float knot = 0.0, push = 0.0, rim = 0.0;
    for (int i = 0; i < 4; i++) {
        vec2 q = vec2(k * 7.0 + float(i), 41.0);
        if (hs_h(q + 5.0) > 0.62) continue;
        vec2 at = vec2((float(i) + 0.15 + 0.7 * hs_h(q)), 0.03 + 0.14 * hs_h(q + 1.0));
        float rad = mix(0.006, 0.017, hs_h(q + 2.0));
        vec2 d = vec2((x - at.x) * 0.72, ym - at.y);
        d += 0.0016 * (vec2(hs_n(vec2(x, ym) * 160.0, vec2(9999.0)), hs_n(vec2(x, ym) * 160.0 + 50.0, vec2(9999.0))) - 0.5);
        float e = length(d);
        push += rad * 1.5 * exp(-pow(e / (rad * 2.3), 2.0)) * sign(d.y + 0.0001) * smoothstep(0.0, rad, abs(d.y));
        knot = max(knot, 1.0 - smoothstep(rad * 0.82, rad, e));
        rim = max(rim, (1.0 - smoothstep(rad, rad * 1.7, e)));
    }
    // the board is a slice of a trunk: rings round a heart that lies somewhere beside or below it
    float heart = mix(-0.10, 0.30, r1.x), deep = mix(0.015, 0.16, r1.y * r1.y) + 0.035 * hs_n(vec2(x * 0.45, k * 3.0 + 0.5), vec2(999.0));
    float r = length(vec2(ym - heart + bend - push, deep));
    r += 0.0011 * (hs_n(vec2(x * 2.2, ym * 90.0 + k * 31.0), vec2(9999.0)) - 0.5);
    float t = r / mix(0.0065, 0.0105, r2.x) + 0.35 * hs_n(vec2(r * 60.0, k), vec2(9999.0)), f = fract(t);
    float ring = smoothstep(0.12, 0.88, f) * (1.0 - smoothstep(0.90, 1.0, f)) * (0.55 + 0.45 * hs_h(vec2(floor(t), k)));
    float fib = 0.6 * hs_n(vec2(x * 9.0, (ym + bend) * 900.0 + k * 77.0), vec2(99999.0)) + 0.4 * hs_n(vec2(x * 30.0, (ym + bend) * 520.0 + k * 13.0), vec2(99999.0));
    // drying cracks follow the grain, some boards have more
    float line = hs_n(vec2(x * 1.6 + k * 5.0, (ym + bend) * 230.0 + k * 21.0), vec2(9999.0)), where_ = hs_n(vec2(x * 1.1 + 40.0, ym * 14.0 + k * 9.0), vec2(9999.0));
    float crack = smoothstep(0.86, 0.96, line) * smoothstep(0.50, 0.75, where_ + 0.22 * (r2.y - 0.5));
    // sawn edges: a little uneven, worn round and dirty
    float edge = min(ym, 0.2 - ym) - 0.0012 * hs_n(vec2(x * 22.0, k), vec2(9999.0));
    float bevel = smoothstep(-0.0005, 0.0045, edge), dirt = 1.0 - smoothstep(0.0, 0.022, edge + 0.012 * (hs_n(vec2(x * 7.0, ym * 60.0 + k * 3.0), vec2(9999.0)) - 0.5));
    dirt = max(dirt * 0.8, 0.7 * (1.0 - smoothstep(0.0, 0.35, x + 0.25 * (hs_n(vec2(x * 6.0, ym * 40.0 + k * 4.0), vec2(9999.0)) - 0.5))));
    // nail heads where the wall's rails are
    float nail = 0.0, rust = 0.0;
    for (int i = 0; i < 3; i++) for (int j = 0; j < 2; j++) {
        vec2 q = vec2(k * 3.0 + float(i), float(j) + 60.0);
        vec2 d = vec2(x - (0.1 + 1.4 * float(i)) - 0.014 * (hs_h(q) - 0.5), ym - (0.055 + 0.09 * float(j)) - 0.012 * (hs_h(q + 9.0) - 0.5));
        nail = max(nail, 1.0 - smoothstep(0.0042, 0.0054, length(d)));
        float run = d.x < 0.0 ? 0.35 : 1.0;                                    // the stain runs down the board
        rust = max(rust, (1.0 - smoothstep(0.003, 0.016, abs(d.y) + 0.004 * hs_n(vec2(x * 40.0, ym * 200.0), vec2(9999.0)))) * (1.0 - smoothstep(0.0, 0.09, abs(d.x) * run)));
    }
    float h = 0.55 * bevel - 0.16 * (1.0 - ring) * (1.0 - knot) + 0.13 * fib - 0.9 * crack + 0.10 * knot + 0.45 * nail - 0.35 * smoothstep(0.0, 0.5, rust) * (1.0 - nail);
    A = vec4(ring, knot, crack, h); B = vec4(dirt, nail, rust, fib);
}
vec3 hs_plank(vec2 uv, vec3 pale, vec3 late, vec3 grey, float weather) {
    vec4 A, B; hs_wood(uv, A, B);
    float k = floor(uv.y * 10.0), x = uv.x * 4.0, ym = fract(uv.y * 10.0) * 0.2;
    vec3 c = mix(pale, late, A.x * 0.85);
    c *= 0.86 + 0.28 * B.w;
    float w = weather * (0.45 + 0.9 * hs_n(vec2(x * 1.3 + k * 11.0, ym * 16.0 + k * 3.0), vec2(9999.0))) + 0.25 * (hs_h(vec2(k, 88.0)) - 0.5);
    c = mix(c, grey * (0.72 + 0.4 * B.w) * (1.0 - 0.30 * A.x), clamp(w, 0.0, 0.95));
    c *= 0.88 + 0.22 * hs_h(vec2(k, 23.0));                                    // no two boards alike
    c = mix(c, late * 0.42 * (0.8 + 0.5 * B.w), A.y * 0.88);
    c *= 1.0 - 0.80 * A.z;
    c = mix(c, c * vec3(0.50, 0.48, 0.46), B.x);
    c = mix(c, vec3(0.20, 0.095, 0.045), B.z * 0.55);
    c = mix(c, vec3(0.17, 0.155, 0.145) * (0.7 + 0.6 * B.w), B.y);
    return c;
}
vec3 hs_woodbump(vec2 uv) {
    vec4 a, b, c, B; vec2 e = vec2(1.0 / 2048.0, 0.0);
    hs_wood(uv, a, B); hs_wood(uv + e.xy, b, B); hs_wood(uv + e.yx, c, B);
    // metres: a dot is 2 mm along the board and 1 mm across it
    vec2 g = vec2((b.w - a.w) / 1.95, (c.w - a.w) / 0.98) * 1.5;
    return normalize(vec3(-g.x, g.y, 1.0)) * 0.5 + 0.5;
}
vec3 hs_woodshine(vec2 uv) { vec4 A, B; hs_wood(uv, A, B); return vec3(1.0, clamp(0.05 + 0.05 * A.x + 0.25 * B.y - 0.05 * B.x, 0.0, 1.0), 0.22 + 0.25 * B.y); }
"""

IRON = """
vec4 hs_metal(vec2 uv) { // rust, scratches, dents, height
    float rust = smoothstep(0.50, 0.66, hs_f(uv, vec2(9.0), 6, 0.6) * 0.75 + 0.25 * hs_f(uv + 0.3, vec2(60.0), 3, 0.5));
    float scr = smoothstep(0.80, 0.95, hs_n(uv * vec2(4.0, 480.0) + vec2(0.0, 6.0) * hs_n(uv * 3.0, vec2(3.0)), vec2(4.0, 480.0))) * smoothstep(0.45, 0.7, hs_f(uv, vec2(7.0), 3, 0.5));
    float dent = hs_f(uv, vec2(26.0), 2, 0.4), pit = hs_f(uv, vec2(150.0), 2, 0.6);
    return vec4(rust, scr, dent, 1.2 * dent + rust * (0.25 + 0.8 * pit) - 0.25 * scr);
}
vec3 hs_ironcolour(vec2 uv) {
    vec4 m = hs_metal(uv); float a = hs_f(uv + 0.2, vec2(5.0), 4, 0.5), b = hs_f(uv + 0.7, vec2(90.0), 3, 0.6);
    vec3 c = mix(vec3(0.105, 0.103, 0.102), vec3(0.185, 0.18, 0.175), 0.6 * a + 0.4 * b); c = mix(c, vec3(0.36, 0.35, 0.34), 0.7 * m.y);
    return mix(c, mix(vec3(0.115, 0.055, 0.032), vec3(0.27, 0.135, 0.065), b), m.x * 0.9);
}
vec3 hs_ironbump(vec2 uv) { float e = 1.0 / 1024.0, a = hs_metal(uv).w; return normalize(vec3(-(hs_metal(uv + vec2(e, 0.0)).w - a), hs_metal(uv + vec2(0.0, e)).w - a, 0.42)) * 0.5 + 0.5; }
vec3 hs_ironshine(vec2 uv) { vec4 m = hs_metal(uv); return vec3(1.0, clamp(0.34 * (1.0 - m.x) + 0.3 * m.y + 0.03, 0.0, 1.0), 0.5 - 0.3 * m.x); }
"""

BARK = """
vec2 hs_ridge(vec2 uv) { // broken ridges along the trunk, deep furrows between them
    vec2 w = uv + vec2(0.0, 0.05) * (hs_f(uv, vec2(4.0, 5.0), 4, 0.5) - 0.5) + vec2(0.0, 0.016) * (hs_f(uv + 0.4, vec2(14.0, 12.0), 3, 0.5) - 0.5);
    float a = abs(hs_f(w, vec2(3.0, 15.0), 2, 0.45) - 0.5) * 2.0, b = abs(hs_f(w + 0.37, vec2(7.0, 31.0), 3, 0.55) - 0.5) * 2.0;
    float cross_ = smoothstep(0.60, 0.78, hs_f(w + 0.6, vec2(26.0, 9.0), 3, 0.5));
    float ridge = smoothstep(0.02, 0.42, a) * 0.62 + smoothstep(0.0, 0.45, b) * 0.38;
    return vec2(clamp(ridge * (1.0 - 0.45 * cross_) * (0.72 + 0.45 * hs_f(uv, vec2(24.0, 120.0), 4, 0.6)), 0.0, 1.0), hs_f(uv + 0.2, vec2(5.0, 12.0), 3, 0.5));
}
vec3 hs_barkcolour(vec2 uv) { vec2 r = hs_ridge(uv); float n = hs_f(uv + 0.1, vec2(30.0, 90.0), 4, 0.6); vec3 c = mix(vec3(0.055, 0.042, 0.033), mix(vec3(0.20, 0.155, 0.12), vec3(0.27, 0.23, 0.19), r.y), r.x) * (0.65 + 0.7 * n); return mix(c, vec3(0.17, 0.19, 0.11), 0.4 * smoothstep(0.55, 0.75, hs_f(uv + 0.6, vec2(6.0), 4, 0.55)) * r.x); }
vec3 hs_barkbump(vec2 uv) { float e = 1.0 / 1024.0, a = hs_ridge(uv).x; return normalize(vec3(-(hs_ridge(uv + vec2(e, 0.0)).x - a), hs_ridge(uv + vec2(0.0, e)).x - a, 0.14)) * 0.5 + 0.5; }
"""

FELT = """
vec2 hs_tar(vec2 uv) { float grit = hs_n(uv * 420.0, vec2(420.0)), fold = hs_f(uv, vec2(3.0, 8.0), 4, 0.45); return vec2(grit, fold); }
vec3 hs_feltcolour(vec2 uv) {
    vec2 t = hs_tar(uv); float wear = smoothstep(0.5, 0.75, hs_f(uv + 0.3, vec2(7.0), 5, 0.6)), moss = smoothstep(0.60, 0.78, hs_f(uv + 0.8, vec2(5.0), 5, 0.6));
    vec3 c = mix(vec3(0.075, 0.078, 0.082), vec3(0.19, 0.187, 0.18), 0.65 * t.x + 0.35 * t.y); c = mix(c, c * 0.5, wear * 0.7);
    return mix(c, vec3(0.115, 0.13, 0.06) * (0.6 + 0.8 * t.x), moss * 0.65);
}
vec3 hs_feltbump(vec2 uv) { float e = 1.0 / 1024.0; vec2 a = hs_tar(uv), b = hs_tar(uv + vec2(e, 0.0)), c = hs_tar(uv + vec2(0.0, e)); vec2 k = vec2(0.35, 5.0); return normalize(vec3(-dot(b - a, k), dot(c - a, k), 0.9)) * 0.5 + 0.5; }
"""

PICTURES = {
    "wood1_co": (WOOD, "hs_plank($uv, vec3(0.385, 0.300, 0.210), vec3(0.235, 0.160, 0.100), vec3(0.310, 0.285, 0.255), 0.62)", 11),
    "wood2_co": (WOOD, "hs_plank($uv, vec3(0.330, 0.255, 0.178), vec3(0.200, 0.135, 0.085), vec3(0.270, 0.247, 0.222), 0.70)", 11),
    "wood_nohq": (WOOD, "hs_woodbump($uv)", 11), "wood_smdi": (WOOD, "hs_woodshine($uv)", 11),
    "iron_co": (IRON, "hs_ironcolour($uv)", 10), "iron_nohq": (IRON, "hs_ironbump($uv)", 10), "iron_smdi": (IRON, "hs_ironshine($uv)", 10),
    "bark_co": (BARK, "hs_barkcolour($uv)", 10), "bark_nohq": (BARK, "hs_barkbump($uv)", 10),
    "felt_co": (FELT, "hs_feltcolour($uv)", 10), "felt_nohq": (FELT, "hs_feltbump($uv)", 10),
}
for name, (code, what, size) in PICTURES.items():
    white = {"r": 1, "g": 1, "b": 1, "a": 1, "type": "Color"}
    d = {"type": "graph", "name": name, "label": "Graph", "node_position": {"x": 0, "y": 0}, "parameters": {},
         "connections": [{"from": "paint", "from_port": 0, "to": "Material", "to_port": 0}],
         "nodes": [{"name": "Material", "type": "material", "node_position": {"x": 300, "y": 0}, "export_paths": {}, "parameters": {
                        "albedo_color": white, "ao": 1, "depth_scale": 0, "emission_energy": 1, "metallic": 0, "normal": 1, "roughness": 1, "size": size, "sss": 0}},
                   {"name": "paint", "type": "shader", "node_position": {"x": 0, "y": 0}, "parameters": {}, "seed": 0, "seed_locked": True, "shader_model": {
                        "name": name, "code": "", "global": COMMON + code, "inputs": [], "instance": "", "parameters": [], "outputs": [{"rgb": what, "type": "rgb"}]}}]}
    json.dump(d, open(os.path.join(OUT, name + ".ptex"), "w"), indent=1)
print(" ".join("%s:%d" % (n, 2 ** p[2]) for n, p in PICTURES.items()))
