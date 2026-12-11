/*
 * Lightweight DM profiler backed by rustg's named timers.
 *
 * Usage:
 *   DM_PROFILE_START("prefs/ui_static_data")
 *   ...code...
 *   DM_PROFILE_STOP("prefs/ui_static_data")
 *
 * Or time a single proc call and get its return value back:
 *   var/result = DM_PROFILE_CALL("prefs/build", build_thing(args))
 *
 * Each label keeps call count, total, min and max in microseconds.
 * Labels share one timer each, so the same label can't be nested or run concurrently across sleeps.
 * Compiled out entirely unless DM_PROFILER_ENABLED is defined (see code/__DEFINES/dm_profiler.dm).
 * When compiled in, results: Debug > "DM Profiler" admin verb, which also toggles recording at runtime.
 */

#ifdef DM_PROFILER_ENABLED

GLOBAL_LIST_EMPTY(dm_profiler_stats)
GLOBAL_VAR_INIT(dm_profiler_enabled, FALSE)

/proc/dm_profiler_start(label)
	if(!GLOB.dm_profiler_enabled)
		return
	rustg_time_reset(label)

/proc/dm_profiler_stop(label)
	if(!GLOB.dm_profiler_enabled)
		return
	var/elapsed = rustg_time_microseconds(label)
	var/list/stat = GLOB.dm_profiler_stats[label]
	if(!stat)
		stat = list("calls" = 0, "total" = 0, "min" = elapsed, "max" = elapsed)
		GLOB.dm_profiler_stats[label] = stat
	stat["calls"]++
	stat["total"] += elapsed
	stat["min"] = min(stat["min"], elapsed)
	stat["max"] = max(stat["max"], elapsed)
	return elapsed

/// Stops the timer for label and passes through the value that was timed
/proc/dm_profiler_stop_return(label, returned)
	dm_profiler_stop(label)
	return returned

/proc/dm_profiler_report()
	var/list/lines = list()
	lines += "DM Profiler ([GLOB.dm_profiler_enabled ? "ON" : "OFF"]) - times in ms"
	lines += "Label | Calls | Total | Avg | Min | Max"
	var/list/labels = sort_list(GLOB.dm_profiler_stats.Copy())
	for(var/label in labels)
		var/list/stat = GLOB.dm_profiler_stats[label]
		lines += "[label] | [stat["calls"]] | [round(stat["total"] / 1000, 0.01)] | [round(stat["total"] / stat["calls"] / 1000, 0.01)] | [round(stat["min"] / 1000, 0.01)] | [round(stat["max"] / 1000, 0.01)]"
	return lines.Join("\n")

ADMIN_VERB(dm_profiler, R_DEBUG, "DM Profiler", "Toggle, view or clear the DM proc profiler.", ADMIN_CATEGORY_DEBUG)
	var/choice = tgui_input_list(user, "DM profiler is [GLOB.dm_profiler_enabled ? "ON" : "OFF"].", "DM Profiler", list("Toggle", "View", "Clear"))
	switch(choice)
		if("Toggle")
			GLOB.dm_profiler_enabled = !GLOB.dm_profiler_enabled
			message_admins("[key_name_admin(user)] turned the DM profiler [GLOB.dm_profiler_enabled ? "on" : "off"].")
		if("View")
			user << browse("<pre>[html_encode(dm_profiler_report())]</pre>", "window=dm_profiler;size=700x500")
		if("Clear")
			GLOB.dm_profiler_stats.Cut()

#endif
