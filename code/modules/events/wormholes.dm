GLOBAL_LIST_EMPTY(all_wormholes) // So we can pick wormholes to teleport to

/datum/round_event_control/wormholes
	name = "Wormholes"
	typepath = /datum/round_event/wormholes
	max_occurrences = 1
	weight = 2
	min_players = 2
	category = EVENT_CATEGORY_SPACE
	description = "Space time anomalies appear on the station, randomly teleporting people who walk into them."
	min_wizard_trigger_potency = 3
	max_wizard_trigger_potency = 7

/datum/round_event/wormholes
	announce_when = 10
	end_when = 60

	over_when_i_say_so = TRUE

	var/list/pick_turfs = list()
	var/list/wormholes = list()

	var/next_spawnwave = 0
	var/static/alist/spawnwave_cooldowns = alist(
		ROUND_PHASE_0 = list(45 SECONDS, 90 SECONDS),
		ROUND_PHASE_1 = list(60 SECONDS, 120 SECONDS),
		ROUND_PHASE_2 = list(60 SECONDS, 120 SECONDS),
		ROUND_PHASE_3 = list(50 SECONDS, 100 SECONDS),
		ROUND_PHASE_4 = list(25 SECONDS,  30 SECONDS),
		ROUND_PHASE_5 = list(30 SECONDS,  35 SECONDS),
		ROUND_PHASE_6 = list(60 SECONDS, 120 SECONDS)
	)

	var/next_shift = 0
	var/static/alist/shift_cooldowns = alist(
		ROUND_PHASE_0 = list(30 SECONDS, 45 SECONDS),
		ROUND_PHASE_1 = list(30 SECONDS, 45 SECONDS),
		ROUND_PHASE_2 = list(30 SECONDS, 45 SECONDS),
		ROUND_PHASE_3 = list(30 SECONDS, 45 SECONDS),
		ROUND_PHASE_4 = list(30 SECONDS, 45 SECONDS),
		ROUND_PHASE_5 = list(30 SECONDS, 45 SECONDS),
		ROUND_PHASE_6 = list(30 SECONDS, 45 SECONDS)
	)

/datum/round_event/wormholes/setup()
	announce_when = rand(0, 20)
	end_when = rand(40, 80)

/datum/round_event/wormholes/start()
	var/list/maintsturfs = get_area_turfs(/area/station/maintenance, null, TRUE)
	for(var/turf/open/floor/valid in maintsturfs)
		for(var/atom/thing as anything in valid.contents)
			if(thing.density)
				goto next_turf
		pick_turfs |= valid
		next_turf:
		continue

	if(!LAZYLEN(pick_turfs))
		var/static/list/badareas = list()
		if(!LAZYLEN(badareas))
			badareas = typecacheof(SIZE_WHITELISTED_AREAS)
		for(var/turf/open/floor/valid in GLOB.station_turfs)
			if(badareas[valid.type])
				continue
			pick_turfs |= valid

	var/maxholes = LAZYLEN(pick_turfs) * 0.25
	var/minholes = maxholes * 0.5

	var/list/cool_turfs = get_random_turfs(rand(minholes, maxholes))
	var/round_phase = SSnarrative.get_round_phase()
	round_phase = clamp(round_phase, 1, 6)
	for(var/turf/T in cool_turfs)
		var/obj/effect/portal/wormhole/owo = new(T, 0, null, FALSE)
		owo.link2event(src, round_phase) // links itself to us!
		playsound(T, SFX_PORTAL_CREATED, 20, TRUE, SILENCED_SOUND_EXTRARANGE) // much much quieter
	// setup the cooldowns
	next_spawnwave = world.time + rand(spawnwave_cooldowns[round_phase][1], spawnwave_cooldowns[round_phase][2])
	next_shift = world.time + rand(shift_cooldowns[round_phase][1], shift_cooldowns[round_phase][2])

