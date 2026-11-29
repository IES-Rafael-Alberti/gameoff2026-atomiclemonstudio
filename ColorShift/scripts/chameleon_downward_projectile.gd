
extends RefCounted


func execute(boss: CharacterBody2D, token: int) -> void:
	var projectile_scene: PackedScene = boss.get("projectile_scene")
	var projectile_colors: Array = boss.get("projectile_colors")

	if projectile_scene == null:
		push_error("Downward attack: projectile_scene is not assigned!")
		return

	if projectile_colors.is_empty():
		push_warning("Downward attack: No projectile colours configured!")
		return

	var viewport_size: Vector2 = boss.get_viewport().get_visible_rect().size
	var screen_to_world: Transform2D = (
		boss.get_viewport().get_canvas_transform().affine_inverse()
	)

	var projectile_spacing: float = float(
		boss.get("downward_projectile_spacing")
	)

	var columns: int = int(boss.get("platform_columns"))
	var platform_width: float = float(boss.get("platform_width"))
	var side_offset: float = float(boss.get("platform_side_offset"))
	var column_spacing: float = float(
		boss.get("platform_column_spacing")
	)

	var projectile_speed: float = float(boss.get("projectile_speed"))
	var line_interval: float = float(boss.get("projectile_line_interval"))

	# Spawn one downward wave for every configured projectile colour.
	for color in projectile_colors:
		if not _is_valid(boss, token):
			return

		# Randomly choose one of the five safe platform columns.
		var safe_column: int = randi_range(0, columns - 1)

		var safe_left: float = (
			side_offset
			+ safe_column * (platform_width + column_spacing)
		)

		var safe_right: float = safe_left + platform_width

		var screen_x: float = 0.0

		while screen_x <= viewport_size.x:
			if not _is_valid(boss, token):
				return

			# Don't spawn projectiles inside the safe platform column.
			var inside_safe_lane: bool = (
				screen_x >= safe_left
				and screen_x <= safe_right
			)

			if not inside_safe_lane:
				var projectile := projectile_scene.instantiate() as Area2D

				if projectile == null:
					push_error("Downward attack: Projectile root must be Area2D!")
					return

				projectile.call(
					"setup",
					String(color),
					projectile_speed * float(boss.call("_rage"))
				)

				var parent: Node = boss.call("_spell_parent")
				parent.add_child(projectile)

				projectile.global_position = (
					screen_to_world * Vector2(screen_x, -30.0)
				)

			screen_x += projectile_spacing

		# Wait before spawning the next wave.
		var tree: SceneTree = boss.get_tree()

		await tree.create_timer(
			line_interval / float(boss.call("_rage"))
		).timeout

		if not _is_valid(boss, token):
			return

	# Wait for the last wave to travel through the screen.
	var travel_time: float = (
		viewport_size.y
		/ maxf(projectile_speed * float(boss.call("_rage")), 1.0)
	)

	await boss.get_tree().create_timer(travel_time + 0.2).timeout


func _is_valid(boss: CharacterBody2D, token: int) -> bool:
	return (
		is_instance_valid(boss)
		and boss.is_inside_tree()
		and bool(boss.get("is_alive"))
		and int(boss.get("action_token")) == token
	)
