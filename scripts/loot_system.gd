extends Node

const UNIQUE_AFFIXES: Array[Dictionary] = [
	{"key": "dash_fire", "name": "화염 발자국(대시 시 화염 폭발)"},
	{"key": "crit_bolt", "name": "뇌전 격발(치명타 시 연쇄 번개)"},
	{"key": "kill_nova", "name": "영혼 폭발(처치 시 암흑 광역)"},
	{"key": "low_shield", "name": "불굴의 성막(피격 시 무적 발동)"},
	{"key": "beam_cd", "name": "시간 가속(치명타 시 Q/E 쿨감)"}
]

const BOSS_UNIQUES: Array[Dictionary] = [
	{"slot": "weapon", "name": "[보스전설] 그롬의 대군주 전쟁도끼", "atk": 34, "crit": 16, "affix": "dash_fire"},
	{"slot": "relic", "name": "[보스전설] 비홀더의 마안 수정", "atk": 28, "crit": 20, "affix": "crit_bolt"},
	{"slot": "armor", "name": "[보스전설] 흑기사의 칠흑 판금", "hp": 140, "def": 18, "affix": "low_shield"},
	{"slot": "ring", "name": "[보스전설] 프로스트 와이번 서리반지", "spd": 34, "crit": 24, "affix": "beam_cd"},
	{"slot": "relic", "name": "[최종전설] 적룡왕 이그니스의 심장", "atk": 52, "hp": 160, "affix": "kill_nova"}
]

func roll_boss_unique(stage_index: int) -> Dictionary:
	var idx: int = posmod(stage_index, BOSS_UNIQUES.size())
	return BOSS_UNIQUES[idx].duplicate(true)
