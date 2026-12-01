class_name Hud
extends CanvasLayer
## Interface mínima: versão, FPS e velocidade no canto, e a tela "Clique para jogar".

const INSTRUCTIONS := """PROJETO MURALHA
esqueleto técnico · Sprint 0

Clique para jogar

WASD andar · Shift correr · Espaço pular
Mouse olhar · Esc soltar o mouse"""

var _player: Player
var _info: Label
var _overlay: Control


func setup(player: Player) -> void:
	_player = player


func _ready() -> void:
	_info = Label.new()
	_info.position = Vector2(12.0, 8.0)
	_info.add_theme_font_size_override("font_size", 15)
	_info.add_theme_color_override("font_outline_color", Color.BLACK)
	_info.add_theme_constant_override("outline_size", 4)
	_info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_info)

	_overlay = _build_overlay()
	add_child(_overlay)


func _process(_delta: float) -> void:
	var speed := _player.get_horizontal_speed() if _player else 0.0
	_info.text = "%s\n%d FPS · %.1f m/s" % [BuildInfo.label(), roundi(Engine.get_frames_per_second()), speed]
	_overlay.visible = Input.mouse_mode != Input.MOUSE_MODE_CAPTURED


func _build_overlay() -> Control:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.0, 0.0, 0.0, 0.55)
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var label := Label.new()
	label.text = INSTRUCTIONS
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.add_child(label)
	return backdrop
