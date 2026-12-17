extends Node3D

const SAVE_PATH := "user://frontier.save"
const SAVE_BACKUP_PATH := "user://frontier.save.bak"
const WORLD_HALF := 106.0

var rng := RandomNumberGenerator.new()
var player: CharacterBody3D
var player_visual: Node3D
var player_blade: MeshInstance3D
var player_left_leg: MeshInstance3D
var player_right_leg: MeshInstance3D
var player_left_arm: MeshInstance3D
var player_right_arm: MeshInstance3D
var player_torso: MeshInstance3D
var camera: Camera3D
var world_sun: DirectionalLight3D
var world_environment: Environment
var campfire_light: OmniLight3D
var campfire_flame: MeshInstance3D
var world_clock_label: Label
var world_hour := 9.0
var world_day := 1
var rain: CPUParticles3D
var stalker: Node3D
var soryn_companion: Node3D
var stalker_warning_ring: MeshInstance3D
var warden: Node3D
var warden_glow: MeshInstance3D
var boss_ring: MeshInstance3D
var ui_layer: CanvasLayer
var title_panel: Control
var dialogue_panel: PanelContainer
var dialogue_choices: VBoxContainer
var journal_panel: PanelContainer
var hud_objective: Label
var hud_hint: Label
var hud_message: Label
var hud_health: ProgressBar
var hud_stamina: ProgressBar
var hud_aether: ProgressBar
var hud_boss: ProgressBar
var hud_boss_name: Label
var player_name := "Wayfarer"
var player_hp := 100.0
var player_stamina := 100.0
var player_aether := 70.0
var player_hunger := 12.0
var player_thirst := 16.0
var player_xp := 0
var gold := 8
var tonics := 2
var rations := 3
var moonleaf := 0
var sunmoss := 0
var ironwood := 0
var fieldcraft_xp := 0
var fieldcraft_rank := 1
var weapon_rank := 0
var armor_rank := 0
var gathered_nodes: Dictionary = {}
var mossfield_quest_state := 0
var watch_quest_state := 0
var soryn_quest_state := 0
var last_fieldcraft_regrowth_day := 1
var dungeon_state := 0
var dungeon_inside := false
var dungeon_echoes_found := [false, false, false]
var dungeon_echo_nodes: Array[MeshInstance3D] = []
var homestead_level := 0
var homestead_root: Node3D
var homestead_upgrade_root: Node3D
var companion_waiting := false
var companion_heal_cooldown := 0.0
var companion_revive_day := 0
var gather_node_meshes: Dictionary = {}
var level := 1
var story_stage := 0
var new_game_plus := false
var story_started := false
var journal_open := false
var field_guide_page := "QUESTS"
var field_guide_title: Label
var field_guide_text: RichTextLabel
var atlas_map_view: TextureRect
var save_slot_selector: OptionButton
var export_save_dialog: FileDialog
var import_save_dialog: FileDialog
var current_save_slot := 1
var camera_sensitivity := 1.0
var text_scale := 1.0
var combat_difficulty := 1.0
var audio_volume := 0.08
var settings_controls: Control
var setting_sliders: Dictionary = {}
var dialogue_open := false
var elowen_truth := false
var promised_child := false
var warned_greyhaven := false
var covenant_pact := false
var has_signal_lens := false
var stalker_active := false
var stalker_health := 82.0
var stalker_dead := false
var stalker_windup := 0.0
var stalker_attack_cooldown := 0.0
var warden_active := false
var warden_health := 360.0
var warden_phase := 1
var warden_down := false
var pylons_left := 3
var active_divinity := ""
var warden_bound := false
var dodge_time := 0.0
var attack_cooldown := 0.0
var enemy_cooldown := 2.0
var save_clock := 0.0
var autosave_notice_clock := 0.0
var message_clock := 0.0
var elapsed := 0.0
var camera_yaw := 0.0
var camera_pitch := -0.22
var camera_distance := 9.4
var player_invulnerable := 0.0
var is_guarding := false
var hit_flash := 0.0
var dialog_title: Label
var dialog_body: RichTextLabel
var health_label: Label
var stamina_label: Label
var aether_label: Label
var objective_kicker: Label
var map_marker_nodes: Array[Node3D] = []
var hotspots: Array[Dictionary] = []
var pylons: Array[Node3D] = []
var _all_ending_text := ""
var old_mouse_mode := Input.MOUSE_MODE_VISIBLE
var dodge_direction := Vector3.FORWARD
var hud_clock := 0.0
var ambient_player: AudioStreamPlayer
var audio_playback: AudioStreamGeneratorPlayback
var ambient_phase := 0.0

var mat_ground: ShaderMaterial
var mat_path: StandardMaterial3D
var mat_stone: StandardMaterial3D
var mat_wood: StandardMaterial3D
var mat_roof: StandardMaterial3D
var mat_leaf_a: ShaderMaterial
var mat_leaf_b: ShaderMaterial
var mat_rune: StandardMaterial3D
var mat_water: ShaderMaterial
var mat_silver: StandardMaterial3D
var mat_cloth: StandardMaterial3D


func _ready() -> void:
	rng.seed = 410205
	_create_materials()
	_build_environment()
	_build_terrain()
	_build_frontier()
	_build_characters()
	_build_rain()
	_build_ambience()
	_build_ui()
	_setup_hotspots()
	_update_hud()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _is_mobile_target() -> bool:
	return OS.has_feature("mobile") or OS.get_name() == "Android" or OS.get_name() == "iOS"


func _create_materials() -> void:
	var ground_shader := Shader.new()
	ground_shader.code = """
	shader_type spatial;
	render_mode cull_disabled;
	varying vec4 terrain_color;
	varying vec3 world_position;
	float hash21(vec2 p) {
		p = fract(p * vec2(123.34, 456.21));
		p += dot(p, p + vec2(45.32));
		return fract(p.x * p.y);
	}
	float noise2(vec2 p) {
		vec2 cell = floor(p);
		vec2 local = fract(p);
		local = local * local * (3.0 - 2.0 * local);
		return mix(mix(hash21(cell), hash21(cell + vec2(1.0, 0.0)), local.x),
			mix(hash21(cell + vec2(0.0, 1.0)), hash21(cell + vec2(1.0, 1.0)), local.x), local.y);
	}
	void vertex() {
		terrain_color = COLOR;
		world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	}
	void fragment() {
		float broad = noise2(world_position.xz * 0.34);
		float detail = noise2(world_position.xz * 5.8);
		float moss = smoothstep(0.38, 0.83, noise2(world_position.xz * 1.35 + vec2(12.0, 4.0)));
		float flecks = step(0.84, noise2(world_position.xz * 18.0));
		vec3 base = terrain_color.rgb * (0.78 + broad * 0.34 + detail * 0.08);
		base = mix(base, base * vec3(0.68, 1.13, 0.79), moss * 0.22);
		ALBEDO = base + flecks * vec3(0.026, 0.031, 0.019);
		ROUGHNESS = 0.96 - broad * 0.12;
		METALLIC = 0.015;
		SPECULAR = 0.22;
	}
	"""
	mat_ground = ShaderMaterial.new()
	mat_ground.shader = ground_shader

	# High-frequency, tileable PBR surfaces are generated locally at startup.
	# No external asset downloads or network dependencies are required.
	mat_path = _surface_material(Color(0.25, 0.24, 0.20), 11, 0.98, 0.0)
	mat_stone = _surface_material(Color(0.22, 0.28, 0.28), 23, 0.86, 0.06)
	mat_wood = _surface_material(Color(0.19, 0.11, 0.075), 37, 0.9, 0.0)
	mat_roof = _surface_material(Color(0.12, 0.12, 0.13), 51, 0.88, 0.0)
	mat_silver = _standard(Color(0.38, 0.48, 0.48), 0.45, 0.34)
	mat_cloth = _surface_material(Color(0.045, 0.105, 0.12), 67, 0.78, 0.05)

	mat_rune = _standard(Color(0.12, 0.72, 0.62), 0.15, 0.28)
	mat_rune.emission_enabled = true
	mat_rune.emission = Color(0.04, 0.9, 0.66)
	mat_rune.emission_energy_multiplier = 2.8

	var leaf_shader := Shader.new()
	leaf_shader.code = """
	shader_type spatial;
	render_mode cull_disabled;
	uniform vec4 tint : source_color = vec4(0.13, 0.26, 0.20, 1.0);
	void vertex() {
		float sway = sin(TIME * 1.05 + VERTEX.x * 2.2 + VERTEX.z * 1.5) * 0.065 * max(VERTEX.y, 0.0);
		VERTEX.x += sway;
		VERTEX.z += sway * 0.42;
	}
	void fragment() {
		ALBEDO = tint.rgb * (0.76 + UV.y * 0.25);
		ROUGHNESS = 0.92;
	}
	"""
	mat_leaf_a = ShaderMaterial.new()
	mat_leaf_a.shader = leaf_shader
	mat_leaf_a.set_shader_parameter("tint", Color(0.11, 0.27, 0.19, 1.0))
	mat_leaf_b = ShaderMaterial.new()
	mat_leaf_b.shader = leaf_shader
	mat_leaf_b.set_shader_parameter("tint", Color(0.16, 0.32, 0.22, 1.0))

	var water_shader := Shader.new()
	water_shader.code = """
	shader_type spatial;
	render_mode blend_mix, cull_disabled, depth_draw_opaque;
	void fragment() {
		float ripple = sin(UV.x * 46.0 + TIME * 1.3) * 0.035 + cos(UV.y * 31.0 - TIME * 0.85) * 0.028;
		ALBEDO = vec3(0.035, 0.21, 0.23) + ripple;
		METALLIC = 0.25;
		ROUGHNESS = 0.12;
		ALPHA = 0.78;
		EMISSION = vec3(0.015, 0.12, 0.15);
	}
	"""
	mat_water = ShaderMaterial.new()
	mat_water.shader = water_shader


func _standard(color: Color, metallic: float = 0.0, roughness: float = 0.75) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material


func _surface_material(base: Color, seed: int, roughness_value: float, metallic_value: float) -> StandardMaterial3D:
	var size := 512 if _is_mobile_target() else 1024
	var albedo_image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var normal_image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var rough_image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var heights := PackedFloat32Array()
	heights.resize(size * size)
	for y in range(size):
		for x in range(size):
			var u := float(x) / float(size)
			var v := float(y) / float(size)
			var grain := sin((u * 19.0 + sin(v * 13.0 + float(seed))) * TAU) * 0.5
			var fine := sin((u * 83.0 + v * 57.0 + float(seed) * 0.13) * TAU) * 0.16
			var broad := sin((u * 7.0 + v * 5.0 + float(seed) * 0.07) * TAU) * 0.22
			var noise := _surface_hash(x, y, seed)
			var h := 0.5 + grain * 0.16 + fine * 0.12 + broad * 0.18 + (noise - 0.5) * 0.16
			heights[y * size + x] = h
			var variation := 0.78 + h * 0.34 + noise * 0.08
			var color := Color(base.r * variation, base.g * variation, base.b * variation, 1.0)
			if seed == 23:
				var seam_dist := absf(fposmod(u * 8.0 + sin(v * 6.0) * 0.08, 1.0) - 0.5) - 0.46
				var seam_t := clampf(seam_dist / 0.035, 0.0, 1.0)
				var seams := 1.0 - seam_t * seam_t * (3.0 - 2.0 * seam_t)
				color = color.darkened(seams * 0.22)
			elif seed == 37:
				color = Color(color.r * (1.0 + grain * 0.12), color.g * (1.0 + grain * 0.08), color.b, 1.0)
			elif seed == 51:
				var fleck := 1.0 if noise > 0.91 else 0.0
				color = color.lightened(fleck * 0.12)
			albedo_image.set_pixel(x, y, color)
			var rv := clampf(roughness_value + (noise - 0.5) * 0.13 + fine * 0.08, 0.04, 1.0)
			rough_image.set_pixel(x, y, Color(rv, rv, rv, 1.0))
	for y in range(size):
		for x in range(size):
			var left := heights[y * size + posmod(x - 1, size)]
			var right := heights[y * size + posmod(x + 1, size)]
			var up := heights[posmod(y - 1, size) * size + x]
			var down := heights[posmod(y + 1, size) * size + x]
			var n := Vector3((left - right) * 2.8, 1.0, (up - down) * 2.8).normalized()
			normal_image.set_pixel(x, y, Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, n.z * 0.5 + 0.5, 1.0))
	albedo_image.generate_mipmaps()
	normal_image.generate_mipmaps()
	rough_image.generate_mipmaps()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.WHITE
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	material.albedo_texture = ImageTexture.create_from_image(albedo_image)
	material.normal_enabled = true
	material.normal_texture = ImageTexture.create_from_image(normal_image)
	material.normal_scale = 0.72
	material.roughness = roughness_value
	material.roughness_texture = ImageTexture.create_from_image(rough_image)
	material.metallic = metallic_value
	material.uv1_scale = Vector3(3.5, 3.5, 1.0)
	return material


func _surface_hash(x: int, y: int, seed: int) -> float:
	var n := float(x * 374761393 + y * 668265263 + seed * 1442695041)
	n = fposmod(n * 0.0000001192092896, 1.0)
	n = fposmod((n + 0.12345) * (n + 45.32), 1.0)
	return n


func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	world_environment = environment
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.045, 0.10, 0.16)
	sky_material.sky_horizon_color = Color(0.31, 0.39, 0.39)
	sky_material.ground_bottom_color = Color(0.025, 0.038, 0.037)
	sky_material.ground_horizon_color = Color(0.19, 0.25, 0.23)
	sky_material.sun_angle_max = 18.0
	var sky := Sky.new()
	sky.sky_material = sky_material
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.68
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.0
	environment.glow_enabled = true
	environment.glow_intensity = 0.8
	environment.glow_bloom = 0.08
	environment.glow_strength = 0.75
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.28, 0.39, 0.40)
	environment.fog_density = 0.012
	environment.fog_sky_affect = 0.7
	environment.volumetric_fog_enabled = not _is_mobile_target()
	environment.volumetric_fog_density = 0.012
	environment.volumetric_fog_albedo = Color(0.46, 0.58, 0.58)
	environment.volumetric_fog_length = 90.0
	environment.volumetric_fog_detail_spread = 2.0
	world.environment = environment
	add_child(world)

	world_sun = DirectionalLight3D.new()
	var sun := world_sun
	sun.name = "Cloudbreak"
	sun.rotation_degrees = Vector3(-38.0, -26.0, -5.0)
	sun.light_color = Color(0.78, 0.85, 0.78)
	sun.light_energy = 1.65
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 58.0 if _is_mobile_target() else 100.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.light_angular_distance = 0.7
	add_child(sun)

	var fill := OmniLight3D.new()
	fill.position = Vector3(-1.0, 7.0, -70.0)
	fill.light_color = Color(0.08, 0.44, 0.31)
	fill.light_energy = 1.4
	fill.omni_range = 26.0
	fill.shadow_enabled = true
	add_child(fill)


func ground_height(x: float, z: float) -> float:
	var hills := sin(x * 0.038 + z * 0.018) * 1.35 + cos(z * 0.047 - x * 0.012) * 0.92
	hills += sin((x + z) * 0.022) * 0.62
	var corridor := clampf((absf(x) - 8.0) / 15.0, 0.0, 1.0)
	var town_flat := clampf((absf(z - 8.0) - 11.0) / 16.0, 0.0, 1.0)
	return hills * corridor * town_flat


func _build_terrain() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var resolution := 108 if _is_mobile_target() else 148
	var span := WORLD_HALF * 2.0
	var step := span / float(resolution)
	for zi in range(resolution):
		for xi in range(resolution):
			var x0 := -WORLD_HALF + float(xi) * step
			var x1 := x0 + step
			var z0 := -WORLD_HALF + float(zi) * step
			var z1 := z0 + step
			var a := Vector3(x0, ground_height(x0, z0), z0)
			var b := Vector3(x1, ground_height(x1, z0), z0)
			var c := Vector3(x1, ground_height(x1, z1), z1)
			var d := Vector3(x0, ground_height(x0, z1), z1)
			_push_ground_vertex(surface, a)
			_push_ground_vertex(surface, d)
			_push_ground_vertex(surface, b)
			_push_ground_vertex(surface, b)
			_push_ground_vertex(surface, d)
			_push_ground_vertex(surface, c)
	surface.generate_normals()
	var terrain_mesh := surface.commit()
	var ground := StaticBody3D.new()
	ground.name = "MarchesOfAurelion"
	var collision := CollisionShape3D.new()
	collision.shape = terrain_mesh.create_trimesh_shape()
	ground.add_child(collision)
	add_child(ground)
	var visuals := MeshInstance3D.new()
	visuals.name = "Weathered grass and earth"
	visuals.mesh = terrain_mesh
	visuals.material_override = mat_ground
	ground.add_child(visuals)


func _push_ground_vertex(surface: SurfaceTool, point: Vector3) -> void:
	var noise := sin(point.x * 0.15) * cos(point.z * 0.12)
	var moss := sin(point.x * 0.055 + point.z * 0.041)
	var color := Color(0.11, 0.16, 0.12).lerp(Color(0.24, 0.28, 0.18), (noise + 1.0) * 0.5)
	color = color.lerp(Color(0.31, 0.30, 0.22), clampf((moss - 0.4) * 0.42, 0.0, 0.24))
	surface.set_color(color)
	surface.add_vertex(point)


func _build_frontier() -> void:
	_build_road()
	_build_greyhaven()
	_build_homestead()
	_build_campfire()
	_build_watch()
	_build_shrine()
	_build_vault()
	_build_forest()
	_build_stream()
	_build_gathering_sites()
	_build_whispering_hollow()
	_build_motes()


func _build_whispering_hollow() -> void:
	var entrance := Vector3(35.0, ground_height(35.0, -42.0), -42.0)
	var arch_post := CylinderMesh.new()
	arch_post.top_radius = 0.42
	arch_post.bottom_radius = 0.58
	arch_post.height = 5.2
	arch_post.radial_segments = 8
	for side in [-1.0, 1.0]:
		_add_mesh(arch_post, mat_stone, entrance + Vector3(side * 2.1, 2.6, 0.0), Vector3.ONE)
	var lintel := BoxMesh.new()
	lintel.size = Vector3(5.1, 0.62, 0.9)
	_add_mesh(lintel, mat_stone, entrance + Vector3(0.0, 5.05, 0.0), Vector3.ONE)
	var gate := TorusMesh.new()
	gate.inner_radius = 1.45
	gate.outer_radius = 1.7
	var gate_mat := _standard(Color(0.1, 0.55, 0.48), 0.25, 0.3)
	gate_mat.emission_enabled = true
	gate_mat.emission = Color(0.04, 0.52, 0.42)
	gate_mat.emission_energy_multiplier = 1.5
	_add_mesh(gate, gate_mat, entrance + Vector3(0.0, 2.5, -0.42), Vector3.ONE, Vector3(PI * 0.5, 0.0, 0.0))
	_add_stone_marker("WHISPERING HOLLOW", entrance + Vector3(0.0, 0.1, 2.8), Color(0.43, 0.86, 0.73))

	var center := Vector3(72.0, ground_height(72.0, -42.0), -42.0)
	var floor := CylinderMesh.new()
	floor.top_radius = 13.0
	floor.bottom_radius = 13.0
	floor.height = 0.48
	floor.radial_segments = 32
	_add_mesh(floor, mat_stone, center + Vector3(0.0, 0.12, 0.0), Vector3.ONE)
	var wall := BoxMesh.new()
	wall.size = Vector3(1.1, 6.5, 25.0)
	for side in [-1.0, 1.0]:
		_add_mesh(wall, mat_stone, center + Vector3(side * 12.2, 3.2, 0.0), Vector3.ONE)
	var rear_wall := BoxMesh.new()
	rear_wall.size = Vector3(25.0, 6.5, 1.1)
	_add_mesh(rear_wall, mat_stone, center + Vector3(0.0, 3.2, -12.2), Vector3.ONE)
	var crystal_mesh := PrismMesh.new()
	crystal_mesh.size = Vector3(1.8, 3.8, 1.8)
	for i in range(3):
		var angle := TAU * float(i) / 3.0
		var pos := center + Vector3(cos(angle) * 7.0, 2.1, sin(angle) * 7.0)
		var echo := MeshInstance3D.new()
		echo.name = "Whisper Echo %d" % (i + 1)
		echo.mesh = crystal_mesh
		echo.material_override = mat_rune
		echo.position = pos
		echo.rotation.y = angle
		add_child(echo)
		dungeon_echo_nodes.append(echo)
	_add_stone_marker("THE ECHO CHAMBER", center + Vector3(0.0, 0.1, 9.2), Color(0.44, 0.9, 0.77))


func _build_road() -> void:
	var road_mesh := BoxMesh.new()
	road_mesh.size = Vector3(4.4, 0.12, 7.4)
	for i in range(22):
		var z := 9.0 - float(i) * 5.35
		var x := sin(float(i) * 0.45) * 0.65
		var road := MeshInstance3D.new()
		road.mesh = road_mesh
		road.material_override = mat_path
		road.position = Vector3(x, ground_height(x, z) + 0.08, z)
		road.rotation.y = sin(float(i) * 0.45) * 0.09
		add_child(road)


func _build_greyhaven() -> void:
	var village_lantern := _point_light(Vector3(2.0, 4.5, 6.0), Color(1.0, 0.48, 0.16), 2.6, 18.0)
	add_child(village_lantern)
	var homes := [
		[Vector3(-10.0, 0.0, 7.0), 1.0],
		[Vector3(9.0, 0.0, 11.0), 0.86],
		[Vector3(-12.0, 0.0, 23.0), 0.78],
		[Vector3(13.0, 0.0, -1.0), 0.92],
		[Vector3(1.0, 0.0, 23.0), 0.72]
	]
	for home in homes:
		_build_house(home[0], float(home[1]))
	_add_stone_marker("GREYHAVEN", Vector3(0.0, 0.25, 14.0), Color(0.76, 0.71, 0.54))


func _build_homestead() -> void:
	var origin := Vector3(22.0, ground_height(22.0, 22.0), 22.0)
	homestead_root = Node3D.new()
	homestead_root.name = "Wayfarer Homestead"
	homestead_root.position = origin
	homestead_root.visible = homestead_level > 0
	add_child(homestead_root)
	var foundation := BoxMesh.new()
	foundation.size = Vector3(9.0, 0.48, 8.0)
	_add_home_mesh(foundation, mat_stone, Vector3(0.0, 0.24, 0.0))
	var walls := BoxMesh.new()
	walls.size = Vector3(7.8, 3.6, 6.8)
	_add_home_mesh(walls, mat_wood, Vector3(0.0, 2.05, 0.0))
	var roof := BoxMesh.new()
	roof.size = Vector3(4.8, 0.42, 8.0)
	_add_home_mesh(roof, mat_roof, Vector3(-1.65, 4.15, 0.0), Vector3.ONE, Vector3(0.0, 0.0, -0.58))
	_add_home_mesh(roof, mat_roof, Vector3(1.65, 4.15, 0.0), Vector3.ONE, Vector3(0.0, 0.0, 0.58))
	var door := BoxMesh.new()
	door.size = Vector3(1.35, 2.65, 0.18)
	_add_home_mesh(door, mat_roof, Vector3(0.0, 1.55, -3.48))
	var window := BoxMesh.new()
	window.size = Vector3(1.1, 1.0, 0.14)
	for side in [-1.0, 1.0]:
		_add_home_mesh(window, mat_cloth, Vector3(side * 2.35, 2.45, -3.52))
		var frame := BoxMesh.new()
		frame.size = Vector3(1.34, 1.24, 0.2)
		_add_home_mesh(frame, mat_wood, Vector3(side * 2.35, 2.45, -3.62))
	_add_stone_marker("WAYFARER HOMESTEAD", origin + Vector3(0.0, 0.15, 5.0), Color(0.8, 0.74, 0.58))
	homestead_upgrade_root = Node3D.new()
	homestead_upgrade_root.name = "Homestead Improvements"
	homestead_upgrade_root.visible = homestead_level >= 2
	homestead_root.add_child(homestead_upgrade_root)
	var fence_post := BoxMesh.new()
	fence_post.size = Vector3(0.24, 1.25, 0.24)
	for side in [-1.0, 1.0]:
		for depth in [-1.0, 1.0]:
			var post := MeshInstance3D.new()
			post.mesh = fence_post
			post.material_override = mat_wood
			post.position = Vector3(side * 5.2, 0.62, depth * 4.6)
			homestead_upgrade_root.add_child(post)
	var porch := BoxMesh.new()
	porch.size = Vector3(4.2, 0.22, 1.8)
	var porch_mesh := MeshInstance3D.new()
	porch_mesh.mesh = porch
	porch_mesh.material_override = mat_wood
	porch_mesh.position = Vector3(0.0, 0.7, -4.5)
	homestead_upgrade_root.add_child(porch_mesh)
	var lantern := _point_light(Vector3(0.0, 3.2, -4.1), Color(1.0, 0.58, 0.24), 1.2, 8.0)
	homestead_root.add_child(lantern)
	homestead_upgrade_root.visible = homestead_level >= 2


