# FC 모듈 — 향후 작업 todo

> **다음 세션 시작 시 읽기 순서**:
> 1. 이 파일 — 무엇이 남았고 무엇을 먼저 할지
> 2. `module-100-fc/CLAUDE.md` — FC 모듈 전체 구조/규약
> 3. 관련 메모리 파일 — 각 작업 항목에 `📖` 로 표시
>
> **현재 진행 중 사이클**: 사주풀이 Phase A~D 완료 + 1차 폴리시 라운드 (2026-06-15). 다음은
> 사용자 PDF 시각 확인 → 다른 케이스 동작 확인 → 보류 정리 → 운영 보강 순서.

---

## 🔥 PRIORITY 1 — 사주풀이 검증·디자인 폴리시 (진행 중)

사용자가 베타 PDF 미리보기 직접 보면서 손볼 부분 식별하는 단계.

### 1차 폴리시 라운드 ✅ (2026-06-15)
- [x] 페이지 ③ / ④ 분리 (`SajuIdiomsPage` 안에 두 Page) — ③ 사자성어 5 + 음양오행 100분위 분석(일간/사주균형/희신 3-card), ④ 시각화 + 음양 비율 + 코칭
- [x] 본괘 풀이 / 토정비결 종합 코멘트 **정확히 3문장 제한** 프롬프트 (`SajuPromptBuilder.buildTojeong`)
- [x] 본괘 카드 디바이더 → CustomerStrip 스타일 (`bgSecondary` + 얇은 세로선)
- [x] 토정비결 12개월 표 헤더 "사자성어" → "사자(四字) 운세", 길흉 왼쪽 정렬, 평길 노란/머스타드 (#D9A82E)
- [x] 사자성어 application 정확히 2문장
- [x] 종합 코멘트 상단 배치, intro banner 제거
- [x] 베타 배포 + 실 호출 검증 (mainGwaInterpretation/overallComment 3문장 OK, 4기둥/한자 OK)

### 잔여
- [ ] 사용자 시각 확인 (브라우저에서 본괘 디바이더 톤 / 페이지 ③·④ 분리 / 3문장 끝나는지)
- [ ] 다른 고객(생일·시주 다른 케이스) 으로 사주풀이 동작 확인 (예: 시주 미상, 음력 입력, 양력 경계 입춘 2/4 전후)
- [ ] 자동 보관 PDF 가 새 사주풀이 **4 Page** 모두 포함하는지 확인

### 보고서 출력 — 기존 골격 검증
**위치**: `megalife-front/src/pages/fc/PlannerInsuranceReport.tsx` + `components/fc/insurance_report/`
**📖 메모리**: `reference_fc_insurance_report_flow.md`, `reference_fc_report_archive_flow.md`, `feedback_pdf_no_italic.md`

골격 검증 항목:
- [ ] **출력 항목 토글 동작** — 체크 해제 → 미리보기/다운로드 PDF/목차에서 해당 INDEX 사라지고 인덱스 재배정 (`Report.tsx` 의 `ALL_SECTION_KEYS` + `SECTION_LABELS` 가 단일 진실 소스)
- [ ] **진료/투약 INDEX** — 데이터 없을 때 자동 생략 (`report.treatments.length > 0`)
- [ ] **자동 보관(S3) 풀 버전 정책** — 패널 토글과 무관하게 항상 풀 INDEX 로 저장
- [ ] **useDeferredValue** — 체크박스 즉시 반응 + PDF 백그라운드 재생성 체감

### 사주풀이 Phase A~D ✅ (2026-06-15 완료)
**위치**: `module-100-fc/src/main/java/.../service/Saju*` (Calculator/PromptBuilder/Service) + `megalife-front/src/components/fc/insurance_report/Saju*Page.tsx`
**핵심 파일**:
- 백엔드 산출: `SajuPillarCalculator` (60갑자), `SajuFiveElementCalculator` (오행 100분위), `TojeongCalculator` + `KoreanLunarConverter` (토정비결 본괘 + 양→음력)
- 백엔드 AI: `SajuPromptBuilder.{build, buildTojeong, buildIdiomsAndYinyang}`, `SajuService` (3-way CompletableFuture 병렬)
- 프론트 페이지 4종: `SajuPage` (①), `SajuTojeongPage` (②), `SajuIdiomsPage` (③+④, 한 컴포넌트에 두 Page)

- [x] Phase A: 페이지 ① 종합운세 (4기둥 deterministic + 4구역 + 월별 12개월)
- [x] Phase B: 페이지 ④ 오행 100분위 (deterministic 분위 + 음양 + 코칭) — 이후 페이지 ③에 통합
- [x] Phase C: 페이지 ② 토정비결 (deterministic 본괘 + AI 본괘명/12개월 표/종합 코멘트, 옵션 B 폴백)
- [x] Phase D: 페이지 ③ 사자성어 5 + 음양오행 3-card / ④ 시각화 + 음양 비율 + 코칭 (한 컴포넌트 두 Page)
- [x] NanumGothic 폰트 vendor (한자 글리프 — KS X 1001 한자 커버)
- [x] Gemini pro 전용 + 3-way 병렬 호출 (응답 시간 35~40s, frontend timeout 120s)
- [x] 토정비결 종합 코멘트 상단 배치, intro banner 제거
- [x] 본괘 풀이 / 종합 코멘트 정확히 3문장 제한 프롬프트
- [x] 본괘 카드 디바이더 CustomerStrip 스타일
- [-] 144괘 정통 lookup table — 사용자 결정 "옵션 B 폴백 (AI 매칭)으로 유지"

### 운영 전환 (팝빌 test → live) — 별도 진행
**위치**: `secrets-fc.yml` + SSM `/megalife/beta/popbill/test`
**📖 메모리**: `reference_fc_popbill_fax_flow.md`

- [ ] `popbill.test=false` 로 변경 — 운영 발신 시작, 요금 발생. 사용자 결정 필요한 시점에만 진행

---

## 📝 PRIORITY 2 — 보류 항목 정리 (1번 끝난 후 진행 예정)

- [ ] 다중 첨부 — 현재 접촉이력 1개 파일만
- [ ] 고객 활동 통계 카드 (월별 신규/계약/취소 등)
- [ ] 메가케어/차금차금 같은 DB유형별 영업 가이드 자동 표시
- [ ] 카카오톡/알림톡 직접 전송 (NCP SENS / 알림톡 기반, FC가 클릭만)
- [ ] 일정 멀티데이 / 반복 일정 지원
- [ ] 일정 알림 발송 (앱 push / SMS / 이메일)
- [ ] 보고서 종류 다양화 (현재 'AI보험분석' 고정) — 다른 종류 보고서 추가 시 확장

---

## 🛠️ PRIORITY 3 — 운영·품질 보강 (PRIORITY 2 후)

### E. DB스토어 proxy 연동 ✅ (2026-06-12 마무리)
**위치**: `module-200-rc-proxy/dbstore/`, `megalife-front/src/pages/fc/PlannerDbStore.tsx`
**📖 메모리**: `reference_fc_db_purchase_pool.md`

- [x] 백엔드: `module-200-rc-proxy/dbstore/` — root-common-back 의 dbstore 호출 클라이언트 (`RootCommonDbStoreClient`)
- [x] 엔드포인트 `/api/v1/fc/dbstore/stock-count` — 잔여 카운트만 노출 (예약/구매는 결제 흐름 내부)
- [x] **구매 시 자동 FC_고객 등록** (`insertCustomerFromLead`, 출처='DB스토어')
- [x] DB유형 코드 12종 동기화 (slugToDbTypeCode + rootcommon db유형 테이블)
- [x] E-1: 신규 7종 DB 유형 시드 (hobby/military/business/lifecycle/civic/kids/finance, 각 50건)
- [x] E-2: `PlannerDbStore.tsx` mock 제거 → 실 stockCount API + 잔여/품절 prefix
- [x] E-3: EDU_PURCHASE 흐름 검증 (prepare/payPointOnly/confirm/abandon + 중복 차단 409)
- [x] 시너지: 구매 → 자동 고객 등록 → 일정 / AI 추천 자동 연결

### F. 운영·품질 보강 (반나절~1일, 안전 강화)
**위치**: `scripts/test-customer-isolation.sh` 등

- [ ] **격리 회귀 스크립트 확장** (`scripts/test-customer-isolation.sh`)
  - schedule 경로 추가 (GET/POST/PUT/DELETE + 다른 FC 토큰으로 접근 시 404 확인)
  - voice / voice-transcribe 경로 추가
- [ ] **엑셀 회귀 자동화** — 시드 → 양식 → 업로드 → 결과 검증
- [ ] **AI 호출량 / 토큰 모니터링** — CloudWatch 또는 단순 카운터
- [ ] **Gemini Tier 1 한도 알림** — 임계치 설정

### 메모리·문서 보완
- [ ] 격리 회귀 스크립트 위치 메모리 기록
- [ ] B(AI 캐시) / C(필터) 동작 메모 보강
- [ ] 베타 환경 함정 통합 정리 (timezone, JDBC unicode, @Nationalized, ALB target health)

---

## ✅ PRIORITY 4 — 완료된 사이클 (참조용)

### E. DB스토어 proxy 연동 ✅ (2026-06-12)
- E-1: 신규 7종 DB 유형 시드
- E-2: PlannerDbStore mock → 실 stockCount API + 잔여/품절 prefix
- E-3: EDU_PURCHASE 흐름 검증

### G. AI 음성 분석 고도화 ✅ (2026-06-12)
- 분석 진행률 표시 — lazy async + 3s 폴링 + 단계 chip + 경과 시간 카운터
- audit-log / 프롬프트 튜닝은 보류 (사용자 결정)

---

## ✅ 완료된 사이클 (2026-06-11 ~ 2026-06-12)

### A. 전체 청구 내역 보강 (PlannerClaim)
- [x] 상태 필터 칩 (전체/성공/실패/대기/전송중) — Repository `search()` + status 파라미터, statusKor 정확 일치
- [x] 엑셀 다운로드 endpoint (`GET /fax-claims/excel?keyword=&status=`) — SXSSF 9컬럼 + UTF-8 파일명
- [x] 페이지 통합 — title "청구 & 검토 이력", 상위 탭 (팩스 전송 이력 / 검토 이력)
- [x] 사이드바 라벨 갱신 — "팩스 전송" → "보험 청구 & 검토", "전체 청구 내역" → "청구 & 검토 이력"

### B. 청구 상세 페이지 (대신 모달로 진행)
- [x] 행 클릭 → `FaxDetailModal` (FcModal 표준 size=lg) — 상태/페이지수/완료일시 row, 기본 정보 dl, 첨부 view+download
- [x] `getOne` 응답을 `FaxClaimDetail` 로 확장 (발신번호/실패사유/완료일시 + attachments[])
- [x] 첨부 presigned URL — `GET /fax-claims/attachments/{id}/{download-url,view-url}` 신규 (10분 TTL)
- [x] 관리 컬럼 stopPropagation 으로 삭제 ↔ row click 분리
- [ ] 별도 상세 페이지 (`/planner/claim/{id}`) — 모달로 충분해서 우선 보류

### C. 청구 검토 (AI 보험금 청구 가능성 분석) — 신규 도메인
- [x] `FC_청구검토` + `FC_청구검토_첨부` 테이블 + DDL (베타 적용 완료)
- [x] `GeminiClient.generateWithMultipleMediaPro()` — pro 전용 + flash 폴백 없음 + temperature 0.25
- [x] `FcClaimReviewService.analyze()` — multipart → Gemini → JSON 파싱 → DB 저장 + S3 업로드
- [x] verdict 백엔드 강제 산정 (65/35 컷, 보수안)
- [x] 프롬프트 [문장 작성 규칙] 2개 (이모지 금지 + 구체 인용 강제). 이전 8개에서 축소
- [x] 첨부 view/download presigned URL endpoint
- [x] 프론트 `PlannerClaimRequest` 청구 검토 탭 (`ClaimReviewPanel`) — 드롭존 2개 + situation textarea + 결과 카드
- [x] 검토 이력 탭 + 행 클릭 → `ReviewDetailModal` (FcModal 표준) — 문의/답변 라벨 분리 + 청구상황/첨부/판정/4 근거 카드/권장 보완 + 카드별 "복사" 버튼
- [x] "이 상황 다시 분석" → navigate state 로 PlannerClaimRequest 청구 검토 탭 + situation pre-fill

### 폴리시·인프라
- [x] `application.yml` 공통 multipart 한도 (200MB/500MB) — 로컬 dev 프로필 413 회피
- [x] 신규 메모리 `reference_fc_claim_review.md`
- [x] `reference_fc_fax_claim_flow.md` 갱신 (사이드바 라벨 / API / 상세 모달)
- [x] 사이드바/페이지 title "청구 & 검토 이력" → "전체 이력" + breadcrumb 정리
- [x] 발송본(병합 PDF) presigned URL endpoint (download/view) + FaxDetailModal 카드 추가 — 분쟁/감사 대응
- [x] 재발송 / webhook 전환 항목 todo 에서 제거 (재발송은 라이브 후 패턴 보고 결정, webhook+stale backup 이미 운영 중)

### 다음 사이클 진행 순서 (확정)
**~~E~~ → G → C → 보류 → F** (E 2026-06-12 완료)
- ~~E: DB 스토어 root-common proxy~~ ✅ 완료
- G: AI 음성 분석 고도화
- C: AI 보험 분석 보고서 출력 검증
- 보류 항목 정리 (보고서 종류 2종 분기 등)
- F: 운영·품질 보강 (마지막에 일괄)

---

## ✅ 완료 — E 프로젝트 (DB 스토어 풀 연동, 2026-06-12)

### E-1. 신규 7종 DB 유형 시드
- [x] `db유형` 테이블 INSERT — hobby/military/business/lifecycle/civic/kids/finance (정렬순서 60~120)
- [x] `db유형매칭` 키워드 7개 등록 — 메타 캠페인 자동 분류용
- [x] `db스토어상품` 350건 시드 (7종 × 50건, 17개 시/도 분포)
- [x] `/api/v1/dbstore/stock-count` 12종 검증 — 모두 50 반환

### E-2. PlannerDbStore 실 API 연동
- [x] mock `timeAgo` 제거 — `stockCount` API 12종 병렬 호출
- [x] 잔여 prefix: `잔여 N건` / `품절` / `잔여 확인 중` / `잔여 정보 없음`
- [x] 품절 카드 disabled + dim (FEATURED/grid/list 3종 동일 처리)
- [x] CSS — `fcd-card--soldout`, `fcd-featured--soldout`, `fcd-listitem--soldout`, `fcd-featured-stock`, `fcd-featured-badge--soldout`

### E-3. EDU_PURCHASE 흐름 검증
- [x] prepare (Toss): productId 검증 + 중복 차단 (FC_교육구매 UNIQUE) + 카탈로그 메타 스냅샷
- [x] payPointOnly (토스 우회 100% 포인트): 동일 검증 + 단일 트랜잭션 처리
- [x] confirm → applyPostPaid → applyEduPurchase: FC_교육구매 INSERT
- [x] abandon (DELETE `/{orderId}/abandon`): READY+paymentKey NULL DELETE, 풀 release 불필요
- [x] 취소 정책: POINT_CHARGE만 허용, EDU 환불 거절 (수강권 즉시 노출 정책)
- [x] 청소 스케줄러: DB_PURCHASE와 동일 (15분 stale READY DELETE)
- [x] 실증: fc-test1 + productId=8 + 14900P → 라이센스 INSERT 성공 → 중복 호출 409 → abandon 정상 (테스트 후 DB 원복)

---

## ✅ 완료된 사이클 (2026-06-10)

### FC UI 폴리시 + DB 스토어 디자인
- [x] DB 스토어 — 디자인 레퍼런스 PNG 12종 적용 (charge/megacare/daiku/refund/fingerprint + 신규 7종 hobby/military/business/lifecycle/civic/kids/finance)
- [x] DB 스토어 — FEATURED 카드 3종 배경 이미지 + 좌측 톤 그라데이션 오버레이 + 우측 일러스트 숨김
- [x] DB 스토어 — `PRODUCTS` 5→12 확장, more-card 제거, 3열 4행 그리드
- [x] `PlannerDbProductDetail.PRODUCT_DETAILS` 신규 7종 placeholder 추가
- [x] `FcDbStoreController.slugToDbTypeCode` 신규 7종 한글 매핑
- [x] 고객 상세 — "보고서" 탭 추가 (음성분석 옆), `CustomerReportsCard` 탭 내부로 이동
- [x] 보고서 카드 — PDF 아이콘 PNG (`/customers/report-pdf.png`) + 한 페이지 5개 페이지네이션 (교육/특강 `.fce-pagination` 패턴 재사용)
- [x] 팩스 전송 페이지 — 좌우 swap (입력 폼 좌측, 미리보기 우측), 라벨 "성함" → "이름"
- [x] 팩스 전송 — 고객 자동완성 선택 시 input 에 "이름(전화)" 표시, submit 시 괄호 제거하여 백엔드 전송

### 토스 결제위젯 디버깅
- [x] `tossPaymentsWidget.ts` variantKey 결제수단 `'DEFAULT'`→`'root-test'` (토스 콘솔 등록값), 약관 `AGREEMENT` 유지
- [x] 진단: `NOT_FOUND_MERCHANT` 응답은 매핑 이슈가 아니라 잘못된 variantKey 가 원인 (스크린샷 "root-test" 풀네임 확인)

### 베타 master 계정 데이터 시드
- [x] `FC_교육구매` master(M990341) 3건 INSERT (교육상품id 8/10/13, 진도율 0/15/45%)
- [x] `Collectors.toMap` NPE 회피 위해 옛 row(교육상품id=1, 카탈로그 없음) + FC_교육진도 cascade DELETE

### 베타 배포 파이프라인 운영 복구 (가장 큰 사이클)
- [x] CodeDeploy DG `ec2TagSet` 옛값 `beta-ec2-2c/2a` → `beta-ec2-v2` 갱신 (NO_INSTANCES 해소)
- [x] `0d63edc5 Auto commit` 이 삭제한 `scripts/start.sh, stop.sh` 옛 commit 에서 복구
- [x] `start.sh` 에 popbill 6키 + crypto AES key SSM export case 추가 (`FC_POPBILL_*`, `FC_CRYPTO_AES_KEY`)
- [x] `deploy.yml` sparse-checkout cone-mode + 빌드 디렉토리 명시 + `Ensure scripts present` fallback step
- [x] EC2 hot-swap (scp + pkill + nohup) 으로 webhook 즉시 정상화
- [x] webhook end-to-end 검증 — 송신 → 외부전송ID → webhook 콜백 → DB `전송중`→`성공` 5-30초 내 갱신
- [x] 신규 메모리 `reference_beta_deploy_pipeline.md` 작성 — 7개 함정 + 진단 cheatsheet
- [x] 기존 `reference_fc_popbill_fax_flow.md` 갱신 — start.sh SSM 누락 케이스 추가

---

## ✅ 완료된 직전 사이클 (2026-06-08 ~ 2026-06-09)

### 보험 청구 — 팩스 전송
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

### 보고서 — 출력 항목 설정 패널 + 보고서 보관
- [x] FC_보고서이력 DDL + Entity/Repo/Service/Controller (베타 RDS 적용)
- [x] 매칭 정책: customerId 우선 + (고객명+휴대전화 normalize) 보조 — `linkedById` 플래그로 매칭 방식 표시
- [x] 사주 완료(또는 15초 timeout) 후 1회만 ReportPreviewPanel 렌더 → 자동 저장 (3초 지연으로 PDFViewer 자리 잡은 뒤)
- [x] PlannerCustomerDetail 메모 카드 밑에 보고서 카드 (미리보기/다운로드/삭제 + presigned URL)
- [x] PlannerInsuranceDesign navigate state에 customerId + phone 추가
- [x] TreatmentPage `fontStyle: 'italic'` 제거 — Pretendard italic 미등록으로 react-pdf throw 원인
- [x] **출력 항목 설정 패널** — 10개 INDEX 체크박스 + 전체 선택 + 예상 페이지/선택 개수 표시
- [x] 진료/투약 INDEX 독립 분리 — 건강분석에서 빼서 별도 INDEX(treatment) 로 (활성 순서대로 인덱스 재배정)
- [x] 다운로드 버튼 페이지 헤더로 이동 + "보고서 생성하기" 텍스트 + create.svg 아이콘
- [x] PlannerInsuranceDesign 버튼 텍스트: "보고서 생성하기" → "보고서 미리보기"
- [x] useDeferredValue 적용 — 체크박스 즉시 반응, PDF 백그라운드 재생성

---

## ✅ 완료된 과거 사이클 (참고용)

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
