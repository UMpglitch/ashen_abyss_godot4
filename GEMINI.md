# 《일곱 번째 불씨 (The Seventh Ember)》 프로젝트 작업 규칙

## 1. 작업 완료 시 GitHub 자동 저장 (필수)
- `D:\ashen_abyss_godot4_starter\ashen_abyss_godot4` 프로젝트의 코드·에셋·설정 작업을 마치고 **스크립트 정적 검증(`errs=0`)이 통과한 직후**, 반드시 아래 명령으로 변경사항을 GitHub(`UMpglitch/ashen_abyss_godot4`, `main`)에 자동 커밋 및 푸시한다.
  - 실행 스크립트: `D:\ashen_abyss_godot4_starter\ashen_abyss_godot4\깃허브_자동저장.bat "<작업 요약 한 줄>"`
  - 또는 내장 Git(`%LOCALAPPDATA%\github-copilot-git-*\cmd\git.exe`)으로 `git add -A && git commit -m "<작업 요약>" && git push origin main` 실행
  - 커밋 전 `user.name=UMpglitch`, `user.email=UMpglitch@users.noreply.github.com` 유지
  - 푸시 실패(미로그인·오프라인 등) 시에는 로컬 커밋만 완료되었음을 사용자에게 짧게 알리고, `깃허브_자동저장.bat` 더블클릭으로 1회 인증하도록 안내한다.

## 2. Godot 4.7.2 엄격 타입 규칙
- 모든 변수·매개변수·반환값·반복문에 명시적 타입을 선언한다(`:=` 금지, Variant/Dictionary에서 꺼낼 때 명시적 캐스팅).
- 작업 완료 보고는 한국어로 간결하게 작성하고, 마지막 줄을 `작업완료 되었습니다.`로 마무리한다.
