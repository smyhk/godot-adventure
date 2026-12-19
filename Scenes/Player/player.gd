class_name Player extends CharacterBody2D

var is_attacking: bool = false
@export var move_speed: float = 100.0
@export var acceleration: float = 10.0
@export var push_strength: float = 10.0
@onready var hp_bar: AnimatedSprite2D = %HPBar
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update_treasure_label()
	update_hp_bar()
	if SceneManager.player_spawn_position != Vector2.ZERO:
		position = SceneManager.player_spawn_position


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	if SceneManager.player_hp <= 0:
		return

	if !is_attacking:
		move_player()
	
	push_blocks()
	
	update_treasure_label()
	
	if Input.is_action_just_pressed("interact"):
		attack()
	
	move_and_slide()


func move_player() -> void:
	var move_vector: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	# velocity = move_vector * move_speed
	velocity = velocity.move_toward(move_vector * move_speed, acceleration)
	
	if velocity.x < 0.0:
		animated_sprite_2d.play("move_left")
		$InteractArea2D.position = Vector2(-5, 2)
	
	elif velocity.x > 0.0:
		animated_sprite_2d.play("move_right")
		$InteractArea2D.position = Vector2(5, 2)
	
	elif velocity.y < 0.0:
		animated_sprite_2d.play("move_up")
		$InteractArea2D.position = Vector2(0, -4)
	
	elif velocity.y > 0.0:
		animated_sprite_2d.play("move_down")
		$InteractArea2D.position = Vector2(0, 8)
		
	else: 
		animated_sprite_2d.stop()


func push_blocks() -> void:
	# Get last collision
	var collision: KinematicCollision2D = get_last_slide_collision()
	if collision:
		var collider_node := collision.get_collider()
		# Check if it's the block
		if collider_node.is_in_group("pushable"):
			# Push the object if it's the block
			var collision_normal: Vector2 = collision.get_normal() 
			collider_node.apply_central_force(-collision_normal * push_strength)


func die() -> void:
	print(" i'm dead bitch!")
	animated_sprite_2d.play("death")
	
	if $DeathTimer.is_stopped():
		$DeathTimer.start()


func _on_death_timer_timeout() -> void:
	SceneManager.player_hp = 3
	get_tree().call_deferred("reload_current_scene")


func update_treasure_label() -> void:
	var treasure_count: int = SceneManager.opened_chests.size()
	%TreasureLabel.text = str(treasure_count)


func update_hp_bar() -> void:
	match SceneManager.player_hp:
		3:
			hp_bar.play("3_hp")
		2:
			hp_bar.play("2_hp")
		1:
			hp_bar.play("1_hp")
		_:
			hp_bar.play("0_hp")


func attack() -> void:
	if not $AttackDurationTimer.is_stopped():
		return

	$Sword.visible = true
	%SwordArea2D.monitoring = true
	$AttackDurationTimer.start()
	is_attacking = true
	velocity = Vector2.ZERO
	
	var player_animation: String = animated_sprite_2d.animation
	match player_animation:
		"move_left":
			animated_sprite_2d.play("attack_left")
			animation_player.play("attack_left")
		"move_right":
			animated_sprite_2d.play("attack_right")
			animation_player.play("attack_right")
		"move_up":
			animated_sprite_2d.play("attack_up")
			animation_player.play("attack_up")
		"move_down":
			animated_sprite_2d.play("attack_down")
			animation_player.play("attack_down")


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("interactable"):
		body.can_interact = true


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.is_in_group("interactable"):
		body.can_interact = false


func _on_hit_box_area_2d_body_entered(body: Node2D) -> void:
	if SceneManager.player_hp > 0:
		SceneManager.player_hp -= 1
		update_hp_bar()
	
	if SceneManager.player_hp <= 0:
		die()
	
	var distance_to_player: Vector2 = global_position - body.global_position
	var knockback_direction: Vector2 = distance_to_player.normalized()
	var knockback_strength: float = 200.0
	velocity += knockback_direction * knockback_strength


func _on_sword_area_2d_body_entered(body: Node2D) -> void:
	var distance_to_enemy: Vector2 = body.global_position - global_position
	var knockback_direction: Vector2 = distance_to_enemy.normalized()
	
	var knockback_strength: float = 150.0
	body.velocity += knockback_direction * knockback_strength
	
	body.hit_points -= 1
	if body.hit_points <= 0:
		body.queue_free()


func _on_attack_duration_timer_timeout() -> void:
	$Sword.visible = false
	%SwordArea2D.monitoring = false
	is_attacking = false
	
	var player_animation: String = animated_sprite_2d.animation
	match player_animation:
		"attack_left":
			animated_sprite_2d.play("move_left")
		"attack_right":
			animated_sprite_2d.play("move_right")
		"attack_up":
			animated_sprite_2d.play("move_up")
		"attack_down":
			animated_sprite_2d.play("move_down")
