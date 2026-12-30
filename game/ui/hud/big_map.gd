class_name BigMap
extends Control


signal destination_picked(world_pos: Vector2)
signal place_picked(key: StringName)
signal close_requested

const PLACE_PICK := 14.0
const PLACE_DETAIL_SCALE := 2.8
const OVERVIEW_PLACE_ZOOM := 1.6
const COL_PLACE := Color(1.0, 0.82, 0.35)

const MARGIN := Vector2(24, 40)
const COL_BG := Color(0.045, 0.05, 0.06, 0.97)
const GESTURE_THRESHOLD := 5.0

var minimap: Minimap
var places_source := Callable()

var _toolbar: HBoxContainer
var _origin := Vector2.ZERO
var _scale := 1.0
var _zoom := 1.0
var _pan := Vector2.ZERO
var _press := Vector2.INF
var _pan_start := Vector2.ZERO
var _window := Rect2()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_toolbar = HBoxContainer.new()
	var minus := UiKit.button("−", 11)
	var plus := UiKit.button("+", 11)
	var close := UiKit.button("关闭", 11)
	minus.pressed.connect(func(): _zoom_at(size * 0.5, 1.0 / 1.35))
	plus.pressed.connect(func(): _zoom_at(size * 0.5, 1.35))
	close.pressed.connect(func(): close_requested.emit())
	add_child(_toolbar)
	_toolbar.add_child(minus)
	_toolbar.add_child(plus)
	_toolbar.add_child(close)


func reset_view() -> void:
	_zoom = 1.0
	_pan = Vector2.ZERO
	_press = Vector2.INF
	_update_transform()
	queue_redraw()


func _process(_delta: float) -> void:
	if visible:
		_update_transform()
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), COL_BG)
	_toolbar.position = Vector2(size.x - _toolbar.size.x - 8.0, 8.0)
	if minimap == null or minimap.grid == null:
		return
	var regions := _visible_regions()
	if regions.is_empty():
		return
	var font := ThemeDB.fallback_font
	var current := _region_title(minimap.grid.region)
	var overview := minimap.grid.has_roads()
	var title := RegionDefs.act_name(RegionDefs.act_of(minimap.grid.region)) + "地表 · " + current if overview else current
	draw_string(font, Vector2(12, 22), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.9, 0.85, 0.75))
	var hint := "拖动地图 · 滚轮缩放 · 点击已探索的地点自动步行"
	draw_string(font, Vector2(0, size.y - 12), hint, HORIZONTAL_ALIGNMENT_CENTER, size.x, 10, Color(1, 1, 1, 0.5))
	if overview:
		_draw_legend(font)
	for area: Minimap.Region in regions:
		_draw_region(area, overview, font)
	for area: Minimap.Region in regions:
		for mark in area.markers(area.grid == minimap.grid, overview):
			_mark(mark.at, mark.color, mark.radius)
			var name: String = mark.get("label", "")
			var at := _to_screen(mark.at) + Vector2(6, 1)
			if name != "" and _window.has_point(at):
				draw_string_outline(font, at, name, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, 3, Color.BLACK)
				draw_string(font, at, name, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, mark.color)
	for a in minimap.mob_dots:
		if is_instance_valid(a) and not a.dead and (not overview or _is_explored(a.global_position)):
			_mark(a.global_position, Minimap.COL_MOB, 2.5)
	if minimap.auto_target != Vector2.INF and (not overview or _is_explored(minimap.auto_target)):
		var p := _to_screen(minimap.auto_target)
		if _window.has_point(p):
			draw_arc(p, 5.0, 0.0, TAU, 16, Color(1, 1, 1, 0.8), 1.0)
	_draw_places(font)
	if is_instance_valid(minimap.player):
		_mark(minimap.player.global_position, Minimap.COL_PLAYER, 3.0)


func _visible_regions() -> Array:
	return minimap.regions().filter(func(area: Minimap.Region) -> bool: return area.entered)


func _is_explored(at: Vector2) -> bool:
	var area := minimap.region_at(at)
	return area != null and area.entered and area.is_seen(MapGrid.cell_of(at - area.origin))


func _update_transform() -> void:
	var regions := _visible_regions()
	var available := size - MARGIN * 2.0
	if regions.is_empty() or available.x <= 0.0 or available.y <= 0.0:
		_window = Rect2()
		return
	_window = Rect2(MARGIN, available)
	var bounds: Rect2 = regions[0].bounds()
	for area: Minimap.Region in regions:
		bounds = bounds.merge(area.bounds())
	_scale = minf(available.x / bounds.size.x, available.y / bounds.size.y) * MapGrid.TILE * _zoom
	var map_size := bounds.size / MapGrid.TILE * _scale
	var pan_limit := ((map_size - _window.size) * 0.5).max(Vector2.ZERO)
	_pan = _pan.clamp(-pan_limit, pan_limit)
	_origin = size * 0.5 + _pan - bounds.get_center() / MapGrid.TILE * _scale


