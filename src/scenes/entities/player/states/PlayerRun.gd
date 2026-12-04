extends State
class_name PlayerRun

var player: PlayerMovement

# Animation names
const SPRITE_RUN_CLAW: String = "run_claw"
const SPRITE_RUN: String = "run"

# Transition States
@onready var state_idle: PlayerIdle = %Idle
@onready var state_jump_charge: PlayerJumpCharge = %JumpCharge
@onready var state_action: PlayerAction = %Action
@onready var state_block: PlayerBlock = %Block
@onready var state_dig_in: PlayerDigIn = %Dig_In

@export_category("Sounds")
## Sound to play while running
@export var sfx_player_run: AudioStreamPlayer2D

func _ready() -> void:
	player = owner

func enter() -> void:
	# Play sprite animation
	if player.unlocked_digging:
		player.sprite_2d.play(SPRITE_RUN_CLAW)
	else:
		player.sprite_2d.play(SPRITE_RUN)
	
	# Izzy ich habe es gefixt (deinen sound)
	# sound
	if sfx_player_run:
		sfx_player_run.play()

func physics_update(delta: float) -> void:
	
	if not player.is_input_allowed:
		transitioned.emit(self, state_idle)
		return
	
	var direction := Input.get_axis("move_left", "move_right")
	
	# Flip Sprite
	player.update_facing(direction)
	
	# Apply movement
	if direction != 0:
		player.velocity.x = move_toward(player.velocity.x, direction * player.speed, player.acceleration * delta)
	else:
		transitioned.emit(self, state_idle)
		return
	
	
	# Other Transitions
	if player.jump_input_buffer_timer > 0.0 and player.can_jump():
		player.jump_input_buffer_timer = 0.0
		transitioned.emit(self, state_jump_charge)
		return
	
	if player.action_input_buffer_timer > 0.0:
		player.action_input_buffer_timer = 0.0
		transitioned.emit(self, state_action)
		return
	
	
	if player.block_input_buffer_timer > 0.0:
		player.block_input_buffer_timer = 0.0
		transitioned.emit(self, state_block)
		return
	
	if player.dig_input_buffer_timer > 0.0 and player.unlocked_digging:
		var target = player.get_dig_target()
		
		if target != Vector2.INF: # If digging possible
			player.dig_target_position = target
			player.dig_input_buffer_timer = 0.0
			transitioned.emit(self, state_dig_in)
			return
		else:
			player.dig_input_buffer_timer = 0.0
			# For izzy in the future: kannst ja einen "not possible" sound abspielen
		

func exit() -> void:
	if sfx_player_run:
		sfx_player_run.stop()
