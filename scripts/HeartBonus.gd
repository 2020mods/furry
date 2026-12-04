extends Area2D

signal collected

@export var level_index: int = 1

var _taken: bool = false
var _base_y: float = 0.0
var _t: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var particles: CPUParticles2D = $Sparkles


func _ready() -> void:
	_base_y = position.y
	if GameState.hearts_collected[clampi(level_index - 1, 0, GameState.TOTAL_LEVELS - 1)]:
		modulate.a = 0.45
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if _taken:
		return
	_t += delta * 3.5
	sprite.position.y = sin(_t) * 5.0
	sprite.scale = Vector2.ONE * (1.2 + sin(_t * 2.0) * 0.08)


func _on_body_entered(body: Node2D) -> void:
	if _taken or not body.is_in_group("player"):
		return
	_taken = true
	sprite.visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	particles.restart()
	GameState.collect_heart(level_index)
	GameState.play_sfx(GameState.sfx_collect)
	collected.emit()
	await get_tree().create_timer(0.6).timeout
	if is_inside_tree():
		queue_free()