/datum/round_event/wormholes/proc/get_random_turfs(howmany)
	var/static/list/indexes_available = list()
	var/static/curr_index = 1
	var/list/turfs = list()
	var/retriesleft = 3
	for(var/i in 1 to howmany)
		tryagain:
		if(!LAZYLEN(indexes_available) || curr_index > LAZYLEN(indexes_available))
			goto refresh_indexes
		var/pull_index = LAZYACCESS(indexes_available, curr_index)
		if(!pull_index)
			goto refresh_indexes
		var/turf/pulled = LAZYACCESS(pick_turfs, pull_index)
		if(!isturf(pulled))
			goto refresh_indexes
		goto yeah_its_good

		refresh_indexes:
		indexes_available = list()
		for(var/b in 1 to LAZYLEN(pick_turfs))
			indexes_available += b
		shuffle_inplace(indexes_available)
		curr_index = 1
		retriesleft--
		if(retriesleft)
			goto tryagain
		else
			break
		yeah_its_good:
		turfs |= pulled
		curr_index++
		continue
	return turfs

/datum/round_event/wormholes/announce(fake)
	priority_announce(
		"\
		Bluespace wormholes have been detected within the station's maintenance areas!\n\n\
		Crew members are advised to avoid these anomalies, as they can transport matter unpredictably. \
		However, there may be beneficial interactions with certain anomalous cores if thrown in. \
		Consult the research department for further experimentation.\n\n\
		They also appear to be transmitting waves of garbage and animals. Very peculiar.\n\n\
		-- Arlo-VI, Station Diagnostic Subpersona",
		"ARFS Astro-Environmental Update",
		'modular_coyote/sounds/notice/notice4.ogg',
		ANNOUNCEMENT_TYPE_PRIORITY,
		sender_override = "GekkerTec Intrasystem Monitoring System",
		has_important_message = TRUE,
	)

/datum/round_event/wormholes/tick()
	if(!LAZYLEN(wormholes)) // all done!
		over_when_i_say_so = FALSE
		end()
		activeFor = end_when * 10
		return
	if(world.time > next_spawnwave)
		spawn_stuff()
	if(world.time > next_shift)
		shift_stuff()
	if(prob(25))
		var/list/wormies = wormholes.Copy()
		shuffle_inplace(wormies)
		var/problems = 10
		for(var/obj/effect/portal/wormhole/O in wormies)
			if(prob(80))
				O.spew_trash(1)
			else
				O.spew_loot(1)
			if(prob(problems))
				break
			problems += 10

/datum/round_event/wormholes/proc/spawn_stuff()
	var/round_phase = SSnarrative.get_round_phase()
	round_phase = clamp(round_phase, 1, 6)
	var/list/wiggles = SSratwiggle.FilterWiggleSpawners(round_phase)
	var/num2spawn = rand(1, ceil(round_phase * 2))
	for(var/i in 1 to num2spawn)
		var/datum/rw_spawner/spawner = pick_weight(wiggles)
		if(!spawner)
			break
		var/obj/effect/portal/wormhole/O = pick(wormholes)
		if(!O)
			break
		var/triesleft = 3
		pickemup:
		var/list/openturfz = orange(2, O)
		var/turf/hereem
		shuffle_inplace(openturfz)
		for(var/turf/open/floor/tof in openturfz)
			for(var/atom/thing as anything in tof)
				if(istype(thing, /obj/effect/portal))
					continue
				if(thing.density)
					continue
				hereem = tof
				goto yay
		if(!hereem)
			if(triesleft)
				triesleft--
				goto pickemup
			else
				continue
		yay:
		var/mob/living/basic/cmere = pick_weight(spawner.spawn_types)
		if(!ispath(cmere))
			continue
		cmere = new cmere(get_turf(hereem))
		new /obj/effect/temp_visual/tele_residual(get_turf(cmere))
		new /obj/effect/temp_visual/tele_swirl(get_turf(cmere))
		playsound(get_turf(cmere), 'modular_coyote/sounds/cool_stuff/goon_telesci.ogg', 50, FALSE)
	next_spawnwave = world.time + rand(spawnwave_cooldowns[round_phase][1], spawnwave_cooldowns[round_phase][2])

