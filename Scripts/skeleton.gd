extends CharacterBody2D


var health = 3
var can_take_damage = true
const SPEED = 100
const GRAVITY = 900

@onready var player = $"../Player"
@onready var animated_sprite_2d = $AnimatedSprite2D

func _physics_process(delta):
	if not player:
		return
	
	# Apply gravity
	velocity.y += GRAVITY * delta
	
	# Horizontal chase only
	if player.global_position.x > global_position.x:
		velocity.x = SPEED
	else:
		velocity.x = -SPEED
		
	if velocity.x != 0:
		animated_sprite_2d.flip_h = velocity.x < 0

	move_and_slide()

	for i in range(get_slide_collision_count()):
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider.is_in_group("player") and can_take_damage:
			can_take_damage = false
			$CanTakeDamage.start()
			health -= 1
	
	if health <= 0:
		queue_free()


func _on_detect_area_body_entered(body):
	if body.name == "Player":
		animated_sprite_2d.play("attack")
		$DamageArea.visible = true


func _on_detect_area_body_exited(body):
	if body.name == "Player":
		animated_sprite_2d.play("idle")
		$DamageArea.visible = false


func _on_damage_area_body_exited(body):
	player.health -= 10
	$"../CanvasLayer/ProgressBar".value = player.health


func _on_can_take_damage_timeout():
	can_take_damage = true
