// ╔═════════╤═════════════════════════╗
// ║ File    │ narrative_subsystem.dm  ║
// ║ Date    │ 1974-06-14 12:52 EST    ║
// ║ Author  │ Dan 'Carpswarm' Kelly   ║
// ║ License │ FLOSS                   ╚═══════════════════════════╗
// ║ Quote   │ "In this episode, the gang gets attacked by sharks" ║
// ╟─────────┼─────────────────────────────────────────────────────╨────────────────────────────────╖
// ║         │                                                                                      ║
// ║  ####   │ A custom event scheduler for semiguided 'episode' style rounds, where theres a       ║
// ║  ####   │ buildup, reveal, the main baddie, and wrap up. Cus stories are better when they      ║
// ║  ####   │ are a story, not just random events! though we still got those lol                   ║
// ║  ####   │                                                                                      ║
// ║  ####   │ Categorizes events into threat levels, which are set to happen after certain times   ║
// ║  ####   │ in the round. These are picked by the A-Plot to guide the story. Chosen events are   ║
// ║  ####   │ generally themized to fit a certain vibe and buildup and such.                       ║
// ║         │                                                                                      ║
// ╟─────────┼──────────────────────────────────────────────────────────────────────────────────────╢
// ║  ----   │  ==================================================================================  ║
// ╚═════════╧══════════════════════════════════════════════════════════════════════════════════════╝

SUBSYSTEM_DEF(narrative)
	name = "Narrative"
	runlevels = RUNLEVEL_GAME
	flags = SS_BACKGROUND | SS_KEEP_TIMING
	wait = 5 SECONDS
	dependencies = list(
		// we kinda need it lol
		/datum/controller/subsystem/gamemode,
	)
	var/wait_override

	var/list/all_episodes = list()
	/// the generic, episode-agnostic starter episode that runs during phase 1
	var/datum/episode/starter_episode = null
	/// the real episode, chosen at phase 2 once the round has settled and the pop is known
	var/datum/episode/main_episode = null
	/// The episode type or instance being forced, if any.
	var/datum/episode/forced_episode = null
	var/datum/narrative_vote_option/cool_storryteller = null
	var/datum/narrative_vote_option/voted_storyteller = null
	var/action_episode_mode = FALSE
	var/ignore_pop_count = FALSE
	// ╔═══════ population tracking ═══════════╗
	// we dont know who's actually on until after the round starts, and often not for the next
	// 15-20 minutes, so phase 1 is generic and the actual episode gets picked at phase 2 instead
	/// peak active player count seen so far; only the peak counts, not the current count
	var/pop_peak = 0
	/// peak active player count per department bitflag, same peak-only rule
	var/list/pop_peaks_by_department = list()
	/// time at which we last refreshed the population trackers
	var/last_pop_scan = 0
	// so people who are fucking each other's brains out wont count towards the pop
	var/list/comfy_trackers = list()
	var/spider_chance = 50
	var/ratboy_chance = 50

	var/action_scalar_override = null

	var/list/vote_options = list()

	var/list/life_active_events = list()

	var/list/banned_area_cache = list()

	var/anonymize_chance = 0
	var/word_corruption_chance = 0
	var/letter_corruption_chance = 0
	var/letter_light_corruption_chance = 0

	var/current_interference_level = 0
	var/radio_blackout = FALSE
	var/radios_need_update = FALSE
	var/blackout_active_until = 0
	var/blackout_cooldown_until = 0

	/// if no episodes score at least a 1 by this time, we select something anyway
	var/choose_main_episode_at = 10 MINUTES
	var/min_pop_for_tizzy = 10

	var/phase_1_start = 0
	var/phase_2_start = 30 MINUTES
	var/phase_3_start = 1 HOURS
	var/phase_4_start = 1.5 HOURS
	var/phase_5_start = 2 HOURS
	var/phase_6_start = 2.5 HOURS
	var/phase_min = 1
	var/phase_max = 6
	var/phase_override = null

	var/timescale_factor = 1

	var/debug_radio_merger_lag = FALSE

	var/datum/narrative_episode_vote/votie
	var/awaiting_vote = TRUE