func _add_home_mesh(mesh: Mesh, material: Material, position: Vector3, scale: Vector3 = Vector3.ONE, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	instance.scale = scale
	instance.rotation = rotation
	homestead_root.add_child(instance)
	return instance


func _build_campfire() -> void:
	var origin := Vector3(-4.0, ground_height(-4.0, 18.0), 18.0)
	for i in range(8):
		var angle := TAU * float(i) / 8.0
		var stone := SphereMesh.new()
		stone.radius = 0.28
		stone.height = 0.42
		_add_mesh(stone, mat_stone, origin + Vector3(cos(angle) * 1.0, 0.16, sin(angle) * 1.0), Vector3(1.0, 0.72, 1.0))
	var log_mesh := CylinderMesh.new()
	log_mesh.top_radius = 0.13
	log_mesh.bottom_radius = 0.16
	log_mesh.height = 1.5
	_add_mesh(log_mesh, mat_wood, origin + Vector3(0.0, 0.15, 0.0), Vector3.ONE, Vector3(0.0, 0.0, PI * 0.5))
	_add_mesh(log_mesh, mat_wood, origin + Vector3(0.0, 0.2, 0.0), Vector3.ONE, Vector3(0.0, PI * 0.5, PI * 0.5))
	var flame_mesh := SphereMesh.new()
	flame_mesh.radius = 0.34
	flame_mesh.height = 0.9
	campfire_flame = _add_mesh(flame_mesh, _standard(Color(1.0, 0.29, 0.055), 0.0, 0.25), origin + Vector3(0.0, 0.62, 0.0), Vector3(0.55, 1.45, 0.55))
	campfire_light = _point_light(origin + Vector3(0.0, 1.2, 0.0), Color(1.0, 0.42, 0.13), 2.4, 13.0)
	add_child(campfire_light)
	_add_stone_marker("WAYFARER'S REST", origin + Vector3(0.0, 0.1, 1.8), Color(0.85, 0.62, 0.36))


func _build_house(origin: Vector3, scale_factor: float) -> void:
	var x := origin.x
	var z := origin.z
	var floor_y := ground_height(x, z)
	var body := BoxMesh.new()
	body.size = Vector3(5.5, 3.6, 5.0) * scale_factor
	_add_mesh(body, mat_wood, Vector3(x, floor_y + 1.7 * scale_factor, z), Vector3.ONE)
	var roof := CylinderMesh.new()
	roof.top_radius = 0.08
	roof.bottom_radius = 2.9
	roof.height = 2.5
	roof.radial_segments = 4
	roof.rings = 1
	_add_mesh(roof, mat_roof, Vector3(x, floor_y + 4.45 * scale_factor, z), Vector3(1.0, scale_factor, 1.0), Vector3(0.0, PI * 0.25, 0.0))
	var door := BoxMesh.new()
	door.size = Vector3(0.85, 1.9, 0.18) * scale_factor
	_add_mesh(door, mat_stone, Vector3(x, floor_y + 0.96 * scale_factor, z - 2.58 * scale_factor), Vector3.ONE)
	var window_mat := _standard(Color(0.94, 0.49, 0.18), 0.0, 0.24)
	window_mat.emission_enabled = true
	window_mat.emission = Color(1.0, 0.26, 0.08)
	window_mat.emission_energy_multiplier = 1.2
	var window_mesh := BoxMesh.new()
	window_mesh.size = Vector3(0.72, 0.78, 0.16) * scale_factor
	for side in [-1.0, 1.0]:
		_add_mesh(window_mesh, window_mat, Vector3(x + side * 1.55 * scale_factor, floor_y + 2.15 * scale_factor, z - 2.56 * scale_factor), Vector3.ONE)
	# Exposed oak framing, carved stone footings, and a working chimney silhouette.
	var timber := BoxMesh.new()
	timber.size = Vector3(0.22, 3.75, 0.24) * scale_factor
	for side_x in [-1.0, 1.0]:
		for side_z in [-1.0, 1.0]:
			_add_mesh(timber, mat_wood, Vector3(x + side_x * 2.58 * scale_factor, floor_y + 1.78 * scale_factor, z + side_z * 2.34 * scale_factor), Vector3.ONE)
	var crossbeam := BoxMesh.new()
	crossbeam.size = Vector3(5.45, 0.2, 0.2) * scale_factor
	_add_mesh(crossbeam, mat_wood, Vector3(x, floor_y + 3.35 * scale_factor, z - 2.48 * scale_factor), Vector3.ONE)
	_add_mesh(crossbeam, mat_wood, Vector3(x, floor_y + 0.28 * scale_factor, z - 2.48 * scale_factor), Vector3.ONE)
	var footing := BoxMesh.new()
	footing.size = Vector3(5.9, 0.38, 5.4) * scale_factor
	_add_mesh(footing, mat_stone, Vector3(x, floor_y + 0.12 * scale_factor, z), Vector3.ONE)
	var chimney := CylinderMesh.new()
	chimney.top_radius = 0.38
	chimney.bottom_radius = 0.48
	chimney.height = 2.2
	chimney.radial_segments = 8
	_add_mesh(chimney, mat_stone, Vector3(x + 1.65 * scale_factor, floor_y + 4.65 * scale_factor, z + 0.7 * scale_factor), Vector3.ONE)
	var chimney_cap := BoxMesh.new()
	chimney_cap.size = Vector3(1.05, 0.18, 1.05) * scale_factor
	_add_mesh(chimney_cap, mat_stone, Vector3(x + 1.65 * scale_factor, floor_y + 5.78 * scale_factor, z + 0.7 * scale_factor), Vector3.ONE)


func _build_watch() -> void:
	var x := -7.0
	var z := -47.0
	var h := ground_height(x, z)
	var platform := CylinderMesh.new()
	platform.top_radius = 4.2
	platform.bottom_radius = 4.5
	platform.height = 0.7
	platform.radial_segments = 10
	_add_mesh(platform, mat_stone, Vector3(x, h + 0.35, z), Vector3.ONE)
	for i in range(8):
		var angle := TAU * float(i) / 8.0
		var post := CylinderMesh.new()
		post.top_radius = 0.36
		post.bottom_radius = 0.48
		post.height = 11.0
		post.radial_segments = 7
		var p := Vector3(x + cos(angle) * 3.1, h + 5.3, z + sin(angle) * 3.1)
		_add_mesh(post, mat_wood, p, Vector3.ONE)
	var deck := BoxMesh.new()
	deck.size = Vector3(7.2, 0.55, 7.2)
	_add_mesh(deck, mat_wood, Vector3(x, h + 10.7, z), Vector3.ONE)
	var top_ring := TorusMesh.new()
	top_ring.inner_radius = 2.8
	top_ring.outer_radius = 3.0
	_add_mesh(top_ring, mat_rune, Vector3(x, h + 11.8, z), Vector3.ONE)
	var beacon := _point_light(Vector3(x, h + 11.7, z), Color(0.18, 0.92, 0.62), 3.4, 30.0)
	add_child(beacon)
	_add_stone_marker("OLD WATCH", Vector3(x, h + 0.4, z + 5.1), Color(0.54, 0.78, 0.66))


func _build_shrine() -> void:
	var x := 2.0
	var z := -75.0
	var h := ground_height(x, z)
	var altar := BoxMesh.new()
	altar.size = Vector3(15.0, 0.85, 13.0)
	_add_mesh(altar, mat_stone, Vector3(x, h + 0.35, z), Vector3.ONE)
	var arch_mesh := BoxMesh.new()
	arch_mesh.size = Vector3(1.2, 8.0, 1.5)
	for side in [-1.0, 1.0]:
		_add_mesh(arch_mesh, mat_stone, Vector3(x + side * 5.0, h + 4.5, z - 2.0), Vector3.ONE)
	var lintel := BoxMesh.new()
	lintel.size = Vector3(11.0, 1.6, 1.8)
	_add_mesh(lintel, mat_stone, Vector3(x, h + 8.4, z - 2.0), Vector3.ONE)
	var sigil := TorusMesh.new()
	sigil.inner_radius = 2.35
	sigil.outer_radius = 2.5
	sigil.rings = 8
	sigil.ring_segments = 48
	var rune := _add_mesh(sigil, mat_rune, Vector3(x, h + 1.1, z - 2.7), Vector3.ONE)
	rune.rotation.x = PI * 0.5
	var core := SphereMesh.new()
	core.radius = 0.42
	core.height = 0.84
	_add_mesh(core, mat_rune, Vector3(x, h + 2.0, z - 2.7), Vector3.ONE)
	var shrine_light := _point_light(Vector3(x, h + 3.0, z - 2.7), Color(0.12, 0.87, 0.56), 2.6, 18.0)
	add_child(shrine_light)
	_add_stone_marker("SUNDERED SHRINE", Vector3(x, h + 0.8, z + 5.9), Color(0.58, 0.88, 0.74))


func _build_vault() -> void:
	var x := 0.0
	var z := -103.0
	var h := ground_height(x, z)
	var arena := CylinderMesh.new()
	arena.top_radius = 19.0
	arena.bottom_radius = 20.0
	arena.height = 1.3
	arena.radial_segments = 24
	_add_mesh(arena, mat_stone, Vector3(x, h + 0.2, z), Vector3.ONE)
	for i in range(14):
		var angle := TAU * float(i) / 14.0
		var pillar := CylinderMesh.new()
		pillar.top_radius = 0.72
		pillar.bottom_radius = 1.0
		pillar.height = rng.randf_range(8.0, 13.0)
		pillar.radial_segments = 7
		var px := x + cos(angle) * 16.5
		var pz := z + sin(angle) * 16.5
		_add_mesh(pillar, mat_stone, Vector3(px, h + pillar.height * 0.5, pz), Vector3.ONE)
	var vault_ring := TorusMesh.new()
	vault_ring.inner_radius = 5.7
	vault_ring.outer_radius = 6.1
	vault_ring.rings = 10
	vault_ring.ring_segments = 64
	var rune_ring := _add_mesh(vault_ring, mat_rune, Vector3(x, h + 0.88, z), Vector3.ONE)
	rune_ring.rotation.x = PI * 0.5
	_add_stone_marker("THE SUNDERING VAULT", Vector3(0.0, h + 1.0, z + 20.0), Color(0.51, 0.83, 0.73))


func _build_forest() -> void:
	var tree_count := 88 if _is_mobile_target() else 210
	for i in range(tree_count):
		var x := rng.randf_range(-94.0, 94.0)
		var z := rng.randf_range(-98.0, 91.0)
		if absf(x) < 7.5 and z < 23.0 and z > -115.0:
			continue
		if absf(x + 7.0) < 11.0 and z < -39.0 and z > -59.0:
			continue
		if absf(x - 2.0) < 12.0 and z < -67.0 and z > -84.0:
			continue
		if absf(x) < 23.0 and z < -82.0 and z > -124.0:
			continue
		_add_tree(x, z, rng.randf_range(0.72, 1.42))


func _add_tree(x: float, z: float, size: float) -> void:
	var h := ground_height(x, z)
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.17 * size
	trunk.bottom_radius = 0.39 * size
	trunk.height = 4.3 * size
	trunk.radial_segments = 7
	_add_mesh(trunk, mat_wood, Vector3(x, h + 2.1 * size, z), Vector3.ONE)
	var canopy := SphereMesh.new()
	canopy.radius = 1.78 * size
	canopy.height = 3.7 * size
	canopy.radial_segments = 9
	canopy.rings = 6
	var material := mat_leaf_a if rng.randf() < 0.58 else mat_leaf_b
	for offset in [Vector3(0.0, 4.05, 0.0), Vector3(-0.92, 3.72, 0.18), Vector3(0.84, 4.12, -0.3), Vector3(-0.42, 5.12, -0.42), Vector3(0.48, 5.28, 0.38)]:
		var leaves := MeshInstance3D.new()
		leaves.mesh = canopy
		leaves.material_override = material
		leaves.position = Vector3(x, h, z) + offset * size
		leaves.scale = Vector3(rng.randf_range(0.78, 1.12), rng.randf_range(0.82, 1.18), rng.randf_range(0.78, 1.12)) * size
		leaves.rotation.y = rng.randf_range(0.0, TAU)
		add_child(leaves)
	# Angular limbs break the lollipop silhouette and expose the tree's structure.
	var branch := CylinderMesh.new()
	branch.top_radius = 0.075 * size
	branch.bottom_radius = 0.14 * size
	branch.height = 2.35 * size
	branch.radial_segments = 6
	for side in [-1.0, 1.0]:
		var limb := _add_mesh(branch, mat_wood, Vector3(x + side * 0.72 * size, h + 3.25 * size, z - 0.05 * size), Vector3.ONE)
		limb.rotation.z = side * -0.62
		limb.rotation.x = side * 0.16
	var root_mesh := CylinderMesh.new()
	root_mesh.top_radius = 0.035 * size
	root_mesh.bottom_radius = 0.19 * size
	root_mesh.height = 1.25 * size
	root_mesh.radial_segments = 6
	for angle in [0.0, TAU / 3.0, TAU * 2.0 / 3.0]:
		var root := _add_mesh(root_mesh, mat_wood, Vector3(x + cos(angle) * 0.48 * size, h + 0.16 * size, z + sin(angle) * 0.48 * size), Vector3.ONE)
		root.rotation.z = cos(angle) * 0.62
		root.rotation.x = sin(angle) * 0.62


func _build_stream() -> void:
	var water_mesh := PlaneMesh.new()
	water_mesh.size = Vector2(5.4, 42.0)
	water_mesh.subdivide_width = 10
	water_mesh.subdivide_depth = 64
	var water := MeshInstance3D.new()
	water.name = "The rain-fed stream"
	water.mesh = water_mesh
	water.material_override = mat_water
	water.position = Vector3(14.2, 0.18, -24.0)
	add_child(water)
	var rock_mesh := SphereMesh.new()
	rock_mesh.radius = 0.75
	rock_mesh.height = 1.1
	for i in range(24):
		var z := -47.0 + float(i) * 1.95
		var x := 11.1 + (sin(float(i) * 0.8) * 0.4)
		var rock := MeshInstance3D.new()
		rock.mesh = rock_mesh
		rock.material_override = mat_stone
		rock.position = Vector3(x, ground_height(x, z) + 0.3, z)
		rock.scale = Vector3(rng.randf_range(0.6, 1.2), rng.randf_range(0.55, 0.95), rng.randf_range(0.6, 1.0))
		add_child(rock)


func _build_gathering_sites() -> void:
	var sites := [
		{"id": "gather_moonleaf_01", "kind": "moonleaf", "pos": Vector3(-15.0, 0.0, -19.0)},
		{"id": "gather_moonleaf_02", "kind": "moonleaf", "pos": Vector3(26.0, 0.0, -34.0)},
		{"id": "gather_moonleaf_03", "kind": "moonleaf", "pos": Vector3(35.0, 0.0, 29.0)},
		{"id": "gather_sunmoss_01", "kind": "sunmoss", "pos": Vector3(15.0, 0.0, -72.0)},
		{"id": "gather_sunmoss_02", "kind": "sunmoss", "pos": Vector3(-23.0, 0.0, -58.0)},
		{"id": "gather_ironwood_01", "kind": "ironwood", "pos": Vector3(27.0, 0.0, 9.0)},
		{"id": "gather_ironwood_02", "kind": "ironwood", "pos": Vector3(-24.0, 0.0, 18.0)}
	]
	var moss_material := _standard(Color(0.28, 0.68, 0.43), 0.0, 0.72)
	moss_material.emission_enabled = true
	moss_material.emission = Color(0.05, 0.23, 0.1)
	moss_material.emission_energy_multiplier = 0.55
	for site in sites:
		var node_id := String(site["id"])
		var kind := String(site["kind"])
		var pos: Vector3 = site["pos"]
		var cluster := Node3D.new()
		cluster.name = node_id
		cluster.position = Vector3(pos.x, ground_height(pos.x, pos.z) + 0.04, pos.z)
		if kind == "ironwood":
			var root_mesh := CylinderMesh.new()
			root_mesh.top_radius = 0.045
			root_mesh.bottom_radius = 0.11
			root_mesh.height = 0.9
			root_mesh.radial_segments = 6
			for i in range(4):
				var angle := TAU * float(i) / 4.0
				var limb := _add_child_mesh(cluster, root_mesh, mat_wood, Vector3(cos(angle) * 0.18, 0.28, sin(angle) * 0.18))
				limb.rotation.z = cos(angle) * 0.65
				limb.rotation.x = sin(angle) * 0.65
		else:
			var leaves := SphereMesh.new()
			leaves.radius = 0.22
			leaves.height = 0.34
			var leaf_material: Material = mat_leaf_a if kind == "moonleaf" else moss_material
			for i in range(6):
				var angle := TAU * float(i) / 6.0
				_add_child_mesh(cluster, leaves, leaf_material, Vector3(cos(angle) * 0.2, 0.24, sin(angle) * 0.2), Vector3(0.55, 0.9, 0.4), Vector3(0.0, angle, sin(angle) * 0.35))
			var glow := SphereMesh.new()
			glow.radius = 0.08
			glow.height = 0.16
			_add_child_mesh(cluster, glow, mat_rune if kind == "sunmoss" else mat_leaf_b, Vector3(0.0, 0.36, 0.0))
		add_child(cluster)
		gather_node_meshes[node_id] = cluster
	_build_fieldcraft_station()


func _build_fieldcraft_station() -> void:
	var x := 7.0
	var z := 17.0
	var y := ground_height(x, z)
	var top := BoxMesh.new()
	top.size = Vector3(2.4, 0.24, 1.25)
	_add_mesh(top, mat_wood, Vector3(x, y + 0.92, z), Vector3.ONE)
	var leg := BoxMesh.new()
	leg.size = Vector3(0.16, 0.78, 0.16)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_add_mesh(leg, mat_wood, Vector3(x + sx * 0.94, y + 0.43, z + sz * 0.43), Vector3.ONE)
	var anvil := CylinderMesh.new()
	anvil.top_radius = 0.28
	anvil.bottom_radius = 0.2
	anvil.height = 0.34
	anvil.radial_segments = 8
	_add_mesh(anvil, mat_silver, Vector3(x - 0.55, y + 1.2, z), Vector3(1.0, 0.65, 1.0))
	var mortar := CylinderMesh.new()
	mortar.top_radius = 0.23
	mortar.bottom_radius = 0.29
	mortar.height = 0.32
	mortar.radial_segments = 10
	_add_mesh(mortar, mat_stone, Vector3(x + 0.5, y + 1.19, z), Vector3.ONE)
	_add_stone_marker("FIELDCRAFT", Vector3(x, y + 1.55, z + 0.9), Color(0.72, 0.86, 0.69))


func _build_motes() -> void:
	var mote_mat := _standard(Color(0.48, 0.95, 0.69), 0.0, 0.15)
	mote_mat.emission_enabled = true
	mote_mat.emission = Color(0.18, 1.0, 0.62)
	mote_mat.emission_energy_multiplier = 1.4
	var mote_mesh := SphereMesh.new()
	mote_mesh.radius = 0.055
	mote_mesh.height = 0.11
	for i in range(36):
		var mote := MeshInstance3D.new()
		mote.mesh = mote_mesh
		mote.material_override = mote_mat
		mote.position = Vector3(rng.randf_range(-9.0, 13.0), rng.randf_range(0.5, 7.0), rng.randf_range(-86.0, -64.0))
		add_child(mote)
		map_marker_nodes.append(mote)


func _point_light(position: Vector3, color: Color, energy: float, reach: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.position = position
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	light.shadow_enabled = false
	return light


func _add_mesh(mesh: Mesh, material: Material, position: Vector3, size: Vector3, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	instance.scale = size
	instance.rotation = rotation
	add_child(instance)
	return instance


func _add_stone_marker(text: String, position: Vector3, color: Color) -> void:
	var label := Label3D.new()
	label.text = text
	label.position = position
	label.font_size = 44
	label.pixel_size = 0.006
	label.modulate = color
	label.outline_size = 8
	label.outline_modulate = Color(0.018, 0.035, 0.032)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.fixed_size = true
	add_child(label)


func _build_characters() -> void:
	player = CharacterBody3D.new()
	player.name = "The Wayfarer"
	player.position = Vector3(0.0, ground_height(0.0, 6.0), 6.0)
	player.floor_max_angle = deg_to_rad(48.0)
	player.safe_margin = 0.035
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.78
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = 0.91
	player.add_child(collision)
	player_visual = Node3D.new()
	player_visual.name = "Wayfarer silhouette"
	player.add_child(player_visual)
	_make_humanoid(player_visual, Color(0.065, 0.16, 0.17), Color(0.37, 0.48, 0.43), true)
	player_blade = _add_child_mesh(player_visual, _blade_mesh(), mat_silver, Vector3(0.62, 1.05, -0.14), Vector3.ONE, Vector3(0.0, 0.0, -0.48))
	var cape := BoxMesh.new()
	cape.size = Vector3(0.66, 1.1, 0.12)
	_add_child_mesh(player_visual, cape, mat_cloth, Vector3(0.0, 1.1, 0.31), Vector3.ONE, Vector3(0.09, 0.0, 0.0))
	add_child(player)

	var elowen := _make_npc("Elowen", Vector3(-3.3, 0.0, 2.1), Color(0.32, 0.11, 0.09), Color(0.64, 0.48, 0.29))
	_add_name_label(elowen, "MATRIARCH ELOWEN", Color(0.91, 0.79, 0.58))
	var mara := _make_npc("Mara", Vector3(4.4, 0.0, 10.8), Color(0.12, 0.25, 0.23), Color(0.56, 0.46, 0.3))
	_add_name_label(mara, "MARA · MOSSFIELD", Color(0.6, 0.8, 0.7))
	var ivo := _make_npc("Captain Ivo", Vector3(-7.0, 0.0, -48.0), Color(0.19, 0.24, 0.26), Color(0.46, 0.54, 0.52))
	_add_name_label(ivo, "CAPTAIN IVO", Color(0.61, 0.8, 0.75))
	soryn_companion = _make_npc("Soryn", Vector3(2.0, 0.0, -69.0), Color(0.12, 0.27, 0.22), Color(0.68, 0.69, 0.49))
	_add_name_label(soryn_companion, "SORYN · VERDANT COVENANT", Color(0.63, 0.92, 0.75))

	stalker = Node3D.new()
	stalker.name = "Briar Stalker"
	stalker.position = Vector3(-3.5, ground_height(-3.5, -25.0), -25.0)
	stalker.visible = false
	_build_stalker_model(stalker)
	add_child(stalker)
	_add_name_label(stalker, "BRIAR STALKER", Color(0.9, 0.48, 0.4))
	var stalker_ring_mesh := TorusMesh.new()
	stalker_ring_mesh.inner_radius = 1.0
	stalker_ring_mesh.outer_radius = 1.16
	stalker_warning_ring = MeshInstance3D.new()
	stalker_warning_ring.name = "Briar lunge warning"
	stalker_warning_ring.mesh = stalker_ring_mesh
	var stalker_warning_material := _standard(Color(0.72, 0.12, 0.08, 0.82), 0.0, 0.3)
	stalker_warning_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	stalker_warning_material.emission_enabled = true
	stalker_warning_material.emission = Color(0.95, 0.08, 0.025)
	stalker_warning_material.emission_energy_multiplier = 2.0
	stalker_warning_ring.material_override = stalker_warning_material
	stalker_warning_ring.visible = false
	add_child(stalker_warning_ring)

	warden = Node3D.new()
	warden.name = "Vault Warden"
	warden.position = Vector3(0.0, ground_height(0.0, -103.0) + 0.75, -103.0)
	_build_warden_model(warden)
	add_child(warden)
	_add_name_label(warden, "VAULT WARDEN · SSS", Color(0.56, 0.97, 0.8))

	var pylon_positions := [Vector3(-9.0, 0.0, -101.0), Vector3(9.0, 0.0, -101.0), Vector3(0.0, 0.0, -115.0)]
	for i in range(pylon_positions.size()):
		var pylon := Node3D.new()
		pylon.name = "Resonance Pylon %d" % (i + 1)
		pylon.position = Vector3(pylon_positions[i].x, ground_height(pylon_positions[i].x, pylon_positions[i].z), pylon_positions[i].z)
		var crystal := CylinderMesh.new()
		crystal.top_radius = 0.06
		crystal.bottom_radius = 0.7
		crystal.height = 2.8
		crystal.radial_segments = 5
		_add_child_mesh(pylon, crystal, mat_rune, Vector3(0.0, 1.45, 0.0), Vector3.ONE, Vector3(0.0, PI * 0.2, PI * 0.06))
		var base := CylinderMesh.new()
		base.top_radius = 1.1
		base.bottom_radius = 1.3
		base.height = 0.42
		base.radial_segments = 7
		_add_child_mesh(pylon, base, mat_stone, Vector3(0.0, 0.23, 0.0))
		var glow := _point_light(Vector3(0.0, 1.55, 0.0), Color(0.12, 0.9, 0.66), 1.4, 7.0)
		pylon.add_child(glow)
		pylons.append(pylon)
		add_child(pylon)

	camera = Camera3D.new()
	camera.name = "Marches camera"
	camera.fov = 67.0
	camera.near = 0.08
	camera.far = 220.0
	camera.current = true
	add_child(camera)
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 4.2
	ring_mesh.outer_radius = 4.42
	boss_ring = MeshInstance3D.new()
	boss_ring.name = "Resonance warning"
	boss_ring.mesh = ring_mesh
	var warning_mat := _standard(Color(0.74, 0.13, 0.08, 0.72), 0.0, 0.3)
	warning_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	warning_mat.emission_enabled = true
	warning_mat.emission = Color(0.9, 0.12, 0.06)
	warning_mat.emission_energy_multiplier = 1.5
	boss_ring.material_override = warning_mat
	boss_ring.visible = false
	add_child(boss_ring)
	boss_ring.rotation.x = PI * 0.5
	_update_camera(1.0)


func _make_humanoid(parent: Node3D, robe_color: Color, armor_color: Color, player_character: bool = false) -> void:
	var robe := _standard(robe_color, 0.02, 0.82)
	var armor := _standard(armor_color, 0.28, 0.53)
	var skin := _standard(Color(0.58, 0.42, 0.31), 0.0, 0.82)
	var torso := CapsuleMesh.new()
	torso.radius = 0.39
	torso.height = 1.2
	var torso_mesh := _add_child_mesh(parent, torso, robe, Vector3(0.0, 1.15, 0.0))
	if player_character:
		player_torso = torso_mesh
	var shoulders := SphereMesh.new()
	shoulders.radius = 0.48
	shoulders.height = 0.45
	_add_child_mesh(parent, shoulders, armor, Vector3(0.0, 1.63, 0.0), Vector3(1.35, 0.65, 0.9))
	var head := SphereMesh.new()
	head.radius = 0.29
	head.height = 0.58
	_add_child_mesh(parent, head, skin, Vector3(0.0, 2.0, 0.0))
	var hair := SphereMesh.new()
	hair.radius = 0.3
	hair.height = 0.42
	_add_child_mesh(parent, hair, _standard(Color(0.095, 0.085, 0.07), 0.0, 0.92), Vector3(0.0, 2.2, 0.03), Vector3(1.05, 0.65, 1.05))
	var leg := CapsuleMesh.new()
	leg.radius = 0.16
	leg.height = 0.76
	for side in [-1.0, 1.0]:
		var leg_mesh := _add_child_mesh(parent, leg, armor, Vector3(side * 0.19, 0.42, 0.0))
		if player_character:
			if side < 0.0:
				player_left_leg = leg_mesh
			else:
				player_right_leg = leg_mesh
		var boot := CylinderMesh.new()
		boot.top_radius = 0.17
		boot.bottom_radius = 0.2
		boot.height = 0.34
		boot.radial_segments = 8
		_add_child_mesh(parent, boot, _standard(Color(0.12, 0.085, 0.06), 0.0, 0.92), Vector3(side * 0.19, 0.17, -0.045))
		var arm := CapsuleMesh.new()
		arm.radius = 0.13
		arm.height = 0.78
		var arm_mesh := _add_child_mesh(parent, arm, robe, Vector3(side * 0.49, 1.18, 0.0), Vector3.ONE, Vector3(0.0, 0.0, -side * 0.12))
		if player_character:
			if side < 0.0:
				player_left_arm = arm_mesh
			else:
				player_right_arm = arm_mesh
		var bracer := CylinderMesh.new()
		bracer.top_radius = 0.145
		bracer.bottom_radius = 0.17
		bracer.height = 0.38
		bracer.radial_segments = 8
		_add_child_mesh(parent, bracer, armor, Vector3(side * 0.5, 0.91, -0.015), Vector3.ONE, Vector3(0.0, 0.0, -side * 0.12))
	# Layered leather belt, chest harness and embroidered mantle trim.
	var belt := TorusMesh.new()
	belt.inner_radius = 0.34
	belt.outer_radius = 0.4
	belt.rings = 6
	belt.ring_segments = 20
	var belt_mesh := _add_child_mesh(parent, belt, _standard(Color(0.1, 0.065, 0.045), 0.0, 0.88), Vector3(0.0, 0.83, 0.0))
	belt_mesh.rotation.x = PI * 0.5
	var buckle := BoxMesh.new()
	buckle.size = Vector3(0.19, 0.16, 0.07)
	_add_child_mesh(parent, buckle, mat_silver, Vector3(0.0, 0.84, -0.39))
	var tabard := BoxMesh.new()
	tabard.size = Vector3(0.48, 0.68, 0.12)
	_add_child_mesh(parent, tabard, robe, Vector3(0.0, 0.72, -0.34), Vector3.ONE, Vector3(0.04, 0.0, 0.0))
	var collar := TorusMesh.new()
	collar.inner_radius = 0.25
	collar.outer_radius = 0.31
	var collar_mesh := _add_child_mesh(parent, collar, armor, Vector3(0.0, 1.69, 0.0))
	collar_mesh.rotation.x = PI * 0.5
	var eye_mat := _standard(Color(0.025, 0.035, 0.032), 0.0, 0.35)
	var eye := SphereMesh.new()
	eye.radius = 0.026
	eye.height = 0.052
	for side in [-1.0, 1.0]:
		_add_child_mesh(parent, eye, eye_mat, Vector3(side * 0.105, 2.03, -0.258))
	if player_character:
		var pauldron := SphereMesh.new()
		pauldron.radius = 0.31
		pauldron.height = 0.44
		_add_child_mesh(parent, pauldron, mat_rune, Vector3(-0.43, 1.67, -0.02), Vector3(1.0, 0.75, 0.9))


func _make_npc(name_text: String, location: Vector3, robe_color: Color, armor_color: Color) -> Node3D:
	var npc := Node3D.new()
	npc.name = name_text
	npc.position = Vector3(location.x, ground_height(location.x, location.z), location.z)
	_make_humanoid(npc, robe_color, armor_color)
	add_child(npc)
	return npc


func _add_name_label(parent: Node3D, text: String, color: Color) -> void:
	var label := Label3D.new()
	label.text = text
	label.position = Vector3(0.0, 2.95, 0.0)
	label.font_size = 34
	label.pixel_size = 0.005
	label.modulate = color
	label.outline_size = 8
	label.outline_modulate = Color(0.012, 0.025, 0.026)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.fixed_size = true
	parent.add_child(label)


func _build_stalker_model(parent: Node3D) -> void:
	var hide_mat := mat_wood.duplicate() as StandardMaterial3D
	hide_mat.albedo_color = Color(0.62, 0.74, 0.66)
	hide_mat.roughness = 0.74
	var hide_light := mat_stone.duplicate() as StandardMaterial3D
	hide_light.albedo_color = Color(0.48, 0.62, 0.55)
	hide_light.roughness = 0.7
	var dark := _standard(Color(0.035, 0.055, 0.055), 0.0, 0.85)
	var thorn_mat := _standard(Color(0.11, 0.16, 0.14), 0.18, 0.48)
	var body := SphereMesh.new()
	body.radius = 1.0
	body.height = 1.7
	_add_child_mesh(parent, body, hide_mat, Vector3(0.0, 1.05, 0.0), Vector3(1.2, 0.67, 1.85))
	var rib := BoxMesh.new()
	rib.size = Vector3(0.18, 0.82, 1.25)
	for side in [-1.0, 1.0]:
		_add_child_mesh(parent, rib, hide_light, Vector3(side * 0.92, 1.2, -0.02), Vector3.ONE, Vector3(0.0, 0.0, side * -0.18))
	var head := SphereMesh.new()
	head.radius = 0.54
	head.height = 0.9
	_add_child_mesh(parent, head, hide_mat, Vector3(0.0, 1.1, -1.38), Vector3(0.95, 0.76, 1.12))
	var muzzle := SphereMesh.new()
	muzzle.radius = 0.32
	muzzle.height = 0.48
	_add_child_mesh(parent, muzzle, dark, Vector3(0.0, 0.82, -1.92), Vector3(1.0, 0.72, 1.25))
	var jaw := BoxMesh.new()
	jaw.size = Vector3(0.52, 0.18, 0.62)
	_add_child_mesh(parent, jaw, hide_light, Vector3(0.0, 0.62, -1.78), Vector3.ONE, Vector3(0.12, 0.0, 0.0))
	var fang := CylinderMesh.new()
	fang.top_radius = 0.015
	fang.bottom_radius = 0.08
	fang.height = 0.22
	fang.radial_segments = 5
	var fang_material := _standard(Color(0.82, 0.86, 0.75), 0.02, 0.38)
	for side in [-1.0, 1.0]:
		_add_child_mesh(parent, fang, fang_material, Vector3(side * 0.2, 0.7, -2.12), Vector3.ONE, Vector3(PI * 0.5, 0.0, 0.0))
	var eye_mat := _standard(Color(0.95, 0.27, 0.12), 0.0, 0.22)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(1.0, 0.1, 0.03)
	eye_mat.emission_energy_multiplier = 1.9
	var eye := SphereMesh.new()
	eye.radius = 0.075
	eye.height = 0.15
	for side in [-1.0, 1.0]:
		_add_child_mesh(parent, eye, eye_mat, Vector3(side * 0.32, 1.37, -1.78))
		var brow := BoxMesh.new()
		brow.size = Vector3(0.38, 0.1, 0.16)
		_add_child_mesh(parent, brow, dark, Vector3(side * 0.32, 1.49, -1.76), Vector3.ONE, Vector3(0.0, 0.0, side * 0.14))
		var horn := CylinderMesh.new()
		horn.top_radius = 0.015
		horn.bottom_radius = 0.17
		horn.height = 0.62
		horn.radial_segments = 6
		_add_child_mesh(parent, horn, thorn_mat, Vector3(side * 0.46, 1.72, -1.22), Vector3.ONE, Vector3(0.15, 0.0, side * -0.55))
	# Four jointed legs with tendon cuffs and hooked claws.
	for side in [-1.0, 1.0]:
		for front in [-1.0, 1.0]:
			var leg := CapsuleMesh.new()
			leg.radius = 0.15
			leg.height = 1.05
			var z := -0.66 if front < 0.0 else 0.78
			_add_child_mesh(parent, leg, dark, Vector3(side * 0.55, 0.42, z), Vector3.ONE, Vector3(0.18 * front, 0.0, side * 0.06))
			var joint := SphereMesh.new()
			joint.radius = 0.22
			joint.height = 0.34
			_add_child_mesh(parent, joint, hide_light, Vector3(side * 0.55, 0.7, z - 0.05), Vector3(1.0, 0.8, 0.9))
			var cuff := TorusMesh.new()
			cuff.inner_radius = 0.12
			cuff.outer_radius = 0.17
			_add_child_mesh(parent, cuff, thorn_mat, Vector3(side * 0.55, 0.23, z - 0.04))
			for claw_index in range(2):
				var claw := CylinderMesh.new()
				claw.top_radius = 0.01
				claw.bottom_radius = 0.065
				claw.height = 0.25
				claw.radial_segments = 5
				_add_child_mesh(parent, claw, thorn_mat, Vector3(side * (0.49 + claw_index * 0.12), 0.13, z - 0.15), Vector3.ONE, Vector3(PI * 0.45, 0.0, 0.0))
	# Thorn ridge and broken briar growth along the spine.
	for i in range(7):
		var spine := CylinderMesh.new()
		spine.top_radius = 0.015
		spine.bottom_radius = 0.16 if i < 4 else 0.11
		spine.height = 0.72 if i < 4 else 0.5
		spine.radial_segments = 6
		_add_child_mesh(parent, spine, thorn_mat, Vector3(0.0, 1.56, 0.82 - float(i) * 0.37), Vector3.ONE, Vector3(-0.22, 0.0, 0.0))
	# Long segmented tail, with a hooked briar tip.
	for i in range(3):
		var tail := CapsuleMesh.new()
		tail.radius = 0.13 - float(i) * 0.02
		tail.height = 0.7
		_add_child_mesh(parent, tail, hide_mat, Vector3(0.0, 0.86 - float(i) * 0.16, 1.45 + float(i) * 0.48), Vector3.ONE, Vector3(-0.38, 0.0, 0.0))
	var tail_spike := CylinderMesh.new()
	tail_spike.top_radius = 0.01
	tail_spike.bottom_radius = 0.12
	tail_spike.height = 0.48
	tail_spike.radial_segments = 6
	_add_child_mesh(parent, tail_spike, thorn_mat, Vector3(0.0, 0.52, 2.86), Vector3.ONE, Vector3(PI * 0.5, 0.0, 0.0))
	var collar := TorusMesh.new()
	collar.inner_radius = 0.48
	collar.outer_radius = 0.54
	var collar_mesh := _add_child_mesh(parent, collar, mat_silver, Vector3(0.0, 1.04, -0.94))
	collar_mesh.rotation.x = PI * 0.5


func _build_warden_model(parent: Node3D) -> void:
	var stone_dark := mat_stone.duplicate() as StandardMaterial3D
	stone_dark.albedo_color = Color(0.74, 0.82, 0.79)
	stone_dark.metallic = 0.16
	stone_dark.roughness = 0.68
	var stone_light := mat_stone.duplicate() as StandardMaterial3D
	stone_light.albedo_color = Color(1.12, 1.2, 1.12)
	stone_light.metallic = 0.24
	stone_light.roughness = 0.46
	var bronze := _standard(Color(0.48, 0.36, 0.19), 0.82, 0.28)
	var dark_metal := _standard(Color(0.055, 0.085, 0.09), 0.62, 0.42)
	var core_mat := mat_rune.duplicate() as StandardMaterial3D
	core_mat.emission_energy_multiplier = 3.5
	var torso := CapsuleMesh.new()
	torso.radius = 0.95
	torso.height = 3.1
	_add_child_mesh(parent, torso, stone_dark, Vector3(0.0, 3.55, 0.0), Vector3(1.35, 1.0, 0.9))
	var chest := BoxMesh.new()
	chest.size = Vector3(2.7, 1.25, 1.65)
	_add_child_mesh(parent, chest, stone_light, Vector3(0.0, 3.62, -0.15), Vector3.ONE, Vector3(0.06, 0.0, 0.0))
	var head := SphereMesh.new()
	head.radius = 0.68
	head.height = 1.2
	_add_child_mesh(parent, head, stone_dark, Vector3(0.0, 5.4, -0.02), Vector3(1.2, 0.9, 0.84))
	var face_mask := BoxMesh.new()
	face_mask.size = Vector3(1.18, 0.42, 0.28)
	_add_child_mesh(parent, face_mask, stone_light, Vector3(0.0, 5.13, -0.58), Vector3.ONE, Vector3(0.08, 0.0, 0.0))
	var brow := BoxMesh.new()
	brow.size = Vector3(1.35, 0.18, 0.22)
	_add_child_mesh(parent, brow, bronze, Vector3(0.0, 5.62, -0.61))
	var core := SphereMesh.new()
	core.radius = 0.43
	core.height = 0.86
	warden_glow = _add_child_mesh(parent, core, core_mat, Vector3(0.0, 3.52, -1.0))
	var chest_frame := TorusMesh.new()
	chest_frame.inner_radius = 0.48
	chest_frame.outer_radius = 0.64
	_add_child_mesh(parent, chest_frame, bronze, Vector3(0.0, 3.52, -1.31), Vector3(1.0, 0.86, 0.58), Vector3(PI * 0.5, 0.0, 0.0))
	var chest_sig := BoxMesh.new()
	chest_sig.size = Vector3(0.2, 0.84, 0.12)
	_add_child_mesh(parent, chest_sig, bronze, Vector3(0.0, 3.52, -1.48), Vector3.ONE, Vector3(0.0, 0.0, PI * 0.25))
	var eye := BoxMesh.new()
	eye.size = Vector3(0.27, 0.14, 0.12)
	for side in [-1.0, 1.0]:
		_add_child_mesh(parent, eye, core_mat, Vector3(side * 0.31, 5.52, -0.63))
		var cheek := BoxMesh.new()
		cheek.size = Vector3(0.35, 0.52, 0.18)
		_add_child_mesh(parent, cheek, stone_light, Vector3(side * 0.53, 5.18, -0.48), Vector3.ONE, Vector3(0.0, 0.0, side * -0.22))
		var shoulder := BoxMesh.new()
		shoulder.size = Vector3(1.42, 1.2, 1.38)
		_add_child_mesh(parent, shoulder, stone_light, Vector3(side * 1.48, 4.35, 0.0), Vector3.ONE, Vector3(0.0, 0.0, side * -0.1))
		var pauldron_trim := TorusMesh.new()
		pauldron_trim.inner_radius = 0.52
		pauldron_trim.outer_radius = 0.61
		_add_child_mesh(parent, pauldron_trim, bronze, Vector3(side * 1.48, 4.42, 0.0), Vector3(1.15, 0.62, 1.0))
		for spike_index in range(3):
			var spike := CylinderMesh.new()
			spike.top_radius = 0.025
			spike.bottom_radius = 0.16
			spike.height = 0.76
			spike.radial_segments = 6
			_add_child_mesh(parent, spike, bronze, Vector3(side * (1.0 + spike_index * 0.32), 5.02, 0.06), Vector3.ONE, Vector3(0.0, 0.0, side * -0.16))
		var arm := CylinderMesh.new()
		arm.top_radius = 0.52
		arm.bottom_radius = 0.7
		arm.height = 2.05
		arm.radial_segments = 10
		_add_child_mesh(parent, arm, stone_dark, Vector3(side * 1.78, 2.85, 0.03), Vector3.ONE, Vector3(0.0, 0.0, side * -0.12))
		var upper_band := TorusMesh.new()
		upper_band.inner_radius = 0.48
		upper_band.outer_radius = 0.56
		_add_child_mesh(parent, upper_band, bronze, Vector3(side * 1.78, 3.52, 0.03))
		var lower_band := TorusMesh.new()
		lower_band.inner_radius = 0.52
		lower_band.outer_radius = 0.62
		_add_child_mesh(parent, lower_band, bronze, Vector3(side * 1.84, 2.18, -0.03))
		var forearm_plate := BoxMesh.new()
		forearm_plate.size = Vector3(0.58, 0.72, 0.18)
		_add_child_mesh(parent, forearm_plate, stone_light, Vector3(side * 1.82, 2.38, -0.53), Vector3.ONE, Vector3(0.0, 0.0, side * -0.12))
		var fist := SphereMesh.new()
		fist.radius = 0.62
		fist.height = 1.0
		_add_child_mesh(parent, fist, stone_light, Vector3(side * 1.88, 1.72, -0.28), Vector3(1.15, 0.76, 1.05))
		for finger_index in range(4):
			var finger := BoxMesh.new()
			finger.size = Vector3(0.12, 0.34, 0.16)
			var finger_x: float = side * (1.59 + float(finger_index) * 0.18)
			_add_child_mesh(parent, finger, dark_metal, Vector3(finger_x, 1.35, -0.63))
			var claw := CylinderMesh.new()
			claw.top_radius = 0.015
			claw.bottom_radius = 0.075
			claw.height = 0.24
			claw.radial_segments = 5
			_add_child_mesh(parent, claw, bronze, Vector3(finger_x, 1.12, -0.65), Vector3.ONE, Vector3(PI * 0.5, 0.0, 0.0))
		var leg := BoxMesh.new()
		leg.size = Vector3(0.95, 1.7, 1.05)
		_add_child_mesh(parent, leg, stone_dark, Vector3(side * 0.72, 0.76, 0.0), Vector3.ONE, Vector3(0.0, 0.0, side * 0.03))
		var knee := BoxMesh.new()
		knee.size = Vector3(0.82, 0.62, 0.3)
		_add_child_mesh(parent, knee, stone_light, Vector3(side * 0.72, 1.1, -0.57), Vector3.ONE, Vector3(0.0, 0.0, side * 0.04))
		var shin := BoxMesh.new()
		shin.size = Vector3(0.7, 0.92, 0.24)
		_add_child_mesh(parent, shin, stone_light, Vector3(side * 0.72, 0.42, -0.55))
		var boot := BoxMesh.new()
		boot.size = Vector3(1.0, 0.28, 1.22)
		_add_child_mesh(parent, boot, dark_metal, Vector3(side * 0.72, 0.16, -0.25))
		var ankle_ring := TorusMesh.new()
		ankle_ring.inner_radius = 0.27
		ankle_ring.outer_radius = 0.34
		_add_child_mesh(parent, ankle_ring, bronze, Vector3(side * 0.72, 0.29, 0.0), Vector3(1.0, 1.0, 1.0))
	# Layered waist armor, hanging back seals and crown spines.
	var belt := TorusMesh.new()
	belt.inner_radius = 0.72
	belt.outer_radius = 0.84
	_add_child_mesh(parent, belt, bronze, Vector3(0.0, 2.55, 0.0), Vector3(1.25, 0.82, 0.9))
	for side in [-1.0, 1.0]:
		var fauld := BoxMesh.new()
		fauld.size = Vector3(0.68, 0.62, 0.22)
		_add_child_mesh(parent, fauld, stone_light, Vector3(side * 0.5, 2.23, -0.59), Vector3.ONE, Vector3(0.0, 0.0, side * 0.1))
	for i in range(5):
		var shard := CylinderMesh.new()
		shard.top_radius = 0.03
		shard.bottom_radius = 0.18
		shard.height = 0.95
		shard.radial_segments = 6
		_add_child_mesh(parent, shard, stone_light, Vector3((float(i) - 2.0) * 0.38, 5.55 + rng.randf_range(-0.12, 0.18), 0.26), Vector3.ONE, Vector3(0.0, 0.0, PI * 0.5))
	var crown := TorusMesh.new()
	crown.inner_radius = 0.42
	crown.outer_radius = 0.5
	_add_child_mesh(parent, crown, bronze, Vector3(0.0, 5.95, 0.0), Vector3(1.2, 0.55, 1.0))
	var warden_light := _point_light(Vector3(0.0, 3.5, -0.5), Color(0.12, 0.9, 0.65), 1.8, 12.0)
	parent.add_child(warden_light)


func _blade_mesh() -> Mesh:
	var blade := BoxMesh.new()
	blade.size = Vector3(0.11, 0.9, 0.08)
	return blade


func _add_child_mesh(parent: Node3D, mesh: Mesh, material: Material, position: Vector3, scale: Vector3 = Vector3.ONE, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	instance.scale = scale
	instance.rotation = rotation
	parent.add_child(instance)
	return instance


func _build_rain() -> void:
	rain = CPUParticles3D.new()
	rain.name = "Cold rain over the Western March"
	rain.amount = 300 if _is_mobile_target() else 950
	rain.lifetime = 1.25
	rain.emitting = true
	rain.direction = Vector3(-0.08, -1.0, 0.04)
	rain.spread = 4.0
	rain.gravity = Vector3(0.0, -25.0, 0.0)
	rain.initial_velocity_min = 14.0
	rain.initial_velocity_max = 23.0
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(23.0, 10.0, 23.0)
	rain.scale_amount_min = 0.35
	rain.scale_amount_max = 0.75
	rain.position = Vector3(0.0, 9.0, 6.0)
	var drop := BoxMesh.new()
	drop.size = Vector3(0.018, 0.56, 0.018)
	rain.mesh = drop
	var rain_mat := StandardMaterial3D.new()
	rain_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rain_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_mat.albedo_color = Color(0.62, 0.8, 0.84, 0.22)
	rain_mat.emission_enabled = true
	rain_mat.emission = Color(0.18, 0.34, 0.39)
	rain_mat.emission_energy_multiplier = 0.22
	drop.material = rain_mat
	add_child(rain)


func _build_ambience() -> void:
	ambient_player = AudioStreamPlayer.new()
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = 22050.0
	generator.buffer_length = 0.45
	ambient_player.stream = generator
	ambient_player.volume_db = linear_to_db(maxf(0.001, audio_volume))
	add_child(ambient_player)
	ambient_player.play()
	audio_playback = ambient_player.get_stream_playback() as AudioStreamGeneratorPlayback


func _setup_hotspots() -> void:
	hotspots = [
		{"id": "elowen", "title": "Matriarch Elowen", "pos": Vector3(-3.3, 0.0, 2.1), "stage": 0, "hint": "E · Speak with Elowen"},
		{"id": "cart", "title": "The broken courier cart", "pos": Vector3(0.0, 0.0, -22.0), "stage": 1, "hint": "E · Search the courier cart"},
		{"id": "ivo", "title": "Captain Ivo", "pos": Vector3(-7.0, 0.0, -48.0), "stage": 2, "hint": "E · Speak with Captain Ivo"},
		{"id": "soryn", "title": "Soryn of the Covenant", "pos": Vector3(2.0, 0.0, -69.0), "stage": 3, "hint": "E · Speak with Soryn"},
		{"id": "warden", "title": "The Vault Warden", "pos": Vector3(0.0, 0.0, -96.0), "stage": 4, "hint": "E · Enter the resonance circle"},
		{"id": "dungeon_entry", "title": "Whispering Hollow entrance", "pos": Vector3(35.0, 0.0, -42.0), "stage": 2, "hint": "E · Enter Whispering Hollow"},
		{"id": "dungeon_exit", "title": "Whispering Hollow exit", "pos": Vector3(72.0, 0.0, -31.0), "stage": 2, "hint": "E · Return to the March"},
		{"id": "dungeon_echo_1", "title": "First memory echo", "pos": Vector3(79.0, 0.0, -42.0), "stage": 2, "hint": "E · Recover the first memory echo"},
		{"id": "dungeon_echo_2", "title": "Second memory echo", "pos": Vector3(68.5, 0.0, -48.0), "stage": 2, "hint": "E · Recover the second memory echo"},
		{"id": "dungeon_echo_3", "title": "Third memory echo", "pos": Vector3(68.5, 0.0, -36.0), "stage": 2, "hint": "E · Recover the third memory echo"},
		{"id": "mara", "title": "Mara of Mossfield", "pos": Vector3(4.4, 0.0, 10.8), "stage": 0, "hint": "E · Ask Mara about the road"},
		{"id": "workbench", "title": "Greyhaven fieldcraft bench", "pos": Vector3(7.0, 0.0, 17.0), "stage": 1, "hint": "E · Use the fieldcraft bench"},
		{"id": "campfire", "title": "Wayfarer campfire", "pos": Vector3(-4.0, 0.0, 18.0), "stage": 0, "hint": "E · Rest at the campfire"},
		{"id": "homestead", "title": "Wayfarer homestead", "pos": Vector3(22.0, 0.0, 22.0), "stage": 0, "hint": "E · Visit your homestead plot"},
		{"id": "gather_moonleaf_01", "title": "Moonleaf cluster", "pos": Vector3(-15.0, 0.0, -19.0), "stage": 1, "hint": "E · Gather Moonleaf", "resource": "moonleaf"},
		{"id": "gather_moonleaf_02", "title": "Moonleaf cluster", "pos": Vector3(26.0, 0.0, -34.0), "stage": 1, "hint": "E · Gather Moonleaf", "resource": "moonleaf"},
		{"id": "gather_moonleaf_03", "title": "Moonleaf cluster", "pos": Vector3(35.0, 0.0, 29.0), "stage": 1, "hint": "E · Gather Moonleaf", "resource": "moonleaf"},
		{"id": "gather_sunmoss_01", "title": "Sunmoss patch", "pos": Vector3(15.0, 0.0, -72.0), "stage": 1, "hint": "E · Gather Sunmoss", "resource": "sunmoss"},
		{"id": "gather_sunmoss_02", "title": "Sunmoss patch", "pos": Vector3(-23.0, 0.0, -58.0), "stage": 1, "hint": "E · Gather Sunmoss", "resource": "sunmoss"},
		{"id": "gather_ironwood_01", "title": "Ironwood roots", "pos": Vector3(27.0, 0.0, 9.0), "stage": 1, "hint": "E · Gather Ironwood", "resource": "ironwood"},
		{"id": "gather_ironwood_02", "title": "Ironwood roots", "pos": Vector3(-24.0, 0.0, 18.0), "stage": 1, "hint": "E · Gather Ironwood", "resource": "ironwood"}
	]


func _input(event: InputEvent) -> void:
	if event is InputEventScreenDrag and story_started and not dialogue_open and not journal_open:
		var drag := event as InputEventScreenDrag
		var viewport_size := get_viewport().get_visible_rect().size
		var look_zone := Rect2(viewport_size.x * 0.27, 0.0, viewport_size.x * 0.36, viewport_size.y)
		if look_zone.has_point(drag.position):
			camera_yaw -= drag.relative.x * 0.0032 * camera_sensitivity
			camera_pitch = clampf(camera_pitch - drag.relative.y * 0.0027 * camera_sensitivity, -0.48, 0.24)
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and story_started:
		camera_yaw -= event.relative.x * 0.0026 * camera_sensitivity
		camera_pitch = clampf(camera_pitch - event.relative.y * 0.0018 * camera_sensitivity, -0.48, 0.24)
		return
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT and story_started and not dialogue_open and not journal_open and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			_attack("light")
		return
	if event is InputEventJoypadButton:
		var pad_button := event as InputEventJoypadButton
		if pad_button.pressed:
			_handle_controller_button(pad_button.button_index)
		return
	if not event is InputEventKey:
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		if key.keycode == KEY_G:
			is_guarding = false
		return
	match key.keycode:
		KEY_ESCAPE:
			if dialogue_open:
				_close_dialogue()
			elif journal_open:
				_toggle_journal()
			else:
				Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED)
		KEY_TAB:
			if story_started and not dialogue_open:
				_toggle_journal()
		KEY_I:
			if story_started and not dialogue_open:
				_show_field_guide("PACK")
		KEY_M:
			if story_started and not dialogue_open:
				_show_field_guide("ATLAS")
		KEY_K:
			if story_started and not dialogue_open:
				_show_field_guide("CODEX")
		KEY_E:
			if story_started and not dialogue_open and not journal_open:
				_interact()
		KEY_SPACE:
			if story_started and not dialogue_open and not journal_open:
				_attack("light")
		KEY_SHIFT:
			if story_started and not dialogue_open and not journal_open:
				_attack("heavy")
		KEY_Q:
			if story_started and not dialogue_open and not journal_open:
				_attack("spell")
		KEY_R:
			if story_started and not dialogue_open and not journal_open:
				_dodge()
		KEY_G:
			is_guarding = true
		KEY_H:
			if story_started:
				_use_tonic()
		KEY_F:
			if story_started:
				_eat_ration()
		KEY_V:
			if story_started:
				_drink()
		KEY_C:
			if story_started and covenant_pact:
				_toggle_companion_stance()


func _handle_controller_button(button_index: int) -> void:
	if not story_started:
		return
	match button_index:
		JOY_BUTTON_A:
			if not dialogue_open and not journal_open:
				_interact()
		JOY_BUTTON_B:
			if not dialogue_open and not journal_open:
				_dodge()
		JOY_BUTTON_X:
			if not dialogue_open and not journal_open:
				_attack("light")
		JOY_BUTTON_Y:
			if not dialogue_open and not journal_open:
				_attack("spell")
		JOY_BUTTON_RIGHT_SHOULDER:
			if not dialogue_open and not journal_open:
				_attack("heavy")
		JOY_BUTTON_LEFT_SHOULDER:
			if covenant_pact and not dialogue_open and not journal_open:
				_toggle_companion_stance()
		JOY_BUTTON_START:
			if not dialogue_open:
				_toggle_journal()
		JOY_BUTTON_BACK:
			if dialogue_open:
				_close_dialogue()
			elif journal_open:
				_toggle_journal()


func _process(delta: float) -> void:
	elapsed += delta
	message_clock = maxf(0.0, message_clock - delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	if rain and rain.is_inside_tree() and player and player.is_inside_tree():
		rain.global_position = player.global_position + Vector3(0.0, 9.0, 0.0)
	for i in range(map_marker_nodes.size()):
		var mote := map_marker_nodes[i]
		if is_instance_valid(mote):
			var phase := elapsed * 0.75 + float(i) * 1.67
			mote.position.y += sin(phase) * delta * 0.34
			mote.position.x += cos(phase * 0.8) * delta * 0.15
	if stalker_warning_ring and stalker_warning_ring.visible:
		var stalker_pulse := 1.0 + sin(elapsed * 9.0) * 0.12
		stalker_warning_ring.scale = Vector3.ONE * stalker_pulse
	if warden_glow:
		var pulse := 0.76 + sin(elapsed * (2.3 if warden_phase == 3 else 1.2)) * 0.23
		warden_glow.scale = Vector3.ONE * pulse
		if boss_ring and boss_ring.visible:
			var ring_pulse := 0.88 + sin(elapsed * 6.8) * 0.13
			boss_ring.scale = Vector3.ONE * ring_pulse
	if story_started and message_clock <= 0.0 and hud_message:
		hud_message.visible = false
	if story_started:
		hud_clock += delta
		if hud_clock >= 0.15:
			hud_clock = 0.0
			_update_hud()
		ambient_phase += delta
		world_hour = fposmod(world_hour + delta / 180.0, 24.0)
		_update_world_clock()
		if campfire_light:
			campfire_light.light_energy = 2.1 + sin(elapsed * 5.4) * 0.28
		if campfire_flame:
			campfire_flame.scale.y = 1.35 + sin(elapsed * 6.2) * 0.16
		if audio_playback:
			_feed_ambient(delta)


func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	dodge_time = maxf(0.0, dodge_time - delta)
	player_invulnerable = maxf(0.0, player_invulnerable - delta)
	if not story_started or not player:
		return
	var input_x := float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var input_z := float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	var raw := Vector2(input_x, input_z)
	var connected_pads := Input.get_connected_joypads()
	if not connected_pads.is_empty():
		var pad_id := connected_pads[0]
		var stick := Vector2(Input.get_joy_axis(pad_id, JOY_AXIS_LEFT_X), Input.get_joy_axis(pad_id, JOY_AXIS_LEFT_Y))
		if stick.length() > 0.16:
			raw += stick
		var look_stick := Vector2(Input.get_joy_axis(pad_id, JOY_AXIS_RIGHT_X), Input.get_joy_axis(pad_id, JOY_AXIS_RIGHT_Y))
		if look_stick.length() > 0.12 and not dialogue_open and not journal_open:
			camera_yaw -= look_stick.x * delta * 2.3 * camera_sensitivity
			camera_pitch = clampf(camera_pitch - look_stick.y * delta * 1.7 * camera_sensitivity, -0.48, 0.24)
	var forward := Vector3(sin(camera_yaw), 0.0, -cos(camera_yaw))
	var right := Vector3(cos(camera_yaw), 0.0, sin(camera_yaw))
	var wish := Vector3.ZERO
	if raw.length_squared() > 0.01 and not dialogue_open and not journal_open:
		wish = (right * raw.x + forward * -raw.y).normalized()
	if dodge_time > 0.0:
		player.velocity.x = dodge_direction.x * 17.5
		player.velocity.z = dodge_direction.z * 17.5
	else:
		var speed := 6.2 if player_hunger < 88.0 and player_thirst < 88.0 else 4.5
		player.velocity.x = wish.x * speed
		player.velocity.z = wish.z * speed
	if not player.is_on_floor():
		player.velocity.y -= 22.0 * delta
	else:
		player.velocity.y = -0.6
	player.move_and_slide()
	if wish.length_squared() > 0.01:
		player_visual.rotation.y = atan2(-wish.x, -wish.z)
		player_visual.position.y = 0.035 + absf(sin(elapsed * 10.0)) * 0.035
	else:
		player_visual.position.y = lerpf(player_visual.position.y, 0.0, delta * 10.0)
	if player_blade:
		player_blade.rotation.z = lerpf(player_blade.rotation.z, -0.48, delta * 8.0)
	_animate_player_locomotion(delta, wish.length())
	_update_camera(delta)
	player_stamina = minf(100.0, player_stamina + (4.0 if is_guarding else 15.0) * delta)
	player_aether = minf(70.0, player_aether + 6.5 * delta)
	player_hunger = minf(100.0, player_hunger + 0.012 * delta)
	player_thirst = minf(100.0, player_thirst + 0.019 * delta)
	if player_hunger > 92.0 or player_thirst > 95.0:
		player_hp = maxf(1.0, player_hp - 0.65 * delta)
	_tick_enemies(delta)
	_tick_companion(delta)
	save_clock += delta
	autosave_notice_clock += delta
	if save_clock > 24.0:
		save_clock = 0.0
		_save_game()
		if autosave_notice_clock >= 180.0:
			autosave_notice_clock = 0.0
			_toast("Journey autosaved to this device.")


func _animate_player_locomotion(delta: float, movement: float) -> void:
	var blend := 1.0 - exp(-delta * 13.0)
	var gait := sin(elapsed * 10.8) * 0.38 if movement > 0.08 and dodge_time <= 0.0 else 0.0
	if player_left_leg:
		player_left_leg.rotation.x = lerpf(player_left_leg.rotation.x, gait, blend)
	if player_right_leg:
		player_right_leg.rotation.x = lerpf(player_right_leg.rotation.x, -gait, blend)
	if attack_cooldown < 0.14:
		if player_left_arm:
			player_left_arm.rotation.x = lerpf(player_left_arm.rotation.x, -gait * 0.55, blend)
		if player_right_arm:
			player_right_arm.rotation.x = lerpf(player_right_arm.rotation.x, gait * 0.55, blend)
	if player_torso:
		player_torso.scale.y = 1.0 + sin(elapsed * 2.1) * 0.012


func _update_camera(delta: float) -> void:
	if not camera or not player:
		return
	var focus := player.global_position + Vector3(0.0, 1.22, 0.0)
	var elevation := 4.4 + camera_pitch * 5.5
	var desired := player.global_position + Vector3(sin(camera_yaw) * camera_distance, elevation, cos(camera_yaw) * camera_distance)
	camera.global_position = camera.global_position.lerp(desired, 1.0 - exp(-delta * 5.5))
	camera.look_at(focus, Vector3.UP)


func _attack(kind: String) -> void:
	if attack_cooldown > 0.0 or not story_started or dialogue_open or journal_open:
		return
	var cost := 9.0 if kind == "light" else (18.0 if kind == "heavy" else 0.0)
	if kind == "spell":
		if player_aether < 12.0:
			_toast("Your Aether is too low.")
			return
		player_aether -= 12.0
		attack_cooldown = 0.62
		_cast_ember()
		_update_hud()
		return
	if player_stamina < cost:
		_toast("Too winded. Guard or wait for your breath.")
		return
	player_stamina -= cost
	attack_cooldown = 0.36 if kind == "light" else 0.66
	if player_blade:
		player_blade.rotation.z = 0.85 if kind == "light" else 1.32
		var tween := create_tween()
		tween.tween_property(player_blade, "rotation:z", -0.48, 0.26 if kind == "light" else 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if player_right_arm:
		player_right_arm.rotation.x = -0.82 if kind == "light" else -1.18
		var arm_tween := create_tween()
		arm_tween.tween_property(player_right_arm, "rotation:x", 0.0, 0.3 if kind == "light" else 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var damage := (14.0 if kind == "light" else 31.0) + float(weapon_rank) * (4.0 if kind == "light" else 8.0)
	var nearest_distance := 999.0
	var target_name := ""
	for i in range(pylons.size()):
		var pylon := pylons[i]
		if is_instance_valid(pylon) and pylon.visible and warden_active and not warden_down:
			var dist := _flat_distance(player.global_position, pylon.global_position)
			if dist < nearest_distance:
				nearest_distance = dist
				target_name = "pylon:%d" % i
	if stalker_active and not stalker_dead:
		var dist := _flat_distance(player.global_position, stalker.global_position)
		if dist < nearest_distance:
			nearest_distance = dist
			target_name = "stalker"
	if warden_active and not warden_down:
		var dist := _flat_distance(player.global_position, warden.global_position)
		if dist < nearest_distance:
			nearest_distance = dist
			target_name = "warden"
	if nearest_distance <= 5.0:
		if target_name.begins_with("pylon:"):
			var pylon_index := int(target_name.get_slice(":", 1))
			_break_pylon(pylon_index)
		elif target_name == "stalker":
			_damage_stalker(damage)
		elif target_name == "warden":
			var dealt := damage
			if pylons_left > 0:
				dealt *= 0.24
				_toast("The pylons veil the Warden. Break their resonance.")
			_damage_warden(dealt, Color(0.16, 0.94, 0.67))
	else:
		_spawn_burst(player.global_position + Vector3(0.0, 1.15, 0.0) + player_visual.global_basis.z * -1.4, Color(0.62, 0.78, 0.7), 8)
	_update_hud()


func _cast_ember() -> void:
	var origin := player.global_position + Vector3(0.0, 1.3, 0.0)
	var forward := -player_visual.global_basis.z
	var target := origin + forward * 12.0
	var chosen := ""
	var chosen_dist := 13.0
	if stalker_active and not stalker_dead:
		var d := _flat_distance(player.global_position, stalker.global_position)
		if d < chosen_dist:
			chosen = "stalker"
			chosen_dist = d
	if warden_active and not warden_down:
		var d := _flat_distance(player.global_position, warden.global_position)
		if d < chosen_dist:
			chosen = "warden"
			chosen_dist = d
	for i in range(pylons.size()):
		if pylons[i].visible and warden_active:
			var d := _flat_distance(player.global_position, pylons[i].global_position)
			if d < chosen_dist:
				chosen = "pylon:%d" % i
				chosen_dist = d
	if chosen == "":
		_spawn_burst(target, Color(1.0, 0.43, 0.12), 16)
		_toast("The Ember lance fades into the rain.")
	else:
		var target_position: Vector3
		if chosen == "stalker":
			target_position = stalker.global_position + Vector3(0.0, 1.0, 0.0)
		elif chosen == "warden":
			target_position = warden.global_position + Vector3(0.0, 3.0, 0.0)
		else:
			target_position = pylons[int(chosen.get_slice(":", 1))].global_position + Vector3(0.0, 1.5, 0.0)
		_spawn_bolt(origin, target_position, Color(1.0, 0.42, 0.11))
		if chosen == "stalker":
			_damage_stalker(34.0)
		elif chosen == "warden":
			_damage_warden(8.0 if pylons_left > 0 else 29.0, Color(1.0, 0.38, 0.1))
		else:
			_break_pylon(int(chosen.get_slice(":", 1)))
	_update_hud()


func _break_pylon(index: int) -> void:
	if index < 0 or index >= pylons.size() or not pylons[index].visible or not warden_active:
		return
	pylons[index].visible = false
	pylons_left = max(0, pylons_left - 1)
	_spawn_burst(pylons[index].global_position + Vector3(0.0, 1.3, 0.0), Color(0.12, 0.96, 0.62), 26)
	player_xp += 14
	_level_up_if_ready()
	_toast("Resonance pylon broken · %d remain" % pylons_left)
	if pylons_left == 0:
		_toast("The Warden's core is exposed. Strike true.")
	_update_hud()


func _damage_stalker(amount: float) -> void:
	if stalker_dead:
		return
	stalker_health = maxf(0.0, stalker_health - amount)
	_spawn_burst(stalker.global_position + Vector3(0.0, 1.0, 0.0), Color(0.82, 0.34, 0.2), 12)
	if stalker_health <= 0.0:
		stalker_dead = true
		stalker_active = false
		stalker_windup = 0.0
		if stalker_warning_ring:
			stalker_warning_ring.visible = false
		stalker.visible = false
		player_xp += 42
		_level_up_if_ready()
		gold += 5
		_toast("The Briar Stalker yields · a copper button lies beneath its collar.")
		_save_game()
	else:
		_toast("Briar Stalker · %d vitality" % roundi(stalker_health))
	_update_hud()


func _damage_warden(amount: float, impact_color: Color) -> void:
	if warden_down:
		return
	warden_health = maxf(0.0, warden_health - amount)
	_spawn_burst(warden.global_position + Vector3(0.0, 3.4, 0.0), impact_color, 18)
	var new_phase := 1 if warden_health > 216.0 else (2 if warden_health > 86.0 else 3)
	if new_phase > warden_phase:
		warden_phase = new_phase
		enemy_cooldown = 1.2
		_toast("The Warden enters phase %d · resonance surges." % warden_phase)
	if warden_health <= 0.0:
		warden_down = true
		warden_active = false
		boss_ring.visible = false
		player_xp += 120
		_level_up_if_ready()
		gold += 40
		_all_ending_text = "The Vault falls quiet. The being before you is no longer an enemy: it is a keeper, a prisoner, or the last ember of a power that shaped the world."
		_toast("The Vault Warden kneels. Choose the future of the breach.")
		_save_game()
		_open_ending()
	_update_hud()


func _dodge() -> void:
	if player_stamina < 16.0 or dodge_time > 0.0:
		_toast("Too little stamina to roll.")
		return
	var raw := Vector3(float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)), 0.0, float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W)))
	dodge_direction = (-player_visual.global_basis.z if raw.length_squared() < 0.01 else (Vector3(cos(camera_yaw), 0.0, sin(camera_yaw)) * raw.x + Vector3(sin(camera_yaw), 0.0, -cos(camera_yaw)) * -raw.z).normalized())
	dodge_time = 0.38
	player_invulnerable = 0.42
	player_stamina -= 16.0
	if player_visual:
		player_visual.rotation.z = 0.52 if dodge_direction.x >= 0.0 else -0.52
		var roll_tween := create_tween()
		roll_tween.tween_property(player_visual, "rotation:z", 0.0, 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_spawn_burst(player.global_position + Vector3(0.0, 0.65, 0.0), Color(0.55, 0.77, 0.73), 9)
	_update_hud()


func _tick_enemies(delta: float) -> void:
	if stalker_active and not stalker_dead:
		var distance := _flat_distance(player.global_position, stalker.global_position)
		stalker_attack_cooldown = maxf(0.0, stalker_attack_cooldown - delta)
		if distance < 26.0:
			var toward := player.global_position - stalker.global_position
			toward.y = 0.0
			if distance > 2.85:
				stalker_windup = 0.0
				if stalker_warning_ring:
					stalker_warning_ring.visible = false
				toward = toward.normalized()
				stalker.global_position += toward * (2.8 if distance > 8.0 else 1.45) * delta
				stalker.global_position.y = ground_height(stalker.global_position.x, stalker.global_position.z)
				stalker.look_at(Vector3(player.global_position.x, stalker.global_position.y + 0.1, player.global_position.z), Vector3.UP)
			elif stalker_windup <= 0.0 and stalker_attack_cooldown <= 0.0:
				stalker_windup = 0.78
				stalker_attack_cooldown = 3.0
				if stalker_warning_ring:
					stalker_warning_ring.visible = true
					stalker_warning_ring.global_position = Vector3(player.global_position.x, ground_height(player.global_position.x, player.global_position.z) + 0.08, player.global_position.z)
				_toast("The Briar Stalker coils for a lunge. Dodge or guard!")
			elif stalker_windup > 0.0:
				stalker_windup = maxf(0.0, stalker_windup - delta)
				if stalker_warning_ring:
					stalker_warning_ring.global_position = Vector3(player.global_position.x, ground_height(player.global_position.x, player.global_position.z) + 0.08, player.global_position.z)
				if stalker_windup <= 0.0:
					if distance < 3.25:
						_enemy_strike(18.0, "The Briar Stalker lunges through the rain.")
						_spawn_burst(player.global_position + Vector3(0.0, 0.35, 0.0), Color(0.95, 0.3, 0.14), 12)
					else:
						_toast("You evade the Briar Stalker's lunge.")
					if stalker_warning_ring:
						stalker_warning_ring.visible = false
					stalker_attack_cooldown = 1.8
		else:
			stalker_windup = 0.0
			if stalker_warning_ring:
				stalker_warning_ring.visible = false
	if warden_active and not warden_down:
		var distance := _flat_distance(player.global_position, warden.global_position)
		if distance < 39.0:
			if distance > 4.8:
				var toward := player.global_position - warden.global_position
				toward.y = 0.0
				warden.global_position += toward.normalized() * (1.25 if warden_phase < 3 else 1.7) * delta
				warden.global_position.y = ground_height(warden.global_position.x, warden.global_position.z) + 0.75
				warden.look_at(Vector3(player.global_position.x, warden.global_position.y + 0.75, player.global_position.z), Vector3.UP)
			enemy_cooldown -= delta
			if enemy_cooldown < 0.9:
				boss_ring.visible = true
				boss_ring.global_position = Vector3(player.global_position.x, ground_height(player.global_position.x, player.global_position.z) + 0.14, player.global_position.z)
				boss_ring.scale = Vector3.ONE * (1.2 + sin(elapsed * 7.0) * 0.08)
			if enemy_cooldown <= 0.0:
				if distance < (7.0 if warden_phase == 3 else 5.6):
					var damage := 21.0 if warden_phase < 3 else 31.0
					_enemy_strike(damage, "The Warden's resonance crashes down.")
					_spawn_burst(player.global_position + Vector3(0.0, 0.5, 0.0), Color(0.3, 0.95, 0.72), 18)
				else:
					_toast("The resonance wave breaks against empty air.")
				boss_ring.visible = false
				enemy_cooldown = 3.4 if warden_phase < 3 else 2.65
		else:
			boss_ring.visible = false


func _enemy_strike(damage: float, message: String) -> void:
	if dodge_time > 0.0 or player_invulnerable > 0.0:
		_toast("You slip through the strike. The enemy is open.")
		player_stamina = minf(100.0, player_stamina + 8.0)
		return
	var actual := damage * combat_difficulty * (0.28 if is_guarding else 1.0) * (1.0 - float(armor_rank) * 0.08) * (1.15 if new_game_plus else 1.0)
	player_hp = maxf(1.0, player_hp - actual)
	player_invulnerable = 0.55
	_toast(message if not is_guarding else "Your guard turns the blow aside.")
	if player_hp <= 1.1:
		if covenant_pact and companion_revive_day != world_day:
			companion_revive_day = world_day
			player_hp = 55.0
			player_stamina = 100.0
			player_aether = maxf(player_aether, 35.0)
			companion_heal_cooldown = 26.0
			if soryn_companion:
				soryn_companion.global_position = player.global_position + Vector3(1.6, 0.0, 1.4)
			_spawn_burst(player.global_position + Vector3(0.0, 1.0, 0.0), Color(0.34, 0.92, 0.63), 30)
			_toast("Soryn's covenant revives you · once each day. The debt is not forgotten.")
		else:
			player.global_position = Vector3(0.0, ground_height(0.0, 6.0), 6.0)
			player_hp = 47.0
			player_stamina = 100.0
			_toast("You retreat to Greyhaven. The March gives you one more chance.")
		_save_game()
	_update_hud()


func _use_tonic() -> void:
	if tonics <= 0:
		_toast("Your field tonic pouch is empty.")
		return
	if player_hp >= 98.0:
		_toast("Your vitality is already steady.")
		return
	tonics -= 1
	player_hp = minf(100.0, player_hp + 42.0)
	_spawn_burst(player.global_position + Vector3(0.0, 1.0, 0.0), Color(0.35, 0.95, 0.54), 20)
	_toast("Field tonic · vitality restored.")
	_update_hud()
	_save_game()


func _eat_ration() -> void:
	if rations <= 0:
		_toast("No trail rations remain.")
		return
	rations -= 1
	player_hunger = maxf(0.0, player_hunger - 40.0)
	player_stamina = minf(100.0, player_stamina + 22.0)
	_toast("Trail ration · hunger eased.")
	_update_hud()


func _drink() -> void:
	player_thirst = maxf(0.0, player_thirst - 38.0)
	player_aether = minf(70.0, player_aether + 9.0)
	_toast("Rainwater · thirst eased.")
	_update_hud()


func _flat_distance(a: Vector3, b: Vector3) -> float:
	var delta := a - b
	delta.y = 0.0
	return delta.length()


func _spawn_burst(at: Vector3, color: Color, amount: int) -> void:
	var particles := CPUParticles3D.new()
	particles.position = at
	particles.one_shot = true
	particles.emitting = true
	particles.amount = amount
	particles.lifetime = 0.65
	particles.direction = Vector3(0.0, 1.0, 0.0)
	particles.spread = 180.0
	particles.gravity = Vector3(0.0, -5.0, 0.0)
	particles.initial_velocity_min = 1.5
	particles.initial_velocity_max = 5.0
	particles.scale_amount_min = 0.14
	particles.scale_amount_max = 0.42
	var sparkle := SphereMesh.new()
	sparkle.radius = 0.09
	sparkle.height = 0.18
	var sparkle_mat := _standard(color, 0.0, 0.2)
	sparkle_mat.emission_enabled = true
	sparkle_mat.emission = color
	sparkle_mat.emission_energy_multiplier = 1.8
	sparkle.material = sparkle_mat
	particles.draw_pass_1 = sparkle
	add_child(particles)
	get_tree().create_timer(1.2).timeout.connect(func():
		if is_instance_valid(particles):
			particles.queue_free()
	)


func _spawn_bolt(from: Vector3, to: Vector3, color: Color) -> void:
	var bolt := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.21
	sphere.height = 0.42
	bolt.mesh = sphere
	var material := _standard(color, 0.0, 0.15)
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 3.5
	bolt.material_override = material
	bolt.position = from
	add_child(bolt)
	var travel := create_tween()
	travel.tween_property(bolt, "global_position", to, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	travel.tween_callback(func():
		_spawn_burst(to, color, 15)
		if is_instance_valid(bolt):
			bolt.queue_free()
	)


func _feed_ambient(delta: float) -> void:
	if not audio_playback:
		return
	var frames := int(22050.0 * delta)
	for i in range(frames):
		ambient_phase += TAU * 55.0 / 22050.0
		var chord := sin(ambient_phase) * 0.034 + sin(ambient_phase * 1.498) * 0.018 + sin(ambient_phase * 2.01) * 0.008
		var wind := sin(ambient_phase * 0.031 + elapsed * 0.2) * 0.012
		audio_playback.push_frame(Vector2(chord + wind, chord * 0.97 + wind * 0.92))


func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 5
	add_child(ui_layer)
	var root := Control.new()
	root.name = "Frontier interface"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(root)

	var objective_card := PanelContainer.new()
	objective_card.position = Vector2(28.0, 25.0)
	objective_card.size = Vector2(430.0, 122.0)
	objective_card.add_theme_stylebox_override("panel", _panel_style(Color(0.018, 0.037, 0.043, 0.86), Color(0.30, 0.52, 0.46, 0.48)))
	objective_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(objective_card)
	var objective_box := VBoxContainer.new()
	objective_box.add_theme_constant_override("separation", 3)
	objective_card.add_child(objective_box)
	objective_kicker = _label(objective_box, "ACT I  ·  THE WESTERN MARCH", 13, Color(0.43, 0.78, 0.68))
	hud_objective = _label(objective_box, "A light burns below Briarwood.", 20, Color(0.92, 0.91, 0.81))
	hud_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud_objective.custom_minimum_size.y = 62.0

	var region := _label(root, "AETHERION     /     WESTERN MARCH", 13, Color(0.74, 0.81, 0.76))
	region.anchor_left = 1.0
	region.anchor_right = 1.0
	region.offset_left = -370.0
	region.offset_right = -28.0
	region.offset_top = 33.0
	region.offset_bottom = 56.0
	region.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	world_clock_label = _label(root, "DAY 01  ·  09:00", 12, Color(0.78, 0.82, 0.72))
	world_clock_label.anchor_left = 1.0
	world_clock_label.anchor_right = 1.0
	world_clock_label.offset_left = -370.0
	world_clock_label.offset_right = -28.0
	world_clock_label.offset_top = 57.0
	world_clock_label.offset_bottom = 78.0
	world_clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	world_clock_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	region.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.8))
	region.add_theme_constant_override("shadow_offset_x", 1)
	region.add_theme_constant_override("shadow_offset_y", 2)

	var status_card := PanelContainer.new()
	status_card.position = Vector2(28.0, 698.0)
	status_card.size = Vector2(385.0, 170.0)
	status_card.add_theme_stylebox_override("panel", _panel_style(Color(0.018, 0.035, 0.041, 0.88), Color(0.25, 0.43, 0.39, 0.38)))
	status_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(status_card)
	var status := VBoxContainer.new()
	status.add_theme_constant_override("separation", 4)
	status_card.add_child(status)
	var hp_row := HBoxContainer.new()
	status.add_child(hp_row)
	health_label = _label(hp_row, "VITALITY  100", 12, Color(0.9, 0.77, 0.69))
	hp_row.add_child(_spacer())
	hud_health = _bar(status, Color(0.76, 0.2, 0.17))
	var st_row := HBoxContainer.new()
	status.add_child(st_row)
	stamina_label = _label(st_row, "STAMINA  100", 12, Color(0.76, 0.83, 0.67))
	st_row.add_child(_spacer())
	hud_stamina = _bar(status, Color(0.57, 0.72, 0.37))
	var mp_row := HBoxContainer.new()
	status.add_child(mp_row)
	aether_label = _label(mp_row, "AETHER  70", 12, Color(0.62, 0.81, 0.82))
	mp_row.add_child(_spacer())
	hud_aether = _bar(status, Color(0.14, 0.64, 0.68))
	var needs := _label(status, "HUNGER  12     ·     THIRST  16     ·     TONICS  2", 11, Color(0.67, 0.74, 0.7))
	needs.name = "Survival readout"

	var center_dot := Label.new()
	center_dot.text = "·"
	center_dot.add_theme_font_size_override("font_size", 30)
	center_dot.add_theme_color_override("font_color", Color(0.85, 0.94, 0.83, 0.82))
	center_dot.anchor_left = 0.5
	center_dot.anchor_right = 0.5
	center_dot.anchor_top = 0.5
	center_dot.anchor_bottom = 0.5
	center_dot.offset_left = -8.0
	center_dot.offset_right = 8.0
	center_dot.offset_top = -15.0
	center_dot.offset_bottom = 15.0
	center_dot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center_dot)

	hud_hint = _label(root, "", 15, Color(0.93, 0.9, 0.77))
	hud_hint.anchor_left = 0.5
	hud_hint.anchor_right = 0.5
	hud_hint.anchor_top = 1.0
	hud_hint.anchor_bottom = 1.0
	hud_hint.offset_left = -290.0
	hud_hint.offset_right = 290.0
	hud_hint.offset_top = -91.0
	hud_hint.offset_bottom = -62.0
	hud_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_hint.visible = false
	hud_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE

	hud_message = _label(root, "", 17, Color(0.92, 0.88, 0.71))
	hud_message.anchor_left = 0.5
	hud_message.anchor_right = 0.5
	hud_message.offset_left = -440.0
	hud_message.offset_right = 440.0
	hud_message.offset_top = 166.0
	hud_message.offset_bottom = 204.0
	hud_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_message.visible = false
	hud_message.mouse_filter = Control.MOUSE_FILTER_IGNORE

	hud_boss_name = _label(root, "THE VAULT WARDEN", 12, Color(0.63, 0.91, 0.79))
	hud_boss_name.anchor_left = 0.5
	hud_boss_name.anchor_right = 0.5
	hud_boss_name.offset_left = -200.0
	hud_boss_name.offset_right = 200.0
	hud_boss_name.offset_top = 28.0
	hud_boss_name.offset_bottom = 49.0
	hud_boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_boss_name.visible = false
	hud_boss_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_boss = _bar(root, Color(0.18, 0.69, 0.49))
	hud_boss.anchor_left = 0.5
	hud_boss.anchor_right = 0.5
	hud_boss.offset_left = -210.0
	hud_boss.offset_right = 210.0
	hud_boss.offset_top = 53.0
	hud_boss.offset_bottom = 63.0
	hud_boss.visible = false
	hud_boss.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var controls := _label(root, "WASD MOVE  ·  SPACE STRIKE  ·  SHIFT HEAVY  ·  Q EMBER  ·  R DODGE  ·  G GUARD  ·  E SPEAK  ·  TAB QUESTS  ·  I PACK  ·  M ATLAS  ·  K CODEX", 10, Color(0.68, 0.77, 0.72, 0.82))
	controls.anchor_left = 1.0
	controls.anchor_right = 1.0
	controls.anchor_top = 1.0
	controls.anchor_bottom = 1.0
	controls.offset_left = -620.0
	controls.offset_right = -26.0
	controls.offset_top = -42.0
	controls.offset_bottom = -18.0
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	controls.mouse_filter = Control.MOUSE_FILTER_IGNORE

	dialogue_panel = PanelContainer.new()
	dialogue_panel.anchor_left = 0.5
	dialogue_panel.anchor_right = 0.5
	dialogue_panel.anchor_top = 1.0
	dialogue_panel.anchor_bottom = 1.0
	dialogue_panel.offset_left = -370.0
	dialogue_panel.offset_right = 370.0
	dialogue_panel.offset_top = -322.0
	dialogue_panel.offset_bottom = -24.0
	dialogue_panel.custom_minimum_size = Vector2(740.0, 290.0)
	dialogue_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.014, 0.029, 0.034, 0.97), Color(0.37, 0.62, 0.51, 0.68)))
	dialogue_panel.visible = false
	dialogue_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(dialogue_panel)
	var dialog_box := VBoxContainer.new()
	dialog_box.add_theme_constant_override("separation", 8)
	dialogue_panel.add_child(dialog_box)
	dialog_title = _label(dialog_box, "", 19, Color(0.67, 0.9, 0.76))
	dialog_body = RichTextLabel.new()
	dialog_body.bbcode_enabled = true
	dialog_body.fit_content = true
	dialog_body.scroll_active = false
	dialog_body.custom_minimum_size.y = 68.0
	dialog_body.add_theme_font_size_override("normal_font_size", 15)
	dialog_body.add_theme_color_override("default_color", Color(0.89, 0.9, 0.82))
	dialog_box.add_child(dialog_body)
	dialogue_choices = VBoxContainer.new()
	dialogue_choices.add_theme_constant_override("separation", 5)
	dialog_box.add_child(dialogue_choices)

	journal_panel = PanelContainer.new()
	journal_panel.anchor_left = 0.5
	journal_panel.anchor_right = 0.5
	journal_panel.anchor_top = 0.5
	journal_panel.anchor_bottom = 0.5
	journal_panel.offset_left = -360.0
	journal_panel.offset_right = 360.0
	journal_panel.offset_top = -300.0
	journal_panel.offset_bottom = 300.0
	journal_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.015, 0.03, 0.034, 0.97), Color(0.34, 0.56, 0.48, 0.7)))
	journal_panel.visible = false
	journal_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(journal_panel)
	var journal_box := VBoxContainer.new()
	journal_box.add_theme_constant_override("separation", 12)
	journal_panel.add_child(journal_box)
	field_guide_title = _label(journal_box, "FIELD JOURNAL  ·  THE WESTERN MARCH", 15, Color(0.57, 0.85, 0.7))
	var journal_tabs := HBoxContainer.new()
	journal_tabs.add_theme_constant_override("separation", 5)
	journal_box.add_child(journal_tabs)
	for page in ["QUESTS", "PACK", "ATLAS", "CODEX", "HELP", "SETTINGS"]:
		var tab := _button(page, false)
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.pressed.connect(_show_field_guide_page.bind(page))
		journal_tabs.add_child(tab)
	atlas_map_view = TextureRect.new()
	atlas_map_view.name = "Atlas map"
	atlas_map_view.custom_minimum_size = Vector2(300.0, 250.0)
	atlas_map_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	atlas_map_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	atlas_map_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	atlas_map_view.visible = false
	journal_box.add_child(atlas_map_view)
	var journal_text := RichTextLabel.new()
	journal_text.name = "Journal text"
	field_guide_text = journal_text
	journal_text.bbcode_enabled = true
	journal_text.fit_content = true
	journal_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	journal_text.add_theme_font_size_override("normal_font_size", 15)
	journal_text.add_theme_color_override("default_color", Color(0.88, 0.89, 0.81))
	journal_box.add_child(journal_text)
	settings_controls = VBoxContainer.new()
	settings_controls.add_theme_constant_override("separation", 5)
	settings_controls.visible = false
	journal_box.add_child(settings_controls)
	_add_setting_slider(settings_controls, "Camera sensitivity", 0.5, 2.0, 0.05, camera_sensitivity, _set_camera_sensitivity)
	_add_setting_slider(settings_controls, "Camera distance", 6.0, 13.0, 0.5, camera_distance, _set_camera_distance)
	_add_setting_slider(settings_controls, "Ambient sound", 0.0, 1.0, 0.01, audio_volume, _set_audio_volume)
	_add_setting_slider(settings_controls, "Text size", 0.8, 1.6, 0.05, text_scale, _set_text_scale)
	_add_setting_slider(settings_controls, "Combat difficulty", 0.75, 1.5, 0.05, combat_difficulty, _set_combat_difficulty)
	var journal_actions := HBoxContainer.new()
	journal_actions.add_theme_constant_override("separation", 8)
	journal_box.add_child(journal_actions)
	var save_button := _button("SAVE JOURNEY", false)
	save_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	save_button.pressed.connect(_manual_save)
	journal_actions.add_child(save_button)
	var export_button := _button("EXPORT", false)
	export_button.pressed.connect(_open_export_save_dialog)
	journal_actions.add_child(export_button)
	var import_button := _button("IMPORT", false)
	import_button.pressed.connect(_open_import_save_dialog)
	journal_actions.add_child(import_button)
	var close_journal := _button("Close journal  ·  Tab", true)
	close_journal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close_journal.pressed.connect(_toggle_journal)
	journal_actions.add_child(close_journal)
	export_save_dialog = FileDialog.new()
	export_save_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	export_save_dialog.access = FileDialog.ACCESS_FILESYSTEM
	export_save_dialog.add_filter("*.elyndra", "ELYNDRA Journey Backup")
	export_save_dialog.current_file = "ELYNDRA-Journey.elyndra"
	export_save_dialog.file_selected.connect(_export_save_to_path)
	root.add_child(export_save_dialog)
	import_save_dialog = FileDialog.new()
	import_save_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	import_save_dialog.access = FileDialog.ACCESS_FILESYSTEM
	import_save_dialog.add_filter("*.elyndra", "ELYNDRA Journey Backup")
	import_save_dialog.file_selected.connect(_import_save_from_path)
	root.add_child(import_save_dialog)

	title_panel = Control.new()
	title_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(title_panel)
	var veil := ColorRect.new()
	veil.color = Color(0.005, 0.012, 0.017, 0.72)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	title_panel.add_child(veil)
	var title_box := PanelContainer.new()
	title_box.anchor_left = 0.075
	title_box.anchor_right = 0.63
	title_box.anchor_top = 0.14
	title_box.anchor_bottom = 0.85
	title_box.add_theme_stylebox_override("panel", _panel_style(Color(0.014, 0.033, 0.037, 0.94), Color(0.38, 0.67, 0.55, 0.68)))
	title_panel.add_child(title_box)
	var title_content := VBoxContainer.new()
	title_content.add_theme_constant_override("separation", 11)
	title_box.add_child(title_content)
	_label(title_content, "E L Y N D R A     /     A E T H E R I O N", 14, Color(0.52, 0.82, 0.71))
	var game_title := _label(title_content, "ELYNDRA:\nTHE AGE OF ETERNITY", 37, Color(0.95, 0.92, 0.8))
	game_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var game_subtitle := _label(title_content, "THE FIRST FRONTIER", 17, Color(0.58, 0.89, 0.72))
	game_subtitle.add_theme_color_override("font_color", Color(0.58, 0.89, 0.72))
	_label(title_content, "A story can begin with a missing child. This one begins with the voice that called her into the rain.", 16, Color(0.8, 0.85, 0.79)).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var divider := HSeparator.new()
	divider.add_theme_color_override("separator_color", Color(0.38, 0.62, 0.52, 0.6))
	title_content.add_child(divider)
	_label(title_content, "AURELION'S WESTERN MARCH IS QUIET. TOO QUIET.", 12, Color(0.65, 0.79, 0.7))
	_label(title_content, "Three wagons vanished. A green light burns below Briarwood. Somewhere under the roots, a dead man's voice is speaking through a child's mouth.", 15, Color(0.87, 0.88, 0.8)).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label(title_content, "Explore · survive · choose what deserves to remain free.", 14, Color(0.62, 0.79, 0.68))
	_label(title_content, "LOCAL JOURNEY SLOT", 11, Color(0.57, 0.78, 0.69))
	save_slot_selector = OptionButton.new()
	save_slot_selector.add_item("Slot 1 · Wayfarer")
	save_slot_selector.add_item("Slot 2 · Wanderer")
	save_slot_selector.add_item("Slot 3 · Pilgrim")
	save_slot_selector.selected = 0
	save_slot_selector.item_selected.connect(_on_save_slot_selected)
	title_content.add_child(save_slot_selector)
	var start_button := _button("BEGIN THE FIRST FRONTIER", true)
	start_button.pressed.connect(_start_new_game)
	title_content.add_child(start_button)
	var continue_button := _button("CONTINUE JOURNEY", false)
	continue_button.name = "Continue button"
	continue_button.visible = FileAccess.file_exists(_save_path()) or FileAccess.file_exists(_backup_path())
	continue_button.pressed.connect(_continue_game)
	title_content.add_child(continue_button)
	var title_foot := _label(title_content, "MOUSE LOOK · WASD MOVE · TAB FIELD JOURNAL", 11, Color(0.5, 0.64, 0.59))
	title_foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _label(parent: Node, text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _spacer() -> Control:
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return spacer


func _bar(parent: Node, fill_color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(320.0, 10.0)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.show_percentage = false
	bar.max_value = 100.0
	bar.value = 100.0
	bar.add_theme_stylebox_override("background", _panel_style(Color(0.055, 0.08, 0.078, 0.94), Color(0.22, 0.31, 0.29, 0.4)))
	var fill := _panel_style(fill_color, fill_color.lightened(0.12))
	bar.add_theme_stylebox_override("fill", fill)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(bar)
	return bar


func _button(text: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0.0, 43.0 if primary else 34.0)
	button.add_theme_font_size_override("font_size", 14 if primary else 12)
	button.add_theme_color_override("font_color", Color(0.93, 0.93, 0.83))
	button.add_theme_color_override("font_hover_color", Color(1.0, 0.98, 0.84))
	button.add_theme_stylebox_override("normal", _panel_style(Color(0.08, 0.22, 0.19, 0.96) if primary else Color(0.035, 0.08, 0.08, 0.96), Color(0.37, 0.69, 0.55, 0.75)))
	button.add_theme_stylebox_override("hover", _panel_style(Color(0.12, 0.31, 0.25, 0.99), Color(0.58, 0.85, 0.65, 0.95)))
	button.add_theme_stylebox_override("pressed", _panel_style(Color(0.04, 0.13, 0.12, 1.0), Color(0.45, 0.76, 0.58, 0.9)))
	button.focus_mode = Control.FOCUS_NONE
	return button


func _panel_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.border_width_left = 1
	style.border_width_right = 1
	style.border_width_top = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = 5
	style.corner_radius_top_right = 5
	style.corner_radius_bottom_left = 5
	style.corner_radius_bottom_right = 5
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 12.0
	return style


func _start_new_game() -> void:
	story_stage = 0
	new_game_plus = false
	homestead_level = 0
	if homestead_root:
		homestead_root.visible = false
	if homestead_upgrade_root:
		homestead_upgrade_root.visible = false
	world_day = 1
	world_hour = 9.0
	last_fieldcraft_regrowth_day = 1
	mossfield_quest_state = 0
	watch_quest_state = 0
	soryn_quest_state = 0
	dungeon_state = 0
	dungeon_inside = false
	dungeon_echoes_found = [false, false, false]
	for echo_node in dungeon_echo_nodes:
		echo_node.visible = true
	companion_waiting = false
	companion_revive_day = 0
	player_hp = 100.0
	player_stamina = 100.0
	player_aether = 70.0
	player_hunger = 12.0
	player_thirst = 16.0
	player_xp = 0
	gold = 8
	tonics = 2
	rations = 3
	moonleaf = 0
	sunmoss = 0
	ironwood = 0
	fieldcraft_xp = 0
	fieldcraft_rank = 1
	weapon_rank = 0
	armor_rank = 0
	gathered_nodes.clear()
	for node_id in gather_node_meshes.keys():
		var gather_node: Node3D = gather_node_meshes[node_id]
		gather_node.visible = true
	level = 1
	promised_child = false
	elowen_truth = false
	warned_greyhaven = false
	covenant_pact = false
	has_signal_lens = false
	stalker_active = false
	stalker_dead = false
	stalker_health = 82.0
	stalker_windup = 0.0
	stalker_attack_cooldown = 0.0
	if stalker_warning_ring:
		stalker_warning_ring.visible = false
	warden_active = false
	warden_health = 360.0
	warden_phase = 1
	warden_down = false
	warden_bound = false
	pylons_left = 3
	active_divinity = ""
	player.global_position = Vector3(0.0, ground_height(0.0, 6.0), 6.0)
	stalker.visible = false
	warden.visible = true
	for pylon in pylons:
		pylon.visible = true
	title_panel.hide()
	story_started = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	_toast("The rain begins at Greyhaven.")
	_save_game()
	_open_dialogue("MATRIARCH ELOWEN", "Three supply wagons have vanished between Mossfield and the old watch. Last night, a green light burned under Briarwood. This morning, a child's voice came out of it. Find the cart. Find who is speaking—and bring the child home if you can.", [
		{"text": "“I will bring the child home.”  ·  Promise the living", "action": Callable(self, "_begin_promise")},
		{"text": "“What are you afraid I will learn?”  ·  Press for the truth", "action": Callable(self, "_begin_truth")}
	])


func _start_new_game_plus() -> void:
	var carried_level := level
	var carried_weapon := weapon_rank
	var carried_armor := armor_rank
	var carried_fieldcraft_rank := fieldcraft_rank
	var carried_fieldcraft_xp := fieldcraft_xp
	var carried_gold := gold
	_start_new_game()
	new_game_plus = true
	level = carried_level
	weapon_rank = carried_weapon
	armor_rank = carried_armor
	fieldcraft_rank = carried_fieldcraft_rank
	fieldcraft_xp = carried_fieldcraft_xp
	gold = maxi(75, carried_gold)
	player_hp = 100.0
	player_stamina = 100.0
	player_aether = 70.0
	_save_game()
	_update_hud()
	_toast("A New Age begins · forged gear and discipline retained; the March grows more dangerous.")


func _continue_game() -> void:
	_load_game()
	title_panel.hide()
	story_started = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	_toast("The March remembers you.")
	_update_hud()


func _begin_promise() -> void:
	promised_child = true
	story_stage = 1
	_start_stalker()
	_toast("Quest added · A Road Gone Quiet")
	_save_game()


func _begin_truth() -> void:
	elowen_truth = true
	story_stage = 1
	_start_stalker()
	_toast("Elowen admits the missing wagons carried a sealed lens.")
	_save_game()


func _start_stalker() -> void:
	stalker_active = true
	stalker_health = (110.0 if new_game_plus else 82.0) * combat_difficulty
	stalker_windup = 0.0
	stalker_attack_cooldown = 0.9
	if stalker_warning_ring:
		stalker_warning_ring.visible = false
	stalker.visible = true
	enemy_cooldown = 1.25
	_update_hud()


func _interact() -> void:
	if not player:
		return
	var best: Dictionary = {}
	var best_dist := 5.0
	for hotspot in hotspots:
		var id: String = hotspot["id"]
		var stage_ok := int(hotspot["stage"]) == story_stage
		if id == "campfire":
			stage_ok = story_started
		if id == "homestead":
			stage_ok = story_started and not dungeon_inside
		if id == "dungeon_entry":
			stage_ok = story_started and story_stage >= 2 and not dungeon_inside
		if id == "dungeon_exit":
			stage_ok = dungeon_inside
		if id.begins_with("dungeon_echo_"):
			var echo_index := int(id.get_slice("_", 2)) - 1
			stage_ok = dungeon_inside and echo_index >= 0 and echo_index < 3 and not bool(dungeon_echoes_found[echo_index])
		if id == "mara":
			stage_ok = story_stage <= 1 or mossfield_quest_state == 1
		if id == "cart":
			stage_ok = story_stage == 1
		if id == "warden":
			stage_ok = story_stage == 4
		if id == "workbench":
			stage_ok = story_started and story_stage >= 1
		if id.begins_with("gather_"):
			stage_ok = story_started and story_stage >= 1 and not bool(gathered_nodes.get(id, false))
		if not stage_ok:
			continue
		var dist := _flat_distance(player.global_position, hotspot["pos"])
		if dist < best_dist:
			best_dist = dist
			best = hotspot
	if not best.is_empty():
		var best_id := String(best["id"])
		if best_id.begins_with("gather_"):
			_gather_resource(best)
			return
		match best_id:
			"elowen":
				_open_dialogue("MATRIARCH ELOWEN", "She keeps one hand on the town's old beacon key. “If the lens is still alive, it will lead you to the voice. If it isn't, then something below the roots has learned to imitate the dead.”", [
					{"text": "Ask what was inside the wagons.", "action": Callable(self, "_begin_truth")},
					{"text": "Leave for the broken cart.", "action": Callable(self, "_begin_promise")}
				])
			"cart":
				_on_cart()
			"ivo":
				_on_ivo()
			"soryn":
				_on_soryn()
			"warden":
				_on_warden()
			"dungeon_entry":
				_on_dungeon_entry()
			"dungeon_exit":
				_leave_whispering_hollow()
			"dungeon_echo_1":
				_collect_dungeon_echo(0)
			"dungeon_echo_2":
				_collect_dungeon_echo(1)
			"dungeon_echo_3":
				_collect_dungeon_echo(2)
			"workbench":
				_open_workbench()
			"homestead":
				_on_homestead()
			"campfire":
				_open_dialogue("WAYFARER’S REST", "The fire is sheltered from the rain. Resting passes the night, restores your strength and lets the March breathe. The road will wait until morning.", [
					{"text": "Rest until dawn.", "action": Callable(self, "_rest_at_camp")},
					{"text": "Stay a little longer.", "action": Callable(self, "_close_camp_dialogue")}
				])
			"mara":
				_on_mara()
		return
	if story_stage == 4 and warden_active:
		for i in range(pylons.size()):
			if pylons[i].visible and _flat_distance(player.global_position, pylons[i].global_position) < 4.8:
				_break_pylon(i)
				return
	if _flat_distance(player.global_position, Vector3(14.2, player.global_position.y, -24.0)) < 7.0:
		_drink()
		return
	_toast("Nothing answers here. Follow the pale green markers.")


func _on_dungeon_entry() -> void:
	if dungeon_state == 0:
		_open_dialogue("WHISPERING HOLLOW · THE LOST VERSE", "A narrow arch stands where the road bends east. Three green voices answer from the stone beneath it. An inscription reads: “Memory is the only lantern that does not consume its bearer.” Recover the three echoes and bring their names back into the rain.", [
			{"text": "Enter the Hollow and recover the three echoes.", "action": Callable(self, "_enter_whispering_hollow")},
			{"text": "Leave the old door undisturbed.", "action": Callable(self, "_close_dialogue")}
		])
	else:
		_enter_whispering_hollow()


func _enter_whispering_hollow() -> void:
	dungeon_inside = true
	player.global_position = Vector3(72.0, ground_height(72.0, -42.0) + 0.25, -31.0)
	_toast("Whispering Hollow · recover the three memory echoes.")
	_save_game()
	_update_hud()


func _leave_whispering_hollow() -> void:
	dungeon_inside = false
	player.global_position = Vector3(35.0, ground_height(35.0, -42.0) + 0.25, -37.0)
	_save_game()
	_update_hud()
	_toast("The rain returns. The Hollow remains behind you.")


func _collect_dungeon_echo(index: int) -> void:
	if not dungeon_inside or index < 0 or index >= 3 or bool(dungeon_echoes_found[index]):
		return
	dungeon_echoes_found[index] = true
	dungeon_echo_nodes[index].visible = false
	var count := 0
	for found in dungeon_echoes_found:
		if bool(found):
			count += 1
	_toast("Memory echo recovered · %d / 3." % count)
	if count == 3:
		dungeon_state = 2
		gold += 55
		player_xp += 70
		tonics += 2
		_level_up_if_ready()
		_toast("Whispering Hollow complete · 55 crowns, two tonics and 70 experience.")
	_save_game()
	_update_hud()


func _gather_resource(hotspot: Dictionary) -> void:
	var node_id := String(hotspot["id"])
	if bool(gathered_nodes.get(node_id, false)):
		_toast("This gathering site has already been harvested.")
		return
	var kind := String(hotspot.get("resource", "moonleaf"))
	var amount := 2 if fieldcraft_rank >= 3 else 1
	match kind:
		"moonleaf":
			moonleaf += amount
		"sunmoss":
			sunmoss += amount
		"ironwood":
			ironwood += amount
		_:
			return
	gathered_nodes[node_id] = true
	if gather_node_meshes.has(node_id):
		var gather_node: Node3D = gather_node_meshes[node_id]
		gather_node.visible = false
	var previous_rank := fieldcraft_rank
	_award_fieldcraft(8)
	_save_game()
	if fieldcraft_rank > previous_rank:
		_toast("Fieldcraft advanced to rank %d · gathering yield improved." % fieldcraft_rank)
	else:
		_toast("Gathered %d %s · Fieldcraft experience +8." % [amount, kind])
	_update_hud()


func _open_workbench() -> void:
	var tonic_yield := 2 if fieldcraft_rank >= 3 else 1
	var ration_yield := 3 if fieldcraft_rank >= 3 else 2
	var status := "Fieldcraft rank %d · %d / %d experience to the next rank.\nMoonleaf %d · Sunmoss %d · Ironwood %d.\nWeapon +%d · Armor +%d." % [fieldcraft_rank, fieldcraft_xp, fieldcraft_rank * 30, moonleaf, sunmoss, ironwood, weapon_rank, armor_rank]
	var options: Array = [
		{"text": "Brew %d field tonic · 2 Moonleaf + 1 Sunmoss" % tonic_yield, "action": Callable(self, "_craft_field_tonic")},
		{"text": "Prepare %d trail rations · 1 Moonleaf + 1 Ironwood" % ration_yield, "action": Callable(self, "_craft_trail_rations")}
	]
	if weapon_rank < 3:
		var next_weapon := weapon_rank + 1
		options.append({"text": "Forge Marchsteel blade +%d · %d Ironwood + %d crowns" % [next_weapon, 2 + weapon_rank, 25 * next_weapon], "action": Callable(self, "_forge_weapon")})
	if armor_rank < 3:
		var next_armor := armor_rank + 1
		options.append({"text": "Reinforce travel leathers +%d · %d Ironwood + %d Moonleaf + %d crowns" % [next_armor, 2 + armor_rank, 1 + armor_rank, 20 * next_armor], "action": Callable(self, "_forge_armor")})
	options.append({"text": "Leave the workbench.", "action": Callable(self, "_close_dialogue")})
	_open_dialogue("GREYHAVEN · FIELDCRAFT & FORGE", status, options)


func _forge_weapon() -> void:
	if weapon_rank >= 3:
		return
	var cost_wood := 2 + weapon_rank
	var cost_gold := 25 * (weapon_rank + 1)
	if ironwood < cost_wood or gold < cost_gold:
		_toast("The forge needs %d Ironwood and %d crowns." % [cost_wood, cost_gold])
		_open_workbench()
		return
	ironwood -= cost_wood
	gold -= cost_gold
	weapon_rank += 1
	_save_game()
	_toast("Marchsteel blade reforged · strike damage increased.")
	_open_workbench()


func _forge_armor() -> void:
	if armor_rank >= 3:
		return
	var cost_wood := 2 + armor_rank
	var cost_leaf := 1 + armor_rank
	var cost_gold := 20 * (armor_rank + 1)
	if ironwood < cost_wood or moonleaf < cost_leaf or gold < cost_gold:
		_toast("The leatherwright needs %d Ironwood, %d Moonleaf and %d crowns." % [cost_wood, cost_leaf, cost_gold])
		_open_workbench()
		return
	ironwood -= cost_wood
	moonleaf -= cost_leaf
	gold -= cost_gold
	armor_rank += 1
	_save_game()
	_toast("Travel leathers reinforced · incoming damage reduced.")
	_open_workbench()


func _craft_field_tonic() -> void:
	if moonleaf < 2 or sunmoss < 1:
		_toast("Not enough ingredients · need 2 Moonleaf and 1 Sunmoss.")
		_open_workbench()
		return
	moonleaf -= 2
	sunmoss -= 1
	var yield_count := 2 if fieldcraft_rank >= 3 else 1
	tonics += yield_count
	var previous_rank := fieldcraft_rank
	_award_fieldcraft(20)
	_save_game()
	if fieldcraft_rank > previous_rank:
		_toast("Fieldcraft rank %d · your recipes now yield more." % fieldcraft_rank)
	else:
		_toast("Brewed %d field tonic." % yield_count)
	_open_workbench()


func _craft_trail_rations() -> void:
	if moonleaf < 1 or ironwood < 1:
		_toast("Not enough ingredients · need 1 Moonleaf and 1 Ironwood.")
		_open_workbench()
		return
	moonleaf -= 1
	ironwood -= 1
	var yield_count := 3 if fieldcraft_rank >= 3 else 2
	rations += yield_count
	var previous_rank := fieldcraft_rank
	_award_fieldcraft(15)
	_save_game()
	if fieldcraft_rank > previous_rank:
		_toast("Fieldcraft rank %d · your recipes now yield more." % fieldcraft_rank)
	else:
		_toast("Prepared %d trail rations." % yield_count)
	_open_workbench()


func _award_fieldcraft(amount: int) -> void:
	fieldcraft_xp += maxi(0, amount)
	while fieldcraft_rank < 5 and fieldcraft_xp >= fieldcraft_rank * 30:
		fieldcraft_xp -= fieldcraft_rank * 30
		fieldcraft_rank += 1


func _on_mara() -> void:
	if mossfield_quest_state == 0:
		_open_dialogue("MARA · MOSSFIELD", "“The courier turned at the split oak. My neighbours are sick from the black rain, and our healer has run out of clean reagents. Bring me two Moonleaf and one Sunmoss. I can make a remedy for the whole lane.”", [
			{"text": "I’ll gather the ingredients.", "action": Callable(self, "_accept_mossfield_quest")},
			{"text": "Trade for supplies.", "action": Callable(self, "_open_mara_market")},
			{"text": "I need to finish another task first.", "action": Callable(self, "_close_camp_dialogue")}
		])
	elif mossfield_quest_state == 1:
		if moonleaf >= 2 and sunmoss >= 1:
			_open_dialogue("MARA · THE REMEDY", "Mara checks each leaf against the light, then smiles for the first time since the rain began. “This is enough. The healer can work through the night.”", [
				{"text": "Give Mara the ingredients.", "action": Callable(self, "_complete_mossfield_quest")},
				{"text": "Trade for supplies.", "action": Callable(self, "_open_mara_market")}
			])
		else:
			_open_dialogue("MARA · MOSSFIELD", "“Two Moonleaf and one Sunmoss. The pale leaves grow near the old road; Sunmoss clings to the stones beyond the stream. I’ll keep the kettle warm.”", [
				{"text": "Trade for supplies.", "action": Callable(self, "_open_mara_market")},
				{"text": "Leave Mara to her work.", "action": Callable(self, "_close_dialogue")}
			])
	else:
		_open_dialogue("MARA · MOSSFIELD", "“The fever has broken. The lane remembers who came back for it.”", [
			{"text": "Trade for supplies.", "action": Callable(self, "_open_mara_market")},
			{"text": "Goodbye, Mara.", "action": Callable(self, "_close_dialogue")}
		])


func _open_mara_market() -> void:
	var options: Array = [
		{"text": "Buy trail ration · 8 crowns", "action": Callable(self, "_buy_market_item").bind("ration")},
		{"text": "Buy field tonic · 14 crowns", "action": Callable(self, "_buy_market_item").bind("tonic")}
	]
	if ironwood > 0:
		options.append({"text": "Sell 1 Ironwood · 6 crowns", "action": Callable(self, "_sell_market_item").bind("ironwood")})
	if moonleaf > 0:
		options.append({"text": "Sell 1 Moonleaf · 4 crowns", "action": Callable(self, "_sell_market_item").bind("moonleaf")})
	if sunmoss > 0:
		options.append({"text": "Sell 1 Sunmoss · 4 crowns", "action": Callable(self, "_sell_market_item").bind("sunmoss")})
	options.append({"text": "Close the market.", "action": Callable(self, "_close_dialogue")})
	_open_dialogue("MOSSFIELD MARKET · LOCAL TRADE", "Mara trades fair. Supplies are priced in crowns; gathered materials can be sold one at a time.\n\nPurse: %d crowns · Rations: %d · Tonics: %d." % [gold, rations, tonics], options)


func _buy_market_item(item: String) -> void:
	if item == "ration":
		if gold < 8:
			_toast("A trail ration costs 8 crowns.")
			_open_mara_market()
			return
		gold -= 8
		rations += 1
	elif item == "tonic":
		if gold < 14:
			_toast("A field tonic costs 14 crowns.")
			_open_mara_market()
			return
		gold -= 14
		tonics += 1
	else:
		return
	_save_game()
	_update_hud()
	_toast("Supply purchased · %s." % item)
	_open_mara_market()


func _sell_market_item(item: String) -> void:
	match item:
		"ironwood":
			if ironwood < 1:
				return
			ironwood -= 1
			gold += 6
		"moonleaf":
			if moonleaf < 1:
				return
			moonleaf -= 1
			gold += 4
		"sunmoss":
			if sunmoss < 1:
				return
			sunmoss -= 1
			gold += 4
		_:
			return
	_save_game()
	_update_hud()
	_toast("Material sold · %s." % item)
	_open_mara_market()


func _accept_mossfield_quest() -> void:
	mossfield_quest_state = 1
	_toast("Side quest accepted · A Remedy for Mossfield.")
	_save_game()


func _complete_mossfield_quest() -> void:
	if mossfield_quest_state != 1 or moonleaf < 2 or sunmoss < 1:
		return
	moonleaf -= 2
	sunmoss -= 1
	mossfield_quest_state = 2
	gold += 18
	tonics += 1
	player_xp += 25
	_level_up_if_ready()
	_save_game()
	_update_hud()
	_toast("Mossfield is safe for the night · 18 crowns, a tonic and 25 experience.")


func _on_cart() -> void:
	var detail := "The traces were cut, not torn. Under the driver's seat, a red mitten rests beside a glass signal lens. Something has wrapped a silver thread around the cart's axle."
	if stalker_dead:
		detail += " The copper button beneath the Stalker's collar matches the mitten's clasp."
	elif stalker_active:
		detail += " In the trees, a lean shape watches the light in your hands."
	_open_dialogue("THE BROKEN COURIER CART", detail, [
		{"text": "Take the lens. Follow the voice toward Old Watch.", "action": Callable(self, "_take_lens")},
		{"text": "Study the mitten and promise to find the child.", "action": Callable(self, "_take_lens_child")}
	])


func _take_lens() -> void:
	has_signal_lens = true
	story_stage = 2
	player_xp += 20
	rations += 1
	_toast("The signal lens points east · Old Watch is awake.")
	_save_game()


func _take_lens_child() -> void:
	promised_child = true
	_take_lens()
	_open_dialogue("A CHILD'S MITTEN", "A little warmth remains in the wool. The lens answers it with a thin green pulse. On the inside of the cuff, someone stitched the name “Nera.”")


func _on_ivo() -> void:
	var lens_line := "The lens is warm in Ivo's hands. “My brother died before this tower was built. Yet the voice in that glass is his. The old shrine can answer it—but Greyhaven should be warned first.”"
	var options: Array = []
	if story_stage == 2:
		options.append({"text": "Aim the lens at the shrine. The voice is a lure.", "action": Callable(self, "_point_lens_to_shrine")})
		options.append({"text": "Aim it toward Greyhaven. Warn the living.", "action": Callable(self, "_warn_greyhaven")})
	if watch_quest_state == 0 and story_stage == 2:
		options.append({"text": "Help repair the beacon. I can gather the materials.", "action": Callable(self, "_accept_watch_quest")})
	elif watch_quest_state == 1:
		if ironwood >= 2 and sunmoss >= 1:
			options.append({"text": "Deliver two Ironwood and one Sunmoss for the beacon.", "action": Callable(self, "_complete_watch_quest")})
			lens_line += "\n\nThe beacon is ready for its final repairs. Ivo waits for two Ironwood and one Sunmoss."
		else:
			lens_line += "\n\n[Beacon side story] Ivo needs two Ironwood and one Sunmoss. He will keep the watchfire ready until you return."
	if watch_quest_state == 2:
		lens_line += "\n\nThe rebuilt beacon burns above Old Watch. Its green flame can be seen from Greyhaven."
	if options.is_empty():
		options.append({"text": "I will return when the road allows.", "action": Callable(self, "_close_dialogue")})
	_open_dialogue("CAPTAIN IVO · THE LAST WATCH", lens_line, options)


func _accept_watch_quest() -> void:
	watch_quest_state = 1
	_toast("Side quest accepted · A Beacon for Old Watch.")
	_save_game()
	_update_hud()


func _complete_watch_quest() -> void:
	if watch_quest_state != 1 or ironwood < 2 or sunmoss < 1:
		return
	ironwood -= 2
	sunmoss -= 1
	watch_quest_state = 2
	gold += 26
	tonics += 1
	player_xp += 35
	_level_up_if_ready()
	_save_game()
	_update_hud()
	_toast("The beacon burns again · 26 crowns, a tonic and 35 experience.")


func _point_lens_to_shrine() -> void:
	warned_greyhaven = false
	story_stage = 3
	player_xp += 18
	_toast("The beam finds a door among the shrine roots.")
	_save_game()


func _warn_greyhaven() -> void:
	warned_greyhaven = true
	story_stage = 3
	gold += 12
	player_xp += 18
	_toast("Families leave Greyhaven before the storm arrives.")
	_save_game()


func _on_soryn() -> void:
	if story_stage >= 4:
		if soryn_quest_state == 0:
			_open_dialogue("SORYN · THE ROOTBOUND NAMES", "The shrine's oldest roots have gone grey. Soryn touches the bark, listening. “Three names were carved here before the seals were made. The Warden remembers them, but the roots cannot hear. Bring one Moonleaf, one Sunmoss and one Ironwood. I can wake the names without binding them to us.”", [
				{"text": "I will restore the names. The roots should remember.", "action": Callable(self, "_accept_soryn_quest")},
				{"text": "Let the shrine rest for now.", "action": Callable(self, "_close_dialogue")}
			])
		elif soryn_quest_state == 1:
			if moonleaf >= 1 and sunmoss >= 1 and ironwood >= 1:
				_open_dialogue("SORYN · THE LIVING ARCHIVE", "The three materials answer one another in Soryn's hands. Roots uncoil from the stone and reveal three names, each still warm with a life once lived. “Memory is not a chain,” Soryn says. “It is a door held open.”", [
					{"text": "Give the materials and awaken the shrine.", "action": Callable(self, "_complete_soryn_quest")}
				])
			else:
				_open_dialogue("SORYN · THE ROOTBOUND NAMES", "“One Moonleaf, one Sunmoss and one Ironwood. The March will renew its gathered growth after two dawns. The names can wait.”")
		else:
			_open_dialogue("SORYN · THE LIVING ARCHIVE", "The old names glow softly beneath the shrine. Soryn keeps the archive open to every traveller who comes seeking what was lost.")
		return
	_open_dialogue("SORYN · KEEPER OF THE GREEN THRESHOLD", "Pale roots wind around the old stairs. “Our order called the Warden a monster because we needed a name for fear. It has held the breach shut since my grandmother's grandmother.”", [
		{"text": "Make a covenant. Keep the breach closed together.", "action": Callable(self, "_make_pact")},
		{"text": "Take a warding mark. Enter the vault alone.", "action": Callable(self, "_take_ward")}
	])


func _accept_soryn_quest() -> void:
	soryn_quest_state = 1
	_toast("Side quest accepted · The Rootbound Names.")
	_save_game()
	_update_hud()


func _complete_soryn_quest() -> void:
	if soryn_quest_state != 1 or moonleaf < 1 or sunmoss < 1 or ironwood < 1:
		return
	moonleaf -= 1
	sunmoss -= 1
	ironwood -= 1
	soryn_quest_state = 2
	gold += 32
	tonics += 1
	player_xp += 40
	_level_up_if_ready()
	_save_game()
	_update_hud()
	_toast("The Rootbound Names awaken · 32 crowns, a tonic and 40 experience.")


func _toggle_companion_stance() -> void:
	if not covenant_pact or not soryn_companion:
		return
	companion_waiting = not companion_waiting
	if companion_waiting:
		_toast("Soryn will keep watch here. Press C when you are ready to travel together.")
	else:
		_toast("Soryn returns to your side.")
	_save_game()
	_update_hud()


func _tick_companion(delta: float) -> void:
	if not story_started or not covenant_pact or not soryn_companion or not player:
		return
	companion_heal_cooldown = maxf(0.0, companion_heal_cooldown - delta)
	var companion_distance := _flat_distance(player.global_position, soryn_companion.global_position)
	if not companion_waiting:
		var behind := player_visual.global_basis.z.normalized()
		var beside := player_visual.global_basis.x.normalized()
		var follow_target := player.global_position + behind * 2.15 + beside * 1.15
		if companion_distance > 22.0:
			soryn_companion.global_position = follow_target
		elif companion_distance > 2.8:
			var direction := follow_target - soryn_companion.global_position
			direction.y = 0.0
			if direction.length_squared() > 0.04:
				soryn_companion.global_position += direction.normalized() * minf(7.2, direction.length() * 2.0) * delta
		soryn_companion.global_position.y = ground_height(soryn_companion.global_position.x, soryn_companion.global_position.z)
		var face := player.global_position - soryn_companion.global_position
		face.y = 0.0
		if face.length_squared() > 0.04:
			soryn_companion.look_at(soryn_companion.global_position + face, Vector3.UP)
	if companion_distance < 14.0 and companion_heal_cooldown <= 0.0 and player_hp < 78.0:
		var recovered := minf(22.0, 100.0 - player_hp)
		player_hp += recovered
		player_aether = minf(70.0, player_aether + 8.0)
		companion_heal_cooldown = 26.0
		_toast("Soryn's verdant ward restores %.0f vitality." % recovered)


func _make_pact() -> void:
	covenant_pact = true
	_begin_vault()
	_toast("Covenant made · no chains between you.")


func _take_ward() -> void:
	covenant_pact = false
	_begin_vault()
	_toast("Soryn gives you a warding mark and steps aside.")


func _begin_vault() -> void:
	story_stage = 4
	warden_active = true
	warden.visible = true
	warden_health = (450.0 if new_game_plus else 360.0) * combat_difficulty
	warden_phase = 1
	warden_down = false
	pylons_left = 3
	for pylon in pylons:
		pylon.visible = true
	enemy_cooldown = 3.8
	_update_hud()
	_save_game()


func _on_warden() -> void:
	if warden_down:
		_open_ending()
		return
	_open_dialogue("THE VAULT WARDEN", "The machine of stone turns its face toward you. Its three green pylons begin to sing. A voice arrives through the rain: “You came to kill the door because no one told you it was afraid.”", [
		{"text": "Break the pylons. Expose the Warden's heart.", "action": Callable(self, "_wake_warden")},
		{"text": "“I will hear you when the fighting is done.”", "action": Callable(self, "_wake_warden")}
	])


func _wake_warden() -> void:
	warden_active = true
	enemy_cooldown = 3.0
	_toast("Vault Warden · phase I · break the three rune pylons.")


func _open_ending() -> void:
	var story := "The Warden's shell is broken. Beneath it waits a single ember of Divinity and the mind that kept the breach closed. Your promise, your warning, and the covenant with Soryn still matter."
	_open_dialogue("THE EMBER WAITS", story, [
		{"text": "Seal the shard. Leave the Warden to guard by choice.", "action": Callable(self, "_ending_seal")},
		{"text": "Claim the Ember Authority as your sole Divinity.", "action": Callable(self, "_ending_divinity")},
		{"text": "Ask the Warden to bind itself to your sigil—by consent.", "action": Callable(self, "_ending_binding")}
	])


func _ending_seal() -> void:
	active_divinity = ""
	_finish_ending("THE FRONTIER HOLDS", "With Soryn beside you, the shard sinks into its stone cradle. The Warden wakes as the breach closes—not as your servant, but as its chosen keeper. Green fire returns to Old Watch. Weeks later, a little girl comes home carrying a red mitten.")


func _ending_divinity() -> void:
	active_divinity = "Ember Authority"
	_finish_ending("A LIGHT THAT ANSWERS", "You draw the ember into yourself. The vault closes, but a new heat answers your pulse. Across Aetheria, six distant lights stir in reply. The Age of Unbinding has found a new name to remember.")


func _ending_binding() -> void:
	if covenant_pact:
		warden_bound = true
		_finish_ending("AN OATH WITHOUT CHAINS", "The Warden enters your sigil by choice. Its voice will travel with you, but it is not yours to command. “I have kept one door for an age. Now, perhaps, I can learn what lies beyond.”")
	else:
		_open_dialogue("THE WARDEN REFUSES", "“I will not exchange one prison for another.” The Warden remains free. Soryn's covenant could have changed this answer, but the choice is still yours.", [
			{"text": "Honor its refusal. Seal the breach together.", "action": Callable(self, "_ending_seal")},
			{"text": "Take the ember for yourself.", "action": Callable(self, "_ending_divinity")}
		])


func _finish_ending(title: String, ending: String) -> void:
	story_stage = 5
	warden_active = false
	_all_ending_text = ending
	_toast(title)
	_save_game()
	_open_dialogue(title, ending, [
		{"text": "Return to the Western March. The story is yours to continue.", "action": Callable(self, "_return_to_march")},
		{"text": "Begin a New Age+ · carry your rank and forged gear into a harder cycle.", "action": Callable(self, "_start_new_game_plus")}
	])


func _return_to_march() -> void:
	if warden_down:
		warden.visible = false
	player_hp = 100.0
	player.global_position = Vector3(0.0, ground_height(0.0, 6.0), 6.0)
	_update_hud()
	_save_game()
	_toast("The first chapter is complete · the March remains open.")


func _open_dialogue(title: String, body: String, options: Array = []) -> void:
	if not dialogue_panel:
		return
	old_mouse_mode = Input.mouse_mode
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	dialog_title.text = title
	dialog_body.text = body
	for child in dialogue_choices.get_children():
		child.queue_free()
	for option in options:
		var button := _button(String(option["text"]), false)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(func():
			_close_dialogue()
			var action: Callable = option.get("action", Callable())
			if action.is_valid():
				action.call()
		)
		dialogue_choices.add_child(button)
	dialogue_panel.show()
	dialogue_open = true


func _close_dialogue() -> void:
	if dialogue_panel:
		dialogue_panel.hide()
	dialogue_open = false
	if story_started and old_mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _close_camp_dialogue() -> void:
	_close_dialogue()


func _on_homestead() -> void:
	if homestead_level == 0:
		_open_dialogue("GREYHAVEN · A PLACE TO RETURN", "A small plot sits just beyond the village fence. A sound roof, a hearth and a door that closes against the rain would make this more than a place to pass through. The deed costs 80 crowns.", [
			{"text": "Purchase the Wayfarer Homestead · 80 crowns.", "action": Callable(self, "_buy_homestead")},
			{"text": "Not yet. The road comes first.", "action": Callable(self, "_close_dialogue")}
		])
	elif homestead_level == 1:
		_open_dialogue("WAYFARER HOMESTEAD · YOUR DOOR", "The house is yours. A little more Ironwood and coin would add a fenced garden, a covered porch and a lantern that stays lit through the rain.", [
			{"text": "Improve the homestead · 4 Ironwood + 60 crowns.", "action": Callable(self, "_upgrade_homestead")},
			{"text": "Rest safely until morning.", "action": Callable(self, "_rest_at_home")},
			{"text": "Close the door for now.", "action": Callable(self, "_close_dialogue")}
		])
	else:
		_open_dialogue("WAYFARER HOMESTEAD · HEARTH AND HOME", "The porch lantern glows over the fenced plot. The hearth is dry, the roof holds, and the March can wait until morning.", [
			{"text": "Rest until morning.", "action": Callable(self, "_rest_at_home")},
			{"text": "Leave the homestead.", "action": Callable(self, "_close_dialogue")}
		])


func _buy_homestead() -> void:
	if gold < 80:
		_toast("The deed costs 80 crowns. Your purse is not ready.")
		_on_homestead()
		return
	gold -= 80
	homestead_level = 1
	if homestead_root:
		homestead_root.visible = true
	_save_game()
	_update_hud()
	_toast("The deed is yours · Greyhaven now has a home for you.")
	_on_homestead()


func _upgrade_homestead() -> void:
	if homestead_level != 1:
		return
	if ironwood < 4 or gold < 60:
		_toast("The improvements need 4 Ironwood and 60 crowns.")
		_on_homestead()
		return
	ironwood -= 4
	gold -= 60
	homestead_level = 2
	if homestead_upgrade_root:
		homestead_upgrade_root.visible = true
	_save_game()
	_update_hud()
	_toast("Homestead improved · garden fence, porch and lantern added.")
	_on_homestead()


func _rest_at_home() -> void:
	if homestead_level < 1:
		return
	world_day += 1
	world_hour = 8.0
	_regrow_gathering_sites_if_due()
	player_hp = 100.0
	player_stamina = 100.0
	player_aether = 70.0
	player_hunger = minf(100.0, player_hunger + 10.0)
	player_thirst = minf(100.0, player_thirst + 12.0)
	enemy_cooldown = maxf(enemy_cooldown, 4.0)
	_save_game()
	_update_hud()
	_toast("Morning at home · fully rested, with hunger and thirst gently increased.")


func _rest_at_camp() -> void:
	if not story_started:
		return
	world_day += 1
	world_hour = 7.0
	_regrow_gathering_sites_if_due()
	player_hp = minf(100.0, player_hp + 55.0)
	player_stamina = 100.0
	player_aether = 70.0
	player_hunger = minf(100.0, player_hunger + 14.0)
	player_thirst = minf(100.0, player_thirst + 18.0)
	enemy_cooldown = maxf(enemy_cooldown, 3.0)
	_save_game()
	_update_hud()
	_toast("Dawn breaks over Greyhaven. Your wounds are mended; hunger and thirst have returned.")
	

func _regrow_gathering_sites_if_due() -> void:
	if world_day - last_fieldcraft_regrowth_day < 2:
		return
	for node_id in gathered_nodes.keys():
		gathered_nodes[node_id] = false
		if gather_node_meshes.has(node_id):
			var gather_node: Node3D = gather_node_meshes[node_id]
			if is_instance_valid(gather_node):
				gather_node.visible = true
	last_fieldcraft_regrowth_day = world_day
	_toast("Dawn renewal · the March's gathered plants and roots have regrown.")
	_save_game()


func _update_world_clock() -> void:
	if world_clock_label:
		var hour := int(floor(world_hour))
		var minute := int(floor((world_hour - float(hour)) * 60.0))
		world_clock_label.text = "DAY %02d  ·  %02d:%02d" % [world_day, hour, minute]
	if world_sun:
		var daylight := clampf(sin((world_hour - 6.0) / 12.0 * PI), 0.0, 1.0)
		world_sun.rotation_degrees = Vector3(-((world_hour - 6.0) / 24.0 * 360.0), -26.0, -5.0)
		world_sun.light_energy = lerpf(0.08, 1.65, daylight)
		world_sun.light_color = Color(0.46, 0.55, 0.82).lerp(Color(0.88, 0.85, 0.72), daylight)
	if world_environment:
		var night := 1.0 - clampf(sin((world_hour - 6.0) / 12.0 * PI), 0.0, 1.0)
		world_environment.ambient_light_energy = lerpf(0.2, 0.68, 1.0 - night)
		world_environment.fog_light_color = Color(0.075, 0.12, 0.2).lerp(Color(0.28, 0.39, 0.4), 1.0 - night)


func _toggle_journal() -> void:
	if not journal_panel:
		return
	journal_open = not journal_open
	journal_panel.visible = journal_open
	if journal_open:
		var journal_text := journal_panel.find_child("Journal text", true, false) as RichTextLabel
		field_guide_page = "QUESTS"
		journal_text.text = _field_guide_copy(field_guide_page)
		if settings_controls:
			settings_controls.visible = false
		if atlas_map_view:
			atlas_map_view.visible = false
		if field_guide_title:
			field_guide_title.text = "FIELD GUIDE  ·  QUESTS  ·  THE WESTERN MARCH"
		old_mouse_mode = Input.mouse_mode
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	elif story_started and old_mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _show_field_guide(page: String) -> void:
	field_guide_page = page
	if not journal_panel:
		return
	journal_open = true
	journal_panel.visible = true
	if field_guide_text:
		field_guide_text.text = _field_guide_copy(page)
	if settings_controls:
		settings_controls.visible = page == "SETTINGS"
	if atlas_map_view:
		atlas_map_view.visible = page == "ATLAS"
		if page == "ATLAS":
			atlas_map_view.texture = _make_atlas_texture()
	if field_guide_title:
		field_guide_title.text = "FIELD GUIDE  ·  " + page + "  ·  THE WESTERN MARCH"
	old_mouse_mode = Input.mouse_mode
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _show_field_guide_page(page: String) -> void:
	field_guide_page = page
	if field_guide_text:
		field_guide_text.text = _field_guide_copy(page)
	if settings_controls:
		settings_controls.visible = page == "SETTINGS"
	if atlas_map_view:
		atlas_map_view.visible = page == "ATLAS"
		if page == "ATLAS":
			atlas_map_view.texture = _make_atlas_texture()
	if field_guide_title:
		field_guide_title.text = "FIELD GUIDE  ·  " + page + "  ·  THE WESTERN MARCH"


func _add_setting_slider(parent: Control, setting_name: String, minimum: float, maximum: float, increment: float, initial: float, callback: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)
	var setting_label := _label(row, setting_name, 12, Color(0.78, 0.86, 0.8))
	setting_label.custom_minimum_size.x = 150.0
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = increment
	slider.value = initial
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size.y = 24.0
	slider.value_changed.connect(callback)
	row.add_child(slider)
	setting_sliders[setting_name] = slider


func _set_camera_sensitivity(value: float) -> void:
	camera_sensitivity = value
	_save_game()


func _set_camera_distance(value: float) -> void:
	camera_distance = value
	_save_game()


func _set_audio_volume(value: float) -> void:
	audio_volume = value
	if ambient_player:
		ambient_player.volume_db = linear_to_db(maxf(0.001, audio_volume))
	_save_game()


func _set_combat_difficulty(value: float) -> void:
	combat_difficulty = value
	_save_game()


func _set_text_scale(value: float) -> void:
	text_scale = value
	if field_guide_text:
		field_guide_text.add_theme_font_size_override("normal_font_size", roundi(15.0 * text_scale))
	if dialog_body:
		dialog_body.add_theme_font_size_override("normal_font_size", roundi(15.0 * text_scale))
	_save_game()


func _open_export_save_dialog() -> void:
	if export_save_dialog:
		export_save_dialog.current_file = "ELYNDRA-Slot-%d.elyndra" % current_save_slot
		export_save_dialog.popup_centered_ratio(0.72)


func _open_import_save_dialog() -> void:
	if import_save_dialog:
		import_save_dialog.popup_centered_ratio(0.72)


func _export_save_to_path(path: String) -> void:
	_save_game()
	var source_path := ProjectSettings.globalize_path(_save_path())
	var result := DirAccess.copy_absolute(source_path, path)
	if result == OK:
		_toast("Journey backup exported · keep this file somewhere safe.")
	else:
		_toast("Backup export failed · check the destination and permissions.")


func _import_save_from_path(path: String) -> void:
	var imported := ConfigFile.new()
	if imported.load(path) != OK:
		_toast("That file is not a readable ELYNDRA journey backup.")
		return
	var schema := int(imported.get_value("meta", "schema", 0))
	if schema < 4 or schema > 8 or not imported.has_section("journey"):
		_toast("Unsupported or incomplete journey backup · current save preserved.")
		return
	var previous := ConfigFile.new()
	if previous.load(_save_path()) == OK:
		previous.save(_backup_path())
	var result := DirAccess.copy_absolute(path, ProjectSettings.globalize_path(_save_path()))
	if result != OK:
		_toast("Backup import failed · current save preserved.")
		return
	_load_game()
	_update_hud()
	_toast("Journey backup imported into Slot %d." % current_save_slot)


func _manual_save() -> void:
	_save_game()
	autosave_notice_clock = 0.0
	_toast("Journey saved locally · backup copy refreshed.")


func _make_atlas_texture() -> Texture2D:
	var size := 384
	var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.055, 0.09, 0.075, 1.0))
	for grid in range(1, 8):
		var p := int(float(grid) / 8.0 * float(size - 1))
		for offset in range(size):
			image.set_pixel(p, offset, Color(0.12, 0.17, 0.14, 1.0))
			image.set_pixel(offset, p, Color(0.12, 0.17, 0.14, 1.0))
	var route := [
		Vector3(0.0, 0.0, 6.0),
		Vector3(0.0, 0.0, -22.0),
		Vector3(-7.0, 0.0, -48.0),
		Vector3(2.0, 0.0, -69.0),
		Vector3(0.0, 0.0, -103.0)
	]
	for i in range(route.size() - 1):
		_draw_atlas_line(image, _atlas_world_to_pixel(route[i], size), _atlas_world_to_pixel(route[i + 1], size), Color(0.58, 0.67, 0.48, 1.0), 2)
	_draw_atlas_line(image, _atlas_world_to_pixel(Vector3(35.0, 0.0, -42.0), size), _atlas_world_to_pixel(Vector3(72.0, 0.0, -42.0), size), Color(0.31, 0.72, 0.68, 1.0), 2)
	var landmarks := [
		[Vector3(0.0, 0.0, 6.0), Color(0.94, 0.74, 0.4, 1.0), 6],
		[Vector3(0.0, 0.0, -22.0), Color(0.84, 0.58, 0.42, 1.0), 4],
		[Vector3(-7.0, 0.0, -48.0), Color(0.9, 0.8, 0.52, 1.0), 5],
		[Vector3(2.0, 0.0, -69.0), Color(0.3, 0.85, 0.62, 1.0), 5],
		[Vector3(0.0, 0.0, -103.0), Color(0.35, 0.9, 0.75, 1.0), 6],
		[Vector3(35.0, 0.0, -42.0), Color(0.28, 0.76, 0.72, 1.0), 4],
		[Vector3(72.0, 0.0, -42.0), Color(0.28, 0.76, 0.72, 1.0), 4],
		[Vector3(22.0, 0.0, 22.0), Color(0.94, 0.76, 0.4, 1.0), 5]
	]
	for landmark in landmarks:
		_draw_atlas_dot(image, _atlas_world_to_pixel(landmark[0], size), landmark[1], int(landmark[2]))
	if player:
		_draw_atlas_dot(image, _atlas_world_to_pixel(player.global_position, size), Color(1.0, 0.96, 0.76, 1.0), 5)
	return ImageTexture.create_from_image(image)


