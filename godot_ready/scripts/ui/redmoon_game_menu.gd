extends CanvasLayer

signal menu_opened
signal menu_closed
signal tab_changed(tab_name: String)
signal slot_selected(category: String, index: int, item_data: Dictionary)
signal item_used(item_data: Dictionary)
signal item_equipped(item_data: Dictionary, category: String)
signal skill_selected(skill_data: Dictionary)

enum BackgroundMode {
	LIVE_3D_STAGE = 0,
	TRANSPARENT_OVERLAY = 1,
	STATIC_TEXTURE = 2,
}

enum PromptMode {
	AUTO = 0,
	GAMEPAD = 1,
	KEYBOARD = 2,
}

const TAB_NAMES: Array[String] = ["CHARACTER", "MAP", "INVENTORY", "SKILLS"]
const ATTR_KEYS: Array[String] = ["health", "energy", "stamina", "damage", "defense"]
const COLOR_TAB_ACTIVE := Color(0.99, 0.88, 0.65, 1.0)
const COLOR_TAB_INACTIVE := Color(0.76, 0.75, 0.71, 0.76)
const DEFAULT_BACKDROP_TEX: Texture2D = preload("res://assets/ui/game_menu/menu_backdrop_luna_crossing.png")
const ICON_WAND_GAIA: Texture2D = preload("res://assets/ui/game_menu/icons/wand_of_gaia_icon.png")
const ICON_WAND_CORE: Texture2D = preload("res://assets/ui/game_menu/icons/wand_core_icon.png")
const ICON_ATTIRE_HEAD: Texture2D = preload("res://assets/ui/game_menu/icons/attire_head_icon.png")
const ICON_ATTIRE_OUTFIT: Texture2D = preload("res://assets/ui/game_menu/icons/attire_outfit_icon.png")
const ICON_ATTIRE_HANDS: Texture2D = preload("res://assets/ui/game_menu/icons/attire_hands_icon.png")
const ICON_ATTIRE_LEGS: Texture2D = preload("res://assets/ui/game_menu/icons/attire_legs_icon.png")
const ICON_ATTIRE_BOOTS: Texture2D = preload("res://assets/ui/game_menu/icons/attire_boots_icon.png")

const DEFAULT_SKILLS: Array[Dictionary] = [
	{
		"id": "strike",
		"name": "STRIKE",
		"category": "MELEE / CORE",
		"energy_cost": 0,
		"stamina_cost": 12,
		"cooldown": 0.7,
		"description": "Measured close-quarters weapon strike that closes distance and maintains combat rhythm.",
	},
	{
		"id": "pulse",
		"name": "PULSE",
		"category": "RANGED / ARCANA",
		"energy_cost": 18,
		"stamina_cost": 0,
		"cooldown": 2.4,
		"description": "Releases a concentrated energy bolt forward along the aiming vector.",
	},
	{
		"id": "gaia",
		"name": "WAND OF GAIA",
		"category": "RELIC / RANGED",
		"energy_cost": 26,
		"stamina_cost": 0,
		"cooldown": 3.5,
		"description": "Channels the Wand of Gaia orb into a focused projectile that strikes distant foes.",
	},
	{
		"id": "guard",
		"name": "GUARD",
		"category": "DEFENSE",
		"energy_cost": 10,
		"stamina_cost": 18,
		"cooldown": 1.6,
		"description": "Raises a brief defensive stance reducing incoming damage and stabilizing posture.",
	},
	{
		"id": "storm_riff",
		"name": "STORM RIFF",
		"category": "BURST / AOE",
		"energy_cost": 35,
		"stamina_cost": 10,
		"cooldown": 8.0,
		"description": "Unleashes repeated crackling arcs around the caster, disrupting nearby enemies.",
	},
	{
		"id": "basic_skill",
		"name": "BASIC SKILL",
		"category": "CONCEPT / ARCANA",
		"energy_cost": 20,
		"stamina_cost": 0,
		"cooldown": 3.0,
		"description": "Suspends the equipped weapon and gathers an orange-and-green energy sphere before launching.",
	},
]

@export var brand_title: String = "REDMOON"
@export var location_subtitle: String = "LUNA CROSSING"
@export var background_mode: BackgroundMode = BackgroundMode.STATIC_TEXTURE
@export var backdrop_texture: Texture2D
@export var composite_3d_character_over_backdrop: bool = true
@export var map_texture: Texture2D
@export var character_preview_scene: PackedScene
@export var prompt_mode: PromptMode = PromptMode.AUTO
@export var start_open: bool = true
@export var auto_bind_player: bool = true
@export var player_node_path: NodePath
@export var pause_tree_when_open: bool = false
@export var toggle_action: StringName = &"ui_cancel"
@export var drag_rotate_sensitivity: float = 0.01
@export var dais_idle_spin: bool = true
@export var dais_spin_speed: float = 0.55
@export var dais_spin_damping: float = 10.0

const EquipmentSlotScene: PackedScene = preload("res://scenes/ui/components/equipment_slot.tscn")

