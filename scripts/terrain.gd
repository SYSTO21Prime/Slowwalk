@tool
extends StaticBody2D

@export var terrainsize: Vector2 = Vector2(160,40):
	set(value):
		terrainsize = value
		if is_node_ready():
			update_terrain()


func _ready() -> void:
	$CollisionShape2D.shape = $CollisionShape2D.shape.duplicate()
	update_terrain()

func update_terrain()-> void:
	$TextureRect.size = terrainsize
	$TextureRect.position = -terrainsize/2
	$CollisionShape2D.shape.size = terrainsize
