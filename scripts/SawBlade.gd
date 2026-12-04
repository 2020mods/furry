extends Area2D

@export var rotation_speed: float = 8.0
@export var patrol_offset: Vector2 = Vector2.ZERO
@export var patrol_speed: float = 1.6
@export var phase_offset: float = 0.0

var _origin: Vector2
var _time: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	_origin = position
	_time = phase_offset
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	sprite.rotation += rotation_speed * delta
	if patrol_offset != Vector2.ZERO:
		_time += delta * patrol_speed
		var t := (sin(_time) + 1.0) * 0.5
		position = _origin.lerp(_origin + patrol_offset, t)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("die"):
		body.die()
