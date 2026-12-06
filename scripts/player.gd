extends CharacterBody2D

signal health_changed(current_hp: int, maximum_hp: int)
signal experience_changed(current_xp: int, required_xp: int)
signal level_changed(new_level: int)
signal level_up_requested
signal died

@export var speed: float = 250.0
@export var maximum_hp: int = 100
@export var invulnerability_duration: float = 0.8

var hp: int
var level: int = 1
var experience: int = 0
var experience_to_next_level: int = 5
var damage_multiplier: float = 1.0

var _invulnerability_remaining: float = 0.0


func _ready() -> void:
	hp = maximum_hp
	health_changed.emit(hp, maximum_hp)
	experience_changed.emit(experience, experience_to_next_level)
	level_changed.emit(level)


func _physics_process(delta: float) -> void:
	_invulnerability_remaining = maxf(0.0, _invulnerability_remaining - delta)
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	if not is_zero_approx(velocity.x):
		$Visual.flip_h = velocity.x < 0.0
	move_and_slide()


func take_damage(amount: int) -> void:
	if hp <= 0 or _invulnerability_remaining > 0.0:
		return

	hp = maxi(0, hp - amount)
	_invulnerability_remaining = invulnerability_duration
	health_changed.emit(hp, maximum_hp)
	if hp == 0:
		died.emit()


func collect_experience(amount: int) -> void:
	if hp <= 0 or amount <= 0 or get_tree().paused:
		return

	experience += amount
	experience_changed.emit(experience, experience_to_next_level)
	if experience >= experience_to_next_level:
		advance_level()


func advance_level() -> void:
	if hp <= 0:
		return

	experience -= experience_to_next_level
	level += 1
	experience_to_next_level += 3
	level_changed.emit(level)
	experience_changed.emit(experience, experience_to_next_level)
	level_up_requested.emit()


func upgrade_speed() -> void:
	speed *= 1.2


func upgrade_damage() -> void:
	damage_multiplier += 1.0
