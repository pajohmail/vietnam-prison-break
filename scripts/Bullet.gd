extends Area2D

const SPEED := 420.0

var direction := Vector2.RIGHT


func _ready() -> void:
	add_to_group("bullet")
	body_entered.connect(_on_body_entered)
	$LifeTimer.timeout.connect(queue_free)
	$LifeTimer.start()


func _process(delta: float) -> void:
	position += direction * SPEED * delta


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		body.take_damage(1)
	# Destroy bullet on any physics body (enemy or wall)
	queue_free()
