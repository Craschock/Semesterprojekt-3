extends State
class_name PlayerDigIn

var player: PlayerMovement

# Sprite Animations
const SPRITE_DIG_IN: String = "dig_in"

# State Transition
@onready var state_dig_move: State = %Dig_Move

func _ready() -> void:
	player = owner

func enter() -> void:
	player.freeze()
	player.hitbox_component.is_invincible = true
	player.sprite_2d.play(SPRITE_DIG_IN)

func exit() -> void:
	player.unfreeze()

func physics_update(_delta: float) -> void:
	if not player.sprite_2d.is_playing():
		player.global_position = player.dig_target_position + Vector2(0, 20)
		transitioned.emit(self, state_dig_move)
		return
