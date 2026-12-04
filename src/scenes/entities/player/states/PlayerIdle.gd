extends State
class_name PlayerIdle

var player: PlayerMovement

# Animation names
const SPRITE_IDLE_CLAW: String = "idle_claw"
const SPRITE_IDLE: String = "idle"

# Transition States
@onready var state_run: PlayerRun = %Run
@onready var state_jump_charge: PlayerJumpCharge = %JumpCharge
@onready var state_action: PlayerAction = %Action
@onready var state_block: PlayerBlock = %Block
@onready var state_dig_in: PlayerDigIn = %Dig_In

func _ready() -> void:
	player = owner

func enter() -> void:
	# Play sprite animation
	if player.unlocked_digging:
		player.sprite_2d.play(SPRITE_IDLE_CLAW)
	else:
		player.sprite_2d.play(SPRITE_IDLE)

func physics_update(delta: float) -> void:
	# Apply friction
	player.velocity.x = move_toward(player.velocity.x, 0, player.friction * delta)
	
	
	
	# Other Transitions
	if player.is_input_allowed:
		if Input.get_axis("move_left", "move_right") != 0:
			transitioned.emit(self, state_run)
			return
	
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
		
