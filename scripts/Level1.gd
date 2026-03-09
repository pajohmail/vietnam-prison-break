extends Node2D


func _ready() -> void:
	_setup_tilemap()
	_setup_camera_limits()


func _setup_tilemap() -> void:
	var tml := $TileMapLayer as TileMapLayer
	var ts := TileSet.new()
	ts.tile_size = Vector2i(32, 32)

	# Physics layer 0 = "World" walls (collision_layer bitmask 1)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)

	# Build a 64x32 image: col 0 = floor tile, col 1 = wall tile
	var img := Image.create(64, 32, false, Image.FORMAT_RGBA8)

	# Floor: dark swamp green
	for y in range(32):
		for x in range(32):
			img.set_pixel(x, y, Color(0.15, 0.22, 0.10))

	# Wall: dark stone with brighter edge
	for y in range(32):
		for x in range(32, 64):
			var edge := (x == 32 or x == 63 or y == 0 or y == 31)
			img.set_pixel(x, y, Color(0.45, 0.42, 0.38) if edge else Color(0.28, 0.26, 0.22))

	var tex := ImageTexture.create_from_image(img)

	var source := TileSetAtlasSource.new()
	source.texture = tex
	source.texture_region_size = Vector2i(32, 32)
	source.create_tile(Vector2i(0, 0))  # floor
	source.create_tile(Vector2i(1, 0))  # wall

	# Full-tile collision polygon on the wall tile
	var wall_data := source.get_tile_data(Vector2i(1, 0), 0)
	wall_data.add_collision_polygon(0)
	wall_data.set_collision_polygon_points(0, 0, PackedVector2Array([
		Vector2(-16, -16), Vector2(16, -16),
		Vector2(16, 16), Vector2(-16, 16)
	]))

	ts.add_source(source, 0)
	tml.tile_set = ts

	# Level layout: 0 = floor, 1 = wall   (20 cols × 15 rows = 640×480 px)
	var layout: Array = [
		[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1],
		[1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1],
		[1,0,0,1,1,0,0,0,0,0,1,1,1,0,0,0,0,0,0,1],
		[1,0,0,1,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,1],
		[1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1],
		[1,0,0,0,0,1,1,0,0,0,0,0,0,0,0,0,0,0,0,1],
		[1,0,0,0,0,1,0,0,0,0,0,0,0,0,0,1,1,0,0,1],
		[1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,0,1],
		[1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1],
		[1,0,0,0,0,0,0,0,1,1,1,0,0,0,0,0,0,0,0,1],
		[1,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,1],
		[1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1],
		[1,0,0,0,0,0,0,0,0,0,0,0,1,1,1,0,0,0,0,1],
		[1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1],
		[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1],
	]

	for row in range(layout.size()):
		for col in range(layout[row].size()):
			tml.set_cell(Vector2i(col, row), 0, Vector2i(layout[row][col], 0))


func _setup_camera_limits() -> void:
	var player := $Player
	if player == null:
		return
	var cam := player.get_node_or_null("Camera2D") as Camera2D
	if cam == null:
		return
	cam.limit_left   = 0
	cam.limit_top    = 0
	cam.limit_right  = 640  # 20 tiles × 32 px
	cam.limit_bottom = 480  # 15 tiles × 32 px
