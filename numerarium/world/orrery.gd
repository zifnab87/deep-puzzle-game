extends Node3D

@onready var rotor: Node3D = %Rotor
@onready var sun: Node3D = %Sun
@onready var hours: Node3D = %Hours

func tick(dt: float, elapsed: float, filled: int):
	rotor.rotation.z += 0.19 * dt
	sun.scale = Vector3.ONE * (0.44 + 0.045 * sin(elapsed * 1.6) + 0.006 * filled)

func light_hour(index: int, lit: bool):
	hours.get_child(index).visible = lit