/datum/controller/subsystem/narrative/Initialize()
	build_episode_list()
	start_the_vote()
	// load_episode_history()
	. = ..()
	var/list/thingse = list(
		"Stay tuned!",
		"Don't touch that dial!",
		"Coming soon to a space station near you!",
	)
	spawn(20 SECONDS)
		to_chat(world, span_boldnotice("Initialized [LAZYLEN(all_episodes)] distinct potential episodes! [pick(thingse)]"))

/datum/controller/subsystem/narrative/fire(resumed)
	if(!starter_episode)
		var/list/fillers = list()
		for(var/datum/episode/ep as anything in all_episodes)
			if(ep.is_actiony)
				continue
			fillers += ep
		if(LAZYLEN(fillers))
			starter_episode = pick(fillers)
		else
			starter_episode = pick(all_episodes)
			stack_trace("No filler episodes available to select as the starter episode!")
	// fire is gonna be called after the game begins!
	track_population()
	if(awaiting_vote)
		check_da_vote()
		return
	if(forced_episode)
		// admins forced an episode: skip the generic phase and run it right away
		for(var/datum/episode/ep as anything in all_episodes)
			if(ep.type == forced_episode::type)
				main_episode = ep
				ep.start_episode(cool_storryteller)
				return


	// phase 1 is the generic starter episode; once we hit phase 2 (by which time
	// roundstart players have usually trickled in), swap in the actual main episode
	if(!main_episode)
		select_main_episode()
	if(cool_storryteller && cool_storryteller.force_filler)
		starter_episode.fire()
	else if(main_episode)
		main_episode.fire()
	else if(starter_episode)
		starter_episode.fire()
	update_timescale()

/datum/controller/subsystem/narrative/proc/update_timescale()
	if(timescale_factor == 1)
		wait = initial(wait)
		return
	if(!isnull(wait_override))
		wait = wait_override
	else
		wait = initial(wait) / timescale_factor

/datum/controller/subsystem/narrative/proc/start_the_vote()
	vote_options = list()
	vote_options += new /datum/narrative_vote_option/high_intensity()
	vote_options += new /datum/narrative_vote_option/medium_intensity()
	vote_options += new /datum/narrative_vote_option/low_intensity()
	votie = new /datum/narrative_episode_vote()
	votie.start_vote()

/datum/controller/subsystem/narrative/proc/has_vote_active()
	if(!votie)
		return FALSE
	return votie.vote_active

/datum/controller/subsystem/narrative/proc/check_da_vote()
	if(!votie.vote_active)
		return
	// is it over? as in, is game playing now yet?
	if(SSticker.current_state < GAME_STATE_PLAYING)
		return TRUE
	// ok determine which episode we're doing
	votie.tally_and_finish()
	awaiting_vote = FALSE
	// should be a number bertween 1 and 3
	var/numbor = trunc(votie.vote_result)
	var/fractio = fract(votie.vote_result)
	if(fractio > 0)
		if(fractio >= 0.5)
			if(prob(fractio * 100))
				numbor += 1
		else if(fractio < 0.5)
			if(prob((1 - fractio) * 100))
				numbor -= 1
	numbor = clamp(numbor, 1, 3)
	if(numbor == 3) // okay since people keep voting badly, we gotta make sure we dont Tizzy the server on lowpop unless they *really* want it!
		track_population()
		if(pop_peak >= min_pop_for_tizzy)
			goto okitsfine
		if(votie.voted_3 > votie.voted_1 + votie.voted_2)
			goto okitsfine
		message_admins("Narrative vote: 3 was chosen but population peak [pop_peak] is below minimum [min_pop_for_tizzy] and majority is insufficient, downgrading to 2")
		numbor = 2
	okitsfine:
	switch(numbor)
		if(1)
			action_episode_mode = AEM_NO_ACTION
		if(2)
			action_episode_mode = AEM_ACTION_IF_POPULATED
		if(3)
			action_episode_mode = AEM_ACTION_FORCED
	voted_storyteller = get_option_for_numbor(numbor)
	if(!cool_storryteller)
		cool_storryteller = voted_storyteller
	message_admins("Narrative vote: [numbor], action_episode_mode=[action_episode_mode], ignore_pop_count=[ignore_pop_count]")

