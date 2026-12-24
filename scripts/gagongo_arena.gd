extends Node2D

const MONKEY_SCENE := preload("res://scenes/gagongo_monkey.tscn")
const ROSTER := [
	{"name":"Rafa","color":Color("#76503a"),"scale":Vector2(1.12,1.1),"speed":52.0,"hp":55,"damage":9,"style":"normal"},
	{"name":"Andrey","color":Color("#5b3b2e"),"scale":Vector2(1.55,1.45),"speed":36.0,"hp":150,"damage":17,"style":"normal"},
	{"name":"Gabriel","color":Color("#b17c52"),"scale":Vector2(1.0,1.0),"speed":46.0,"hp":62,"damage":10,"style":"goalie"},
	{"name":"Well","color":Color("#d5a33b"),"scale":Vector2(0.9,0.95),"speed":105.0,"hp":38,"damage":8,"style":"gold"},
	{"name":"Champola","color":Color("#9b6840"),"scale":Vector2(1.0,1.0),"speed":55.0,"hp":58,"damage":10,"style":"cowboy"},
	{"name":"Ed","color":Color("#6b5740"),"scale":Vector2(1.08,1.05),"speed":43.0,"hp":92,"damage":13,"style":"military"},
	{"name":"Somz","color":Color("#8d6047"),"scale":Vector2(1.0,1.0),"speed":57.0,"hp":65,"damage":11,"style":"bald"},
	{"name":"Niquinho","color":Color("#a87853"),"scale":Vector2(0.9,1.2),"speed":62.0,"hp":48,"damage":9,"style":"long_hair"},
	{"name":"Bida","color":Color("#70432f"),"scale":Vector2(1.0,1.0),"speed":82.0,"hp":45,"damage":12,"style":"trickster"},
	{"name":"Ló","color":Color("#bb8a60"),"scale":Vector2(0.9,0.9),"speed":34.0,"hp":28,"damage":5,"style":"normal"},
	{"name":"KK","color":Color("#9b7455"),"scale":Vector2(0.95,0.95),"speed":40.0,"hp":34,"damage":6,"style":"normal"}
]

@onready var player: Node2D = $Player
@onready var wave_label: Label = $CanvasLayer/Panel/VBox/Wave
@onready var status_label: Label = $CanvasLayer/Panel/VBox/Status
@onready var timer: Timer = $WaveTimer

var wave := 0
var alive := 0
var total_defeated := 0
var wave_in_progress := false
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	_start_next_wave()

func _start_next_wave() -> void:
	wave += 1
	GameState.record_gagongo_wave(wave)
	wave_in_progress = true
	var count := mini(3 + wave, 18)
	wave_label.text = "GAGONGO  •  ONDA %d" % wave
	status_label.text = "Prepare-se! %d duelistas chegando." % count
	alive = count
	for i in range(count):
		var monkey = MONKEY_SCENE.instantiate()
		var profile: Dictionary = ROSTER[rng.randi_range(0, ROSTER.size() - 1)]
		monkey.monkey_name = str(profile["name"])
		monkey.body_color = profile["color"]
		monkey.body_scale = profile["scale"]
		monkey.speed = float(profile["speed"]) + wave * 1.8
		monkey.health = int(profile["hp"]) + wave * 7
		monkey.damage = int(profile["damage"]) + int(wave / 3)
		monkey.special_style = str(profile["style"])
		monkey.global_position = Vector2(95 if i % 2 == 0 else 545, 275)
		add_child(monkey)
		monkey.defeated.connect(_on_monkey_defeated)
	wave_in_progress = true

func _on_monkey_defeated(_enemy: Node) -> void:
	alive = maxi(0, alive - 1)
	total_defeated += 1
	GameState.add_experience(4 + wave)
	GameState.add_coins(2 + int(wave / 2))
	status_label.text = "Duelos restantes: %d  •  derrotados: %d" % [alive, total_defeated]
	if alive == 0 and wave_in_progress:
		wave_in_progress = false
		if wave % 5 == 0:
			GameState.add_coins(wave * 12)
			GameState.add_experience(wave * 18)
			status_label.text = "Marco alcançado! Bônus de moedas e experiência. Próxima onda em 4s."
		else:
			status_label.text = "Onda vencida! Próxima em 4 segundos."
		timer.start(4.0)

func _on_wave_timer_timeout() -> void:
	_start_next_wave()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color("#10251e"))
	for i in range(16):
		var x := i * 44
		draw_rect(Rect2(x, 65 + (i % 3) * 13, 28, 130), Color("#1c3b2b"))
		draw_circle(Vector2(x + 14, 65 + (i % 3) * 13), 27, Color("#28523a"))
	draw_rect(Rect2(0, 302, 640, 58), Color("#4b3929"))
	draw_rect(Rect2(0, 302, 640, 5), Color("#8b7044"))
	for x in range(12, 640, 32):
		draw_rect(Rect2(x, 310, 13, 3), Color("#a08a56"))
