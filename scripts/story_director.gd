extends RefCounted
class_name StoryDirector

# 《일곱 번째 불씨》 5대 챕터 시네마틱 스토리·대사·목표 관리 모듈 (world_controller.gd에서 분리)

static func get_tavern_chapter_script(cleared_stages: int, hname: String) -> Dictionary:
	if cleared_stages == 0:
		return {
			"id": "tavern_ch1",
			"beats": [
				{"speaker": "등불 기사 도란", "role": "선대 원정대의 생존자", "portrait": "doran", "col": Color(1.0, 0.86, 0.42),
					"text": "잘 오셨소, %s. 화산의 봉인이 무너진 뒤 살아 돌아온 건 나 혼자뿐이었소.\n이제 일곱 번째 불씨를 이어받을 영웅은 그대뿐이오." % hname},
				{"speaker": "정보상 섀도우", "role": "심연의 감시자", "portrait": "shadow", "col": Color(0.78, 0.62, 1.0),
					"text": "첫 번째 관문인 [황혼의 고블린 숲]을 '대군주 그롬'이 틀어쥐고 있네.\n채비를 마쳤다면 중앙의 푸른 심연 포탈로 바로 출격하게."},
				{"speaker": hname, "role": "일곱 번째 불씨의 계승자", "portrait": "hero", "col": Color(0.55, 0.94, 1.0),
					"text": "좋아. 다섯 군주를 차례로 꺾고 적룡왕 이그니스의 목을 치겠어.\n출격하자!"}
			]
		}
	if cleared_stages == 1:
		return {
			"id": "tavern_ch2",
			"beats": [
				{"speaker": "정보상 섀도우", "role": "심연의 감시자", "portrait": "shadow", "col": Color(0.78, 0.62, 1.0),
					"text": "대군주 그롬이 쓰러지면서 첫 번째 봉인이 풀렸군.\n이제 [CHAPTER II · 안개 낀 저주받은 묘지]로 향하는 길이 열렸네."},
				{"speaker": "등불 기사 도란", "role": "선대 원정대의 생존자", "portrait": "doran", "col": Color(1.0, 0.86, 0.42),
					"text": "묘지의 지배자 '리치 로드'는 망자의 저주를 뿌리오.\n대장간에서 전리품을 벼리고, 보급상에서 저주 내성을 챙겨가시오!"}
			]
		}
	if cleared_stages == 2:
		return {
			"id": "tavern_ch3",
			"beats": [
				{"speaker": "정보상 섀도우", "role": "심연의 감시자", "portrait": "shadow", "col": Color(0.78, 0.62, 1.0),
					"text": "리치 로드의 안개가 걷혔군... 하지만 진짜 지옥은 지금부터야.\n[CHAPTER III · 불타는 흑요석 성채]에서 심연의 다크로드가 기다리고 있네."},
				{"speaker": hname, "role": "일곱 번째 불씨의 계승자", "portrait": "hero", "col": Color(1.0, 0.58, 0.28),
					"text": "흑요석 성채의 불길쯤은 정면으로 뚫고 지나가겠어.\n포탈이 다음 관문으로 맞춰졌군. 곧바로 간다."}
			]
		}
	if cleared_stages == 3:
		return {
			"id": "tavern_ch4",
			"beats": [
				{"speaker": "등불 기사 도란", "role": "선대 원정대의 생존자", "portrait": "doran", "col": Color(0.55, 0.92, 1.0),
					"text": "다크로드마저 꺾다니... 정말 눈부신 기세오, %s!\n이제 남은 관문은 둘뿐. [CHAPTER IV · 설산의 얼어붙은 신전]으로 향할 차례요." % hname},
				{"speaker": "정보상 섀도우", "role": "심연의 감시자", "portrait": "shadow", "col": Color(0.78, 0.62, 1.0),
					"text": "신전의 수호자 '빙결 와이번'은 혹한의 브레스로 모든 걸 얼려버리지.\n빙결 내성과 스킬 트리([U])를 점검하고 출격하게."}
			]
		}
	if cleared_stages == 4:
		return {
			"id": "tavern_ch5",
			"beats": [
				{"speaker": "정보상 섀도우", "role": "심연의 감시자", "portrait": "shadow", "col": Color(1.0, 0.36, 0.24),
					"text": "네 개의 봉인이 모두 풀렸네. 화산 심장부가 붉게 맥동하고 있어.\n드디어 최종 결전 — [CHAPTER V · 적룡왕 이그니스]의 둥지일세."},
				{"speaker": "등불 기사 도란", "role": "선대 원정대의 생존자", "portrait": "doran", "col": Color(1.0, 0.86, 0.42),
					"text": "오백 년의 악몽을 끝낼 순간이 왔소.\n보스 방 앞에서 나를 부르면, 끝까지 그대 곁에서 등불을 밝히겠소!"}
			]
		}
	return {
		"id": "tavern_epilogue",
		"beats": [
			{"speaker": "등불 기사 도란", "role": "선대 원정대의 생존자", "portrait": "doran", "col": Color(1.0, 0.90, 0.50),
				"text": "해냈소, %s! 적룡왕 이그니스가 쓰러지고 대지에 여명이 돌아왔소.\n더 강한 시련을 원한다면 [서약의 비석]에서 잿빛 각성(NG+)에 도전해 보시오!" % hname}
		]
	}

