class_name RedmoonLoadoutData
extends Resource

## Persistent RPG loadout and attribute calculation resource for REDMOON.
## Matches player.gd's official per-level scaling (+12 HP, +5 MP, +2 DMG per level
## from Lv. 1 base 150 HP / 95 MP / 100 SP / 16 DMG).

const DEFAULT_SAVE_PATH := "user://redmoon_loadout.cfg"

const ICON_WAND_GAIA: Texture2D = preload("res://assets/ui/game_menu/icons/wand_of_gaia_icon.png")
const ICON_WAND_CORE: Texture2D = preload("res://assets/ui/game_menu/icons/wand_core_icon.png")
const ICON_ATTIRE_HEAD: Texture2D = preload("res://assets/ui/game_menu/icons/attire_head_icon.png")
const ICON_ATTIRE_OUTFIT: Texture2D = preload("res://assets/ui/game_menu/icons/attire_outfit_icon.png")
const ICON_ATTIRE_HANDS: Texture2D = preload("res://assets/ui/game_menu/icons/attire_hands_icon.png")
const ICON_ATTIRE_LEGS: Texture2D = preload("res://assets/ui/game_menu/icons/attire_legs_icon.png")
const ICON_ATTIRE_BOOTS: Texture2D = preload("res://assets/ui/game_menu/icons/attire_boots_icon.png")

@export var level: int = 500
@export var attire_slots: Array[Dictionary] = [{}, {}, {}, {}, {}]
@export var weapon_slot: Dictionary = {}
@export var core_slot: Dictionary = {}
@export var inventory_items: Array[Dictionary] = []
@export var quickbar: Array[String] = ["Food", "Mana Potion", "Strike", "Pulse", "Guard", "Storm Riff", "Wand of Gaia", "Basic Skill"]


static func create_default_level_500() -> RedmoonLoadoutData:
	var data := RedmoonLoadoutData.new()
	data.level = 500

	var head := {
		"id": "head_500", "name": "Lunar Circlet", "badge": "500", "category": "GEAR",
		"equip_slot": "attire", "slot_index": 0, "icon": ICON_ATTIRE_HEAD,
		"bonuses": {"defense": 260, "health": 220},
		"description": "Lv. 500 Headgear (+260 DEF, +220 HP). Focuses nocturnal lunar resonance.",
	}
	var outfit := {
		"id": "outfit_500", "name": "Thornmoon Bodice", "badge": "500", "category": "GEAR",
		"equip_slot": "attire", "slot_index": 1, "icon": ICON_ATTIRE_OUTFIT,
		"bonuses": {"defense": 480, "health": 480},
		"description": "Lv. 500 Outfit (+480 DEF, +480 HP). Tailored armor-weave worn in Luna Crossing.",
	}
	var hands := {
		"id": "hands_500", "name": "Gaia Bracers", "badge": "500", "category": "GEAR",
		"equip_slot": "attire", "slot_index": 2, "icon": ICON_ATTIRE_HANDS,
		"bonuses": {"defense": 280, "stamina": 240},
		"description": "Lv. 500 Bracers (+280 DEF, +240 STAM). Stabilizes staff grip during high-energy casts.",
	}
	var legs := {
		"id": "legs_500", "name": "Thornmoon Belt & Skirt", "badge": "500", "category": "GEAR",
		"equip_slot": "attire", "slot_index": 3, "icon": ICON_ATTIRE_LEGS,
		"bonuses": {"defense": 340, "health": 342},
		"description": "Lv. 500 Legs (+340 DEF, +342 HP). Reinforced filigree waist belt and pleated panels.",
	}
	var boots := {
		"id": "boots_500", "name": "Basalt Strider Boots", "badge": "500", "category": "GEAR",
		"equip_slot": "attire", "slot_index": 4, "icon": ICON_ATTIRE_BOOTS,
		"bonuses": {"defense": 280, "stamina": 300},
		"description": "Lv. 500 Boots (+280 DEF, +300 STAM). Grounded treads etched with levitation runes.",
	}
	var gaia_wand := {
		"id": "wand_of_gaia", "name": "Wand of Gaia", "badge": "LV 500", "category": "GEAR",
		"equip_slot": "weapon", "icon": ICON_WAND_GAIA,
		"bonuses": {"damage": 520},
		"description": "Relic emerald crystal staff (+520 DMG). Channels Gaia energy for levitation and arcane volleys.",
	}
	var wand_core := {
		"id": "wand_core_400", "name": "Wand Core", "badge": "LV 400", "category": "GEAR",
		"equip_slot": "core", "icon": ICON_WAND_CORE,
		"bonuses": {"damage": 650, "energy": 1200},
		"description": "Level 400 radiant emerald-and-gold Gaia core (+650 DMG, +1,200 Energy).",
	}

	data.attire_slots = [head, outfit, hands, legs, boots]
	data.weapon_slot = gaia_wand
	data.core_slot = wand_core
	data.inventory_items = [
		gaia_wand.duplicate(true),
		wand_core.duplicate(true),
		head.duplicate(true),
		outfit.duplicate(true),
		hands.duplicate(true),
		legs.duplicate(true),
		boots.duplicate(true),
		{
			"id": "warden_blade", "name": "Warden Blade", "category": "GEAR",
			"equip_slot": "weapon", "bonuses": {"damage": 310},
			"description": "Balanced steel blade forged for nocturnal patrol (+310 DMG).",
		},
		{
			"id": "food", "name": "Food", "category": "CONSUMABLES", "quantity": 6, "usable": true,
			"description": "Warm harbor ration. Restores +45 Health.",
		},
		{
			"id": "mana_potion", "name": "Mana Potion", "category": "CONSUMABLES", "quantity": 4, "usable": true,
			"description": "Distilled lunar elixir. Restores +30 Energy.",
		},
		{
			"id": "metal_scrap", "name": "Metal Scrap", "category": "MATERIALS", "quantity": 12,
			"description": "Salvaged industrial plating from Luna Crossing docks.",
		},
		{
			"id": "energy_cell", "name": "Energy Cell", "category": "MATERIALS", "quantity": 5,
			"description": "Compact power module used to energize harbor gear.",
		},
	]
	return data


