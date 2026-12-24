"""The Blender model: every piece as a bevelled sheet of paper, stacked in depth.

blender_model.py <character> <work dir> <size %> <samples> <render.png> [model.glb]
With a .glb it exports the geometry instead of rendering. Needs prep.py run first, and the bpy module.
"""

import bpy, json, sys, math, os

b, scale, spp, out = sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), sys.argv[5]
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from outline import character

FRECK = getattr(character(sys.argv[1]), "FRECK", [])

P = json.load(open(b + "/pieces.json"))
W, H = 1024, 1536
U = 0.01
T = math.radians(9)
sT, cT = math.sin(T), math.cos(T)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
lin = lambda v: (v / 255 / 12.92 if v <= 10 else ((v / 255 + 0.055) / 1.055) ** 2.4)


def mat(p):
    m = bpy.data.materials.new(p["name"])
    try:
        m.use_nodes = True
    except Exception:
        pass
    n = m.node_tree.nodes
    L = m.node_tree.links
    bs = next(x for x in n if x.type == "BSDF_PRINCIPLED")
    bs.inputs["Roughness"].default_value = 0.85
    bs.inputs["Specular IOR Level"].default_value = 0.25
    tc = n.new("ShaderNodeTexCoord")
    mp = n.new("ShaderNodeMapping")
    s = 1 / (256 * U)
    mp.inputs["Scale"].default_value = (s, s, s)
    L.new(tc.outputs["Object"], mp.inputs[0])

    def img(f, nc=True):
        t = n.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(b + "/" + f, check_existing=True)
        t.projection = "BOX"
        t.projection_blend = 0.2
        if nc:
            t.image.colorspace_settings.name = "Non-Color"
        L.new(mp.outputs[0], t.inputs[0])
        return t

    def mul(a, bb):
        x = n.new("ShaderNodeVectorMath")
        x.operation = "MULTIPLY"
        L.new(a, x.inputs[0])
        if isinstance(bb, tuple):
            x.inputs[1].default_value = bb
        else:
            L.new(bb, x.inputs[1])
        return x.outputs[0]

    g = img("paper_grain.png")
    o = mul(g.outputs[0], tuple(lin(c) * 1.06 for c in p["rgb"][:3]))
    if p["name"] == "face":
        t = n.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(b + "/face_paint.png")
        mp2 = n.new("ShaderNodeMapping")
        mp2.inputs["Scale"].default_value = (1 / (W * U), 1 / (H * U), 1)
        L.new(tc.outputs["Object"], mp2.inputs[0])
        L.new(mp2.outputs[0], t.inputs[0])
        o = mul(o, t.outputs[0])
    L.new(o, bs.inputs["Base Color"])
    bu = n.new("ShaderNodeBump")
    bu.inputs["Strength"].default_value = 0.5
    bu.inputs["Distance"].default_value = 0.012
    L.new(img("paper_height.png").outputs[0], bu.inputs["Height"])
    L.new(bu.outputs[0], bs.inputs["Normal"])
    return m


def piece(p):
    c = bpy.data.curves.new(p["name"], "CURVE")
    c.dimensions = "2D"
    c.fill_mode = "BOTH"
    h = p["h"]
    bv = min(1.7, h * 0.34)
    c.bevel_depth = bv * U
    c.bevel_resolution = 2
    c.extrude = max(0.01, h / 2 - bv) * U
    c.offset = -bv * U
    for q in p["paths"]:
        s = c.splines.new("POLY")
        s.points.add(len(q) - 1)
        s.use_cyclic_u = True
        for pt, (x, y) in zip(s.points, q):
            pt.co = (x * U, (H - y) * U, 0, 1)
    o = bpy.data.objects.new(p["name"], c)
    z = p["z"] + h / 2
    top = p["z"] + h
    o.location = (0, 0, z * U)
    # view is from slightly below, so slide each piece to keep its traced outline in register
    o.location.y = (-top * sT / cT) * U + H / 2 * U * (1 - 1 / cT)
    o.scale.y = 1 / cT
    c.materials.append(mat(p))
    sc.collection.objects.link(o)
    return o


top = next(p for p in P if p["name"] == "face")
fz = top["z"] + top["h"]
O = [piece(p) for p in P]
for i, (x, y) in enumerate(FRECK):
    r = 3.3
    q = [
        (x + r * math.cos(t * math.tau / 20), y + r * math.sin(t * math.tau / 20))
        for t in range(20)
    ]
    O.append(piece(dict(name=f"freckle_{i}", h=0.7, z=fz - 0.2, rgb=(222, 128, 72), paths=[q])))
bpy.context.view_layer.update()
sc.world = bpy.data.worlds.new("w")
try:
    sc.world.use_nodes = True
except Exception:
    pass
bg = sc.world.node_tree.nodes["Background"]
bg.inputs[0].default_value = (1, 0.93, 0.86, 1)
bg.inputs[1].default_value = 0.30


def sun(rx, ry, e, a, col):
    l = bpy.data.lights.new("s", "SUN")
    l.energy = e
    l.angle = math.radians(a)
    l.color = col
    o = bpy.data.objects.new("s", l)
    o.rotation_euler = (math.radians(rx), math.radians(ry), 0)
    sc.collection.objects.link(o)


sun(-36, -13, 2.3, 8, (1, 0.965, 0.91))
sun(-76, -10, 1.5, 10, (1, 0.95, 0.88))
cam = bpy.data.cameras.new("c")
cam.type = "ORTHO"
cam.ortho_scale = H * U
co = bpy.data.objects.new("c", cam)
sc.collection.objects.link(co)
sc.camera = co
D = 60
cy = H / 2 * U / 1
co.rotation_euler = (T, 0, 0)
co.location = (W / 2 * U, cy - D * sT, D * cT)
r = sc.render
r.engine = "CYCLES"
sc.cycles.samples = spp
sc.cycles.use_denoising = True
sc.cycles.max_bounces = 4
r.threads_mode = "FIXED"
r.threads = 3
r.resolution_x, r.resolution_y, r.resolution_percentage = W, H, scale
r.film_transparent = True
sc.view_settings.view_transform = "Standard"
r.filepath = out
if len(sys.argv) > 6:
    bpy.ops.object.select_all(action="DESELECT")
    for o in O:
        o.select_set(True)
    bpy.context.view_layer.objects.active = O[0]
    bpy.ops.object.convert(target="MESH")
    for o in O:
        o.data.materials.clear()
        if o.name == "face":
            for nm in ("UVMap", "UV2"):
                u = o.data.uv_layers.get(nm) or o.data.uv_layers.new(name=nm)
                for lp in o.data.loops:
                    c = o.data.vertices[lp.vertex_index].co
                    u.data[lp.index].uv = (c.x / (W * U), c.y / (H * U))
    bpy.ops.export_scene.gltf(
        filepath=sys.argv[6], use_selection=True, export_yup=True, export_materials="NONE"
    )
    print(
        "tris",
        sum(
            len(o.data.loop_triangles) or sum(len(f.vertices) - 2 for f in o.data.polygons)
            for o in O
        ),
    )
else:
    bpy.ops.render.render(write_still=True)