var _is_open: bool = false
var _active_tab_index: int = 0
var _tab_tween: Tween
var _previous_pause_state: bool = false
var _previous_mouse_mode: int = Input.MOUSE_MODE_VISIBLE
var _using_gamepad: bool = true
var _is_dragging_stage: bool = false
var _last_drag_x: float = 0.0
var _dais_yaw: float = 0.0
var _dais_target_yaw: float = 0.0
var _dais_drag_velocity: float = 0.0
var _bound_player: Node = null
var _selected_slot: Button = null
var _inventory_items: Array[Dictionary] = []
var _inventory_filter: String = "ALL"
var _selected_inventory_item: Dictionary = {}
var _inventory_slots: Array[Button] = []
var _skills_data: Array[Dictionary] = []
var _selected_skill_data: Dictionary = {}
var _skill_buttons: Array[Button] = []

@onready var _menu_root: Control = $MenuRoot
@onready var _stage_viewport_container: SubViewportContainer = $MenuRoot/BackdropLayer/StageViewportContainer
@onready var _stage_viewport: SubViewport = $MenuRoot/BackdropLayer/StageViewportContainer/StageViewport
@onready var _stage_node: Node = $MenuRoot/BackdropLayer/StageViewportContainer/StageViewport/MenuPedestalStage
@onready var _backdrop_rect: TextureRect = $MenuRoot/BackdropLayer/BackdropTextureRect
@onready var _edge_vignette: ColorRect = $MenuRoot/BackdropLayer/EdgeVignette
@onready var _drag_rotate_area: Control = $MenuRoot/DragRotateArea

@onready var _brand_label: Label = $MenuRoot/HeaderBar/TitleRow/BrandLabel
@onready var _location_label: Label = $MenuRoot/HeaderBar/TitleRow/LocationLabel

@onready var _tab_buttons: Array[Button] = [
	$MenuRoot/TabBar/TabsRow/TabCharacter,
	$MenuRoot/TabBar/TabsRow/TabMap,
	$MenuRoot/TabBar/TabsRow/TabInventory,
	$MenuRoot/TabBar/TabsRow/TabSkills,
]
@onready var _active_tab_indicator: ColorRect = $MenuRoot/TabBar/ActiveTabIndicator

@onready var _pages: Array[Control] = [
	$MenuRoot/ContentArea/CharacterPage,
	$MenuRoot/ContentArea/MapPage,
	$MenuRoot/ContentArea/InventoryPage,
	$MenuRoot/ContentArea/SkillsPage,
]

@onready var _level_label: Label = $MenuRoot/ContentArea/CharacterPage/LeftPanel/Layout/AttributesHeaderRow/LevelLabel
@onready var _attr_values: Dictionary = {
	"health": $MenuRoot/ContentArea/CharacterPage/LeftPanel/Layout/RowHealth/Value,
	"energy": $MenuRoot/ContentArea/CharacterPage/LeftPanel/Layout/RowEnergy/Value,
	"stamina": $MenuRoot/ContentArea/CharacterPage/LeftPanel/Layout/RowStamina/Value,
	"damage": $MenuRoot/ContentArea/CharacterPage/LeftPanel/Layout/RowDamage/Value,
	"defense": $MenuRoot/ContentArea/CharacterPage/LeftPanel/Layout/RowDefense/Value,
}

@onready var _attire_slots: Array[Button] = [
	$MenuRoot/ContentArea/CharacterPage/LeftPanel/Layout/AttireSlotsRow/AttireSlot0,
	$MenuRoot/ContentArea/CharacterPage/LeftPanel/Layout/AttireSlotsRow/AttireSlot1,
	$MenuRoot/ContentArea/CharacterPage/LeftPanel/Layout/AttireSlotsRow/AttireSlot2,
	$MenuRoot/ContentArea/CharacterPage/LeftPanel/Layout/AttireSlotsRow/AttireSlot3,
	$MenuRoot/ContentArea/CharacterPage/LeftPanel/Layout/AttireSlotsRow/AttireSlot4,
]
@onready var _weapon_slot: Button = $MenuRoot/ContentArea/CharacterPage/RightPanel/Layout/WeaponCenter/WeaponSlot
@onready var _core_slot: Button = $MenuRoot/ContentArea/CharacterPage/RightPanel/Layout/CoreCenter/CoreSlot

@onready var _map_texture_rect: TextureRect = $MenuRoot/ContentArea/MapPage/MapFrame/MapContent/MapTextureRect
@onready var _map_placeholder: Label = $MenuRoot/ContentArea/MapPage/MapFrame/MapContent/MapPlaceholder
@onready var _map_zone_value: Label = $MenuRoot/ContentArea/MapPage/MapSidebar/Layout/CurrentZoneValue
@onready var _map_objective_value: Label = $MenuRoot/ContentArea/MapPage/MapSidebar/Layout/ObjectiveValue
@onready var _map_locations_list: VBoxContainer = $MenuRoot/ContentArea/MapPage/MapSidebar/Layout/LocationsList

