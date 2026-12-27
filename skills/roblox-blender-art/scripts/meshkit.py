# Modelling kit for Roblox, run inside Blender (bpy, bmesh, numpy).
# Everything is in the game's space: x right, y up, -z front, one unit = one stud. Shapes go into named groups, every
# group becomes one mesh (one MeshPart in Roblox). Colours live in the vertices together with baked soft shadows.
import bpy, bmesh, math, json, base64, random, sys, os, zlib
import numpy as np
from mathutils import Matrix, Vector, noise
from mathutils.bvhtree import BVHTree

def rgb(r, g, b): return (r / 255, g / 255, b / 255)
def mix(a, b, t): return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))
def T(x=0, y=0, z=0): return Matrix.Translation((x, y, z))
def R(x=0, y=0, z=0):
    return Matrix.Rotation(math.radians(y), 4, 'Y') @ Matrix.Rotation(math.radians(x), 4, 'X') @ Matrix.Rotation(math.radians(z), 4, 'Z')
def Sc(x, y=None, z=None):
    return Matrix.Diagonal((x, x if y is None else y, x if z is None else z, 1))
def polar(deg, r, y=0):  # deg 0 = front (-z), positive towards +x; the local -z looks outwards
    return R(0, -deg, 0) @ T(0, y, -r)

GROUPS = {}
def group(name, material="SmoothPlastic"):
    return GROUPS.setdefault(name, {"mat": material, "parts": []})

