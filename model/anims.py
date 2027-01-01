"""The axe swing. Takes one still frame of the game's own two-handed pistol stance from the installed game and builds a level chop from it.
Every part of the body has its own timing: the hips start, then the back, the hands and last the head of the axe. Arms and legs are bent so that the hands stay on
the handle and the feet on the ground. Made twice: hs_swing moves the whole body, hs_swing_walk only what is above the hips (for walking and crouching).
python anims.py <out folder> [Arma 3 folder]"""
import math, os, re, struct, sys
import numpy as np
def lzo(src, i, n):
    """LZO1X decompress n bytes starting at src[i]; returns data, next index"""
    out = bytearray(); 
    def ext(i, base):
        t = 0
        while src[i] == 0: t += 255; i += 1
        return t + base + src[i], i + 1
    def copy(d, l):
        p = len(out) - d
        if p < 0: raise ValueError("bad distance")
        for k in range(l): out.append(out[p + k])
    t = src[i]; state = 0
    if t > 17:
        i += 1; t -= 17; out.extend(src[i:i + t]); i += t; state = 4 if t >= 4 else t
    while True:
        t = src[i]; i += 1
        if t < 16:
            if state == 0:
                if t == 0: t, i = ext(i, 15)
                l = t + 3; out.extend(src[i:i + l]); i += l; state = 4; continue
            b = src[i]; i += 1
            if state == 4: copy((1 << 11) + 1 + (t >> 2) + (b << 2), 3)
            else: copy(1 + (t >> 2) + (b << 2), 2)
            s = t & 3
        elif t >= 64:
            b = src[i]; i += 1; copy(1 + ((t >> 2) & 7) + (b << 3), (t >> 5) + 1); s = t & 3
        elif t >= 32:
            l = t & 31
            if l == 0: l, i = ext(i, 31)
            w = src[i] | src[i + 1] << 8; i += 2; copy(1 + (w >> 2), l + 2); s = w & 3
        else:
            h = (t & 8) << 11; l = t & 7
            if l == 0: l, i = ext(i, 7)
            w = src[i] | src[i + 1] << 8; i += 2; d = h + (w >> 2)
            if d == 0: return bytes(out), i
            copy(d + 0x4000, l + 2); s = w & 3
        out.extend(src[i:i + s]); i += s; state = s
def pbo(path, want):
    f = open(path, "rb"); ents = []
    def z():
        b = bytearray()
        while (c := f.read(1)) != b"\0": b += c
        return b.decode("latin1")
    while True:
        n = z(); m, o, r, t, s = struct.unpack("<5I", f.read(20))
        if m == 0x56657273:
            while z(): z()
            continue
        if not n: break
        ents.append((n, s))
    p = f.tell(); got = {}
    for n, s in ents:
        if re.search(want, n, re.I): f.seek(p); got[n] = f.read(s)
        p += s
    return got

def load(d):
    """A finished game animation: names, frames of (quaternion, move) for each bone, relative to its parent."""
    nb, = struct.unpack_from("<I", d, 29)
    i = 37; names = []
    for _ in range(nb): e = d.index(b"\0", i); names.append(d[i:e].decode()); i = e + 1
    i += 8; n, = struct.unpack_from("<I", d, i); i += 5 + 4 * n; frames = []
    for _ in range(n):
        c, fl = struct.unpack_from("<IB", d, i); i += 5
        raw, i = lzo(d, i, c * 14) if fl == 2 else (d[i:i + c * 14], i + c * 14)
        frames.append([struct.unpack_from("<4h3e", raw, k * 14) for k in range(c)])
    return names, frames


def mat(q):
    x, y, z, w = np.array(q[:4]) / np.linalg.norm(q[:4])
    m = np.eye(4)
    m[:3, :3] = np.array([[1-2*(y*y+z*z), 2*(x*y-z*w), 2*(x*z+y*w)], [2*(x*y+z*w), 1-2*(x*x+z*z), 2*(y*z-x*w)], [2*(x*z-y*w), 2*(y*z+x*w), 1-2*(x*x+y*y)]]).T
    m[:3, 3] = q[4:]
    return m