@onready var _inv_grid: GridContainer = $MenuRoot/ContentArea/InventoryPage/InventoryLeft/Layout/GridScroll/InventoryGrid
@onready var _inv_filter_all: Button = $MenuRoot/ContentArea/InventoryPage/InventoryLeft/Layout/FilterRow/FilterAll
@onready var _inv_filter_consumables: Button = $MenuRoot/ContentArea/InventoryPage/InventoryLeft/Layout/FilterRow/FilterConsumables
@onready var _inv_filter_gear: Button = $MenuRoot/ContentArea/InventoryPage/InventoryLeft/Layout/FilterRow/FilterGear
@onready var _inv_filter_materials: Button = $MenuRoot/ContentArea/InventoryPage/InventoryLeft/Layout/FilterRow/FilterMaterials
@onready var _inv_detail_name: Label = $MenuRoot/ContentArea/InventoryPage/InventoryRight/Layout/DetailName
@onready var _inv_detail_category: Label = $MenuRoot/ContentArea/InventoryPage/InventoryRight/Layout/DetailCategory
@onready var _inv_detail_qty: Label = $MenuRoot/ContentArea/InventoryPage/InventoryRight/Layout/DetailQty
@onready var _inv_detail_desc: Label = $MenuRoot/ContentArea/InventoryPage/InventoryRight/Layout/DetailDesc
@onready var _inv_use_button: Button = $MenuRoot/ContentArea/InventoryPage/InventoryRight/Layout/ActionRow/UseButton
@onready var _inv_equip_button: Button = $MenuRoot/ContentArea/InventoryPage/InventoryRight/Layout/ActionRow/EquipButton

@onready var _skills_list: VBoxContainer = $MenuRoot/ContentArea/SkillsPage/SkillsLeft/Layout/SkillsScroll/SkillsList
@onready var _skill_detail_name: Label = $MenuRoot/ContentArea/SkillsPage/SkillsRight/Layout/SkillName
@onready var _skill_detail_category: Label = $MenuRoot/ContentArea/SkillsPage/SkillsRight/Layout/SkillCategory
@onready var _skill_detail_stats: Label = $MenuRoot/ContentArea/SkillsPage/SkillsRight/Layout/SkillStats
@onready var _skill_detail_desc: Label = $MenuRoot/ContentArea/SkillsPage/SkillsRight/Layout/SkillDesc
@onready var _skill_select_button: Button = $MenuRoot/ContentArea/SkillsPage/SkillsRight/Layout/SelectSkillButton

@onready var _prev_badge_label: Label = $MenuRoot/FooterBar/PromptBar/PrevTabBadge/Label
@onready var _next_badge_label: Label = $MenuRoot/FooterBar/PromptBar/NextTabBadge/Label
@onready var _close_badge_label: Label = $MenuRoot/FooterBar/PromptBar/CloseButtonPrompt/Row/CloseBadge/Label
@onready var _close_button: Button = $MenuRoot/FooterBar/PromptBar/CloseButtonPrompt


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_brand_label.text = brand_title.to_upper()
	_location_label.text = location_subtitle.to_upper()
	_apply_background_mode()
	_apply_map_texture()
	_apply_prompt_badges()
	_connect_tab_buttons()
	_connect_equipment_slots()
	_build_inventory_grid()
	_connect_inventory_controls()
	_skills_data = DEFAULT_SKILLS.duplicate(true)
	_rebuild_skills_list()
	_skill_select_button.pressed.connect(_on_select_skill_pressed)
	_close_button.pressed.connect(close_menu)
	_drag_rotate_area.gui_input.connect(_on_drag_rotate_gui_input)
	get_viewport().size_changed.connect(_sync_indicator_deferred)

	if character_preview_scene != null:
		set_character_scene(character_preview_scene)

	if auto_bind_player:
		_try_bind_player()

	_apply_default_level_500_loadout()
	set_active_tab(0, false)
	call_deferred("_sync_indicator_immediate")

	if start_open:
		_is_open = true
		_menu_root.visible = true
		_refresh_from_player_if_bound()
	else:
		_is_open = false
		_menu_root.visible = false


