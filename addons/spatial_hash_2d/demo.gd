extends Control
## One logical canvas, aspect-fitted to the host viewport.

const VIEW := Vector2(1200, 630)
const INK := Color("f5f6ff")
const MUTED := Color("adb7d0")
const LINE := Color("343951")
const PAPER := Color("10121f")
const BUTTON := Color("21263b")
const GOLD := Color("ffca70")
const ACCENT := Color("54ebcf")
const TITLE := ["Spatial", "Hash 2D"]
const STEPS := ["64 px linked buckets", "Radius query", "Boids separation"]
const Grid := preload("res://addons/spatial_hash_2d/spatial_hash.gd")
const FIELD := Rect2(442, 83, 704, 448)
const TOGGLE := Rect2(50, 478, 201, 44)
const COUNT := 300
const RADIUS := 95.0

var _grid := Grid.new(64.0)
var _dots := PackedVector2Array()
var _velocity := PackedVector2Array()
var _hits: Array[int] = []
var _probe := Vector2(350, 220)
var _paused := false


func _zoom() -> float:
	return maxf(0.001, minf(size.x / VIEW.x, size.y / VIEW.y))


func _origin() -> Vector2:
	return (size - VIEW * _zoom()) * 0.5


func _pointer() -> Vector2:
	return (get_local_mouse_position() - _origin()) / _zoom()


func _canvas() -> void:
	draw_set_transform(_origin(), 0.0, Vector2.ONE * _zoom())


func _text(at: Vector2, value: String, pixels: int, ink: Color = INK) -> void:
	draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, ink)


func _frame(status: String, hint: String) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), PAPER)
	_canvas()
	draw_rect(Rect2(390, 0, 810, 630), Color(ACCENT, 0.032))
	for i in range(3):
		var offset := Vector2(49 + i * 9, 62)
		draw_line(offset, offset + Vector2(8, -21), ACCENT, 5.0, true)
	_text(Vector2(96, 60), "Micky", 21)
	_text(Vector2(46, 153), TITLE[0], 54)
	_text(Vector2(46, 211), TITLE[1], 54, ACCENT)
	draw_line(Vector2(50, 251), Vector2(338, 251), LINE, 1.0)
	draw_line(Vector2(65, 302), Vector2(65, 414), LINE, 2.0)
	for i in range(3):
		var y := 302 + 56 * i
		draw_circle(Vector2(65, y), 15, BUTTON)
		_text(Vector2(60, y + 5), str(i + 1), 14, ACCENT)
		_text(Vector2(98, y + 7), STEPS[i], 20)
	_text(Vector2(50, 584), "GODOT 4.3     /     MIT", 15, MUTED)
	draw_circle(Vector2(441, 54), 5, ACCENT)
	_text(Vector2(458, 60), status, 17, ACCENT)
	_text(Vector2(1075, 60), "02   /   03", 16, MUTED)
	draw_line(Vector2(438, 545), Vector2(1152, 545), LINE, 1.0)
	_text(Vector2(438, 585), hint, 19, MUTED)


func _button(box: Rect2, caption: String, enabled := true) -> void:
	var hot := enabled and box.has_point(_pointer())
	draw_rect(box, ACCENT if hot else BUTTON)
	var ink := INK if enabled else MUTED
	_text(box.position + Vector2(15, 29), caption, 17, PAPER if hot else ink)


func _ready() -> void:
	for i in range(COUNT):
		var angle := i * 2.399963
		var cluster := Vector2.from_angle(i * TAU / 5.0) * Vector2(177, 78)
		var offset := Vector2.from_angle(angle) * sqrt(float(i) / COUNT)
		_dots.append(FIELD.size * 0.5 + cluster + offset * Vector2(161, 136))
		_velocity.append(Vector2.from_angle(3.0 * angle) * 31.0)
	_grid.rebuild(_dots)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and FIELD.has_point(_pointer()):
		_probe = _pointer() - FIELD.position
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if TOGGLE.has_point(_pointer()):
			_paused = not _paused
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		_paused = not _paused
	queue_redraw()


func _process(delta: float) -> void:
	if _paused:
		return
	var dt := minf(delta, 0.05)
	var max_point := FIELD.size - Vector2(7, 7)
	for i in range(COUNT):
		var push := _grid.separation(i, 25.0)
		var v := _velocity[i] + push * 270.0 * dt
		v = v.normalized() * clampf(v.length(), 28.0, 52.0)
		var p := _dots[i] + v * dt
		if p.x < 7.0 or p.x > max_point.x:
			v.x = -v.x
		if p.y < 7.0 or p.y > max_point.y:
			v.y = -v.y
		_velocity[i] = v
		_dots[i] = p.clamp(Vector2(7, 7), max_point)
	_grid.rebuild(_dots)
	queue_redraw()


func _draw() -> void:
	_grid.query_into(_probe, RADIUS, _hits)
	var fps := Engine.get_frames_per_second()
	var meter := "%d FPS" % fps if fps > 0 else "60 FPS TARGET"
	var label := "%d POINTS    /    %d IN RADIUS    /    %s" % [COUNT, _hits.size(), meter]
	_frame(label, "Move the pointer over the grid to query nearby points.")
	_button(TOGGLE, "Space   /   Resume" if _paused else "Space   /   Pause")
	draw_set_transform(_origin() + FIELD.position * _zoom(), 0.0, Vector2.ONE * _zoom())
	var low := _grid.cell(_probe - Vector2.ONE * RADIUS)
	var high := _grid.cell(_probe + Vector2.ONE * RADIUS)
	var unit := Vector2.ONE * _grid.cell_size
	for x in range(11):
		for y in range(7):
			var tile := Rect2(Vector2(x, y) * unit, unit)
			if x >= low.x and y >= low.y and x <= high.x and y <= high.y:
				draw_rect(tile, Color(ACCENT, 0.105))
			draw_rect(tile, LINE, false, 1.0)
	draw_circle(_probe, RADIUS, Color(ACCENT, 0.09))
	draw_arc(_probe, RADIUS, 0.0, TAU, 96, ACCENT, 2.0, true)
	for i in _hits:
		draw_line(_probe, _dots[i], Color(GOLD, 0.47), 1.25, true)
	for i in range(COUNT):
		var color := ACCENT.lerp(Color("8292ff"), float(i % 9) / 8.0)
		draw_circle(_dots[i], 8, Color(color, 0.11))
		draw_circle(_dots[i], 4.4, color, true, -1.0, true)
	for i in _hits:
		draw_circle(_dots[i], 9, Color(GOLD, 0.16))
		draw_circle(_dots[i], 5.5, GOLD, true, -1.0, true)
	draw_circle(_probe, 10, PAPER)
	draw_circle(_probe, 6, INK)
	_canvas()
