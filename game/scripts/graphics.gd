class_name GraphicsSettings
extends Node
## Qualidade gráfica do jogo (autoload "Graphics").
## Níveis: Baixa, Média e Alta. No modo automático, o jogo começa na Média e baixa
## sozinho se o FPS ficar abaixo de AUTO_MIN_FPS. A escolha fica salva no navegador.

signal changed

enum Level { LOW, MEDIUM, HIGH }

const SETTINGS_PATH := "user://configuracoes.cfg"
const LEVEL_NAMES: Array[String] = ["Baixa", "Média", "Alta"]
## Quantos milhões de pixels a cena 3D desenha em cada nível. O resto é ampliado.
## Ex.: numa tela 1920×1080 (2,1 milhões), a Média desenha cerca de 88% da resolução.
const TARGET_MEGAPIXELS: Array[float] = [0.7, 1.6, 3.7]
const SHADOW_DISTANCE: Array[float] = [0.0, 60.0, 120.0]
const SHADOW_ATLAS_SIZE: Array[int] = [1024, 2048, 4096]
const MIN_RENDER_SCALE := 0.35
const AUTO_MIN_FPS := 45.0
const AUTO_SAMPLE_SECONDS := 3.0
const SETTLE_SECONDS := 2.0
## Nomes que indicam desenho sem placa de vídeo (aceleração de hardware desligada).
const SOFTWARE_HINTS: Array[String] = ["swiftshader", "llvmpipe", "basic render", "software"]
const GPU_QUERY_JS := "(() => { try { const gl = document.createElement('canvas').getContext('webgl2'); const ext = gl && gl.getExtension('WEBGL_debug_renderer_info'); return ext ? String(gl.getParameter(ext.UNMASKED_RENDERER_WEBGL)) : ''; } catch (e) { return ''; } })()"

var auto := true
var level: Level = Level.MEDIUM
var render_scale := 1.0
var gpu_name := ""
var software_rendering := false

var _sun: DirectionalLight3D
var _environment: Environment
var _auto_shrink := 1.0
var _sample_time := 0.0
var _sample_frames := 0
var _settle := SETTLE_SECONDS


func _ready() -> void:
	_load()
	_detect_gpu()
	get_viewport().size_changed.connect(_apply)
	_apply()


func _process(delta: float) -> void:
	if not auto:
		return
	# Uma pausa longa (aba escondida, carregamento) não conta como lentidão.
	if delta > 0.5:
		_restart_sample()
		return
	if _settle > 0.0:
		_settle -= delta
		return
	_sample_time += delta
	_sample_frames += 1
	if _sample_time < AUTO_SAMPLE_SECONDS:
		return
	var fps := _sample_frames / _sample_time
	_restart_sample()
	if fps >= AUTO_MIN_FPS:
		return
	if level > Level.LOW:
		level = (level - 1) as Level
	elif render_scale > MIN_RENDER_SCALE + 0.01:
		_auto_shrink *= 0.8
	else:
		return
	_apply()
	_save()


## A cena principal entrega o sol (sombras) e o ambiente (céu e luz ambiente).
func register_scene(sun: DirectionalLight3D, environment: Environment) -> void:
	_sun = sun
	_environment = environment
	_apply()


## Escolha feita pelo jogador na tela de pausa.
func choose(new_auto: bool, new_level: Level) -> void:
	auto = new_auto
	level = new_level
	_auto_shrink = 1.0
	_restart_sample()
	_apply()
	_save()


func describe() -> String:
	var level_name: String = LEVEL_NAMES[level]
	return "Automática (%s)" % level_name if auto else level_name


func render_size() -> Vector2i:
	var window_size := get_window().size
	return Vector2i(roundi(window_size.x * render_scale), roundi(window_size.y * render_scale))


func _apply() -> void:
	var window_size := get_window().size
	var pixels := maxf(1.0, float(window_size.x) * float(window_size.y))
	var target: float = TARGET_MEGAPIXELS[level] * 1_000_000.0
	render_scale = clampf(sqrt(target / pixels), MIN_RENDER_SCALE, 1.0)
	if auto:
		render_scale = maxf(MIN_RENDER_SCALE, render_scale * _auto_shrink)
	get_viewport().scaling_3d_scale = render_scale
	if is_instance_valid(_sun):
		_sun.shadow_enabled = level != Level.LOW
		_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		_sun.directional_shadow_max_distance = maxf(SHADOW_DISTANCE[level], 1.0)
	RenderingServer.directional_shadow_atlas_set_size(SHADOW_ATLAS_SIZE[level], true)
	if _environment:
		# Na Baixa, o céu vira uma cor lisa e a luz ambiente é fixa: menos trabalho por pixel.
		var light_mode := level == Level.LOW
		_environment.background_mode = Environment.BG_COLOR if light_mode else Environment.BG_SKY
		_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR if light_mode else Environment.AMBIENT_SOURCE_SKY
	changed.emit()


func _restart_sample() -> void:
	_sample_time = 0.0
	_sample_frames = 0
	_settle = SETTLE_SECONDS


func _detect_gpu() -> void:
	gpu_name = RenderingServer.get_video_adapter_name()
	if OS.has_feature("web"):
		var unmasked: Variant = JavaScriptBridge.eval(GPU_QUERY_JS, true)
		if unmasked is String and not (unmasked as String).is_empty():
			gpu_name = unmasked
	var lower := gpu_name.to_lower()
	software_rendering = SOFTWARE_HINTS.any(func(hint: String) -> bool: return lower.contains(hint))


func _load() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	auto = bool(config.get_value("graficos", "automatico", true))
	level = clampi(int(config.get_value("graficos", "nivel", Level.MEDIUM)), Level.LOW, Level.HIGH) as Level


func _save() -> void:
	var config := ConfigFile.new()
	config.set_value("graficos", "automatico", auto)
	config.set_value("graficos", "nivel", level)
	config.save(SETTINGS_PATH)
