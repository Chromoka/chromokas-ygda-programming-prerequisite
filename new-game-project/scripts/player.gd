extends CharacterBody2D

const SPEED: int = 150
const JUMP: int = 300
const DISC = preload("res://scenes/disc.tscn")
var x_direction: int = 0
var speedmulti: int = 1
var dead: bool = false
var thread: Thread

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	if Input.is_action_pressed("Left") and not dead:
		x_direction	 = -1
		$AnimatedSprite2D.flip_h = true
	elif Input.is_action_pressed("Right") and not dead:
		x_direction = 1
		$AnimatedSprite2D.flip_h = false
	else:
		x_direction = 0
	if Input.is_action_pressed("Speed Up") and $SpeedCooldown.is_stopped():
		$SpeedCooldown.start()
		$SpeedDuration.start()
		speedmulti = 2
	if $SpeedDuration.is_stopped():
		speedmulti = 1
	if x_direction == 0:
		$AnimatedSprite2D.play("idle")
	else:
		$AnimatedSprite2D.play("run")
	velocity.x = x_direction * SPEED * speedmulti
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif Input.is_action_pressed("Jump") and not dead:
		velocity.y -= JUMP
	if velocity.y < 0:
		$AnimatedSprite2D.play("jump")
	elif velocity.y > 0:
		$AnimatedSprite2D.play("fall")
	move_and_slide()
	if Input.is_action_pressed("Shoot") and $DiscCooldown.is_stopped():
		$DiscCooldown.start()
		var disc2: Area2D = DISC.instantiate()
		disc2.position = position
		if $AnimatedSprite2D.flip_h == true:
			disc2.x_direction = -1
		else:
			disc2.x_direction = 1
		get_tree().current_scene.add_child(disc2)
	pass

func _exit_tree() -> void:
	if thread:
		if thread.is_alive():
			thread.wait_to_finish()

func die() -> void:
	velocity = Vector2.ZERO
	dead = true
	$CollisionShape2D.set_deferred("disabled", true)
	$AnimatedSprite2D.flip_v = true
	Engine.time_scale = 0.5
	await get_tree().create_timer(0.75).timeout
	Engine.time_scale = 1
	get_tree().change_scene_to_file("res://scenes/world.tscn")
