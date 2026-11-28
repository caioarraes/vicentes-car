class_name AudioSystem
extends Node
## Porta de entrada da feature audio: música em loop (barramento Music) e efeitos (SFX)
## tocados por sinais do EventBus. Sons gerados por tools/gen_audio.py.

const MUSIC := preload("res://assets/audio/music_city.wav")
const SFX := {
	"coin": preload("res://assets/audio/coin.wav"),
	"phone": preload("res://assets/audio/phone.wav"),
	"ride_done": preload("res://assets/audio/ride_done.wav"),
	"game_over": preload("res://assets/audio/game_over.wav"),
	"ending": preload("res://assets/audio/ending.wav"),
}

var _music: AudioStreamPlayer
var _sfx: Array[AudioStreamPlayer] = []


func _ready() -> void:
	_music = AudioStreamPlayer.new()
	_music.stream = MUSIC
	_music.bus = &"Music"
	_music.finished.connect(_music.play)  # loop
	add_child(_music)
	for i in 4:  # alguns canais para sons se sobreporem
		var p := AudioStreamPlayer.new()
		p.bus = &"SFX"
		add_child(p)
		_sfx.append(p)

	EventBus.money_changed.connect(func(old: int, new: int) -> void:
		if new > old: play("coin"))
	EventBus.private_ride_scheduled.connect(func(_id: String) -> void: play("phone"))
	EventBus.private_ride_due.connect(func(_id: String) -> void: play("phone"))
	EventBus.passenger_boarded.connect(func(_id: String) -> void: play("ride_done"))
	EventBus.game_over.connect(func(_r: String) -> void: play("game_over"))
	EventBus.ending_reached.connect(func(_e: String) -> void: play("ending"))
	_music.play()


func play(sfx_name: String) -> void:
	if not SFX.has(sfx_name):
		push_error("AudioSystem: som desconhecido '%s'" % sfx_name)
		return
	for p in _sfx:
		if not p.playing:
			p.stream = SFX[sfx_name]
			p.play()
			return
	_sfx[0].stream = SFX[sfx_name]  # todos ocupados: usa o primeiro
	_sfx[0].play()
