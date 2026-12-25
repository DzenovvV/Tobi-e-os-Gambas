extends Area2D

@export var npc_name := "Laika"
@export_multiline var greeting := "A trilha da floresta está perigosa. Os gambás estão impedindo a passagem."
@export var quest_id := "forest_patrol"
var player_nearby := false
var message_time := 0.0

@onready var dialogue: PanelContainer = $Dialogue
@onready var dialogue_label: Label = $Dialogue/DialogueLabel

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	dialogue.visible = false
	if not quest_id.is_empty():
		GameState.quest_changed.connect(_on_quest_changed)

func _process(delta: float) -> void:
	if message_time > 0.0:
		message_time -= delta
		if message_time <= 0.0:
			dialogue.visible = false
	if player_nearby and Input.is_action_just_pressed("interact"):
		_interact()

func _interact() -> void:
	if quest_id.is_empty():
		_show_message(npc_name + ": " + greeting)
		return
	var state: String = GameState.get_quest_state(quest_id)
	if state == "not_started":
		GameState.start_quest(quest_id)
		_show_message(npc_name + ": " + greeting + "\nDerrote 3 gambás na Floresta Sombria e volte aqui.")
	elif state == "active":
		var progress: int = GameState.get_quest_progress(quest_id)
		_show_message(npc_name + ": Você já derrotou %d de 3 gambás. Continue protegendo a trilha." % progress)
	elif state == "ready":
		GameState.complete_quest(quest_id)
		_show_message(npc_name + ": Excelente trabalho, Tobi! A vila está em dívida com você.")
	else:
		_show_message(npc_name + ": Obrigada por ajudar a proteger nossa vila.")

func _show_message(message: String) -> void:
	dialogue_label.text = message
	dialogue.visible = true
	message_time = 5.5

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = true
		_show_message("Pressione E para conversar com " + npc_name + ".")

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		dialogue.visible = false

func _on_quest_changed(_quest_id: String) -> void:
	if _quest_id == quest_id and player_nearby:
		_show_message(npc_name + ": " + GameState.get_quest_status_text(quest_id))
