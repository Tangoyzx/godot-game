extends CharacterBody2D

## 横版平台跳跃玩家控制器
## 提供：左右移动、跳跃、变跳跃高度、土狼时间、跳跃缓冲、空中控制、下落加速

@export_group("Movement")
@export var run_speed: float = 110.0
@export var ground_accel: float = 900.0
@export var ground_friction: float = 1200.0
@export var air_accel: float = 600.0
@export var air_friction: float = 200.0

@export_group("Jump")
@export var jump_velocity: float = -260.0
@export var max_fall_speed: float = 400.0
@export var fall_gravity_scale: float = 1.4
@export var variable_jump_cutoff: float = 0.4
@export var coyote_time: float = 0.08
@export var jump_buffer_time: float = 0.1

var _gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity", 900.0)
var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0


func _physics_process(delta: float) -> void:
	_update_timers(delta)
	_handle_horizontal(delta)
	_handle_gravity(delta)
	_handle_jump()

	move_and_slide()

	if is_on_floor():
		_coyote_timer = coyote_time


func _update_timers(delta: float) -> void:
	_coyote_timer = maxf(_coyote_timer - delta, 0.0)
	_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)

	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = jump_buffer_time


func _handle_horizontal(delta: float) -> void:
	var input_x := Input.get_axis("move_left", "move_right")
	var target_speed := input_x * run_speed

	var accel := ground_accel if is_on_floor() else air_accel
	var friction := ground_friction if is_on_floor() else air_friction

	if absf(input_x) > 0.01:
		velocity.x = move_toward(velocity.x, target_speed, accel * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)


func _handle_gravity(delta: float) -> void:
	if is_on_floor():
		return

	var g := _gravity
	if velocity.y > 0.0:
		g *= fall_gravity_scale
	velocity.y = minf(velocity.y + g * delta, max_fall_speed)


func _handle_jump() -> void:
	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = jump_velocity
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0

	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= variable_jump_cutoff
