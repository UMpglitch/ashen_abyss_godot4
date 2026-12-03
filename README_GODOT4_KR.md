# 🐉 잿빛 심연의 봉인 (Ashen Abyss) — 0원 Godot 4 스타터 패키지

## 1. 무료 설치 및 실행 (비용 0원)
1. **Godot 4.3 이상** 공식 무료 버전 다운로드 (https://godotengine.org/download/)
2. 이 ZIP 파일의 압축을 PC에 풉니다.
3. Godot 4 프로젝트 매니저에서 **가져오기(Import)** → `project.godot` 선택 → 열기
4. `F5`를 누르면 `STAGE 1` OST(`Where the Owl Waits`)와 함께 플레이어 씬이 바로 실행됩니다!

## 2. 포함된 파일 구성
- `assets/audio/bgm/` — 직접 제작하신 6곡 풀버전 MP3 OST (`stage1_forest.mp3` ~ `boss_battle.mp3`)
- `assets/art/` — 타이틀 커버, 6대 영웅, 히든 영웅 2종, 드랍 장비 12종, 몬스터·보스 8종 픽셀 아트 시트
- `scripts/game_state.gd` — 8대 영웅·1·2·3 태세·5대 지역·자동 저장(`user://ashen_abyss_save.json`)
- `scripts/bgm_manager.gd` — 스테이지별/보스전 자동 BGM 전환 오토로드
- `scripts/player.gd` — WASD + 마우스 조준(좌클릭 Q / 우클릭 E / SHIFT 돌진 / 1·2·3 태세 전환)
- `scripts/loot_system.gd` — 5대 보스 전용 전설 장비 & PoE2 고유 특수 옵션
- `scripts/boss_ai.gd` — D&D2 아케이드 보스 2페이즈 광폭화 & 그로기(피해 1.5배) 기본 뼈대

## 3. 다음 작업 순서 (0원 무료 툴)
1. **LibreSprite(무료)**로 `assets/art/` 시트에서 캐릭터·보스·아이콘을 개별 투명 PNG로 자르기
2. `scenes/main.tscn`에 `TileMapLayer`로 5개 지역 배경 씬 추가
3. Godot 4 상단 **프로젝트 → 내보내기(Export)**로 Windows `.exe` 및 웹(HTML5) 빌드 후 **itch.io에 무료 배포**!
