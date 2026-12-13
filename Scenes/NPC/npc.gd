extends StaticBody2D

var dialogue_index: int = 0
var can_interact: bool = false
@export var dialogue_lines: Array[String] = ["Hi!", "How are you?", "Bye!"]

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact") && can_interact:
		$AudioStreamPlayer2D.play()
		if dialogue_index < dialogue_lines.size():
			$CanvasLayer.visible = true
			get_tree().paused = true
			
			$CanvasLayer/DialogueLabel.text = dialogue_lines[dialogue_index]
			dialogue_index += 1
		else:
			$CanvasLayer.visible = false
			dialogue_index = 0
			get_tree().paused = false
