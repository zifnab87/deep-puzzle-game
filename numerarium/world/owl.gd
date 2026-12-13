extends Node3D

@onready var head: Node3D = %Head
@onready var wings := [%LeftWing, %RightWing]
@onready var eyes := [%LeftEye, %RightEye]
@onready var perch := position

var owl_shift := -1.0
var owl_goal := Vector3.ZERO
var owl_from := Vector3.ZERO

func flutter(at:Vector3):
	owl_from = position
	owl_goal = at
	owl_shift = 0

func tick(dt: float, clock: float, cam: Camera3D, floor_id: int):
	if owl_shift>=0: owl_shift += dt
	var flying := owl_shift>=0 and owl_shift<2.2
	var speed := 19.0 if flying else 8.0
	var dest := perch+Vector3.UP*floor_id*12.0+Vector3(sin(clock*0.65)*0.27,0.088*sin(clock*2.7),0.05)
	if flying:
		var s := smoothstep(0,0.61,owl_shift)
		dest = owl_from.lerp(owl_goal,s).lerp(dest,smoothstep(0.93,2.2,owl_shift))
		dest.y += sin(PI*s)*0.38+0.12*sin(clock*6.8)
	position = dest
	look_at(cam.position,Vector3.UP,true)
	head.rotation.z = 0.11*sin(clock*1.52)+0.059*sin(clock*3)
	head.rotation.y = clampf((get_viewport().get_mouse_position().x-720.0)*0.00055,-0.31,0.31) if not flying else 0.0
	for i in 2:
		wings[i].rotation.z = (-1 if i==0 else 1)*((-0.15 if flying else -0.56)+sin(clock*speed)*(0.86 if flying else 0.41))
		eyes[i].scale.y = 0.17 if fmod(clock,3.8)<0.14 else 1.0
