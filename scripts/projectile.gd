extends Area2D

@export var speed: float = 520.0
@export var lifetime: float = 3.0

var direction := Vector2.RIGHT
var damage: int = 1


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	$Visual.rotation = direction.angle() + PI * 0.5


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("enemies"):
		return

	if body.has_method("take_damage"):
		body.take_damage(damage)
	queue_free()