static func get_boss_encounter_script(stage_idx: int, hname: String) -> Dictionary:
	var sid: String = "boss_intro_%d" % stage_idx
	match stage_idx:
		0:
			return {"id": sid, "beats": [
				{"speaker": "고블린 대군주 그롬", "role": "제1관문 · 숲의 약탈왕", "portrait": "boss_0", "col": Color(0.55, 0.96, 0.36),
					"text": "크하하! 또 불씨를 품은 애송이가 기어들어왔군!\n네 뼈로 내 대도끼를 장식해 주마!"},
				{"speaker": hname, "role": "일곱 번째 불씨의 계승자", "portrait": "hero", "col": Color(1.0, 0.88, 0.48),
					"text": "첫 번째 봉인을 여는 열쇠가 바로 네놈이군. 각오해라!"}
			]}
		1:
			return {"id": sid, "beats": [
				{"speaker": "마안군주 리치 로드", "role": "제2관문 · 망자의 지배자", "portrait": "boss_1", "col": Color(0.76, 0.46, 1.0),
					"text": "산 자의 불꽃은 이 안개 속에서 곧 꺼지리라...\n네 영혼도 내 망자 군단의 일부가 되어라!"},
				{"speaker": hname, "role": "일곱 번째 불씨의 계승자", "portrait": "hero", "col": Color(1.0, 0.88, 0.48),
					"text": "죽은 자들을 묶어 둔 저주, 내가 여기서 끊어내겠다!"}
			]}
		2:
			return {"id": sid, "beats": [
				{"speaker": "심연의 다크로드", "role": "제3관문 · 흑요석의 패왕", "portrait": "boss_2", "col": Color(1.0, 0.42, 0.24),
					"text": "용왕님의 성채에 발을 들인 대가는 잿더미뿐이다.\n내 흑요석 대검 앞에서 무릎을 꿇어라!"},
				{"speaker": hname, "role": "일곱 번째 불씨의 계승자", "portrait": "hero", "col": Color(1.0, 0.88, 0.48),
					"text": "무릎 꿇을 생각은 없다. 성채의 불길째로 베어 넘겨 주지!"}
			]}
		3:
			return {"id": sid, "beats": [
				{"speaker": "빙결 와이번", "role": "제4관문 · 설산의 폭군", "portrait": "boss_3", "col": Color(0.45, 0.92, 1.0),
					"text": "크아아악—! 화산으로 향하는 길은 영원한 빙하로 봉인되었다!\n네 뜨거운 불씨째로 얼려 주마!"},
				{"speaker": hname, "role": "일곱 번째 불씨의 계승자", "portrait": "hero", "col": Color(1.0, 0.88, 0.48),
					"text": "그 얼음 날개를 꺾고 화산 심장부로 나아가겠다!"}
			]}
		_:
			return {"id": sid, "beats": [
				{"speaker": "고대 적룡왕 이그니스", "role": "최종 군주 · 재앙의 화신", "portrait": "boss_4", "col": Color(1.0, 0.30, 0.18),
					"text": "오백 년 만에 찾아온 마지막 불씨여... 감히 내 둥지까지 닿았구나!\n세상을 삼킬 용암의 심판을 받아들여라!"},
				{"speaker": hname, "role": "일곱 번째 불씨의 계승자", "portrait": "hero", "col": Color(1.0, 0.92, 0.56),
					"text": "먼저 떠난 영웅들의 뜻을 이어받아 — 여기서 용의 시대를 끝낸다!"}
			]}

static func compute_objective(is_tavern: bool, is_dungeon: bool, boss_sample_mode: bool, stage_idx: int, cleared_stages: int, stage_title: String, boss_name: String, room: Dictionary, remaining_enemies: int) -> Dictionary:
	var roman_ch: Array[String] = ["I", "II", "III", "IV", "V"]
	var sidx: int = clampi(stage_idx, 0, 4)
	if boss_sample_mode:
		return {"chapter": "BOSS RUSH SAMPLE", "objective": "⚔ [%s] 정면 승부 돌파" % boss_name}
	if is_tavern:
		if cleared_stages >= 5:
			return {"chapter": "EPILOGUE · 여명의 귀환", "objective": "비석에서 NG+ 도전 또는 자유 원정"}
		return {
			"chapter": "CHAPTER %s · %s" % [roman_ch[sidx], stage_title.substr(4)],
			"objective": "푸른 포탈로 출격 → [%s] 토벌" % boss_name
		}
	if is_dungeon and not room.is_empty():
		var rtype: String = str(room.get("type", ""))
		if rtype == "boss":
			if bool(room.get("cleared", false)):
				return {"chapter": "CHAPTER %s 완료" % roman_ch[sidx], "objective": "불씨 핵 흡수 후 귀환 포탈로 복귀"}
			return {"chapter": "CHAPTER %s 결전" % roman_ch[sidx], "objective": "⚔ 군주 [%s] 격파!" % boss_name}
		if not bool(room.get("cleared", false)):
			return {"chapter": "CHAPTER %s 진행 중" % roman_ch[sidx], "objective": "구역 적 섬멸 (남은 적 %d)" % remaining_enemies}
		return {"chapter": "CHAPTER %s 탐험" % roman_ch[sidx], "objective": "동쪽 포탈을 따라 [%s]의 방으로" % boss_name}
	return {"chapter": "", "objective": ""}
