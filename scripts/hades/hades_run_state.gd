class_name HadesRunState
extends RefCounted

# ==============================================================================
# 《일곱 번째 불씨》 Hades Run & Meta State Manager
# - Persistent Meta Progression (Darkness, Mirror of Embers, Best Chamber, Clears)
# - Active Run State (Hero, HP, Death Defiances, Boons, Gold, Region/Chamber)
# - Clean Boon Stat Calculation (No DNF arcade clutter!)
# ==============================================================================

const SAVE_PATH: String = "user://hades_ember_save.json"

# Meta persistent fields
var darkness: int = 40
var runs_attempted: int = 0
var runs_cleared: int = 0
var best_chamber: int = 0
var selected_hero_id: String = "paladin"
var mirror_levels: Dictionary = {
	"vitality": 0,
	"death_defiance": 1,
	"reflex": 0,
	"sharp_edge": 0,
	"gold_pouch": 0
}

# Current run fields
var run_active: bool = false
var region_idx: int = 0
var chamber_in_region: int = 1
var total_chamber: int = 0
var gold: int = 0
var run_darkness_earned: int = 0
var kills_in_run: int = 0
var run_time_sec: float = 0.0

var hp: float = 115.0
var max_hp: float = 115.0
var death_defiances_left: int = 1
var death_defiances_max: int = 1

var wrath: float = 0.0 # 0..100
var max_wrath: float = 100.0

# Active Boons: Array of {"id", "patron", "slot", "name", "rarity", "rarity_name", "rarity_col", "level", "val", "unit", "desc"}
var boons: Array[Dictionary] = []

func load_meta() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var raw: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(raw)
	if not (parsed is Dictionary):
		return
	var d: Dictionary = parsed as Dictionary
	darkness = int(d.get("darkness", 40))
	runs_attempted = int(d.get("runs_attempted", 0))
	runs_cleared = int(d.get("runs_cleared", 0))
	best_chamber = int(d.get("best_chamber", 0))
	selected_hero_id = str(d.get("selected_hero_id", "paladin"))
	var ml: Variant = d.get("mirror_levels", {})
	if ml is Dictionary:
		var mld: Dictionary = ml as Dictionary
		for k_v: Variant in mirror_levels.keys():
			var k: String = str(k_v)
			if mld.has(k):
				mirror_levels[k] = int(mld[k])

func save_meta() -> void:
	var payload: Dictionary = {
		"darkness": darkness,
		"runs_attempted": runs_attempted,
		"runs_cleared": runs_cleared,
		"best_chamber": best_chamber,
		"selected_hero_id": selected_hero_id,
		"mirror_levels": mirror_levels
	}
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(payload, "\t"))
	f.close()

func get_mirror_level(upg_id: String) -> int:
	return int(mirror_levels.get(upg_id, 0))

func get_mirror_cost(upg: Dictionary) -> int:
	var lv: int = get_mirror_level(str(upg["id"]))
	return int(upg["base_cost"]) * (lv + 1)

func buy_mirror_upgrade(upg_id: String) -> bool:
	for upg: Dictionary in HadesData.get_mirror_upgrades():
		if str(upg["id"]) == upg_id:
			var lv: int = get_mirror_level(upg_id)
			if lv >= int(upg["max_lv"]):
				return false
			var cost: int = get_mirror_cost(upg)
			if darkness < cost:
				return false
			darkness -= cost
			mirror_levels[upg_id] = lv + 1
			save_meta()
			return true
	return false

func start_new_run() -> void:
	var hero: Dictionary = HadesData.get_hero(selected_hero_id)
	run_active = true
	runs_attempted += 1
	region_idx = 0
	chamber_in_region = 1
	total_chamber = 1
	gold = get_mirror_level("gold_pouch") * 40
	run_darkness_earned = 0
	kills_in_run = 0
	run_time_sec = 0.0
	boons.clear()

	max_hp = float(hero["hp"]) + float(get_mirror_level("vitality") * 15)
	hp = max_hp
	death_defiances_max = get_mirror_level("death_defiance")
	death_defiances_left = death_defiances_max
	wrath = 0.0
	save_meta()

func end_run(victory: bool) -> void:
	run_active = false
	if total_chamber > best_chamber:
		best_chamber = total_chamber
	if victory:
		runs_cleared += 1
		add_darkness(120)
	save_meta()

func add_darkness(amount: int) -> void:
	darkness += amount
	run_darkness_earned += amount

func get_max_dash_charges() -> int:
	return 2 + get_mirror_level("reflex")

func get_global_dmg_mult() -> float:
	return 1.0 + float(get_mirror_level("sharp_edge")) * 0.08

func get_slot_boon(slot_name: String) -> Dictionary:
	for b: Dictionary in boons:
		if str(b["slot"]) == slot_name:
			return b
	return {}

func has_boon(boon_id: String) -> bool:
	for b: Dictionary in boons:
		if str(b["id"]) == boon_id:
			return true
	return false

func get_boon(boon_id: String) -> Dictionary:
	for b: Dictionary in boons:
		if str(b["id"]) == boon_id:
			return b
	return {}

func get_boon_value(boon_id: String) -> float:
	var b: Dictionary = get_boon(boon_id)
	if b.is_empty():
		return 0.0
	return float(b["val"])

func compute_boon_val(base_val: float, rarity_mult: float, level: int) -> float:
	var lv_bonus: float = 1.0 + float(maxi(0, level - 1)) * 0.30
	return roundf(base_val * rarity_mult * lv_bonus)