func _apply_default_level_500_loadout() -> void:
	if is_instance_valid(_level_label):
		_level_label.text = "LV. 500"
	set_attributes({
		"health": "7,480",
		"energy": "3,790",
		"stamina": "1,250",
		"damage": "2,184",
		"defense": "1,640",
	})
	set_attire_slot(0, {"name": "Lunar Circlet", "badge": "500", "category": "GEAR", "equip_slot": "attire", "slot_index": 0, "icon": ICON_ATTIRE_HEAD, "description": "Lv. 500 Headgear (+260 DEF, +220 HP). Focuses nocturnal lunar resonance."})
	set_attire_slot(1, {"name": "Thornmoon Bodice", "badge": "500", "category": "GEAR", "equip_slot": "attire", "slot_index": 1, "icon": ICON_ATTIRE_OUTFIT, "description": "Lv. 500 Outfit (+480 DEF, +480 HP). Tailored armor-weave worn in Luna Crossing."})
	set_attire_slot(2, {"name": "Gaia Bracers", "badge": "500", "category": "GEAR", "equip_slot": "attire", "slot_index": 2, "icon": ICON_ATTIRE_HANDS, "description": "Lv. 500 Bracers (+280 DEF, +240 STAM). Stabilizes staff grip during high-energy casts."})
	set_attire_slot(3, {"name": "Thornmoon Belt & Skirt", "badge": "500", "category": "GEAR", "equip_slot": "attire", "slot_index": 3, "icon": ICON_ATTIRE_LEGS, "description": "Lv. 500 Legs (+340 DEF, +342 HP). Reinforced filigree waist belt and pleated panels."})
	set_attire_slot(4, {"name": "Basalt Strider Boots", "badge": "500", "category": "GEAR", "equip_slot": "attire", "slot_index": 4, "icon": ICON_ATTIRE_BOOTS, "description": "Lv. 500 Boots (+280 DEF, +300 STAM). Grounded treads etched with levitation runes."})
	set_weapon_slot({"name": "Wand of Gaia", "badge": "LV 500", "category": "GEAR", "equip_slot": "weapon", "icon": ICON_WAND_GAIA, "description": "Relic emerald crystal staff (+520 DMG). Channels Gaia energy for levitation and arcane volleys."})
	set_core_slot({"name": "Wand Core", "badge": "LV 400", "category": "GEAR", "equip_slot": "core", "icon": ICON_WAND_CORE, "description": "Level 400 radiant emerald-and-gold Gaia core (+650 DMG, +1,200 Energy)."})


func _process(delta: float) -> void:
	if not _is_open:
		return
	if not _is_dragging_stage:
		if absf(_dais_drag_velocity) > 0.01:
			_dais_target_yaw += _dais_drag_velocity * delta
			_dais_drag_velocity *= pow(0.08, delta)
		else:
			_dais_drag_velocity = 0.0
		if dais_idle_spin:
			_dais_target_yaw += dais_spin_speed * delta
	if not is_equal_approx(_dais_yaw, _dais_target_yaw):
		var weight := clampf(delta * dais_spin_damping, 0.0, 1.0)
		_dais_yaw = lerpf(_dais_yaw, _dais_target_yaw, weight)
		if absf(_dais_yaw - _dais_target_yaw) < 0.0004:
			_dais_yaw = _dais_target_yaw
		if _backdrop_rect != null and _backdrop_rect.material is ShaderMaterial:
			(_backdrop_rect.material as ShaderMaterial).set_shader_parameter("dais_yaw", _dais_yaw)
		if _stage_node != null and _stage_node.has_method("set_dais_yaw"):
			_stage_node.call("set_dais_yaw", _dais_yaw)


func _unhandled_input(event: InputEvent) -> void:
	if prompt_mode == PromptMode.AUTO:
		if event is InputEventJoypadButton or event is InputEventJoypadMotion:
			if not _using_gamepad:
				_using_gamepad = true
				_apply_prompt_badges()
		elif event is InputEventKey:
			if _using_gamepad:
				_using_gamepad = false
				_apply_prompt_badges()

	if not _is_open:
		if InputMap.has_action(&"ui_menu") and event.is_action_pressed(&"ui_menu"):
			open_menu()
			get_viewport().set_input_as_handled()
		return

	if event is InputEventJoypadButton and event.pressed:
		if event.button_index == JOY_BUTTON_LEFT_SHOULDER:
			_cycle_tab(-1)
			get_viewport().set_input_as_handled()
			return
		elif event.button_index == JOY_BUTTON_RIGHT_SHOULDER:
			_cycle_tab(1)
			get_viewport().set_input_as_handled()
			return
		elif event.button_index == JOY_BUTTON_B:
			close_menu()
			get_viewport().set_input_as_handled()
			return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_Q:
			_cycle_tab(-1)
			get_viewport().set_input_as_handled()
			return
		elif event.keycode == KEY_E:
			_cycle_tab(1)
			get_viewport().set_input_as_handled()
			return
		elif event.keycode == KEY_TAB:
			_cycle_tab(-1 if event.shift_pressed else 1)
			get_viewport().set_input_as_handled()
			return
		elif event.keycode == KEY_ESCAPE:
			close_menu()
			get_viewport().set_input_as_handled()
			return
		elif event.keycode == KEY_SPACE:
			set_dais_idle_spin(not dais_idle_spin)
			get_viewport().set_input_as_handled()
			return

	if not toggle_action.is_empty() and InputMap.has_action(toggle_action) and event.is_action_pressed(toggle_action):
		close_menu()
		get_viewport().set_input_as_handled()


# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------

func open_menu(tab_index: int = -1) -> void:
	if tab_index >= 0:
		set_active_tab(tab_index, false)
	if _is_open:
		return
	_is_open = true
	_previous_pause_state = get_tree().paused
	_previous_mouse_mode = Input.mouse_mode
	if pause_tree_when_open:
		get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_menu_root.visible = true
	_refresh_from_player_if_bound()
	call_deferred("_sync_indicator_immediate")
	menu_opened.emit()


func close_menu() -> void:
	if not _is_open:
		return
	_is_open = false
	_is_dragging_stage = false
	_menu_root.visible = false
	if pause_tree_when_open:
		get_tree().paused = _previous_pause_state
	Input.mouse_mode = _previous_mouse_mode
	menu_closed.emit()