/datum/controller/subsystem/narrative/proc/build_episode_list()
	for(var/datum/episode/ep as anything in subtypesof(/datum/episode))
		all_episodes += new ep()

/datum/controller/subsystem/narrative/proc/get_option_for_numbor(numbor)
	for(var/datum/narrative_vote_option/opt in vote_options)
		if(opt.option_value == numbor)
			return opt
	return null

/datum/controller/subsystem/narrative/proc/get_splash_vote_options(ckey)
	if(!votie || !votie.vote_active)
		return null
	ckey = extract_ckey(ckey)
	var/list/options = list()
	var/voted_for = votie.votes[ckey] // 1, 2, 3, or null
	for(var/datum/narrative_vote_option/opt in vote_options)
		options[opt] = (voted_for == opt.option_value)
	return options

/datum/controller/subsystem/narrative/proc/get_action_scalar(inverted = FALSE)
	if(!isnull(action_scalar_override))
		if(inverted)
			return 1 / action_scalar_override
		return action_scalar_override
	if(!cool_storryteller)
		return 1
	if(inverted)
		return cool_storryteller.action_scalar_inverse
	return cool_storryteller.action_scalar

/// called at phase 2 (by which time roundstart players have usually trickled in): picks the main
/// episode using the population observed throughout phase 1.
/datum/controller/subsystem/narrative/proc/select_main_episode()
	if(main_episode)
		return
	if(!cool_storryteller)
		return
	track_population(force = TRUE) // final peak sample before the decision
	if(forced_episode)
		var/forced_type = ispath(forced_episode) ? forced_episode : forced_episode.type
		for(var/datum/episode/ep as anything in all_episodes)
			if(ep.type == forced_type)
				main_episode = ep
				break
		if(!main_episode)
			stack_trace("Forced narrative episode [forced_episode] is not available.")
			forced_episode = null
			return
		goto done_selecting

	var/list/filler_eps = list()
	var/list/crisis_eps = list()
	var/best_crisis_scalar = 0
	for(var/datum/episode/ep as anything in all_episodes)
		if(ep.is_actiony)
			var/scalar = ep.get_population_scalar(TRUE, TRUE)
			if(scalar <= 0)
				continue
			crisis_eps[ep] = round(scalar * 100)
			best_crisis_scalar = max(best_crisis_scalar, scalar)
		else
			filler_eps += ep

	if(!LAZYLEN(filler_eps) && !LAZYLEN(crisis_eps))
		CRASH("No filler or crisis episodes available! What the hell kind of content library is this?")

	var/gametime = get_scaled_time()
	if(best_crisis_scalar < 1 && gametime < choose_main_episode_at)
		// not enough actiony episodes have scored well yet, and it's not time to force a choice
		return

	// pick where to go!
	if(!LAZYLEN(crisis_eps))
		goto pick_filler
	switch(action_episode_mode)
		if(AEM_NO_ACTION)
			goto pick_filler
		if(AEM_ACTION_FORCED)
			goto pick_crisis
	// its likely Anna!
	if(prob(best_crisis_scalar * 50))
		goto pick_crisis
	goto pick_filler

	pick_filler:
	main_episode = pick(filler_eps)
	goto done_selecting
	pick_crisis:
	main_episode = pick_weight(crisis_eps)
	goto done_selecting
	done_selecting:
	main_episode.start_episode(cool_storryteller)
	message_admins("Narrative episode selected at phase 2: [main_episode.name] ([main_episode::type]), \
		pop_peak=[pop_peak], peak departments=[json_encode(pop_peaks_by_department)], \
		intensity scalar=[main_episode.get_population_scalar(TRUE, TRUE)], ignore_pop_count=[ignore_pop_count]")

