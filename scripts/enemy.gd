extends CharacterBody2D

@export var speed: float = 105.0

var target: Node2D


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(target):
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var direction := (target.global_position - global_position).normalized()
	velocity = direction * speed
	move_and_slide()