func _atlas_world_to_pixel(world_position: Vector3, size: int) -> Vector2i:
	var px := int(round((world_position.x + WORLD_HALF) / (WORLD_HALF * 2.0) * float(size - 1)))
	var py := int(round((world_position.z + WORLD_HALF) / (WORLD_HALF * 2.0) * float(size - 1)))
	return Vector2i(clampi(px, 0, size - 1), clampi(py, 0, size - 1))


func _draw_atlas_line(image: Image, from: Vector2i, to: Vector2i, color: Color, thickness: int = 1) -> void:
	var from_float := Vector2(float(from.x), float(from.y))
	var to_float := Vector2(float(to.x), float(to.y))
	var steps := maxi(1, int(from_float.distance_to(to_float)))
	for step in range(steps + 1):
		var point: Vector2 = from_float.lerp(to_float, float(step) / float(steps))
		for dx in range(-thickness, thickness + 1):
			for dy in range(-thickness, thickness + 1):
				var x := roundi(point.x) + dx
				var y := roundi(point.y) + dy
				if x >= 0 and y >= 0 and x < image.get_width() and y < image.get_height():
					image.set_pixel(x, y, color)


func _draw_atlas_dot(image: Image, center: Vector2i, color: Color, radius: int) -> void:
	for x in range(-radius, radius + 1):
		for y in range(-radius, radius + 1):
			if x * x + y * y <= radius * radius:
				var px := center.x + x
				var py := center.y + y
				if px >= 0 and py >= 0 and px < image.get_width() and py < image.get_height():
					image.set_pixel(px, py, color)