func toggle_menu() -> void:
	if _is_open:
		close_menu()
	else:
		open_menu()


func is_menu_open() -> bool:
	return _is_open


func set_location_subtitle(subtitle: String) -> void:
	location_subtitle = subtitle
	if is_node_ready():
		_location_label.text = subtitle.to_upper()


func set_active_tab(index: int, animate: bool = true) -> void:
	var clamped := posmod(index, TAB_NAMES.size())
	_active_tab_index = clamped

	for i in _pages.size():
		_pages[i].visible = (i == clamped)

	for i in _tab_buttons.size():
		var btn := _tab_buttons[i]
		var color := COLOR_TAB_ACTIVE if i == clamped else COLOR_TAB_INACTIVE
		btn.add_theme_color_override("font_color", color)
		btn.add_theme_color_override("font_hover_color", COLOR_TAB_ACTIVE)
		btn.add_theme_color_override("font_focus_color", COLOR_TAB_ACTIVE)
		btn.add_theme_color_override("font_pressed_color", COLOR_TAB_ACTIVE)

	_drag_rotate_area.visible = (clamped == 0 and background_mode != BackgroundMode.TRANSPARENT_OVERLAY)
	_stage_viewport_container.visible = (clamped == 0 and (background_mode == BackgroundMode.LIVE_3D_STAGE or (background_mode == BackgroundMode.STATIC_TEXTURE and composite_3d_character_over_backdrop)))
	_move_tab_indicator(clamped, animate)
	tab_changed.emit(TAB_NAMES[clamped])


func set_attributes(stats: Dictionary) -> void:
	for key in ATTR_KEYS:
		var lbl := _attr_values.get(key) as Label
		if lbl == null:
			continue
		if stats.has(key) and stats[key] != null:
			var val := str(stats[key])
			lbl.text = "—" if val.is_empty() else val
		else:
			lbl.text = "—"


func clear_attributes() -> void:
	set_attributes({})


func set_attire_slot(index: int, item_data: Dictionary) -> void:
	if index < 0 or index >= _attire_slots.size():
		return
	_attire_slots[index].call("set_item", item_data)


func clear_attire_slot(index: int) -> void:
	if index < 0 or index >= _attire_slots.size():
		return
	_attire_slots[index].call("clear_item")


func set_weapon_slot(item_data: Dictionary) -> void:
	_weapon_slot.call("set_item", item_data)


func set_core_slot(item_data: Dictionary) -> void:
	_core_slot.call("set_item", item_data)


func set_inventory_items(items: Array[Dictionary]) -> void:
	_inventory_items = items.duplicate(true)
	_refresh_inventory_grid()


func set_skills(skills: Array[Dictionary]) -> void:
	_skills_data = skills.duplicate(true)
	_rebuild_skills_list()


func set_map_info(zone_name: String, objective_text: String, locations: Array[String] = []) -> void:
	_map_zone_value.text = zone_name.to_upper()
	_map_objective_value.text = objective_text
	for child in _map_locations_list.get_children():
		child.queue_free()
	var loc_list := locations
	if loc_list.is_empty():
		loc_list = ["CENTRAL PLAZA", "ROOT MONOLITH", "VAULT BANK", "HARBOR PIERS", "LUNA CLINIC"]
	for loc in loc_list:
		var lbl := Label.new()
		lbl.text = loc.to_upper()
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", Color(0.84, 0.82, 0.77, 0.88))
		_map_locations_list.add_child(lbl)


func set_character_scene(scene: PackedScene) -> void:
	if _stage_node != null and _stage_node.has_method("set_character_scene"):
		_stage_node.call("set_character_scene", scene)


func set_dais_idle_spin(enabled: bool) -> void:
	dais_idle_spin = enabled
	if _stage_node != null and _stage_node.has_method("set_idle_turntable"):
		_stage_node.call("set_idle_turntable", enabled)


func bind_player(player: Node) -> void:
	_bound_player = player
	_refresh_from_player_if_bound()


# ---------------------------------------------------------------------------
# Internal Setup
# ---------------------------------------------------------------------------

func _apply_background_mode() -> void:
	match background_mode:
		BackgroundMode.LIVE_3D_STAGE:
			_backdrop_rect.visible = false
			_stage_viewport.transparent_bg = false
			_stage_viewport_container.visible = true
			if _stage_node != null and _stage_node.has_method("set_character_only_mode"):
				_stage_node.call("set_character_only_mode", false)
			_edge_vignette.visible = true
		BackgroundMode.TRANSPARENT_OVERLAY:
			_stage_viewport_container.visible = false
			_backdrop_rect.visible = false
			_edge_vignette.visible = true
		BackgroundMode.STATIC_TEXTURE:
			_backdrop_rect.visible = true
			_backdrop_rect.texture = backdrop_texture if backdrop_texture != null else DEFAULT_BACKDROP_TEX
			if composite_3d_character_over_backdrop:
				_stage_viewport.transparent_bg = true
				_stage_viewport_container.visible = true
				if _stage_node != null and _stage_node.has_method("set_character_only_mode"):
					_stage_node.call("set_character_only_mode", true)
			else:
				_stage_viewport_container.visible = false
			_edge_vignette.visible = false


