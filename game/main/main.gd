extends Node


var _screen: Node
var _layer: CanvasLayer
var menu_fx: SceneFeedback


func _ready() -> void:
	if OS.has_feature("web"):
		var web_font := load("res://assets/fonts/GotdotSansSC-Regular.ttf") as Font
		ThemeDB.get_default_theme().default_font = web_font
		ThemeDB.fallback_font = web_font
	menu_fx = GameFeel
	menu_fx.bind(self, Sfx, SaveManager.options)
	SaveManager.options.load_all()
	_layer = CanvasLayer.new()
	_layer.layer = 5
	add_child(_layer)
	show_start()


func _set_screen(n: Node, in_layer := true) -> void:
	if _screen != null:
		_screen.queue_free()
	_screen = n
	if in_layer:
		_layer.add_child(n)
	else:
		add_child(n)


func show_start() -> void:
	set_meta(&"menu_session", SaveManager.session)
	menu_fx.music(&"title")
	var t := TitleScreen.new()
	t.start_pressed.connect(show_select)
	_set_screen(t)


func show_select() -> void:
	set_meta(&"menu_session", SaveManager.session)
	menu_fx.music(&"title")
	var s := CharSelect.new(SaveManager)
	s.enter_game.connect( func(c): _enter(c, false))
	s.created.connect( func(c): _enter(c, true))
	_set_screen(s)


func _enter(c: Dictionary, first_time: bool) -> void:
	SaveManager.select(c)
	var w := World.new(SaveManager.session, menu_fx.audio)
	w.to_char_select.connect(func():
		if _screen == w:
			SaveManager.deselect()
			show_select.call_deferred())
	w.quit_game.connect(_quit)
	_set_screen(w, false)
	w.go_to(RegionDefs.load_town(c))
	if first_time or not c.get("intro_done", true):
		w.start_intro()


func _quit() -> void:
	SaveManager.deselect()
	get_tree().quit()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo() or not _screen is World:
		return
	var world := _screen as World
	if world._popup != null or get_tree().paused:
		return
	match event.keycode:
		KEY_ESCAPE:
			world.open_pause()
		KEY_B:
			world.open_inventory()
		KEY_N:
			world.open_skills()
		_:
			return
	get_viewport().set_input_as_handled()