/// refreshes the peak population trackers. Only peaks are ever counted, never current counts:
/// we dont know who's on until after the round starts, and often not for 15-20 minutes, so a
/// late surge or a lull should not rewrite history. Same deal for department counts.
/datum/controller/subsystem/narrative/proc/track_population(force = FALSE)
	if(!force && world.time < last_pop_scan + 30 SECONDS)
		return
	last_pop_scan = world.time
	var/total = 0
	var/list/dep_counts = list()
	for(var/mob/player_mob as anything in get_active_player_list(alive_check = TRUE, afk_check = TRUE))
		total++
		var/flag = player_mob.mind?.assigned_role?.departments_bitflags
		if(!flag)
			continue
		for(var/bitflag in list(
			DEPARTMENT_BITFLAG_MEDICAL,
			DEPARTMENT_BITFLAG_ENGINEERING,
			DEPARTMENT_BITFLAG_SECURITY,
			DEPARTMENT_BITFLAG_SCIENCE,
		))
			if(flag & bitflag)
				dep_counts["[bitflag]"] += 1
	record_population_peaks(total, dep_counts)

/// Record simultaneous samples, retaining the highest observed total and department counts.
/datum/controller/subsystem/narrative/proc/record_population_peaks(total, list/dep_counts)
	for(var/key in dep_counts)
		var/peak = pop_peaks_by_department[key]
		pop_peaks_by_department[key] = max(isnull(peak) ? 0 : peak, dep_counts[key])
	if(total > pop_peak)
		pop_peak = total

/// how many players have been on, at peak, in the given department
/datum/controller/subsystem/narrative/proc/get_peak_department_count(flag)
	var/peak = pop_peaks_by_department["[flag]"]
	return isnull(peak) ? 0 : peak

// make these check the main episode for the spider and ratboy chances instead of using static values
/datum/controller/subsystem/narrative/proc/GetSpiderChance()
	return spider_chance

/datum/controller/subsystem/narrative/proc/GetRatboyChance()
	return ratboy_chance

/datum/controller/subsystem/narrative/proc/get_episode_title(capspls)
	if(main_episode)
		if(main_episode.noname)
			return null
		if(capspls)
			return uppertext(main_episode.name)
		return main_episode.name
	return null

/datum/controller/subsystem/narrative/proc/handle_life_effects(mob/living/them, seconds_per_tick)
	if(!LAZYLEN(life_active_events))
		return
	for(var/datum/episode_event/threadded/event as anything in life_active_events)
		event.try_life_effects(them, seconds_per_tick)

/datum/controller/subsystem/narrative/proc/OnRadioMessageReceived(
	atom/movable/hearer,
	frequency,
	list/data,
	list/spans,
	list/radio_data,
	obj/item/radio/best_radio
)
	if(!main_episode)
		return
	if(!isliving(hearer))
		return
	var/mob/living/hearer_living = hearer
	if(!hearer_living.client)
		return
	main_episode.OnRadioMessageReceived(hearer_living, frequency, data, spans, radio_data, best_radio)