func _draw_region(area: Minimap.Region, overview: bool, font: Font) -> void:
	var rect := Rect2(_to_screen(area.origin), Vector2(area.grid.size) * _scale)
	var visible_area := rect.intersection(_window)
	if not visible_area.has_area():
		return
	var source := Rect2((visible_area.position - rect.position) / _scale, visible_area.size / _scale)
	draw_texture_rect_region(area.texture, visible_area, source)
	if not overview:
		return
	var col := Color(0.89, 0.82, 0.62) if area.grid == minimap.grid else Color(0.69, 0.70, 0.68, 0.73)
	var label := _region_title(area.grid.region)
	var width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	var at := Vector2(rect.get_center().x - width * 0.5, rect.get_center().y + 4.0)
	if _window.has_point(at) and _window.has_point(at + Vector2(width, 1)):
		draw_string_outline(font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 3, Color.BLACK)
		draw_string(font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, col)


func _region_title(id: StringName) -> String:
	return String(RegionDefs.get_def(id).get("title", id))


func _draw_legend(font: Font) -> void:
	var x := size.x * 0.5 - 79.0
	var y := size.y - 29.0
	for item in [[Minimap.COL_EXIT, "道路"], [Minimap.COL_LOCKED, "锁定"], [Minimap.COL_WAYPOINT, "传送点"]]:
		draw_rect(Rect2(x, y - 7.0, 5.0, 5.0), item[0])
		draw_string(font, Vector2(x + 10.0, y), item[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.85, 0.82, 0.75))
		x += 50.0


func _draw_places(font: Font) -> void:
	var labels: Array[Rect2] = []
	for pl in _places():
		var p := _to_screen(pl.pos)
		if not _window.has_point(p):
			continue
		draw_circle(p, 3.0, COL_PLACE, true, -1.0, true)
		var name := String(pl.name)
		var w := font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		var label := Rect2(p + Vector2(-w * 0.5 - 2.0, -19), Vector2(w + 4, 14))
		if not _window.encloses(label) or labels.any(func(other): return other.intersects(label)):
			continue
		labels.append(label)
		var at := p + Vector2(-w * 0.5, -8)
		draw_string_outline(font, at, name, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 3, Color.BLACK)
		draw_string(font, at, name, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, COL_PLACE)


func _places() -> Array:
	if not places_source.is_valid() or _scale < PLACE_DETAIL_SCALE:
		return []
	if not minimap.grid.has_roads():
		return places_source.call()
	if _zoom < OVERVIEW_PLACE_ZOOM:
		return []
	var places: Array = places_source.call()
	return places.filter(func(place: Dictionary) -> bool: return _is_explored(place.pos))


func _to_screen(world: Vector2) -> Vector2:
	return _origin + world / MapGrid.TILE * _scale


func _mark(world: Vector2, c: Color, r: float) -> void:
	var p := _to_screen(world)
	if not _window.has_point(p):
		return
	draw_rect(Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), c)
	draw_rect(Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), Color(0, 0, 0, 0.7), false, 1.0)


func _gui_input(event: InputEvent) -> void:
	if minimap == null or minimap.grid == null:
		return
	if event is InputEventMouseMotion and _press != Vector2.INF:
		if _zoom > 1.0:
			_pan = _pan_start + event.position - _press
			_update_transform()
			queue_redraw()
		accept_event()
	elif event is InputEventMouseButton:
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			_zoom_at(event.position, 1.2 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.2)
			accept_event()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_press = event.position
				_pan_start = _pan
			elif _press != Vector2.INF:
				if _press.distance_to(event.position) < GESTURE_THRESHOLD:
					_pick(event.position)
				_press = Vector2.INF
			accept_event()


func _zoom_at(at: Vector2, factor: float) -> void:
	var zoom := clampf(_zoom * factor, 1.0, 4.0)
	var from_center := at - size * 0.5
	_pan = from_center - (from_center - _pan) * zoom / _zoom
	_zoom = zoom
	_update_transform()
	queue_redraw()


func _pick(at: Vector2) -> void:
	if not _window.has_point(at):
		return
	var place := &""
	var nearest := PLACE_PICK
	for pl in _places():
		var d := at.distance_to(_to_screen(pl.pos))
		if d < nearest:
			nearest = d
			place = pl.key
	if place != &"":
		place_picked.emit(place)
		return
	var world := (at - _origin) / _scale * MapGrid.TILE
	var area := minimap.region_at(world)
	if area == null or not area.entered or not area.mounted:
		return
	var c := MapGrid.cell_of(world - area.origin)
	if area.is_seen(c) and area.grid.walkable(c):
		destination_picked.emit(MapGrid.center(c) + area.origin)
