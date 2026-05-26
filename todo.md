# FC 모듈 — 향후 작업 todo

## 진행 중 / 직전 (이번 세션)
- [x] α. 검색·필터 UI 노출 (다중 태그 칩 + 등록일 범위 picker)
- [x] β. AI 캐시·실패 UX 폴리시 (로딩 인디케이터 + 취소 고객 분기)
- [x] F. 음성 업로드 + AI 분석 (음성탭 영구 분석 + 접촉입력 옆 일회성 transcribe)

## 다음 사이클 (고객관리 종료 후)

### D. 일정관리 모듈 ✅ 완료 (2026-05-27)
- [x] FC_일정 DDL + Entity (@Nationalized 한글 컬럼)
- [x] CRUD API 6개 (격리 + 고객 미팅 customerId 본인 소유 검증)
- [x] 캘린더 월간/주간 fetched 데이터 연동, 사이드바 선택일 일정
- [x] 일정 추가/수정/삭제 모달 (등록 모달 재사용)
- [x] 고객 그리드 `todayContact='일정'` 자동 매핑 + AI 프롬프트 보강
- [x] 사이드바 "일정 관리" 뱃지 = 오늘 일정 개수 (라이트 주황 / 다크 var(--accent))

### E. DB스토어 proxy 연동
- `module-200-rc-proxy/dbstore/` 신규 — root-common-back의 dbstore 호출 클라이언트
- `/api/v1/fc/dbstore/*` 엔드포인트 — 상품 목록·구매
- 구매 시 자동 `FC_고객` 생성 (출처=`DB스토어`, dbStoreItemId + 캠페인명)
- `PlannerDbStore.tsx` mock 제거 → 실 API
- DB유형 코드 동기화 (현재 백/프 하드코딩)

## 운영·품질

### γ. 메모리·문서 보완
- 격리 회귀 스크립트 위치(`scripts/test-customer-isolation.sh`) 메모리 기록
- B(AI 캐시)/C(필터) 동작 메모 보강
- 베타 환경 함정(timezone, JDBC unicode) 추가 정리

### 모니터링
- AI 호출량 / 토큰 사용량 추적 (CloudWatch 또는 단순 카운터)
- Gemini Tier 1 한도 도달 알림 임계치 설정

### 테스트 확장
- 격리 회귀 스크립트에 신규 필터(tags/registeredFrom-To/sort=최근접촉일순) 검증 추가
- 엑셀 업로드/다운로드 회귀 (시드 → 양식 → 업로드 → 결과 검증)

## 후보 (보류)
- 다중 첨부 (현재 접촉이력 1개 파일만)
- 고객 이력 활동 통계 카드
- 메가케어/차금차금 같은 DB유형별 영업 가이드 자동 표시
- 카카오톡/알림톡 직접 전송 (FC가 클릭만)
