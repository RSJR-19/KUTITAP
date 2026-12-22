extends Node2D
@onready var jeep = $Jeepney
@onready var jeepSprite = $Jeepney/AnimatedSprite2D
@onready var player = $Player
@onready var playerSprite = $Player/AnimatedSprite2D
@onready var player_exit = $playerExit
@onready var player_landing = $PlayerLanding
@onready var objective_label = $UI/ObjectiveLabel
@onready var jeepney_stop = $JeepneyStop
@onready var jeepney_camera: Camera2D =  $Jeepney/JeepneyCamera
@onready var player_camera: Camera2D = $Player/PlayerCam

func _ready() -> void:
	jeepney_camera.make_current()
	jeepSprite.play('default')
	player.hide()
	objective_label.hide()
	
	await arrival_sequence()
	
func arrival_sequence() -> void:
	var jeep_tween = create_tween()
	
	jeep_tween.set_trans(Tween.TRANS_SINE)
	jeep_tween.set_ease(Tween.EASE_OUT)
	
	jeep_tween.tween_property(jeep, 'global_position', Vector2(500, 80), 3.0)
	
	await jeep_tween.finished
	jeepSprite.pause()
	
	await get_tree().create_timer(1.0).timeout
	
	player.global_position = player_exit.global_position
	player.show()
	player_camera.make_current()
	await get_tree().create_timer(1.2).timeout
	
	playerSprite.play("Front_walk")
	var player_tween = create_tween()
	
	player_tween.set_trans(Tween.TRANS_SINE)
	player_tween.set_ease(Tween.EASE_OUT)
	
	player_tween.tween_property(player, 'global_position', player_landing.global_position, 1.0)
	
	await player_tween.finished
	playerSprite.pause()
	
	
	
	
