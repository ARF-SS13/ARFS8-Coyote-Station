//SPLURT EDIT REMOVAL BEGIN - Interactions - Moved climax defines to global defines
/*
#define CLIMAX_VAGINA "Vagina"
#define CLIMAX_PENIS "Penis"
#define CLIMAX_BOTH "Both"
*/
//SPLURT EDIT REMOVAL END

#define CLIMAX_ON_FLOOR "On the floor"
#define CLIMAX_IN_OR_ON "Climax in or on someone"
#define CLIMAX_OPEN_CONTAINER "Fill reagent container"
#define CLIMAX_PORTAL "Through the portal"

// both of these are pretty much arbitrary
#define MIN_CUM_THRESHOLD 5
#define MIN_VAGINA_WETNESS_THRESHOLD 3.33

/mob/living // SPLURT EDIT - INTERACTIONS - All mobs should be interactable
	/// Used to prevent nightmare scenarios.
	var/refractory_period

/mob/living/proc/climax(manual = TRUE, mob/living/partner = null, datum/interaction/climax_interaction = null, interaction_position = null) // SPLURT EDIT - INTERACTIONS - All mobs should be interactable
	if (CONFIG_GET(flag/disable_erp_preferences))
		return

	var/nonhuman_bypass_self = !ishuman(src) && !src.client && !SSinteractions.is_blacklisted(src) // SPLURT EDIT - INTERACTIONS - All mobs should be interactable
	// var/nonhuman_bypass_partner = !ishuman(partner) && !partner?.client && !SSinteractions.is_blacklisted(partner) // SPLURT EDIT - INTERACTIONS - All mobs should be interactable
	var/cmax = prob(1) ? "clummox" : "climax"
	var/ogsm = prob(1) ? "organism" : "orgasm"

	if(!(client?.prefs?.read_preference(/datum/preference/toggle/erp/autocum) || nonhuman_bypass_self) && !manual)
		return
	if(refractory_period > REALTIMEOFDAY)
		return
	var/p = has_penis()
	var/v = has_vagina()
	var/p_n_v = p && v
	if(!p && !v)
		to_chat(src, span_purple("You don't have anything to cum with! At least not something supported by this system!"))
		return
	//SPLURT ADDITION START
	// MKUltra cum lock hard block: do not proceed to climax when locked.
	if(GLOB.mkultra_cum_locks && GLOB.mkultra_cum_locks[src])
		visible_message(
			span_purple("[src] strains, but can't finish."),
			span_purple("You can't [cmax]—you're locked by your owner."))
		return FALSE
	//SPLURT ADDITION END
	refractory_period = REALTIMEOFDAY + 30 SECONDS
	if(has_status_effect(/datum/status_effect/climax_cooldown) || !(client?.prefs?.read_preference(/datum/preference/toggle/erp) || nonhuman_bypass_self))
		return

	if(HAS_TRAIT(src, TRAIT_NEVERBONER) || has_status_effect(/datum/status_effect/climax_cooldown) || (!has_vagina() && !has_penis()))
		visible_message(
			span_purple("[src] twitches, trying to cum, but with no result."),
			span_purple("You can't have an [ogsm]!"))
		return TRUE

	// Reduce pop-ups and make it slightly more frictionless (lewd).
	var/climax_choice = has_penis() ? CLIMAX_PENIS : CLIMAX_VAGINA

	if(manual)
		var/list/genitals = list()
		if(p)
			genitals += CLIMAX_PENIS
		if(v)
			genitals += CLIMAX_VAGINA
		if(p_n_v)
			genitals += CLIMAX_BOTH
		climax_choice = tgui_alert(src, "You are [cmax]ing, choose which genitalia to [cmax] with.", "Genitalia Preference!", genitals)
	else if(istype(climax_interaction, /datum/interaction) && climax_interaction.cum_genital?.len && climax_interaction.cum_genital[interaction_position])
		climax_choice = climax_interaction.cum_genital[interaction_position]
	conditional_pref_sound(get_turf(src), 'modular_zzplurt/sound/interactions/end.ogg', 50, TRUE, pref_to_check = /datum/preference/toggle/erp/sounds)
	//SPLURT EDIT ADDITION END
	var/static/list/male_cumming = list(
		'modular_skyrat/modules/modular_items/lewd_items/sounds/final_m1.ogg',
		'modular_skyrat/modules/modular_items/lewd_items/sounds/final_m2.ogg',
		'modular_skyrat/modules/modular_items/lewd_items/sounds/final_m3.ogg'
	)
	var/static/list/female_cumming = list(
		'modular_skyrat/modules/modular_items/lewd_items/sounds/final_f1.ogg',
		'modular_skyrat/modules/modular_items/lewd_items/sounds/final_f2.ogg',
		'modular_skyrat/modules/modular_items/lewd_items/sounds/final_f3.ogg'
	)
	var/static/list/what_it_all_sounds_like_to_me = list(
		'modular_coyote/sounds/effects/meaty_clummoxes/bodysplat.ogg',
		'modular_coyote/sounds/effects/meaty_clummoxes/bustflesh1.ogg',
		'modular_coyote/sounds/effects/meaty_clummoxes/bustflesh2.ogg',
		'modular_coyote/sounds/effects/meaty_clummoxes/squish.ogg',
	)
	var/list/sounds_to_play = list()
	if(prob(1)) // SQUORRRTCHHH
		sounds_to_play = what_it_all_sounds_like_to_me
	else
		switch(gender)
			if(MALE)
				sounds_to_play = male_cumming
			if(FEMALE)
				sounds_to_play = female_cumming
			else
				sounds_to_play = male_cumming + female_cumming
	if(LAZYLEN(sounds_to_play))
		conditional_pref_sound(get_turf(src), pick(sounds_to_play), 50, TRUE, pref_to_check = /datum/preference/toggle/erp/sounds)

	// SPLURT EDIT ADDITION
	SEND_SIGNAL(src, COMSIG_MOB_POST_CLIMAX, partner, interaction_position, manual)
	// SPLURT EDIT ADDITION END

	var/self_orgasm = FALSE
	var/self_their = p_their()

	var/obj/item/organ/genital/testicles/testicles = get_organ_slot(ORGAN_SLOT_TESTICLES)
	testicles?.calculate_cumshot()

	if(climax_choice == CLIMAX_PENIS || climax_choice == CLIMAX_BOTH)
		var/obj/item/organ/genital/penis/penis = get_organ_slot(ORGAN_SLOT_PENIS)
		if(!(testicles || testicles?.reagents.total_volume < MIN_CUM_THRESHOLD) && ishuman(src)) //If we have no god damn balls, we can't cum anywhere... GET BALLS! , OR theres so little in your balls that nothing comes out... // SPLURT EDIT - Interactions
			visible_message(
				span_userlove("[src] [ogsm]s, but nothing comes out of [self_their] penis!"),
				span_userlove("You [ogsm], it feels great, but nothing comes out of your penis!"))

		else if(is_wearing_condom())
			var/obj/item/clothing/sextoy/condom/condom = src:penis // bruh 💀⚰️💀⚰️💀⚰️💀⚰️💀
			condom.condom_use() // condoms probably should become reagent containers at some point
			visible_message(
				span_userlove("[src] shoots [self_their] load into the [condom], filling it up!"),
				span_userlove("You shoot your thick load into the [condom] and it catches it all!"))
			testicles?.reagents.remove_all(testicles.cumshot_size)

		else if(!is_bottomless() && penis.visibility_preference != GENITAL_ALWAYS_SHOW)
			visible_message(
				span_userlove("[src] cums inside [self_their] clothes!"),
				span_userlove("You shoot your load, but you weren't naked, so you mess up your clothes!"))
			self_orgasm = TRUE
			testicles?.reagents.remove_all(testicles.cumshot_size)

		else
			var/list/interactable_inrange_mobs = list()
			var/target_choice //SPLURT EDIT CHANGE - Interactions
			// monkey see, monkey do

			// Unfortunately prefs can't be checked here, because byond/tgstation moment.
			for(var/mob/living/iterating_mob in (view(1, src) - src))
				interactable_inrange_mobs[iterating_mob.name] = iterating_mob

			var/list/buttons = list(CLIMAX_ON_FLOOR)
			if(interactable_inrange_mobs.len)
				buttons += CLIMAX_IN_OR_ON

			// If your using a LustWish portal lets you cum through it
			var/obj/structure/lewd_portal/portal = src.buckled
			if(istype(portal, /obj/structure/lewd_portal))
				buttons += CLIMAX_PORTAL

			var/penis_climax_choice = climax_interaction && !manual ? CLIMAX_IN_OR_ON : tgui_alert(src, "Choose where to shoot your load.", "Load preference!", buttons) //SPLURT EDIT CHANGE - Interactions

			if(!penis_climax_choice || penis_climax_choice == CLIMAX_ON_FLOOR)
				visible_message(
					span_userlove("[src] shoots [self_their] sticky load onto the floor!"),
					span_userlove("You shoot string after string of hot cum, hitting the floor!"))
				testicles?.reagents.remove_all(testicles.cumshot_size)

			else if(penis_climax_choice == CLIMAX_PORTAL)
				to_chat(src, "You shoot string after string of hot cum, hitting whatever is on the other side!")
				portal.relayed_body.visible_message("[portal.relayed_body] shoots its sticky load onto the floor!")
				add_cum_splatter_floor(get_turf(portal.relayed_body))

			else
				target_choice = climax_interaction && !manual ? partner?.name : tgui_input_list(src, "Choose a person to cum in or on.", "Choose target!", interactable_inrange_mobs) //SPLURT EDIT CHANGE - Interactions
				if(!target_choice)
					// create_cum_decal = TRUE
					visible_message(
						span_userlove("[src] shoots [self_their] sticky load onto the floor!"), \
						span_userlove("You shoot string after string of hot cum, hitting the floor!"))
				else
					var/mob/living/target_mob = climax_interaction && !manual && partner ? partner : interactable_inrange_mobs[target_choice] //SPLURT EDIT CHANGE - Interactions
					var/target_mob_them = target_mob.p_them()

					var/list/target_buttons = list()

					if(istype(target_mob, /mob/living/carbon/human))
						var/mob/living/carbon/human/target_human = target_mob
						if(!target_human.wear_mask)
							target_buttons += "mouth"
					else
						target_buttons += "mouth"
					if(target_mob.has_vagina(REQUIRE_GENITAL_EXPOSED))
						target_buttons += ORGAN_SLOT_VAGINA
					if(target_mob.has_anus(REQUIRE_GENITAL_EXPOSED))
						target_buttons += ORGAN_SLOT_ANUS //SPLURT EDIT CHANGE - Interactions - Changed asshole to anus for consistency
					if(target_mob.has_penis(REQUIRE_GENITAL_EXPOSED))
						target_buttons += ORGAN_SLOT_PENIS
						var/obj/item/organ/genital/penis/other_penis = target_mob.get_organ_slot(ORGAN_SLOT_PENIS)
						if(other_penis?.sheath != null && other_penis?.sheath != "None") // SPLURT EDIT - Fix runtime on sim genitals
							target_buttons += "sheath"
					target_buttons += "On [target_mob_them]"

					//SPLURT EDIT CHANGE BEGIN - Interactions
					var/climax_into_choice
					var/interaction_inside = partner?.get_organ_slot(climax_interaction?.cum_target[interaction_position])
					if(!interaction_inside)
						interaction_inside = target_buttons.Find(climax_interaction?.cum_target[interaction_position])
						if(interaction_inside)
							interaction_inside = climax_interaction.cum_target[interaction_position]
					else
						var/obj/item/organ/genital = interaction_inside
						interaction_inside = genital.slot

					if(climax_interaction && !manual && interaction_inside)
						climax_into_choice = climax_interaction.cum_target[interaction_position]
					else if(manual)
						climax_into_choice = tgui_input_list(src, "Where on or in [target_mob] do you wish to cum?", "Final frontier!", target_buttons)
					else
						climax_into_choice = "On [target_mob_them]"

					if(climax_interaction && !manual && climax_interaction.show_climax(src, target_mob, interaction_position))
						// create_cum_decal = !interaction_inside
					else if(!climax_into_choice)
					//SPLURT EDIT CHANGE END
						// create_cum_decal = TRUE
						visible_message(
							span_userlove("[src] shoots their sticky load onto the floor!"),
							span_userlove("You shoot string after string of hot cum, hitting the floor!"))
						conditional_pref_sound(get_turf(src), 'modular_zzplurt/sound/interactions/endout.ogg', 50, TRUE, pref_to_check = /datum/preference/toggle/erp/sounds) //SPLURT EDIT CHANGE - Interactions
					else if(climax_into_choice == "On [target_mob_them]")
						// create_cum_decal = TRUE
						visible_message(
							span_userlove("[src] shoots their sticky load onto [target_mob]!"),
							span_userlove("You shoot string after string of hot cum onto [target_mob]!"))
						conditional_pref_sound(get_turf(src), 'modular_zzplurt/sound/interactions/endout.ogg', 50, TRUE, pref_to_check = /datum/preference/toggle/erp/sounds) //SPLURT EDIT CHANGE - Interactions
					else
						visible_message(
							span_userlove("[src] hilts [self_their] cock into [target_mob]'s [climax_into_choice], shooting cum into [target_mob_them]!"),
							span_userlove("You hilt your cock into [target_mob]'s [climax_into_choice], shooting cum into [target_mob_them]!"))
						to_chat(target_mob, span_userlove("Your [climax_into_choice] fills with warm cum as [src] shoots [self_their] load into it."))
						conditional_pref_sound(get_turf(target_mob), climax_into_choice == "mouth" ? pick('modular_zzplurt/sound/interactions/mouthend (1).ogg', 'modular_zzplurt/sound/interactions/mouthend (2).ogg') : 'modular_zzplurt/sound/interactions/endout.ogg', 50, TRUE, pref_to_check = /datum/preference/toggle/erp/sounds) //SPLURT EDIT CHANGE - Interactions
						var/datum/component/interactable/interactable = target_mob.GetComponent(/datum/component/interactable)
						if(interactable)
							interactable.climax_inflate_genital(src, "testicles", climax_into_choice)
		try_lewd_autoemote("moan")
		if(climax_choice == CLIMAX_PENIS)
			apply_status_effect(/datum/status_effect/climax)
			apply_status_effect(/datum/status_effect/climax_cooldown)
			if(self_orgasm)
				add_mood_event("orgasm", /datum/mood_event/climaxself)
			if(climax_interaction && !manual)
				climax_interaction.post_climax(src, partner, interaction_position)
			return TRUE

	if(climax_choice == CLIMAX_VAGINA || climax_choice == CLIMAX_BOTH)
		var/obj/item/organ/genital/vagina/vagina = get_organ_slot(ORGAN_SLOT_VAGINA)
		//SPLURT EDIT CHANGE BEGIN - Interactions
		if(!is_bottomless() && vagina?.visibility_preference != GENITAL_ALWAYS_SHOW)
			if(vagina?.reagents.total_volume >= MIN_VAGINA_WETNESS_THRESHOLD)
				visible_message(
					span_userlove("[src] cums in [self_their] underwear from [self_their] vagina!"),
					span_userlove("You cum in your underwear from your vagina! Eww."))
				self_orgasm = TRUE
			else
				visible_message(
					span_userlove("[src] cums in [self_their] underwear from [self_their] vagina!"),
					span_userlove("You cum in your underwear from your vagina, but you aren't wet enough to mess it up."))
		else
			var/list/interactable_inrange_mobs = list()
			var/target_choice //SPLURT EDIT CHANGE - Interactions

			for(var/mob/living/iterating_mob in (view(1, src) - src))
				interactable_inrange_mobs[iterating_mob.name] = iterating_mob


			var/list/buttons = list(CLIMAX_ON_FLOOR)
			if(interactable_inrange_mobs.len)
				buttons += CLIMAX_IN_OR_ON

			// If your using a LustWish portal lets you cum through it
			var/obj/structure/lewd_portal/portal = src.buckled
			if(istype(portal, /obj/structure/lewd_portal))
				buttons += CLIMAX_PORTAL

			var/vagina_climax_choice = climax_interaction && !manual ? CLIMAX_IN_OR_ON : tgui_alert(src, "Choose where to squirt.", "Squirt preference!", buttons)

			if(!vagina_climax_choice || vagina_climax_choice == CLIMAX_ON_FLOOR)
				visible_message(
					span_userlove("[src] twitches and moans as [p_they()] squirt on the floor!"),
					span_userlove("You twitch and moan as you squirt on the floor!"))
			else if(vagina_climax_choice == CLIMAX_PORTAL)
				to_chat(src, "You squirt through the portal, hitting whatever is on the other side!")
				portal.relayed_body.visible_message("[portal.relayed_body] squirts onto the floor!")
				add_cum_splatter_floor(get_turf(portal.relayed_body), female = TRUE)
				vagina?.reagents.remove_all(vagina?.reagents.total_volume)
			else
				target_choice = climax_interaction && !manual ? partner.name : tgui_input_list(src, "Choose who to squirt on.", "Choose target!", interactable_inrange_mobs)
				if(!target_choice)
					// create_cum_decal = TRUE
					visible_message(
						span_userlove("[src] twitches and moans as [p_they()] squirt on the floor!"),
						span_userlove("You twitch and moan as you squirt on the floor!"))
				else
					var/mob/living/target_mob = climax_interaction && !manual ? partner : interactable_inrange_mobs[target_choice]
					var/target_mob_them = target_mob.p_them()

					var/list/target_buttons = list()

					if(istype(target_mob, /mob/living/carbon/human))
						var/mob/living/carbon/human/target_human = target_mob
						if(!target_human.wear_mask)
							target_buttons += "mouth"
					else
						target_buttons += "mouth"
					if(target_mob.has_vagina(REQUIRE_GENITAL_EXPOSED))
						target_buttons += ORGAN_SLOT_VAGINA
					if(target_mob.has_anus(REQUIRE_GENITAL_EXPOSED))
						target_buttons += ORGAN_SLOT_ANUS
					if(target_mob.has_penis(REQUIRE_GENITAL_EXPOSED))
						target_buttons += ORGAN_SLOT_PENIS
						var/obj/item/organ/genital/penis/other_penis = target_mob.get_organ_slot(ORGAN_SLOT_PENIS)
						if(other_penis?.sheath != null && other_penis?.sheath != "None") // SPLURT EDIT - Fix runtime on sim genitals
							target_buttons += "sheath"
					target_buttons += "On [target_mob_them]"

					var/climax_into_choice
					var/interaction_inside = partner?.get_organ_slot(climax_interaction?.cum_target[interaction_position])
					if(!interaction_inside)
						interaction_inside = target_buttons.Find(climax_interaction?.cum_target[interaction_position])
						if(interaction_inside)
							interaction_inside = climax_interaction.cum_target[interaction_position]
					else
						var/obj/item/organ/genital = interaction_inside
						interaction_inside = genital.slot

					if(climax_interaction && !manual && interaction_inside)
						climax_into_choice = climax_interaction.cum_target[interaction_position]
					else if(manual)
						climax_into_choice = tgui_input_list(src, "Where on or in [target_mob] do you wish to squirt?", "Final frontier!", target_buttons)
					else
						climax_into_choice = "On [target_mob_them]"

					if(climax_interaction && !manual && climax_interaction.show_climax(src, target_mob, interaction_position))
						// create_cum_decal = !interaction_inside
					else if(!climax_into_choice)
						// create_cum_decal = TRUE
						visible_message(
							span_userlove("[src] squirts on the floor!"),
							span_userlove("You squirt on the floor!"))
						conditional_pref_sound(get_turf(src), 'modular_zzplurt/sound/interactions/endout.ogg', 50, TRUE, pref_to_check = /datum/preference/toggle/erp/sounds) //SPLURT EDIT CHANGE - Interactions
					else if(climax_into_choice == "On [target_mob_them]")
						// create_cum_decal = TRUE
						visible_message(
							span_userlove("[src] squirts all over [target_mob]!"),
							span_userlove("You squirt all over [target_mob]!"))
						conditional_pref_sound(get_turf(src), 'modular_zzplurt/sound/interactions/endout.ogg', 50, TRUE, pref_to_check = /datum/preference/toggle/erp/sounds) //SPLURT EDIT CHANGE - Interactions
					else
						visible_message(
							span_userlove("[src] squirts into [target_mob]'s [climax_into_choice]!"),
							span_userlove("You squirt into [target_mob]'s [climax_into_choice]!"))
						to_chat(target_mob, span_userlove("Your [climax_into_choice] fills with [src]'s fluids."))
						conditional_pref_sound(get_turf(target_mob), climax_into_choice == "mouth" ? pick('modular_zzplurt/sound/interactions/mouthend (1).ogg', 'modular_zzplurt/sound/interactions/mouthend (2).ogg') : 'modular_zzplurt/sound/interactions/endout.ogg', 50, TRUE, pref_to_check = /datum/preference/toggle/erp/sounds) //SPLURT EDIT CHANGE - Interactions
						//SPLURT EDIT ADDITION BEGIN - Genital Inflation
						var/datum/component/interactable/interactable = target_mob.GetComponent(/datum/component/interactable)
						if(interactable)
							interactable.climax_inflate_genital(src, "vagina", climax_into_choice)


	apply_status_effect(/datum/status_effect/climax)
	apply_status_effect(/datum/status_effect/climax_cooldown)
	if(self_orgasm)
		add_mood_event("orgasm", /datum/mood_event/climaxself)

	// SPLURT EDIT ADDITION BEGIN - Interactions
	if(climax_interaction && !manual)
		climax_interaction.post_climax(src, partner, interaction_position)
	//SPLURT EDIT ADDITION END
	return TRUE

//SPLURT EDIT REMOVAL BEGIN - Interactions - Moved climax defines to global defines
/*
#undef CLIMAX_VAGINA
#undef CLIMAX_PENIS
#undef CLIMAX_BOTH
*/
//SPLURT EDIT REMOVAL END

#undef CLIMAX_ON_FLOOR
#undef CLIMAX_IN_OR_ON
#undef CLIMAX_OPEN_CONTAINER

#undef MIN_CUM_THRESHOLD
#undef MIN_VAGINA_WETNESS_THRESHOLD
#undef CLIMAX_PORTAL
