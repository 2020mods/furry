extends Area2D

@export var bounce_force: float = -960.0

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	sprite.scale = sprite.scale.lerp(Vector2.ONE, minf(1.0, delta * 14.0))


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("bounce"):
		body.bounce(bounce_force)
		sprite.scale = Vector2(1.35, 0.55)