func _field_guide_copy(page: String) -> String:
	match page:
		"PACK":
			var gear := "Wayfarer's field kit"
			var equipment := ("Weapon: Marchsteel blade +%d\nArmor: travel leathers +%d\nRelic: signal lens" % [weapon_rank, armor_rank]) if has_signal_lens else ("Weapon: Marchsteel blade +%d\nArmor: travel leathers +%d\nRelic: none recovered" % [weapon_rank, armor_rank])
			return "[font_size=21][color=#9cd9b8]INVENTORY & EQUIPMENT[/color][/font_size]\n\n[b]" + gear + "[/b]\n" + equipment + "\n\n[b]Provisions[/b]\nTrail rations: %d\nField tonics: %d\nCrowns: %d\n\n[b]Gathered materials[/b]\nMoonleaf: %d\nSunmoss: %d\nIronwood: %d\n\n[b]Progression[/b]\nDiscipline rank: %d\nExperience: %d\nFieldcraft rank: %d (%d / %d)" % [rations, tonics, gold, moonleaf, sunmoss, ironwood, level, player_xp, fieldcraft_rank, fieldcraft_xp, fieldcraft_rank * 30]
		"ATLAS":
			var here := player.global_position if player else Vector3.ZERO
			return "[font_size=21][color=#9cd9b8]WESTERN MARCH ATLAS[/color][/font_size]\n\n[b]Your position[/b]  X %.1f  ·  Z %.1f\n[b]Greyhaven[/b]  X 0  ·  Z 6  ·  healer, fieldcraft bench and Wayfarer's Rest\n[b]Wayfarer Homestead[/b]  X 22  ·  Z 22  ·  %s\n[b]Broken Courier Cart[/b]  X -3.5  ·  Z -25  ·  the first trail clue\n[b]Old Watch[/b]  X -7  ·  Z -48  ·  Captain Ivo and the beacon\n[b]Sundered Shrine[/b]  X 2  ·  Z -69  ·  Soryn's green threshold\n[b]The Sealed Vault[/b]  X 0  ·  Z -103  ·  the three resonance pylons and the Warden\n\n[color=#a8c6b6]Travel north from Greyhaven along the courier road. Follow the green markers through the March. Rest at the campfire to recover and renew gathered growth.[/color]" % [here.x, here.z, ("improved shelter and porch" if homestead_level >= 2 else ("owned shelter" if homestead_level == 1 else "available plot · 80 crowns"))]
		"CODEX":
			return "[font_size=21][color=#9cd9b8]CODEX · THE FIRST AGE[/color][/font_size]\n\n[b]The Firstborn[/b]\nThe first peoples shaped the living world before the Seven Seals were raised. Their names survive in roots, stone and the memories of the old shrines.\n\n[b]The Seven Seals[/b]\nSeven ancient bindings hold the fracture between the waking world and the unmade dark. Their balance is the hidden measure of every kingdom.\n\n[b]The Eternal Soul[/b]\nA soul is not a vessel to be owned. It is the continuity of a life, its choices and the memories freely carried forward.\n\n[b]The Verdant Covenant[/b]\nSoryn's order once guarded the breach. Its final keeper chose to protect the living rather than obey the fear of the old council.\n\n[b]The Vault Warden[/b]\nThe Warden is bound to the breach, not to the throne. Its purpose can be understood, challenged or renewed."
		"SETTINGS":
			return "[font_size=21][color=#9cd9b8]GAMEPLAY & ACCESSIBILITY SETTINGS[/color][/font_size]\n\nAdjust camera response, follow distance, ambient sound, readable text size and combat difficulty. These preferences are stored in your selected local journey slot.\n\nThe camera settings apply immediately. Text size affects dialogue and the field guide. Sound controls adjust the procedural ambience."
		"HELP":
			return "[font_size=21][color=#9cd9b8]FIELD MANUAL & ACCESSIBILITY[/color][/font_size]\n\n[b]Keyboard[/b]\nWASD / arrows: move · mouse: look · Space / left mouse: light strike · Shift: heavy strike · Q: Ember · R: dodge · G: guard · E: interact · Tab: quests · I: inventory · M: atlas · K: codex · Esc: release mouse / close panel.\n\n[b]Survival[/b]\nF: eat a ration · V: drink · H: use a tonic. Rest at the campfire to recover. Hunger and thirst rise slowly; replenish them before they become critical.\n\n[b]Companion[/b]\nC toggles Soryn between follow and wait after the covenant is formed. Heals are automatic when you are nearby and injured.\n\n[b]Touchscreen[/b]\nLeft virtual pad moves. Drag the central area to look. Right-side controls attack, cast, dodge and guard. Lower controls use provisions, open the journal and command Soryn.\n\n[b]Controller[/b]\nLeft stick moves · right stick looks · A interacts · B dodges · X light strike · Y Ember · right shoulder heavy strike · left shoulder commands Soryn · Start opens the field guide · Back closes the active panel.\n\n[b]Accessibility[/b]\nThe field journal contains the complete control reference and readable text descriptions for every marked landmark. Pause camera movement with Esc before reading. The game is offline and all progress is stored on this device."
		_:
			return _journal_copy()


