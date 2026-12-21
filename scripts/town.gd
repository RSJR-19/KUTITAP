extends Node2D
@onready var jeep = $Jeepney
@onready var player = $Player
@onready var player_exit = $Jeepney/playerExit
@onready var player_landing = $PlayerLanding
@onready var objective_label = $UI/ObjectiveLabel
@onready var jeepney_stop = $JeepneyStop

func _ready() -> void:
	player.hide()
	objective_label.hide()
	
	await arrival_sequence()
	
func arrival_sequence() -> void:
	var jeep_tween = create_tween()
	
	jeep_tween.set_trans(Tween.TRANS_SINE)
	jeep_tween.set_ease(Tween.EASE_OUT)
	
	jeep_tween.tween_property(jeep, 'global_position', Vector2(500, 80), 4.0)
	
	await jeep_tween.finished
	
	await get_tree().create_timer(1.0).timeout
	
	player.global_position = player_exit.global_position
	player.show()
	
	var player_tween = create_tween()
	
	player_tween.set_trans(Tween.TRANS_SINE)
	player_tween.set_ease(Tween.EASE_OUT)
	
	player_tween.tween_property(player, 'global_position', player_landing.global_position, 1.0)
	
	await player_tween.finished
	
	
	
	
