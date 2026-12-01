class_name Player
extends CharacterBody3D
## Personagem do esqueleto técnico: anda, corre, pula e olha com o mouse.
## O arnês de ganchos chega na Sprint 1.

@export_group("Movimento")
@export var walk_speed := 7.0
@export var sprint_speed := 13.0
@export var jump_velocity := 6.5
@export var ground_acceleration := 45.0
@export var air_acceleration := 10.0

@export_group("Câmera")
@export var mouse_sensitivity := 0.0025
@export var camera_distance := 5.5

const SPAWN_POINT := Vector3(0.0, 1.0, 0.0)
const FALL_LIMIT := -40.0
const BODY_RADIUS := 0.4
const BODY_HEIGHT := 1.8

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _yaw_pivot: Node3D
var _pitch_pivot: Node3D
var _body_mesh: MeshInstance3D


func _ready() -> void:
	_build_body()
	_build_camera()


func _unhandled_input(event: InputEvent) -> void:
	var motion := event as InputEventMouseMotion
	if motion == null or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	_yaw_pivot.rotate_y(-motion.screen_relative.x * mouse_sensitivity)
	_pitch_pivot.rotate_x(-motion.screen_relative.y * mouse_sensitivity)
	_pitch_pivot.rotation.x = clampf(_pitch_pivot.rotation.x, deg_to_rad(-80.0), deg_to_rad(70.0))


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var yaw_basis := _yaw_pivot.global_transform.basis
	var direction := yaw_basis.x * input_dir.x + yaw_basis.z * input_dir.y
	direction.y = 0.0
	if direction.length_squared() > 0.0001:
		direction = direction.normalized()

	var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	var acceleration := ground_acceleration if is_on_floor() else air_acceleration
	var horizontal := Vector3(velocity.x, 0.0, velocity.z)
	horizontal = horizontal.move_toward(direction * speed * input_dir.length(), acceleration * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	move_and_slide()

	if direction != Vector3.ZERO:
		var target_yaw := atan2(-direction.x, -direction.z)
		_body_mesh.rotation.y = lerp_angle(_body_mesh.rotation.y, target_yaw, minf(1.0, 12.0 * delta))

	if global_position.y < FALL_LIMIT:
		global_position = SPAWN_POINT
		velocity = Vector3.ZERO


func get_horizontal_speed() -> float:
	return Vector2(velocity.x, velocity.z).length()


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
	spring_arm.spring_length = camera_distance
	spring_arm.margin = 0.3
	spring_arm.add_excluded_object(get_rid())
	_pitch_pivot.add_child(spring_arm)

	var camera := Camera3D.new()
	camera.fov = 75.0
	camera.far = 1500.0
	spring_arm.add_child(camera)
	camera.make_current()