def quat(m):
    r = m[:3, :3].T
    w = math.sqrt(max(0, 1 + r[0, 0] + r[1, 1] + r[2, 2])) / 2
    x = math.copysign(math.sqrt(max(0, 1 + r[0, 0] - r[1, 1] - r[2, 2])) / 2, r[2, 1] - r[1, 2])
    y = math.copysign(math.sqrt(max(0, 1 - r[0, 0] + r[1, 1] - r[2, 2])) / 2, r[0, 2] - r[2, 0])
    z = math.copysign(math.sqrt(max(0, 1 - r[0, 0] - r[1, 1] + r[2, 2])) / 2, r[1, 0] - r[0, 1])
    return [int(round(v * 16384)) for v in (x, y, z, w)] + [float(v) for v in m[:3, 3]]


def turn(axis, deg, at):
    a = np.array(axis, float); a /= np.linalg.norm(a); t = math.radians(deg)
    k = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
    m = np.eye(4); m[:3, :3] = np.eye(3) + math.sin(t) * k + (1 - math.cos(t)) * k @ k
    m[:3, 3] = np.array(at) - m[:3, :3] @ np.array(at)
    return m


CHAIN = {"spine": "pelvis", "spine1": "spine", "spine2": "spine1", "spine3": "spine2", "weapon": "spine1", "neck": "spine3", "neck1": "neck", "head": "neck1"}
for s in ("left", "right"):
    CHAIN.update({s + "shoulder": "spine3", s + "arm": s + "shoulder", s + "armroll": s + "arm", s + "forearm": s + "armroll", s + "forearmroll": s + "forearm", s + "hand": s + "forearmroll"})
    CHAIN.update({s + "upleg": "pelvis", s + "uplegroll": s + "upleg", s + "leg": s + "uplegroll", s + "legroll": s + "leg", s + "foot": s + "legroll", s + "toebase": s + "foot"})
# where the joints are in the resting body (measured from the game's own frames); x is right, y up, z forwards
JOINT = {"rightarm": (0.203, 0.477, -0.05), "leftarm": (-0.203, 0.476, -0.05), "rightforearm": (0.383, 0.287, -0.069), "leftforearm": (-0.389, 0.287, -0.069), "righthand": (0.586, 0.066, -0.074), "lefthand": (-0.586, 0.066, -0.074),
         "spine1": (0, 0.139, -0.008), "spine2": (0, 0.243, -0.015), "spine3": (0, 0.434, -0.013), "neck": (0, 0.52, -0.03), "head": (0, 0.62, -0.01), "pelvis": (0, 0, 0),
         "rightupleg": (0.114, -0.06, 0), "leftupleg": (-0.114, -0.06, 0), "rightleg": (0.14, -0.467, 0.019), "leftleg": (-0.14, -0.467, 0.019),
         "rightfoot": (0.169, -0.889, -0.083), "leftfoot": (-0.169, -0.889, -0.083), "righttoebase": (0.174, -0.997, 0.03), "lefttoebase": (-0.174, -0.997, 0.03)}
HANDLE, EDGE = np.array((0.276, 0.878, 0.391)), np.array((0.0, -0.407, 0.9135))      # the axe in the ready stance: up the handle, and where the stone's edge points

