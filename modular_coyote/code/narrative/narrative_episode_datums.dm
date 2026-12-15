/datum/episode
	var/name = "The Gang Misses The Coderbus"
	var/list/names = list(
		"The Wheel of Runtimes",
	)
	var/desc = "The station tries to use an improperly configured episode! Will Dan survive all the bug reports?"
	var/noname = FALSE
	var/is_actiony = TRUE
	/// One of these will be our big main round event, like blob or meteors or something
	/// though if one resolves too quickly we might need another main event to keep things going
	var/list/main_events = list()
	/// Events that are meant to be run in order, forming a narrative or storyline throughout the episode
	/// can use phases to control when each part of the storyline can run, even if
	/// note that if you set it up wrong, it wont progress, idiot
	var/list/event_threads = list()
	/// Random events that are related to the main storyline that happen intermittently abbnd independantly of the story
	/// uses phases to determine when they can occur
	var/list/background_events = list()
	/// Events that happen in the background, usually low-impact and frequent
	/// usually unrelated to the main storyline (shuttle crash, random anomalies, etc)
	var/list/misc_events = list(
		/datum/episode_event/aurora,
		/datum/episode_event/camera_failure,
		/datum/episode_event/bureaucratic_error,
		/datum/episode_event/shuttle_catastrophe,
		/datum/episode_event/shuttle_insurance,
		/datum/episode_event/shuttle_loan,
		/datum/episode_event/stray_cargo,
		/datum/episode_event/stray_cargo_syndicate,
		/datum/episode_event/anomaly/easy,
		/datum/episode_event/bitrunning_glitch,
		// /datum/episode_event/brain_trauma,
		// /datum/episode_event/grey_tide,
		/datum/episode_event/grid_check,
		/datum/episode_event/mass_hallucination,
		/datum/episode_event/mice_migration,
		/datum/episode_event/wormholes,
	)

	var/main_event_status = 0 // 1 for runned

	// Main events are normally guaranteed; thin populations can suppress them.
	// Storyline events happen in order.

	var/background_next_allowed = 0
	var/misc_next_allowed = 0

	var/event_fire_variance_min = 10 SECONDS
	var/event_fire_variance_max = 15 MINUTES

	// timer things
	var/background_cooldown_min_phase_1 = 20 MINUTES
	var/background_cooldown_max_phase_1 = 25 MINUTES

	var/background_cooldown_min_phase_2 = 20 MINUTES
	var/background_cooldown_max_phase_2 = 25 MINUTES

	var/background_cooldown_min_phase_3 = 10 MINUTES
	var/background_cooldown_max_phase_3 = 11 MINUTES

	var/background_cooldown_min_phase_4 = 7 MINUTES
	var/background_cooldown_max_phase_4 = 8 MINUTES

	var/background_cooldown_min_phase_5 = 25 MINUTES
	var/background_cooldown_max_phase_5 = 25 MINUTES

	var/background_cooldown_min_phase_6 = 20 MINUTES
	var/background_cooldown_max_phase_6 = 25 MINUTES

	var/misc_cooldown_min_phase_1 = 20 MINUTES
	var/misc_cooldown_max_phase_1 = 25 MINUTES

	var/misc_cooldown_min_phase_2 = 20 MINUTES
	var/misc_cooldown_max_phase_2 = 25 MINUTES

	var/misc_cooldown_min_phase_3 = 5 MINUTES
	var/misc_cooldown_max_phase_3 = 6 MINUTES

	var/misc_cooldown_min_phase_4 = 5 MINUTES
	var/misc_cooldown_max_phase_4 = 6 MINUTES

	var/misc_cooldown_min_phase_5 = 25 MINUTES
	var/misc_cooldown_max_phase_5 = 25 MINUTES

	var/misc_cooldown_min_phase_6 = 20 MINUTES
	var/misc_cooldown_max_phase_6 = 25 MINUTES

	/// The maximum number of main events that can occur in this episode
	/// in case you want to pick from a number of main events
	var/max_main_events = 1

	/// the phase where the main event is expected to occur, usually following the reveal phase
	var/main_event_phase = 4

	var/action_scalar = 1

	// the recommended numbers for this episode!
	var/recommended_players = 10
	var/recommended_engis = 0
	var/recommended_sec = 0
	var/recommended_med = 0
	var/recommended_sci = 0

