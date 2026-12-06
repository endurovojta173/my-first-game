extends Node2D

const ENEMY_SCENE: PackedScene = preload("res://scenes/enemy.tscn")
const FAST_ENEMY_SCENE: PackedScene = preload("res://scenes/fast_enemy.tscn")
const BOSS_ENEMY_SCENE: PackedScene = preload("res://scenes/boss_enemy.tscn")
const EXPERIENCE_GEM_SCENE: PackedScene = preload("res://scenes/experience_gem.tscn")
const SPAWN_INTERVAL: float = 1.5
const MIN_SPAWN_INTERVAL: float = 0.35
const FAST_ENEMY_TIME: float = 60.0
const BOSS_TIME: float = 120.0
const BOSS_INTERVAL: float = 45.0
const FAST_ENEMY_CHANCE: float = 0.35
const SPAWN_MARGIN: float = 64.0
const BACKGROUND_TILE_SIZE: int = 64
const FLOOR_TEXTURE: Texture2D = preload("res://assets/tiny_dungeon/floor.png")
const FLOOR_DETAILS: Array[Texture2D] = [
	preload("res://assets/tiny_dungeon/floor_detail_a.png"),
	preload("res://assets/tiny_dungeon/floor_detail_b.png"),
]
const UPGRADES: Array[Dictionary] = [
	{
		"id": "speed",
		"title": "RYCHLOST",
		"description": "Pohyb hráče bude o 20 % rychlejší.",
	},
	{
		"id": "fire_rate",
		"title": "KADENCE",
		"description": "Zbraň bude střílet o 20 % častěji.",
	},
	{
		"id": "damage",
		"title": "DAMAGE",
		"description": "Projektily budou mít o 1 více damage.",
	},
]

@onready var player: CharacterBody2D = $Player
@onready var hud: CanvasLayer = $HUD
@onready var spawn_timer: Timer = $EnemyTimer

var elapsed_time: float = 0.0
var next_boss_time: float = BOSS_TIME


func _ready() -> void:
	randomize()
	hud.bind_player(player)
	hud.upgrade_selected.connect(_apply_upgrade)
	hud.restart_requested.connect(_restart_game)
	player.level_up_requested.connect(_show_level_up)
	player.died.connect(_show_game_over)
	spawn_timer.timeout.connect(spawn_enemy)
	hud.update_time(elapsed_time)
	spawn_timer.start()


func spawn_enemy() -> void:
	var enemy_scene := ENEMY_SCENE
	if elapsed_time >= FAST_ENEMY_TIME and randf() < FAST_ENEMY_CHANCE:
		enemy_scene = FAST_ENEMY_SCENE
	_spawn_enemy_scene(enemy_scene)


func _spawn_enemy_scene(enemy_scene: PackedScene) -> void:
	var enemy := enemy_scene.instantiate() as CharacterBody2D
	enemy.target = player
	enemy.global_position = _random_offscreen_position()
	enemy.defeated.connect(_drop_experience)
	add_child(enemy)


func _drop_experience(at: Vector2) -> void:
	# Zásah může nastat během fyzikální kolize; nové těleso přidáme bezpečně později.
	call_deferred("_create_experience_gem", at)


func _create_experience_gem(at: Vector2) -> void:
	var gem := EXPERIENCE_GEM_SCENE.instantiate() as Area2D
	gem.global_position = at
	add_child(gem)


func _show_level_up() -> void:
	get_tree().paused = true
	var options := UPGRADES.duplicate()
	options.shuffle()
	hud.show_upgrade_options(options)


func _apply_upgrade(upgrade_id: String) -> void:
	hud.hide_upgrade_options()
	match upgrade_id:
		"speed":
			player.upgrade_speed()
		"fire_rate":
			player.get_node("AutoWeapon").upgrade_fire_rate()
		"damage":
			player.upgrade_damage()
	get_tree().paused = false

	# V případě velkého množství XP nabídneme případný další level.
	if player.experience >= player.experience_to_next_level:
		player.advance_level()


func _show_game_over() -> void:
	get_tree().paused = true
	hud.show_game_over()


func _restart_game() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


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
	var camera := get_viewport().get_camera_2d()
	var visible_size := get_viewport_rect().size
	var center := player.position
	if is_instance_valid(camera):
		center = camera.global_position
		visible_size /= camera.zoom

	var view_rect := Rect2(center - visible_size * 0.5, visible_size)
	var first_cell := Vector2i(
		floori(view_rect.position.x / BACKGROUND_TILE_SIZE) - 1,
		floori(view_rect.position.y / BACKGROUND_TILE_SIZE) - 1
	)
	var last_cell := Vector2i(
		ceili(view_rect.end.x / BACKGROUND_TILE_SIZE),
		ceili(view_rect.end.y / BACKGROUND_TILE_SIZE)
	)

	for x in range(first_cell.x, last_cell.x + 1):
		for y in range(first_cell.y, last_cell.y + 1):
			var cell := Vector2i(x, y)
			var world_position := Vector2(cell * BACKGROUND_TILE_SIZE)
			var rect := Rect2(world_position, Vector2(BACKGROUND_TILE_SIZE, BACKGROUND_TILE_SIZE))
			draw_texture_rect(FLOOR_TEXTURE, rect, false, Color(0.5, 0.6, 0.75))

			# Stejná dlaždice má při každém vykreslení stejnou, deterministickou variantu.
			if hash(cell) % 9 == 0:
				var detail_index := int(hash(cell + Vector2i(17, 31)) % FLOOR_DETAILS.size())
				draw_texture_rect(FLOOR_DETAILS[detail_index], rect, false, Color(0.8, 0.85, 0.9, 0.65))


func _process(delta: float) -> void:
	elapsed_time += delta
	hud.update_time(elapsed_time)
	_update_difficulty()
	queue_redraw()


func _update_difficulty() -> void:
	var wave := floori(elapsed_time / 10.0)
	var interval := maxf(MIN_SPAWN_INTERVAL, SPAWN_INTERVAL * pow(0.98, wave))
	if not is_equal_approx(spawn_timer.wait_time, interval):
		spawn_timer.wait_time = interval

	while elapsed_time >= next_boss_time:
		_spawn_enemy_scene(BOSS_ENEMY_SCENE)
		next_boss_time += BOSS_INTERVAL
