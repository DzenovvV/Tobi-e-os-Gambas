extends Area2D

@export var npc_name := "Laika"
@export_multiline var greeting := "A trilha da floresta está perigosa. Os gambás estão impedindo a passagem."
@export var quest_id := "forest_patrol"
@export_enum("none", "blacksmith", "merchant") var service_id := "none"
@export var idle_bob_height := 1.5
@export var idle_bob_speed := 2.2

var player_nearby := false
var message_time := 0.0
var idle_time := 0.0
var base_sprite_y := 0.0
var base_sprite_scale := Vector2.ONE
var interaction_hint: Label
var service_button: Button
var gloves_button: Button
var boots_button: Button
const VILLAGE_BLADE_PRICE := 85
const RANGER_VEST_PRICE := 120
const RANGER_GLOVES_PRICE := 90
const RANGER_BOOTS_PRICE := 95

@onready var dialogue: PanelContainer = $Dialogue
@onready var dialogue_label: Label = $Dialogue/DialogueLabel
@onready var character_sprite: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	dialogue.visible = false
	if character_sprite != null:
		base_sprite_y = character_sprite.position.y
		base_sprite_scale = character_sprite.scale
		idle_time = float(get_instance_id() % 100) * 0.13
	_create_interaction_hint()
	_apply_dialogue_style()
	if service_id != "none":
		_build_service()
		GameState.stats_changed.connect(_refresh_blacksmith_button)
	if not quest_id.is_empty():
		GameState.quest_changed.connect(_on_quest_changed)

func _create_interaction_hint() -> void:
	interaction_hint = Label.new()
	interaction_hint.text = "E  •  FORJA" if service_id == "blacksmith" else ("E  •  LOJA" if service_id == "merchant" else "E  •  CONVERSAR")
	interaction_hint.position = Vector2(-47.0, -69.0)
	interaction_hint.size = Vector2(110.0, 18.0)
	interaction_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interaction_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	interaction_hint.add_theme_color_override("font_color", Color("#ffe2a6"))
	interaction_hint.add_theme_color_override("font_shadow_color", Color("#171923"))
	interaction_hint.add_theme_constant_override("shadow_offset_x", 1)
	interaction_hint.add_theme_constant_override("shadow_offset_y", 1)
	interaction_hint.add_theme_font_size_override("font_size", 9)
	interaction_hint.visible = false
	add_child(interaction_hint)

func _process(delta: float) -> void:
	idle_time += delta
	if character_sprite != null:
		var bob := sin(idle_time * idle_bob_speed) * idle_bob_height
		character_sprite.position.y = base_sprite_y + bob
		var breath := 1.0 + sin(idle_time * idle_bob_speed * 0.5) * 0.012
		character_sprite.scale = base_sprite_scale * Vector2(1.0 / breath, breath)
	if message_time > 0.0:
		message_time -= delta
		if message_time <= 0.0:
			dialogue.visible = false
	if player_nearby and Input.is_action_just_pressed("interact"):
		_interact()

func _apply_dialogue_style() -> void:
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#171923")
	panel_style.border_color = Color("#c69b59")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(5)
	panel_style.content_margin_left = 9.0
	panel_style.content_margin_right = 9.0
	panel_style.content_margin_top = 7.0
	panel_style.content_margin_bottom = 7.0
	dialogue.add_theme_stylebox_override("panel", panel_style)
	dialogue_label.add_theme_color_override("font_color", Color("#f4ead8"))
	dialogue_label.add_theme_font_size_override("font_size", 10)

func _interact() -> void:
	if service_id == "blacksmith":
		_show_blacksmith()
		return
	if service_id == "merchant":
		_show_merchant()
		return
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

func _build_service() -> void:
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 6)
	var original_parent := dialogue_label.get_parent()
	original_parent.remove_child(dialogue_label)
	content.add_child(dialogue_label)
	original_parent.add_child(content)
	service_button = Button.new()
	service_button.text = "Comprar Lâmina da Vila • 85 moedas" if service_id == "blacksmith" else "Comprar Colete do Patrulheiro • 120 moedas"
	service_button.custom_minimum_size = Vector2(250.0, 28.0)
	service_button.add_theme_font_size_override("font_size", 9)
	service_button.pressed.connect(_purchase_service_item)
	content.add_child(service_button)
	if service_id == "merchant":
		gloves_button = Button.new()
		gloves_button.custom_minimum_size = Vector2(250.0, 28.0)
		gloves_button.add_theme_font_size_override("font_size", 9)
		gloves_button.pressed.connect(_purchase_ranger_gloves)
		content.add_child(gloves_button)
		boots_button = Button.new()
		boots_button.custom_minimum_size = Vector2(250.0, 28.0)
		boots_button.add_theme_font_size_override("font_size", 9)
		boots_button.pressed.connect(_purchase_ranger_boots)
		content.add_child(boots_button)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dialogue.custom_minimum_size = Vector2(286.0, 0.0)
	_refresh_blacksmith_button()

