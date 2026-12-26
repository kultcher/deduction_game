## Whether an evil soul's made-up reading happens to be true, for the sweep's watch counter only
## (Michael, Dec 20: "evil's made-up readings that come out true, per gift"; Quill's survey, Dec 18,
## docs/notes/smarter_evil_surveys.md section 1.6). Read-only: it reads the world and decides
## nothing, draws no roll and is never read by the simulation. Evil logs its verdict beside each
## fake_info entry (Evil._note_fake_truth) as a separate "fake_truth" log event.
extends RefCounted

const C = preload("res://sim/content.gd")


## {"truth": true/false, "chance": a random answer's chance of being true (-1: none)} for a gift
## with a plain truth test, judged against the world now; {} for any other gift, or when the
## reading's night is no longer the latest (the walkers it speaks of are gone). Alignments are
## today's: the sweep counts the verdict from when evil first made the reading, the night itself
## or the day after, so a later Revenant turn doesn't reach it (tools/sweep_record.gd).
static func judge(w, role: String, d: Dictionary, actor: String, night: int) -> Dictionary:
	match role:
		"dowser":
			var grp: Array = d.get("group", [])
			if grp.is_empty():
				return {}
			var evil: int = grp.filter(func(id): return w.by_id.has(id) and w.by_id[id].is_evil()).size()
			return {"truth": int(d.get("count", -1)) == evil, "chance": 1.0 / float(grp.size() + 1)}
		"diviner":
			var crowd: Array = d.get("group", [])
			if crowd.is_empty():
				return {}
			var minion: bool = crowd.any(func(id): return w.by_id.has(id) and C.role_def("diviner").is_minion_now(w, w.by_id[id]))
			return {"truth": bool(d.get("yes", false)) == minion, "chance": 0.5}
		"seer":
			var pair: Array = d.get("pair", [])
			if pair.is_empty():
				return {}
			var has_demon: bool = pair.any(func(id): return w.by_id.has(id) and C.is_demon(w.by_id[id].role))
			return {"truth": bool(d.get("yes", false)) == has_demon, "chance": 0.5}
		"gravedigger":
			var ex: String = str(d.get("executed", ""))
			if not w.by_id.has(ex):
				return {}
			return {"truth": str(d.get("role", "")) == w.by_id[ex].role, "chance": -1.0}
		"clerk", "archivist":
			var pair: Array = d.get("pair", [])
			if pair.is_empty():
				return {}
			return {"truth": pair.any(func(id): return w.by_id.has(id) and w.by_id[id].role == str(d.get("role", ""))), "chance": -1.0}
		"surveyor":
			var blk: String = str(d.get("block", ""))
			var res: Array = w.npcs.filter(func(m): return m.home_block == blk)
			if res.is_empty():
				return {}
			var same: bool = res.all(func(m): return m.is_evil() == res[0].is_evil())
			return {"truth": bool(d.get("same", false)) == same, "chance": 0.5}
		"lamplighter":
			if night != _latest_night(w):
				return {}
			var c: int = w.night_walkers.filter(func(wk): return wk["id"] != actor).size()
			return {"truth": int(d.get("count", -1)) == c, "chance": 1.0 / float(maxi(3, w.living().size() - 1) + 1)}
		"wakeman":
			if night != _latest_night(w):
				return {}
			# Asked by day too, when World.visible_walkers would speak of the night to come.
			var there: bool = not w.is_dark(night) and str(d.get("who", "")) in C.role_def("wakeman").faces_out(w, actor, str(d.get("block", "")))
			return {"truth": bool(d.get("out", false)) == there, "chance": 0.5}
		"nightwatch":
			if night != _latest_night(w):
				return {}
			var blk: String = str(d.get("block", ""))
			# The faces an unbroken watch would have reported, by Nightwatch.generate_reading's rules:
			# the Changeling's stolen face (its own at home), the watcher's own face left out (told apart from
			# the list; Michael, Dec 22), and a name at most twice (Codex on #1148).
			var real: Array = []
			for wk in (w.night_walkers if not w.is_dark(night) else []):
				if blk in wk.get("path", [wk["block"]]) and wk["id"] != actor:
					var shown: String = w.night_face_of(wk["id"], blk)
					if shown == actor:
						continue
					var face: String = shown
					if real.count(face) < 2:
						real.append(face)
			var said: Array = d.get("seen", []).duplicate()
			real.sort()
			said.sort()
			return {"truth": real == said, "chance": -1.0}
	return {}


## The latest night whose walkers World.night_walkers still holds: tonight during the night, last
## night by day (the list is reset only when the next night's movement starts).
static func _latest_night(w) -> int:
	return int(w.day) if int(w.phase) == C.NIGHT else int(w.day) - 1
