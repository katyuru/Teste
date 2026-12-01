class_name Hud
extends CanvasLayer
## Interface: informações no canto, mira, medidor de gás e a tela de pausa
## (qualidade gráfica, diagnóstico e painel de ajustes do voo).

const CONTROLS_TEXT := "WASD andar · Shift correr · Espaço pular\nQ e E: ganchos (segure) · Espaço no ar: gás · Shift com gancho: recolher o cabo\nMouse: olhar e mirar · Esc: pausa"
const SOFTWARE_WARNING := "Atenção: o navegador está desenhando o jogo sem usar a placa de vídeo, por isso ele fica lento. Ative a aceleração de hardware nas configurações do navegador e abra o jogo de novo."
## Botões de qualidade: [texto, automático?, nível]
const QUALITY_OPTIONS: Array = [
	["Automática", true, 1],
	["Baixa", false, 0],
	["Média", false, 1],
	["Alta", false, 2],
]
const INFO_INTERVAL := 0.25
const SLIDER_WIDTH := 220.0
const GAS_COLOR := Color(0.35, 0.8, 0.9)
const GAS_LOW_COLOR := Color(1.0, 0.55, 0.2)

var _player: Player
var _info: Label
var _crosshair: Label
var _gas_bar: ProgressBar
var _gas_fill: StyleBoxFlat
var _overlay: Control
var _diagnostics: Label
var _warning: Label
var _copy_status: Label
var _quality_buttons: Array[Button] = []
var _tuning_rows: Dictionary = {}
var _info_timer := 0.0


func setup(player: Player) -> void:
	_player = player


func _ready() -> void:
	_info = _make_label(15, 4)
	_info.position = Vector2(12.0, 8.0)
	add_child(_info)

	_crosshair = _make_label(28, 4, "+", true)
	add_child(_crosshair)
	_crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)

	var gas_box := VBoxContainer.new()
	gas_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gas_box.add_child(_make_label(15, 4, "Gás"))
	_gas_bar = ProgressBar.new()
	_gas_bar.custom_minimum_size = Vector2(240.0, 16.0)
	_gas_bar.show_percentage = false
	_gas_bar.max_value = 1.0
	_gas_bar.step = 0.001
	_gas_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bar_background := StyleBoxFlat.new()
	bar_background.bg_color = Color(0.0, 0.0, 0.0, 0.45)
	bar_background.set_corner_radius_all(4)
	_gas_fill = StyleBoxFlat.new()
	_gas_fill.bg_color = GAS_COLOR
	_gas_fill.set_corner_radius_all(4)
	_gas_bar.add_theme_stylebox_override("background", bar_background)
	_gas_bar.add_theme_stylebox_override("fill", _gas_fill)
	gas_box.add_child(_gas_bar)
	add_child(gas_box)
	gas_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	gas_box.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 16)

	_overlay = _build_overlay()
	add_child(_overlay)

	Graphics.changed.connect(_refresh_quality)
	Tuning.changed.connect(_refresh_tuning)
	_refresh_quality()
	_refresh_tuning()


func _process(delta: float) -> void:
	_overlay.visible = Input.mouse_mode != Input.MOUSE_MODE_CAPTURED
	if _player:
		var gas_ratio := _player.gas_ratio()
		_gas_bar.value = gas_ratio
		_gas_fill.bg_color = GAS_LOW_COLOR if gas_ratio < 0.25 else GAS_COLOR
		_crosshair.modulate = Color(0.45, 1.0, 0.55) if _player.aim_valid else Color(1.0, 1.0, 1.0, 0.55)
	# O texto do canto é atualizado 4 vezes por segundo: mais que isso só gasta processamento.
	_info_timer -= delta
	if _info_timer > 0.0:
		return
	_info_timer = INFO_INTERVAL
	var fps := Engine.get_frames_per_second()
	var speed := _player.get_speed() if _player else 0.0
	var size_3d := Graphics.render_size()
	_info.text = "%s\n%d FPS (%.1f ms) · %.1f m/s\nQualidade %s · 3D %d×%d" % [
		BuildInfo.label(), roundi(fps), 1000.0 / maxf(fps, 1.0), speed,
		Graphics.describe(), size_3d.x, size_3d.y,
	]


