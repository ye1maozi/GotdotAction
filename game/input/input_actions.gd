class_name InputActions


const MAP := {
	&"move_left": [KEY_A, KEY_LEFT],
	&"move_right": [KEY_D, KEY_RIGHT],
	&"move_up": [KEY_W, KEY_UP],
	&"move_down": [KEY_S, KEY_DOWN],
	&"attack": [KEY_J],
	&"skill_1": [KEY_K],
	&"skill_2": [KEY_L],
	&"skill_3": [KEY_U],
	&"skill_4": [KEY_I],
	&"skill_5": [KEY_O],
	&"potion": [KEY_SPACE],
}


static func ensure_defaults() -> void:
	preload("res://framework/input/key_bindings.gd").ensure_defaults(MAP)
