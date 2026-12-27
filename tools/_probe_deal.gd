extends SceneTree
const Game = preload("res://game/game.gd")
const ScriptBuilder = preload("res://sim/script_builder.gd")
func _init():
	for cell in [["demon", "maniac"]]:
		var c := {"n": 0, "demon": 0, "minion": 0, "scion_and_maniac_dealt": 0, "scion_on_script_with_maniac": 0, "minions_on_script": 0, "both_demons_script": 0, "minions": {}}
		for s in range(330000, 330060):
			var sc = ScriptBuilder.dynamic({"seed": s, "name": "Sweep #%d" % s, "experimental": []})
			if not cell[0] in sc.demons: sc.demons.append(cell[0])
			sc.forced = sc.forced.filter(func(r): return not r in sc.demons) + [cell[0]]
			if cell[1] != "":
				if not cell[1] in sc.minions: sc.minions.append(cell[1])
				for j in load("res://sim/script_def.gd").JINXES:
					if cell[1] in j.roles:
						sc.minions = sc.minions.filter(func(r): return r == cell[1] or not r in j.roles)
						sc.forced = sc.forced.filter(func(r): return r == cell[1] or not r in j.roles)
				sc.forced = sc.forced + [cell[1]]
			var g = Game.new()
			g.detailed_logging = false
			g.log_dir = "user://fm"
			g.new_case(s, 10, sc)
			var roles = g.w.npcs.map(func(n): return n.role)
			c.n += 1
			c.demon += 1 if cell[0] in roles else 0
			c.minion += 1 if cell[1] != "" and cell[1] in roles else 0
			c.scion_and_maniac_dealt += 1 if "scion" in roles and "maniac" in roles else 0
			c.scion_on_script_with_maniac += 1 if "scion" in g.w.case_script.minions and "maniac" in g.w.case_script.minions else 0
			c.minions_on_script += g.w.case_script.minions.size()
			c.both_demons_script += 1 if g.w.case_script.demons.size() > 1 else 0
			for r in roles:
				if load("res://sim/content.gd").is_minion(r): c.minions[r] = int(c.minions.get(r, 0)) + 1
		print("DEAL ", cell, " ", c)
	quit()