func _show_blacksmith() -> void:
	if GameState.owned_weapons.has("village_blade"):
		_show_message("Huskar: A Lâmina da Vila já está em suas mãos. É leve, confiável e feita para quem protege Valdora.")
	else:
		_show_message("Huskar: Forjei uma lâmina equilibrada com aço das Montanhas Rochosas. Posso prepará-la por 85 moedas.")
	_refresh_blacksmith_button()

func _refresh_blacksmith_button() -> void:
	if service_button == null:
		return
	var is_blacksmith := service_id == "blacksmith"
	var owned := GameState.owned_weapons.has("village_blade") if is_blacksmith else GameState.owned_armor.has("ranger_vest")
	var price := VILLAGE_BLADE_PRICE if is_blacksmith else RANGER_VEST_PRICE
	var item_name := "Lâmina da Vila" if is_blacksmith else "Colete do Patrulheiro"
	service_button.visible = not owned
	service_button.disabled = GameState.coins < price
	service_button.text = "Comprar %s • %d moedas" % [item_name, price] if not owned else "%s adquirido" % item_name
	if gloves_button != null:
		var has_gloves := GameState.owned_gloves.has("ranger_gloves")
		gloves_button.visible = not has_gloves
		gloves_button.disabled = GameState.coins < RANGER_GLOVES_PRICE
		gloves_button.text = "Comprar Luvas do Patrulheiro • %d moedas" % RANGER_GLOVES_PRICE if not has_gloves else "Luvas do Patrulheiro adquiridas"
	if boots_button != null:
		var has_boots := GameState.owned_boots.has("ranger_boots")
		boots_button.visible = not has_boots
		boots_button.disabled = GameState.coins < RANGER_BOOTS_PRICE
		boots_button.text = "Comprar Botas do Patrulheiro • %d moedas" % RANGER_BOOTS_PRICE if not has_boots else "Botas do Patrulheiro adquiridas"

func _show_merchant() -> void:
	if GameState.owned_armor.has("ranger_vest") and GameState.owned_gloves.has("ranger_gloves") and GameState.owned_boots.has("ranger_boots"):
		_show_message("Bolota: Seu conjunto do Patrulheiro está completo! As peças foram feitas para proteger quem percorre Valdora.")
	else:
		_show_message("Bolota: Tenho peças do Patrulheiro para reforçar sua jornada: colete, luvas e botas. Cada peça oferece vantagens diferentes.")
	_refresh_blacksmith_button()

func _purchase_ranger_gloves() -> void:
	if GameState.owned_gloves.has("ranger_gloves"):
		_refresh_blacksmith_button()
		return
	if not GameState.spend_coins(RANGER_GLOVES_PRICE):
		_show_message("Bolota: Você ainda não tem moedas suficientes para as luvas.")
		return
	GameState.add_gloves("ranger_gloves")
	GameState.equip_gloves("ranger_gloves")
	_show_message("Bolota: Estas luvas dão firmeza ao golpe e ajudam a manejar a arma com mais agilidade!")
	_refresh_blacksmith_button()

func _purchase_ranger_boots() -> void:
	if GameState.owned_boots.has("ranger_boots"):
		_refresh_blacksmith_button()
		return
	if not GameState.spend_coins(RANGER_BOOTS_PRICE):
		_show_message("Bolota: Você ainda não tem moedas suficientes para as botas.")
		return
	GameState.add_boots("ranger_boots")
	GameState.equip_boots("ranger_boots")
	_show_message("Bolota: Estas botas oferecem proteção e melhor mobilidade nas trilhas!")
	_refresh_blacksmith_button()

func _purchase_service_item() -> void:
	var is_blacksmith := service_id == "blacksmith"
	var owned := GameState.owned_weapons.has("village_blade") if is_blacksmith else GameState.owned_armor.has("ranger_vest")
	var price := VILLAGE_BLADE_PRICE if is_blacksmith else RANGER_VEST_PRICE
	if owned:
		_refresh_blacksmith_button()
		return
	if not GameState.spend_coins(price):
		_show_message(npc_name + ": Você ainda não tem moedas suficientes. Volte quando puder pagar.")
		_refresh_blacksmith_button()
		return
	if is_blacksmith:
		GameState.add_weapon("village_blade")
		GameState.equip_weapon("village_blade")
		_show_message("Huskar: Aço firme, fio limpo. Que esta lâmina abra seu caminho, Tobi!")
	else:
		GameState.add_armor("ranger_vest")
		GameState.equip_armor("ranger_vest")
		_show_message("Bolota: Ajustei as fivelas para você. O colete está pronto para a estrada!")
	_refresh_blacksmith_button()

func _show_message(message: String) -> void:
	dialogue_label.text = message
	dialogue.visible = true
	message_time = 5.5

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = true
		interaction_hint.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		interaction_hint.visible = false
		dialogue.visible = false

func _on_quest_changed(_quest_id: String) -> void:
	if _quest_id == quest_id and player_nearby:
		_show_message(npc_name + ": " + GameState.get_quest_status_text(quest_id))