func _journal_copy() -> String:
	var chapter := "A ROAD GONE QUIET"
	var objective := "Speak with Elowen. The courier road has fallen silent."
	if story_stage == 1:
		chapter = "TRACKS BENEATH THE FERNS"
		objective = "Search the broken cart. Find the signal lens and the missing child's trail."
	elif story_stage == 2:
		chapter = "THE WATCH STILL LISTENS"
		objective = "Bring the lens to Captain Ivo at Old Watch. Choose who to warn."
	elif story_stage == 3:
		chapter = "A SHARD IN THE ROOT"
		objective = "Reach Soryn at the Sundered Shrine. The keeper may be more than a monster."
	elif story_stage == 4:
		chapter = "THE VAULT REMEMBERS"
		objective = "Break the three resonance pylons. The Warden's core is veiled until they fall."
	elif story_stage >= 5:
		chapter = "WHAT THE MARCH REMEMBERS"
		objective = "The vault has a keeper, the ember has an heir, or an old mind travels in your sigil."
	var choices := ""
	choices += "\n\n[b]Elowen:[/b] " + ("You promised to bring Nera home." if promised_child else ("You asked what she was hiding." if elowen_truth else "The road's silence is still unanswered."))
	choices += "\n[b]Old Watch:[/b] " + ("Greyhaven was warned before the shrine." if warned_greyhaven else ("The beam was aimed at the shrine." if story_stage >= 3 else "The lens has not reached Ivo."))
	choices += "\n[b]Verdant Covenant:[/b] " + ("You made an oath with Soryn." if covenant_pact else ("You took Soryn's warding mark." if story_stage >= 4 else "The keeper's offer waits at the shrine."))
	choices += "\n[b]The Warden:[/b] " + (("Bound by consent." if warden_bound else ("Ember Authority · sole active Divinity." if active_divinity != "" else ("Free to guard the breach." if story_stage >= 5 else "Its voice waits beyond the vault."))))
	var pack := "[b]Pack:[/b] " + str(rations) + " trail rations · " + str(tonics) + " field tonics · " + str(gold) + " crowns · " + str(level) + " discipline rank\n[b]Equipment:[/b] Marchsteel blade +%d · travel leathers +%d" % [weapon_rank, armor_rank]
	var fieldcraft := "\n\n[b]Fieldcraft rank %d:[/b] %d / %d experience · %d Moonleaf · %d Sunmoss · %d Ironwood" % [fieldcraft_rank, fieldcraft_xp, fieldcraft_rank * 30, moonleaf, sunmoss, ironwood]
	var side_quest := "\n\n[b]Side story · A Remedy for Mossfield:[/b] " + ("Complete. The lane is safe." if mossfield_quest_state == 2 else ("Gather 2 Moonleaf and 1 Sunmoss for Mara." if mossfield_quest_state == 1 else "Not yet accepted. Ask Mara about the sick neighbours."))
	var watch_quest := "\n\n[b]Side story · A Beacon for Old Watch:[/b] " + ("Complete. The green beacon shines over the March." if watch_quest_state == 2 else ("Bring 2 Ironwood and 1 Sunmoss to Captain Ivo." if watch_quest_state == 1 else "Not yet accepted. Speak with Ivo about the beacon."))
	var home_status := "\n\n[b]Homestead:[/b] " + ("Unowned plot · 80 crowns" if homestead_level == 0 else ("Owned · basic shelter" if homestead_level == 1 else "Improved · fenced garden and porch"))
	var dungeon_quest := "\n\n[b]Optional dungeon · Whispering Hollow:[/b] " + ("Complete. Three memory echoes have been returned to the rain." if dungeon_state == 2 else ("Recover %d / 3 memory echoes in the Hollow." % int(dungeon_echoes_found.count(true)) if dungeon_state == 1 else "The old arch waits east of Old Watch."))
	var soryn_quest := "\n\n[b]Side story · The Rootbound Names:[/b] " + ("Complete. The shrine's living archive is open." if soryn_quest_state == 2 else ("Bring 1 Moonleaf, 1 Sunmoss and 1 Ironwood to Soryn." if soryn_quest_state == 1 else "Not yet accepted. Speak with Soryn after reaching the Vault."))
	var companion_status := "\n\n[b]Verdant companion:[/b] " + ("Soryn is waiting at the last place you left him." if companion_waiting else ("Soryn follows your road and tends your wounds." if covenant_pact else "No companion oath has been made."))
	var calendar := "\n\n[b]March calendar:[/b] Day %d · %02d:%02d%s" % [world_day, int(floor(world_hour)), int(floor((world_hour - floor(world_hour)) * 60.0)), " · New Age+ cycle" if new_game_plus else ""]
	return "[font_size=19][color=#9cd9b8]" + chapter + "[/color][/font_size]\n\n" + objective + "\n\n" + choices + "\n\n" + pack + fieldcraft + side_quest + watch_quest + soryn_quest + dungeon_quest + home_status + companion_status + calendar


