#define TALLY_CONNECTED "connected"
#define TALLY_SECURITY "security"
#define TALLY_MEDICAL "medical"
#define TALLY_ENGINEERING "engineering"

SUBSYSTEM_DEF(playercounter)
	name = "PlayerCounter"
	runlevels = RUNLEVEL_GAME
	flags = SS_BACKGROUND
	wait = 15 SECONDS
	var/list/tallie = list()

/datum/controller/subsystem/playercounter/Initialize()
	build_tally_list()
	. = ..()
	spawn(20 SECONDS)
		to_chat(world, span_boldnotice("Now tracking [LAZYLEN(tallie)] distinct player tallies!"))

/datum/controller/subsystem/playercounter/proc/build_tally_list()
	tallie = list()
	for(var/datum/player_tally/tally as anything in subtypesof(/datum/player_tally))
		tallie[tally::kind] = new tally()






/// checks...
/// all time number of players, ones online, ones currently bangin'
/// doesnt actually track who tho
/datum/player_tally
	var/kind = ""
	var/total = 0
	var/online = 0
	var/alive = 0
	var/dead = 0
	var/likely_banging = 0


