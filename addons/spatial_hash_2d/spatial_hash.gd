extends RefCounted
## Each bucket stores one index. Links form a list ending at -1.
## Rebuild once from a position snapshot before computing any forces.

var cell_size: float
var _heads: Dictionary = {}
var _links := PackedInt32Array()
var _points := PackedVector2Array()
var _neighbors: Array[int] = []


func _init(pixels := 64.0) -> void:
	cell_size = maxf(pixels, 1.0)


func cell(point: Vector2) -> Vector2i:
	return Vector2i(floori(point.x / cell_size), floori(point.y / cell_size))


func rebuild(points: PackedVector2Array) -> void:
	_points = points.duplicate()
	_heads.clear()
	_links.resize(points.size())
	for i in range(points.size()):
		var key := cell(points[i])
		_links[i] = _heads.get(key, -1)
		_heads[key] = i


## Reuse the output buffer. The circle includes its perimeter.
func query_into(center: Vector2, radius: float, output: Array[int], skip := -1) -> void:
	output.clear()
	if radius < 0.0:
		return
	var extent := Vector2.ONE * radius
	var low := cell(center - extent)
	var high := cell(center + extent)
	var limit := radius * radius
	for y in range(low.y, high.y + 1):
		for x in range(low.x, high.x + 1):
			var i: int = _heads.get(Vector2i(x, y), -1)
			while i != -1:
				if i != skip and center.distance_squared_to(_points[i]) <= limit:
					output.append(i)
				i = _links[i]


## Unit-capped steering with linear falloff. Coincident points get opposite impulses.
func separation(index: int, radius: float) -> Vector2:
	if index < 0 or index >= _points.size() or radius <= 0.0:
		return Vector2.ZERO
	var center := _points[index]
	query_into(center, radius, _neighbors, index)
	var force := Vector2.ZERO
	for other in _neighbors:
		var offset := center - _points[other]
		var distance := offset.length()
		if distance > 0.0:
			force += offset / distance * (1.0 - distance / radius)
		else:
			var axis := Vector2.from_angle(float(index + other) * 2.399963)
			force += axis if index < other else -axis
	return force.limit_length(1.0)
