extends Node2D

var run_cycle: float = 0.0
var is_on_floor_state: bool = true
var is_wall_sliding: bool = false
var facing: int = 1
var vel_y: float = 0.0


func _draw() -> void:
	var ink := Color(0.1, 0.06, 0.09, 1.0)
	var suit := Color(0.86, 0.16, 0.25, 1.0)
	var shoe := Color(0.16, 0.16, 0.2, 1.0)

	# Small Meat-Boy-inspired torso behind Chudjak's head
	draw_rect(Rect2(-8, -2, 16, 12), suit, true)
	draw_rect(Rect2(-8, -2, 16, 12), ink, false, 2.0)

	# Animated legs
	var left_foot := Vector2(-5, 16)
	var right_foot := Vector2(5, 16)

	if is_wall_sliding:
		left_foot = Vector2(-7 * facing, 13)
		right_foot = Vector2(3 * facing, 15)
	elif not is_on_floor_state:
		if vel_y < 0.0:
			left_foot = Vector2(-6, 13)
			right_foot = Vector2(6, 15)
		else:
			left_foot = Vector2(-7, 16)
			right_foot = Vector2(7, 13)
	elif run_cycle > 0.01:
		var s := sin(run_cycle)
		left_foot = Vector2(-4 + s * 7.0, 16 - maxf(0.0, -cos(run_cycle)) * 4.0)
		right_foot = Vector2(4 - s * 7.0, 16 - maxf(0.0, cos(run_cycle)) * 4.0)

	draw_line(Vector2(-4, 8), left_foot, ink, 3.2)
	draw_line(Vector2(4, 8), right_foot, ink, 3.2)
	draw_circle(left_foot, 3.2, shoe)
	draw_circle(right_foot, 3.2, shoe)

	# Animated tiny arms
	var arm_swing := sin(run_cycle) * 5.0 if run_cycle > 0.01 else 0.0
	var left_hand := Vector2(-12, 5 + arm_swing)
	var right_hand := Vector2(12, 5 - arm_swing)
	if is_wall_sliding:
		left_hand = Vector2(10 * -facing, -6)
		right_hand = Vector2(10 * facing, 6)
	elif not is_on_floor_state:
		left_hand = Vector2(-13, -3)
		right_hand = Vector2(13, -3)

	draw_line(Vector2(-7, 2), left_hand, ink, 2.6)
	draw_line(Vector2(7, 2), right_hand, ink, 2.6)
	draw_circle(left_hand, 2.6, Color(0.95, 0.92, 0.9))
	draw_circle(right_hand, 2.6, Color(0.95, 0.92, 0.9))
