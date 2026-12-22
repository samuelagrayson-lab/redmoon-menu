extends Node3D

@export var idle_turntable: bool = true
@export var idle_rotation_speed: float = 0.55
@export var rotation_damping: float = 10.0
@export var target_character_height: float = 1.70
@export var character_facing_yaw_deg: float = 0.0
@export var hover_enabled: bool = true
@export var hover_height: float = 0.28
@export var hover_amplitude: float = 0.055
@export var hover_speed: float = 1.65
@export var default_weapon_scene: PackedScene
@export var apply_floating_wand_pose: bool = true

var _target_yaw: float = 0.0
var _current_yaw: float = 0.0
var _mounted_node: Node3D = null
var _attached_wand: Node3D = null
var _base_mount_y: float = 0.15

@onready var spinning_dais: Node3D = $PedestalGroup/SpinningDais
@onready var character_mount: Node3D = $PedestalGroup/SpinningDais/CharacterMount
@onready var rim_light_front: OmniLight3D = $PedestalGroup/RimLightFront
@onready var rim_light_back: OmniLight3D = $PedestalGroup/RimLightBack
@onready var rim_light_left: OmniLight3D = $PedestalGroup/RimLightLeft
@onready var rim_light_right: OmniLight3D = $PedestalGroup/RimLightRight
@onready var amber_ring_mesh: MeshInstance3D = $PedestalGroup/SpinningDais/AmberGlowRing
@onready var pedestal_base: MeshInstance3D = $PedestalGroup/SpinningDais/PedestalBase
@onready var pedestal_top_rim: MeshInstance3D = $PedestalGroup/SpinningDais/PedestalTopRim
@onready var harbor_env: Node3D = $HarborEnvironment
@onready var world_env: WorldEnvironment = $WorldEnvironment

var _pulse_clock: float = 0.0
var _character_only_mode: bool = false


func _ready() -> void:
	if is_instance_valid(character_mount):
		_base_mount_y = character_mount.position.y


func _process(delta: float) -> void:
	if idle_turntable:
		_target_yaw += idle_rotation_speed * delta

	if not is_equal_approx(_current_yaw, _target_yaw):
		var weight := clampf(delta * rotation_damping, 0.0, 1.0)
		_current_yaw = lerpf(_current_yaw, _target_yaw, weight)
		if absf(_current_yaw - _target_yaw) < 0.0005:
			_current_yaw = _target_yaw
		if is_instance_valid(spinning_dais):
			spinning_dais.rotation.y = _current_yaw

	# Subtle living 360° amber pulse across all four dais rim lights.
	_pulse_clock += delta
	if hover_enabled and is_instance_valid(character_mount):
		character_mount.position.y = _base_mount_y + hover_height + sin(_pulse_clock * hover_speed) * hover_amplitude
	if not _character_only_mode:
		var pulse := sin(_pulse_clock * 1.4) * 0.16
		if is_instance_valid(rim_light_front):
			rim_light_front.light_energy = 2.4 + pulse
		if is_instance_valid(rim_light_back):
			rim_light_back.light_energy = 2.0 + pulse
		if is_instance_valid(rim_light_left):
			rim_light_left.light_energy = 2.0 + pulse
		if is_instance_valid(rim_light_right):
			rim_light_right.light_energy = 2.0 + pulse


func set_character_only_mode(enabled: bool) -> void:
	_character_only_mode = enabled
	if is_instance_valid(harbor_env):
		harbor_env.visible = not enabled
	if is_instance_valid(pedestal_base):
		pedestal_base.visible = not enabled
	if is_instance_valid(pedestal_top_rim):
		pedestal_top_rim.visible = not enabled
	if is_instance_valid(amber_ring_mesh):
		amber_ring_mesh.visible = not enabled
	if is_instance_valid(rim_light_front):
		rim_light_front.visible = not enabled
	if is_instance_valid(rim_light_back):
		rim_light_back.visible = not enabled
	if is_instance_valid(rim_light_left):
		rim_light_left.visible = not enabled
	if is_instance_valid(rim_light_right):
		rim_light_right.visible = not enabled
	if is_instance_valid(world_env):
		world_env.environment.background_mode = Environment.BG_CLEAR_COLOR if enabled else Environment.BG_SKY
		world_env.environment.fog_enabled = not enabled


