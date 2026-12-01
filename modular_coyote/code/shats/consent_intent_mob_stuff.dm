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
			examine_text += span_love("[wc["t_He"]] seems open for whatever!")
		if(CONSENT_INTENT_GREEN)
			examine_text += span_info("[wc["t_He"]] seems receptive and agreeable.")
		if(CONSENT_INTENT_ORANGE)
			examine_text += span_warning("[wc["t_He"]] would prefer asking before any advances are made.")
		if(CONSENT_INTENT_RED)
			examine_text += span_danger("[wc["t_He"]] is not interested and does not consent to any advances.")
		else
			examine_text += span_notice("[wc["t_He"]] has an undefined consent intent, so uh, probably ask them first.")