class Kit:
    def __init__(s, name, material="SmoothPlastic"):
        s.g = group(name, material); s.M = Matrix.Identity(4)
    def put(s, bm, M, col, smooth=38, refine=None, ao=1.0):
        """col = a colour, or a function (position in the shape, face index) -> colour"""
        if refine:
            bmesh.ops.triangulate(bm, faces=bm.faces)
            for _ in range(6):
                long = [e for e in bm.edges if e.calc_length() > refine]
                if not long: break
                bmesh.ops.subdivide_edges(bm, edges=long, cuts=1)
                bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 3])
        bmesh.ops.triangulate(bm, faces=bm.faces)
        bm.normal_update(); bm.faces.ensure_lookup_table(); bm.verts.ensure_lookup_table(); bm.verts.index_update()
        W = s.M @ M
        if W.determinant() < 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces); bm.normal_update()
        lim = math.cos(math.radians(smooth))
        co = [W @ v.co for v in bm.verts]
        N3 = W.to_3x3().inverted().transposed()
        fn = [(N3 @ f.normal).normalized() for f in bm.faces]; area = [f.calc_area() for f in bm.faces]
        pts, nor, cols = [], [], []
        for f in bm.faces:
            for l in f.loops:
                v = l.vert; n = Vector((0, 0, 0)); a = fn[f.index]
                for o in v.link_faces:
                    if fn[o.index].dot(a) > lim: n += fn[o.index] * area[o.index]
                pts.append(co[v.index]); nor.append(n.normalized() if n.length > 1e-9 else a)
                cols.append(col(v.co, f) if callable(col) else col)
        s.g["parts"].append((np.array(pts, float), np.array(nor, float), np.array(cols, float), ao))
        bm.free()
    # shapes -----------------------------------------------------------------------------------------------------------
    def box(s, size, M, col, bevel=0.15, seg=1, **k):
        bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
        bmesh.ops.transform(bm, matrix=Sc(*size), verts=bm.verts)
        if bevel: bmesh.ops.bevel(bm, geom=bm.edges[:], offset=min(bevel, min(size) * 0.45), segments=seg, profile=0.5, affect='EDGES')
        s.put(bm, M, col, **k)
    def cone(s, r0, r1, h, M, col, n=16, bevel=0, seg=1, **k):  # along y, middle at the origin
        bm = bmesh.new()
        bmesh.ops.create_cone(bm, cap_ends=True, segments=n, radius1=r0, radius2=r1, depth=h, matrix=Matrix.Rotation(-math.pi / 2, 4, 'X'))
        if bevel:
            sharp = [e for e in bm.edges if e.is_manifold and e.calc_face_angle() > 0.7]
            bmesh.ops.bevel(bm, geom=sharp, offset=bevel, segments=seg, profile=0.5, affect='EDGES')
        s.put(bm, M, col, **k)
    def cyl(s, r, h, M, col, **k): s.cone(r, r, h, M, col, **k)
    def ball(s, size, M, col, u=16, v=10, **k):
        size = (size,) * 3 if not isinstance(size, tuple) else size
        bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=u, v_segments=v, radius=0.5, matrix=Matrix.Rotation(-math.pi / 2, 4, 'X'))
        bmesh.ops.transform(bm, matrix=Sc(*size), verts=bm.verts)
        s.put(bm, M, col, smooth=180, **k)
    def grid(s, fn, nu, nv, M, col, wrapu=False, wrapv=False, flip=False, **k):  # fn(i, j) -> point
        bm = bmesh.new(); lay = bm.faces.layers.int.new("ij"); vs = [[bm.verts.new(fn(i, j)) for j in range(nv + (0 if wrapv else 1))] for i in range(nu + (0 if wrapu else 1))]
        for i in range(nu):
            for j in range(nv):
                a, b, c, d = vs[i][j], vs[(i + 1) % len(vs)][j], vs[(i + 1) % len(vs)][(j + 1) % len(vs[0])], vs[i][(j + 1) % len(vs[0])]
                q = [a, d, c, b] if flip else [a, b, c, d]
                f = bm.faces.new(q); f[lay] = i * nv + j
        if callable(col):
            user = col
            col = lambda p, f: user(p, divmod(f[lay], nv))
        s.put(bm, M, col, **k)
    def lathe(s, prof, M, col, n=48, a0=0, a1=360, **k):  # prof = [(radius, y)] from the bottom outside to the top; angles as in polar()
        full = abs(a1 - a0) >= 359.9
        def at(i, j):
            r, y = prof[j]; a = math.radians(a0 + (a1 - a0) * i / n)
            return (math.sin(a) * max(r, 1e-4), y, -math.cos(a) * max(r, 1e-4))
        s.grid(at, n, len(prof) - 1, M, col, wrapu=full, flip=True, **k)
    def tube(s, pts, rad, M, col, n=8, closed=False, **k):  # round tube through the points; rad = number or list
        P = [Vector(p) for p in pts]; m = len(P); rad = rad if isinstance(rad, (list, tuple)) else [rad] * m
        up = Vector((0, 1, 0)); rings = []; prev = None
        for i in range(m):
            d = (P[(i + 1) % m] - P[i - 1]) if closed else (P[min(i + 1, m - 1)] - P[max(i - 1, 0)])
            d.normalize()
            x = d.cross(up if prev is None else prev)
            if x.length < 1e-3: x = d.cross(Vector((1, 0, 0)))
            x.normalize(); y = x.cross(d).normalized(); prev = y
            rings.append((P[i], x, y))
        def at(i, j):
            p, x, y = rings[i]; a = j / n * 2 * math.pi
            return p + (x * math.cos(a) + y * math.sin(a)) * rad[i]
        s.grid(at, m if closed else m - 1, n, M, col, wrapu=closed, wrapv=True, **k)
        if not closed:
            for i in (0, m - 1):
                if rad[i] > 0.05: s.ball(rad[i] * 2, M @ T(*P[i]), col if not callable(col) else col(P[i], (i, 0)), u=n, v=6)
    def prism(s, outline, depth, M, col, bevel=0.1, seg=1, **k):  # a flat outline in x, y, thick along z
        bm = bmesh.new(); vs = [bm.verts.new((x, y, -depth / 2)) for x, y in outline]
        f = bm.faces.new(vs); ret = bmesh.ops.extrude_face_region(bm, geom=[f])
        bmesh.ops.translate(bm, vec=(0, 0, depth), verts=[v for v in ret["geom"] if isinstance(v, bmesh.types.BMVert)])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        if bevel:
            rim = [e for e in bm.edges if abs(e.verts[0].co.z - e.verts[1].co.z) < 1e-6]
            bmesh.ops.bevel(bm, geom=rim, offset=bevel, segments=seg, profile=0.5, affect='EDGES', clamp_overlap=True)
        s.put(bm, M, col, **k)
    def text(s, body, height, depth, M, col, font, grow=0.0, bevel=0.12, space=1.0, res=3, **k):  # centred, faces -z
        cu = bpy.data.curves.new("t", 'FONT'); cu.body = body; cu.font = bpy.data.fonts.load(font, check_existing=True)
        cu.size = height; cu.extrude = depth / 2; cu.offset = grow; cu.bevel_depth = bevel; cu.bevel_resolution = 1; cu.resolution_u = res
        cu.align_x = 'CENTER'; cu.align_y = 'CENTER'; cu.space_character = space
        ob = bpy.data.objects.new("t", cu); bpy.context.scene.collection.objects.link(ob); bpy.context.view_layer.update()
        me = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
        bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
        bpy.data.objects.remove(ob)
        s.put(bm, M @ R(0, 180, 0), col, **k)
    def star6(s, r, depth, M, col, w=0.13, bevel=0.12, twigs=((0.42, 0.24), (0.68, 0.34)), core=0.3, **k):
        """a snowflake in the x, y plane"""
        for i in range(6):
            A = M @ R(0, 0, i * 60)
            s.prism([(-w * r / 2, 0), (w * r / 2, 0), (w * r / 2, r * 0.93), (0, r), (-w * r / 2, r * 0.93)], depth, A, col, bevel, **k)
            for at, ln in twigs:
                for q in (-1, 1):
                    B = A @ T(0, at * r, 0) @ R(0, 0, q * 58)
                    ww = w * r * 0.42
                    s.prism([(-ww, 0), (ww, 0), (ww, ln * r * 0.86), (0, ln * r), (-ww, ln * r * 0.86)], depth * 0.92, B, col, bevel, **k)
        s.prism([(math.cos(math.radians(a)) * core * r, math.sin(math.radians(a)) * core * r) for a in range(0, 360, 60)], depth * 1.25, M, col, bevel * 1.4, **k)