func _apply_map_texture() -> void:
	if map_texture != null:
		_map_texture_rect.texture = map_texture
		_map_texture_rect.visible = true
		_map_placeholder.visible = false
	else:
		_map_texture_rect.visible = false
		_map_placeholder.visible = true


func _apply_prompt_badges() -> void:
	var show_gamepad := _using_gamepad
	if prompt_mode == PromptMode.GAMEPAD:
		show_gamepad = true
	elif prompt_mode == PromptMode.KEYBOARD:
		show_gamepad = false

	if show_gamepad:
		_prev_badge_label.text = "LB"
		_next_badge_label.text = "RB"
		_close_badge_label.text = "B"
	else:
		_prev_badge_label.text = "Q"
		_next_badge_label.text = "E"
		_close_badge_label.text = "ESC"


func _connect_tab_buttons() -> void:
	for i in _tab_buttons.size():
		_tab_buttons[i].pressed.connect(_on_tab_button_pressed.bind(i))


func _connect_equipment_slots() -> void:
	for slot in _attire_slots:
		slot.slot_clicked.connect(_on_equipment_slot_clicked)
	_weapon_slot.slot_clicked.connect(_on_equipment_slot_clicked)
	_core_slot.slot_clicked.connect(_on_equipment_slot_clicked)


func _build_inventory_grid() -> void:
	for child in _inv_grid.get_children():
		child.queue_free()
	_inventory_slots.clear()
	for i in 24:
		var slot := EquipmentSlotScene.instantiate() as Button
		slot.custom_minimum_size = Vector2(68, 68)
		slot.set("slot_category", "inventory")
		slot.set("slot_index", i)
		slot.set("slot_title", "Slot %d" % (i + 1))
		slot.slot_clicked.connect(_on_inventory_slot_clicked)
		_inv_grid.add_child(slot)
		_inventory_slots.append(slot)
	_refresh_inventory_grid()


func _connect_inventory_controls() -> void:
	_inv_filter_all.pressed.connect(_set_inventory_filter.bind("ALL"))
	_inv_filter_consumables.pressed.connect(_set_inventory_filter.bind("CONSUMABLES"))
	_inv_filter_gear.pressed.connect(_set_inventory_filter.bind("GEAR"))
	_inv_filter_materials.pressed.connect(_set_inventory_filter.bind("MATERIALS"))
	_inv_use_button.pressed.connect(_on_use_item_pressed)
	_inv_equip_button.pressed.connect(_on_equip_item_pressed)
	_update_inventory_filter_styles()


func _set_inventory_filter(filter_name: String) -> void:
	_inventory_filter = filter_name
	_update_inventory_filter_styles()
	_refresh_inventory_grid()


func _update_inventory_filter_styles() -> void:
	var filters := {
		"ALL": _inv_filter_all,
		"CONSUMABLES": _inv_filter_consumables,
		"GEAR": _inv_filter_gear,
		"MATERIALS": _inv_filter_materials,
	}
	for key in filters.keys():
		var btn := filters[key] as Button
		var active := (key == _inventory_filter)
		btn.add_theme_color_override("font_color", COLOR_TAB_ACTIVE if active else COLOR_TAB_INACTIVE)


func _refresh_inventory_grid() -> void:
	var filtered: Array[Dictionary] = []
	for item in _inventory_items:
		var cat := str(item.get("category", "MATERIALS")).to_upper()
		if _inventory_filter == "ALL" or cat == _inventory_filter:
			filtered.append(item)

	for i in _inventory_slots.size():
		var slot := _inventory_slots[i]
		slot.call("set_selected", false)
		if i < filtered.size():
			slot.call("set_item", filtered[i])
		else:
			slot.call("clear_item")

	_selected_inventory_item.clear()
	_update_inventory_details()


func _update_inventory_details() -> void:
	if _selected_inventory_item.is_empty():
		_inv_detail_name.text = "NO ITEM SELECTED"
		_inv_detail_category.text = "—"
		_inv_detail_qty.text = ""
		_inv_detail_desc.text = "Select an item slot to inspect details, consume supplies, or equip gear."
		_inv_use_button.disabled = true
		_inv_equip_button.disabled = true
		return

	_inv_detail_name.text = str(_selected_inventory_item.get("name", "ITEM")).to_upper()
	_inv_detail_category.text = str(_selected_inventory_item.get("category", "MISC")).to_upper()
	var qty := int(_selected_inventory_item.get("quantity", 1))
	_inv_detail_qty.text = "QTY  %d" % qty
	_inv_detail_desc.text = str(_selected_inventory_item.get("description", ""))
	var cat := str(_selected_inventory_item.get("category", "")).to_upper()
	_inv_use_button.disabled = not (cat == "CONSUMABLES" or bool(_selected_inventory_item.get("usable", false)))
	_inv_equip_button.disabled = not (cat == "GEAR" or _selected_inventory_item.has("equip_slot"))