/datum/episode/New()
	. = ..()
	if(!noname)
		if(LAZYLEN(names))
			name = pick(names)
	if(!GLOB.meteor_direction)
		GLOB.meteor_direction = pick(GLOB.cardinals)
	// init the events
	for(var/datum/episode_event/main_event        as anything in main_events)
		main_events -= main_event
		main_events += new main_event(src)
	for(var/datum/episode_event/misc_event        as anything in misc_events)
		misc_events -= misc_event
		misc_events += new misc_event(src)
	for(var/datum/episode_event/background_event  as anything in background_events)
		background_events -= background_event
		background_events += new background_event(src)
	for(var/datum/episode_thread/thread           as anything in event_threads)
		event_threads -= thread
		event_threads += new thread(src)
	//initial random event cooldowns
	misc_next_allowed = world.time + rand(misc_cooldown_min_phase_1, misc_cooldown_max_phase_1)
	background_next_allowed = world.time + rand(background_cooldown_min_phase_1, background_cooldown_max_phase_1)

/datum/episode/Destroy(force)
	QDEL_LIST(main_events)
	QDEL_LIST(misc_events)
	QDEL_LIST(background_events)
	QDEL_LIST(event_threads)
	. = ..()

/// Main ticker for the episode, responsible for triggering events based chances and such
/// What time is it? do the thing whenever, lol
/datum/episode/proc/fire()
	var/phase = SSnarrative.get_round_phase()
	// find us something to fire, if needed!
	// Check whether the episode's main event should run.
	try_main_event(phase)
	// try to advance the storyline
	fire_threads(phase)
	// then, we try minor events and background events based on their chances
	try_random_event(phase)

/datum/episode/proc/start_episode(datum/narrative_vote_option/option)

/// these re in order, top to bottom, one must be finished and the second must be firable to uh fire
/datum/episode/proc/fire_threads(phase)
	for(var/datum/episode_thread/thread as anything in event_threads)
		thread.fire(phase)

/datum/episode/proc/try_main_event(phase)
	if(!main_event_allowed(phase))
		return
	var/datum/episode_event/event_to_fire = get_random_valid_event(main_events)
	if(!event_to_fire)
		return
	var/iance = rand(event_fire_variance_min, event_fire_variance_max)
	var/fired = event_to_fire.try_run_event(FALSE, iance)
	if(fired)
		main_event_fired(event_to_fire)
	return fired

/datum/episode/proc/try_random_event(phase)
	// one at a time!
	var/list/eventlist = list()
	var/which
	if(minor_event_allowed(phase))
		eventlist |= misc_events
		which = "misc"
	else if(background_event_allowed(phase))
		eventlist |= background_events
		which = "background"

	if(!LAZYLEN(eventlist))
		return
	var/iance = rand(event_fire_variance_min, event_fire_variance_max) / get_population_scalar()
	var/datum/episode_event/event_to_fire = get_random_valid_event(eventlist)
	if(!event_to_fire)
		return
	if(!event_to_fire.try_run_event(FALSE, iance, phase))
		return
	var/cd = get_random_event_cooldown(phase, which)
	if(which == "misc")
		misc_next_allowed = world.time + cd
	else if(which == "background")
		background_next_allowed = world.time + cd
	return TRUE

/// pick a weighted event from a list. checks if it *can fire*
/datum/episode/proc/get_random_valid_event(list/list_of_events)
	if(!list_of_events || !LAZYLEN(list_of_events))
		return null
	var/list/candidates = list()
	for(var/datum/episode_event/event in list_of_events)
		if(event.can_run(SSnarrative.get_round_phase(), FALSE))
			candidates[event] = event.weight
	if(LAZYLEN(candidates))
		return pick_weight(candidates)
	return null