# ------------------------------------------------------------------------------------------------------------------
def bake(rays=40, dist=15.0, floor=True, low=0.5, tint=(0.80, 0.90, 1.12), skip=(), sets=None):
    """soft shadows: how much of the sky every vertex sees. Neon groups stay bright."""
    rng = random.Random(3)
    dirs = []
    for i in range(rays):  # even spread over the half sphere, more of them near the normal
        z = math.sqrt(1 - (i + 0.5) / rays); a = i * 2.399963
        q = math.sqrt(1 - z * z); dirs.append((math.cos(a) * q, math.sin(a) * q, z))
    for names in (sets or [list(GROUPS)]):
        vs, fs = [], []
        for n in names:
            if n in skip: continue
            for p, _, _, _ in GROUPS[n]["parts"]:
                b = len(vs); vs.extend(map(tuple, p)); fs.extend((b + i, b + i + 1, b + i + 2) for i in range(0, len(p), 3))
        if floor:
            b = len(vs); vs += [(-300, 0, -300), (300, 0, -300), (300, 0, 300), (-300, 0, 300)]; fs += [(b, b + 2, b + 1), (b, b + 3, b + 2)]
        tree = BVHTree.FromPolygons(vs, fs)
        for name in names:
            g = GROUPS[name]
            if g["mat"] == "Neon": continue
            for k, (p, n, c, amount) in enumerate(g["parts"]):
                memo = {}; out = np.empty(len(p))
                for i in range(len(p)):
                    key = (tuple(np.round(p[i], 2)), tuple(np.round(n[i], 1)))
                    if key not in memo:
                        N = Vector(n[i]); X = N.orthogonal().normalized(); Y = N.cross(X); O = Vector(p[i]) + N * 0.06; h = 0.0
                        for d in dirs:
                            t = tree.ray_cast(O, X * d[0] + Y * d[1] + N * d[2], dist)[3]
                            if t is not None: h += 1 - (t / dist) ** 0.7
                        memo[key] = 1 - h / rays
                    out[i] = memo[key]
                f = (low + (1 - low) * np.clip(out * 1.12, 0, 1))[:, None] ** amount
                dark = 1 - f
                c2 = c * f * (1 + dark * (np.array(tint) - 1))
                g["parts"][k] = (p, n, np.clip(c2, 0, 1), amount)

def merged(name):
    g = GROUPS[name]
    p, n, c = (np.concatenate([x[i] for x in g["parts"]]) for i in range(3))
    q = np.concatenate([np.round(p, 3), np.round(n, 2), np.round(c * 255)], 1)
    u, first, inv = np.unique(q, axis=0, return_index=True, return_inverse=True)
    return p[first], n[first], c[first], inv.reshape(-1, 3)

