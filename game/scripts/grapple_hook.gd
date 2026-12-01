class_name GrappleHook
extends Node3D
## Um gancho com cabo. Preso num ponto, limita a distância do jogador até ele (como um pêndulo).
## A física fica no Player; aqui ficam o estado do gancho e o desenho do cabo.

var attached := false
var anchor := Vector3.ZERO
var rope_length := 0.0

var _cable: MeshInstance3D
var _tip: MeshInstance3D


## Monta o desenho. Chame depois de adicionar o gancho à cena.
func setup(tip_color: Color) -> void:
	# O cabo é desenhado em coordenadas do mundo, sem seguir a rotação do jogador.
	top_level = true
	visible = false

	var cable_material := StandardMaterial3D.new()
	cable_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cable_material.albedo_color = Color(0.12, 0.12, 0.14)
	var cable_mesh := CylinderMesh.new()
	cable_mesh.top_radius = 0.035
	cable_mesh.bottom_radius = 0.035
	cable_mesh.height = 1.0
	cable_mesh.radial_segments = 6
	cable_mesh.rings = 1
	_cable = MeshInstance3D.new()
	_cable.mesh = cable_mesh
	_cable.material_override = cable_material
	_cable.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_cable)

	var tip_material := StandardMaterial3D.new()
	tip_material.albedo_color = tip_color
	tip_material.emission_enabled = true
	tip_material.emission = tip_color * 0.6
	var tip_mesh := SphereMesh.new()
	tip_mesh.radius = 0.25
	tip_mesh.height = 0.5
	tip_mesh.radial_segments = 8
	tip_mesh.rings = 4
	_tip = MeshInstance3D.new()
	_tip.mesh = tip_mesh
	_tip.material_override = tip_material
	add_child(_tip)


func attach(point: Vector3, from: Vector3) -> void:
	anchor = point
	rope_length = from.distance_to(point)
	attached = true
	visible = true


func release() -> void:
	attached = false
	visible = false


## Estica o cabo da mão do jogador (origin) até o ponto preso.
func update_visual(origin: Vector3) -> void:
	if not attached:
		return
	var span := anchor - origin
	var length := span.length()
	if length < 0.01:
		return
	var axis_y := span / length
	var axis_x := axis_y.cross(Vector3.FORWARD)
	if axis_x.length_squared() < 0.0001:
		axis_x = axis_y.cross(Vector3.RIGHT)
	axis_x = axis_x.normalized()
	var axis_z := axis_x.cross(axis_y)
	_cable.global_transform = Transform3D(Basis(axis_x, axis_y * length, axis_z), origin + span * 0.5)
	_tip.global_position = anchor
