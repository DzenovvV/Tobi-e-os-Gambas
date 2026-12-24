extends CanvasLayer

@onready var level_label: Label = $Margin/VBox/TopRow/Level
@onready var coins_label: Label = $Margin/VBox/TopRow/Coins
@onready var weapon_label: Label = $Margin/VBox/Weapon
@onready var health_bar: ProgressBar = $Margin/VBox/Health
@onready var xp_bar: ProgressBar = $Margin/VBox/Experience
@onready var hint_label: Label = $Margin/VBox/Hint
@onready var quest_label: Label = $Margin/VBox/Quest

func _ready() -> void:
	GameState.stats_changed.connect(refresh)
	GameState.inventory_changed.connect(refresh)
	GameState.quest_changed.connect(_on_quest_changed)
	refresh()
	hint_label.text = "A/D mover  •  Espaço saltar  •  Shift esquivar  •  J atacar  •  E interagir"
	refresh_quest()

func _on_quest_changed(_quest_id: String) -> void:
	refresh_quest()

func refresh_quest() -> void:
	if GameState.get_quest_state("forest_patrol") == "not_started":
		quest_label.text = ""
	else:
		quest_label.text = "MISSÃO  •  " + GameState.get_quest_status_text("forest_patrol")

func refresh() -> void:
	level_label.text = "NÍVEL %02d" % GameState.level
	coins_label.text = "◆ %d" % GameState.coins
	weapon_label.text = "ARMA  %s" % GameState.equipped_weapon
	health_bar.max_value = GameState.max_health
	health_bar.value = GameState.current_health
	xp_bar.max_value = GameState.experience_to_next
	xp_bar.value = GameState.experience