/datum/controller/subsystem/narrative/proc/get_round_phase(override)
	var/round_phase = 1
	if(!isnull(override))
		round_phase = override
	else if(!isnull(phase_override))
		round_phase = phase_override
	else
		var/roundtime_elapsed = get_scaled_time()
		if(roundtime_elapsed < phase_2_start)
			round_phase = 1
		else if(roundtime_elapsed < phase_3_start)
			round_phase = 2
		else if(roundtime_elapsed < phase_4_start)
			round_phase = 3
		else if(roundtime_elapsed < phase_5_start)
			round_phase = 4
		else if(roundtime_elapsed < phase_6_start)
			round_phase = 5
		else
			round_phase = 6
	round_phase = clamp(round_phase, phase_min, phase_max)
	return round_phase

/datum/controller/subsystem/narrative/proc/get_scaled_time()
	return (world.time - SSticker.round_start_time) * timescale_factor

/datum/controller/subsystem/narrative/proc/timescale_cooldown(vale)
	return vale / timescale_factor

/datum/controller/subsystem/narrative/proc/typecache_banned_areas(flags)
	if(LAZYLEN(SSnarrative.banned_area_cache["[flags]"]))
		return // already there
	SSnarrative.banned_area_cache["[flags]"] = list()
	var/list/typecache_precum = list()
	if(flags & NARRATIVE_AREA_FLAG_ERP_ZONES)
		typecache_precum |= SIZE_WHITELISTED_AREAS
	if(flags & NARRATIVE_AREA_FLAG_RUINS)
		typecache_precum |= /area/ruin
	if(flags & NARRATIVE_AREA_FLAG_SPACE)
		typecache_precum |= /area/space
	if(flags & NARRATIVE_AREA_FLAG_MAINTS)
		typecache_precum |= /area/station/maintenance
	if(flags & NARRATIVE_AREA_FLAG_ATMOS)
		typecache_precum |= /area/station/engineering/atmos
	SSnarrative.banned_area_cache["[flags]"] = typecacheof(typecache_precum)

/*
	* currently just a vote to determine the heat level the players want
	* each vote has a value: low, normal, intense
	* results arent gonna be revealed, but
*/
/datum/narrative_episode_vote
	/// The result of the vote, null if undecided
	var/vote_result = null
	/// The list of individual votes cast
	var/list/votes = list()
	var/voted_1 = 0
	var/voted_2 = 0
	var/voted_3 = 0
	/// is the vote going?
	var/vote_active = FALSE

/datum/narrative_episode_vote/proc/start_vote()
	vote_active = TRUE
	vote_result = null
	votes = list()

/datum/narrative_episode_vote/proc/cast_vote(who, choose)
	if(!vote_active)
		return
	who = extract_ckey(who)
	votes[who] = choose

/datum/narrative_episode_vote/proc/override_result(new_result)
	vote_result = new_result
	vote_active = FALSE // good game, i win

/datum/narrative_episode_vote/proc/tally_and_finish()
	if(LAZYLEN(votes) <= 0) // nobody voted? fuck you, im picking
		vote_result = 2
		goto just_end_it
	// average out the votes to determine the most popular choice
	var/votevalue_sum = 0
	for(var/ckey in votes)
		var/voteval = votes[ckey]
		votevalue_sum += voteval
		switch(voteval)
			if(1)
				voted_1 += 1
			if(2)
				voted_2 += 1
			if(3)
				voted_3 += 1
	vote_result = votevalue_sum / LAZYLEN(votes)
	just_end_it:
	vote_active = FALSE
	message_admins("Narrative vote concluded with result: [vote_result]")

/datum/narrative_vote_option
	var/option_name = ""
	var/option_description = ""
	var/option_value = 0
	var/action_scalar = 1
	var/action_scalar_inverse = 1
	var/action_scalar_min = 1
	var/action_scalar_max = 1
	var/force_filler = FALSE
	var/is_tizzy = FALSE
	var/is_mia = FALSE

/datum/narrative_vote_option/New()
	action_scalar = rand(action_scalar_min*1000, action_scalar_max*1000) / 1000 // cus rand does ints, and i want decimales
	action_scalar_inverse = 1 / action_scalar

