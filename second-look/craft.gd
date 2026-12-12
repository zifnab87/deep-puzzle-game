extends Node3D

# Common scale across the gallery. Front faces look toward +Z.
const GOLD = Color("eab465")
const PALE = Color("ffe6ae")
const INK = Color("101321")
const JADE = Color("54edc7")
const CREAM = Color("fff3db")
const BRASS = Color("96602f")
var materials := {}
var meshes := {}
var sans:SystemFont

func group(parent:Node3D, pos:=Vector3.ZERO) -> Node3D:
	var g := Node3D.new()
	parent.add_child(g)
	g.position = pos
	return g

func finish(c:Color, style:String = "") -> StandardMaterial3D:
	var key := c.to_html()+style
	if materials.has(key): return materials[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.66
	if style == "metal":
		m.metallic = 0.34
		m.roughness = 0.29
	elif style == "silk":
		m.roughness = 0.32
	elif style == "lit":
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if c.a < 1:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	materials[key] = m
	return m

func put(parent:Node3D, shape:Mesh, pos:Vector3, mat:Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = shape
	m.material_override = mat
	m.position = pos
	parent.add_child(m)
	if mat is StandardMaterial3D and (mat.albedo_color.a < 1 or mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

func box(parent:Node3D, pos:Vector3, size:Vector3, c:Color, style:="") -> MeshInstance3D:
	if not meshes.has("box"): meshes.box = BoxMesh.new()
	var b := put(parent,meshes.box,pos,finish(c,style))
	b.scale = size
	return b

func drum(parent:Node3D,pos:Vector3,r:float,h:float,c:Color,style:="",top:=1.0,facets:=48) -> MeshInstance3D:
	var k := str(top)+"_"+str(facets)
	if not meshes.has(k):
		var cylinder := CylinderMesh.new()
		cylinder.radial_segments = facets
		cylinder.rings = 1
		cylinder.top_radius = top
		cylinder.bottom_radius = 1
		cylinder.height = 1
		meshes[k] = cylinder
	var node := put(parent,meshes[k],pos,finish(c,style))
	node.scale = Vector3(r,h,r)
	return node

func coin(parent:Node3D,pos:Vector3,r:float,depth:float,c:Color,style:="") -> MeshInstance3D:
	var node := drum(parent,pos,r,depth,c,style)
	node.rotation.x = PI/2
	return node

func bulb(parent:Node3D,pos:Vector3,size:Vector3,c:Color,style:="") -> MeshInstance3D:
	if not meshes.has("orb"):
		var ball := SphereMesh.new()
		ball.radius = 1
		ball.height = 2
		ball.radial_segments = 24
		ball.rings = 12
		meshes.orb = ball
	var node := put(parent,meshes.orb,pos,finish(c,style))
	node.scale = size
	return node

func bar(parent:Node3D,a:Vector3,b:Vector3,thick:float,c:Color,style:="") -> MeshInstance3D:
	var node := box(parent,(a+b)*0.5,Vector3(a.distance_to(b),thick,thick),c,style)
	node.rotation.z = atan2(b.y-a.y,b.x-a.x)
	return node

func torus(parent:Node3D,pos:Vector3,r:float,t:float,c:Color,vertical:=true,style:="metal") -> MeshInstance3D:
	var k := "ring"+str(t/r)
	if not meshes.has(k):
		var mesh := TorusMesh.new()
		mesh.inner_radius = 1-t/r
		mesh.outer_radius = 1+t/r
		mesh.rings = 64
		mesh.ring_segments = 8
		meshes[k] = mesh
	var node := put(parent,meshes[k],pos,finish(c,style))
	node.scale = Vector3.ONE*r
	if vertical: node.rotation.x = PI/2
	return node

func tag(parent:Node3D,pos:Vector3,s:String,height:float,c:=CREAM) -> Label3D:
	if not sans:
		sans = SystemFont.new()
		sans.font_names = PackedStringArray(["Segoe UI","DejaVu Sans"])
		sans.font_weight = 650
	var label := Label3D.new()
	label.text = s
	label.font = sans
	label.font_size = 64
	label.outline_size = 0
	label.pixel_size = height / 48.0
	label.modulate = c
	label.position = pos
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	parent.add_child(label)
	return label

func plaque(parent:Node3D,pos:Vector3,w:float,s:String,sz:=0.145) -> Label3D:
	var p := group(parent,pos)
	p.rotation.x = -0.22
	box(p,Vector3.ZERO,Vector3(w,sz*2.15,0.07),GOLD,"metal")
	box(p,Vector3(0,0,0.04),Vector3(w-0.032,sz*2.15-0.032,0.02),INK,"lit")
	return tag(p,Vector3(0,0,0.056),s,sz)

func haze(parent:Node3D,pos:Vector3,w:float,h:float,col:Color,flat:=false) -> MeshInstance3D:
	if not meshes.has("quad"): meshes.quad = QuadMesh.new()
	var key := "fog"+col.to_html()
	if not materials.has(key):
		var grad := Gradient.new()
		grad.colors = PackedColorArray([col,Color(col,col.a*0.36),Color(col,0)])
		grad.offsets = PackedFloat32Array([0.0,0.46,1.0])
		var tex := GradientTexture2D.new()
		tex.gradient = grad
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5,0.5)
		tex.fill_to = Vector2(0.5,0)
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_texture = tex
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_MIX if flat else BaseMaterial3D.BLEND_MODE_ADD
		materials[key] = mat
	var node := put(parent,meshes.quad,pos,materials[key])
	node.scale = Vector3(w,h,1)
	if flat: node.rotation.x = -PI/2
	return node

func lamp(parent:Node3D,pos:Vector3,c:Color,energy:float,radius:float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = c
	l.omni_range = radius
	l.light_energy = energy
	l.position = pos
	parent.add_child(l)
	return l
