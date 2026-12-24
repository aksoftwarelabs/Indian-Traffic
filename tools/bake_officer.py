"""Bake six Quaternius loops to the officer rig using Python, NumPy and SciPy.

See docs/Assets.md for the pinned source. Each output row has three hip
offsets, pelvis, torso and head Euler triples, then eight channels per
side for shoulder pitch and roll, elbow flexion, forearm roll, ankle XYZ
and boot pitch. The runtime interpolates phase and corrects ground contact.
"""
import numpy as np, struct, json
from scipy.spatial.transform import Rotation as R
import hashlib
from pathlib import Path
import argparse
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('source', type=Path)
parser.add_argument('output', type=Path)
args = parser.parse_args()
data = args.source.read_bytes()
if hashlib.sha256(data).hexdigest() != '4c748767741a3e495d89667b9a218b690ba9810b9517a12e960780e3ca72c4e9':
    raise SystemExit('Expected the pinned CC0 animation file from docs/Assets.md')
n = struct.unpack_from('<I', data, 12)[0]
g = json.loads(data[20:20 + n])
buf = data[28 + n:]
nodes = g['nodes']

def arr(id):
    """Decode packed floating point accessors in this specific glTF file."""
    a = g['accessors'][id]
    d = {'VEC3': 3, 'VEC4': 4, 'SCALAR': 1}[a['type']]
    if 'bufferView' not in a:
        return np.zeros((a['count'], d))
    v = g['bufferViews'][a['bufferView']]
    assert not a.get('sparse') and a['componentType'] == 5126
    return np.frombuffer(buf, '<f4', count=a['count'] * d, offset=a.get('byteOffset', 0) + v.get('byteOffset', 0)).reshape(-1, d)

def clip(name, count):
    """Evaluate the world transform of each joint at uniformly spaced times, excluding the repeated end key."""
    a = next((x for x in g['animations'] if x['name'] == name))
    dur = max((arr(s['input']).max() for s in a['samplers']))
    t = np.arange(count) / count * dur
    keys = {}
    for c in a['channels']:
        s = a['samplers'][c['sampler']]
        y = arr(s['output'])
        x = arr(s['input'])[:, 0]
        if y.shape[1] == 4:
            y = y.copy()
            for i in range(1, len(y)):
                if y[i] @ y[i - 1] < 0:
                    y[i] *= -1
        keys[c['target']['node'], c['target']['path']] = np.stack([np.interp(t, x, f) for f in y.T], axis=1)
    p = {}
    m = {}

    def walk(i, M, P):

        def value(k, d):
            return keys.get((i, k), np.tile(nodes[i].get(k, d), (count, 1)))
        p[i] = P + np.einsum('tij,tj->ti', M, value('translation', [0, 0, 0]))
        m[i] = M @ (R.from_quat(value('rotation', [0, 0, 0, 1])).as_matrix() * value('scale', [1, 1, 1])[:, None, :])
        for j in nodes[i].get('children', []):
            walk(j, m[i], p[i])
    walk(66, np.tile(np.eye(3), (count, 1, 1)), np.zeros((count, 3)))
    return (p, m, dur)
turn = np.diag([-1, 1, -1])
base, rest, _ = clip('A_TPose', 1)

def unit(x):
    return x / np.linalg.norm(x, axis=-1, keepdims=True)

def basis(x, y):
    y = unit(y)
    z = unit(np.cross(x, y))
    return np.stack((np.cross(y, z), y, z), axis=-1)

def inv(M):
    return M.transpose(0, 2, 1)

def angles(M):
    return R.from_matrix(M).as_euler('YXZ')[:, [1, 0, 2]]

def body(p, m):
    p = {i: v @ turn for i, v in p.items()}
    s = {i: turn @ M @ inv(rest[i]) @ turn for i, M in m.items()}
    mid = (p[57] + p[62]) / 2
    hips = basis(p[62] - p[57], p[52] - mid)
    top = basis(p[48] - p[24], p[1] - mid)
    return (mid, angles(hips), angles(inv(hips) @ top), angles(inv(top) @ s[0]))
