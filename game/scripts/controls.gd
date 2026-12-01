extends Node
## Registra os controles do jogo em código (autoload "Controls").
## Usa teclas físicas (a posição da tecla), então funciona igual em teclados ABNT2 e US.

const KEY_BINDINGS: Dictionary = {
	"move_forward": [KEY_W, KEY_UP],
	"move_back": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"jump": [KEY_SPACE],
	"gas": [KEY_SPACE],
	"sprint": [KEY_SHIFT],
	"reel": [KEY_SHIFT],
	"hook_left": [KEY_Q],
	"hook_right": [KEY_E],
	"release_mouse": [KEY_ESCAPE],
}


func _enter_tree() -> void:
	for action: String in KEY_BINDINGS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		var keys: Array = KEY_BINDINGS[action]
		for keycode: int in keys:
			var event := InputEventKey.new()
			event.physical_keycode = keycode as Key
			InputMap.action_add_event(action, event)