/datum/episode/proc/main_event_allowed(phase)
	//? todo: something to check if the main event resolved sooner than expected and adjust main_event_status accordinglyn
	if(main_event_status == 1)
		return FALSE
	if(phase < main_event_phase)
		return FALSE
	return TRUE

/datum/episode/proc/minor_event_allowed(phase)
	return misc_next_allowed <= world.time

/datum/episode/proc/background_event_allowed(phase)
	return background_next_allowed <= world.time

/datum/episode/proc/get_random_event_cooldown(phase, kind)
	phase ||= SSnarrative.get_round_phase()
	var/low_varname = "[kind]_cooldown_min_phase_[phase]"
	var/high_varname = "[kind]_cooldown_max_phase_[phase]"
	if(isnull(vars[low_varname]) || isnull(vars[high_varname]))
		return 0
	var/lowest = vars[low_varname]
	var/highest = vars[high_varname]
	var/vale = rand(lowest, highest)
	return SSnarrative.timescale_cooldown(vale) * SSnarrative.get_action_scalar(TRUE) / get_population_scalar()

/datum/episode/proc/main_event_fired(event)
	main_event_status = 1

/// the department bitflags this episode wants staffed; empty means "any crew is fine"
/datum/episode/proc/get_recommended_department_flags()
	var/list/flags = list()
	if(recommended_engis > 0)
		flags += DEPARTMENT_BITFLAG_ENGINEERING
	if(recommended_sec > 0)
		flags += DEPARTMENT_BITFLAG_SECURITY
	if(recommended_med > 0)
		flags += DEPARTMENT_BITFLAG_MEDICAL
	if(recommended_sci > 0)
		flags += DEPARTMENT_BITFLAG_SCIENCE
	return flags

/datum/episode/proc/get_population_scalar(zero_is_ok = FALSE, for_pick_episode)
	if(SSnarrative.ignore_pop_count)
		return 1
	if(!is_actiony)
		return 1 // nothings going on anyway!
	var/prop = 0
	var/prop_count = 0
	if(recommended_players)
		prop += SSnarrative.pop_peak / recommended_players
		prop_count++
	if(recommended_engis != 0)
		prop += SSnarrative.get_peak_department_count(DEPARTMENT_BITFLAG_ENGINEERING) / recommended_engis
		prop_count++
	if(recommended_sec != 0)
		prop += SSnarrative.get_peak_department_count(DEPARTMENT_BITFLAG_SECURITY) / recommended_sec
		prop_count++
	if(recommended_med != 0)
		prop += SSnarrative.get_peak_department_count(DEPARTMENT_BITFLAG_MEDICAL) / recommended_med
		prop_count++
	if(recommended_sci != 0)
		prop += SSnarrative.get_peak_department_count(DEPARTMENT_BITFLAG_SCIENCE) / recommended_sci
		prop_count++
	if(prop_count > 0)
		prop /= prop_count
	if(prop > 1)
		prop = min(prop, 1.75)
	if(!for_pick_episode)
		if(prop > 0 && prop < 0.5)
			prop = 0.5
	if(!zero_is_ok && prop == 0)
		return 0.5
	return prop

/datum/episode/proc/OnRadioMessageReceived(
	atom/movable/hearer,
	frequency,
	list/data,
	list/spans,
	list/radio_data,
	obj/item/radio/best_radio
)
	for(var/datum/episode_thread/thr in event_threads)
		thr.OnRadioMessageReceived(hearer, frequency, data, spans, radio_data, best_radio)

/datum/episode/proc/handle_life_effects(mob/living/them, seconds_per_tick)
	for(var/datum/episode_thread/thr in event_threads)
		thr.handle_life_effects(them, seconds_per_tick)



