extends Area2D

signal goal_reached(is_final_level: bool)

@export var is_final_level: bool = false
@export var callout_text: String = "Спаси меня!"

var _triggered: bool = false
var _bob_time: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var bubble_label: Label = $SpeechBubble/Label
@onready var speech_bubble: PanelContainer = $SpeechBubble
@onready var aura_particles: CPUParticles2D = $AuraParticles
@onready var win_particles: CPUParticles2D = $WinParticles


func _ready() -> void:
	bubble_label.text = callout_text
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if _triggered:
		return
	_bob_time += delta * 3.0
	sprite.position.y = -48.0 + sin(_bob_time) * 4.0
	sprite.rotation = sin(_bob_time * 0.7) * 0.04
	speech_bubble.position.y = -132.0 + sin(_bob_time + 1.0) * 3.0


func _on_body_entered(body: Node2D) -> void:
	if _triggered or not body.is_in_group("player"):
		return
	if body.get("is_dead") == true:
		return
	_triggered = true
	body.set("controls_locked", true)

	if is_final_level:
		bubble_label.text = "Чуджак!! Ты спас меня! ♥"
		win_particles.restart()
		GameState.play_sfx(GameState.sfx_victory, 0.0, 0.0)
		var tw := create_tween()
		tw.tween_property(sprite, "scale", Vector2(0.85, 0.85), 0.2).set_trans(Tween.TRANS_BACK)
		tw.tween_property(sprite, "scale", Vector2(0.75, 0.75), 0.2)
		await get_tree().create_timer(1.4).timeout
	else:
		bubble_label.text = "ААА! Меня уносят дальше!!"
		aura_particles.emitting = false
		GameState.play_sfx(GameState.sfx_level_clear, 0.0, 0.0)
		# Super Meat Boy style snatch upward!
		var tw := create_tween()
		tw.tween_property(sprite, "modulate", Color(0.55, 0.25, 0.85, 1.0), 0.18)
		tw.parallel().tween_property(sprite, "position:y", -480.0, 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(sprite, "modulate:a", 0.0, 0.75)
		await tw.finished

	if is_inside_tree():
		goal_reached.emit(is_final_level)