func _build_overlay() -> Control:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.0, 0.0, 0.0, 0.6)
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.add_child(center)

	var columns := HBoxContainer.new()
	columns.mouse_filter = Control.MOUSE_FILTER_IGNORE
	columns.add_theme_constant_override("separation", 32)
	center.add_child(columns)
	columns.add_child(_build_main_column())
	columns.add_child(_build_tuning_panel())
	return backdrop


func _build_main_column() -> Control:
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 10)

	column.add_child(_make_label(30, 6, "PROJETO MURALHA", true))
	column.add_child(_make_label(16, 4, "protótipo · Sprint 1 · primeiro voo", true))
	column.add_child(_make_label(24, 6, "Clique para jogar", true))
	column.add_child(_make_label(16, 4, CONTROLS_TEXT, true))

	var quality_row := HBoxContainer.new()
	quality_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quality_row.alignment = BoxContainer.ALIGNMENT_CENTER
	quality_row.add_theme_constant_override("separation", 6)
	quality_row.add_child(_make_label(16, 4, "Qualidade gráfica:"))
	var group := ButtonGroup.new()
	for option: Array in QUALITY_OPTIONS:
		var is_auto: bool = option[1]
		var level_index: int = option[2]
		var button := _make_button(str(option[0]))
		button.toggle_mode = true
		button.button_group = group
		button.set_meta("auto", is_auto)
		button.set_meta("level", level_index)
		button.pressed.connect(func() -> void: Graphics.choose(is_auto, level_index as GraphicsSettings.Level))
		quality_row.add_child(button)
		_quality_buttons.append(button)
	column.add_child(quality_row)

	_diagnostics = _make_label(14, 4, "", true)
	_diagnostics.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_diagnostics.custom_minimum_size = Vector2(520.0, 0.0)
	column.add_child(_diagnostics)

	_warning = _make_label(15, 4, SOFTWARE_WARNING, true)
	_warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_warning.custom_minimum_size = Vector2(520.0, 0.0)
	_warning.add_theme_color_override("font_color", Color(1.0, 0.8, 0.4))
	column.add_child(_warning)
	return column


## Painel de ajustes do voo: um controle deslizante para cada parâmetro do Tuning.
func _build_tuning_panel() -> Control:
	var panel := PanelContainer.new()
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(_make_label(18, 4, "Painel de ajustes do voo"))
	box.add_child(_make_label(13, 3, "Mude os números, volte ao jogo e sinta a diferença."))

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 8)
	box.add_child(grid)
	for param: String in TuningSettings.PARAMS:
		var spec: Array = TuningSettings.PARAMS[param]
		var value_label := _make_label(13, 3)
		value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var head := HBoxContainer.new()
		head.add_child(_make_label(13, 3, str(spec[0])))
		head.add_child(value_label)
		var slider := HSlider.new()
		slider.min_value = float(spec[2])
		slider.max_value = float(spec[3])
		slider.step = float(spec[4])
		slider.value = Tuning.value(param)
		slider.custom_minimum_size = Vector2(SLIDER_WIDTH, 18.0)
		slider.focus_mode = Control.FOCUS_NONE
		slider.value_changed.connect(func(new_value: float) -> void: Tuning.set_value(param, new_value))
		var cell := VBoxContainer.new()
		cell.add_child(head)
		cell.add_child(slider)
		grid.add_child(cell)
		_tuning_rows[param] = [slider, value_label]

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	var reset := _make_button("Restaurar padrão")
	reset.pressed.connect(Tuning.reset_defaults)
	var copy := _make_button("Copiar valores")
	copy.pressed.connect(_copy_tuning)
	buttons.add_child(reset)
	buttons.add_child(copy)
	box.add_child(buttons)
	_copy_status = _make_label(13, 3)
	box.add_child(_copy_status)
	return panel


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


func _refresh_tuning() -> void:
	for param: String in _tuning_rows:
		var row: Array = _tuning_rows[param]
		var slider: HSlider = row[0]
		var value_label: Label = row[1]
		if not is_equal_approx(slider.value, Tuning.value(param)):
			slider.set_value_no_signal(Tuning.value(param))
		value_label.text = Tuning.format_value(param)


func _copy_tuning() -> void:
	DisplayServer.clipboard_set(Tuning.export_text())
	_copy_status.text = "Valores copiados. Cole no chat ou no feedback do painel."


func _make_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	# Sem foco: assim o Espaço (pular e gás) nunca aperta um botão por engano.
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 15)
	return button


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
