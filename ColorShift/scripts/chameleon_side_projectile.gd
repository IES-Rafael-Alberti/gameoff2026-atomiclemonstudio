
extends RefCounted


func execute(boss: CharacterBody2D, token: int) -> void:
	var projectile_scene: PackedScene = boss.get("projectile_scene")
	var projectile_colors: Array = boss.get("projectile_colors")

	if projectile_scene == null:
		push_error("Side attack: projectile_scene is not assigned!")
		return

	if projectile_colors.is_empty():
		push_warning("Side attack: No projectile colours configured!")
		return

	var viewport_size: Vector2 = boss.get_viewport().get_visible_rect().size

	var screen_to_world: Transform2D = (
		boss.get_viewport().get_canvas_transform().affine_inverse()
	)

	var wall_count: int = int(boss.get("horizontal_wall_count"))
	var wall_speed: float = float(boss.get("horizontal_wall_speed"))
	var wall_interval: float = float(boss.get("horizontal_wall_interval"))
	var projectile_spacing: float = float(
		boss.get("horizontal_wall_projectile_spacing")
	)

	var gap_height: float = float(boss.get("horizontal_wall_gap_height"))

	var rows: int = int(boss.get("horizontal_wall_rows"))
	var columns: int = int(boss.get("horizontal_wall_columns"))

	var odd_height: float = float(
		boss.get("horizontal_wall_odd_column_height")
	)

	var even_height: float = float(
		boss.get("horizontal_wall_even_column_height")
	)

	var ground_y: float = float(
		boss.get("horizontal_wall_ground_screen_y")
	)

	if ground_y <= 0.0:
		ground_y = viewport_size.y

	# First wall travels right.
	var direction: float = 1.0

	for wall_index in range(wall_count):
		if not _is_valid(boss, token):
			return

		# Randomly select a platform column and row.
		var selected_column: int = randi_range(0, columns - 1)
		var selected_row: int = randi_range(0, rows - 1)

		# Calculate the selected platform's height.
		var first_height: float

		if selected_column % 2 == 0:
			first_height = odd_height
		else:
			first_height = even_height

		var platform_height: float = (
			first_height + selected_row * 127.0
		)

		var platform_screen_y: float = ground_y - platform_height

		# The safe opening is directly above the selected platform.
		var gap_top: float = platform_screen_y - gap_height
		var gap_bottom: float = platform_screen_y

		# One random colour for the entire wall.
		var selected_color: String = String(
			projectile_colors.pick_random()
		)

		var spawn_x: float

		if direction > 0.0:
			spawn_x = -40.0
		else:
			spawn_x = viewport_size.x + 40.0

		# Spawn the vertical wall, leaving the safe opening empty.
		var screen_y: float = 0.0

		while screen_y <= viewport_size.y:
			if not _is_valid(boss, token):
				return

			var inside_safe_gap: bool = (
				screen_y >= gap_top
				and screen_y <= gap_bottom
			)

			if not inside_safe_gap:
				var projectile := projectile_scene.instantiate() as Area2D

				if projectile == null:
					push_error("Side attack: Projectile root must be Area2D!")
					return

				if not projectile.has_method("setup_horizontal"):
					push_error(
						"Side attack: Projectile is missing setup_horizontal()!"
					)
					projectile.free()
					return

				projectile.call(
					"setup_horizontal",
					selected_color,
					wall_speed * float(boss.call("_rage")),
					direction
				)

				var parent: Node = boss.call("_spell_parent")
				parent.add_child(projectile)

				projectile.global_position = (
					screen_to_world * Vector2(spawn_x, screen_y)
				)

			screen_y += projectile_spacing

		# Wait until the wall crosses the entire viewport.
		var travel_time: float = (
			(viewport_size.x + 80.0)
			/ maxf(wall_speed * float(boss.call("_rage")), 1.0)
		)

		await boss.get_tree().create_timer(travel_time).timeout

		if not _is_valid(boss, token):
			return

		# Alternate direction.
		direction *= -1.0

		if wall_index < wall_count - 1:
			await boss.get_tree().create_timer(
				wall_interval / float(boss.call("_rage"))
			).timeout


func _is_valid(boss: CharacterBody2D, token: int) -> bool:
	return (
		is_instance_valid(boss)
		and boss.is_inside_tree()
		and bool(boss.get("is_alive"))
		and int(boss.get("action_token")) == token
	)