/datum/round_event/wormholes/proc/shift_stuff()
	var/round_phase = SSnarrative.get_round_phase()
	round_phase = clamp(round_phase, 1, 6)
	var/num2shift = rand(1, round_phase * 2)
	var/list/wermhoels = wormholes.Copy()
	shuffle_inplace(wermhoels)
	for(var/i in 1 to num2shift)
		if(!LAZYLEN(wermhoels))
			break
		var/obj/effect/portal/wormhole/O = LAZYACCESS(wermhoels, i)
		if(!O)
			continue
		// find somewhere in range to wander to
		var/turf/target_turf
		var/list/openturfz = orange(2, O)
		shuffle_inplace(openturfz)
		for(var/turf/open/floor/tof in openturfz)
			if(isopenturf(tof))
				target_turf = tof
				break
		if(target_turf)
			O.forceMove(target_turf)
			playsound(target_turf, SFX_PORTAL_CREATED, 20, TRUE, SILENCED_SOUND_EXTRARANGE)
	next_shift = world.time + rand(shift_cooldowns[round_phase][1], shift_cooldowns[round_phase][2])

/datum/round_event/wormholes/end()
	QDEL_LIST(wormholes)
	wormholes = null
	priority_announce(
		"\
		I am no longer detecting any bluespace wormholes within the station's maintenance areas. Well done, crew. \
		Be advised that the maintenance areas are likely filled with garbage and wild animals now. Fantastic. \n\n\
		-- Arlo-VI, Station Diagnostic Subpersona",
		"ARFS Astro-Environmental Update",
		'modular_coyote/sounds/notice/notice2_long.ogg',
		ANNOUNCEMENT_TYPE_PRIORITY,
		sender_override = "GekkerTec Intrasystem Monitoring System",
		has_important_message = TRUE,
	)


/// the portals!
/obj/effect/portal/wormhole
	name = "wormhole"
	desc = "It looks highly unstable; It could close at any moment."
	icon = 'icons/obj/anomaly.dmi'
	icon_state = "anom"
	mech_sized = TRUE
	light_on = FALSE
	wibbles = FALSE
	var/datum/round_event/wormholes/my_event
	var/obj/effect/portal/wormhole/my_linked
	var/hitpoints = 2
	var/die_timer

/obj/effect/portal/wormhole/Initialize(mapload, _creator, _lifespan = 0, obj/effect/portal/_linked, automatic_link = FALSE, turf/hard_target_override)
	. = ..()
	GLOB.all_wormholes += src

/obj/effect/portal/wormhole/Destroy()
	GLOB.all_wormholes -= src
	if(my_event)
		my_event.wormholes -= src
		my_event = null
	if(my_linked)
		my_linked.my_linked = null
		my_linked = null
	if(die_timer)
		deltimer(die_timer)
	. = ..()

/obj/effect/portal/wormhole/proc/link2event(datum/round_event/wormholes/E, round_phase)
	my_event = E
	if(!islist(my_event.wormholes))
		my_event.wormholes = list()
	my_event.wormholes += src
	var/min_time = 5 MINUTES * (round_phase / 2)
	var/max_time = 10 MINUTES * (round_phase / 2)
	die_timer = addtimer(CALLBACK(src, PROC_REF(timer_expire)), rand(min_time, max_time), TIMER_STOPPABLE)

// not neutralized or whatever, vanish and spread trash
/obj/effect/portal/wormhole/proc/timer_expire()
	do_sparks(1, FALSE, get_turf(src), null, /datum/effect_system/basic/spark_spread/quantum)
	spew_trash(1)
	if(prob(50))
		spew_loot(1)
	qdel(src)

/obj/effect/portal/wormhole/proc/defeated_expire()
	do_sparks(1, FALSE, get_turf(src), null, /datum/effect_system/basic/spark_spread/quantum)
	spew_trash(2)
	spew_loot(1)
	audible_message(span_red("[src] shudders ominously as it collapses!"))
	playsound(src, 'modular_coyote/sounds/effects/electroblast.ogg', 60, TRUE)
	qdel(src)

