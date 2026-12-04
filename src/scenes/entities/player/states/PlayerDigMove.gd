extends State
class_name PlayerDigMove

var player: PlayerMovement

#sprite animations
const SPRITE_DIG_IDLE: String = "dig_idle"
const SPRITE_DIG_MOVE: String = "dig_move"

# State Transitions
@onready var state_dig_out: State = %Dig_Out

func _ready() -> void:
	player = owner

func enter() -> void:
	player.apply_gravity = false
	player.velocity.y = 0
	player.sprite_2d.play(SPRITE_DIG_IDLE)

func exit() -> void:
	pass

func physics_update(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	
	if direction != 0:
		player.update_facing(direction)
		player.velocity.x = move_toward(player.velocity.x, direction * player.speed, player.acceleration * delta)
		player.sprite_2d.play(SPRITE_DIG_MOVE)
	else:
		player.velocity.x = move_toward(player.velocity.x, 0, player.friction * delta)
		player.sprite_2d.play(SPRITE_DIG_IDLE)
		
	#  TODO: Wie kommt man wieder raus?
	# TODO: Verschiedene richtungen zum raus gehen implementieren
	if Input.is_action_just_pressed("jump"):
		var target = player.get_dig_out_target()
		
		if target != player.INVALID_POS:
			player.dig_target_position = target
			transitioned.emit(self, state_dig_out)
			return
		else:
			# For izzy in the future: kannst ja einen "not possible" sound abspielen
			pass
