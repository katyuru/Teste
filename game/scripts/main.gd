extends Node3D
## Cena de teste da Sprint 0 ("esqueleto técnico").
## Monta um mapa cinza em código: chão, uma floresta de troncos colossais e um trecho de muralha.
## Serve para validar a publicação no navegador, os controles e o desempenho no PC do dono.

const WORLD_SEED := 20261201
const TREE_COUNT := 70
const FOREST_RADIUS := 220.0
const SPAWN_CLEARING := 18.0
const MIN_TREE_SPACING := 14.0
const WALL_DISTANCE := 260.0
const SPAWN_POINT := Vector3(0.0, 1.0, 0.0)

const GRID_SHADER := preload("res://shaders/grid.gdshader")

var _player: Player
var _hud: Hud


func _ready() -> void:
	_build_environment()
	_build_ground()
	_build_forest()
	_build_wall()

	_player = Player.new()
	_player.name = "Player"
	add_child(_player)
	_player.global_position = SPAWN_POINT

	_hud = Hud.new()
	_hud.name = "Hud"
	add_child(_hud)
	_hud.setup(_player)


func _unhandled_input(event: InputEvent) -> void:
	# No navegador, o mouse só pode ser "capturado" em resposta a um clique.
	if event is InputEventMouseButton and event.is_pressed():
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed("release_mouse"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _build_environment() -> void:
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.32, 0.5, 0.75)
	sky_material.sky_horizon_color = Color(0.72, 0.78, 0.85)
	sky_material.ground_horizon_color = Color(0.6, 0.62, 0.6)
	sky_material.ground_bottom_color = Color(0.25, 0.27, 0.25)

	var sky := Sky.new()
	sky.sky_material = sky_material

	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.7, 0.76, 0.82)
	environment.fog_density = 0.002

	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55.0, -35.0, 0.0)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 120.0
	add_child(sun)


func _build_ground() -> void:
	var material := _make_grid_material(Color(0.46, 0.52, 0.42), Color(0.36, 0.42, 0.33), 2.0)
	_add_static_box(Vector3(1200.0, 1.0, 1200.0), Vector3(0.0, -0.5, 0.0), material)


func _build_forest() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = WORLD_SEED
	var material := _make_grid_material(Color(0.45, 0.36, 0.28), Color(0.36, 0.28, 0.21), 1.0)
	var positions: Array[Vector2] = []
	var attempts := 0
	while positions.size() < TREE_COUNT and attempts < TREE_COUNT * 20:
		attempts += 1
		var angle := rng.randf() * TAU
		var distance := sqrt(rng.randf()) * FOREST_RADIUS
		var spot := Vector2(cos(angle), sin(angle)) * distance
		if spot.length() < SPAWN_CLEARING or _is_too_close(spot, positions):
			continue
		positions.append(spot)
		var radius := rng.randf_range(1.6, 3.6)
		var height := rng.randf_range(45.0, 90.0)
		_add_trunk(Vector3(spot.x, 0.0, spot.y), radius, height, material)


func _build_wall() -> void:
	var material := _make_grid_material(Color(0.62, 0.6, 0.56), Color(0.5, 0.48, 0.45), 4.0)
	_add_static_box(Vector3(700.0, 55.0, 10.0), Vector3(0.0, 27.5, -WALL_DISTANCE), material)


func _is_too_close(spot: Vector2, others: Array[Vector2]) -> bool:
	for other in others:
		if other.distance_to(spot) < MIN_TREE_SPACING:
			return true
	return false


func _make_grid_material(base: Color, line: Color, cell_size: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = GRID_SHADER
	material.set_shader_parameter("base_color", base)
	material.set_shader_parameter("line_color", line)
	material.set_shader_parameter("cell_size", cell_size)
	return material


func _add_static_box(size: Vector3, center: Vector3, material: Material) -> void:
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	_add_static_body(box_shape, box_mesh, material, center)


func _add_trunk(base: Vector3, radius: float, height: float, material: Material) -> void:
	var cylinder_shape := CylinderShape3D.new()
	cylinder_shape.radius = radius
	cylinder_shape.height = height
	var cylinder_mesh := CylinderMesh.new()
	cylinder_mesh.top_radius = radius
	cylinder_mesh.bottom_radius = radius
	cylinder_mesh.height = height
	cylinder_mesh.radial_segments = 12
	cylinder_mesh.rings = 1
	_add_static_body(cylinder_shape, cylinder_mesh, material, base + Vector3(0.0, height * 0.5, 0.0))


func _add_static_body(shape: Shape3D, mesh: Mesh, material: Material, center: Vector3) -> void:
	var body := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	body.position = center
	add_child(body)
