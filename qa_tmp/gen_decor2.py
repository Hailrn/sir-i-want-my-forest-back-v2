import re, base64, struct, math, sys

txt = open('scenes/maps/village_map.tscn').read()
s = re.search(r'tile_map_data = PackedByteArray\("([^"]+)"\)', txt).group(1)
b = base64.b64decode(s + "=" * (-len(s) % 4))
cells = {}
i = 2
while i + 12 <= len(b):
    x, y, src, ax, ay, alt = struct.unpack_from('<hhHHHH', b, i)
    cells[(x, y)] = (src, ax, ay)
    i += 12

def cls(c):
    if c is None: return '.'
    if c[0] == 9: return '#' if (c[1], c[2]) == (1, 0) else 'G'
    return 'P' if (c[1], c[2]) == (1, 2) else 'T'

def world(tx, ty): return (32 + 64 * tx + 32 * (ty & 1), 16 + 16 * ty)
def is_grass(t): return cls(cells.get(t)) == '#'
def margin_ok(t):
    return all(cls(cells.get((t[0]+dx, t[1]+dy))) == '#' for dx in (-1, 0, 1) for dy in (-1, 0, 1))
def dist(a, b): return math.hypot(a[0]-b[0], a[1]-b[1])

houses = {'House': (-64, -43), 'House7': (161, 73), 'House9': (386, -39), 'House10': (550, 44),
          'House8': (325, 154), 'House5': (-290, 40), 'House6': (-418, 104), 'House2': (-255, -138),
          'House3': (-36, -250), 'House4': (161, -154)}
def near_house(wx, wy, rad):
    return any(dist((wx, wy), h) < rad for h in houses.values())

grass = [t for t in cells if is_grass(t)]
grass_m = [t for t in grass if margin_ok(t)]
field = [t for t in cells if cls(cells[t]) == 'P']
border = [t for t in grass if any(not is_grass((t[0]+dx, t[1]+dy)) for dx, dy in ((1,0),(-1,0),(0,1),(0,-1)))]
border_set = set(border)

cx = sum(world(*t)[0] for t in grass) / len(grass)
cy = sum(world(*t)[1] for t in grass) / len(grass)
center = (cx, cy)

occupied = []

def place(target, clear=0, sep=75, cand=None, require=None, label=""):
    cand = grass_m if cand is None else cand
    best = None; bd = 1e18
    for t in cand:
        if require and not require(t): continue
        w = world(*t)
        if clear and near_house(w[0], w[1], clear): continue
        if any(dist(w, o) < sep for o in occupied): continue
        d = dist(w, target)
        if d < bd: bd = d; best = w
    if best is None:
        print("  !! no spot for", label, target, file=sys.stderr)
        return None
    occupied.append(best)
    return (int(best[0]), int(best[1]))

# ---------- PROPS ----------
props = []
for hn in ['House', 'House9', 'House10']:
    hx, hy = houses[hn]
    dx, dy = center[0]-hx, center[1]-hy
    L = math.hypot(dx, dy) or 1
    p = place((hx + dx/L*95, hy + dy/L*95), clear=0, sep=55, label="mailbox@%s" % hn)
    if p: props.append(('Mailbox', 'Mail_%s' % hn, p[0], p[1]))
for tgt, t, nm in [((-390, 150), 'Barrel', 'Barrel1'), ((-330, 170), 'Crate', 'Crate1'),
                   ((-450, 190), 'Barrel', 'Barrel2'), ((-300, 210), 'Crate', 'Crate2')]:
    p = place(tgt, clear=0, sep=50, label=nm)
    if p: props.append((t, nm, p[0], p[1]))
for tgt, nm in [((230, 120), 'Hay1'), ((-380, 90), 'Hay2'), ((150, 250), 'Hay3')]:
    p = place(tgt, clear=0, sep=55, label=nm)
    if p: props.append(('Hay', nm, p[0], p[1]))
sc = place(center, clear=0, sep=0, cand=field, label="scarecrow")
if sc: props.append(('Scarecrow', 'Scarecrow', sc[0], sc[1]))
# gathering spot by the field, away from houses
cf = place((96, 300), clear=90, sep=70, label="campfire")
if cf:
    props.append(('Campfire', 'Campfire', cf[0], cf[1]))
    p2 = place((cf[0]-70, cf[1]+40), clear=0, sep=30, label="chair1")
    if p2: props.append(('Chair', 'Chair1', p2[0], p2[1]))
    p3 = place((cf[0]+70, cf[1]+40), clear=0, sep=30, label="chair2")
    if p3: props.append(('Chair', 'Chair2', p3[0], p3[1]))

