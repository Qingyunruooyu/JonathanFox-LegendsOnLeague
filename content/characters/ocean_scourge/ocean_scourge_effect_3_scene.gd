extends Node2D


const FLICKER_TRANSPARENCY: float = 0.25

onready var _sprite = $Sprite

var _duration: float = 5.0
var _time_left: float = 5.0
var _flicker_cd: float = 0.0
var _time_invisible: float = 0.0


func init(duration = 5.0):
	_duration = duration
	_time_left = duration
	_flicker_cd = _get_flicker_cd()


func _get_flicker_cd() -> float:
	return max(0.1, _time_left / 3.25)


func _physics_process(delta: float) -> void:
	_time_left -= delta

	if _sprite.self_modulate.a <= FLICKER_TRANSPARENCY:
		_time_invisible -= delta

		if _time_invisible <= 0.0:
			_sprite.self_modulate.a = 1.0
			_flicker_cd = _get_flicker_cd()
	else:
		_flicker_cd -= delta

		if _flicker_cd <= 0.0:
			_sprite.self_modulate.a = FLICKER_TRANSPARENCY
			_time_invisible = 0.1

	if _time_left <= 0.0:
		queue_free()
