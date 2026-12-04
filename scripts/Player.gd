extends CharacterBody2D

signal died(death_position: Vector2)
signal respawned

const WALK_SPEED := 330.0
const SPRINT_SPEED := 510.0
const GROUND_ACCEL := 3400.0
const GROUND_DECEL := 3800.0
const AIR_ACCEL := 2350.0
const AIR_DECEL := 1150.0

const JUMP_VELOCITY := -655.0
const SPRINT_JUMP_BONUS := -50.0
const GRAVITY := 1950.0
const FALL_GRAVITY_MULT := 1.28
const MAX_FALL_SPEED := 980.0

const WALL_SLIDE_SPEED := 165.0
const WALL_JUMP_VELOCITY := Vector2(470.0, -645.0)
const WALL_JUMP_SPRINT_VELOCITY := Vector2(560.0, -685.0)
const WALL_JUMP_LOCK_TIME := 0.12

const COYOTE_TIME := 0.11
const WALL_COYOTE_TIME := 0.12
const JUMP_BUFFER_TIME := 0.13

var spawn_position: Vector2 = Vector2.ZERO
var is_dead: bool = false
var controls_locked: bool = false

var _coyote_timer: float = 0.0
var _wall_coyote_timer: float = 0.0
var _last_wall_normal: float = 0.0
var _jump_buffer_timer: float = 0.0
var _wall_jump_lock_timer: float = 0.0
var _was_on_floor: bool = false
var _facing: int = 1
var _run_cycle: float = 0.0
var _wall_dust_timer: float = 0.0

@onready var visual_root: Node2D = $VisualRoot
@onready var head_sprite: Sprite2D = $VisualRoot/HeadSprite
@onready var limbs: Node2D = $VisualRoot/Limbs
@onready var wall_ray_left: RayCast2D = $WallRayLeft
@onready var wall_ray_right: RayCast2D = $WallRayRight
@onready var splat_particles: CPUParticles2D = $SplatParticles
@onready var dust_particles: CPUParticles2D = $DustParticles


func _ready() -> void:
	spawn_position = global_position
	_was_on_floor = is_on_floor()


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if controls_locked:
		velocity.x = move_toward(velocity.x, 0.0, GROUND_DECEL * delta)
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)
		move_and_slide()
		_update_visuals(delta, 0.0, false)
		return

	var input_dir := Input.get_axis("move_left", "move_right")
	var sprinting := GameState.auto_sprint or Input.is_action_pressed("sprint")

	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)

	# Ground & Coyote timers
	var on_floor := is_on_floor()
	if on_floor:
		_coyote_timer = COYOTE_TIME
		if not _was_on_floor and velocity.y >= 0.0:
			visual_root.scale = Vector2(1.26, 0.74)
			dust_particles.emitting = true
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)
	_was_on_floor = on_floor

	# Wall detection (on_wall + raycasts for forgiving wall jumps)
	var wall_normal := _detect_wall_normal()
	var touching_wall := (not on_floor) and wall_normal != 0.0
	if touching_wall:
		_wall_coyote_timer = WALL_COYOTE_TIME
		_last_wall_normal = wall_normal
	else:
		_wall_coyote_timer = maxf(0.0, _wall_coyote_timer - delta)

	# Horizontal acceleration
	if _wall_jump_lock_timer > 0.0:
		_wall_jump_lock_timer -= delta
	else:
		var target_speed := input_dir * (SPRINT_SPEED if sprinting else WALK_SPEED)
		var accel := (GROUND_ACCEL if on_floor else AIR_ACCEL) if absf(input_dir) > 0.05 else (GROUND_DECEL if on_floor else AIR_DECEL)
		velocity.x = move_toward(velocity.x, target_speed, accel * delta)

	# Facing update
	if absf(input_dir) > 0.1 and _wall_jump_lock_timer <= 0.0:
		_facing = 1 if input_dir > 0.0 else -1

	# Wall slide
	var is_wall_sliding := false
	if touching_wall and velocity.y > 0.0:
		var pressing_into_wall := (wall_normal < 0.0 and input_dir > 0.05) or (wall_normal > 0.0 and input_dir < -0.05)
		if pressing_into_wall or absf(input_dir) < 0.05:
			is_wall_sliding = true
			velocity.y = minf(velocity.y, WALL_SLIDE_SPEED)
			_wall_dust_timer -= delta
			if _wall_dust_timer <= 0.0:
				_wall_dust_timer = 0.07
				dust_particles.restart()

	# Jump / Wall Jump execution
	if _jump_buffer_timer > 0.0:
		if _coyote_timer > 0.0:
			velocity.y = JUMP_VELOCITY + (SPRINT_JUMP_BONUS if sprinting and absf(velocity.x) > 220.0 else 0.0)
			_coyote_timer = 0.0
			_jump_buffer_timer = 0.0
			visual_root.scale = Vector2(0.75, 1.32)
			dust_particles.restart()
			GameState.play_sfx(GameState.sfx_jump)
		elif _wall_coyote_timer > 0.0:
			var wv := WALL_JUMP_SPRINT_VELOCITY if sprinting else WALL_JUMP_VELOCITY
			velocity.x = _last_wall_normal * wv.x
			velocity.y = wv.y
			_facing = 1 if _last_wall_normal > 0.0 else -1
			_wall_coyote_timer = 0.0
			_jump_buffer_timer = 0.0
			_wall_jump_lock_timer = WALL_JUMP_LOCK_TIME
			visual_root.scale = Vector2(0.72, 1.34)
			dust_particles.restart()
			GameState.play_sfx(GameState.sfx_wall_jump)

	# Variable jump height on release
	if Input.is_action_just_released("jump") and velocity.y < -140.0:
		velocity.y *= 0.48

	# Gravity
	if not on_floor:
		var g := GRAVITY * (FALL_GRAVITY_MULT if velocity.y > 0.0 else 1.0)
		velocity.y = minf(velocity.y + g * delta, MAX_FALL_SPEED)

	move_and_slide()
	_update_visuals(delta, input_dir, is_wall_sliding)


