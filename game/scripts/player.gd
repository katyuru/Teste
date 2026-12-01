class_name Player
extends CharacterBody3D
## Personagem: anda, corre e pula no chão; no ar, voa com dois ganchos (Q e E) e gás (Espaço).
## Os números de "sensação" vêm do autoload Tuning (painel de ajustes na tela de pausa).

const HOOK_ACTIONS: Array[String] = ["hook_left", "hook_right"]
const HOOK_COLORS: Array[Color] = [Color(0.25, 0.75, 0.85), Color(0.95, 0.55, 0.2)]
const SPAWN_POINT := Vector3(0.0, 1.0, 0.0)
const FALL_LIMIT := -40.0
const BODY_RADIUS := 0.4
const BODY_HEIGHT := 1.8
const CHEST_HEIGHT := 1.2
const MIN_ROPE := 2.0
const WALK_SPEED := 7.0
const SPRINT_SPEED := 13.0
const JUMP_VELOCITY := 6.5
const GROUND_ACCELERATION := 45.0
const MOUSE_SENSITIVITY := 0.0025
const CAMERA_DISTANCE := 5.5
## Quanto o gás empurra para cima, além da direção escolhida.
const GAS_LIFT := 0.25

var gas := 0.0
var aim_valid := false
var aim_point := Vector3.ZERO

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _yaw_pivot: Node3D
var _pitch_pivot: Node3D
var _camera: Camera3D
var _body_mesh: MeshInstance3D
var _hooks: Array[GrappleHook] = []


func _ready() -> void:
	_build_body()
	_build_camera()
	for index in HOOK_ACTIONS.size():
		var hook := GrappleHook.new()
		hook.name = "Hook%d" % index
		add_child(hook)
		hook.setup(HOOK_COLORS[index])
		_hooks.append(hook)
	gas = Tuning.value("gas_capacity")


func _unhandled_input(event: InputEvent) -> void:
	var motion := event as InputEventMouseMotion
	if motion == null or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	_yaw_pivot.rotate_y(-motion.screen_relative.x * MOUSE_SENSITIVITY)
	_pitch_pivot.rotate_x(-motion.screen_relative.y * MOUSE_SENSITIVITY)
	_pitch_pivot.rotation.x = clampf(_pitch_pivot.rotation.x, deg_to_rad(-80.0), deg_to_rad(70.0))


func _physics_process(delta: float) -> void:
	_update_aim()
	_read_hook_input()
	var on_floor := is_on_floor()
	var reeling := is_hooked() and Input.is_action_pressed("reel") and gas > 0.0

	if not on_floor:
		velocity.y -= _gravity * Tuning.value("gravity_scale") * delta

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var wish := _wish_direction(input_dir)
	if on_floor and not reeling:
		_ground_move(wish, input_dir, delta)
	else:
		_air_move(wish, on_floor, delta)

	if reeling:
		gas = maxf(0.0, gas - Tuning.value("gas_use") * 0.5 * delta)
	for hook in _hooks:
		if hook.attached:
			_apply_rope(hook, reeling, delta)

	var max_speed := Tuning.value("max_speed")
	if velocity.length() > max_speed:
		velocity = velocity.normalized() * max_speed

	move_and_slide()
	for hook in _hooks:
		if hook.attached:
			_correct_rope(hook)
	_face_motion(wish, delta)

	if global_position.y < FALL_LIMIT:
		respawn()


func _process(_delta: float) -> void:
	var right := _yaw_pivot.global_transform.basis.x
	for index in _hooks.size():
		var side := -1.0 if index == 0 else 1.0
		_hooks[index].update_visual(global_position + Vector3.UP + right * (0.35 * side))


func is_hooked() -> bool:
	for hook in _hooks:
		if hook.attached:
			return true
	return false


func gas_ratio() -> float:
	return gas / maxf(1.0, Tuning.value("gas_capacity"))


func get_speed() -> float:
	return velocity.length()


func get_horizontal_speed() -> float:
	return Vector2(velocity.x, velocity.z).length()


func respawn() -> void:
	for hook in _hooks:
		hook.release()
	global_position = SPAWN_POINT
	velocity = Vector3.ZERO
	gas = Tuning.value("gas_capacity")


# ---------- movimento ----------