# One track for each part: (seconds, value). They don't share their key times, or the swing would stop and start like a machine.
# The axe goes up over the right shoulder, comes down on a slant and is laid flat by the wrists just before it lands.
LONG, HIT = 1.30, 0.62
TRACKS = {
    "hips": [(0, 0), (0.10, -3), (0.33, 18), (0.40, 18), (0.58, -12), (0.70, -17), (0.92, -6), (1.17, 1.5), (LONG, 0)],                      # degrees to the right
    "back": [(0, 0), (0.13, -4), (0.41, 24), (0.46, 24), (0.62, -8), (0.74, -16), (0.96, -4), (1.19, 2), (LONG, 0)],                         # on top of the hips
    "lean": [(0, 0), (0.12, 4), (0.40, -7), (0.45, -6), (0.63, 13), (0.73, 17), (0.95, 7), (1.18, -1.5), (LONG, 0)],                         # forwards
    "side": [(0, 0), (0.12, 2), (0.39, -9), (0.45, -8), (0.62, 7), (0.73, 10), (0.96, 1), (1.18, -1), (LONG, 0)],                            # towards the left
    "shift": [(0, (0, 0, 0)), (0.12, (-0.01, -0.03, 0.01)), (0.37, (0.05, 0.005, -0.055)), (0.43, (0.05, 0.00, -0.045)), (0.63, (-0.03, -0.105, 0.075)), (0.72, (-0.035, -0.12, 0.085)), (0.96, (-0.01, -0.04, 0.02)), (1.18, (0, 0.004, -0.004)), (LONG, (0, 0, 0))],  # the hips, in metres
    "heel": [(0, 0), (0.42, 0), (0.62, 16), (0.72, 22), (0.96, 6), (1.14, 0), (LONG, 0)],                                                    # the right heel comes up as the weight goes left
    "hand": [(0, (0, 0, 0)), (0.12, (-0.02, -0.06, 0.02)), (0.27, (0.10, 0.03, -0.12)), (0.44, (0.25, 0.04, -0.29)), (0.49, (0.255, 0.035, -0.28)), (0.56, (0.13, -0.02, -0.10)), (HIT, (-0.04, -0.17, 0.03)), (0.71, (-0.055, -0.19, 0.03)), (0.82, (0.01, -0.18, -0.06)), (0.97, (0.045, -0.10, -0.09)), (1.16, (0.01, 0.02, -0.01)), (LONG, (0, 0, 0))],
    "up": [(0, None), (0.12, (0.14, 0.76, 0.63)), (0.27, (0.40, 0.91, 0.02)), (0.44, (0.48, 0.76, -0.44)), (0.49, (0.55, 0.70, -0.46)), (0.555, (0.80, 0.50, 0.30)), (0.59, (0.52, 0.24, 0.80)), (HIT, (0.00, 0.06, 1.0)), (0.71, (-0.04, 0.03, 1.0)), (0.82, (0.10, 0.28, 0.95)), (0.97, (0.22, 0.60, 0.77)), (1.16, (0.27, 0.90, 0.33)), (LONG, None)],   # where the handle points
    "edge": [(0, None), (0.27, (-0.10, 0.05, 0.99)), (0.44, (-0.10, 0.45, 0.88)), (0.49, (-0.15, 0.40, 0.90)), (0.555, (-0.40, -0.55, 0.73)), (HIT, (-0.96, -0.28, 0.02)), (0.71, (-0.96, -0.28, 0.0)), (0.84, (-0.70, -0.62, 0.30)), (0.98, (-0.25, -0.60, 0.76)), (1.16, None), (LONG, None)],
    "slide": [(0, 0), (0.30, -0.06), (HIT, -0.09), (0.84, -0.08), (1.14, 0), (LONG, 0)],                                                     # the left hand, along the handle
}
LOOK = 0.68                                                                                                                                 # how much the eyes stay on the tree; the rest moves with the body
unit = lambda v: np.array(v, float) / np.linalg.norm(v)


def frame(along, side):
    a = unit(along); b = np.array(side, float); b = unit(b - a * (a @ b))
    return np.array((a, b, np.cross(a, b))).T


def rigid(r, old, new):
    """Turn by r, and carry the point old to new."""
    m = np.eye(4); m[:3, :3] = r; m[:3, 3] = np.array(new) - r @ np.array(old); return m


def spin(r, part):
    """Part of a turn."""
    t = math.degrees(math.acos(max(-1, min(1, (np.trace(r) - 1) / 2))))
    if t < 1e-4: return np.eye(3)
    ax = np.array((r[2, 1] - r[1, 2], r[0, 2] - r[2, 0], r[1, 0] - r[0, 1]))
    if np.linalg.norm(ax) < 1e-6: ax = np.linalg.svd(r - np.eye(3))[2][2]
    return turn(ax, t * part, (0, 0, 0))[:3, :3]


