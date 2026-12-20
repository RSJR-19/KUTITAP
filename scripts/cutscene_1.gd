extends Control

@onready var decemberLabel = $CenterContainer/VBoxContainer/DecemberLabel
@onready var continueBtn = $continueBtn
@onready var clickAnywhereText = $CenterContainer/VBoxContainer/ClickAnywhereText

func _ready() -> void:
	decemberLabel.hide()
	continueBtn.hide()
	clickAnywhereText.hide()
	
	
	await get_tree().create_timer(2.0).timeout
	
	decemberLabel.show()
	
	await get_tree().create_timer(1.0).timeout
	
	continueBtn.show()
	clickAnywhereText.show()
	
func _on_continue_btn_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/jeepney_cutscene.tscn")
	
	
