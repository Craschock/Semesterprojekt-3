extends Node
class_name StateMachine

@export var initial_state: State

var current_state: State
var states: Dictionary = {}

func _ready() -> void:
	_connect_child_states(self)
	
	# Wait for player/enemy scripts to finish its @onready setup
	if owner:
		await owner.ready
	
	if initial_state:
		current_state = initial_state
		initial_state.enter()

func _process(delta: float) -> void:
	if current_state:
		current_state.update(delta)

func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)

func on_child_transition(state: State, new_state: State) -> void:
	# Ignore if background state tries to transition while not active
	if state != current_state:
		return
	
	if !new_state:
		return
	
	# Clean up old state, boot up new state
	if current_state:
		current_state.exit()
	
	current_state = new_state
	new_state.enter()

func force_transition(new_state: State) -> void:
	if !new_state or new_state == current_state:
		return
		
	if current_state:
		current_state.exit()
		
	current_state = new_state
	new_state.enter()

func _connect_child_states(node: Node) -> void:
	for child in node.get_children():
		if child is State:
			child.transitioned.connect(on_child_transition)
		_connect_child_states(child)
