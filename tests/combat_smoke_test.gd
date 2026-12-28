extends SceneTree

func _initialize() -> void:
	call_deferred("_run_combat_test")

func _fail(reason: String) -> void:
	push_error("COMBAT TEST FAILED: " + reason)
	quit(1)

func _run_combat_test() -> void:
	var packed_world := load("res://scenes/world_3d.tscn") as PackedScene
	if packed_world == null:
		_fail("world scene did not load")
		return
	var world := packed_world.instantiate() as Node3D
	if world == null:
		_fail("world scene did not instantiate")
		return
	root.add_child(world)
	await process_frame
	await physics_frame
	await process_frame

	var game_state := root.get_node_or_null("GameState")
	if game_state == null:
		_fail("GameState autoload was not available")
		return
	var inventory: Dictionary = game_state.get("inventory")

	var player := world.get_node_or_null("AmuzahPromax") as CharacterBody3D
	if player == null:
		_fail("Amuzah Promax player was not created")
		return
	var controller := player.find_child("CombatController", true, false) as Node
	if controller == null:
		_fail("combat controller was not attached")
		return
	var hostiles := get_nodes_in_group("combat_hostiles")
	if hostiles.is_empty():
		_fail("no combat hostiles were created")
		return
	var target := hostiles[0] as Node3D
	if target == null:
		_fail("first hostile is not a Node3D")
		return
	# Isolate one stationary target so ambient patrols cannot steal an aim selection.
	for hostile in hostiles:
		if hostile != target and is_instance_valid(hostile):
			hostile.remove_from_group("combat_hostiles")
	target.set_script(null)
	player.global_rotation = Vector3.ZERO
	player.velocity = Vector3.ZERO
	var aim_direction := -player.global_basis.z.normalized()
	target.global_position = player.global_position + aim_direction * 5.0
	inventory["Arrows"] = 10
	inventory["Stun Rifle Cells"] = 10

	# Bow: projectile must travel and reduce the robot's health.
	controller.call("cycle_weapon")
	target.set_meta("combat_health", 100.0)
	var arrow_result := str(controller.call("attack"))
	if not arrow_result.begins_with("ARROW RELEASED"):
		_fail("bow did not fire: " + arrow_result)
		return
	await create_timer(0.9).timeout
	var arrow_health := float(target.get_meta("combat_health", 100.0))
	if arrow_health >= 100.0:
		_fail("arrow projectile did not damage a hostile")
		return
	if int(inventory.get("Arrows", 10)) != 9:
		_fail("arrow ammunition was not consumed")
		return

	# Rifle: the targeted stun pulse must reduce hostile health.
	controller.call("cycle_weapon")
	target.global_position = player.global_position + (-player.global_basis.z.normalized() * 5.0)
	target.set_meta("combat_health", 100.0)
	var rifle_result := str(controller.call("attack"))
	if not rifle_result.begins_with("STUN PULSE HIT"):
		_fail("stun rifle did not hit the hostile: " + rifle_result)
		return
	if float(target.get_meta("combat_health", 100.0)) >= 100.0:
		_fail("stun rifle damage was not applied")
		return

	# Sidearm: second firearm option must work and consume a shared cell.
	await create_timer(0.4).timeout
	controller.call("cycle_weapon")
	target.global_position = player.global_position + (-player.global_basis.z.normalized() * 5.0)
	target.set_meta("combat_health", 100.0)
	var sidearm_result := str(controller.call("attack"))
	if not sidearm_result.begins_with("SIDEARM STUN HIT"):
		_fail("stun sidearm did not hit the hostile: " + sidearm_result)
		return
	if int(inventory.get("Stun Rifle Cells", 10)) != 8:
		_fail("firearm cells were not consumed by both guns")
		return

	# Knife: short-range defence must work without consuming ammunition.
	await create_timer(0.4).timeout
	controller.call("cycle_weapon")
	target.global_position = player.global_position + (-player.global_basis.z.normalized() * 1.4)
	target.set_meta("combat_health", 100.0)
	var arrows_before_knife := int(inventory.get("Arrows", 10))
	var cells_before_knife := int(inventory.get("Stun Rifle Cells", 10))
	var knife_result := str(controller.call("attack"))
	if not knife_result.begins_with("FIELD KNIFE STRIKE"):
		_fail("field knife did not connect: " + knife_result)
		return
	if float(target.get_meta("combat_health", 100.0)) >= 100.0:
		_fail("knife damage was not applied")
		return
	if int(inventory.get("Arrows", 10)) != arrows_before_knife or int(inventory.get("Stun Rifle Cells", 10)) != cells_before_knife:
		_fail("knife incorrectly consumed ammunition")
		return

	# Punch: close-range protection must work without ammunition.
	await create_timer(0.7).timeout
	controller.call("cycle_weapon")
	player.velocity = Vector3.ZERO
	target.global_position = player.global_position + (-player.global_basis.z.normalized() * 0.9)
	target.set_meta("combat_health", 100.0)
	print("PUNCH DEBUG player=", player.global_position, " direction=", -player.global_basis.z, " target=", target.global_position, " in_group=", target.is_in_group("combat_hostiles"), " selected=", controller.call("_find_hostile", 2.0, 1.0, 1.15))
	var punch_result := str(controller.call("attack"))
	if not punch_result.begins_with("PUNCH CONNECTED"):
		_fail("punch did not connect at close range: " + punch_result)
		return
	if float(target.get_meta("combat_health", 100.0)) >= 100.0:
		_fail("punch damage was not applied")
		return

	print("COMBAT TEST PASSED: bow, stun rifle, stun sidearm, knife, punch and ammunition.")
	quit(0)
