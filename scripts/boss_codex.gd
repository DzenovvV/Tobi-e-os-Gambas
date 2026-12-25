extends RefCounted
class_name BossCodex

# Ordem narrativa da cadeia de comando dos Gambás.
# Os IDs são persistentes: não os renomeie depois que houver saves publicados.
const RANKS := [
	{"id": "sergeant_gamba", "title": "Sargento Gambá", "region": "Floresta Sombria", "tier": 1},
	{"id": "captain_gamba", "title": "Capitão Gambá", "region": "Floresta Sombria", "tier": 2},
	{"id": "lieutenant_gamba", "title": "Tenente Gambá", "region": "Montanhas Rochosas", "tier": 3},
	{"id": "commander_gamba", "title": "Comandante Gambá", "region": "Mansão Abandonada", "tier": 4},
	{"id": "general_gamba", "title": "General Gambá", "region": "Pântano dos Gambás", "tier": 5},
	{"id": "warlord_gamba", "title": "Lorde dos Gambás", "region": "Fortaleza Negra", "tier": 6},
	{"id": "exiled_rabbit", "title": "Coelho Exilado", "region": "Santuário do Exílio", "tier": 7}
]

static func get_rank(boss_id: String) -> Dictionary:
	for rank in RANKS:
		if rank["id"] == boss_id:
			return rank
	return {}

static func get_next_rank(defeated_ids: Array) -> Dictionary:
	for rank in RANKS:
		if not defeated_ids.has(rank["id"]):
			return rank
	return {}
