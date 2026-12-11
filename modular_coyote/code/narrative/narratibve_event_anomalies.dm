// dont use the base one!
/datum/episode_event/anomaly
	event = null
	unlock_phase = 1
	min_cooldown = 1 MINUTES
	max_cooldown = 2 MINUTES
	/// what we can roll from when we want an analomolomony to happen
	/// dont touch this
	var/list/anomaly_rolls = list()
	/// lists of anomalies that are added to the pool at the start-ish of every phase
	/// add your anomalies here
	var/alist/phase_anomalies = alist(
		1 = list(),
		2 = list(),
		3 = list(),
		4 = list(),
		5 = list(),
		6 = list(),
	)

/datum/episode_event/anomaly/run_event()
	/// first, load in all the lists of anomalies for each phase into the anomaly_rolls pool
	for(var/i in 1 to SSnarrative.get_round_phase())
		var/list/amonalies = phase_anomalies[i]
		if(LAZYLEN(amonalies))
			counterlist_combine(anomaly_rolls, amonalies)
			phase_anomalies[i] = list()
	// now roll us an anomaly from the combined pool
	var/datum/round_event_control/anomaly/rolled_anomaly = pick_weight_take(anomaly_rolls)
	if(!rolled_anomaly)
		return
	event = rolled_anomaly
	var/eventype = event::type
	for(var/datum/round_event_control/data in SSgamemode.control)
		if(data.type != eventype)
			continue
		event = data
		break
	if(!istype(event, /datum/round_event_control/anomaly))
		return
	. = ..()
	event = null

/datum/episode_event/anomaly/easy
	phase_anomalies = alist(
		1 = list(
			/datum/round_event_control/anomaly/anomaly_bluespace = 1,
			/datum/round_event_control/anomaly/anomaly_dimensional = 1,
			/datum/round_event_control/anomaly/anomaly_ectoplasm = 1,
			/datum/round_event_control/anomaly/anomaly_hallucination = 1,
			/datum/round_event_control/anomaly/anomaly_weather = 1,
		),
		2 = list(
			/datum/round_event_control/anomaly/anomaly_bluespace = 3,
			/datum/round_event_control/anomaly/anomaly_dimensional = 3,
			/datum/round_event_control/anomaly/anomaly_ectoplasm = 3,
			/datum/round_event_control/anomaly/anomaly_hallucination = 3,
			/datum/round_event_control/anomaly/anomaly_weather = 3,
		),
		3 = list(
			/datum/round_event_control/anomaly/anomaly_bluespace = 2,
			/datum/round_event_control/anomaly/anomaly_dimensional = 2,
			/datum/round_event_control/anomaly/anomaly_ectoplasm = 2,
			/datum/round_event_control/anomaly/anomaly_hallucination = 2,
			/datum/round_event_control/anomaly/anomaly_weather = 2,
			/datum/round_event_control/anomaly/anomaly_grav = 2,
			/datum/round_event_control/anomaly/anomaly_grav/high = 2,
		),
		4 = list(
			/datum/round_event_control/anomaly/anomaly_bluespace = 5,
			/datum/round_event_control/anomaly/anomaly_dimensional = 3,
			/datum/round_event_control/anomaly/anomaly_ectoplasm = 3,
			/datum/round_event_control/anomaly/anomaly_flux = 3,
			/datum/round_event_control/anomaly/anomaly_grav = 3,
			/datum/round_event_control/anomaly/anomaly_grav/high = 3,
			/datum/round_event_control/anomaly/anomaly_hallucination = 3,
			/datum/round_event_control/anomaly/anomaly_pyro = 3,
			/datum/round_event_control/anomaly/anomaly_vortex = 3,
			/datum/round_event_control/anomaly/anomaly_weather = 3,
			/datum/round_event_control/anomaly/anomaly_weather/thundering = 3,
		),
		5 = list(
			/datum/round_event_control/anomaly/anomaly_bluespace = 5,
			/datum/round_event_control/anomaly/anomaly_dimensional = 3,
			/datum/round_event_control/anomaly/anomaly_ectoplasm = 3,
			/datum/round_event_control/anomaly/anomaly_flux = 3,
			/datum/round_event_control/anomaly/anomaly_grav = 3,
			/datum/round_event_control/anomaly/anomaly_grav/high = 3,
			/datum/round_event_control/anomaly/anomaly_hallucination = 3,
			/datum/round_event_control/anomaly/anomaly_pyro = 3,
			/datum/round_event_control/anomaly/anomaly_vortex = 3,
			/datum/round_event_control/anomaly/anomaly_weather = 3,
			/datum/round_event_control/anomaly/anomaly_weather/thundering = 3,
		),
		6 = list(
			/datum/round_event_control/anomaly/anomaly_bluespace = 5,
			/datum/round_event_control/anomaly/anomaly_dimensional = 3,
			/datum/round_event_control/anomaly/anomaly_ectoplasm = 3,
			/datum/round_event_control/anomaly/anomaly_flux = 3,
			/datum/round_event_control/anomaly/anomaly_grav = 3,
			/datum/round_event_control/anomaly/anomaly_grav/high = 3,
			/datum/round_event_control/anomaly/anomaly_hallucination = 3,
			/datum/round_event_control/anomaly/anomaly_pyro = 3,
			/datum/round_event_control/anomaly/anomaly_vortex = 3,
			/datum/round_event_control/anomaly/anomaly_weather = 3,
			/datum/round_event_control/anomaly/anomaly_weather/thundering = 3,
		),
	)




// and heres your choices!
// /datum/round_event_control/anomaly/anomaly_bluespace
// /datum/round_event_control/anomaly/anomaly_dimensional
// /datum/round_event_control/anomaly/anomaly_ectoplasm
// /datum/round_event_control/anomaly/anomaly_flux
// /datum/round_event_control/anomaly/anomaly_grav
// /datum/round_event_control/anomaly/anomaly_grav/high
// /datum/round_event_control/anomaly/anomaly_hallucination
// /datum/round_event_control/anomaly/anomaly_pyro
// /datum/round_event_control/anomaly/anomaly_vortex
// /datum/round_event_control/anomaly/anomaly_weather
// /datum/round_event_control/anomaly/anomaly_weather/thundering