func _update_hud() -> void:
	if not hud_objective or not player:
		return
	var objective := "Speak with Elowen. Three wagons vanished on the courier road."
	var kicker := "ACT I  ·  THE WESTERN MARCH"
	match story_stage:
		1:
			objective = "Search the broken cart. The Briar Stalker is hunting near the road."
		2:
			objective = "Follow the signal lens to Old Watch. Ivo knows the voice."
		3:
			objective = "Reach the Sundered Shrine. The keeper is waiting among the roots."
		4:
			objective = "Break %d rune pylons. Expose the Vault Warden's core." % pylons_left
			kicker = "ACT I  ·  THE VAULT REMEMBERS"
		5:
			objective = "Chapter complete. The Western March remains open to you."
			kicker = "ACT I  ·  WHAT THE MARCH REMEMBERS"
	hud_objective.text = objective
	objective_kicker.text = kicker
	hud_health.value = player_hp
	hud_stamina.value = player_stamina
	hud_aether.value = player_aether / 70.0 * 100.0
	health_label.text = "VITALITY  %03d" % roundi(player_hp)
	stamina_label.text = "STAMINA  %03d" % roundi(player_stamina)
	aether_label.text = "AETHER  %02d" % roundi(player_aether)
	var survival := hud_health.get_parent().get_node_or_null("Survival readout") as Label
	if survival:
		survival.text = "HUNGER %02d  ·  THIRST %02d  ·  RATIONS %d  ·  TONICS %d" % [roundi(player_hunger), roundi(player_thirst), rations, tonics]
	hud_boss.visible = warden_active and not warden_down
	hud_boss_name.visible = hud_boss.visible
	hud_boss.value = warden_health / 360.0 * 100.0
	if hud_boss_name.visible:
		hud_boss_name.text = "VAULT WARDEN  ·  PHASE %d  ·  %d RUNES" % [warden_phase, pylons_left]
	var hint := ""
	for hotspot in hotspots:
		var allowed := int(hotspot["stage"]) == story_stage
		if String(hotspot["id"]) == "mara":
			allowed = story_stage <= 1 or mossfield_quest_state == 1
		if String(hotspot["id"]) == "ivo":
			allowed = story_stage == 2 or watch_quest_state == 1
		if String(hotspot["id"]) == "soryn":
			allowed = story_stage == 3 or (story_stage >= 4 and soryn_quest_state < 2)
		if String(hotspot["id"]) == "dungeon_entry":
			allowed = story_started and story_stage >= 2 and not dungeon_inside
		if String(hotspot["id"]) == "dungeon_exit":
			allowed = dungeon_inside
		if String(hotspot["id"]).begins_with("dungeon_echo_"):
			var echo_index := int(String(hotspot["id"]).get_slice("_", 2)) - 1
			allowed = dungeon_inside and echo_index >= 0 and echo_index < 3 and not bool(dungeon_echoes_found[echo_index])
		if String(hotspot["id"]) == "cart":
			allowed = story_stage == 1
		if String(hotspot["id"]) == "warden":
			allowed = story_stage == 4
		if String(hotspot["id"]) == "workbench":
			allowed = story_started and story_stage >= 1
		if String(hotspot["id"]) == "campfire":
			allowed = story_started
		if String(hotspot["id"]) == "homestead":
			allowed = story_started and not dungeon_inside
		if String(hotspot["id"]).begins_with("gather_"):
			allowed = story_started and story_stage >= 1 and not bool(gathered_nodes.get(String(hotspot["id"]), false))
		if allowed and _flat_distance(player.global_position, hotspot["pos"]) < 5.0:
			hint = String(hotspot["hint"])
			break
	if story_stage == 4 and hint == "":
		for pylon in pylons:
			if pylon.visible and _flat_distance(player.global_position, pylon.global_position) < 5.0:
				hint = "SPACE · Strike a resonance pylon"
				break
	if _flat_distance(player.global_position, Vector3(14.2, player.global_position.y, -24.0)) < 7.0:
		hint = "E · Drink from the rain-fed stream"
	if covenant_pact and hint == "":
		hint = "C · Ask Soryn to wait" if not companion_waiting else "C · Ask Soryn to follow"
	hud_hint.text = hint
	hud_hint.visible = hint != "" and not dialogue_open and not journal_open


