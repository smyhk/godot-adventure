extends StaticBody2D

var can_interact: bool = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("interact") && can_interact:
		if $CanvasLayer.visible:
			$CanvasLayer.visible = false
			get_tree().paused = false
		else:
			$CanvasLayer.visible = true
			# Pause the game when the player interacts with an NPC
			get_tree().paused = true
