extends State
class_name PlayerJumpCharge

var player: PlayerMovement

# Animation names
const SPRITE_JUMP_CHARGING: String = "jump_charging"

# Transition States
@onready var state_jump: PlayerJump = %Jump
@onready var state_idle: PlayerIdle = %Idle


func _ready() -> void:
	player = owner

func enter() -> void:
	player.current_jump_charge = 0.0

func physics_update(delta: float) -> void:
	if not player.is_input_allowed:
		player.current_jump_charge = 0.0
		transitioned.emit(self, state_idle)
		return
	
	# Increase charge timer
	player.current_jump_charge += delta
	var charge_ratio = player.current_jump_charge / player.time_to_max_charge
	
	if player.current_jump_charge <= player.tap_window:
		# Quick jump
		var direction := Input.get_axis("move_left", "move_right")
		if direction != 0:
			player.velocity.x = move_toward(player.velocity.x, direction * player.speed, player.acceleration * delta)
		else:
			player.velocity.x = move_toward(player.velocity.x, 0, player.friction * delta)
		
	else:
		player.sprite_2d.play(SPRITE_JUMP_CHARGING)
		# Apply friction so player stops
		player.velocity.x = move_toward(player.velocity.x, 0, player.friction * delta)
	
	# Transition to jump when button is released OR max charge is reached
	if Input.is_action_just_released("jump") or charge_ratio >= 1.0:
		transitioned.emit(self, state_jump)
		return
