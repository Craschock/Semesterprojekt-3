extends State
class_name PlayerAttack_Scratch

var player: PlayerMovement

# Animations
const SPRITE_ATTACK_SCRATCH_CLAW: String = "attack_scratch_claw"
const SPRITE_ATTACK_SCRATCH: String = "attack_scratch"

# Transition  States
@onready var state_idle: State = %Idle

@export_category("Sounds")
#Izzy here: made player_attack a variable
@export var sfx_player_attack: AudioStreamPlayer2D

func _ready() -> void:
	player = owner

func enter() -> void:
	if player.velocity.y == 0:
		player.freeze()
	
	#Izzy here: plays sound before animation plays, for timing
	if sfx_player_attack:
		sfx_player_attack.play()
	
	# Play animations
	if player.unlocked_digging:
		player.sprite_2d.play(SPRITE_ATTACK_SCRATCH_CLAW)
	else:
		player.sprite_2d.play(SPRITE_ATTACK_SCRATCH)
	
	# TODO: external attack
	# player.get_node("AnimationPlayer").play("scratch")


func exit() -> void:
	if player.is_frozen:
		player.unfreeze()
	


func physics_update(_delta: float) -> void:
	# Wait for AnimationPlayer
	if not player.sprite_2d.is_playing():
		transitioned.emit(self, state_idle)
		return