func compute_total_attributes(player_node: Node = null) -> Dictionary:
	var lv := level
	var base_hp := 150 + maxi(lv - 1, 0) * 12 + (300 if lv >= 500 else 0)
	var base_mp := 95 + maxi(lv - 1, 0) * 5
	var base_sp := 100 + (610 if lv >= 500 else maxi(lv - 1, 0))
	var base_dmg := 16 + maxi(lv - 1, 0) * 2
	var base_def := 0

	if player_node != null and is_instance_valid(player_node):
		if _has_prop(player_node, "level"):
			lv = int(player_node.get("level"))
		if _has_prop(player_node, "max_hp"):
			base_hp = int(player_node.get("max_hp"))
		if _has_prop(player_node, "max_mp"):
			base_mp = int(player_node.get("max_mp"))
		if _has_prop(player_node, "max_sp"):
			base_sp = int(player_node.get("max_sp"))
		if _has_prop(player_node, "base_damage"):
			base_dmg = int(player_node.get("base_damage"))
		if _has_prop(player_node, "dp"):
			base_def = int(round(float(player_node.get("dp"))))

	var total_hp := base_hp
	var total_mp := base_mp
	var total_sp := base_sp
	var total_dmg := base_dmg
	var total_def := base_def

	var all_equipped: Array[Dictionary] = []
	for slot in attire_slots:
		if not slot.is_empty():
			all_equipped.append(slot)
	if not weapon_slot.is_empty():
		all_equipped.append(weapon_slot)
	if not core_slot.is_empty():
		all_equipped.append(core_slot)

	for item in all_equipped:
		var bonuses: Dictionary = item.get("bonuses", {})
		total_hp += int(bonuses.get("health", 0))
		total_mp += int(bonuses.get("energy", 0))
		total_sp += int(bonuses.get("stamina", 0))
		total_dmg += int(bonuses.get("damage", 0))
		total_def += int(bonuses.get("defense", 0))

	return {
		"level": lv,
		"health": total_hp,
		"energy": total_mp,
		"stamina": total_sp,
		"damage": total_dmg,
		"defense": total_def,
	}


static func format_commas(value: int) -> String:
	var neg := value < 0
	var s := str(absi(value))
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			out = "," + out
		out = s[i] + out
		count += 1
	return ("-" + out) if neg else out


func save_to_file(path: String = DEFAULT_SAVE_PATH) -> Error:
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "level", level)
	cfg.set_value("meta", "quickbar", quickbar)
	cfg.set_value("equipped", "weapon_id", str(weapon_slot.get("id", "")))
	cfg.set_value("equipped", "core_id", str(core_slot.get("id", "")))
	var attire_ids: Array[String] = []
	for slot in attire_slots:
		attire_ids.append(str(slot.get("id", "")))
	cfg.set_value("equipped", "attire_ids", attire_ids)
	return cfg.save(path)


func load_from_file(path: String = DEFAULT_SAVE_PATH) -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return false
	level = int(cfg.get_value("meta", "level", level))
	var saved_qb: Variant = cfg.get_value("meta", "quickbar", quickbar)
	if saved_qb is Array:
		var q_arr: Array[String] = []
		for entry in saved_qb:
			q_arr.append(str(entry))
		if q_arr.size() == 8:
			quickbar = q_arr
	var wid := str(cfg.get_value("equipped", "weapon_id", ""))
	if wid.is_empty():
		weapon_slot.clear()
	else:
		var found := _find_item_by_id(wid)
		if not found.is_empty():
			weapon_slot = found
	var cid := str(cfg.get_value("equipped", "core_id", ""))
	if cid.is_empty():
		core_slot.clear()
	else:
		var found_c := _find_item_by_id(cid)
		if not found_c.is_empty():
			core_slot = found_c
	var aids: Variant = cfg.get_value("equipped", "attire_ids", [])
	if aids is Array and aids.size() == 5:
		for i in 5:
			var aid := str(aids[i])
			if aid.is_empty():
				attire_slots[i] = {}
			else:
				var found_a := _find_item_by_id(aid)
				if not found_a.is_empty():
					attire_slots[i] = found_a
	return true


func _find_item_by_id(item_id: String) -> Dictionary:
	for item in inventory_items:
		if str(item.get("id", "")) == item_id:
			return item.duplicate(true)
	return {}


static func _has_prop(obj: Object, prop_name: String) -> bool:
	for info in obj.get_property_list():
		if str(info.get("name", "")) == prop_name:
			return true
	return false
