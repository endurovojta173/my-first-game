extends Node2D

const PROJECTILE_SCENE: PackedScene = preload("res://scenes/projectile.tscn")

@export var fire_interval: float = 1.0

@onready var player: CharacterBody2D = get_parent()
@onready var attack_timer: Timer = $AttackTimer


func _ready() -> void:
	attack_timer.wait_time = fire_interval
	attack_timer.timeout.connect(fire)


func fire() -> void:
	var closest_enemy: Node2D
	var closest_distance_squared := INF

	for node in get_tree().get_nodes_in_group("enemies"):
		if not node is Node2D or node.is_queued_for_deletion():
			continue

		var enemy := node as Node2D
		var distance_squared := player.global_position.distance_squared_to(enemy.global_position)
		if distance_squared < closest_distance_squared:
			closest_enemy = enemy
			closest_distance_squared = distance_squared

	if closest_enemy == null:
		return

	var projectile := PROJECTILE_SCENE.instantiate() as Area2D
	projectile.global_position = player.global_position
	projectile.direction = player.global_position.direction_to(closest_enemy.global_position)
	get_tree().current_scene.add_child(projectile)
