/// the shuttle definer
/obj/docking_port/mobile/coyote_erp_shuttle
	name = "ARFS VixConnect Relay DCXXI"
	shuttle_id = "erp_shuttle"
	dir = WEST
	port_direction = SOUTH

	callTime = 10 SECONDS
	ignitionTime = 10 SECONDS
	rechargeTime = 10 SECONDS

/// the docking port to put at the station
/obj/docking_port/stationary/coyote_arrivals
	name = "ARFS VixConnect: Station"
	shuttle_id = "erp_shuttle"
	roundstart_template = /datum/map_template/shuttle/coyote_erp_link
	dwidth = 1
	height = 13
	width = 5

/// the docking port to put at the interlewd
/obj/docking_port/stationary/coyote_interlink
	name = "ARFS VixConnect: Site DCXXI"
	shuttle_id = "erp_shuttle_interlink"
	roundstart_template = null
	dwidth = 1
	height = 13
	width = 5

/// the computer put on the station
/obj/machinery/computer/shuttle/coyote_erp_console
	name = "ARFS VixConnect Ferry Terminal"
	desc = "The terminal used to control the VixConnect shuttle connecting the station and ARFS-SITE DCXXI, the designated safe zone where you can \
		get away from the station and socialize. It is a pretty long flight to and from, so keep that in mind!"
	shuttleId = "erp_shuttle"
	possible_destinations = "erp_shuttle;erp_shuttle_interlink"
	icon = 'modular_skyrat/modules/advanced_shuttles/icons/computer.dmi'
	icon_state = "computer_frame"
	icon_keyboard = "arrivals_key"
	icon_screen = "arrivals"
	light_color = COLOR_ORANGE_BROWN
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	connectable = FALSE //connecting_computer change: since icon_state is not a typical console, it cannot be connectable.
	no_destination_swap = TRUE
	// lockout_until = 20 MINUTES

/// the computer put on the interlink
/obj/machinery/computer/shuttle/coyote_erp_console/interlink
	lockout_until = 0

/*
*	MAP TEMPLATES
*/

/datum/map_template/shuttle/coyote_erp_link
	name = "ARFS VixConnect Relay DCXXI"
	prefix = "_maps/shuttles/coyote/"
	port_id = "erp_shuttle"
	suffix = "coyote"
	who_can_purchase = null

