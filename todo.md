# FC 모듈 — 향후 작업 todo

## 진행 중 (보험 청구 + 보고서 보관)

### 팩스 전송 (보험 청구)
- [x] FC_보험사번호 / FC_팩스전송이력 / FC_팩스전송_첨부 DDL + Entity/Repo/Service/Controller
- [x] PDFBox 3.x 병합 (이미지 → A4 PDF, 단일 PDF 합치기)
- [x] 비동기 처리(`CompletableFuture` + `TransactionTemplate`)로 PDF 병합 + 팝빌 호출
- [x] 프론트 PlannerClaimRequest / PlannerClaim / PlannerClaimInsurerNumbers 완성
- [x] 자동완성 고객 검색 + 미리보기 카드(이미지/PDF 직접 렌더) + 드롭존
- [x] **팝빌 SDK 통합** — `kr.co.linkhub:popbill-sdk:1.67.0`, SSM `/megalife/beta/popbill/*` 6키 (link-id, secret-key, corp-num=4878703466, user-id=sbt3466, webhook-key, test=true)
- [x] **FC별 발신번호 격리** — `FC_팩스_발신번호` 테이블, 본인 등록 → checkSenderNumber 검증 → 발송 시 본인 소유 검증. UI: STEP 카드 모달
- [x] **Webhook 수신 운영 표준** — `POST /api/v1/fc/popbill/webhook/fax`, X-API-Key 인증, 응답 포맷 `{"result":"OK"}` (팝빌 docs 일치). 빈 payload 검증 호출은 인증 우회
- [x] **인프라 운영 격상** — `https://api.sbt-root.com` ALB+HTTPS, ACM, SG 정리(8080 ALB만 허용, ALB 80/443 0.0.0.0/0), ALB health check 10s×2, access log → S3 `megalife-beta-alb-logs`
- [x] **Stale backup scheduler** — `FcFaxClaimStaleScheduler` 3분 간격, 5분~24h "전송중" row 50건 polling. webhook 미수신 케이스 복구
- [ ] 전체 청구 내역 상태 필터 칩 + 엑셀 다운로드 endpoint
- [ ] 청구 상세 페이지 `/planner/claim/{id}` 신규 (병합 PDF presigned URL 미리보기 + 원본 첨부 다운로드 + 재발송)
- [ ] 운영 전환 시: `secrets-fc.yml`/SSM 의 `popbill.test=false` 로 변경 (요금 발생 시작)

### AI 보험 분석 보고서 보관 (자산 데이터)
- [x] FC_보고서이력 DDL + Entity/Repo/Service/Controller (베타 RDS 적용)
- [x] 매칭 정책: customerId 우선 + (고객명+휴대전화 normalize) 보조 — `linkedById` 플래그로 매칭 방식 표시
- [x] 사주 완료(또는 15초 timeout) 후 1회만 ReportPreviewPanel 렌더 → 자동 저장 (3초 지연으로 PDFViewer 자리 잡은 뒤)
- [x] PlannerCustomerDetail 메모 카드 밑에 보고서 카드 (미리보기/다운로드/삭제 + presigned URL)
- [x] PlannerInsuranceDesign navigate state에 customerId + phone 추가
- [x] TreatmentPage `fontStyle: 'italic'` 제거 — Pretendard italic 미등록으로 react-pdf throw 원인이었음
- [x] **출력 항목 설정 패널** — 10개 INDEX 체크박스 + 전체 선택 + 예상 페이지/선택 개수 표시 (2026-06-09)
- [x] 진료/투약 INDEX 독립 분리 — 건강분석에서 빼서 별도 INDEX(treatment) 로 (활성 순서대로 인덱스 재배정)
- [x] 다운로드 버튼 페이지 헤더로 이동 + "보고서 생성하기" 텍스트 + create.svg 아이콘
- [x] PlannerInsuranceDesign 버튼 텍스트: "보고서 생성하기" → "보고서 미리보기"
- [x] useDeferredValue 적용 — 체크박스 즉시 반응, PDF 백그라운드 재생성
- [ ] **검증**: 출력 항목 토글 → 미리보기/PDF/목차 동기화 + 인덱스 재배정 동작 확인
- [ ] **검증**: 자동 보관(S3) 풀 버전 1회 저장 정책 유지 (패널 변경에 영향 없음)
- [ ] 보고서 종류 다양화 (현재 'AI보험분석' 고정) — 향후 다른 종류 보고서 추가 시 확장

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
