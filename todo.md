# FC 모듈 — 향후 작업 todo

## 완료된 사이클
- [x] α. 검색·필터 UI 노출 (다중 태그 칩 + 등록일 범위 picker)
- [x] β. AI 캐시·실패 UX 폴리시 (로딩 인디케이터 + 취소 고객 분기)
- [x] F. 음성 업로드 + AI 분석 (음성탭 영구 분석 + 접촉입력 옆 일회성 transcribe)
- [x] D. 일정관리 모듈 (2026-05-27)
  - FC_일정 DDL + Entity (@Nationalized 한글 컬럼)
  - CRUD API 6개 (격리 + 고객 미팅 customerId 본인 소유 검증)
  - 캘린더 월간/주간 fetched 데이터 연동, 사이드바 선택일 일정
  - 일정 추가/수정/삭제 모달 (등록 모달 재사용)
  - 고객 그리드 `todayContact='일정'` 자동 매핑 + AI 프롬프트 보강
  - 사이드바 "일정 관리" 뱃지 = 오늘 일정 개수 (라이트 주황 / 다크 var(--accent))
- [x] UX 폴리시 (다크 가시성, 모달 backdrop 차단, 메모 1초 throttle 자동저장, 일정 디폴트 '개인 일정')

---

## 다음 사이클 (추천 순서)

### 1. E. DB스토어 proxy 연동 (1~2일, 사용자 가치 ★)
- 백엔드: `module-200-rc-proxy/dbstore/` 신규 — root-common-back의 dbstore 호출 클라이언트
- 엔드포인트 `/api/v1/fc/dbstore/*` — 상품 목록 / 구매
- **구매 시 자동 FC_고객 등록** (출처='DB스토어', dbStoreItemId + 캠페인명)
- 프론트 `PlannerDbStore.tsx` mock 제거 → 실 API
- DB유형 코드 동기화 (현재 백/프 하드코딩)
- 시너지: 구매 → 자동 고객 등록 → 일정 / AI 추천 자동 연결

### 2. 운영·품질 보강 (반나절~1일, 안전 강화)
- 격리 회귀 스크립트(`scripts/test-customer-isolation.sh`) 확장
  - schedule 경로 추가 (GET/POST/PUT/DELETE + 다른 FC 토큰으로 접근 시 404 확인)
  - voice / voice-transcribe 경로 추가
- 엑셀 업로드/다운로드 회귀 자동화 (시드 → 양식 → 업로드 → 결과 검증)
- AI 호출량 / 토큰 모니터링 (CloudWatch 또는 단순 카운터)
- Gemini Tier 1 한도 도달 알림 임계치 설정

### 3. AI 음성 분석 고도화 (반나절)
- 동일 voice 재분석 시 이전 결과 audit-log
- 분석 진행률 표시 (현재 단순 spinner)
- 음성 분석 prompt 튜닝 (사용자 피드백 수집 후)

### 4. γ. 메모리·문서 보완
- 격리 회귀 스크립트 위치 메모리 기록
- B(AI 캐시) / C(필터) 동작 메모 보강
- 베타 환경 함정(timezone, JDBC unicode, @Nationalized) 추가 정리

---

## 후보 (보류, 우선순위 낮음)
- 다중 첨부 (현재 접촉이력 1개 파일만)
- 고객 활동 통계 카드 (월별 신규/계약/취소 등)
- 메가케어/차금차금 같은 DB유형별 영업 가이드 자동 표시
- 카카오톡/알림톡 직접 전송 (NCP SENS / 알림톡 기반, FC가 클릭만)
- 일정 멀티데이 / 반복 일정 지원
- 일정 알림 발송 (앱 push / SMS / 이메일)