def smooth(ts, vs, t):
    """A curve through the keys that never overshoots them (Fritsch-Carlson)."""
    ts = np.array(ts, float); vs = np.array(vs, float); h = np.diff(ts); d = np.diff(vs, axis=0) / h.reshape(-1, *[1] * (vs.ndim - 1))
    m = np.zeros_like(vs)
    for i in range(1, len(ts) - 1):
        w1, w2 = 2 * h[i] + h[i - 1], h[i] + 2 * h[i - 1]; same = d[i - 1] * d[i] > 0
        m[i] = np.where(same, (w1 + w2) / (w1 / np.where(same, d[i - 1], 1) + w2 / np.where(same, d[i], 1)), 0)
    k = min(max(int(np.searchsorted(ts, t, "right")) - 1, 0), len(h) - 1); u = (t - ts[k]) / h[k]
    return (2*u**3 - 3*u**2 + 1) * vs[k] + (u**3 - 2*u**2 + u) * h[k] * m[k] + (3*u**2 - 2*u**3) * vs[k + 1] + (u**3 - u**2) * h[k] * m[k + 1]


def elbow(s, h, a, b, hint):
    """Where the elbow goes for a shoulder at s and a wrist at h; hint is the side it points to. Also how far the hand is out of reach."""
    v = h - s; d = np.linalg.norm(v); far = max(0, d - (a + b) * 0.995); d2 = min(d, (a + b) * 0.995); v = v / d
    x = (a * a - b * b + d2 * d2) / (2 * d2); y = math.sqrt(max(0, a * a - x * x)); n = unit(np.array(hint) - v * (v @ np.array(hint)))
    return s + v * x + n * y, far