func _toast(message: String) -> void:
	if not hud_message:
		return
	hud_message.text = message
	hud_message.visible = true
	message_clock = 3.1


func _save_path() -> String:
	return SAVE_PATH if current_save_slot == 1 else "user://frontier_slot_%d.save" % current_save_slot


func _backup_path() -> String:
	return SAVE_BACKUP_PATH if current_save_slot == 1 else "user://frontier_slot_%d.save.bak" % current_save_slot


func _on_save_slot_selected(index: int) -> void:
	current_save_slot = clampi(index + 1, 1, 3)
	var continue_button := title_panel.find_child("Continue button", true, false) as Button if title_panel else null
	if continue_button:
		continue_button.visible = FileAccess.file_exists(_save_path()) or FileAccess.file_exists(_backup_path())


func _save_game() -> void:
	if not player:
		return
	var previous := ConfigFile.new()
	if FileAccess.file_exists(_save_path()) and previous.load(_save_path()) == OK:
		previous.save(_backup_path())
	var config := ConfigFile.new()
	config.set_value("meta", "schema", 8)
	config.set_value("journey", "world_hour", world_hour)
	config.set_value("journey", "world_day", world_day)
	config.set_value("journey", "mossfield_quest", mossfield_quest_state)
	config.set_value("journey", "watch_quest", watch_quest_state)
	config.set_value("journey", "soryn_quest", soryn_quest_state)
	config.set_value("journey", "last_fieldcraft_regrowth_day", last_fieldcraft_regrowth_day)
	config.set_value("journey", "dungeon_state", dungeon_state)
	config.set_value("journey", "dungeon_inside", dungeon_inside)
	config.set_value("journey", "dungeon_echoes_found", dungeon_echoes_found)
	config.set_value("settings", "camera_sensitivity", camera_sensitivity)
	config.set_value("settings", "camera_distance", camera_distance)
	config.set_value("settings", "audio_volume", audio_volume)
	config.set_value("settings", "text_scale", text_scale)
	config.set_value("settings", "combat_difficulty", combat_difficulty)
	config.set_value("journey", "player_name", player_name)
	config.set_value("journey", "stalker_hp", stalker_health)
	config.set_value("journey", "stage", story_stage)
	config.set_value("journey", "new_game_plus", new_game_plus)
	config.set_value("journey", "homestead_level", homestead_level)
	config.set_value("journey", "position", player.global_position)
	config.set_value("journey", "hp", player_hp)
	config.set_value("journey", "stamina", player_stamina)
	config.set_value("journey", "aether", player_aether)
	config.set_value("journey", "hunger", player_hunger)
	config.set_value("journey", "thirst", player_thirst)
	config.set_value("journey", "xp", player_xp)
	config.set_value("journey", "gold", gold)
	config.set_value("journey", "rations", rations)
	config.set_value("journey", "tonics", tonics)
	config.set_value("journey", "moonleaf", moonleaf)
	config.set_value("journey", "sunmoss", sunmoss)
	config.set_value("journey", "ironwood", ironwood)
	config.set_value("journey", "fieldcraft_xp", fieldcraft_xp)
	config.set_value("journey", "fieldcraft_rank", fieldcraft_rank)
	config.set_value("journey", "weapon_rank", weapon_rank)
	config.set_value("journey", "armor_rank", armor_rank)
	config.set_value("journey", "gathered_nodes", gathered_nodes)
	config.set_value("journey", "level", level)
	config.set_value("journey", "promised", promised_child)
	config.set_value("journey", "truth", elowen_truth)
	config.set_value("journey", "warned", warned_greyhaven)
	config.set_value("journey", "pact", covenant_pact)
	config.set_value("journey", "companion_waiting", companion_waiting)
	config.set_value("journey", "companion_revive_day", companion_revive_day)
	config.set_value("journey", "lens", has_signal_lens)
	config.set_value("journey", "stalker_dead", stalker_dead)
	config.set_value("journey", "warden_active", warden_active)
	config.set_value("journey", "warden_hp", warden_health)
	config.set_value("journey", "warden_phase", warden_phase)
	config.set_value("journey", "warden_down", warden_down)
	config.set_value("journey", "pylons_left", pylons_left)
	config.set_value("journey", "divinity", active_divinity)
	config.set_value("journey", "bound", warden_bound)
	config.set_value("journey", "ending", _all_ending_text)
	var save_error := config.save(_save_path())
	if save_error != OK:
		_toast("Save failed. Your previous safety copy is preserved.")


