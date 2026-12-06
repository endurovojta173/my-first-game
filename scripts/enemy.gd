extends CharacterBody2D

signal defeated(at: Vector2)

@export var speed: float = 105.0
@export var maximum_hp: int = 1
@export var contact_damage: int = 20

var target: Node2D
var hp: int
var _is_defeated: bool = false


func _ready() -> void:
	hp = maximum_hp


func _physics_process(_delta: float) -> void:
	if _is_defeated or not is_instance_valid(target):
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var direction := (target.global_position - global_position).normalized()
	velocity = direction * speed
	if not is_zero_approx(direction.x):
		$Visual.flip_h = direction.x < 0.0
	move_and_slide()

	for collision_index in get_slide_collision_count():
		var collider := get_slide_collision(collision_index).get_collider()
		if collider.is_in_group("players") and collider.has_method("take_damage"):
			collider.take_damage(contact_damage)


func take_damage(amount: int) -> void:
	if _is_defeated:
		return

	hp -= amount
	if hp <= 0:
		_is_defeated = true
		defeated.emit(global_position)
		queue_free()
