extends SceneTree
const Game = preload("res://game/game.gd")
const Evil = preload("res://sim/evil.gd")
const C = preload("res://sim/content.gd")
func _init():
	var a = OS.get_cmdline_user_args()
	for s in range(int(a[0]), int(a[1])):
		var sc = load("res://sim/script_builder.gd").dynamic({"seed": s, "forced": ["poisoner"], "name": "Probe"})
		var g = Game.new()
		g.detailed_logging = false
		g.new_case(s, int(a[2]), sc)
		var w = g.w
		var guard := 0
		var seen := 0
		while g.state != "over" and guard < 600:
			guard += 1
			var pre = {}
			if g.state == "night":
				var p = w.living_with_role("poisoner")
				var sec = w.case_script.secrets.duplicate()
				for n in w.living_good():
					var rd = C.role_def(n.role)
					var now_del = Evil.inferred_delusional(w, n)
					w.case_script.secrets.erase("marked")
					var old_del = Evil.inferred_delusional(w, n)
					w.case_script.secrets = sec.duplicate()
					var fn = C.ROLES.get(n.claimed_role, {}).get("first_night", false) and w.day >= 1
					pre[n.id] = {"role": n.role, "claim": n.claimed_role if n.claim_public else "", "idle": not Evil.gift_live_tonight(w, n), "used": Evil.gift_used_up(w, n), "del": now_del, "old_del": old_del,
						"live": rd != null and rd.gift_live_tonight(w, n) and n.secret_mod != "delusional", "against": not fn and n.info_log.any(func(e): return e["shared"] and Evil.info_implicates(w, e)),
						"pub": (Evil.intel_threat(p, n.id) - Evil.private_threat(p, n.id)) if p != null else 0.0}
			match g.state:
				"approach": g.command("decline")
				"day": g.command("wait")
				"meeting": g.command("done" if g.town_quiet else "wait")
				"talk": g.command("bye")
				"nomination": g.command("vote no" if w.meeting.pending.get("proceeded", false) else "hear")
				"night": g.command("sleep")
			if not pre.is_empty():
				var es = w.dlog.entries
				for i in range(seen, es.size()):
					var t: String = str(es[i].get("data", {}).get("topic", ""))
					if es[i]["type"] == "think" and t in ["kill_choice", "poison_choice"] and es[i]["data"].has("scores"):
						print("X %s" % JSON.stringify({"seed": s, "topic": t, "night": es[i]["day"], "chosen": es[i]["data"].get("chosen", ""), "scores": es[i]["data"]["scores"], "pre": pre}))
			seen = w.dlog.entries.size()
		print("G %d day %d %s" % [s, w.day, w.winner])
	quit()
