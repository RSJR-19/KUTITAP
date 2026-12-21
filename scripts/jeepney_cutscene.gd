extends Control

@onready var story_texts = ['I always liked Chrsitmas season', 'For some reason people are all giving', 'At other days I would have to hand out red envelopes...', 'Hoping when it returned to me, it has some coins inside', 'but during Christmas is a different story', 'A few Christmas carols would do.']
@onready var counter = 0
@onready var storyText = $PanelContainer/ColorRect/storyText
@onready var jeepney = $Jeepney
@onready var road = $Road

func _ready() -> void:
	storyText.text = story_texts[counter]
	jeepney.play('default')
	road.play('default')

func next_message():
	counter += 1
	
func display_message():
	storyText.text = story_texts[counter]
	

func _on_button_pressed() -> void:
	next_message()
	if counter < len(story_texts):
		display_message()
	else:
		get_tree().change_scene_to_file("res://scenes/town.tscn")
