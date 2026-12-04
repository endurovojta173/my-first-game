extends Node2D

const ENEMY_SCENE: PackedScene = preload("res://scenes/enemy.tscn")
const SPAWN_INTERVAL: float = 1.5
const SPAWN_MARGIN: float = 64.0

@onready var player: CharacterBody2D = $Player


func _ready() -> void:
	randomize()
	var spawn_timer := Timer.new()
	spawn_timer.wait_time = SPAWN_INTERVAL
	spawn_timer.timeout.connect(spawn_enemy)
	add_child(spawn_timer)
	spawn_timer.start()


func spawn_enemy() -> void:
	var enemy := ENEMY_SCENE.instantiate() as CharacterBody2D
	enemy.target = player
	enemy.global_position = _random_offscreen_position()
	add_child(enemy)


func _random_offscreen_position() -> Vector2:
	var camera := get_viewport().get_camera_2d()
	var spawn_center := camera.global_position if is_instance_valid(camera) else player.global_position
	var visible_size := get_viewport_rect().size
	if is_instance_valid(camera):
		visible_size /= camera.zoom

	var half_size := visible_size * 0.5
	var visible_rect := Rect2(spawn_center - half_size, visible_size)
	var side := randi() % 4
	var position := spawn_center

	match side:
		0: # Nahoře
			position.x = randf_range(visible_rect.position.x, visible_rect.end.x)
			position.y = visible_rect.position.y - SPAWN_MARGIN
		1: # Vpravo
			position.x = visible_rect.end.x + SPAWN_MARGIN
			position.y = randf_range(visible_rect.position.y, visible_rect.end.y)
		2: # Dole
			position.x = randf_range(visible_rect.position.x, visible_rect.end.x)
			position.y = visible_rect.end.y + SPAWN_MARGIN
		_: # Vlevo
			position.x = visible_rect.position.x - SPAWN_MARGIN
			position.y = randf_range(visible_rect.position.y, visible_rect.end.y)

	return position


func _draw() -> void:
	var grid_size := 64
	var center := Vector2i.ZERO
	if is_instance_valid(player):
		center = Vector2i(player.position) / grid_size

	# Dostatečná rezerva pro různé velikosti okna bez omezení pohybu hráče.
	for x in range(center.x - 35, center.x + 36):
		var column := float(x * grid_size)
		draw_line(Vector2(column, -2240.0), Vector2(column, 2240.0), Color("151c2a"))
	for y in range(center.y - 35, center.y + 36):
		var row := float(y * grid_size)
		draw_line(Vector2(-2240.0, row), Vector2(2240.0, row), Color("151c2a"))


func _process(_delta: float) -> void:
	queue_redraw()
