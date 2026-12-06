extends Node2D

const PROJECTILE_SCENE: PackedScene = preload("res://scenes/projectile.tscn")

@export var fire_interval: float = 1.0
@export var damage: int = 1

@onready var player: CharacterBody2D = get_parent()
@onready var attack_timer: Timer = $AttackTimer


func _ready() -> void:
	attack_timer.wait_time = fire_interval
	attack_timer.one_shot = true


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack"):
		fire()


func upgrade_fire_rate() -> void:
	fire_interval *= 0.8
	attack_timer.wait_time = fire_interval


func fire() -> void:
	if get_tree().paused or player.hp <= 0 or not attack_timer.is_stopped():
		return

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

	attack_timer.start()
	var projectile := PROJECTILE_SCENE.instantiate() as Area2D
	projectile.global_position = player.global_position
	projectile.direction = player.global_position.direction_to(closest_enemy.global_position)
	projectile.damage = roundi(damage * player.damage_multiplier)
	get_tree().current_scene.add_child(projectile)
