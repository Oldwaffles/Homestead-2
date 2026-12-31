"""The axe swing. Takes one still frame of the game's own two-handed pistol stance from the installed game, and swings the arms, hands and axe through it.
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


CHAIN = {"spine": "pelvis", "spine1": "spine", "spine2": "spine1", "spine3": "spine2", "weapon": "spine1"}
for s in ("left", "right"): CHAIN.update({s + "shoulder": "spine3", s + "arm": s + "shoulder", s + "armroll": s + "arm", s + "forearm": s + "armroll", s + "forearmroll": s + "forearm", s + "hand": s + "forearmroll"})
JOINT = {"rightarm": (0.203, 0.477, -0.05), "leftarm": (-0.203, 0.476, -0.05), "righthand": (0.586, 0.066, -0.074), "lefthand": (-0.586, 0.066, -0.074)}
# time, arms raised (degrees), extra turn of the wrists: ready, wound up over the right shoulder, struck, stuck in the wood, ready
KEYS = [(0, 0, 0), (0.14, 30, -14), (0.29, 66, -40), (0.34, 69, -43), (0.41, 48, -14), (0.48, 4, 28), (0.52, -19, 38), (0.63, -17, 35), (0.80, -5, 10), (1, 0, 0)]

if __name__ == "__main__":
    out, arma = sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else r"E:\Program Files (x86)\Steam\steamapps\common\Arma 3"
    d = list(pbo(os.path.join(arma, "Addons", "anims_f_data.pbo"), r"ras.pst.amovpercmstpsraswpstdnon\.rtm$").values())[0]
    names, frames = load(d)
    L = {n: mat(q) for n, q in zip(names, frames[0])}
    def world(n, l): return (world(CHAIN[n], l) if n in CHAIN else np.eye(4)) @ l[n]
    at = lambda n, l: (world(n, l) @ np.array(JOINT[n] + (1,)))[:3]
    ls, rs, grip = at("leftarm", L), at("rightarm", L), (at("righthand", L) + at("lefthand", L)) / 2
    fwd = 1 if grip[2] > (ls + rs)[2] / 2 else -1
    print("shoulders", ls.round(2), rs.round(2), "hands", at("righthand", L).round(2), at("lefthand", L).round(2), "forwards is", fwd)
    axis = np.array((1.0, -0.42, 0.0))                          # leaning, so the axe comes down from the right shoulder to the left
    N, body = 28, b""
    times = [i / (N - 1) for i in range(N)]
    for t in times:
        k = next(j for j in range(len(KEYS) - 1) if t <= KEYS[j + 1][0] + 1e-9)
        (t0, a0, b0), (t1, a1, b1) = KEYS[k], KEYS[k + 1]
        u = (t - t0) / (t1 - t0); u = u * u * (3 - 2 * u) if t0 < 0.34 or t0 >= 0.52 else u
        up, wrist = a0 + (a1 - a0) * u, b0 + (b1 - b0) * u
        S = turn(axis, -fwd * up, (ls + rs) / 2)
        W = S @ turn((1, 0, 0), fwd * wrist, grip)
        new = dict(L)
        Q = turn((1, 0, 0), fwd * 0.30 * max(0, up), ls) if up > 0 else S     # the left hand lets go and drops a little, then takes hold again
        for n, move in (("leftarm", Q), ("rightarm", S), ("lefthand", Q if up > 0 else W), ("righthand", W), ("weapon", W)):
            p = world(CHAIN[n], L if n.endswith("arm") or n == "weapon" else new)
            new[n] = np.linalg.inv(p) @ move @ world(n, L)
        if t in (0, 1) or abs(t - 0.34) < 0.02 or abs(t - 0.52) < 0.02: print("%.2f hands at" % t, at("righthand", new).round(2), at("lefthand", new).round(2))
        raw = b"".join(struct.pack("<4h3e", *quat(new[n])) for n in names)
        body += struct.pack("<IB", len(names), 2)
        n = len(raw) - 3 - 15; z = (n - 1) // 255                       # packed as one plain run
        body += b"\0" + b"\0" * z + bytes([n - 255 * z]) + raw + b"\x11\0\0"
    tail = d.index(names[-1].encode() + b"\0", 37) + len(names[-1]) + 1
    h = bytearray(d[:tail]); struct.pack_into("<3f", h, 9, 0, 0, 0); struct.pack_into("<I", h, 21, N)
    done = bytes(h) + d[tail:tail + 8] + struct.pack("<IB", N, 0) + struct.pack("<%df" % N, *times) + body
    n2, f2 = load(done)
    assert n2 == names and len(f2) == N and max(abs(a - b) for p, q in zip(f2[0], frames[0]) for a, b in zip(p[4:], q[4:])) < 0.01
    open(os.path.join(out, "hs_swing.rtm"), "wb").write(done)
    print("swing written", len(done))