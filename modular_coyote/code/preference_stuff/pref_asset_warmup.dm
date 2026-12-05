/// Generates the heavy, non-early preferences menu assets during server init,
/// so the first player to open Setup Character doesn't pay for it on the spot.
SUBSYSTEM_DEF(pref_asset_warmup)
	name = "Pref Asset Warmup"
	flags = SS_NO_FIRE
	dependencies = list(
		/datum/controller/subsystem/events,
		/datum/controller/subsystem/dans_cool_prefs,
		/datum/controller/subsystem/job,
		/datum/controller/subsystem/processing/personalities,
		/datum/controller/subsystem/processing/quirks,
	)

/datum/controller/subsystem/pref_asset_warmup/Initialize()
	// get_asset_datum fully generates the asset and caches it in GLOB.asset_datums.
	// Legacy spritesheets only queue their icons on creation, so without this the
	// first get_asset_datum() (i.e. the first menu open) renders them all synchronously.
	var/static/list/warm_types = list(
		/datum/asset/json/preferences,
		/datum/asset/json/keybindings,
		/datum/asset/spritesheet/species,
		/datum/asset/spritesheet/antagonists,
		/datum/asset/spritesheet/languages,
	)
	for(var/asset_type in warm_types)
		get_asset_datum(asset_type)
		CHECK_TICK
	return SS_INIT_SUCCESS

/// Pushes the preferences menu assets to a client in the background, so the
/// blocking browse_queue_flush() when they first open the menu has nothing left to wait on.
/datum/prefs_holder/proc/preload_ui_assets()
	var/client/target = parent
	if(!istype(target))
		return
	var/time2giveup = world.time + 60 SECONDS
	while(!SSearly_assets.initialized)
		if(world.time > time2giveup)
			return
		stoplag(20)
	for(var/datum/asset/asset as anything in ui_assets(target.mob))
		if(QDELETED(target))
			return
		asset.send(target)
		stoplag(0)
