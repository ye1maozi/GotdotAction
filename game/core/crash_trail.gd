class_name CrashTrail
extends RefCounted


const TRAIL := "user://trail.txt"
const LAST := "user://last_crash.txt"
const BUILD := "11-17a"
const KEEP := 40
const EVERY := 3.0
const MAX_ERRORS := 30

static var _lines := PackedStringArray()
static var _head := ""
static var _run := true
static var _t := 0.0
static var _started := false
static var _seen := {}
static var _pending := PackedStringArray()
static var _mutex := Mutex.new()
static var _writing := false
static var _logger: Catcher
static var _last_key := ""
static var _last_time := ""
static var _same := 1
static var where := Callable()
static var _debug: Variant = null
static var _java_tried := false


static func start() -> void:
	if _started:
		return
	_started = true
	if FileAccess.file_exists(TRAIL):
		var f := FileAccess.open(TRAIL, FileAccess.READ)
		if f != null:
			var text := f.get_as_text()
			f.close()
			if text.begins_with("RUN"):
				var w := FileAccess.open(LAST, FileAccess.WRITE)
				if w != null:
					var why: Variant = _exit_reason()
					w.store_string(text.substr(text.find("\n") + 1) + (why if why is String else ""))
					w.close()
	var mem: Dictionary = OS.get_memory_info()
	var total := int(mem.get("physical", -1))
	if total <= 0:
		total = _proc_kb("/proc/meminfo", "MemTotal:")
	var scr := DisplayServer.screen_get_size()
	_head = "暗黑之神 %s | %s %s | %s | %s %s | 内存 %s | 屏幕 %dx%d | 开游戏 %s" % [
		BUILD, OS.get_name(), OS.get_version(), OS.get_model_name(),
		RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name(),
		_mb(total), scr.x, scr.y, Time.get_datetime_string_from_system()]
	_logger = Catcher.new()
	OS.add_logger(_logger)
	note("开游戏")


static func stop() -> void:
	if not _started:
		return
	running(false)
	if _logger != null:
		OS.remove_logger(_logger)
		_logger = null
	where = Callable()
	_started = false


static func last() -> String:
	if not FileAccess.file_exists(LAST):
		return ""
	var f := FileAccess.open(LAST, FileAccess.READ)
	if f == null:
		return ""
	var s := f.get_as_text()
	f.close()
	return s


static func forget_last() -> void:
	if FileAccess.file_exists(LAST):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(LAST))


static func running(on: bool) -> void:
	if not _started or _run == on:
		return
	_run = on
	note("回到游戏" if on else "切后台 / 退出")


static func note(what: String) -> void:
	if not _started:
		return
	_add("%s %s" % [Time.get_time_string_from_system(), what])
	_write()


static func tick(delta: float) -> void:
	if not _started:
		return
	_t -= delta
	if not _pending.is_empty():
		_write()
	if _t > 0.0:
		return
	_t = EVERY
	var key := "%s | 节点 %d" % [(String(where.call()) if where.is_valid() else "菜单"), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))]
	var used := OS.get_static_memory_usage()
	if used <= 0:
		used = _native_heap()
	if used <= 0:
		used = _proc_kb("/proc/self/status", "VmRSS:")
	var avail := int(OS.get_memory_info().get("available", -1))
	if avail <= 0:
		avail = _proc_kb("/proc/meminfo", "MemAvailable:")
	var line := "%s %s | 游戏占 %s 手机剩 %s | 帧 %d" % [Time.get_time_string_from_system(), key, _mb(used), _mb(avail), Engine.get_frames_per_second()]
	if key == _last_key and not _lines.is_empty() and _lines[_lines.size() - 1].begins_with(_last_time):
		_same += 1
		_lines[_lines.size() - 1] = line + " ×%d" % _same
		_last_time = line.substr(0, 8)
	else:
		_same = 1
		_last_key = key
		_last_time = line.substr(0, 8)
		_add(line)
	_write()


static func _proc_kb(path: String, key: String) -> int:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return -1
	var n := 0
	while not f.eof_reached() and n < 80:
		var l := f.get_line()
		n += 1
		if l.begins_with(key):
			f.close()
			return int(l.substr(key.length()).strip_edges().get_slice(" ", 0)) * 1024
	f.close()
	return -1


static func _native_heap() -> int:
	if not _java_tried:
		_java_tried = true
		if OS.get_name() == "Android":
			_debug = JavaClassWrapper.wrap("android.os.Debug")
	if _debug == null:
		return -1
	var v: Variant = _debug.getNativeHeapAllocatedSize()
	if v is int or v is float:
		return int(v)
	_debug = null
	return -1


