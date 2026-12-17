extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke")


func _fail(message: String) -> void:
	push_error("ELYNDRA SMOKE TEST FAILED: " + message)
	quit(1)


func _run_smoke() -> void:
	var packed := load("res://frontier.tscn") as PackedScene
	if packed == null:
		_fail("Frontier scene could not be loaded.")
		return
	var game := packed.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame

	if not game.has_method("_gather_resource") or not game.has_method("_craft_field_tonic"):
		_fail("Fieldcraft gameplay methods are missing.")
		return

	var sites: Dictionary = game.get("gather_node_meshes")
	if sites.size() != 7:
		_fail("Expected seven visible gathering sites; got %d." % sites.size())
		return
	if game.get("stalker_warning_ring") == null or game.get("warden_glow") == null:
		_fail("Combat telegraph or Warden core was not created.")
		return

	var before_moonleaf := int(game.get("moonleaf"))
	game.call("_gather_resource", {"id": "gather_moonleaf_01", "resource": "moonleaf"})
	if int(game.get("moonleaf")) != before_moonleaf + 1:
		_fail("Gathering did not add one Moonleaf.")
		return
	var gathered: Dictionary = game.get("gathered_nodes")
	if not bool(gathered.get("gather_moonleaf_01", false)):
		_fail("Gathering site depletion was not recorded.")
		return
	var gathered_mesh: Node3D = sites["gather_moonleaf_01"]
	if gathered_mesh.visible:
		_fail("A harvested node remained visible.")
		return

	game.set("moonleaf", 2)
	game.set("sunmoss", 1)
	var tonics_before := int(game.get("tonics"))
	game.call("_craft_field_tonic")
	if int(game.get("tonics")) != tonics_before + 1:
		_fail("Field tonic recipe did not craft one tonic.")
		return
	game.call("_close_dialogue")

	game.set("moonleaf", 1)
	game.set("ironwood", 1)
	var rations_before := int(game.get("rations"))
	game.call("_craft_trail_rations")
	if int(game.get("rations")) != rations_before + 2:
		_fail("Trail ration recipe did not craft two rations.")
		return
	game.call("_close_dialogue")

	game.set("fieldcraft_rank", 1)
	game.set("fieldcraft_xp", 0)
	game.call("_award_fieldcraft", 90)
	if int(game.get("fieldcraft_rank")) != 3:
		_fail("Fieldcraft did not advance through ranks 2 and 3.")
		return

	# Verify the offline calendar and safe-rest loop.
	game.set("story_started", true)
	game.set("player_hp", 24.0)
	game.set("player_stamina", 13.0)
	game.set("player_aether", 9.0)
	game.set("world_day", 4)
	game.set("world_hour", 22.0)
	game.call("_rest_at_camp")
	if int(game.get("world_day")) != 5 or not is_equal_approx(float(game.get("world_hour")), 7.0):
		_fail("Camp rest did not advance the local calendar to dawn.")
		return
	if float(game.get("player_hp")) < 79.0 or float(game.get("player_stamina")) != 100.0 or float(game.get("player_aether")) != 70.0:
		_fail("Camp rest did not restore the player's combat resources.")
		return
	if not gathered_mesh.visible or bool(gathered.get("gather_moonleaf_01", true)):
		_fail("Camp rest did not renew harvested fieldcraft sites after the two-dawn window.")
		return

	# Complete Mara's optional solo quest and verify its local rewards.
	game.set("mossfield_quest_state", 0)
	game.call("_accept_mossfield_quest")
	game.set("moonleaf", 2)
	game.set("sunmoss", 1)
	var gold_before_quest := int(game.get("gold"))
	var xp_before_quest := int(game.get("player_xp"))
	game.call("_complete_mossfield_quest")
	if int(game.get("mossfield_quest_state")) != 2:
		_fail("Mossfield side quest did not reach its completed state.")
		return
	if int(game.get("gold")) != gold_before_quest + 18 or int(game.get("player_xp")) < xp_before_quest + 25:
		_fail("Mossfield side quest did not grant its rewards.")
		return
	if int(game.get("moonleaf")) != 0 or int(game.get("sunmoss")) != 0:
		_fail("Mossfield side quest did not consume its ingredients.")
		return

	# Complete Ivo's optional beacon repair quest and verify local rewards.
	game.set("watch_quest_state", 0)
	game.call("_accept_watch_quest")
	game.set("ironwood", 2)
	game.set("sunmoss", 1)
	var beacon_gold_before := int(game.get("gold"))
	var beacon_xp_before := int(game.get("player_xp"))
	var beacon_level_before := int(game.get("level"))
	var beacon_tonics_before := int(game.get("tonics"))
	game.call("_complete_watch_quest")
	if int(game.get("watch_quest_state")) != 2:
		_fail("Old Watch beacon side quest did not complete.")
		return
	var beacon_progressed := int(game.get("level")) > beacon_level_before or int(game.get("player_xp")) >= beacon_xp_before + 35
	if int(game.get("gold")) != beacon_gold_before + 26 or not beacon_progressed or int(game.get("tonics")) != beacon_tonics_before + 1:
		_fail("Old Watch beacon side quest rewards were not granted.")
		return
	if int(game.get("ironwood")) != 0 or int(game.get("sunmoss")) != 0:
		_fail("Old Watch beacon side quest did not consume its materials.")
		return

	# Complete Soryn's third optional solo quest after the vault choice.
	game.set("soryn_quest_state", 0)
	game.call("_accept_soryn_quest")
	game.set("moonleaf", 1)
	game.set("sunmoss", 1)
	game.set("ironwood", 1)
	var rootbound_gold_before := int(game.get("gold"))
	var rootbound_level_before := int(game.get("level"))
	var rootbound_xp_before := int(game.get("player_xp"))
	var rootbound_tonics_before := int(game.get("tonics"))
	game.call("_complete_soryn_quest")
	var rootbound_progressed := int(game.get("level")) > rootbound_level_before or int(game.get("player_xp")) >= rootbound_xp_before + 40
	if int(game.get("soryn_quest_state")) != 2:
		_fail("Rootbound Names quest did not complete.")
		return
	if int(game.get("gold")) != rootbound_gold_before + 32 or not rootbound_progressed or int(game.get("tonics")) != rootbound_tonics_before + 1:
		_fail("Rootbound Names quest rewards were not granted.")
		return
	if int(game.get("moonleaf")) != 0 or int(game.get("sunmoss")) != 0 or int(game.get("ironwood")) != 0:
		_fail("Rootbound Names quest did not consume its ingredients.")
		return

	# Verify the Greyhaven forge upgrades equipment and spends the correct materials.
	game.set("weapon_rank", 0)
	game.set("armor_rank", 0)
	game.set("ironwood", 8)
	game.set("moonleaf", 5)
	game.set("gold", 100)
	game.call("_forge_weapon")
	if int(game.get("weapon_rank")) != 1 or int(game.get("ironwood")) != 6 or int(game.get("gold")) != 75:
		_fail("Marchsteel weapon upgrade did not apply its rank and material costs.")
		return
	game.call("_forge_armor")
	if int(game.get("armor_rank")) != 1 or int(game.get("ironwood")) != 4 or int(game.get("moonleaf")) != 4 or int(game.get("gold")) != 55:
		_fail("Travel leather armor upgrade did not apply its rank and material costs.")
		return

	# Verify the field guide's journal, inventory, atlas, codex and help pages.
	var quests_page := String(game.call("_field_guide_copy", "QUESTS"))
	var pack_page := String(game.call("_field_guide_copy", "PACK"))
	var atlas_page := String(game.call("_field_guide_copy", "ATLAS"))
	var codex_page := String(game.call("_field_guide_copy", "CODEX"))
	var help_page := String(game.call("_field_guide_copy", "HELP"))
	var settings_page := String(game.call("_field_guide_copy", "SETTINGS"))
	if not quests_page.contains("A ROAD GONE QUIET") or not pack_page.contains("INVENTORY & EQUIPMENT"):
		_fail("Field guide quest or inventory page did not render.")
		return
	game.call("_show_field_guide", "ATLAS")
	if game.get("atlas_map_view").texture == null:
		_fail("Illustrated atlas texture was not generated.")
		return
	if not atlas_page.contains("WESTERN MARCH ATLAS") or not codex_page.contains("THE FIRST AGE") or not help_page.contains("ACCESSIBILITY") or not settings_page.contains("ACCESSIBILITY SETTINGS"):
		_fail("Field guide atlas, codex or help page did not render.")
		return
	game.call("_close_dialogue")
	game.call("_toggle_journal")
	game.call("_handle_controller_button", JOY_BUTTON_START)
	if not bool(game.get("journal_open")):
		_fail("Controller Start button did not open the field guide.")
		return
	game.call("_handle_controller_button", JOY_BUTTON_BACK)
	if bool(game.get("journal_open")):
		_fail("Controller Back button did not close the field guide.")
		return

	# Complete the optional Whispering Hollow dungeon and validate its rewards.
	game.set("dungeon_state", 0)
	game.set("dungeon_inside", false)
	game.set("dungeon_echoes_found", [false, false, false])
	var echo_nodes: Array = game.get("dungeon_echo_nodes")
	if echo_nodes.size() != 3:
		_fail("Whispering Hollow did not create three memory echoes.")
		return
	var hollow_gold_before := int(game.get("gold"))
	var hollow_xp_before := int(game.get("player_xp"))
	var hollow_tonics_before := int(game.get("tonics"))
	game.call("_enter_whispering_hollow")
	for echo_index in range(3):
		game.call("_collect_dungeon_echo", echo_index)
	if int(game.get("dungeon_state")) != 2 or not bool(game.get("dungeon_inside")):
		_fail("Whispering Hollow did not complete after recovering its three echoes.")
		return
	if int(game.get("gold")) != hollow_gold_before + 55 or int(game.get("player_xp")) < hollow_xp_before + 70 or int(game.get("tonics")) != hollow_tonics_before + 2:
		_fail("Whispering Hollow rewards were not granted.")
		return
	if bool(echo_nodes[0].visible) or bool(echo_nodes[1].visible) or bool(echo_nodes[2].visible):
		_fail("Recovered memory echoes remained visible.")
		return
	game.call("_leave_whispering_hollow")
	if bool(game.get("dungeon_inside")):
		_fail("Whispering Hollow exit did not return the player to the March.")
		return

	# Verify Mara's offline market buys provisions and sells gathered materials.
	game.set("gold", 20)
	game.set("rations", 0)
	game.call("_buy_market_item", "ration")
	if int(game.get("gold")) != 12 or int(game.get("rations")) != 1:
		_fail("Mara's market did not apply the trail ration purchase.")
		return
	game.set("ironwood", 2)
	game.call("_sell_market_item", "ironwood")
	if int(game.get("gold")) != 18 or int(game.get("ironwood")) != 1:
		_fail("Mara's market did not apply the Ironwood sale.")
		return

	# Verify homestead purchase, upgrade, and restorative home rest.
	game.set("gold", 200)
	game.set("ironwood", 8)
	game.set("homestead_level", 0)
	game.call("_buy_homestead")
	if int(game.get("homestead_level")) != 1 or int(game.get("gold")) != 120:
		_fail("Homestead purchase did not apply ownership and deed cost.")
		return
	game.call("_upgrade_homestead")
	if int(game.get("homestead_level")) != 2 or int(game.get("gold")) != 60 or int(game.get("ironwood")) != 4:
		_fail("Homestead improvement did not apply its upgrade costs.")
		return
	game.set("player_hp", 30.0)
	game.set("world_day", 3)
	game.set("world_hour", 23.0)
	game.call("_rest_at_home")
	if float(game.get("player_hp")) != 100.0 or int(game.get("world_day")) != 4 or float(game.get("world_hour")) != 8.0:
		_fail("Homestead rest did not restore the player and advance the calendar.")
		return
	game.call("_save_game")
	game.set("homestead_level", 0)
	game.call("_load_game")
	var saved_home_root: Node3D = game.get("homestead_root")
	var saved_upgrade_root: Node3D = game.get("homestead_upgrade_root")
	if int(game.get("homestead_level")) != 2 or not saved_home_root.visible or not saved_upgrade_root.visible:
		_fail("Homestead ownership and improvements did not persist across save/load.")
		return

	# Verify the covenant's once-per-day lethal-damage revive.
	game.set("covenant_pact", true)
	game.set("world_day", 9)
	game.set("companion_revive_day", 0)
	game.set("player_hp", 8.0)
	game.set("player_invulnerable", 0.0)
	game.set("dodge_time", 0.0)
	game.set("is_guarding", false)
	game.call("_enemy_strike", 30.0, "Revive test strike.")
	if float(game.get("player_hp")) != 55.0 or int(game.get("companion_revive_day")) != 9:
		_fail("Soryn did not revive the player from lethal damage once per day.")
		return
	game.set("player_hp", 8.0)
	game.set("player_invulnerable", 0.0)
	game.call("_enemy_strike", 30.0, "Second revive test strike.")
	if float(game.get("player_hp")) != 47.0:
		_fail("Soryn incorrectly revived the player more than once in the same day.")
		return

	# Verify Soryn's offline covenant companion follows, waits, and heals.
	if game.get("soryn_companion") == null:
		_fail("Soryn companion actor was not created.")
		return
	game.set("covenant_pact", true)
	game.set("companion_waiting", false)
	var companion: Node3D = game.get("soryn_companion")
	game.set("player_hp", 55.0)
	game.set("companion_heal_cooldown", 0.0)
	companion.global_position = game.get("player").global_position + Vector3(3.0, 0.0, 0.0)
	game.call("_tick_companion", 0.1)
	if float(game.get("player_hp")) <= 55.0:
		_fail("Soryn did not provide covenant healing.")
		return
	game.call("_toggle_companion_stance")
	if not bool(game.get("companion_waiting")):
		_fail("Soryn did not enter the wait stance.")
		return
	game.call("_toggle_companion_stance")
	if bool(game.get("companion_waiting")):
		_fail("Soryn did not return to the follow stance.")
		return

	# Prove that a broken primary save falls back to the previous valid version.
	game.set("moonleaf", 7)
	game.call("_save_game")
	game.set("moonleaf", 8)
	game.call("_save_game")
	var save_file := FileAccess.open("user://frontier.save", FileAccess.WRITE)
	if save_file == null:
		_fail("Could not open primary save to test recovery.")
		return
	save_file.store_string("[broken save data")
	save_file.close()
	game.set("moonleaf", 0)
	game.call("_load_game")
	if int(game.get("moonleaf")) != 7:
		_fail("Corrupt primary save did not restore the previous valid copy.")
		return

	game.call("_save_game")
	# Verify camera, sound and text accessibility settings persist in the selected slot.
	game.set("camera_sensitivity", 1.4)
	game.set("camera_distance", 11.0)
	game.set("audio_volume", 0.35)
	game.set("text_scale", 1.25)
	game.set("combat_difficulty", 1.3)
	game.call("_save_game")
	game.set("camera_sensitivity", 1.0)
	game.set("camera_distance", 9.4)
	game.set("audio_volume", 0.08)
	game.set("text_scale", 1.0)
	game.set("combat_difficulty", 1.0)
	game.call("_load_game")
	if not is_equal_approx(float(game.get("camera_sensitivity")), 1.4) or not is_equal_approx(float(game.get("camera_distance")), 11.0):
		_fail("Camera settings did not persist in the local save.")
		return
	if not is_equal_approx(float(game.get("audio_volume")), 0.35) or not is_equal_approx(float(game.get("text_scale")), 1.25) or not is_equal_approx(float(game.get("combat_difficulty")), 1.3):
		_fail("Sound, text-size or combat difficulty settings did not persist in the local save.")
		return
	# Verify a journey backup can be exported and imported without damaging the selected slot.
	var backup_path := ProjectSettings.globalize_path("user://elyndra_smoke_backup.elyndra")
	game.call("_export_save_to_path", backup_path)
	game.set("moonleaf", 2)
	game.call("_save_game")
	game.call("_import_save_from_path", backup_path)
	if int(game.get("moonleaf")) != 7:
		_fail("Journey backup import did not restore the exported inventory.")
		return

	# Verify that a second local slot remains independent of the primary journey.
	game.set("current_save_slot", 2)
	game.set("moonleaf", 3)
	game.call("_save_game")
	game.set("moonleaf", 0)
	game.call("_load_game")
	if int(game.get("moonleaf")) != 3:
		_fail("Second save slot did not restore its independent inventory.")
		return
	game.set("current_save_slot", 1)
	game.call("_load_game")
	if int(game.get("moonleaf")) != 7:
		_fail("Switching back to the primary save slot did not restore its own journey.")
		return
	# Restore primary slot as the default for the rest of the smoke test.
	game.call("_save_game")
	# Verify New Game+ restarts the story while carrying discipline and forged equipment.
	game.set("level", 6)
	game.set("weapon_rank", 2)
	game.set("armor_rank", 1)
	game.set("fieldcraft_rank", 4)
	game.set("fieldcraft_xp", 17)
	game.set("gold", 44)
	game.call("_start_new_game_plus")
	if not bool(game.get("new_game_plus")) or int(game.get("story_stage")) != 0:
		_fail("New Game+ did not restart the chapter in its harder cycle.")
		return
	if int(game.get("level")) != 6 or int(game.get("weapon_rank")) != 2 or int(game.get("armor_rank")) != 1 or int(game.get("fieldcraft_rank")) != 4:
		_fail("New Game+ did not retain the player's discipline and equipment.")
		return
	if int(game.get("gold")) < 75:
		_fail("New Game+ did not provide its returning-player starting purse.")
		return

	print("ELYNDRA SMOKE TEST PASSED: scene, fieldcraft, survival, three optional quests, field guide pages, Whispering Hollow dungeon, equipment forging, New Game+, companion AI, backup recovery, three independent save slots and save export/import.")
	quit(0)
