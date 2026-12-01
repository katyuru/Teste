class_name Hud
extends CanvasLayer
## Interface mínima: versão, FPS e velocidade no canto, e a tela de pausa ("Clique para jogar"),
## que também tem a escolha da qualidade gráfica e o diagnóstico de desempenho.

const CONTROLS_TEXT := "WASD andar · Shift correr · Espaço pular\nMouse olhar · Esc soltar o mouse"
const SOFTWARE_WARNING := "Atenção: o navegador está desenhando o jogo sem usar a placa de vídeo, por isso ele fica lento. Ative a aceleração de hardware nas configurações do navegador e abra o jogo de novo."
## Botões de qualidade: [texto, automático?, nível]
const QUALITY_OPTIONS: Array = [
	["Automática", true, 1],
	["Baixa", false, 0],
	["Média", false, 1],
	["Alta", false, 2],
]

var _player: Player
var _info: Label
var _overlay: Control
var _diagnostics: Label
var _warning: Label
var _quality_buttons: Array[Button] = []


func setup(player: Player) -> void:
	_player = player


func _ready() -> void:
	_info = _make_label(15, 4)
	_info.position = Vector2(12.0, 8.0)
	add_child(_info)

	_overlay = _build_overlay()
	add_child(_overlay)

	Graphics.changed.connect(_refresh_quality)
	_refresh_quality()


func _process(_delta: float) -> void:
	var speed := _player.get_horizontal_speed() if _player else 0.0
	var size_3d := Graphics.render_size()
	_info.text = "%s\n%d FPS · %.1f m/s\nQualidade %s · 3D %d×%d" % [
		BuildInfo.label(), roundi(Engine.get_frames_per_second()), speed,
		Graphics.describe(), size_3d.x, size_3d.y,
	]
	_overlay.visible = Input.mouse_mode != Input.MOUSE_MODE_CAPTURED


func _build_overlay() -> Control:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.0, 0.0, 0.0, 0.6)
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.add_child(center)

	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 10)
	center.add_child(column)

	column.add_child(_make_label(30, 6, "PROJETO MURALHA", true))
	column.add_child(_make_label(16, 4, "esqueleto técnico · Sprint 0", true))
	column.add_child(_make_label(24, 6, "Clique para jogar", true))
	column.add_child(_make_label(17, 4, CONTROLS_TEXT, true))

	var quality_row := HBoxContainer.new()
	quality_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quality_row.alignment = BoxContainer.ALIGNMENT_CENTER
	quality_row.add_theme_constant_override("separation", 6)
	quality_row.add_child(_make_label(16, 4, "Qualidade gráfica:"))
	var group := ButtonGroup.new()
	for option: Array in QUALITY_OPTIONS:
		var is_auto: bool = option[1]
		var level_index: int = option[2]
		var button := Button.new()
		button.text = option[0]
		button.toggle_mode = true
		button.button_group = group
		# Sem foco: assim o Espaço (pular) nunca aperta o botão por engano.
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 15)
		button.set_meta("auto", is_auto)
		button.set_meta("level", level_index)
		button.pressed.connect(func() -> void: Graphics.choose(is_auto, level_index as GraphicsSettings.Level))
		quality_row.add_child(button)
		_quality_buttons.append(button)
	column.add_child(quality_row)

	_diagnostics = _make_label(14, 4, "", true)
	_diagnostics.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_diagnostics.custom_minimum_size = Vector2(640.0, 0.0)
	column.add_child(_diagnostics)

	_warning = _make_label(15, 4, SOFTWARE_WARNING, true)
	_warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_warning.custom_minimum_size = Vector2(640.0, 0.0)
	_warning.add_theme_color_override("font_color", Color(1.0, 0.8, 0.4))
	column.add_child(_warning)
	return backdrop


func _refresh_quality() -> void:
	for button in _quality_buttons:
		var is_auto: bool = button.get_meta("auto")
		var level_index: int = button.get_meta("level")
		var active := Graphics.auto if is_auto else (not Graphics.auto and Graphics.level == level_index)
		button.set_pressed_no_signal(active)
	var size_3d := Graphics.render_size()
	var gpu := Graphics.gpu_name if not Graphics.gpu_name.is_empty() else "não identificada"
	_diagnostics.text = "Placa de vídeo: %s\nResolução 3D: %d×%d (%d%% da tela)" % [
		gpu, size_3d.x, size_3d.y, roundi(Graphics.render_scale * 100.0),
	]
	_warning.visible = Graphics.software_rendering


func _make_label(font_size: int, outline: int, text: String = "", centered: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", outline)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if centered:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label