static func _exit_reason() -> String:
	if OS.get_name() != "Android" or not Engine.has_singleton("AndroidRuntime"):
		return ""
	var ver: Variant = JavaClassWrapper.wrap("android.os.Build$VERSION")
	if ver == null:
		return ""
	var sdk: Variant = ver.SDK_INT
	if not (sdk is int) or sdk < 30:
		return ""
	var ctx: Variant = Engine.get_singleton("AndroidRuntime").getApplicationContext()
	if ctx == null:
		return ""
	var am: Variant = ctx.getSystemService("activity")
	var pkg: Variant = ctx.getPackageName()
	if am == null or not (pkg is String):
		return ""
	var list: Variant = am.getHistoricalProcessExitReasons(pkg, 0, 3)
	var items: Array = []
	if list is Array:
		items = list
	elif list != null:
		var arr: Variant = list.toArray()
		if arr is Array:
			items = arr
	var out := ""
	var tomb_done := false
	for e in items:
		if e is Object and e != null:
			var s: Variant = e.toString()
			if s is String:
				out += "系统记的：%s\n" % (s as String).left(400)

				if not tomb_done and sdk >= 31 and ("process=%s " % pkg) in s and "reason=5 " in s:
					tomb_done = true
					var t: Variant = _tombstone(e, sdk)
					if t is String:
						out += t
	return ("\n" + out) if out != "" else ""


static func _tombstone(e: Variant, sdk: int) -> String:
	var ins: Variant = e.getTraceInputStream()
	if ins == null:
		return "墓碑：系统没留\n"
	var bytes: Variant = ins.readAllBytes() if sdk >= 33 else _copy_stream(ins)
	ins.close()
	if not (bytes is PackedByteArray) or (bytes as PackedByteArray).is_empty():
		return "墓碑：读不出来\n"
	return tomb_text(bytes)


static func _copy_stream(ins: Variant) -> PackedByteArray:
	var path := OS.get_user_data_dir().path_join("tombstone.pb")
	var out: Variant = JavaClassWrapper.wrap("java.io.FileOutputStream").FileOutputStream(path)
	if out == null:
		return PackedByteArray()
	JavaClassWrapper.wrap("android.os.FileUtils").copy(ins, out)
	out.close()
	var b := FileAccess.get_file_as_bytes(path)
	DirAccess.remove_absolute(path)
	return b


const TOMB_FRAMES := 14
const TOMB_LOGS := 10


static func tomb_text(b: PackedByteArray) -> String:
	var tid := -1
	var sig := ""
	var abort := ""
	var causes: Array = []
	var threads := {}
	var logs: Array = []
	for f in _pb_fields(b, 0, b.size()):
		var v: Variant = f[1]
		match int(f[0]):
			6:
				if v is int:
					tid = v
			10:
				if v is Array:
					sig = _tomb_signal(b, v)
			14:
				if v is Array:
					abort = _pb_str(b, v)
			15:
				if v is Array:
					for c in _pb_fields(b, v[0], v[1]):
						if int(c[0]) == 1 and c[1] is Array:
							causes.append(_pb_str(b, c[1]))
			16:
				if v is Array:
					var key := -1
					var val: Variant = null
					for c in _pb_fields(b, v[0], v[1]):
						if int(c[0]) == 1 and c[1] is int:
							key = c[1]
						elif int(c[0]) == 2 and c[1] is Array:
							val = c[1]
					if val != null:
						threads[key] = val
			18:
				if v is Array:
					logs.append_array(_tomb_logs(b, v))
	var out := "墓碑：%s\n" % sig
	if abort != "":
		out += "  abort：%s\n" % abort.left(200)
	for c in causes:
		out += "  原因：%s\n" % String(c).left(200)
	if threads.has(tid):
		out += _tomb_thread(b, threads[tid])
	elif not threads.is_empty():
		out += _tomb_thread(b, threads.values()[0])
	if not logs.is_empty():
		out += "  日志：\n"
		for l in logs.slice(maxi(logs.size() - TOMB_LOGS, 0)):
			out += "    %s\n" % l
	return out


static func _tomb_signal(b: PackedByteArray, r: Array) -> String:
	var name := ""
	var code := ""
	var addr := ""
	for f in _pb_fields(b, r[0], r[1]):
		match int(f[0]):
			2:
				if f[1] is Array:
					name = _pb_str(b, f[1])
			4:
				if f[1] is Array:
					code = _pb_str(b, f[1])
			9:
				if f[1] is int:
					addr = _hex(f[1])
	return "%s %s%s" % [name, code, " 地址 " + addr if addr != "" else ""]