def swing(names, frames, N, whole=True, roll=None):
    L = {n: mat(q) for n, q in zip(names, frames[0])}
    def world(n, l): return (world(CHAIN[n], l) if n in CHAIN else np.eye(4)) @ l[n]
    W0 = {n: world(n, L) for n in L if n in CHAIN or n == "pelvis"}
    P = {n: (W0[n] @ np.array(JOINT[n] + (1,)))[:3] for n in JOINT}; grip = P["righthand"]
    def track(name, t):
        k = TRACKS[name]; rest = {"up": HANDLE, "edge": EDGE}.get(name); return smooth([a for a, _ in k], [rest if b is None else b for _, b in k], t)
    def limb(new, top, mid, end, tops, mids, a0, b0, hint, turned):
        """Bend a limb so that its end is where new[end] already is."""
        e, far = elbow(a0, b0, np.linalg.norm(P[mid] - P[top]), np.linalg.norm(P[end] - P[mid]), hint)
        n0 = np.cross(P[mid] - P[top], P[end] - P[top]); n1 = np.cross(e - a0, b0 - a0)
        ru = frame(e - a0, n1) @ frame(P[mid] - P[top], n0).T; rl = frame(b0 - e, n1) @ frame(P[end] - P[mid], n0).T
        for b in tops: new[b] = rigid(ru, P[top], a0) @ W0[b]
        new[mids[0]] = rigid(rl, P[mid], e) @ W0[mids[0]]
        extra = rl.T @ turned; ax = unit(rl.T @ (b0 - e)); ax0 = unit(P[end] - P[mid])            # half of the roll is taken by the lower half
        tw = 2 * math.degrees(math.atan2(np.array((extra[2, 1] - extra[1, 2], extra[0, 2] - extra[2, 0], extra[1, 0] - extra[0, 1])) @ ax, 1 + np.trace(extra)))
        tw = (tw + 180) % 360 - 180
        new[mids[1]] = rigid(rl @ turn(ax, tw / 2, (0, 0, 0))[:3, :3], P[end], b0) @ W0[mids[1]]
        return far, math.degrees(math.acos(max(-1, min(1, (rl @ ax0) @ (turned @ ax0)))))
    def shoulder(s, sg, T, wr):
        """The shoulder reaches after the hand: the collarbone turns a third of the way that the arm has turned."""
        c = np.array((sg * 0.03, 0.46, -0.01, 1)); c = (W0[s + "shoulder"] @ c)[:3]; a = unit(P[s + "hand"] - c); b = unit((np.linalg.inv(T) @ np.append(wr, 1))[:3] - c)
        ax = np.cross(a, b); n = np.linalg.norm(ax); ang = math.degrees(math.atan2(n, a @ b)) * 0.33
        return T @ turn(ax / n, min(ang, 16), c) if n > 1e-5 else T
    F0 = frame(HANDLE, EDGE); out = []; worst = 0; bend = {"right": 0, "left": 0}; best = []; palm = (P["righthand"] + P["lefthand"]) / 2 + np.array((0, 0, 0.08))
    for i in range(N):
        t = i / (N - 1) * LONG; new = dict(W0); hips, back = track("hips", t), track("back", t)
        jolt = math.sin(2 * math.pi * 13 * (t - HIT)) * math.exp(-(t - HIT) * 20) if t > HIT else 0    # the blow runs back through the handle
        T = np.eye(4)
        if whole: T[:3, 3] = track("shift", t); T = T @ turn((0, 1, 0), hips, P["pelvis"])
        else: back = back + 0.8 * hips
        hip = T; new["pelvis"] = T @ W0["pelvis"]; new["spine"] = T @ W0["spine"]
        for b in ("spine1", "spine2", "spine3"):
            T = T @ turn((0, 1, 0), back / 3, P[b]) @ turn((1, 0, 0), (track("lean", t) + 2 * jolt) / 3, P[b]) @ turn((0, 0, 1), track("side", t) / 3, P[b]); new[b] = T @ W0[b]
        new["weapon"] = T @ W0["weapon"]                                                          # a rifle on the back stays on the back
        for b, part in (("neck", 0.5), ("neck1", 0.5), ("head", 1.0)):
            p = P["neck"] if b != "head" else P["head"]; q = (T @ np.append(p, 1))[:3]
            new[b] = rigid(T[:3, :3] @ spin(T[:3, :3].T, part * LOOK) @ turn((1, 0, 0), part * 2.5 * jolt, (0, 0, 0))[:3, :3], p, q) @ W0[b]
        R = frame(track("up", t), track("edge", t)) @ F0.T @ turn((1, 0, 0), -3 * jolt, (0, 0, 0))[:3, :3]
        right = rigid(R, grip, grip + track("hand", t) + np.array((0.010, 0.006, -0.008)) * jolt)
        for s, sg in (("right", 1), ("left", -1)):
            hand = right if s == "right" else right @ rigid(np.eye(3), (0, 0, 0), unit(HANDLE) * float(track("slide", t)))
            new[s + "hand"] = hand @ W0[s + "hand"]
            if s == "left":                                                                            # the left hand rolls round the handle, so that its wrist stays straight
                sh = (shoulder(s, sg, T, (hand @ np.append(P[s + "hand"], 1))[:3]) @ np.append(P[s + "arm"], 1))[:3]; base = hand; ax0 = unit(P[s + "hand"] - P[s + "forearm"])
                def bent(g):
                    h = base @ turn(HANDLE, g, palm); w = (h @ np.append(P[s + "hand"], 1))[:3]; v = unit(P[s + "hand"] - P[s + "arm"]); k = P[s + "forearm"] - P[s + "arm"]; k = unit(k - v * (v @ k))
                    e, far = elbow(sh, w, np.linalg.norm(P[s + "forearm"] - P[s + "arm"]), np.linalg.norm(P[s + "hand"] - P[s + "forearm"]), T[:3, :3] @ k + np.array((-0.25, -0.25, 0)))
                    return math.degrees(math.acos(max(-1, min(1, unit(w - e) @ (h[:3, :3] @ ax0))))) + 0.35 * abs(g) + 2000 * far
                if roll is None: best.append(min(range(-80, 81, 5), key=bent))
                else: hand = base @ turn(HANDLE, roll[i], palm); new[s + "hand"] = hand @ W0[s + "hand"]
            wr = (hand @ np.append(P[s + "hand"], 1))[:3]; C = shoulder(s, sg, T, wr); new[s + "shoulder"] = C @ W0[s + "shoulder"]; sh = (C @ np.append(P[s + "arm"], 1))[:3]
            v0 = unit(P[s + "hand"] - P[s + "arm"]); h0 = P[s + "forearm"] - P[s + "arm"]; h0 = unit(h0 - v0 * (v0 @ h0))
            up = max(0, wr[1] - sh[1]); ease = min(1, t / 0.12, (LONG - t) / 0.12)
            far, b = limb(new, s + "arm", s + "forearm", s + "hand", (s + "arm", s + "armroll"), (s + "forearm", s + "forearmroll"), sh, wr, T[:3, :3] @ h0 + ease * np.array((sg * (0.25 + 1.2 * up), -0.25, 0)), hand[:3, :3])
            worst = max(worst, far); bend[s] = max(bend[s], b)
            if not whole: continue
            heel = float(track("heel", t)) if s == "right" else 0.0
            foot = turn((0, 1, 0), -0.6 * heel, P[s + "toebase"]) @ turn((1, 0, 0), heel, P[s + "toebase"])
            new[s + "foot"] = foot @ W0[s + "foot"]; new[s + "toebase"] = turn((0, 1, 0), -0.6 * heel, P[s + "toebase"]) @ W0[s + "toebase"]
            top = (hip @ np.append(P[s + "upleg"], 1))[:3]; end = (foot @ np.append(P[s + "foot"], 1))[:3]
            v0 = unit(P[s + "foot"] - P[s + "upleg"]); h0 = P[s + "leg"] - P[s + "upleg"]
            far, b = limb(new, s + "upleg", s + "leg", s + "foot", (s + "upleg", s + "uplegroll"), (s + "leg", s + "legroll"), top, end, unit(h0 - v0 * (v0 @ h0)), foot[:3, :3]); worst = max(worst, far)
        loc = dict(L); loc["pelvis"] = new["pelvis"]
        for n in CHAIN: loc[n] = np.linalg.inv(new[CHAIN[n]]) @ new[n]
        out.append(loc)
    if roll is None:                                                                                # second round, with that roll smoothed
        ts = np.linspace(0, LONG, N); w = np.exp(-((ts[:, None] - ts[None]) / 0.05) ** 2 / 2); r = (w @ np.array(best, float)) / w.sum(1)
        return swing(names, frames, N, whole, r * np.clip(np.minimum(ts, LONG - ts) / 0.15, 0, 1))
    return out, worst, bend