from scipy.ndimage import gaussian_filter1d
keys = {}
# Match a narrower uniform and scale the source spine excursions for the duty rig.
for key, name in [('rest', 'Idle_Loop'), ('walk', 'Walk_Loop'), ('jog', 'Jog_Fwd_Loop'), ('sprint', 'Sprint_Loop'), ('low', 'Crouch_Fwd_Loop'), ('duck', 'Crouch_Idle_Loop')]:
    n = 128
    p, m, d = clip(name, n)
    mid, hip, top, head = body(p, m)
    p = {i: v @ turn for i, v in p.items()}
    run = key in ['jog', 'sprint']
    moving = key not in ['rest', 'duck']
    c = key in ['low', 'duck']
    offset = mid - mid.mean(axis=0)
    lean = {'rest': -0.03, 'walk': -0.053, 'jog': -0.134, 'sprint': -0.245, 'low': -0.37, 'duck': -0.32}[key]
    hx = offset[:, 0] * (0.76 if not c else 0.55)
    hy = offset[:, 1] * {'jog': 0.29, 'sprint': 0.46, 'walk': 0.7}.get(key, 0.55)
    hz = offset[:, 2] * 0.45
    h = hip * np.array([0.2, 0.78, 0.58])
    h[:, 0] -= h[:, 0].mean()
    h[:, 1] += (top[:, 1] - top[:, 1].mean()) * (-0.1 if run else -0.22)
    if moving:
        h[:, 1] -= h[:, 1].mean() * 0.55
    chest = (hip + top) * np.array([0.42, 0.36 if run else 0.82, 0.4 if run else 0.68])
    chest[:, 0] += lean - chest[:, 0].mean()
    if not moving:
        chest[:, 1] *= 0.36
    aim = (head + hip + top) * [0.49, 0.55, 0.45]
    aim[:, 0] += lean * 0.24 - aim[:, 0].mean()
    aim[:, 1] -= aim[:, 1].mean() * 0.82
    samples = [hx[:, None], hy[:, None], hz[:, None], h, chest, aim]
    for i, j, side in [(24, 55, -1), (48, 60, 1)]:
        upper = unit(p[i - 1] - p[i])
        lower = unit(p[i - 2] - p[i - 1])
        pitch = np.arctan2(-upper[:, 2], -upper[:, 1])
        roll = np.arcsin(upper[:, 0])
        flex = np.arccos(np.clip((upper * lower).sum(axis=1), -1, 1))
        across = np.arcsin(lower[:, 0])
        if run:
            pitch = (pitch - pitch.mean()) * (1.07 if key == 'jog' else 1.18) - 0.255
            roll = roll * 0.26 + side * 0.07
            flex = flex * 0.94 - (pitch - pitch.mean()) * -0.23
            across = across * 0.32 - side * 0.14
        else:
            pitch = pitch * 0.89 if c else (pitch - pitch.mean()) * 1.27 + pitch.mean() * 0.91
            roll = roll * 0.46 + side * 0.049
            flex = flex * 0.87
            across = across * 0.48 - side * 0.033
        foot = p[j] - mid
        axis = p[j - 1] - p[j]
        toe = np.arctan2(axis[:, 1], -axis[:, 2]) + 0.54
        samples.append(np.column_stack((pitch, roll, flex, across, foot[:, 0] - side * 0.085, p[j][:, 1], foot[:, 2], toe)))
    a = np.column_stack(samples)
    # Convert left-foot-first loops to the right-foot contact clock.
    if moving:
        a = np.roll(a, -64, axis=0)
    a = gaussian_filter1d(a, 2.45, axis=0, mode='wrap')[::4]
    assert a.shape == (32, 28) and np.isfinite(a).all()
    keys[key] = np.rint(10000 * a).astype(int).tolist()
args.output.write_text(json.dumps(keys, separators=(',', ':')) + '\n', encoding='utf-8')
