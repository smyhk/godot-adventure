extends CharacterBody2D

var target: Node2D
var hit_points: int = 2
@export var speed: float = 30.0
@export var acceleration: float = 5.0
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D


func _physics_process(delta: float) -> void:
	chase_target()
	
	animate_enemy()
	
	move_and_slide()


func chase_target() -> void:
	if target:
		var distance_to_player: Vector2
		distance_to_player = target.global_position - global_position
		
		var direction_normalized = distance_to_player.normalized()
		velocity = velocity.move_toward(direction_normalized * speed, acceleration)


func animate_enemy() -> void:
	var normal_velocity: Vector2 = velocity.normalized()
	
	if normal_velocity.x > 0.707:
		animated_sprite_2d.play("move_right")
	elif normal_velocity.x < -0.707:
		animated_sprite_2d.play("move_left")
	elif normal_velocity.y > 0.707:
		animated_sprite_2d.play("move_down")
	elif normal_velocity.y < -0.707:
		animated_sprite_2d.play("move_up")


func _on_player_detect_area_2d_body_entered(body: Node2D) -> void:
	if body is Player:
		target = body