if __name__ == "__main__":
    out, arma = sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else r"E:\Program Files (x86)\Steam\steamapps\common\Arma 3"
    d = list(pbo(os.path.join(arma, "Addons", "anims_f_data.pbo"), r"ras.pst.amovpercmstpsraswpstdnon\.rtm$").values())[0]
    names, frames = load(d)
    for name, whole in (("hs_swing", True), ("hs_swing_walk", False)):
        N = int(LONG * 60) + 1; times = [i / (N - 1) for i in range(N)]; body = b""
        poses, far, bend = swing(names, frames, N, whole)
        for new in poses:
            raw = b"".join(struct.pack("<4h3e", *quat(new[n])) for n in names)
            body += struct.pack("<IB", len(names), 2)
            n = len(raw) - 3 - 15; z = (n - 1) // 255                       # packed as one plain run
            body += b"\0" + b"\0" * z + bytes([n - 255 * z]) + raw + b"\x11\0\0"
        tail = d.index(names[-1].encode() + b"\0", 37) + len(names[-1]) + 1
        h = bytearray(d[:tail]); struct.pack_into("<3f", h, 9, 0, 0, 0); struct.pack_into("<I", h, 21, N)
        done = bytes(h) + d[tail:tail + 8] + struct.pack("<IB", N, 0) + struct.pack("<%df" % N, *times) + body
        n2, f2 = load(done)
        off = max(abs(a - b) for g in (f2[0], f2[-1]) for p, q in zip(g, frames[0]) for a, b in zip(p[4:], q[4:]))
        assert n2 == names and len(f2) == N and off < 0.02, off          # begins and ends exactly in the stance
        open(os.path.join(out, name + ".rtm"), "wb").write(done)
        print("%s written: %d frames, out of reach by %.3f m at most, wrists bent %.0f and %.0f degrees at most, hits at %.2f s" % (name, N, far, bend["right"], bend["left"], HIT))
