class_name FxGlow
extends Fx


var radius := 16.0
var grow := 1.3
var squash := 1.0
var color := Color(1.0, 0.85, 0.5)

const SIZE := 1.15
const PEAK := 0.55


func _init() -> void:
	frames = 4
	fps = 15.0


var _light: LightSource


func _ready() -> void:
	super._ready()
	material = SoftGlow.material_shared()


func _draw() -> void:
	var p := progress()
	var r := radius * lerpf(1.0, grow, p)
	var fade := 1.0 - p * 0.75

	if _light == null:
		_light = LightSource.attach(self, color, r * 2.5, 0.0)
	_light.radius = r * 2.5
	_light.energy = 0.7 * fade
	SoftGlow.paint(self, Vector2.ZERO, roundf(r * SIZE), squash, color, PEAK * fade)
