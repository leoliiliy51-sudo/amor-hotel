# 제작 계획

## 확정 사항 (2026-11-29)

| 항목 | 결정 |
|---|---|
| 외형 기준 | **시안 그림 우선** (텍스트 설정은 성격·말투 기준). 광대는 선화라 텍스트 설정대로 흑백·진홍 채색, 청록 한쪽 눈 유지 |
| 플랫폼 | PC(Windows/Linux) + Web(GitHub Pages) |
| 이미지 | 바르코(VARCO) 생성 → `tools/asset_pipeline/matte.py`로 배경 제거 |
| 사운드 | 일레븐랩스 — 크레딧 범위 안에서 제작, 충전(12/15 초기화) 후 추가 |
| 연출 레퍼런스 | 『마법소녀의 마녀재판』: 스프라이트는 거의 정지, 움직임은 카메라·레이어·UI·정적으로. **상황에 따라 표정이 바뀌는 연출 추가** |
| 엔진 | Godot 4.7.2 + Dialogic 2.0-alpha-20 고정 (알파 업데이트 때 세이브 호환이 깨질 수 있음) |

## 마일스톤

| 단계 | 내용 | 상태 |
|---|---|---|
| M0 | 레퍼런스 장면 분석 (Chrome 연결 필요), 결정 확정 | 진행 중 |
| M1 | 프로젝트 골격 · GameState · Dialogic · 3개 언어 · CI | **완료** — 프롤로그가 ko/en/ja 전 분기 자동 플레이 통과 |
| M2 | 기준 반신 스프라이트 5종 → 표정 확장 → 배경 | **완료** — 표정 39종 · 배경 8종 (바르코) |
| M3 | 텍스트창·선택지·시계 HUD·메뉴·전환·잠식 연출 (모션 프리뷰 영상 검수) | 진행 중 — 대사 밴드·카드 선택지·시계 HUD·후처리·자정 전환 완료 / 타이틀·세이브·백로그·설정 메뉴 남음 |
| M4 | 효과음·BGM·보이스 (일레븐랩스 크레딧 초기화 후) | 대기 |
| M5 | 버티컬 슬라이스: 프롤로그 + 공통 1밤 + 시계토끼 장면 + 엔딩 1종 | 대기 |
| M6 | 나머지 루트·CG·엔딩·갤러리 | 대기 |

## 상황별 표정 시스템

`scenes/portraits/amour_portrait.gd` 하나가 모든 캐릭터를 담당한다.

- **표정 크로스페이드**: 같은 캐릭터의 표정이 바뀌면 씬을 갈아끼우지 않고 0.22초 동안 교차 페이드한다.
- **리액션 동작**: 표정마다 `hop`(놀람·기쁨) · `shake`(분노) · `drop`(한숨·우울) · `lean`(장난) · `flash`(얀데레·광기)를 지정한다.
- **화자 강조**: 말하지 않는 캐릭터는 어둡게, 약간 뒤로 물러난다.
- **눈 깜빡임 / 입 움직임**: `<캐릭터>_<표정>_blink.webp`, `_talk.webp` 얼굴 레이어가 있으면 자동으로 쓴다. 입은 자기 대사가 나오는 동안에만 움직인다.
- **자동 반응**: 호감도가 오르면 해당 캐릭터가 hop 반응을 한다. (예정) 잠식도가 높으면 sweet가 순간 yandere로 번쩍 바뀌고, 05:30 이후에는 사장님이 worried, 선택지에서는 클로즈업.

| 캐릭터 | 표정 (기본 → 추가) |
|---|---|
| 시계토끼 | sweet, pout, cold, yandere → surprised, blush, teasing, worried |
| 제스터 | grin, laugh, blank, mad_smile → surprised, sulk, gentle, annoyed |
| 철갑 기사 | idle, guard, blush_turn, kneel → alert, tilt, downcast, resolve (자세·투구 틈 눈빛으로 표현) |
| 팬텀 (char_arthur) | grace, melancholy, muse, obsessed → surprised, cold_anger, tender, despair |
| 사장님 | lazy, sigh, harpy_wings → grin, serious, worried, surprised |

표정 이미지가 아직 없으면 기준 스프라이트로 대체되므로 시나리오는 지금부터 모든 표정 태그를 쓸 수 있다.

## 에셋 파이프라인

1. 바르코 `GenerateImage`(시안 참조, 3:4, 회색 단색 배경) → 후보 2장
2. 선택 → `EditImage`로 같은 포즈·구도에서 표정만 변경
3. `matte.py`: 테두리 플러드필 + 외곽선으로 둘러싸인 배경 구멍 + 배경에 번진 글로우 제거 → 소프트 알파 + 디프린지
4. `assets/characters/<id>/<id>_<표정>.webp` 저장 → `python3 tools/gen_characters.py`
