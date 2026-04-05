class_name TestBouncyBall extends BouncyBall

var frozen = true

func character_process(delta: float) -> void:
	if not frozen:
		velocity.y += 1600 * delta
		collide_and_bounce(velocity.x * delta, velocity.y * delta)
	if Input.get_action_raw_strength("debug") == 1:
		frozen = false
