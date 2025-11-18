extends CharacterBody2D

const SPEED = 150.0
const JUMP_VELOCITY = -400.0

var is_jumping := false

var knockback_vector := Vector2.ZERO

@onready var texture := $animation as AnimatedSprite2D
@onready var remote_transformer := $remote as RemoteTransform2D

signal death()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		is_jumping = true
	elif is_on_floor():
		is_jumping = false

	var direction := Input.get_axis("ui_left", "ui_right")
	
	if is_jumping:
			texture.play("jumping") 
	
	if direction:
		velocity.x = direction * SPEED
		texture.scale.x = direction
		
		if is_jumping == false:		
				texture.play("running")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		texture.play("idle")
	if knockback_vector != Vector2.ZERO:
		velocity = knockback_vector
	move_and_slide()


func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body and body.is_in_group("enemies"):
		if Globals.player_life <= 1:
			queue_free()
			emit_signal("death")
		else:
			# Fallback robusto: decide direção pelo position do corpo que entrou
			if body.global_position.x < global_position.x:
				push_warning("fallback: corpo à esquerda")
				take_damage(Vector2(200, -200))
			else:
				push_warning("fallback: corpo à direita")
				take_damage(Vector2(-200, -200))

func follow_camera(camera):
	var camera_path = camera.get_path()
	remote_transformer.remote_path = camera_path

func take_damage(knockback_force := Vector2.ZERO, duration := 0.25):
	Globals.player_life -= 1
	if knockback_force != Vector2.ZERO:
		knockback_vector = knockback_force
		
		var knockback_tween :=get_tree().create_tween()
		knockback_tween.parallel().tween_property(self, "knockback_vector", Vector2.ZERO, duration)
		texture.modulate = Color(1,0,0,1)
		knockback_tween.parallel().tween_property(texture,"modulate", Color(1,1,1,1),duration)
