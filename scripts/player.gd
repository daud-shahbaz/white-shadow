extends CharacterBody2D

@export var move_speed := 180.0
@export var acceleration := 1000.0
@export var friction := 1200.0
@export var jump_velocity := -400.0
@export var gravity := 980.0

@export var shadow_gain_rate := 3.0
@export var shadow_max := 100.0
@export var shadow_thresholds := [20.0, 50.0, 80.0]
@export var speed_bonus_per_level := 0.12
@export var power_names := ["Faint Spark", "Veil Step", "Umbral Flow", "Eclipse Edge"]

var shadow_value := 0.0
var shadow_level := 0
var last_move_dir := Vector2.RIGHT

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _process(delta: float) -> void:
	_update_shadow(delta)
	_update_animation()

func _physics_process(delta: float) -> void:
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	
	# Horizontal movement
	var input_x := Input.get_axis("ui_left", "ui_right")
	if abs(input_x) > 0.01:
		last_move_dir = Vector2(input_x, 0).normalized()
		var target_speed := move_speed * (1.0 + shadow_level * speed_bonus_per_level)
		velocity.x = move_toward(velocity.x, input_x * target_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, friction * delta)

	move_and_slide()

func _update_shadow(delta: float) -> void:
	if shadow_value < shadow_max:
		shadow_value = min(shadow_max, shadow_value + shadow_gain_rate * delta)
		var new_level := 0
		for threshold in shadow_thresholds:
			if shadow_value >= threshold:
				new_level += 1
		if new_level != shadow_level:
			shadow_level = new_level

func _update_animation() -> void:
	# Flip sprite based on horizontal movement
	if abs(velocity.x) > 0.1:
		sprite.flip_h = velocity.x < 0.0
	
	# Play running animation when moving on ground
	var is_moving: bool = abs(velocity.x) > 1.0
	if is_on_floor():
		if is_moving:
			if not sprite.is_playing() or sprite.animation != "default":
				sprite.play("default")
		else:
			sprite.stop()
			sprite.frame = 0
	# In the air (jumping/falling)
	else:
		sprite.stop()
		sprite.frame = 1  # Use frame 1 for jump pose

func get_shadow_label() -> String:
	var percent := int((shadow_value / shadow_max) * 100.0)
	return "Shadow " + str(percent) + "% (Lv " + str(shadow_level) + ")"

func get_power_label() -> String:
	if power_names.is_empty():
		return "Unknown"
	var index: int = clampi(shadow_level, 0, power_names.size() - 1)
	return power_names[index]