# ---------- LAMPS along roads ----------
lamp_cand = [t for t in grass if any(cls(cells.get((t[0]+dx, t[1]+dy))) == 'G'
                                     for dx, dy in ((1,0),(-1,0),(0,1),(0,-1),(1,1),(-1,-1),(1,-1),(-1,1)))]
print("lamp_cand=%d" % len(lamp_cand), file=sys.stderr)
lamps = []
for t in sorted(lamp_cand, key=lambda t: math.atan2(world(*t)[1]-cy, world(*t)[0]-cx)):
    w = world(*t)
    if any(dist(w, o) < 150 for o in occupied): continue
    if near_house(w[0], w[1], 55): continue
    occupied.append(w)
    lamps.append((int(w[0]), int(w[1])))

# ---------- TREES: along the rim, skipping sharp corner cells ----------
def n_grass4(t):
    return sum(1 for dx, dy in ((1,0),(-1,0),(0,1),(0,-1)) if is_grass((t[0]+dx, t[1]+dy)))
rim = [t for t in border if n_grass4(t) >= 2]
rim.sort(key=lambda t: math.atan2(world(*t)[1]-cy, world(*t)[0]-cx))
tvars = [1, 1, 2, 1, 4, 1, 3, 1]
trees = []; vi = 0
for t in rim[::2]:
    w = world(*t)
    if near_house(w[0], w[1], 150): continue
    if any(dist(w, o) < 80 for o in occupied): continue
    occupied.append(w)
    trees.append((int(w[0]), int(w[1]), tvars[vi % len(tvars)])); vi += 1

# ---------- BUSHES: even scatter over interior grass (ignore trees/lamps for blocking) ----------
interior = [t for t in grass_m if t not in border_set]
interior.sort(key=lambda t: (math.atan2(world(*t)[1]-cy, world(*t)[0]-cx),
                             (world(*t)[0]-cx) ** 2 + (world(*t)[1]-cy) ** 2))
bushes = []; k = 0
for t in interior:
    if len(bushes) >= 14: break
    w = world(*t)
    if near_house(w[0], w[1], 80): continue
    if any(dist(w, b[:2]) < 130 for b in bushes): continue
    if any(dist(w, o) < 55 for o in occupied): continue
    occupied.append(w)
    bushes.append((int(w[0]), int(w[1]), k % 2)); k += 1

# ---------- emit ----------
SCALE = {'11_tree': 0.80, '12_lamp': 0.55, '13_hay': 0.60, '14_barrel': 0.60,
         '15_crate': 0.60, '16_mailbox': 0.60, '17_scarecrow': 0.60, '18_campfire': 0.60, '19_chair': 0.60}
res_map = {'Hay': '13_hay', 'Barrel': '14_barrel', 'Crate': '15_crate', 'Mailbox': '16_mailbox',
           'Scarecrow': '17_scarecrow', 'Campfire': '18_campfire', 'Chair': '19_chair'}

def node(name, parent, res, pos, extra=''):
    sc = SCALE.get(res)
    lines = ['[node name="%s" parent="%s" instance=ExtResource("%s")]' % (name, parent, res),
             'position = Vector2(%d, %d)' % pos]
    if sc is not None: lines.append('scale = Vector2(%s, %s)' % (sc, sc))
    if extra: lines.append(extra)
    lines.append('')
    print('\n'.join(lines))

def group(name, parent):
    print('[node name="%s" type="Node2D" parent="%s"]' % (name, parent))
    print('y_sort_enabled = true')
    print()

print('[node name="Decor" type="Node2D" parent="."]')
print('y_sort_enabled = true')
print()
group('Trees', 'Decor')
for i, (wx, wy, v) in enumerate(trees, 1):
    node('Tree%d' % i, 'Decor/Trees', '11_tree', (wx, wy), 'variant = %d' % v)
group('Bushes', 'Decor')
for i, (wx, wy, v) in enumerate(bushes, 1):
    node('Bush%d' % i, 'Decor/Bushes', '6_y2rfq', (wx, wy), 'variant = %d' % v)
group('Lamps', 'Decor')
for i, (wx, wy) in enumerate(lamps, 1):
    node('Lamp%d' % i, 'Decor/Lamps', '12_lamp', (wx, wy))
group('Props', 'Decor')
for (t, n, wx, wy) in props:
    node(n, 'Decor/Props', res_map[t], (wx, wy))

print('', file=sys.stderr)
print('STATS trees=%d bushes=%d lamps=%d props=%d' % (len(trees), len(bushes), len(lamps), len(props)), file=sys.stderr)
print('props:', props, file=sys.stderr)
print('lamps:', lamps, file=sys.stderr)
print('bushes:', bushes, file=sys.stderr)
print('trees:', trees, file=sys.stderr)
