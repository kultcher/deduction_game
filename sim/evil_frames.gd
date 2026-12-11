## Evil's frames (docs/design/two_frames.md; Michael, Dec 11): the people evil's story names as
## the Demon ("demon") and as a Minion ("minion"), and which frame each kind of lie goes to
## (section 3's table). The one place callers ask, so the Storyteller's evil-lean rules and evil's
## own lies agree (Quill and Beadle, Dec 11).
##
## Step 0: evil keeps one scapegoat today, so both frames are that scapegoat, and every caller
## that switches here changes nothing. Step 1 gives the Demon frame its own slot.
##
## A frame is someone living whom the town hasn't seen proven innocent (a Martyr's save, or a ward
## announced to have stopped the Demon's attack on them); otherwise "" (no frame). Reads only.
extends RefCounted

## Each lie kind and the frame it goes to. "either" goes to the frame that needs it more (step 1:
## the Minion frame until then); "neither" names no frame (the Gravedigger reads whoever was hanged).
const LIE_KINDS: Dictionary = {
	"murder_block_sighting": "demon",  # a sighting on the murder block, the planted one and rumours too
	"seer_yes": "demon",               # "one of these two reads as the Demon"
	"augur_hot": "demon",              # puts the Demon where the frame was
	"changeling_face": "demon",        # a walk past the victim's block looks like the killer's
	"archivist": "minion",             # names a Minion's role
	"leaving_home_sighting": "either", # anyone might walk at night
	"evil_unspecified": "either",      # Dowser, Magistrate, Hearthwitch: evil, not which kind
	"gravedigger": "neither",
}

## The Demon frame ("demon") or the Minion frame ("minion"), or "" if there is none.
static func frame(w, kind: String) -> String:
	if not kind in ["demon", "minion"]:
		push_warning("EvilFrames.frame: unknown kind %s" % kind)
		return ""
	var sg: String = str(w.evil_plan.get("scapegoat", ""))
	if sg == "" or not w.by_id.has(sg) or not w.by_id[sg].alive or proven_innocent(w, sg):
		return ""
	return sg

## The frame a lie of `lie_kind` goes to (section 3), or "" for none or an unknown kind.
static func frame_for(w, lie_kind: String) -> String:
	if not LIE_KINDS.has(lie_kind):
		push_warning("EvilFrames.frame_for: unknown lie kind %s" % lie_kind)
		return ""
	match str(LIE_KINDS[lie_kind]):
		"neither":
			return ""
		"either":
			return frame(w, "minion")
		var k:
			return frame(w, k)

## Proven innocent before the town: a Martyr's save, or a ward announced to have stopped the
## Demon's attack on them. As Evil.proven_innocent, kept here so this file stands alone.
static func proven_innocent(w, id: String) -> bool:
	return w.proven_good(id) or w.public_log.any(func(e): return e["kind"] == "ward_announced" and id in e["subjects"])
