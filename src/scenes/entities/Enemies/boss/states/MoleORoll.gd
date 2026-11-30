extends State
class_name MoleORoll

var boss: boss_mole

@export_category("Roll Settings")
@export var roll_speed: float = 250.0
@export var roll_duration: float = 6.0
@export var attack_component: AttackComponent

var timer: float = 0.0
var roll_direction: int = 1

func _ready() -> void:
	boss = owner as boss_mole

func enter() -> void:
	boss.get_node("HitboxComponent").is_invincible = true
	boss.get_node("AnimatedSprite2D").play("O_attack_roll")
	timer = roll_duration

	var target = PlayerManager.player
	if target:
		roll_direction = sign(boss.global_position.direction_to(target.global_position).x)
		if roll_direction == 0:
			roll_direction = 1
		boss.update_facing(roll_direction)

	if attack_component:
		attack_component.set_active(true)

func exit() -> void:
	if attack_component:
		attack_component.set_active(false)

func physics_update(delta: float) -> void:
	timer -= delta
	boss.velocity.x = roll_direction * roll_speed
	
	if timer <= 0.0:
		transitioned.emit(self, "moleorollbrake")
