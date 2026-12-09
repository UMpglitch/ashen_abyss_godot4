extends RefCounted
class_name DoranQuestDirector

# 《일곱 번째 불씨》 등불 기사 도란 3단계 서사 이벤트 & 일반 던전 구원 참전 이스터에그 모듈
# (다크소울 지크마이어·솔라 / 할로우 나이트 클로스 오마주)

static func get_stage_dialogue(stage_completed: int) -> Array[Dictionary]:
	match stage_completed:
		1:
			return [
				{
					"speaker": "등불 기사 도란",
					"role": "선대 원정대의 생존자",
					"portrait": "doran",
					"col": Color(1.0, 0.86, 0.42),
					"text": "하하하! 정말 큰일 날 뻔했소!\n등불 기름이 바닥나 꼼짝없이 포위당했지 뭐요. 덕분에 살았소!"
				},
				{
					"speaker": "등불 기사 도란",
					"role": "등불의 서약 (1/3 완료)",
					"portrait": "doran",
					"col": Color(1.0, 0.86, 0.42),
					"text": "이 앞 깊은 방 어딘가에 선대 원정대의 고대 화로가 남아 있을 것이오.\n거기서 다시 만나 불씨를 함께 되살립시다! (+60G · 물약 +1)"
				}
			]
		2:
			return [
				{
					"speaker": "등불 기사 도란",
					"role": "선대 원정대의 생존자",
					"portrait": "doran",
					"col": Color(1.0, 0.86, 0.42),
					"text": "오오... 이 따뜻한 황금빛을 보시오!\n식어버렸던 내 등불에 다시 태초의 불꽃이 타오르는구려!"
				},
				{
					"speaker": "등불 기사 도란",
					"role": "등불의 서약 (2/3 완료)",
					"portrait": "doran",
					"col": Color(1.0, 0.86, 0.42),
					"text": "이 은혜는 반드시 갚아야겠소.\n여명의 선술집으로 돌아오면, 자네에게 내 비장의 한 잔을 대접하겠소! (+100G · 최대체력 +15)"
				}
			]
		3:
			return [
				{
					"speaker": "등불 기사 도란",
					"role": "황금 등불의 맹우",
					"portrait": "doran",
					"col": Color(1.0, 0.90, 0.46),
					"text": "자, 잔을 높이 드시오! 먼저 떠난 전우들과, 아직 꺼지지 않은 우리의 불씨를 위하여!\n...크으, 역시 전우와 나누는 술이 세상에서 제일 달구려."
				},
				{
					"speaker": "등불 기사 도란",
					"role": "등불의 서약 완료 · 이스터에그 해금",
					"portrait": "doran",
					"col": Color(1.0, 0.90, 0.46),
					"text": "이제 자네가 심연 던전에서 위기에 처하거나 정예와 맞설 때,\n내 등불이 언제든 어둠을 가르고 자네 곁으로 달려가겠소! (최대 포션 +1 · 일반 던전 구원 참전 해금)"
				}
			]
		_:
			return []

static func get_tavern_chat(quest_stage: int) -> Array[Dictionary]:
	match quest_stage:
		0:
			return [{
				"speaker": "등불 기사 도란",
				"role": "선대 원정대의 생존자",
				"portrait": "doran",
				"col": Color(1.0, 0.86, 0.42),
				"text": "나도 곧 숲으로 먼저 정찰을 떠날 참이오.\n혹시 황혼의 숲 안에서 등불을 든 늙은 기사가 곤경에 처해 있거든, 잠깐만 손을 빌려주시게!"
			}]
		1:
			return [{
				"speaker": "등불 기사 도란",
				"role": "등불의 서약 (1/3 진행 중)",
				"portrait": "doran",
				"col": Color(1.0, 0.86, 0.42),
				"text": "숲에서 구해준 은혜는 잊지 않았소.\n더 깊은 방에 식어버린 고대 화로가 있더군... 다음 출격에서 함께 불씨를 지펴 봅시다!"
			}]
		_:
			return [{
				"speaker": "등불 기사 도란",
				"role": "황금 등불의 맹우 (서약 완료)",
				"portrait": "doran",
				"col": Color(1.0, 0.90, 0.46),
				"text": "걱정 말고 심연으로 떠나시오! 자네가 던전에서 싸울 때,\n내 황금 등불이 어둠 속에서 기꺼이 길을 밝히고 등을 지켜주겠소!"
			}]

static func get_rescue_battle_cry() -> String:
	var lines: Array[String] = [
		"하하하! 약조를 지키러 왔소! 등불 기사 도란, 참전하오!!",
		"어둠 속에서도 등불은 꺼지지 않소! 자네의 등은 내가 맡겠소!",
		"늦지 않았군! 자, 전우여 — 이 녀석들을 함께 날려버립시다!"
	]
	return lines[randi() % lines.size()]