func set_character_scene(scene: PackedScene) -> void:
	clear_character()
	if scene == null:
		return
	var instance := scene.instantiate()
	if instance is Node3D:
		set_character_node(instance as Node3D)
	else:
		instance.queue_free()


func set_character_node(node: Node3D) -> void:
	clear_character()
	if node == null:
		return
	_mounted_node = node
	character_mount.add_child(node)
	var applied_scale := _ground_mounted_node(node)
	if apply_floating_wand_pose:
		_apply_floating_pose_and_wand(node, applied_scale)
	reset_rotation()


func clear_character() -> void:
	if _attached_wand != null and is_instance_valid(_attached_wand):
		_attached_wand.queue_free()
	_attached_wand = null
	if _mounted_node != null and is_instance_valid(_mounted_node):
		_mounted_node.queue_free()
	_mounted_node = null


func set_equipped_weapon_visible(visible_state: bool) -> void:
	if _attached_wand != null and is_instance_valid(_attached_wand):
		_attached_wand.visible = visible_state


func rotate_character(delta_radians: float) -> void:
	_target_yaw += delta_radians


func set_dais_yaw(yaw_radians: float) -> void:
	_target_yaw = yaw_radians
	_current_yaw = yaw_radians
	if is_instance_valid(spinning_dais):
		spinning_dais.rotation.y = yaw_radians


func get_dais_yaw() -> float:
	return _current_yaw


func reset_rotation() -> void:
	_target_yaw = 0.0
	_current_yaw = 0.0
	if is_instance_valid(spinning_dais):
		spinning_dais.rotation.y = 0.0
	if is_instance_valid(character_mount):
		character_mount.rotation.y = 0.0


func set_idle_turntable(enabled: bool) -> void:
	idle_turntable = enabled


func get_character_mount() -> Node3D:
	return character_mount


func _ground_mounted_node(node: Node3D) -> float:
	node.position = Vector3.ZERO
	node.scale = Vector3.ONE
	node.rotation = Vector3(0.0, deg_to_rad(character_facing_yaw_deg), 0.0)
	var min_pt := Vector3(INF, INF, INF)
	var max_pt := Vector3(-INF, -INF, -INF)
	var found := false
	for child in node.find_children("*", "VisualInstance3D", true, false):
		var vi := child as VisualInstance3D
		var aabb := vi.get_aabb()
		if aabb.size.length_squared() <= 0.00001:
			continue
		var rel_transform := node.global_transform.affine_inverse() * vi.global_transform
		for corner_idx in 8:
			var local_corner := aabb.get_endpoint(corner_idx)
			var pt := rel_transform * local_corner
			min_pt = min_pt.min(pt)
			max_pt = max_pt.max(pt)
			found = true
	if not found or not is_finite(min_pt.y):
		return 1.0
	var current_height := max_pt.y - min_pt.y
	var s := 1.0
	if current_height > 0.01 and target_character_height > 0.01:
		s = target_character_height / current_height
		node.scale = Vector3(s, s, s)
	var center_x := (min_pt.x + max_pt.x) * 0.5
	var center_z := (min_pt.z + max_pt.z) * 0.5
	node.position = Vector3(-center_x * s, -min_pt.y * s, -center_z * s)
	return s