func _rebuild_skills_list() -> void:
	for child in _skills_list.get_children():
		child.queue_free()
	_skill_buttons.clear()

	for i in _skills_data.size():
		var data := _skills_data[i]
		var btn := Button.new()
		btn.text = str(data.get("name", "SKILL")).to_upper()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 42)
		btn.focus_mode = Control.FOCUS_ALL
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.pressed.connect(_on_skill_row_pressed.bind(i))
		_skills_list.add_child(btn)
		_skill_buttons.append(btn)

	if not _skills_data.is_empty():
		_on_skill_row_pressed(0)


func _on_skill_row_pressed(index: int) -> void:
	if index < 0 or index >= _skills_data.size():
		return
	_selected_skill_data = _skills_data[index]
	for i in _skill_buttons.size():
		var active := (i == index)
		_skill_buttons[i].add_theme_color_override("font_color", COLOR_TAB_ACTIVE if active else COLOR_TAB_INACTIVE)

	_skill_detail_name.text = str(_selected_skill_data.get("name", "SKILL")).to_upper()
	_skill_detail_category.text = str(_selected_skill_data.get("category", "")).to_upper()
	var e_cost := int(_selected_skill_data.get("energy_cost", 0))
	var s_cost := int(_selected_skill_data.get("stamina_cost", 0))
	var cd := float(_selected_skill_data.get("cooldown", 0.0))
	_skill_detail_stats.text = "ENERGY %d   /   STAMINA %d   /   CD %.1fs" % [e_cost, s_cost, cd]
	_skill_detail_desc.text = str(_selected_skill_data.get("description", ""))
	_skill_select_button.disabled = false


func _on_select_skill_pressed() -> void:
	if _selected_skill_data.is_empty():
		return
	if _bound_player != null and is_instance_valid(_bound_player):
		var sname := str(_selected_skill_data.get("name", ""))
		if _has_property(_bound_player, "selected_skill"):
			_bound_player.set("selected_skill", sname.capitalize())
	skill_selected.emit(_selected_skill_data.duplicate(true))


# ---------------------------------------------------------------------------
# Tab Indicator Positioning & Transitions
# ---------------------------------------------------------------------------

func _cycle_tab(step: int) -> void:
	set_active_tab(_active_tab_index + step, true)


func _on_tab_button_pressed(index: int) -> void:
	set_active_tab(index, true)


func _sync_indicator_deferred() -> void:
	call_deferred("_sync_indicator_immediate")


func _sync_indicator_immediate() -> void:
	_move_tab_indicator(_active_tab_index, false)


func _move_tab_indicator(index: int, animate: bool) -> void:
	if index < 0 or index >= _tab_buttons.size():
		return
	var btn := _tab_buttons[index]
	var parent_rect := _active_tab_indicator.get_parent_control().get_global_rect()
	var btn_rect := btn.get_global_rect()
	if btn_rect.size.x <= 1.0:
		return

	var target_x := (btn_rect.position.x - parent_rect.position.x) - 10.0
	var target_w := btn_rect.size.x + 20.0

	if _tab_tween != null and _tab_tween.is_valid():
		_tab_tween.kill()

	if animate and is_inside_tree():
		_tab_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tab_tween.tween_property(_active_tab_indicator, "position:x", target_x, 0.22)
		_tab_tween.tween_property(_active_tab_indicator, "size:x", target_w, 0.22)
	else:
		_active_tab_indicator.position.x = target_x
		_active_tab_indicator.size.x = target_w


# ---------------------------------------------------------------------------
# Slot & Drag-to-Rotate Callbacks
# ---------------------------------------------------------------------------

func _on_equipment_slot_clicked(slot: Button) -> void:
	if _selected_slot != null and is_instance_valid(_selected_slot) and _selected_slot != slot:
		_selected_slot.call("set_selected", false)
	_selected_slot = slot
	slot.call("set_selected", true)
	slot_selected.emit(str(slot.get("slot_category")), int(slot.get("slot_index")), slot.call("get_item"))


func _on_inventory_slot_clicked(slot: Button) -> void:
	for s in _inventory_slots:
		s.call("set_selected", s == slot)
	_selected_inventory_item = slot.call("get_item")
	_update_inventory_details()
	slot_selected.emit("inventory", int(slot.get("slot_index")), _selected_inventory_item.duplicate(true))


func _on_use_item_pressed() -> void:
	if _selected_inventory_item.is_empty():
		return
	if _bound_player != null and is_instance_valid(_bound_player):
		var item_name := str(_selected_inventory_item.get("name", ""))
		if item_name == "Food" and _bound_player.has_method("eat_food"):
			_bound_player.call("eat_food")
		elif item_name == "Mana Potion" and _bound_player.has_method("use_mana_potion"):
			_bound_player.call("use_mana_potion")
		_refresh_from_player_if_bound()
	item_used.emit(_selected_inventory_item.duplicate(true))


