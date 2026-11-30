extends State
class_name EnemyDeath

var enemy: BaseEnemy

@export var sfx_enemy_death: AudioStreamPlayer2D

@export_category("State Configuration")
## Name of Animation to be played from Animated Sprite 2D (String)
@export var animation_name: String = "death"

@export_category("Physics")
## Reibem
@export var friction: float = 800.0

func _ready() -> void:
	enemy = owner

func enter() -> void:
	enemy.sprite.play(animation_name)
	
	# Disable flying if flying enemy
	if enemy.movement_type == BaseEnemy.MovementType.FLYING:
		enemy.movement_type = BaseEnemy.MovementType.GROUND
		enemy.apply_gravity = true
	
	# sound
	if sfx_enemy_death:
		sfx_enemy_death.play()

func physics_update(delta: float) -> void:
	enemy.velocity.x = move_toward(enemy.velocity.x, 0, friction * delta)
	
	if not enemy.sprite.is_playing():
		enemy.queue_free()
