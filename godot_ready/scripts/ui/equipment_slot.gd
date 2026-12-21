extends Button

signal slot_clicked(slot: Button)
signal slot_hovered(slot: Button)
signal slot_unhovered(slot: Button)

@export var slot_category: String = "attire"
@export var slot_index: int = 0
@export var slot_title: String = ""

const STYLE_NORMAL_BG := Color(0.04, 0.048, 0.064, 0.54)
const STYLE_NORMAL_BORDER := Color(0.75, 0.74, 0.7, 0.42)
const STYLE_HOVER_BG := Color(0.08, 0.075, 0.072, 0.74)
const STYLE_HOVER_BORDER := Color(0.96, 0.72, 0.34, 0.92)
const STYLE_SELECTED_BG := Color(0.11, 0.088, 0.062, 0.82)
const STYLE_SELECTED_BORDER := Color(1.0, 0.78, 0.38, 1.0)

var _item_data: Dictionary = {}
var _is_selected: bool = false
var _is_hovered: bool = false

var _style_normal: StyleBoxFlat
var _style_hover: StyleBoxFlat
var _style_selected: StyleBoxFlat

@onready var _inner_glow: ColorRect = $InnerGlow
@onready var _icon: TextureRect = $IconMargin/Icon
@onready var _fallback_label: Label = $FallbackLabel
@onready var _quantity_label: Label = $QuantityLabel


func _ready() -> void:
	_build_styles()
	pressed.connect(_on_pressed)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	focus_entered.connect(_on_focus_entered)
	focus_exited.connect(_on_focus_exited)
	_apply_visual_state()
	_refresh_item_display()


func _build_styles() -> void:
	_style_normal = StyleBoxFlat.new()
	_style_normal.bg_color = STYLE_NORMAL_BG
	_style_normal.border_color = STYLE_NORMAL_BORDER
	_style_normal.set_border_width_all(1)
	_style_normal.set_corner_radius_all(0)

	_style_hover = StyleBoxFlat.new()
	_style_hover.bg_color = STYLE_HOVER_BG
	_style_hover.border_color = STYLE_HOVER_BORDER
	_style_hover.set_border_width_all(1)
	_style_hover.set_corner_radius_all(0)

	_style_selected = StyleBoxFlat.new()
	_style_selected.bg_color = STYLE_SELECTED_BG
	_style_selected.border_color = STYLE_SELECTED_BORDER
	_style_selected.set_border_width_all(2)
	_style_selected.set_corner_radius_all(0)


func set_item(data: Dictionary) -> void:
	_item_data = data.duplicate(true)
	if is_node_ready():
		_refresh_item_display()


func clear_item() -> void:
	_item_data.clear()
	if is_node_ready():
		_refresh_item_display()


func get_item() -> Dictionary:
	return _item_data.duplicate(true)


func is_empty() -> bool:
	return _item_data.is_empty()


func set_selected(selected: bool) -> void:
	_is_selected = selected
	if is_node_ready():
		_apply_visual_state()


func _refresh_item_display() -> void:
	if _item_data.is_empty():
		_icon.texture = null
		_icon.visible = false
		_fallback_label.text = ""
		_fallback_label.visible = false
		_quantity_label.text = ""
		_quantity_label.visible = false
		tooltip_text = slot_title
		return

	var item_name := str(_item_data.get("name", ""))
	var item_desc := str(_item_data.get("description", ""))
	var qty := int(_item_data.get("quantity", 1))
	var icon_tex: Texture2D = _item_data.get("icon", null) as Texture2D

	if icon_tex != null:
		_icon.texture = icon_tex
		_icon.visible = true
		_fallback_label.visible = false
	else:
		_icon.texture = null
		_icon.visible = false
		var short_code := str(_item_data.get("short_name", ""))
		if short_code.is_empty():
			short_code = _make_short_code(item_name)
		_fallback_label.text = short_code
		_fallback_label.visible = not short_code.is_empty()

	var badge_text := str(_item_data.get("badge", ""))
	if not badge_text.is_empty():
		_quantity_label.text = badge_text
		_quantity_label.visible = true
	elif qty > 1:
		_quantity_label.text = str(qty)
		_quantity_label.visible = true
	else:
		_quantity_label.text = ""
		_quantity_label.visible = false

	if not item_desc.is_empty():
		tooltip_text = "%s\n%s" % [item_name, item_desc]
	elif not item_name.is_empty():
		tooltip_text = item_name
	else:
		tooltip_text = slot_title


func _make_short_code(item_name: String) -> String:
	var words := item_name.strip_edges().split(" ", false)
	if words.is_empty():
		return ""
	if words.size() == 1:
		return words[0].substr(0, min(4, words[0].length())).to_upper()
	var code := ""
	for w in words:
		if code.length() >= 3:
			break
		code += w.substr(0, 1).to_upper()
	return code


func _apply_visual_state() -> void:
	if _style_normal == null:
		return
	var active_style := _style_normal
	if _is_selected:
		active_style = _style_selected
	elif _is_hovered or has_focus():
		active_style = _style_hover

	add_theme_stylebox_override("normal", active_style)
	add_theme_stylebox_override("hover", _style_selected if _is_selected else _style_hover)
	add_theme_stylebox_override("pressed", _style_selected)
	add_theme_stylebox_override("focus", _style_selected if _is_selected else _style_hover)

	if _is_selected:
		_inner_glow.color = Color(1.0, 0.72, 0.3, 0.14)
		_inner_glow.visible = true
	elif _is_hovered or has_focus():
		_inner_glow.color = Color(1.0, 0.74, 0.36, 0.08)
		_inner_glow.visible = true
	else:
		_inner_glow.visible = false


func _on_pressed() -> void:
	slot_clicked.emit(self)


func _on_mouse_entered() -> void:
	_is_hovered = true
	_apply_visual_state()
	slot_hovered.emit(self)


func _on_mouse_exited() -> void:
	_is_hovered = false
	_apply_visual_state()
	slot_unhovered.emit(self)


func _on_focus_entered() -> void:
	_apply_visual_state()
	slot_hovered.emit(self)


func _on_focus_exited() -> void:
	_apply_visual_state()
	slot_unhovered.emit(self)