static func _tomb_thread(b: PackedByteArray, r: Array) -> String:
	var name := ""
	var frames: Array = []
	for f in _pb_fields(b, r[0], r[1]):
		if int(f[0]) == 2 and f[1] is Array:
			name = _pb_str(b, f[1])
		elif int(f[0]) == 4 and f[1] is Array and frames.size() < TOMB_FRAMES:
			var pc := 0
			var fn := ""
			var off := 0
			var file := ""
			for g in _pb_fields(b, f[1][0], f[1][1]):
				match int(g[0]):
					1:
						if g[1] is int:
							pc = g[1]
					4:
						if g[1] is Array:
							fn = _pb_str(b, g[1])
					5:
						if g[1] is int:
							off = g[1]
					6:
						if g[1] is Array:
							file = _pb_str(b, g[1])
			frames.append("    #%02d %s %s%s pc %s" % [frames.size(), file.get_file(), fn.left(70), "+%d" % off if fn != "" else "", _hex(pc)])
	return "  崩的线程：%s\n%s\n" % [name, "\n".join(frames)]


static func _tomb_logs(b: PackedByteArray, r: Array) -> Array:
	var out: Array = []
	for f in _pb_fields(b, r[0], r[1]):
		if int(f[0]) != 2 or not (f[1] is Array):
			continue
		var pri := 0
		var tag := ""
		var msg := ""
		for g in _pb_fields(b, f[1][0], f[1][1]):
			match int(g[0]):
				4:
					if g[1] is int:
						pri = g[1]
				5:
					if g[1] is Array:
						tag = _pb_str(b, g[1])
				6:
					if g[1] is Array:
						msg = _pb_str(b, g[1])
		if pri >= 5:
			out.append("%s: %s" % [tag, msg.strip_edges().left(140)])
	return out


static func _pb_fields(b: PackedByteArray, from: int, to: int) -> Array:
	var out: Array = []
	var i := from
	while i < to:
		var r := _pb_varint(b, i)
		var key: int = r[0]
		i = r[1]
		var wire := key & 7
		if wire == 0:
			r = _pb_varint(b, i)
			out.append([key >> 3, r[0]])
			i = r[1]
		elif wire == 2:
			r = _pb_varint(b, i)
			var n: int = r[0]
			i = r[1]
			if n < 0 or i + n > to:
				return out
			out.append([key >> 3, [i, i + n]])
			i += n
		elif wire == 1:
			i += 8
		elif wire == 5:
			i += 4
		else:
			return out
	return out


static func _pb_varint(b: PackedByteArray, i: int) -> Array:
	var v := 0
	var shift := 0
	while i < b.size() and shift < 64:
		var c := b[i]
		i += 1
		v |= (c & 127) << shift
		if c < 128:
			break
		shift += 7
	return [v, i]


static func _pb_str(b: PackedByteArray, r: Array) -> String:
	return b.slice(r[0], r[1]).get_string_from_utf8()


static func _hex(v: int) -> String:
	var hi := (v >> 32) & 4294967295
	var lo := v & 4294967295
	return "0x%x%08x" % [hi, lo] if hi != 0 else "0x%x" % lo


static func _add(line: String) -> void:
	_lines.append(line)
	if _lines.size() > KEEP:
		_lines = _lines.slice(_lines.size() - KEEP)


static func _write() -> void:
	if _writing:
		return
	_writing = true
	_mutex.lock()
	var errs := _pending
	_pending = PackedStringArray()
	_mutex.unlock()
	for e in errs:
		_add(e)
	var f := FileAccess.open(TRAIL, FileAccess.WRITE)
	if f != null:
		f.store_string(("RUN" if _run else "OFF") + "\n" + _head + "\n" + "\n".join(_lines) + "\n")
		f.close()
	_writing = false


static func _mb(bytes: Variant) -> String:
	var b := int(bytes)
	return "?" if b <= 0 else "%dM" % int(b / 1048576)


static func _caught(text: String) -> void:
	_mutex.lock()
	if _seen.size() < MAX_ERRORS and not _seen.has(text):
		_seen[text] = true
		_pending.append("%s 报错 %s" % [Time.get_time_string_from_system(), text])
	_mutex.unlock()


class Catcher extends Logger:
	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool,
			_error_type: int, script_backtraces: Array[ScriptBacktrace]) -> void:
		var s := (rationale if rationale != "" else code).left(160)
		s += " (%s:%d %s)" % [file.get_file(), line, function]
		for bt in script_backtraces:
			if bt != null and not bt.is_empty():
				s += " @%s:%d %s" % [bt.get_frame_file(0).get_file(), bt.get_frame_line(0), bt.get_frame_function(0)]
				break
		CrashTrail._caught(s)

	func _log_message(message: String, error: bool) -> void:
		if error:
			CrashTrail._caught(message.strip_edges().left(200))
