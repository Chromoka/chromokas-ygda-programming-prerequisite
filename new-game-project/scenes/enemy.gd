extends CharacterBody2D

const SPEED: int = 50
var x_direction: int = 1

func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	for i in get_slide_collision_count():
		var collider = get_slide_collision(i).get_collider()
		if collider.is_in_group("Player"):
			collider.die()
	
	if is_on_wall():
		x_direction *= -1
		if x_direction == -1:
			$AnimatedSprite2D.flip_h = true
		else:
			$AnimatedSprite2D.flip_h = false
	velocity.x = SPEED * x_direction
	move_and_slide()