func roll_boon_choices(patron_id: String, count: int = 3) -> Array[Dictionary]:
	var all_boons: Array[Dictionary] = HadesData.get_boons()
	var candidates: Array[Dictionary] = []
	for b: Dictionary in all_boons:
		if patron_id != "" and str(b["patron"]) != patron_id:
			continue
		if str(b["slot"]) == "passive" and has_boon(str(b["id"])):
			continue
		candidates.append(b)
	if candidates.is_empty():
		for b2: Dictionary in all_boons:
			if str(b2["slot"]) != "passive" or not has_boon(str(b2["id"])):
				candidates.append(b2)

	candidates.shuffle()
	var picks: Array[Dictionary] = []
	var used_slots: Dictionary = {}
	for b: Dictionary in candidates:
		if picks.size() >= count:
			break
		var sl: String = str(b["slot"])
		if sl != "passive" and used_slots.has(sl) and candidates.size() >= count:
			continue
		used_slots[sl] = true
		var rar: Dictionary = _roll_rarity()
		var val: float = compute_boon_val(float(b["base"]), float(rar["mult"]), 1)
		var replaces: String = ""
		if sl != "passive":
			var existing: Dictionary = get_slot_boon(sl)
			if not existing.is_empty():
				replaces = str(existing["name"])
		var card: Dictionary = {
			"id": str(b["id"]),
			"patron": str(b["patron"]),
			"slot": sl,
			"name": str(b["name"]),
			"base": float(b["base"]),
			"unit": str(b["unit"]),
			"rarity": str(rar["id"]),
			"rarity_name": str(rar["name"]),
			"rarity_mult": float(rar["mult"]),
			"rarity_col": rar["col"] as Color,
			"level": 1,
			"val": val,
			"desc": str(b["desc"]).replace("{val}", str(int(val))),
			"replaces": replaces
		}
		picks.append(card)
	return picks

func _roll_rarity() -> Dictionary:
	var roll: int = randi() % 100
	var acc: int = 0
	for r: Dictionary in HadesData.RARITIES:
		acc += int(r["weight"])
		if roll < acc:
			return r
	return HadesData.RARITIES[0]

func apply_boon_card(card: Dictionary) -> void:
	var sl: String = str(card["slot"])
	if sl != "passive":
		for i: int in range(boons.size() - 1, -1, -1):
			if str(boons[i]["slot"]) == sl:
				boons.remove_at(i)
	boons.append(card.duplicate(true))

func get_pom_upgrade_choices(count: int = 3) -> Array[Dictionary]:
	if boons.is_empty():
		return []
	var pool: Array[Dictionary] = []
	for b: Dictionary in boons:
		pool.append(b)
	pool.shuffle()
	var res: Array[Dictionary] = []
	for i: int in range(mini(count, pool.size())):
		var b: Dictionary = pool[i]
		var next_lv: int = int(b["level"]) + 1
		var next_val: float = compute_boon_val(float(b["base"]), float(b["rarity_mult"]), next_lv)
		res.append({
			"boon_id": str(b["id"]),
			"patron": str(b["patron"]),
			"name": str(b["name"]),
			"cur_lv": int(b["level"]),
			"next_lv": next_lv,
			"cur_val": int(float(b["val"])),
			"next_val": int(next_val),
			"unit": str(b["unit"]),
			"rarity_col": b["rarity_col"] as Color
		})
	return res

func upgrade_boon_level(boon_id: String) -> bool:
	for b: Dictionary in boons:
		if str(b["id"]) == boon_id:
			var next_lv: int = int(b["level"]) + 1
			b["level"] = next_lv
			var new_val: float = compute_boon_val(float(b["base"]), float(b["rarity_mult"]), next_lv)
			b["val"] = new_val
			var raw: Dictionary = HadesData.get_boon_by_id(boon_id)
			if not raw.is_empty():
				b["desc"] = str(raw["desc"]).replace("{val}", str(int(new_val)))
			return true
	return false

func heal(amount: float) -> float:
	var before: float = hp
	hp = minf(max_hp, hp + amount)
	return hp - before

func gain_max_hp(amount: float) -> void:
	max_hp += amount
	hp = minf(max_hp, hp + amount)

func take_damage(raw_dmg: float) -> Dictionary:
	# Returns {"dmg": float, "revived": bool, "dead": bool}
	var dr: float = get_boon_value("solaris_passive") / 100.0
	var final_dmg: float = maxf(1.0, roundf(raw_dmg * (1.0 - clampf(dr, 0.0, 0.50))))
	hp -= final_dmg
	wrath = minf(max_wrath, wrath + 9.0)
	if hp <= 0.0:
		if death_defiances_left > 0:
			death_defiances_left -= 1
			hp = roundf(max_hp * 0.50)
			return {"dmg": final_dmg, "revived": true, "dead": false}
		hp = 0.0
		return {"dmg": final_dmg, "revived": false, "dead": true}
	return {"dmg": final_dmg, "revived": false, "dead": false}

func get_current_region() -> Dictionary:
	var regs: Array[Dictionary] = HadesData.get_regions()
	return regs[clampi(region_idx, 0, regs.size() - 1)]

func is_boss_chamber() -> bool:
	var reg: Dictionary = get_current_region()
	return chamber_in_region >= int(reg["chambers"])

func is_pre_boss_shop_chamber() -> bool:
	var reg: Dictionary = get_current_region()
	return chamber_in_region == int(reg["chambers"]) - 1

func advance_chamber() -> bool:
	# Returns true if run is completely cleared (defeated Region 5 Boss)
	var regs: Array[Dictionary] = HadesData.get_regions()
	var reg: Dictionary = regs[clampi(region_idx, 0, regs.size() - 1)]
	if chamber_in_region < int(reg["chambers"]):
		chamber_in_region += 1
		total_chamber += 1
		return false
	if region_idx + 1 < regs.size():
		region_idx += 1
		chamber_in_region = 1
		total_chamber += 1
		return false
	return true
