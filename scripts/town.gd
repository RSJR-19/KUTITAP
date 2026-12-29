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
@onready var jeepney_out = $JeepneyOut
@onready var joystick = $UI/Joystick
@onready var isPlaying = false

@onready var objectiveDialogBox = $UI/ObjectiveBox
@onready var objectiveDialogLabel = $UI/ObjectiveBox/TextureRect/VBoxContainer/ObjectiveLabel

@onready var speechDialogBox = $UI/DialogBox
@onready var speechDialogLabel = $UI/DialogBox/TextureRect/VBoxContainer/DialogLabel
@onready var interactBtn = $UI/InteractBtn
@onready var nextDialogBtn = $UI/DialogBox/nextDialogBtn

@onready var normal_cam = 4

@onready var isGoingHome = true
@onready var goingRoadCheck = false

@onready var movementStop = false

@onready var dialogArray = []
@onready var dialogCounter = 0

@onready var currDay = 1

@onready var currArea = ""

@onready var neighborFCam: Camera2D = $world/Houses/neighbourF/neighborFCamera

signal dialogue_finished

func zoomCamera(camera: Camera2D, new_value:float, speed:float = 1.0) -> void:
	var camera_tween = create_tween()
	camera_tween.tween_property(camera, 'zoom', Vector2(new_value, new_value), speed).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func show_joystick() -> void:
	joystick.show()
	
func hide_joystick() -> void:
	Input.action_release("left")
	Input.action_release("right")
	Input.action_release("up")
	Input.action_release("down")

	player.velocity = Vector2.ZERO
	joystick.hide()
	
func show_objective(objective: String) -> void:
	objectiveDialogBox.show()
	objectiveDialogLabel.text = objective
	objectiveDialogLabel.visible_ratio = 0.0
	var text_tween = create_tween()
	text_tween.tween_property(objectiveDialogLabel, 'visible_ratio', 1.0, objective.length() * 0.03)
	
func show_speech(speech: String) -> void:
	speechDialogBox.show()
	speechDialogLabel.text = speech
	speechDialogLabel.visible_ratio = 0.0
	var text_tween = create_tween()
	text_tween.tween_property(speechDialogLabel, 'visible_ratio', 1.0,speech.length() * 0.03)
	
func _process(_delta: float) -> void:
	if not movementStop:
		var dir = Input.get_vector('left', 'right', 'up', 'down')
		player.velocity = dir * 150
		player.move_and_slide()
		
		if dir != Vector2.ZERO:
			if abs(dir.x) > abs(dir.y):
				if (dir.x > 0):
					playerSprite.play("Right_Side_walk")
				else:
					playerSprite.play("Left_Side_walk")
			else:
				if (dir.y > 0):
					playerSprite.play("Front_walk")
				else:
					playerSprite.play("Back_walk")
		else:
			if isPlaying:
				playerSprite.pause()

func _ready() -> void:
	hide_joystick()
	jeepney_camera.make_current()
	jeepSprite.play('default')
	player.hide()

	objectiveDialogBox.hide()
	speechDialogBox.hide()
	interactBtn.hide()

	await arrival_sequence()
	
	
func arrival_sequence() -> void:
	zoomCamera(jeepney_camera,5.0, 3.5)
	var jeep_tween = create_tween()
	
	jeep_tween.set_trans(Tween.TRANS_SINE)
	jeep_tween.set_ease(Tween.EASE_OUT)
	
	jeep_tween.tween_property(jeep, 'global_position', jeepney_stop.global_position, 2.5)
	
	await jeep_tween.finished
	jeepSprite.pause()
	
	await get_tree().create_timer(1.0).timeout
	
	player.global_position = player_exit.global_position
	player.show()
	player_camera.make_current()
	await get_tree().create_timer(1.2).timeout
	
	playerSprite.play("Front_walk")
	zoomCamera(player_camera, normal_cam)
	var player_tween = create_tween()
	
	player_tween.set_trans(Tween.TRANS_SINE)
	player_tween.set_ease(Tween.EASE_OUT)
	
	player_tween.tween_property(player, 'global_position', player_landing.global_position, 1.0)
	
	await player_tween.finished
	playerSprite.pause()
	jeepSprite.play()
	isPlaying = true
	goingRoadCheck = true
	show_joystick()
	
	show_objective('OBJECTIVE:\nGo Home')
	
	
	var jeepney_out_tween = create_tween()
	
	jeepney_out_tween.tween_property(jeep, 'global_position', jeepney_out.global_position, 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	await jeepney_out_tween.finished
	
func _on_gate_area_body_entered(body: Node2D) -> void:
	if goingRoadCheck:
		hide_joystick()
		objectiveDialogBox.hide()
		movementStop = true
		playerSprite.stop()
		dialogArray = ['Mom would be angry']
		checkDialog()
		await dialogue_finished
		speechDialogBox.hide()
		playerSprite.play("Front_walk")
		var go_back_tween = create_tween()
		var player_x = player.global_position[0]
		var player_y = player.global_position[1]
		go_back_tween.tween_property(player, "global_position", Vector2(player_x, player_y + 50), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await go_back_tween.finished
		playerSprite.stop()
		joystick.show()
		movementStop = false
		
func _on_next_dialog_btn_pressed() -> void:
	checkDialog()


func checkDialog():
	objectiveDialogBox.hide()
	interactBtn.hide()
	hide_joystick()
	if dialogCounter < len(dialogArray):
		show_speech(dialogArray[dialogCounter])
		dialogCounter += 1
	
	else:
		dialogCounter = 0
		dialogArray = []
		dialogue_finished.emit()
		speechDialogBox.hide()
		if objectiveDialogLabel.text:
			objectiveDialogBox.show()
		interactBtn.show()
		show_joystick()
		return 
	
func _on_neighbour_f_area_body_entered(body: Node2D) -> void:
	interactBtn.show()
	await dialogue_finished
	player_camera.make_current()

func _on_neighbour_f_area_body_exited(body: Node2D) -> void:
	interactBtn.hide()
	

func _on_interact_btn_pressed() -> void:
	if currDay == 1:
		match currArea:
			_:
				dialogArray = ['This is not your house']
				checkDialog()
			
			
		
		
	
func _on_neighbor_d_area_body_entered(body: Node2D) -> void:
	interactBtn.show()
	await dialogue_finished
	player_camera.make_current()



func _on_neighbor_d_area_body_exited(body: Node2D) -> void:
	interactBtn.hide()


func _on_neighbor_e_area_body_entered(body: Node2D) -> void:
	interactBtn.show()
	await dialogue_finished
	player_camera.make_current()


func _on_neighbor_e_area_body_exited(body: Node2D) -> void:
	interactBtn.hide()


func _on_neighbor_c_area_body_entered(body: Node2D) -> void:
	interactBtn.show()
	await dialogue_finished
	player_camera.make_current()
	
func _on_neighbor_c_area_body_exited(body: Node2D) -> void:
	interactBtn.hide()
