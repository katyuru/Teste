class_name TuningSettings
extends Node
## Parâmetros de "sensação" do voo (autoload "Tuning").
## O dono ajusta pelo painel de ajustes na tela de pausa; os valores ficam salvos no navegador.

signal changed

const SETTINGS_PATH := "user://ajustes.cfg"
const SAVE_DELAY := 0.6
## Cada parâmetro: [rótulo, padrão, mínimo, máximo, passo, unidade]
const PARAMS: Dictionary = {
	"hook_range": ["Alcance do gancho", 60.0, 20.0, 120.0, 1.0, "m"],
	"reel_speed": ["Velocidade para recolher o cabo", 16.0, 4.0, 40.0, 0.5, "m/s"],
	"reel_pull": ["Puxão ao recolher", 24.0, 0.0, 80.0, 1.0, "m/s²"],
	"gas_boost": ["Força do gás", 20.0, 0.0, 60.0, 1.0, "m/s²"],
	"gas_capacity": ["Capacidade do gás", 100.0, 20.0, 300.0, 5.0, ""],
	"gas_use": ["Consumo do gás", 22.0, 0.0, 80.0, 1.0, "/s"],
	"gas_refill": ["Recarga do gás no chão", 30.0, 0.0, 100.0, 1.0, "/s"],
	"gravity_scale": ["Gravidade", 1.0, 0.3, 2.5, 0.05, "×"],
	"air_control": ["Controle no ar", 8.0, 0.0, 30.0, 0.5, "m/s²"],
	"max_speed": ["Velocidade máxima", 50.0, 15.0, 100.0, 1.0, "m/s"],
	"air_drag": ["Resistência do ar", 0.02, 0.0, 0.3, 0.005, ""],
}

var _values: Dictionary = {}
var _save_timer := -1.0


func _ready() -> void:
	for param: String in PARAMS:
		_values[param] = float((PARAMS[param] as Array)[1])
	_load()


func _process(delta: float) -> void:
	if _save_timer < 0.0:
		return
	_save_timer -= delta
	if _save_timer < 0.0:
		_save()


func value(param: String) -> float:
	return float(_values.get(param, 0.0))


func set_value(param: String, new_value: float) -> void:
	if not PARAMS.has(param):
		return
	var spec: Array = PARAMS[param]
	_values[param] = clampf(new_value, float(spec[2]), float(spec[3]))
	_save_timer = SAVE_DELAY
	changed.emit()


func reset_defaults() -> void:
	for param: String in PARAMS:
		_values[param] = float((PARAMS[param] as Array)[1])
	_save_timer = SAVE_DELAY
	changed.emit()


func format_value(param: String) -> String:
	var spec: Array = PARAMS[param]
	var step := float(spec[4])
	var decimals := 0
	if step < 0.01:
		decimals = 3
	elif step < 0.1:
		decimals = 2
	elif step < 1.0:
		decimals = 1
	return ("%s %s" % [String.num(value(param), decimals), spec[5]]).strip_edges()


## Texto para o dono copiar e mandar no chat quando achar uma combinação boa.
func export_text() -> String:
	var parts := PackedStringArray()
	for param: String in PARAMS:
		parts.append("%s=%s" % [param, String.num(value(param), 3)])
	return "Ajustes do voo (%s): %s" % [BuildInfo.label(), "; ".join(parts)]


func _load() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	for param: String in PARAMS:
		if config.has_section_key("voo", param):
			var spec: Array = PARAMS[param]
			_values[param] = clampf(float(config.get_value("voo", param)), float(spec[2]), float(spec[3]))


func _save() -> void:
	var config := ConfigFile.new()
	for param: String in PARAMS:
		config.set_value("voo", param, _values[param])
	config.save(SETTINGS_PATH)
