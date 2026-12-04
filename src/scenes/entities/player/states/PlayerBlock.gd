extends State
class_name PlayerBlock

var player: PlayerMovement

# Animation names
const SPRITE_BLOCK: String = "block"

# Transition States
@onready var state_idle: PlayerIdle = %Idle

@export_category("Sound")
## Sound to hear the player "blocking" (NOT DEFLECTING)
@export var sfx_player_block: AudioStreamPlayer2D

@export_category("block settings")
## How long the parry is
@export var parry_window: float = 0.67
## Little window where the parry still counts after it ends
@export var grace_period: float = 0.1

var timer: float = 0.0

func _ready() -> void:
	player = owner
	if not player.is_node_ready():
		await player.ready
	player.hitbox_component.parry_triggered.connect(_on_parry_success)

func enter() -> void:
	_toggle_parry(true)
	
	# Play animations
	player.sprite_2d.play(SPRITE_BLOCK)
	
	timer = parry_window

func exit() -> void:
	_toggle_parry(false)

func physics_update(delta: float) -> void:
	timer -= delta
	
	if timer <= 0.0 or not Input.is_action_pressed("block"):
		transitioned.emit(self, state_idle)
		return

func _toggle_parry(value: bool) -> void:
	if value:
		player.freeze()
		player.hitbox_component.is_parrying = true
		#TODO: add effect?
	else:
		player.unfreeze()
		get_tree().create_timer(grace_period).timeout.connect(func():
			player.hitbox_component.is_parrying = false
		)

func _on_parry_success(_attack: AttackComponent) -> void:
	# Refund block cooldown when the parry was successfull.
	player.block_cooldown_timer = 0.0
	
	player.squash_stretch_component.play_pop()
