/datum/preference_middleware/sound_previews
	action_delegations = list(
		"play_sound_preview" = PROC_REF(play_sound_preview),
	)

/datum/preference_middleware/sound_previews/proc/play_sound_preview(list/params, mob/user)
	switch(params["preview_type"])
		if("scream")
			play_scream_preview(params, user)
		if("laugh")
			play_laugh_preview(params, user)
		if("footstep")
			play_footstep_preview(params, user)
	return TRUE

/datum/preference_middleware/sound_previews/proc/play_scream_preview(list/params, mob/user)
	var/chosen = preferences.read_preference(/datum/preference/choiced/scream)
	var/scream_path = GLOB.scream_types[chosen]
	if(!scream_path)
		return TRUE
	var/datum/scream_type/scream = new scream_path
	var/list/sounds = scream.male_screamsounds
	if(!length(sounds))
		sounds = scream.female_screamsounds
	if(length(sounds))
		user.playsound_local(get_turf(user), pick(sounds), 50, TRUE)
	return TRUE

/datum/preference_middleware/sound_previews/proc/play_laugh_preview(list/params, mob/user)
	var/chosen = preferences.read_preference(/datum/preference/choiced/laugh)
	var/laugh_path = GLOB.laugh_types[chosen]
	if(!laugh_path)
		return TRUE
	var/datum/laugh_type/laugh = new laugh_path
	var/list/sounds = laugh.male_laughsounds
	if(!length(sounds))
		sounds = laugh.female_laughsounds
	if(length(sounds))
		user.playsound_local(get_turf(user), pick(sounds), 50, TRUE)
	return TRUE

/datum/preference_middleware/sound_previews/proc/play_footstep_preview(list/params, mob/user)
	var/chosen = preferences.read_preference(/datum/preference/choiced/footstep_sound)
	var/list/preview_sounds
	switch(chosen)
		if("Highheels")
			preview_sounds = list(
				'modular_zubbers/sound/effects/footstep/highheel1.ogg',
				'modular_zubbers/sound/effects/footstep/highheel2.ogg',
				'modular_zubbers/sound/effects/footstep/highheel3.ogg',
				'modular_zubbers/sound/effects/footstep/highheel4.ogg',
			)
		if("Hooves")
			preview_sounds = list(
				'modular_zubbers/sound/effects/footstep/hardhoof1.ogg',
				'modular_zubbers/sound/effects/footstep/hardhoof2.ogg',
				'modular_zubbers/sound/effects/footstep/hardhoof3.ogg',
				'modular_zubbers/sound/effects/footstep/hardhoof4.ogg',
			)
		if("Claws")
			preview_sounds = list('sound/effects/footstep/hardclaw1.ogg', 'sound/effects/footstep/hardclaw2.ogg')
		if("Shoes")
			preview_sounds = list('sound/effects/footstep/floor1.ogg', 'sound/effects/footstep/floor2.ogg')
		else
			preview_sounds = list('sound/effects/footstep/hardbarefoot1.ogg', 'sound/effects/footstep/hardbarefoot2.ogg')
	if(length(preview_sounds))
		user.playsound_local(get_turf(user), pick(preview_sounds), 50, TRUE)
	return TRUE