func _on_equip_item_pressed() -> void:
	if _selected_inventory_item.is_empty():
		return
	var equip_slot := str(_selected_inventory_item.get("equip_slot", "weapon"))
	if equip_slot == "weapon":
		set_weapon_slot(_selected_inventory_item)
		if _bound_player != null and is_instance_valid(_bound_player) and _bound_player.has_method("set_weapon"):
			_bound_player.call("set_weapon", str(_selected_inventory_item.get("name", "")))
	elif equip_slot == "core":
		set_core_slot(_selected_inventory_item)
	elif equip_slot == "attire":
		set_attire_slot(int(_selected_inventory_item.get("slot_index", 1)), _selected_inventory_item)
	item_equipped.emit(_selected_inventory_item.duplicate(true), equip_slot)


func _on_drag_rotate_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_is_dragging_stage = event.pressed
		if event.pressed:
			_dais_drag_velocity = 0.0
		_last_drag_x = event.position.x
	elif event is InputEventMouseMotion and _is_dragging_stage:
		var dx: float = event.position.x - _last_drag_x
		_last_drag_x = event.position.x
		var delta_yaw := dx * drag_rotate_sensitivity * 1.4
		_dais_target_yaw += delta_yaw
		var dt := maxf(get_process_delta_time(), 0.008)
		_dais_drag_velocity = clampf(delta_yaw / dt, -6.0, 6.0)


# ---------------------------------------------------------------------------
# Optional Auto-Binding to REDMOON Player Node
# ---------------------------------------------------------------------------

func _try_bind_player() -> void:
	if not player_node_path.is_empty():
		var target := get_node_or_null(player_node_path)
		if target != null:
			_bound_player = target
			return
	var sibling := get_node_or_null("../Player")
	if sibling != null:
		_bound_player = sibling
		return
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		_bound_player = players[0]


func _refresh_from_player_if_bound() -> void:
	if _bound_player == null or not is_instance_valid(_bound_player):
		return

	var stats: Dictionary = {}
	if _has_property(_bound_player, "hp") and _has_property(_bound_player, "max_hp"):
		stats["health"] = "%d / %d" % [int(_bound_player.get("hp")), int(_bound_player.get("max_hp"))]
	if _has_property(_bound_player, "mp") and _has_property(_bound_player, "max_mp"):
		stats["energy"] = "%d / %d" % [int(_bound_player.get("mp")), int(_bound_player.get("max_mp"))]
	if _has_property(_bound_player, "sp") and _has_property(_bound_player, "max_sp"):
		stats["stamina"] = "%d / %d" % [int(round(float(_bound_player.get("sp")))), int(_bound_player.get("max_sp"))]
	if _has_property(_bound_player, "base_damage"):
		stats["damage"] = str(int(_bound_player.get("base_damage")))
	if _has_property(_bound_player, "dp"):
		stats["defense"] = str(int(round(float(_bound_player.get("dp")))))
	set_attributes(stats)

	if _has_property(_bound_player, "weapon_mode"):
		var weapon_name := str(_bound_player.get("weapon_mode"))
		if weapon_name != "Unequipped" and not weapon_name.is_empty():
			set_weapon_slot({"name": weapon_name, "category": "GEAR", "equip_slot": "weapon", "description": "Currently equipped weapon."})
		else:
			_weapon_slot.call("clear_item")

	if _has_property(_bound_player, "outfit_mode"):
		var outfit_name := str(_bound_player.get("outfit_mode"))
		if not outfit_name.is_empty():
			set_attire_slot(1, {"name": outfit_name, "category": "GEAR", "equip_slot": "attire", "slot_index": 1, "description": "Current outfit."})

	if _has_property(_bound_player, "current_zone"):
		var zone := str(_bound_player.get("current_zone"))
		var obj := str(_bound_player.get("main_quest_stage")) if _has_property(_bound_player, "main_quest_stage") else "EXPLORE LUNA CROSSING"
		set_map_info(zone, obj)
		set_location_subtitle(zone.split("—")[0].strip_edges())

	var items: Array[Dictionary] = []
	if _has_property(_bound_player, "food_count") and int(_bound_player.get("food_count")) > 0:
		items.append({
			"name": "Food",
			"category": "CONSUMABLES",
			"quantity": int(_bound_player.get("food_count")),
			"usable": true,
			"description": "Restores Health.",
		})
	if _has_property(_bound_player, "mana_potions") and int(_bound_player.get("mana_potions")) > 0:
		items.append({
			"name": "Mana Potion",
			"category": "CONSUMABLES",
			"quantity": int(_bound_player.get("mana_potions")),
			"usable": true,
			"description": "Restores Energy.",
		})
	if _has_property(_bound_player, "inventory"):
		var inv := _bound_player.get("inventory") as Dictionary
		if inv != null:
			for key in inv.keys():
				var qty := int(inv[key])
				if qty > 0:
					items.append({
						"name": str(key),
						"category": "MATERIALS",
						"quantity": qty,
						"description": "Salvaged resource from Luna Crossing.",
					})
	set_inventory_items(items)


func _has_property(obj: Object, prop_name: String) -> bool:
	for info in obj.get_property_list():
		if str(info.get("name", "")) == prop_name:
			return true
	return false