func _detect_wall_normal() -> float:
	if is_on_wall():
		var n := get_wall_normal()
		if absf(n.x) > 0.5:
			return signf(n.x)
	if wall_ray_left.is_colliding():
		return 1.0
	if wall_ray_right.is_colliding():
		return -1.0
	return 0.0


func _update_visuals(delta: float, input_dir: float, is_wall_sliding: bool) -> void:
	visual_root.scale = visual_root.scale.lerp(Vector2.ONE, minf(1.0, delta * 14.0))
	head_sprite.flip_h = (_facing < 0)

	if is_wall_sliding:
		visual_root.rotation = lerpf(visual_root.rotation, _last_wall_normal * -0.12, delta * 15.0)
	elif is_on_floor():
		visual_root.rotation = lerpf(visual_root.rotation, clampf(velocity.x / 3000.0, -0.14, 0.14), delta * 16.0)
	else:
		visual_root.rotation = lerpf(visual_root.rotation, clampf(velocity.x / 2500.0, -0.18, 0.18), delta * 10.0)

	if is_on_floor() and absf(velocity.x) > 25.0:
		_run_cycle += delta * (18.0 if absf(velocity.x) > 380.0 else 13.0)
	else:
		_run_cycle = 0.0

	limbs.set("run_cycle", _run_cycle)
	limbs.set("is_on_floor_state", is_on_floor())
	limbs.set("is_wall_sliding", is_wall_sliding)
	limbs.set("facing", _facing)
	limbs.set("vel_y", velocity.y)
	limbs.queue_redraw()


func bounce(force: float) -> void:
	if is_dead:
		return
	velocity.y = force
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	visual_root.scale = Vector2(0.7, 1.38)
	dust_particles.restart()
	GameState.play_sfx(GameState.sfx_bounce)


func die() -> void:
	if is_dead or controls_locked:
		return
	is_dead = true
	velocity = Vector2.ZERO
	visual_root.visible = false
	splat_particles.restart()
	GameState.play_sfx(GameState.sfx_splat, 0.12, 0.0)
	GameState.record_death()
	died.emit(global_position)

	await get_tree().create_timer(0.24).timeout
	if not is_inside_tree():
		return
	respawn()


func respawn() -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	_coyote_timer = 0.0
	_wall_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	_wall_jump_lock_timer = 0.0
	is_dead = false
	visual_root.visible = true
	visual_root.scale = Vector2(1.35, 0.65)
	visual_root.rotation = 0.0
	respawned.emit()
