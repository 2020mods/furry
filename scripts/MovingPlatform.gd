extends AnimatableBody2D

@export var move_offset: Vector2 = Vector2(200, 0)
@export var speed: float = 1.4
@export var phase_offset: float = 0.0

var _origin: Vector2
var _time: float = 0.0


func _ready() -> void:
	sync_to_physics = true
	_origin = position
	_time = phase_offset


func _physics_process(delta: float) -> void:
	if move_offset == Vector2.ZERO:
		return
	_time += delta * speed
	var t := (sin(_time) + 1.0) * 0.5
	position = _origin.lerp(_origin + move_offset, t)