/obj/effect/portal/wormhole/proc/spew_trash(amount = 1)
	for(var/i in 1 to rand(1, 3))
		var/obj/item/spawned_item
		if(length(GLOB.one_of_a_kind_loot) && prob(0.1)) //1 in 1000
			spawned_item = pick_n_take(GLOB.one_of_a_kind_loot)
		else
			spawned_item = pick_weight_recursive(GLOB.trash_loot)
		spawned_item = new spawned_item(get_turf(src))
		var/turf/throw_at = get_offset_target_turf(src, rand(-5, 5), rand(-5, 5))
		spawned_item.safe_throw_at(throw_at, rand(2,4), rand(1,3), src, spin = TRUE)

/obj/effect/portal/wormhole/proc/spew_loot(amount = 1)
	for(var/i in 1 to amount)
		var/obj/item/spawned_item = pick_weight(GLOB.wormhole_loot)
		spawned_item = new spawned_item(get_turf(src))
		var/turf/throw_at = get_offset_target_turf(src, rand(-5, 5), rand(-5, 5))
		spawned_item.safe_throw_at(throw_at, rand(2,4), rand(1,3), src, spin = TRUE)

/obj/effect/portal/wormhole/proc/neutralized_expire()
	do_sparks(1, FALSE, get_turf(src), null, /datum/effect_system/basic/spark_spread/quantum)
	spew_loot(2)
	spew_trash(2)
	audible_message(span_green("[src] collapses peacefully as it is neutralized!"))
	playsound(src, 'modular_coyote/sounds/effects/zapblast.ogg', 60, TRUE)
	qdel(src)

GLOBAL_LIST_INIT(wormhole_loot, list(
	/obj/item/stack/sheet/mineral/abductor         = 25,
	/obj/item/stack/sheet/mineral/adamantine       = 30,
	/obj/item/stack/sheet/mineral/bananium         = 12,
	/obj/item/stack/sheet/mineral/coal             = 25,
	/obj/item/stack/sheet/mineral/diamond          = 25,
	/obj/item/stack/sheet/mineral/gold             = 100,
	/obj/item/stack/sheet/mineral/metal_hydrogen   = 30,
	/obj/item/stack/sheet/mineral/mythril          = 2,
	/obj/item/stack/sheet/mineral/plasma           = 100,
	/obj/item/stack/sheet/mineral/plastitanium     = 100,
	/obj/item/stack/sheet/mineral/runite           = 10,
	/obj/item/stack/sheet/mineral/sandbags         = 5,
	/obj/item/stack/sheet/mineral/sandstone        = 100,
	/obj/item/stack/sheet/mineral/silver           = 100,
	/obj/item/stack/sheet/mineral/snow             = 20,
	/obj/item/stack/sheet/mineral/titanium         = 100,
	/obj/item/stack/sheet/mineral/uranium          = 100,
	/obj/item/stack/sheet/mineral/zaukerite        = 5,
	/obj/item/stack/sheet/bone                     = 100,
	/obj/item/stack/sheet/bronze                   = 100,
	/obj/item/stack/sheet/cardboard                = 100,
	/obj/item/stack/sheet/cloth                    = 100,
	/obj/item/stack/sheet/cotton                   = 100,
	/obj/item/stack/sheet/durathread               = 100,
	/obj/item/stack/sheet/greatergem               = 2,
	/obj/item/stack/sheet/hauntium                 = 15,
	/obj/item/stack/sheet/iron                     = 200,
	/obj/item/stack/sheet/lessergem                = 2,
	/obj/item/stack/sheet/meat                     = 10,
	/obj/item/stack/sheet/paperframes              = 10,
	/obj/item/stack/sheet/pizza                    = 10,
	/obj/item/stack/sheet/plasteel                 = 100,
	/obj/item/stack/sheet/plastic                  = 50,
	/obj/item/stack/sheet/glass                    = 100,
	/obj/item/stack/sheet/plasmaglass              = 100,
	/obj/item/stack/sheet/plasmarglass             = 100,
	/obj/item/stack/sheet/plastitaniumglass        = 100,
	/obj/item/stack/sheet/rglass                   = 100,
	/obj/item/stack/sheet/titaniumglass            = 100,
))


