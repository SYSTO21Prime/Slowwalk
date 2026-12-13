extends CharacterBody2D

@export_category("Movement")
@export var gravity: float = 600.0
@export var walking_speed: float = 60.0
@export var air_speed: float = 80.0

@export_category("Propulsion")
@export var jump_strength: float = 200.0
@export var max_jump_strenght: float = 600.0

@export_category("Battery")
@export var max_bat: float = 100.0
@export var bat_charge_rate: float = 50.0
@export var bat_drain_rate: float = 75.0
var current_bat: float = 0.0

@export_category("Dash")
@export var dash_speed: float = 450.0
@export var dash_drain_rate: float=75.0
var is_dashing: bool = false
var dash_direction: float = 0.0
var current_body_animation: String = ""

func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += (gravity*delta)

func handle_jump() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor() and not is_dashing:
		var battery_ratio = current_bat / max_bat
		var propulsion_strenght = lerpf(jump_strength,max_jump_strenght,battery_ratio)
		velocity.y = -propulsion_strenght
		

func handle_facing()->void:
	if velocity.x > 0:
		$Visuals.scale.x = 0.25
	elif velocity.x < 0:
		$Visuals.scale.x = -0.25

func handle_propulsion()->void:
	if not is_dashing and velocity.y < 0:
		$Visuals/Propulsion.emitting = true
	else:
		$Visuals/Propulsion.emitting = false


func handle_movement(delta: float) -> void:
	var direction = Input.get_axis("left","right")
	if is_on_floor() and velocity.y >= 0:
		velocity.x = direction * walking_speed
	else:
		velocity.x = direction * air_speed
	handle_battery(direction,delta)

func handle_battery(direction: float,delta:float)->void:
	if is_on_floor() and velocity.y >= 0:
		if direction != 0.0:
			current_bat += bat_charge_rate * delta
		else:
			current_bat -= bat_drain_rate * delta
		current_bat = clampf(current_bat,0,max_bat)
		if current_bat >= max_bat:
			is_dashing = true
			dash_direction = direction
			velocity.x = dash_direction * dash_speed


func handle_dash(delta: float)->void:
	velocity.x = dash_direction * dash_speed
	current_bat -= dash_drain_rate * delta
	current_bat = clampf(current_bat,0,max_bat)
	if current_bat <= 0:
		is_dashing = false

func handle_treads()->void:
	if is_on_floor() and velocity.y >= 0.0:
		if is_dashing:
			$Visuals/Backtreds.speed_scale = 3
			$Visuals/Backtreds.play("drive")
			$Visuals/Fronttreads.speed_scale = 3
			$Visuals/Fronttreads.play("drive")
		elif not velocity.x == 0.0:
			$Visuals/Backtreds.speed_scale = 1
			$Visuals/Backtreds.play("drive")
			$Visuals/Fronttreads.speed_scale = 1
			$Visuals/Fronttreads.play("drive")
		else:
			$Visuals/Fronttreads.pause()
			$Visuals/Backtreds.pause()
	else:
		$Visuals/Fronttreads.pause()
		$Visuals/Backtreds.pause()

func handle_animation()->void:
	var desired_animation: String
	$AnimationPlayer.speed_scale = 1.0
	if is_dashing:
		desired_animation = "overload"
	elif not is_on_floor() or velocity.y < 0:
		desired_animation = "jump"
	else:
		desired_animation = "idle"
		if velocity.x != 0:
			$AnimationPlayer.speed_scale = 2.0
	if desired_animation != current_body_animation:
		$AnimationPlayer.play(desired_animation)
		current_body_animation = desired_animation

func force_push()->void:
	if not is_dashing:
		current_bat = max_bat
		is_dashing = true
		dash_direction = 1.0

func _physics_process(delta: float) -> void:
	apply_gravity(delta)
	handle_jump()
	if not is_dashing:
		handle_movement(delta)
	else:
		handle_dash(delta)
	handle_facing()
	handle_treads()
	handle_animation()
	handle_propulsion()
	move_and_slide()
