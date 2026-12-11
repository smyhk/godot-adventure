extends StaticBody2D

var is_open: bool = false
var can_interact: bool = false

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("interact") && can_interact:
		if !is_open:
			open_chest()


func open_chest() -> void:
	is_open = true
	$AnimatedSprite2D.play("open")
	$Sprite2D.visible = true
	$Timer.start()


func _on_timer_timeout() -> void:
	$Sprite2D.visible = false