def export(path, names=None):
    """little endian: int16 position (of the half size), int8 normal, uint8 colour, uint16 triangles; base64 of zlib-free bytes"""
    out = {}
    for name in names or GROUPS:
        p, n, c, f = merged(name)
        f = f[(f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])]
        lo, hi = p.min(0), p.max(0); mid, half = (lo + hi) / 2, np.maximum((hi - lo) / 2, 1e-3)
        assert len(p) < 65000 and len(f) < 20000, (name, len(p), len(f))
        data = np.round((p - mid) / half * 32000).astype('<i2').tobytes() + np.round(n * 120).astype('i1').tobytes() + np.round(c * 255).astype('u1').tobytes() + f.astype('<u2').tobytes()
        out[name] = {"mat": GROUPS[name]["mat"], "v": len(p), "t": len(f), "mid": [round(float(x), 4) for x in mid], "half": [round(float(x), 5) for x in half], "data": base64.b64encode(data).decode()}
        print("GROUP", name, "verts", len(p), "tris", len(f), "size", np.round(half * 2, 1), flush=True)
    json.dump(out, open(path, "w"))

# preview renders --------------------------------------------------------------------------------------------------
def scene(extra=None, sky=(0.55, 0.78, 1.0), ground=(0.86, 0.92, 1.0)):
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    G = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
    def material(kind):
        m = bpy.data.materials.new(kind); m.use_nodes = True; t = m.node_tree; b = t.nodes["Principled BSDF"]
        a = t.nodes.new("ShaderNodeVertexColor"); a.layer_name = "Col"
        t.links.new(a.outputs[0], b.inputs["Base Color"]); b.inputs["Roughness"].default_value = 0.42
        if kind == "Neon":
            t.links.new(a.outputs[0], b.inputs["Emission Color"]); b.inputs["Emission Strength"].default_value = 1.6
        return m
    mats = {k: material(k) for k in ("SmoothPlastic", "Neon", "Glass")}
    objs = {}
    for name in GROUPS:
        p, n, c, f = merged(name); me = bpy.data.meshes.new(name); me.from_pydata(p.tolist(), [], f.tolist()); me.shade_smooth()
        a = me.color_attributes.new("Col", 'BYTE_COLOR', 'POINT')
        a.data.foreach_set("color_srgb", np.concatenate([c, np.ones((len(c), 1))], 1).ravel())
        me.materials.append(mats[GROUPS[name]["mat"]])
        o = bpy.data.objects.new(name, me); o.matrix_world = G; bpy.context.scene.collection.objects.link(o); objs[name] = o
    if ground:
        bpy.ops.mesh.primitive_plane_add(size=900); m = bpy.data.materials.new("g"); m.use_nodes = True
        m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*ground, 1); bpy.context.object.data.materials.append(m)
    w = bpy.data.worlds.new("w"); bpy.context.scene.world = w; w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (*sky, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 0.75
    L = bpy.data.lights.new("sun", 'SUN'); L.energy = 2.6; L.angle = 0.05; o = bpy.data.objects.new("sun", L); o.rotation_euler = (math.radians(42), 0, math.radians(-28)); bpy.context.scene.collection.objects.link(o)
    return objs, G
def render(path, eye, look, fov=60, size=(1280, 720), samples=32):
    sc = bpy.context.scene; G = lambda p: Vector((p[0], -p[2], p[1]))
    cam = bpy.data.cameras.new("c"); cam.angle = math.radians(fov); cam.clip_end = 2000; o = bpy.data.objects.new("c", cam); sc.collection.objects.link(o)
    o.location = G(eye); o.rotation_euler = (G(look) - G(eye)).to_track_quat('-Z', 'Y').to_euler(); sc.camera = o
    sc.render.engine = 'CYCLES'; sc.cycles.samples = samples; sc.cycles.use_denoising = True; sc.cycles.device = 'CPU'
    sc.render.resolution_x, sc.render.resolution_y = size; sc.view_settings.view_transform = 'Standard'
    sc.render.image_settings.file_format = 'JPEG'; sc.render.filepath = path; bpy.ops.render.render(write_still=True)

def inside_out():
    """names of shapes whose surface looks inwards (Roblox would not draw them): (group, index, share of wrong faces)"""
    bad = []
    for name, g in GROUPS.items():
        for k, (p, n, c, a) in enumerate(g["parts"]):
            q = p.reshape(-1, 3, 3); mid = q.mean(1); fn = np.cross(q[:, 1] - q[:, 0], q[:, 2] - q[:, 0]); s = (fn * (mid - (p.min(0) + p.max(0)) / 2)).sum(1)
            if s.sum() < 0: bad.append((name, k, round(float((s < 0).mean()), 2)))
    return bad
