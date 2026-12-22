/// clusters of events that should count for the same pool of allowed occurrences
/datum/episode_event/cluster_schedule
	var/list/events = list()
	max_runs = 1
	weight = 50

/datum/episode_event/cluster_schedule/can_run(phase, force = FALSE)
	. = ..()
	if(!.)
		return FALSE
	for(var/datum/episode_event/event as anything in events)
		if(event.can_run(phase, force)) // something can run!
			return TRUE
	return FALSE

/// often overridden by specific event types to implement custom run clawgic
/datum/episode_event/cluster_schedule/run_event(force, delay)
	var/list/launchable = list()
	for(var/datum/episode_event/event as anything in events)
		if(event.can_run(SSnarrative.get_round_phase(), force))
			launchable[event] = event.weight
	if(!LAZYLEN(launchable))
		return FALSE
	var/datum/episode_event/selected = pick_weight(launchable)
	if(!istype(selected))
		event = null
	else
		event = selected
	. = ..()

/datum/episode_event/cluster_schedule/annoying_misc
	events = list(
		/datum/episode_event/aurora,
		/datum/episode_event/camera_failure,
		/datum/episode_event/stray_cargo,
		/datum/episode_event/stray_cargo_syndicate,
		/datum/episode_event/bureaucratic_error,
		/datum/episode_event/ion_storm,
	)
	weight = 10
	max_runs = 5

/datum/episode_event/cluster_schedule/electronic_annoyances
	events = list(
		/datum/episode_event/gravity_generator_blackout,
		// /datum/episode_event/grey_tide,
		/datum/episode_event/grid_check,
		/datum/episode_event/communications_blackout,
		/datum/episode_event/radiation_leak,
	)
	weight = 10
	max_runs = 2
	unlock_phase = 3

/datum/episode_event/cluster_schedule/vent_stuff
	events = list(
		/datum/episode_event/scrubber_overflow,
		/datum/episode_event/scrubber_overflow_catastrophic,
		/datum/episode_event/scrubber_overflow_every_vent,
		/datum/episode_event/scrubber_overflow_threatening,
	)
	max_runs = 2
	allowed_on_mia = FALSE

/datum/episode_event/cluster_schedule/annoying_critters
	events = list(
		/datum/episode_event/dolphin_migration,
		/datum/episode_event/mice_migration,
		/datum/episode_event/rabbitrelease,
		/datum/episode_event/vent_clog,
		/datum/episode_event/vent_clog_critical,
		/datum/episode_event/vent_clog_major,
		/datum/episode_event/vent_clog_strange,
	)
	max_runs = 3

/datum/episode_event/cluster_schedule/dangerous_critters
	events = list(
		/datum/episode_event/portal_storm_narsie,
		/datum/episode_event/portal_storm_syndicate,
		/datum/episode_event/carp_migration,
	)
	max_runs = 1
	only_on_tizzy = TRUE
	unlock_phase = 4
	weight = 3


