extends Control

@onready var coin_counter: Label = $MarginContainer/coins/coin_counter as Label
@onready var life_counter: Label = $MarginContainer/life/life_counter as Label
@onready var kill_counter: Label = $MarginContainer/kill/kill_counter as Label
@onready var timer_counter: Label = $MarginContainer/timer/timer_counter as Label
@onready var timer: Timer = $timer

var minutes = 0
var seconds = 0

@export_range(0,5) var default_minutes := 1
@export_range(0,59) var default_seconds := 0

signal times_up

func _ready() -> void:
	reset_timer()
	update_labels()

func _process(delta: float) -> void:
	update_labels()

func update_labels():
	coin_counter.text = str("%03d" % Globals.coins)
	kill_counter.text = str("%02d" % Globals.score)
	life_counter.text = str("%02d" % Globals.player_life)

func _on_timer_timeout() -> void:
	if minutes == 0 and seconds == 0:
		timer.stop()
		emit_signal("times_up")
		return

	if seconds == 0:
		if minutes > 0:
			minutes -= 1
			seconds = 59
	else:
		seconds -= 1

	timer_counter.text = str("%02d" % minutes) + ":" + str("%02d" % seconds)

func reset_timer():
	minutes = default_minutes
	seconds = default_seconds
	timer.start()
	timer_counter.text = str("%02d" % minutes) + ":" + str("%02d" % seconds)
