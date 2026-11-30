extends Control
class_name PlayerUI

@export_category("Bar Nodes")
## Front bar that snaps immediately to current HP
@export var health_bar: Range
## Back white bar that catches up after damage
@export var damage_lag_bar: Range
## AnimationPlayer
@export var anim_player: AnimationPlayer

@export_category("Timing")
## Pause before the white lag bar starts shrinking (in seconds)
@export var lag_delay: float = 0.22
## How long the white lag bar takes to catch up (in seconds)
@export var lag_drain_duration: float = 0.35
## Name of the shake animation inside AnimationPlayer
@export var shake_animation_name: String = "shake"

var _lag_tween: Tween = null
var _previous_health: float = -1.0

func init_health(current_health: float, max_health: float) -> void:
	_previous_health = current_health
	if health_bar:
		health_bar.max_value = max_health
		health_bar.value = current_health
	if damage_lag_bar:
		damage_lag_bar.max_value = max_health
		damage_lag_bar.value = current_health

func update_health(current_health: float, max_health: float) -> void:
	if _previous_health < 0.0:
		init_health(current_health, max_health)
		return
		
	var took_damage: bool = current_health < _previous_health
	_previous_health = current_health
	
	if health_bar:
		health_bar.max_value = max_health
		health_bar.value = current_health
		
	if not damage_lag_bar:
		return
	damage_lag_bar.max_value = max_health
	
	if _lag_tween and _lag_tween.is_valid():
		_lag_tween.kill()
		
	if took_damage:
		# Trigger shake animation
		if anim_player and anim_player.has_animation(shake_animation_name):
			anim_player.stop()
			anim_player.play(shake_animation_name)
			
		# Hold for a moment, thenb move white lag bar
		_lag_tween = create_tween()
		_lag_tween.tween_interval(lag_delay)
		_lag_tween.tween_property(damage_lag_bar, "value", current_health, lag_drain_duration) \
			.set_trans(Tween.TRANS_SINE) \
			.set_ease(Tween.EASE_OUT)
	else:
		# Healing snap bar immediately to current HP
		damage_lag_bar.value = current_health
