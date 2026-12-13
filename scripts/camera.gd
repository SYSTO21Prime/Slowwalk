extends Camera2D
@export var player: CharacterBody2D
@export var boundary_margin: float = 23.5
@export var level_end: float = 8960.0
@export var hud: CanvasLayer
@export var max_shake: float = 12.0

var finish_tile: Vector2i = Vector2i(244,8)

@onready var ground_tiles = $"../Level/GroundTiles"

func _ready()->void:
	var tile_position = ground_tiles.map_to_local(finish_tile)
	var tile_width = ground_tiles.tile_set.tile_size.x
	level_end = ground_tiles.to_global(tile_position + Vector2(tile_width/2.0,0)).x

func get_half_width() -> float:
	return get_viewport_rect().size.x/zoom.x/2

func handle_shake()-> void:
	if hud:
		if hud.intensity < 5:
			offset = Vector2.ZERO
		else:
			var shake_strength = lerpf(0.0,max_shake,(hud.intensity - 5.0)/6.0)
			offset = Vector2(randf_range(-shake_strength,shake_strength),randf_range(-shake_strength,shake_strength))
			var remaining_space = level_end - global_position.x - get_half_width()
			offset.x = minf(offset.x,remaining_space)

func camera_follow() -> void:
	var max_cam = level_end - get_half_width()
	var Gpose = maxf(global_position.x,player.global_position.x)
	global_position.x = minf(Gpose,max_cam)

func handle_boundary() -> void:
	var left_bound = global_position.x - get_half_width()
	var min_player_x = left_bound + boundary_margin
	var max_player_x = level_end - boundary_margin
	var finish_position = ground_tiles.to_global(ground_tiles.map_to_local(finish_tile)).x
	max_player_x = maxf(max_player_x,finish_position)
	player.global_position.x = clampf(player.global_position.x,min_player_x,max_player_x)

func _physics_process(_delta: float) -> void:
	if player:
		camera_follow()
		handle_boundary()
		handle_shake()