func _apply_floating_pose_and_wand(node: Node3D, model_scale: float) -> void:
	var skel := node.find_child("*", true, false) as Skeleton3D
	if skel == null:
		for c in node.find_children("*", "Skeleton3D", true, false):
			skel = c as Skeleton3D
			break
	if skel == null:
		return

	# Match Jasmine's graceful floating wand-holding pose (out of T-pose)
	_aim_skel_bone(skel, "bone_7", "bone_8", Vector3(0.56, -0.68, 0.47).normalized())
	_aim_skel_bone(skel, "bone_8", "bone_9", Vector3(0.32, 0.28, 0.90).normalized())
	_aim_skel_bone(skel, "bone_13", "bone_14", Vector3(0.05, 0.35, 0.93).normalized())
	_aim_skel_bone(skel, "bone_14", "bone_15", Vector3(-0.78, -0.58, 0.24).normalized())
	_aim_skel_bone(skel, "bone_10", "bone_11", Vector3(-0.65, 0.42, 0.63).normalized())
	_aim_skel_bone(skel, "bone_11", "bone_12", Vector3(-0.82, -0.35, -0.45).normalized())
	_aim_skel_bone(skel, "bone_17", "bone_18", Vector3(-0.46, -0.82, 0.16).normalized())
	_aim_skel_bone(skel, "bone_18", "bone_19", Vector3(-0.32, -0.56, 0.62).normalized())
	_aim_skel_bone(skel, "bone_26", "bone_27", Vector3(0.12, -0.84, 0.44).normalized())
	_aim_skel_bone(skel, "bone_27", "bone_28", Vector3(0.06, -0.84, -0.48).normalized())
	_aim_skel_bone(skel, "bone_30", "bone_31", Vector3(-0.08, -0.96, -0.10).normalized())
	_aim_skel_bone(skel, "bone_31", "bone_32", Vector3(-0.05, -0.92, -0.34).normalized())

	# Attach Wand of Gaia to right wrist (bone_9) at true 0.94 m scale with emerald crystal light
	if default_weapon_scene == null or skel.find_bone("bone_9") < 0:
		return
	var socket := BoneAttachment3D.new()
	socket.name = "GaiaWandSocket"
	socket.bone_name = "bone_9"
	skel.add_child(socket)

	var wand_inst := default_weapon_scene.instantiate() as Node3D
	if wand_inst == null:
		return
	var inv_s := 1.0 / maxf(model_scale, 0.001)
	wand_inst.scale = Vector3(inv_s, inv_s, inv_s)
	wand_inst.position = Vector3(0.0, 0.03 * inv_s, 0.015 * inv_s)

	# Compute exact upright world orientation inside bone_9 (matches Three.js preview)
	var hand_basis := skel.get_bone_global_pose(skel.find_bone("bone_9")).basis.orthonormalized()
	var desired_world := Basis.from_euler(Vector3(deg_to_rad(8.0), 0.0, deg_to_rad(-10.0)))
	wand_inst.basis = (hand_basis.inverse() * desired_world).scaled(Vector3(inv_s, inv_s, inv_s))

	var crystal_light := OmniLight3D.new()
	crystal_light.position = Vector3(0.0, 0.54, 0.04)
	crystal_light.light_color = Color(0.32, 0.96, 0.54, 1.0)
	crystal_light.light_energy = 0.52
	crystal_light.omni_range = 1.65
	crystal_light.omni_attenuation = 1.8
	wand_inst.add_child(crystal_light)

	socket.add_child(wand_inst)
	_attached_wand = wand_inst


func _aim_skel_bone(skel: Skeleton3D, bone_name: String, child_name: String, target_dir: Vector3) -> void:
	var b := skel.find_bone(bone_name)
	var c := skel.find_bone(child_name)
	if b < 0 or c < 0:
		return
	var pose := skel.get_bone_global_pose(b)
	var cur_dir := (skel.get_bone_global_pose(c).origin - pose.origin).normalized()
	if cur_dir.length_squared() < 0.25:
		return
	var turn := Quaternion(cur_dir, target_dir.normalized())
	pose.basis = Basis(turn) * pose.basis
	skel.set_bone_global_pose_override(b, pose, 1.0, true)
