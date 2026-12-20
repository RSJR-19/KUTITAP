extends Control

@onready var decemberLabel = $CenterContainer/VBoxContainer/DecemberLabel
@onready var continueBtn = $continueBtn
func _ready() -> void:
	decemberLabel.hide()
	continueBtn.hide()
	
	await get_tree().create_timer(2.0).timeout
	
	decemberLabel.show()
	
	await get_tree().create_timer(2.0).timeout
	
	continueBtn.show()
	
func _on_continue_btn_pressed() -> void:
	print("Connected")
