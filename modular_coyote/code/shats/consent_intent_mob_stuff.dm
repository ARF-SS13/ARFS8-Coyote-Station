/mob
	var/consent_intent = CONSENT_INTENT_ORANGE

/mob/proc/set_consent_intent(new_intent)
	if(!(new_intent in CONSENT_INTENTS))
		return
	consent_intent = new_intent

/mob/proc/get_consent_text(mob/examiner, list/examine_text, list/wc)
	if(!examiner)
		return
	if(!examine_text)
		return
	if(!wc)
		return
	if(isnull(consent_intent))
		return
	switch(consent_intent)
		if(CONSENT_INTENT_BLUE)
			examine_text += span_love("They gives off a vibe that they're open to erotic advances!")
		if(CONSENT_INTENT_GREEN)
			examine_text += span_info("They seem receptive to touching, but you should ask before getting too lewd.")
		if(CONSENT_INTENT_ORANGE)
			examine_text += span_engradio("They seem like they'd prefer you ask before touching, lewdly or casually.")
		if(CONSENT_INTENT_RED)
			examine_text += span_warning("They don't seem to want to be touched, lewdly or casually.")
		else
			examine_text += span_notice("They seem like they'd prefer you ask before touching, lewdly or casually.")
	examine_text += ""