func _ground_move(wish: Vector3, input_dir: Vector2, delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY
	var speed := SPRINT_SPEED if Input.is_action_pressed("sprint") else WALK_SPEED
	var horizontal := Vector3(velocity.x, 0.0, velocity.z)
	horizontal = horizontal.move_toward(wish * speed * input_dir.length(), GROUND_ACCELERATION * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	gas = minf(Tuning.value("gas_capacity"), gas + Tuning.value("gas_refill") * delta)


func _air_move(wish: Vector3, on_floor: bool, delta: float) -> void:
	velocity += wish * Tuning.value("air_control") * delta
	velocity *= maxf(0.0, 1.0 - Tuning.value("air_drag") * delta)
	if on_floor or not Input.is_action_pressed("gas") or gas <= 0.0:
		return
	# Sem direção apertada, o gás empurra para onde a câmera olha.
	var direction := wish if wish != Vector3.ZERO else -_camera.global_transform.basis.z
	direction = (direction + Vector3.UP * GAS_LIFT).normalized()
	velocity += direction * Tuning.value("gas_boost") * delta
	gas = maxf(0.0, gas - Tuning.value("gas_use") * delta)


# ---------- ganchos ----------

## A mira é o centro da tela: um raio da câmera até o alcance do gancho.
func _update_aim() -> void:
	aim_valid = false
	if not is_instance_valid(_camera):
		return
	var reach := Tuning.value("hook_range")
	var from := _camera.global_position
	var to := from - _camera.global_transform.basis.z * (reach + CAMERA_DISTANCE)
	var query := PhysicsRayQueryParameters3D.create(from, to, 0xFFFFFFFF, [get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var point: Vector3 = hit["position"]
	if _chest().distance_to(point) <= reach:
		aim_valid = true
		aim_point = point


func _read_hook_input() -> void:
	var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	for index in _hooks.size():
		var action := HOOK_ACTIONS[index]
		var hook := _hooks[index]
		if Input.is_action_just_pressed(action) and captured and aim_valid:
			hook.attach(aim_point, _chest())
		elif Input.is_action_just_released(action) and hook.attached:
			hook.release()


## O cabo não estica: corta a parte da velocidade que afasta do ponto preso.
## Recolher encurta o cabo e puxa o jogador em direção ao ponto.
func _apply_rope(hook: GrappleHook, reeling: bool, delta: float) -> void:
	var offset := _chest() - hook.anchor
	var distance := offset.length()
	if distance < 0.001:
		return
	var outward := offset / distance
	if reeling:
		hook.rope_length = maxf(MIN_ROPE, hook.rope_length - Tuning.value("reel_speed") * delta)
		velocity -= outward * Tuning.value("reel_pull") * delta
	if distance >= hook.rope_length:
		var away := velocity.dot(outward)
		if away > 0.0:
			velocity -= outward * away


## Depois do movimento, puxa o jogador de volta se ele passou do comprimento do cabo.
func _correct_rope(hook: GrappleHook) -> void:
	var offset := _chest() - hook.anchor
	var distance := offset.length()
	if distance <= hook.rope_length + 0.05:
		return
	var target := hook.anchor + offset / distance * hook.rope_length
	move_and_collide(target - _chest())


# ---------- auxiliares ----------

func _chest() -> Vector3:
	return global_position + Vector3.UP * CHEST_HEIGHT


func _wish_direction(input_dir: Vector2) -> Vector3:
	var yaw_basis := _yaw_pivot.global_transform.basis
	var direction := yaw_basis.x * input_dir.x + yaw_basis.z * input_dir.y
	direction.y = 0.0
	return direction.normalized() if direction.length_squared() > 0.0001 else Vector3.ZERO


func _face_motion(wish: Vector3, delta: float) -> void:
	var facing := wish if is_on_floor() else Vector3(velocity.x, 0.0, velocity.z)
	if facing.length_squared() < 0.01:
		return
	var target_yaw := atan2(-facing.x, -facing.z)
	_body_mesh.rotation.y = lerp_angle(_body_mesh.rotation.y, target_yaw, minf(1.0, 12.0 * delta))


func _build_body() -> void:
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = BODY_RADIUS
	capsule_shape.height = BODY_HEIGHT
	var collision := CollisionShape3D.new()
	collision.shape = capsule_shape
	collision.position.y = BODY_HEIGHT * 0.5
	add_child(collision)

	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.85, 0.33, 0.18)

	var capsule_mesh := CapsuleMesh.new()
	capsule_mesh.radius = BODY_RADIUS
	capsule_mesh.height = BODY_HEIGHT
	_body_mesh = MeshInstance3D.new()
	_body_mesh.mesh = capsule_mesh
	_body_mesh.material_override = material
	_body_mesh.position.y = BODY_HEIGHT * 0.5
	add_child(_body_mesh)

	# Um "nariz" para mostrar para onde o personagem está virado.
	var nose_mesh := BoxMesh.new()
	nose_mesh.size = Vector3(0.25, 0.15, 0.3)
	var nose := MeshInstance3D.new()
	nose.mesh = nose_mesh
	nose.material_override = material
	nose.position = Vector3(0.0, 0.55, -0.4)
	_body_mesh.add_child(nose)


func _build_camera() -> void:
	_yaw_pivot = Node3D.new()
	_yaw_pivot.position.y = 1.6
	add_child(_yaw_pivot)

	_pitch_pivot = Node3D.new()
	_yaw_pivot.add_child(_pitch_pivot)

	var spring_arm := SpringArm3D.new()
	spring_arm.spring_length = CAMERA_DISTANCE
	spring_arm.margin = 0.3
	spring_arm.add_excluded_object(get_rid())
	_pitch_pivot.add_child(spring_arm)

	_camera = Camera3D.new()
	_camera.fov = 75.0
	_camera.far = 1500.0
	spring_arm.add_child(_camera)
	_camera.make_current()