func _load_game() -> void:
	if not FileAccess.file_exists(_save_path()) and not FileAccess.file_exists(_backup_path()):
		return
	var config := ConfigFile.new()
	var load_error := config.load(_save_path())
	if load_error != OK:
		var backup := ConfigFile.new()
		if backup.load(_backup_path()) != OK:
			_toast("The journey file could not be read. A new journey is available.")
			return
		config = backup
		_toast("Journey recovered from its previous safety copy.")
	camera_sensitivity = clampf(float(config.get_value("settings", "camera_sensitivity", 1.0)), 0.5, 2.0)
	camera_distance = clampf(float(config.get_value("settings", "camera_distance", 9.4)), 6.0, 13.0)
	audio_volume = clampf(float(config.get_value("settings", "audio_volume", 0.08)), 0.0, 1.0)
	text_scale = clampf(float(config.get_value("settings", "text_scale", 1.0)), 0.8, 1.6)
	combat_difficulty = clampf(float(config.get_value("settings", "combat_difficulty", 1.0)), 0.75, 1.5)
	if ambient_player:
		ambient_player.volume_db = linear_to_db(maxf(0.001, audio_volume))
	if field_guide_text:
		field_guide_text.add_theme_font_size_override("normal_font_size", roundi(15.0 * text_scale))
	if dialog_body:
		dialog_body.add_theme_font_size_override("normal_font_size", roundi(15.0 * text_scale))
	var loaded_settings := {
		"Camera sensitivity": camera_sensitivity,
		"Camera distance": camera_distance,
		"Ambient sound": audio_volume,
		"Text size": text_scale,
		"Combat difficulty": combat_difficulty
	}
	for setting_name in loaded_settings.keys():
		if setting_sliders.has(setting_name):
			var slider: HSlider = setting_sliders[setting_name]
			slider.set_value_no_signal(float(loaded_settings[setting_name]))
	world_hour = clampf(float(config.get_value("journey", "world_hour", 9.0)), 0.0, 23.999)
	world_day = clampi(int(config.get_value("journey", "world_day", 1)), 1, 9999)
	mossfield_quest_state = clampi(int(config.get_value("journey", "mossfield_quest", 0)), 0, 2)
	watch_quest_state = clampi(int(config.get_value("journey", "watch_quest", 0)), 0, 2)
	soryn_quest_state = clampi(int(config.get_value("journey", "soryn_quest", 0)), 0, 2)
	last_fieldcraft_regrowth_day = clampi(int(config.get_value("journey", "last_fieldcraft_regrowth_day", 1)), 1, 9999)
	dungeon_state = clampi(int(config.get_value("journey", "dungeon_state", 0)), 0, 2)
	dungeon_inside = bool(config.get_value("journey", "dungeon_inside", false))
	var saved_echoes: Variant = config.get_value("journey", "dungeon_echoes_found", [false, false, false])
	if saved_echoes is Array and saved_echoes.size() == 3:
		dungeon_echoes_found = saved_echoes
	for i in range(dungeon_echo_nodes.size()):
		dungeon_echo_nodes[i].visible = not bool(dungeon_echoes_found[i])
	if dungeon_inside:
		player.global_position = Vector3(72.0, ground_height(72.0, -42.0) + 0.25, -31.0)
	story_stage = clampi(int(config.get_value("journey", "stage", 0)), 0, 5)
	new_game_plus = bool(config.get_value("journey", "new_game_plus", false))
	homestead_level = clampi(int(config.get_value("journey", "homestead_level", 0)), 0, 2)
	if homestead_root:
		homestead_root.visible = homestead_level > 0
	if homestead_upgrade_root:
		homestead_upgrade_root.visible = homestead_level >= 2
	player.global_position = config.get_value("journey", "position", Vector3(0.0, 0.0, 6.0))
	player_hp = clampf(float(config.get_value("journey", "hp", 100.0)), 1.0, 100.0)
	player_stamina = clampf(float(config.get_value("journey", "stamina", 100.0)), 0.0, 100.0)
	player_aether = clampf(float(config.get_value("journey", "aether", 70.0)), 0.0, 70.0)
	player_hunger = clampf(float(config.get_value("journey", "hunger", 12.0)), 0.0, 100.0)
	player_thirst = clampf(float(config.get_value("journey", "thirst", 16.0)), 0.0, 100.0)
	player_name = String(config.get_value("journey", "player_name", player_name))
	player_xp = int(config.get_value("journey", "xp", 0))
	gold = int(config.get_value("journey", "gold", 8))
	rations = int(config.get_value("journey", "rations", 3))
	tonics = clampi(int(config.get_value("journey", "tonics", 2)), 0, 999)
	moonleaf = clampi(int(config.get_value("journey", "moonleaf", 0)), 0, 999)
	sunmoss = clampi(int(config.get_value("journey", "sunmoss", 0)), 0, 999)
	ironwood = clampi(int(config.get_value("journey", "ironwood", 0)), 0, 999)
	fieldcraft_xp = clampi(int(config.get_value("journey", "fieldcraft_xp", 0)), 0, 9999)
	fieldcraft_rank = clampi(int(config.get_value("journey", "fieldcraft_rank", 1)), 1, 5)
	weapon_rank = clampi(int(config.get_value("journey", "weapon_rank", 0)), 0, 3)
	armor_rank = clampi(int(config.get_value("journey", "armor_rank", 0)), 0, 3)
	var saved_gathered: Variant = config.get_value("journey", "gathered_nodes", {})
	gathered_nodes = saved_gathered if saved_gathered is Dictionary else {}
	for node_id in gathered_nodes.keys():
		if gather_node_meshes.has(node_id):
			var gather_node: Node3D = gather_node_meshes[node_id]
			gather_node.visible = not bool(gathered_nodes[node_id])
	level = clampi(int(config.get_value("journey", "level", 1)), 1, 99)
	promised_child = bool(config.get_value("journey", "promised", false))
	elowen_truth = bool(config.get_value("journey", "truth", false))
	warned_greyhaven = bool(config.get_value("journey", "warned", false))
	covenant_pact = bool(config.get_value("journey", "pact", false))
	companion_waiting = bool(config.get_value("journey", "companion_waiting", false))
	companion_revive_day = clampi(int(config.get_value("journey", "companion_revive_day", 0)), 0, 9999)
	has_signal_lens = bool(config.get_value("journey", "lens", false))
	stalker_dead = bool(config.get_value("journey", "stalker_dead", false))
	stalker_active = story_stage >= 1 and not stalker_dead
	stalker_health = clampf(float(config.get_value("journey", "stalker_hp", 82.0)), 0.0, 82.0)
	stalker.visible = stalker_active
	warden_active = bool(config.get_value("journey", "warden_active", false))
	warden_health = float(config.get_value("journey", "warden_hp", 360.0))
	warden_phase = int(config.get_value("journey", "warden_phase", 1))
	warden_down = bool(config.get_value("journey", "warden_down", false))
	pylons_left = int(config.get_value("journey", "pylons_left", 3))
	active_divinity = String(config.get_value("journey", "divinity", ""))
	warden_bound = bool(config.get_value("journey", "bound", false))
	_all_ending_text = String(config.get_value("journey", "ending", ""))
	warden.visible = not warden_down
	for i in range(pylons.size()):
		pylons[i].visible = i < pylons_left
	_update_world_clock()


func _level_up_if_ready() -> void:
	var threshold := level * 60
	if player_xp >= threshold:
		player_xp -= threshold
		level += 1
		player_hp = minf(100.0, player_hp + 12.0)
		player_stamina = minf(100.0, player_stamina + 12.0)
		_toast("Discipline deepened · rank %d" % level)

