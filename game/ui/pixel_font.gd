class_name PixelFont


const GLYPHS := {
	"0": ["111", "101", "101", "101", "111"],
	"1": ["010", "110", "010", "010", "111"],
	"2": ["111", "001", "111", "100", "111"],
	"3": ["111", "001", "111", "001", "111"],
	"4": ["101", "101", "111", "001", "001"],
	"5": ["111", "100", "111", "001", "111"],
	"6": ["111", "100", "111", "101", "111"],
	"7": ["111", "001", "001", "010", "010"],
	"8": ["111", "101", "111", "101", "111"],
	"9": ["111", "101", "111", "001", "111"],
	"D": ["110", "101", "101", "101", "110"],
	"P": ["111", "101", "111", "100", "100"],
	"S": ["011", "100", "010", "001", "110"],
	"B": ["110", "101", "110", "101", "110"],
	"L": ["100", "100", "100", "100", "111"],
	"O": ["111", "101", "101", "101", "111"],
	"C": ["111", "100", "100", "100", "111"],
	"K": ["101", "101", "110", "101", "101"],
	"+": ["000", "010", "111", "010", "000"],
	"-": ["000", "000", "111", "000", "000"],
	"!": ["010", "010", "010", "000", "010"],
	" ": ["000", "000", "000", "000", "000"],
}

const OUTLINE_DIRS := [
	Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1),
	Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1),
]


static func text_width(text: String, scale: int) -> int:
	return (text.length() * 4 - 1) * scale


static func draw(ci: CanvasItem, text: String, pos: Vector2, scale: int, color: Color, outline := Color(0.05, 0.03, 0.03, 0.9)) -> void:
	if outline.a > 0.0:
		for o: Vector2 in OUTLINE_DIRS:
			_draw_raw(ci, text, pos + o, scale, outline)
	_draw_raw(ci, text, pos, scale, color)


static func _draw_raw(ci: CanvasItem, text: String, pos: Vector2, scale: int, color: Color) -> void:
	var x := pos.x
	for ch in text:
		var g: Array = GLYPHS.get(ch, GLYPHS[" "])
		for row in 5:
			var line: String = g[row]
			for col in 3:
				if line[col] == "1":
					ci.draw_rect(Rect2(x + col * scale, pos.y + row * scale, scale, scale), color)
		x += 4 * scale
