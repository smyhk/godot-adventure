extends StaticBody2D

var is_open: bool = false
var can_interact: bool = false
@export var chest_name: String


func _ready() -> void:
	if SceneManager.opened_chests.has(chest_name):
		is_open = true
		$AnimatedSprite2D.play("open")


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("interact") && can_interact:
		if !is_open:
			open_chest()


func open_chest() -> void:
	is_open = true
	$AudioStreamPlayer2D.play()
	$AnimatedSprite2D.play("open")
	$Sprite2D.visible = true
	$Timer.start()
	SceneManager.opened_chests.append(chest_name)


func _on_timer_timeout() -> void:
	$Sprite2D.visible = false
