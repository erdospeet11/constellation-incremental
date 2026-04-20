extends Node2D

const CORE_RADIUS := 80.0
const CORE_COLOR := Color(0.2, 0.6, 1.0)
const STAR_RADIUS := 5.0
const STAR_COLOR := Color(0.9, 0.9, 1.0)
const LINE_COLOR := Color(0.5, 0.7, 1.0, 0.4)
const NUM_STARS := 50

var stars: PackedVector2Array = []
var connections: Array[Vector2i] = []
var core_center: Vector2

func _ready() -> void:
	_create_core()
	_setup_ui()
	generate_constellation()

func _create_core() -> void:
	var viewport_size := get_viewport_rect().size
	core_center = Vector2(viewport_size.x / 2.0, viewport_size.y)

	var points := PackedVector2Array()
	var steps := 64
	for i in range(steps + 1):
		var angle := PI * i / steps
		points.append(core_center + Vector2(cos(PI - angle), -sin(angle)) * CORE_RADIUS)
	points.append(core_center)

	var core := Polygon2D.new()
	core.polygon = points
	core.color = CORE_COLOR
	core.name = "Core"
	add_child(core)

func _setup_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	
	var button := Button.new()
	button.text = "Randomize"
	button.pressed.connect(generate_constellation)
	
	button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	button.offset_left = -120
	button.offset_bottom = 50
	button.offset_top = 10
	button.offset_right = -10
	
	canvas.add_child(button)

func generate_constellation() -> void:
	stars.clear()
	connections.clear()
	
	var viewport_size := get_viewport_rect().size
	
	stars.append(core_center)
	
	for i in range(NUM_STARS):
		var x := randf_range(50.0, viewport_size.x - 50.0)
		var y := randf_range(50.0, viewport_size.y - CORE_RADIUS - 50.0)
		stars.append(Vector2(x, y))
		
	for i in range(1, stars.size()):
		var closest_dist := INF
		var closest_index := 0
		var second_closest_dist := INF
		var second_closest_index := 0
		
		for j in range(0, i):
			var dist := stars[i].distance_squared_to(stars[j])
			if dist < closest_dist:
				second_closest_dist = closest_dist
				second_closest_index = closest_index
				closest_dist = dist
				closest_index = j
			elif dist < second_closest_dist:
				second_closest_dist = dist
				second_closest_index = j
				
		connections.append(Vector2i(i, closest_index))
		
		if second_closest_index != 0 and second_closest_dist < 40000.0:
			connections.append(Vector2i(i, second_closest_index))
			
	queue_redraw()

func _draw() -> void:
	for conn in connections:
		draw_line(stars[conn.x], stars[conn.y], LINE_COLOR, 2.0, true)
		
	for i in range(1, stars.size()):
		draw_circle(stars[i], STAR_RADIUS, STAR_COLOR)
