extends State
class_name PlayerDigOut

var player: PlayerMovement

# Animation names
const SPRITE_DIG_OUT: String = "dig_out"

# Transition states
@onready var state_idle: PlayerIdle = %Idle

func _ready() -> void:
	player = owner

func enter() -> void:
	player.freeze()
	player.global_position = player.dig_target_position
	player.sprite_2d.play(SPRITE_DIG_OUT)

func exit() -> void:
	player.hitbox_component.is_invincible = false
	player.velocity.y = 0
	player.apply_gravity = true
	player.unfreeze()

func physics_update(_delta: float) -> void:
	if not player.sprite_2d.is_playing():
		transitioned.emit(self, state_idle)
		return
