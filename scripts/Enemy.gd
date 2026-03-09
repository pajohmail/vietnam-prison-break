extends CharacterBody2D

const SPEED := 65.0

var health := 2
var _player: Node2D = null


func _ready() -> void:
	add_to_group("enemy")
	_player = get_tree().get_first_node_in_group("player")


func _physics_process(_delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player")
		return

	var diff := _player.global_position - global_position
	if diff.length_squared() > 1.0:
		velocity = diff.normalized() * SPEED
	else:
		velocity = Vector2.ZERO
	move_and_slide()


func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		_die()
	else:
		# Brief flash to show hit
		modulate = Color(2.0, 0.3, 0.3)
		await get_tree().create_timer(0.1).timeout
		if is_inside_tree():
			modulate = Color.WHITE


func _die() -> void:
	queue_free()