/datum/narrative_vote_option/high_intensity
	option_name = "Tizzy, the Dizzy Fennec"
	option_description = \
		"Vote for Tizzy the Dizzy Fennec as our storyteller. This energetic critter has some serious zoomies! \
		Expect some kind of crisis to unfold with heightened intensity. Make sure there are enough capable crew members!"
	option_value = 3
	action_scalar_min = 1.5
	action_scalar_max = 1.75
	is_tizzy = TRUE

/datum/narrative_vote_option/medium_intensity
	option_name = "Anna, the Active Vulpine"
	option_description = \
		"Vote for Anna the Active Vulpine as our storyteller. The middle sister of the three, she tells a story with \
		a more balanced mix of action and rest, unmodified from their baselines."
	option_value = 2
	action_scalar_min = 1
	action_scalar_max = 1

/datum/narrative_vote_option/low_intensity
	option_name = "Mia, the Eepy Vixen"
	option_description = \
		"Vote for Mia the Eepy Vixen as our storyteller. Mia's a little low-energy, she'd like a bit less intensity if that's \
		alright with you. Things will still happen, just at a more relaxed pace."
	option_value = 1
	action_scalar_min = 1
	action_scalar_max = 1
	is_mia = TRUE

/datum/narrative_vote_option/admin_extended
	option_name = "Evelyn, the Event Host"
	option_description = \
		"Not a votable option. This shows up when an admin wants to run an event, and dont want wierd stuff to roll."
	option_value = -1
	action_scalar_min = 0.2
	action_scalar_max = 0.2
	force_filler = TRUE

/datum/narrative_vote_option/admin_extended/chiara
	option_name = "Chiara, the Chubby Nowak"
	option_description = \
		"Not a votable option. This shows up when Chiaras running some kind of event, and don't want weird stuff to roll."

ADMIN_VERB(set_narrative_storyteller, R_ADMIN, "Set Narrative Storyteller", "Manually set the narrative storyteller for the round.", ADMIN_CATEGORY_EVENTS)
	var/list/vote_options = list()
	for(var/datum/narrative_vote_option/option as anything in subtypesof(/datum/narrative_vote_option))
		vote_options[option::option_name] = option
	var/datum/narrative_vote_option/voted_storyteller = SSnarrative.voted_storyteller
	var/msg = "Change the round's current storyteller! The ones listed here that are not found on the vote options list \
		are for admins wanting to do events without crisis episodes or event spam getting in the way.\n\n\
		The voted for storyteller was: [voted_storyteller ? voted_storyteller.option_name : "not voted for yet!"]"
	var/what_want = input(user, msg, "Who's running this thing?") as null|anything in vote_options
	if(!what_want)
		to_chat(user, span_alert("Okay nevermind!!"))
		return
	to_chat(user, span_green("You have selected [what_want] as the narrative storyteller!"))
	SSnarrative.cool_storryteller = what_want

ADMIN_VERB(set_narrative_episode, R_ADMIN, "Set Narrative Episode", "Manually set the narrative episode for the round.", ADMIN_CATEGORY_EVENTS)
	var/list/episode_options = list()
	for(var/datum/episode/option in SSnarrative.all_episodes)
		episode_options[option::name] = option
	var/datum/episode/main_episode = SSnarrative.main_episode
	var/msg = "Change the round's current episode! The ones listed here are all available episodes.\n\n\
		Note that changing the episode mid-round may cause it to spam events until it catches up to the current phase!\n\n\
		The current episode is: [main_episode ? main_episode.name : "not set yet!"]"
	var/what_want = input(user, msg, "Which episode?") as null|anything in episode_options
	if(!what_want)
		to_chat(user, span_alert("Okay nevermind!!"))
		return
	to_chat(user, span_green("You have selected [what_want] as the narrative episode!"))
	SSnarrative.main_episode = what_want

/datum/comfy_tracker
	var/user_ckey = ""
	var/last_meaningful_action = 0


