extends CharacterBody2D

const SPEED := 150.0
const SHOOT_COOLDOWN := 0.18

const BulletScene := preload("res://scenes/Bullet.tscn")

@onready var gun_pivot: Node2D     = $GunPivot
@onready var bullet_spawn: Marker2D = $GunPivot/BulletSpawn

var _shoot_timer := 0.0


func _ready() -> void:
	add_to_group("player")


func _physics_process(delta: float) -> void:
	_move()
	_aim()
	_shoot_tick(delta)


func _move() -> void:
	var dir := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W): dir.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S): dir.y += 1.0
	if Input.is_physical_key_pressed(KEY_A): dir.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D): dir.x += 1.0
	velocity = dir.normalized() * SPEED
	move_and_slide()


func _aim() -> void:
	gun_pivot.look_at(get_global_mouse_position())


func _shoot_tick(delta: float) -> void:
	_shoot_timer -= delta
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and _shoot_timer <= 0.0:
		_fire()
		_shoot_timer = SHOOT_COOLDOWN


func _fire() -> void:
	var bullet: Area2D = BulletScene.instantiate()
	bullet.direction = (get_global_mouse_position() - global_position).normalized()
	get_parent().add_child(bullet)
	bullet.global_position = bullet_spawn.global_position
