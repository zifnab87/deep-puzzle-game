extends Node3D
## Small shared meshes for transient delivery trails and bursts.
var materials := {}
var meshes := {}

func group(parent:Node3D, pos:=Vector3.ZERO) -> Node3D:
	var g := Node3D.new()
	parent.add_child(g)
	g.position = pos
	return g

func finish_material(c:Color, style:String = "") -> StandardMaterial3D:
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

func bulb(parent:Node3D,pos:Vector3,size:Vector3,c:Color,style:="") -> MeshInstance3D:
	if not meshes.has("orb"):
		var ball := SphereMesh.new()
		ball.radius = 1
		ball.height = 2
		ball.radial_segments = 16
		ball.rings = 8
		meshes.orb = ball
	var node := put(parent,meshes.orb,pos,finish_material(c,style))
	node.scale = size
	return node

func torus(parent:Node3D,pos:Vector3,r:float,t:float,c:Color,vertical:=true,style:="metal") -> MeshInstance3D:
	var k := "ring"+str(t/r)
	if not meshes.has(k):
		var mesh := TorusMesh.new()
		mesh.inner_radius = 1-t/r
		mesh.outer_radius = 1+t/r
		mesh.rings = 56
		mesh.ring_segments = 8
		meshes[k] = mesh
	var node := put(parent,meshes[k],pos,finish_material(c,style))
	node.scale = Vector3.ONE*r
	if vertical: node.rotation.x = PI/2
	return node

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

func fade_light(parent:Node3D,p:Vector3,c:Color,sz:float) -> MeshInstance3D:
	var glow := haze(parent,p,sz,sz,c)
	var mat:BaseMaterial3D = glow.material_override
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	return glow
