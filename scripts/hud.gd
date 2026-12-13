extends CanvasLayer
@export var player: CharacterBody2D
var elapsed_time: float = 0.0
var narrator_wait_time: float = 5.0
var intensity: float = 0.0
var stationary_time: float = 0.0
@export var normal_portrait: Texture2D
@export var irritated_portrait: Texture2D

var narrator_push: bool = false
var game_finished: bool = false
var finish_tile: Vector2i = Vector2i(244,8)
var finish_position: float = 0.0
var starting_position: float = 0.0
var expected_time: float = 0.0
var score: int = 0

@onready var ground_tiles = $"../Level/GroundTiles"


func _ready()->void:
	if player:
		starting_position = player.global_position.x
		create_finish_line()
		expected_time = absf(finish_position - starting_position) / player.walking_speed


func handle_patience(delta:float)->void:
	if player.is_on_floor() and player.velocity.x == 0 and not player.is_dashing:
		stationary_time += delta
	else:
		stationary_time = 0
		

func update_battery()->void:
	var battery_percentage = (player.current_bat / player.max_bat) * 100.0
	$Interface/Dashboard/DashboardLayout/BatterySection/BatteryLayout/BatteryValue.text = str(int(battery_percentage)) + "%"
	$Interface/Dashboard/DashboardLayout/BatterySection/BatteryLayout/BatteryProgress.value = battery_percentage


func update_timer()->void:
	var total_sec = int(elapsed_time)
	var minutes = floori(total_sec/60.0)
	var sec = total_sec % 60
	$Interface/Dashboard/DashboardLayout/TimeSection/TimeLayout/TimerValue.text = "%02d:%02d" % [minutes,sec]


func update_narrator()->void:
	var subtitle = $"Interface/Dashboard/DashboardLayout/SubtitileSection/Subtitle Layout/SubtitleText"
	var portrait = $Interface/Dashboard/DashboardLayout/NarratorSection/NarratorPortrait
	
	if not player.is_dashing:
		narrator_push = false
	
	if narrator_push and player.is_dashing:
		portrait.texture = irritated_portrait
		subtitle.text = "FINE! I'LL MOVE YOU MYSELF!"
	elif player.is_dashing:
		portrait.texture = irritated_portrait
		subtitle.text = "I SAID TAKE IT SLOW!"
	elif stationary_time >= narrator_wait_time/2:
		portrait.texture = irritated_portrait
		subtitle.text = "WHAT ARE YOU WAITING FOR?"
	elif player.current_bat >= 75:
		portrait.texture = irritated_portrait
		subtitle.text = "SLOW DOWN, YOU IDIOT!"
	else:
		portrait.texture = normal_portrait
		subtitle.text = "TAKE IT SLOW, WILL YOU?"


func handle_punishment()->void:
	if stationary_time >= narrator_wait_time and not player.is_dashing:
		narrator_push = true
		player.force_push()
		stationary_time = 0


func update_wait_timer()->void:
	if elapsed_time >= 80:
		narrator_wait_time = 1.5
	elif elapsed_time >= 70:
		narrator_wait_time = 2.0
	elif elapsed_time >= 65:
		narrator_wait_time = 2.5
	elif elapsed_time >= 50:
		narrator_wait_time = 3.0
	elif elapsed_time >= 30:
		narrator_wait_time = 4.0
	else:
		narrator_wait_time = 5.0
	
	var blocks = $Interface/Dashboard/DashboardLayout/TimeSection/TimeLayout/WaitBlocks.get_children()
	for i in range(blocks.size()):
		blocks[i].value = clampf(narrator_wait_time - i,0.0,1.0)
		if stationary_time >= i + blocks[i].value:
			blocks[i].tint_progress = Color('#FF4545')
		else:
			blocks[i].tint_progress = Color.WHITE


func update_intensity()->void:
	if elapsed_time >= 80:
		intensity = 11.0
	else:
		intensity = (elapsed_time/75.0) *10.0
	$Interface/Dashboard/DashboardLayout/DialSection/DialLayout/DialFace/DialValue.text = str(roundi(intensity))
	$Interface/Dashboard/DashboardLayout/DialSection/DialLayout/DialFace/DialNeedle.rotation_degrees = lerpf(-135.0,135.0,intensity/10.0)


func create_finish_line()->void:
	var tile_position = ground_tiles.map_to_local(finish_tile)
	var tile_height = ground_tiles.tile_set.tile_size.y
	var ground_position = tile_position - Vector2(0,tile_height/2.0)
	finish_position = ground_tiles.to_global(ground_position).x
	
	var finish_line = Line2D.new()
	finish_line.width = 4.0
	finish_line.default_color = Color.WHITE
	finish_line.z_index = 2
	finish_line.add_point(ground_position)
	finish_line.add_point(ground_position - Vector2(0,100))
	ground_tiles.add_child(finish_line)
	
	var finish_label = Label.new()
	finish_label.text = "FINISH"
	finish_label.position = ground_position - Vector2(30,125)
	finish_label.z_index = 2
	ground_tiles.add_child(finish_label)


func calculate_score()->void:
	var target_time = expected_time * 0.75
	score = clampi(roundi((target_time / maxf(elapsed_time,0.01)) * 100.0),0,100)


func show_results()->void:
	var result: String
	var minutes = floori(elapsed_time/60.0)
	var sec = int(elapsed_time) % 60
	
	if score >= 80:
		result = "YOU ARE EXCELLENT!"
	elif score >= 50:
		result = "YOU ARE AVERAGE!"
	else:
		result = "YOU ARE TERRIBLE!"
	
	var popup = AcceptDialog.new()
	popup.title = "MISSION COMPLETE"
	popup.dialog_text = "TIME TAKEN: %02d:%02d\n\nYOU SCORED: %d/100\n\n%s" % [minutes,sec,score,result]
	popup.ok_button_text = "PLAY AGAIN"
	popup.process_mode = Node.PROCESS_MODE_ALWAYS
	popup.confirmed.connect(restart_game)
	popup.close_requested.connect(restart_game)
	add_child(popup)
	popup.popup_centered(Vector2i(420,200))


func restart_game()->void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func check_finish()->void:
	if player.global_position.x >= finish_position and not game_finished:
		game_finished = true
		calculate_score()
		$"Interface/Dashboard/DashboardLayout/SubtitileSection/Subtitle Layout/SubtitleText".text = "MISSION COMPLETE!"
		$Interface/Dashboard/DashboardLayout/NarratorSection/NarratorPortrait.texture = normal_portrait
		show_results()
		get_tree().paused = true
	
	
func _process(delta: float)->void:
	if player and not game_finished:
		elapsed_time += delta
		update_battery()
		update_timer()
		handle_patience(delta)
		update_wait_timer()
		handle_punishment()
		update_narrator()
		update_intensity()
		check_finish()
