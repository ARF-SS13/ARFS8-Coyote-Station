/// Quickly check if this mob's species is considered feral. Will skip most icon generation and switch to a simpler icon render instead of the typical humanoid one.
/mob/living/carbon/proc/IsFeral()
	return HAS_TRAIT(src, TRAIT_FERAL)

/mob/living/proc/UpdateFeralBody()
	return

/// Resolve the full icon state for a feral species.
/datum/species/proc/get_feral_icon_state(is_dead, is_resting)
	var/standing_state = simple_icon_state || id
	if(is_dead)
		return simple_icon_state_dead || standing_state
	if(is_resting)
		return simple_icon_state_rest || standing_state
	return standing_state

/mob/living/carbon/UpdateFeralBody()
	if(!IsFeral())
		return
	var/datum/species/my_species = dna?.species
	if(!my_species)
		return

	rotate_on_lying = my_species.rotate_on_lying
	var/is_resting = resting || stat || HAS_TRAIT(src, list(TRAIT_INCAPACITATED, TRAIT_IMMOBILIZED, TRAIT_FLOORED))
	var/i_state = my_species.get_feral_icon_state(stat == DEAD, is_resting)
	var/mycolor = "FFFFFF"

	if(HAS_TRAIT(src, TRAIT_MUTANT_COLORS))
		mycolor = client?.prefs?.features?["mcolor"]
		if(isnull(mycolor))
			mycolor = dna?.features?["mcolor"]
	var/mutable_appearance/my_sprite = mutable_appearance(my_species.simple_icon, i_state, BODYPARTS_LAYER, color = "#[mycolor]")
	//Recentering
	if(isnull(my_species.icon_width))//Their icon_width isn't set so get it now!
		var/icon/I = icon(my_species.simple_icon)
		my_species.icon_width = I.Width()
	if(my_species.icon_width != 32)//We need to recenter!
		my_sprite.pixel_x += -((my_species.icon_width-32)/2)
	my_sprite.pixel_x += my_species.simple_icon_pixel_x
	my_sprite.pixel_y += my_species.simple_icon_pixel_y
	remove_overlay(BODYPARTS_LAYER)
	overlays_standing[BODYPARTS_LAYER] = my_sprite
	/*
	if (my_species.slime_mood)
		var/mutable_appearance/sf = mutable_appearance ('icons/mob/slimes.dmi', my_species.slime_mood, BODYPARTS_LAYER) //Slime face
		overlays_standing[BODYPARTS_LAYER] += sf
	*/
	apply_overlay(BODYPARTS_LAYER)

ADMIN_VERB(adjust_feral_offsets, R_DEBUG, "Adjust Feral Offsets", "Adjust a feral mob's sprite offsets and print the values for its species definition.", ADMIN_CATEGORY_DEBUG)
	var/mob/living/carbon/target = user.mob

	if(QDELETED(target) || !target.IsFeral() || !target.dna?.species)
		to_chat(user, span_warning("Select a feral mob with a species to adjust."))
		return

	var/datum/species/species = target.dna.species
	to_chat(user, span_notice("Adjusting [target]'s [species.type] instance. Offsets are additive to automatic centering and last until its species is replaced."))
	to_chat(user, span_notice("simple_icon_pixel_x = [species.simple_icon_pixel_x]; simple_icon_pixel_y = [species.simple_icon_pixel_y]"))
	var/list/actions = list("Left", "Right", "Up", "Down", "Reset to species defaults", "Done")
	keep_going:
	var/action = tgui_input_list(user, "Offsets: x = [species.simple_icon_pixel_x], y = [species.simple_icon_pixel_y]", "Adjust Feral Offsets", actions)
	if(!check_rights_for(user, R_DEBUG))
		return
	if(QDELETED(target) || !target.IsFeral() || target.dna?.species != species)
		to_chat(user, span_warning("The target is no longer the same feral species; offset adjustment ended."))
		return
	if(isnull(action) || action == "Done")
		to_chat(user, span_notice("[species.type]: simple_icon_pixel_x = [species.simple_icon_pixel_x]; simple_icon_pixel_y = [species.simple_icon_pixel_y]"))
		log_admin("[key_name(user)] adjusted feral offsets for [key_name(target)] ([species.type]) to x=[species.simple_icon_pixel_x], y=[species.simple_icon_pixel_y].")
		return
	switch(action)
		if("Left")
			species.simple_icon_pixel_x--
		if("Right")
			species.simple_icon_pixel_x++
		if("Up")
			species.simple_icon_pixel_y++
		if("Down")
			species.simple_icon_pixel_y--
		if("Reset to species defaults")
			species.simple_icon_pixel_x = initial(species.simple_icon_pixel_x)
			species.simple_icon_pixel_y = initial(species.simple_icon_pixel_y)
		else
			to_chat(user, span_warning("Unknown offset action: [action]"))
			goto keep_going
	target.UpdateFeralBody()
	to_chat(user, span_notice("[species.type]: simple_icon_pixel_x = [species.simple_icon_pixel_x]; simple_icon_pixel_y = [species.simple_icon_pixel_y]"))
	log_admin("[key_name(user)] adjusted feral offsets for [key_name(target)] ([species.type]) to x=[species.simple_icon_pixel_x], y=[species.simple_icon_pixel_y].")
	goto keep_going
