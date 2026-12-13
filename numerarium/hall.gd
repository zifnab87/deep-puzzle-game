extends Node3D

const State = preload("res://catalogue.gd")
const WINDOW = [
	[Color("eabf92"),Color("65a7c7"),Color("79c3ce")],
	[Color("ffbb79"),Color("a66592"),Color("78498a")],
	[Color("f58c74"),Color("4863ad"),Color("304889")],
	[Color("78e1cc"),Color("3d75a9"),Color("173870")]
]

var rooms: Array
var room: Node3D
@onready var daylight: WorldEnvironment = %Daylight
@onready var skylight: DirectionalLight3D = %Skylight
var clockwork
@onready var owl = %Pip
var floor_lights: Node3D
@onready var sparks: MultiMeshInstance3D = %Dust
var game: State
var cam: Camera3D
var clock := 0.0
var palette := {}

func setup(state: State, camera: Camera3D, interiors: Array):
	game = state
	cam = camera
	# Keep the roof out of the way while editing the room.
	rooms = interiors
	for interior in rooms:
		interior.get_node("%Roof").visible = true
	dust_cloud()

func show_floor():
	room = rooms[game.floor_id]
	clockwork = room.get_node("%Orrery")
	floor_lights = room.get_node("%FloorLights")
	for item in room.find_children("*", "MultiMeshInstance3D", true, false):
		var material: Material = item.material_override
		if material and material.resource_name != "":
			palette[material.resource_name] = material
	daylight.environment.ambient_light_color = Color("c4dcff") if game.floor_id else Color("fff4df")
	skylight.light_color = Color("c2d8ff") if game.floor_id else Color("ffe4bc")
	owl.owl_shift = -1
	repaint()

func repaint():
	var act := 3 if game.floor_id else clampi(game.completed()/5, 0, 2)
	for j in 6:
		var key := "Sky"+str(j)
		if key in palette:
			palette[key].albedo_color = WINDOW[act][0].lerp(WINDOW[act][1], j/5.0)
	if "Glass" in palette: palette.Glass.albedo_color = WINDOW[act][1]
	if "WindowArch" in palette: palette.WindowArch.albedo_color = WINDOW[act][2]
	if "Carpet" in palette:
		palette.Carpet.albedo_color = [Color("193849"),Color("392744"),Color("1e2949"),Color("153c40")][act]
	for i in 12:
		var lit := game.complete(i+game.floor_id*12)
		clockwork.light_hour(i,lit)
		floor_lights.get_child(i).visible = lit

func dust_cloud():
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	var mesh := SphereMesh.new()
	mesh.rings = 3
	mesh.radial_segments = 6
	multi.mesh = mesh
	multi.instance_count = 135
	sparks.multimesh = multi
	var dust := StandardMaterial3D.new()
	dust.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dust.albedo_color = Color("ffdfa0")
	sparks.material_override = dust
	sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func tick(dt: float):
	clock += dt
	owl.tick(dt,clock,cam,game.floor_id)
	clockwork.tick(dt,clock,game.completed())
	for i in 135:
		var a := i*14.64+clock*0.087
		var r := 0.011+0.008*sin(clock*1.5+5*i)
		var p := Vector3(fposmod(i*1.49,46)-23+0.38*sin(a),fposmod(clock*0.135+i*31.21,8.0)+12*game.floor_id,cos(i*4.44)*20.8+0.39*sin(a*2))
		sparks.multimesh.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*r),p))
