extends Area2D

var player_near := false
var dialogue_open := false
@onready var dialogue: PanelContainer = $Dialogue
@onready var label: Label = $Dialogue/DialogueLabel

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(_delta: float) -> void:
	if player_near and Input.is_action_just_pressed("interact"):
		dialogue_open = not dialogue_open
		dialogue.visible = dialogue_open
		if dialogue_open:
			if GameState.has_defeated_boss("commander_gamba"):
				label.text = "A mansão está quieta... mas encontrei cartas sobre um coelho expulso. Ele pode estar por trás de tudo."
			else:
				label.text = "Tobi, cuidado com o Comandante. Espere o golpe avançar e aproveite a pausa antes que ele se recomponha."
	if not player_near and dialogue_open:
		dialogue_open = false
		dialogue.visible = false

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = false
		dialogue_open = false
		dialogue.visible = false