/obj/effect/portal/wormhole/teleport(atom/movable/M, force = FALSE)
	if(iseffect(M)) //sparks don't teleport
		return
	if(M.anchored)
		if(!(ismecha(M) && mech_sized))
			return

	if(istype(M,/obj/item/anomaly_neutralizer))
		audible_message(span_green("[M] obliterates [src]... and whatever it was linked to!"))
		if(my_linked)
			my_linked.neutralized_expire()
		neutralized_expire()
		qdel(M)
		return

	var/problem = 10
	if(ismovable(M))
		update_linked()
		if(istype(M, /obj/item/raw_anomaly_core))
			var/obj/item/raw_anomaly_core/core = M
			var/obj/item/newcore = core.create_core(get_turf(M), TRUE, FALSE)
			M = newcore
			do_sparks(2, FALSE, get_turf(src))
			audible_message(span_green("[src] activates \the [newcore]!"))
			problem = 100

		if(my_linked)
			hard_target = get_turf(my_linked)
		else
			hard_target = get_turf(src)
		var/turf/start_turf = get_turf(M)
		if(do_teleport(M, hard_target, 1, null, null, channel = TELEPORT_CHANNEL_WORMHOLE, openonly = TRUE)) ///You will appear adjacent to the beacon
			playsound(start_turf, SFX_PORTAL_ENTER, 50, 1, SHORT_RANGE_SOUND_EXTRARANGE)
			playsound(hard_target, SFX_PORTAL_ENTER, 50, 1, SHORT_RANGE_SOUND_EXTRARANGE)
			if(ismob(M))
				problem += 25
				if(ishuman(M))
					problem += 25
			if(prob(problem))
				var/spew_loot_too = prob(problem)
				var/killotine = FALSE
				var/obj/effect/portal/wormhole/coolportal = src
				var/buttlooped = FALSE
				buttloop:
				coolportal.spew_trash(1)
				do_sparks(1, FALSE, get_turf(coolportal))
				if(spew_loot_too)
					coolportal.spew_loot(1)
				coolportal.hitpoints -= 1
				if(coolportal.hitpoints <= 0)
					killotine = TRUE
				else
					coolportal.audible_message(span_red("[src] shudders! Looks like whatever passed through the wormhole caused some damage to it!"))
				if(!buttlooped && my_linked)
					buttlooped = TRUE
					coolportal = my_linked
					goto buttloop
				if(killotine)
					if(my_linked)
						my_linked.defeated_expire()
					defeated_expire()

/obj/effect/portal/wormhole/proc/update_linked()
	if(my_linked) // check if its still valid...ish
		if(QDELETED(my_linked) || !isturf(get_turf(my_linked)))
			my_linked = null
			goto get_a_portal
		if(my_linked.my_linked != src) // are they-- c-cheating on us?
			my_linked = null
			goto get_a_portal
		return // got one!

	get_a_portal:
	var/list/portal_pool = list()
	if(my_event)
		portal_pool = my_event.wormholes.Copy()
	else
		portal_pool = GLOB.all_wormholes.Copy()
	portal_pool -= src
	if(!LAZYLEN(portal_pool))
		my_linked = src // shrug
		return
	shuffle_inplace(portal_pool)
	var/list/backups = list()
	for(var/obj/effect/portal/wormhole/P as anything in portal_pool)
		if(QDELETED(P) || !isturf(get_turf(P)))
			continue
		if(P.my_linked)
			backups += P
			continue
		my_linked = P
		my_linked.my_linked = src
		return
	// if we got here, all portals in the pool have my_linked set, try backups
	for(var/obj/effect/portal/wormhole/P as anything in backups)
		if(QDELETED(P) || !isturf(get_turf(P)))
			continue
		my_linked = P
		my_linked.my_linked = src
		return
	// if we got here, all backups are invalid, just link to self
	my_linked = src


