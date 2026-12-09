# 《일곱 번째 불씨 (The Seventh Ember)》 프로젝트 작업 규칙

## 1. GitHub 저장 규칙 (수동 요청 시에만 실행)
- 작업 완료 후 **자동으로 GitHub 커밋·푸시를 실행하지 않는다.**
- 사용자가 직접 GitHub 저장/업로드를 요청할 때만 아래 스크립트 또는 Git 명령으로 커밋 및 푸시한다.
  - 실행 스크립트: `D:\ashen_abyss_godot4_starter\ashen_abyss_godot4\깃허브_자동저장.bat "<작업 요약 한 줄>"`
  - 또는 내장 Git(`%LOCALAPPDATA%\github-copilot-git-*\cmd\git.exe`)으로 `git add -A && git commit -m "<작업 요약>" && git push origin main` 실행
  - 커밋 전 `user.name=UMpglitch`, `user.email=UMpglitch@users.noreply.github.com` 유지

## 2. Godot 4.7.2 엄격 타입 규칙
- 모든 변수·매개변수·반환값·반복문에 명시적 타입을 선언한다(`:=` 금지, Variant/Dictionary에서 꺼낼 때 명시적 캐스팅).
- 작업 완료 보고는 한국어로 간결하게 작성하고, 마지막 줄을 `작업완료 되었습니다.`로 마무리한다.
