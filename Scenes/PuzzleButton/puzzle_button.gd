extends Area2D

signal pressed
signal unpressed

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@export var is_single_use_button: bool = false

var bodies_on_top: int = 0

func _on_body_entered(body: Node2D) -> void:
	bodies_on_top += 1
	if body.is_in_group("pushables") || body is Player:
		if bodies_on_top == 1:
			pressed.emit()
			print("i have been pushed")
			animated_sprite_2d.play("pressed")


func _on_body_exited(body: Node2D) -> void:
	if is_single_use_button:
		return
		
	bodies_on_top -= 1
	if body.is_in_group("pushables") || body is Player:
		if bodies_on_top == 0:
			unpressed.emit()
			print("no longer pushed")
			animated_sprite_2d.play("unpressed")
