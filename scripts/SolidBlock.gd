@tool
extends StaticBody2D

@export var block_size: Vector2 = Vector2(128, 64):
	set(value):
		block_size = value
		_apply_size()

@export var block_texture: Texture2D = preload("res://assets/tiles/tile_factory.png"):
	set(value):
		block_texture = value
		_apply_size()


func _ready() -> void:
	_apply_size()


func _apply_size() -> void:
	if not is_inside_tree():
		return
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite:
		sprite.texture = block_texture
		sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		sprite.region_enabled = true
		sprite.region_rect = Rect2(Vector2.ZERO, block_size)
	var col := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col:
		var rect := RectangleShape2D.new()
		rect.size = block_size
		col.shape = rect
