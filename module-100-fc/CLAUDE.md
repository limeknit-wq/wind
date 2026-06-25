# module-100-fc — FC(설계사) 본인용 모듈

## 모듈 목적
- 로그인한 FC(설계사) **본인**이 자기 데이터를 조회/처리하는 백엔드 모듈
- **MegaNet(관리자 PC프로그램) 복제가 아님** — 루트 CLAUDE.md의 fiddler/xadl 워크플로우는 여기에 적용되지 않음
- 연결되는 프론트엔드: `/Users/jongwan/Desktop/my_project/megalife-front` (모노리포, 관리자/FC 혼재)
  - FC 페이지 디렉토리: `src/pages/fc/Planner*.tsx` (28개, 모두 `Planner` 접두어)
  - FC 라우트 prefix: `/planner/*`
  - FC 사이드바: `src/components/fc/PlannerSidebar.tsx`
  - 현재 상태: 거의 모든 FC 페이지가 mock 데이터로 동작 (API 연동 0건) — 백엔드 신규 구현 후 점진 연동 예정

## 작업 범위 경계
- 코드는 이 디렉토리(`module-100-fc/`) 안에서만 작성
- 관리자용 모듈(`module-2-hr`, `module-3-contract`, `module-4-stats`, `module-5-commission` 등)은 **직접 수정 금지**
- 단, 도메인 Entity / Repository는 기존 모듈 것을 **재사용**해도 됨 (Service는 FC 전용으로 새로 작성)

## 보안 핵심 규칙 (★ 절대 위반 금지)
- FC는 **자기 자신의 데이터만** 조회 가능
- 컨트롤러에서 `employeeCode`(사원코드)를 `@RequestParam` / `@PathVariable`로 받지 말 것 — 반드시 **인증 토큰(JWT)/세션에서 추출**
- 프론트가 `employeeCode` 파라미터를 보내더라도(현재 그렇게 호출하는 코드 존재) 인증된 사용자의 사원코드와 일치하는지 서버에서 재검증
- 다른 FC의 데이터가 한 건이라도 노출되면 보안 사고

## 프론트↔백엔드 연동 규약
- **인증**: 프론트가 모든 요청에 `Authorization: Bearer {token}` 헤더를 자동 부착 (axios 인터셉터)
  - 토큰 출처: `sessionStorage.token` — 로그인(`POST /api/v1/auth/login`) 응답에서 받음
  - 사용자 정보 저장 위치: `sessionStorage.user` — `{ idUser, noEmp, name, authority, admin }` 형태
- **응답 래퍼 (필수 준수)**: 프론트 axios 인터셉터가 아래 구조를 자동 언래핑함. 백엔드 응답은 반드시 이 형식으로 반환할 것
  ```jsonc
  // 단순 응답
  { "result": true, "message": "...", "content": { /* 실제 데이터 */ } }
  // 페이지네이션 응답
  { "result": true, "message": "...", "content": [ /* ... */ ],
    "totalElements": 123, "totalPages": 7, "currentPage": 0 }
  // 에러
  { "result": false, "message": "에러 메시지", "content": null }
  ```
  - `result === false` → 프론트에서 자동 reject
- **baseURL 자동 매핑** (개발 환경): 프론트 포트 + 2907 = 백엔드 포트 (5173↔8080, 5174↔8081, …)
- **URL 규약**: `/api/v1/...` 하위. FC 전용 신규 엔드포인트는 `/api/v1/planner/...` 또는 `/api/v1/fc/...` 로 통일 권장 (확정 후 메모리에 기록)
- **모든 라벨/상태값은 한글 그대로** 저장·반환 (예: 계약상태 `"계약중"`, `"완료"` — 영문 코드 금지)

## 모듈 셋업 상태 (✅ 완료)
- `settings.gradle`: `module-100-fc` 등록 완료
- `module-100-fc/build.gradle`: `module-0-common` + Spring Web + jjwt + AWS SDK S3 + QueryDSL (`module-1-board` 패턴)
- 도메인 모듈 의존성(`module-2-hr`, `module-3-contract`, `module-5-commission` 등)은 **필요 시점에 추가**
- 패키지 베이스: `com.appdoggaebi.megaliferootback.fc.*`

## 폴더 구조 (2026-05-17 hr식 레이어 우선 평탄화 + Qdsl 통일)
```
fc/
├── controller/     (모든 @RestController)
├── service/        (모든 @Service + *Specifications)
├── repository/     (전부 *QdslRepository 클래스 — 9개, hr 패턴)
├── external/       (외부 API 클라이언트: Toss/Codef/Kakao/Tmap/Juso/Gemini)
├── domain/
│   ├── entity/     (JPA Entity + 도메인 enum, 도메인명 접두사: FcNotice, FcInquiry, FcPayment, FcPoint*)
│   ├── dto/        (Request/Input/Context — 입력 측)
│   └── response/   (Response/Result/Detail/Item — 출력 측)
├── config/         (@Configuration + *Properties)
├── security/       (@CurrentFcUser/@CurrentEmployeeCode + Resolver + FcJwtParser)
└── common/         (FcApiResponse, FcExceptionHandler, FcS3CommonService)
```
- **도메인별 하위 폴더 없음** — 클래스명 접두사(`FcNotice*`, `FcInquiry*` 등)로 도메인 구분
- 외부 API 도메인(Codef*/Address*/Route*/Saju*)은 `Fc` 접두사 미사용 — 외부 시스템임을 명시
- 컨벤션 참조: `module-2-hr` (레이어 우선, 평탄, QueryDSL-only)
- **Repository 패턴**: `extends JpaRepository` 없음 — 모두 `@Repository` 클래스 + `JPAQueryFactory` 사용
  - 옛 Specifications 헬퍼는 각 `*QdslRepository`에 `public static BooleanExpression` 정적 메서드로 흡수
  - 비관적 락: `setLockMode(LockModeType.PESSIMISTIC_WRITE)` (Payment confirm/cancel, PointBalance 충전/사용)
  - 페이징: `fetchCount()` + `offset/limit` + `new PageImpl<>` 수동 구성
  - CRUD: `EntityManager.persist/merge/find/remove` 직접 호출 (save 메서드는 ID null이면 persist, else merge)

## 구현 현황
- **DB 스토어 구매** (`FcPayment*` + `FcDbStoreController` + `EmployeeCompanyResolver`):
  - 공용 풀(`root-common-back db스토어상품`) 연동 — `module-200-rc-proxy.RootCommonDbStoreClient` 경유
  - 흐름: `prepare`(풀 N건 reserve, 자회사명 스냅샷) → `confirm`(R→T 확정 + FC_고객 자동 INSERT + 포인트 차감) → `abandon`(풀 release)
  - 가상계좌: confirm 시 토스 입금기한으로 예약 만료 연장. 입금 안 되면 스케줄러가 만료시각 후 풀 복귀
  - **100% 포인트 결제**: 잔액 ≥ 총액일 때 토스 우회 — `POST /api/v1/fc/payments/point-only` 단일 트랜잭션 (`FcPaymentMethod.POINT_ONLY`)
  - **DB_PURCHASE는 결제 취소 불가** (구매 즉시 고객 데이터 노출). cancel() 진입 시 거절
  - 자회사명 추출은 `EmployeeCompanyResolver` (점포마스터 BFS upward, "무소속" 폴백). 사원마스터.회사코드는 신뢰 X
  - 잔여 카운트: `GET /api/v1/fc/dbstore/stock-count?productSlug=&regionGroup=` — 프론트 페이지 진입/지역 변경/결제 직전 호출 (폴링 X)
  - 자세한 흐름: 메모리 `reference_fc_db_purchase_pool.md`
- **공지사항** (`FcNotice*`): CRUD + multipart 첨부 (S3) + 개별/zip 다운로드, fc-admin만 쓰기
- **1:1 문의** (`FcInquiry*`): CRUD + multipart 이미지 + admin 답변 (POST/PUT/DELETE) + 다운로드. 일반 FC는 본인 글만, 권한 없을 땐 **404로 존재 자체 은닉**
- **결제·포인트** (`FcPayment*`, `FcPoint*`): 토스페이먼츠 결제위젯 v2 + Core API v1
  - PointCharge 플로우 완성(카드/간편결제/가상계좌/계좌이체), 가상계좌 웹훅 입금 처리 포함
  - 보안: amount 변조 방지(prepare vs confirm 비교), orderId UNIQUE+비관적 락, Idempotency-Key=orderId
  - 라이브 전환: 운영은 SSM `/megalife/beta/toss/*` 값만 교체, 로컬은 `secrets-fc.yml` + `.env.local` 의 `VITE_TOSS_CLIENT_KEY` (코드 변경 0건)
  - 자세한 흐름/체크리스트: 메모리 `reference_fc_payment_pattern.md`
- **일정관리** (`FcSchedule*`): 캘린더(월간/주간) + 사이드바 선택일 일정 + CRUD + 격리 + "고객 미팅" 시 본인 고객 검증
  - 유형 5종(개인 일정/고객 미팅/교육/내부 일정/기타), 종일/시간 분리, 멀티데이·반복·알림 미지원
  - 사이드바 "일정 관리" 메뉴 뱃지 = 오늘 일정 개수 (60s 폴링 + 페이지 이동 시 자동 refetch)
  - 고객 그리드 `todayContact='일정'` 자동 매핑 + AI 추천 프롬프트에 "오늘 일정 예정됨" 컨텍스트 보강
  - 엔드포인트: `GET /schedules?from=&to=` 범위, `GET /schedules/by-date`, `GET/POST/PUT/DELETE /schedules/{id}`
- **교육/특강** (`FcEducation*` + `FcEducationController` + `RootCommonEducationClient`):
  - 카탈로그(types/list/get) 는 공용 root-common proxy, 본인 라이센스(FC_교육구매) + 강별 진도(FC_교육진도) 는 megalife 자체 DB
  - **internal endpoint 분리**: 공용 `GET /education/{id}` 은 비구매 컨텍스트(muxPlaybackId 마스킹), Player 진입 시는 `GET /education/internal/{id}` (fullView) 로 호출 — 구매 권한은 megalife 가 검증한 뒤 internal 호출
  - **진도 누적 (monotonic)**: 매 10초 Player tick 으로 PATCH 전송 → 서버가 `maxReachedSeconds = max(기존, position)` 갱신. 0초로 되감기·재시청해도 진도율 안 떨어짐
  - **시간 가중 진도율**: 강별 `min(maxReached/duration, 1.0)` 평균 × 100. 완료(`completed=T`)강은 1.0
  - **자동 완료**: `maxReached/duration ≥ 0.9` 시 서버가 `completed='T'` 자동 처리
  - **이어보기**: Player 진입 시 `lastWatchedAt` 최대 강 자동 포커스 + `lastPositionSeconds` 으로 seek
  - 자세한 스키마/엔드포인트/Player 정책: 메모리 `reference_fc_education_domain.md`
- **대시보드 hero 카드** — 운세 / 월간 목표 / 날씨 (3종 동시 구현, 2026-05-30):
  - **오늘의 운세** (`FcFortune*` + `FcFortuneController` + `FcFortuneAsyncProcessor`): Gemini 2.5 Pro lazy 생성. `GET /fortune/today` 첫 호출 시 PENDING INSERT → `CompletableFuture.runAsync` + REQUIRES_NEW 트랜잭션으로 백그라운드 Gemini 호출 → READY/FAILED 갱신. 프론트는 PENDING 응답 받으면 3s 간격 폴링. 90초 이상 PENDING 은 stale 로 판정해 다음 retry 시 재호출. DDL: `db/fortune-ddl.sql` (`FC_운세`, PK=담당자코드+운세일자)
  - **이번 달 목표** (`FcMonthlyGoal*` + `FcMonthlyGoalController`): `FC_월간목표` 테이블 (PK=담당자코드+목표년월) — 본인 1행 자기관리. `GET /goals/current` (이번 달), `GET /goals/{yyyy-MM}`, `PUT /goals/{yyyy-MM}` upsert. 실적 리포트 + 대시보드 hero 카드 진척률 둘 다 사용
  - **날씨** (`FcWeatherService` + `FcWeatherController` + `OpenWeatherClient` + `KakaoLocalClient.reverseGeocodeRegion`): 좌표 → OpenWeatherMap (current + forecast + air_pollution) 3엔드포인트 + Kakao reverse 1엔드포인트. `GET /weather?lat=&lon=` — 좌표 2자리 반올림(~1.1km) + 30분 TTL ConcurrentHashMap 캐시. PM 등급 4단계 (한국 환경부: 좋음/보통/나쁨/매우나쁨). 프론트는 `navigator.geolocation` → 권한 거부 시 서울시청(37.5665, 126.9780) 폴백
  - **영업궁합** (`FcMatch*` + `FcMatchController` + selector/calculator/promptBuilder/asyncProcessor): `FC_영업궁합` 테이블 (PK=담당자코드+생성일자, 1일 1행). lazy + 변경 — selector 가 본인 고객 전체에 룰베이스 점수 (진행상태/최근 접촉/접촉 빈도/즐겨찾기, clamp [40,99]) 돌려 1등 1명 선정 → Gemini Flash 2.5 호출 → JSON 응답(예상성사율/매칭점수/traits 11후보/추천상품 7후보/전략/주의). 변경 버튼은 같은 row UPDATE (같은 customer 재선택 시 캐시). FC 본인 정보는 사원마스터$$ getProfile 사용 (테스트 계정처럼 누락 시 빈 프로필로 fallback). 결측 필드는 "미지정" 으로 프롬프트에 명시. 본인 고객 0건 시 status="empty"
- **고객관리** (`FcCustomer*`): CRUD + 접촉이력(multipart) + 즐겨찾기 + 엑셀(다운/업/양식) + AI 추천(Gemini batch) + 음성 분석(Gemini multimodal)
  - 격리키: 담당자코드 = JWT noEmp. 권한 없는 ID는 모두 404로 은닉
  - 주소 등록 시 자동 geocode (위도/경도 + 지역 자동 추출). 엑셀 업로드 시 백엔드가 자체 호출, 실패 시 주소 자체 wipe
  - AI 추천: 통합 엔드포인트 `POST /customers/ai-recommend` (force=false면 stale만, true면 강제). fail-cache로 무한 재호출 차단
  - 엑셀 13컬럼 (상담예정일시 제외), DB유형 매칭 실패 → 기타db 폴백, 샘플 5건 자동 skip
  - 음성 분석: 두 가지 진입점 — (1) `FcCustomerVoice*` 음성탭의 영구 보관 + 분석 (Pro 전용 `generateWithMultipleMediaPro`, AI 코칭 5 카테고리 — voiceTone/contentInsight/mood/storyConnection/recommendedScript + transcript, S3 저장, 첫 분석 시 transcript 를 접촉이력 자동 1줄로 추가, 재분석은 카테고리 JSON 만 갱신). 응답은 raw JSON 그대로 `aiAnalysisResult` 컬럼에 저장 — 프론트가 파싱해 카테고리별 카드 + PDF 다운로드(`AiCoachingPdf`, NanumGothic) 렌더. (2) 접촉 입력 옆 voice 버튼 `POST /contacts/voice-transcribe` 일회성 분석 — Flash 모델, 음성 보관 X, transcript 만 접촉이력 1줄 INSERT
  - 음성 정책: 최대 20MB, mp3/wav/m4a/aac/mp4 MIME, Gemini multimodal(inlineData base64). Pro 응답은 30~60s 걸릴 수 있어 비동기 PROCESSING + 3초 폴링
  - **상담 실시간 녹음** (2026-06-21, 프론트 전용 — 백엔드 변경 0건): 고객 상세 "DB 기획서 다운로드" 좌측 녹음 버튼 → 브라우저 Web Audio 로 노트북 마이크 직접 녹음 → 실시간 MP3 인코딩 → 기존 `POST /voices` 업로드 + `analyze` 자동 트리거. 전역 싱글톤 `recordingStore` + `PlannerLayout` 상주 녹음 바라 **페이지 이동해도 녹음 유지**. **★ lamejs(`@breezystack/lamejs`) 는 48kHz 입력을 무음으로 깨뜨림** → AudioContext 를 16kHz 로 생성 + 미지원 브라우저는 16kHz 리샘플(음성 + Gemini 에 충분). **녹음 파일명 `상담녹음_*` → 첫 분석 접촉이력은 "방문" 등록**(업로드 파일은 "전화"). 자세히: 메모리 `reference_fc_customer_domain.md` (1-b)
  - **원본 음성 다운로드**: `GET /voices/{voiceId}/download` — presigned attachment URL(원본 파일명). 음성 목록 휴지통 좌측 다운로드 버튼. 녹음 품질 확인용
  - **사주풀이용 필드** (2026-06-01 추가, 모두 선택 입력): `음력양력구분`/`태어난시`/`태어난분`. 영업궁합 + 고객 AI 추천 Gemini 프롬프트에 포함되어 매칭/추천 정확도 ↑. 결측은 "미지정"
  - **자격증명 자동 채움** (2026-06-04): `통신사`/`크레딧포유ID_암호`/`크레딧포유비번_암호` 컬럼 추가. 보고서 출력에서 NHIS/credit4u 인증 성공 시 `POST /customers/upsert-{carrier,credit4u}` 호출 (fire-and-forget). 매칭 규칙: 이름+휴대전화 1차 → 2건 이상이면 birthDate 추가 → 1건이면 갱신, 그 외 skip. 비번은 **AES-256-GCM** 으로 암호화 저장(`fc.crypto.aes-key`), 검색 시 복호화 평문 반환. 자세한 흐름: 메모리 `reference_fc_insurance_report_flow.md`, AES 정책: `reference_fc_aes_credentials.md`
  - 자세한 컨벤션/엔드포인트/스키마: 메모리 `reference_fc_customer_domain.md`
- **보험분석 보고서 출력** (`PlannerInsuranceDesign` → `PlannerInsuranceReport`): NHIS 다건요청(`processNhisBundle`) + credit4u 2-way 인증(`requestContractInfo` → CF-12872 → SMS 코드/PASS 완료 → `resumeContractInfo`). 결과를 `navigate state` 로 Report 페이지에 넘김 → `buildReport({health, treatment, contract, customer})` → PDF + 진료/투약 카드 화면 표시. PDF 본체에는 INDEX4(건강분석) 직후 `TreatmentPage` 자동 삽입. CODEF **데모(`development.codef.io`)** 는 본인인증 없이 즉시 더미 데이터 반환 — SMS 미수신은 정상
- **보험사 번호 관리** (`FcInsurerNumber*`): `FC_보험사번호` (담당자코드 격리). 보험 청구 > 보험사 번호 페이지에서 보험사명/팩스번호(숫자만)/담당자번호/비고 CRUD. 팩스번호는 `formatPhoneNumber` 로 dash 표시, 저장은 `stripPhoneNumber`. 행 클릭 → 수정 모달
- **팩스 전송 (보험 청구)** (`FcFaxClaim*` + `PdfMergeService` + `PopbillFaxClient` + `FcFaxSenderNumber*` + `FcPopbillWebhook*`): 보험 청구 > 팩스 전송 페이지에서 수신처(보험사) + **발신번호(본인 풀)** + 성함(자동완성=고객 검색) + 첨부파일(JPG/PNG/PDF, 20MB) 입력 → 동기 부분(검증·보험사 번호 조회·이력/첨부 INSERT·S3 원본 업로드)은 트랜잭션, 비동기(`CompletableFuture` + `TransactionTemplate`)로 PDFBox 3.x 병합 → S3 → 팝빌 발송(`kr.co.linkhub:popbill-sdk`). 이력 테이블 `FC_팩스전송이력` 상태: `대기 → 전송중 → 성공/실패`. **발신번호 격리**: `FC_팩스_발신번호` 테이블에 담당자별 본인 등록 번호만 보유, 발송 시 본인 소유 검증. 발신번호 등록 UI 는 STEP 카드(팝빌 포털 열기 → 입력 → 검증) 패턴. **결과 갱신**: 팝빌 webhook(`POST /api/v1/fc/popbill/webhook/fax`) 으로 실시간 자동 갱신. webhook 미수신 케이스는 `FcFaxClaimStaleScheduler` (3분 간격, 5분~24h "전송중" row 들에 `getResult()` polling 백업)으로 복구. 자세한 흐름/팝빌 응답 포맷: 메모리 `reference_fc_popbill_fax_flow.md`. 전체 청구 내역(`PlannerClaim`) = 이력 테이블 페이지 조회
- **AI 사전 설문지** (`FcSurvey*` + `NcpAlimTalkClient`): 고급 분석 전용. FC 가 PlannerInsuranceDesign 모달에서 발송 → NCP 알림톡(`survey01` 템플릿) 으로 고객에게 `/survey/:token` 링크 전송 → 고객이 10문항 + 인증/동의 작성 → 보고서 출력 시 "불러오기" 탭에서 본인 발송 + 이름·전화 정확일치 + 완료 응답을 선택해 적용. 격리: 담당자코드(JWT noEmp). 토큰: UUID v4 32자 hex(대시 제거), 만료 7일. 상태 `S/C/E` (sent/completed/expired). 응답은 `NVARCHAR(MAX) 응답JSON` 한 컬럼에 봉투 구조(`{customer, answers, consents, credentials?, submittedAt}`) 직렬화. 필수 동의(`consents.privacy`) 미체크 시 400 거부. **크레딧포유 자격증명(선택, 2026-06-23)**: ② credit4u 동의 시 고객이 ID/비번 직접 입력 가능 → `submitPublic` 에서 둘 다 있을 때만 **AES 암호화**(`AesEncoder`, FC_고객 비번과 동일) 후 `credentials` 로 저장, `getOwnedDetail`(불러오기)에서 복호화 평문 반환(`FcSurveyDetail` 은 envelope 통째 반환이라 DTO 변경 없음). **우선순위는 프론트**: `PlannerInsuranceDesign.onApply` 가 `setCreditId(prev=>prev||surveyId)` 로 빈 값일 때만 채워, 고객 픽 시 `getDetail` 이 채운 FC_고객 저장값이 항상 우선. 자세히: 메모리 `reference_fc_survey_flow.md`. 공개 엔드포인트: `GET/POST /api/v1/public/surveys/{token}` (permitAll). FC 엔드포인트: `POST /api/v1/fc/surveys/send`, `GET /api/v1/fc/surveys/match?customerName=&phone=`, `GET /api/v1/fc/surveys/{id}`, `DELETE`. 만료 스케줄러 매일 KST 01시. 알림톡 검수 미통과/거부 시 `알림톡상태=FAILED` + `알림톡오류=사유` 저장 + 발급된 URL 은 그대로 노출(수동 공유 가능). **알림톡 발송 (검수 통과 2026-06-17)**: `FcBizmsgProperties.primary-sms` 기본 `false` 라 알림톡으로 발송. 비상 시 env `NCP_BIZMSG_PRIMARY_SMS=true` 또는 yml 오버라이드로 `sendSurveyViaSms()` SENS SMS 강제 폴백 가능 (코드 변경 0건). 본문은 NCP 검수 통과본 그대로 — 한 글자라도 다르면 NCP 측에서 발송 거절. DDL: `db/survey-ddl.sql`. NCP 시크릿: `/megalife/beta/ncp/bizmsg/{service-id,plus-friend-id,template-code-survey}` + `/megalife/beta/fc/survey/public-base-url`. AccessKey/SecretKey 는 SMS(`ncp/sens/*`) 와 공유. `FcSurveyListItem`/`FcSurveyDetail` 응답에 token 노출 (advanced report 캐시 키).
- **AI 고급 보고서** (`FcAdvancedReport*` + `AdvancedReportPromptBuilder` + `SurveyOptionDefaults`): 설문 응답 기반 16-INDEX 고급 분석. 사주풀이와 동일 lazy + 폴링 패턴 — `POST /api/v1/fc/ai/advanced-report` 첫 호출 시 PENDING INSERT → `CompletableFuture` + REQUIRES_NEW 트랜잭션으로 Gemini Pro **3-way 병렬** (성향+요약 / 재무+직업 / 가족+핵심고민) 호출 → 합성 JSON `응답JSON` 컬럼 저장 → READY/FAILED 갱신. PENDING 90초 stale 은 다음 호출 시 재시도. 격리: PK=담당자코드+surveyToken UNIQUE. 호칭 강제 `customer.name + " 님"` (LLM 임의 성씨 차단). 이모지/군사 은유/720만 같은 과대평균 인용 금지 규칙 프롬프트에 명시. **SurveyOptionDefaults**: 설문 옵션만 응답한 케이스(자유응답 빈값)에서도 페이지가 비지 않도록 Q1·Q3·Q4·Q5·Q6·Q9 옵션별 통계 + 국가 통계 13종을 프롬프트에 주입. DDL: `db/advanced-report-ddl.sql` (`FC_고급보고서`). Body: `AdvancedReportContext`(surveyToken+customer+survey+bioAge+contractSummary). 응답: `AdvancedReportResult` `{status, payload?, errorMessage?}`.
- **실험실 — 설계사 정보 조회 (e-클린 스크래핑)** (`FcLabEclean*` + `KniaCleanClient`): 이름 + 고유번호(14자리) 로 e-클린보험서비스(`eclean.knia.or.kr`) 의 "보험소비자 → 보험설계사정보조회" 흐름을 서버에서 스크래핑해 한 DTO 로 반환. 3+1 호출 시퀀스 — GET `recr010m`(JSESSIONID) → POST `recr010m/auth`(form: iplnNm/iplnUno/sysClasCd=H) → POST `recr011m`(인증 응답의 ass_corp_nm + msg_str_dt 그대로 전달) → POST `recr011m/select002`(신뢰도 JSON). per-call cookie store 명시 관리 + `X-Requested-With: XMLHttpRequest`. Jsoup 으로 기본정보·경력·제재·우수설계사 HTML 파싱, Jackson 으로 신뢰도(불완전판매율/유지율) + 업계평균 JSON 파싱. 결측 sentinel `999.99` → `"-"`. 캐시 없음 (실험실 정책). 엔드포인트 `POST /api/v1/fc/lab/eclean/lookup` body `{name, uno}`. **자동화 한계**: 모집실적 / 교육정보 는 "모집종사자 본인정보조회" 흐름이라 본인 인증(PASS/공동인증서) 필요 → 자동화 불가. PDF 도 그 5페이지만 재현. 또한 사이트가 봇 의심 응답으로 경력 데이터를 빈 채로 보낼 수 있음 (`_EWT`/`af/linker`/UA/delay 우회 모두 효과 없음). 의존성: `org.jsoup:jsoup:1.18.1`
- **보고서 보관** (`FcReportArchive*`): 발급된 PDF 보고서를 S3 + `FC_보고서이력` 에 저장. 매칭은 **customerId(FC_고객 FK) 우선 + (고객명+휴대전화 normalize) 보조**. `PlannerInsuranceReport` 에서 사주 완료(또는 15초 timeout) 후 PDF 1회 렌더 + 3초 지연 후 `pdf().toBlob()` → `POST /api/v1/fc/reports` 자동 저장. 고객 상세(`PlannerCustomerDetail`) 메모 카드 밑에 보고서 카드 — 미리보기(inline presigned URL) / 다운로드(attachment) / 삭제. 자세한 흐름: 메모리 `reference_fc_report_archive_flow.md`
- **편의 기능 — 사주풀이 (무료, 2026-06-26)** (`SajuPublicController` + `SajuService.computeSimple`): 프론트 "편의 기능 > 사주풀이" 단독 화면용. 기존 `SajuController`(`/api/v1/fc/ai/saju`)는 `@RequiresSubscription` 게이트지만, 편의기능은 **구독 없이** 써야 해서 게이트 없는 별도 엔드포인트 `POST /api/v1/fc/ai/saju-public` 로 분리(로그인만 필요). `computeSimple` 은 4기둥/오행/토정/사자성어 deterministic 계산을 전부 생략하고 **Gemini Pro 단일 호출**(기존 report 흐름의 3-way `compute` 는 그대로 보존) — 프롬프트는 **점성술·수비학·명리학 종합** 근거, 응답은 `overall`(종합분석, 8~12문장) + `fortunes{health,wealth,family,career,love}`(각 4~6문장). `SajuResult.Fortunes` 에 `love`(연애/결혼운) 필드 추가. 프론트 렌더는 종합분석 + 5운 카드만.
- **유료 구독 + 기능 게이팅** (`FcSubscription*` + `@RequiresSubscription` + `FcSubscriptionInterceptor`, 2026-06-21): Basic/Premium 구독이 있어야 설계요청·보험청구·실적리포트 사용 가능.
  - `FC_구독` 테이블 + `FcSubscriptionService.isActive(noEmp)`(게이트 단일 진실 소스) + `GET /api/v1/fc/subscription/me`
  - **enforcement**: `@RequiresSubscription`(클래스/메서드) + 인터셉터 → 미구독 **402 + `X-Subscription-Required` 헤더**. 12개 컨트롤러(CODEF 5종+Saju+AdvancedReport+Survey / FaxClaim+ClaimReview+InsurerNumber+Popbill) 부착. **공유 엔드포인트(goals=대시보드 공유, reports=고객상세 공유)엔 부착 금지** — 실적리포트는 전용 엔드포인트 없어 프론트 가드로만 차단
  - **결제 활성화**: `FcPaymentPurpose.SUBSCRIPTION` (plan→productSlug, 결제주기→regionGroup 운반) + prepare 금액 변조검증 + confirm 후처리. **포인트 결제(부분/100% payPointOnly) 지원** — applyPostPaid 에서 포인트 차감 후 적용 (차감을 적용 앞에)
  - **플랜/주기 전환**: `FcSubscriptionService.computeChange/expectedChangeAmount/applyChange` 단일 진입점. NEW/RENEWAL(정가) · PRORATE(같은주기 상위=차액·만료유지) · CYCLE_UP(월→연=잔여크레딧 차감+새1년) · DOWNGRADE(하향=즉시불가, 만료후 재구독). `GET /subscription/change-preview?plan=&cycle=`. 자세히: 메모리 `reference_fc_subscription.md`
  - 프론트 잠금/레이스 주의/구독 관리 화면 등 자세히: 메모리 `reference_fc_subscription.md`
- **공통 인프라**:
  - `security/` — `@CurrentFcUser` 파라미터 어노테이션 + `FcUserContext`(noEmp, authority, isAdmin) + Resolver
  - `common/FcApiResponse` — `{result, message, content, totalElements?, totalPages?, currentPage?, statusCounts?, ...}` 래퍼. 프론트 응답 인터셉터가 페이지 응답에서 표준 키 외 추가 메타(예: statusCounts)도 자동 전달
  - `common/FcS3CommonService` — keyPrefix로 도메인별 S3 분리(`notice/`, `inquiry/`, `customer-contact/`, `customer-voice/`)
- 엔드포인트 prefix: **`/api/v1/fc/*`** (당초 후보 `/api/v1/planner/*`는 채택 안 함)
- multipart/S3/권한 함정 메모: `~/.claude/.../memory/reference_fc_multipart_s3.md` 필독
- **운영 시크릿은 SSM Parameter Store(`/megalife/beta/*`)에 일원화** — CODEF/Gemini/Maps/Toss/Datasource/AES Crypto 모두 SSM. 로컬은 `secrets-fc.yml`(gitignored)
  - **`fc.crypto.aes-key`**(AES-256-GCM 32B base64) — 외부 서비스 자격증명 저장 암호화용. **절대 변경 금지** (변경 시 기존 암호문 복호화 불가). SSM: `/megalife/beta/crypto/aes-key`
  - **JDBC URL 필수**: `sendStringParametersAsUnicode=false` (varchar 컬럼 인덱스·해시 매칭). 베타 SSM에도 적용 완료
  - **한글 NVARCHAR 컬럼 → 모든 entity 필드에 `@Nationalized` 적용** (sendStringParametersAsUnicode=false 환경에서 한글 ??? 변환 차단). 신규 엔티티 작성 시 잊지 말 것
  - **JVM 옵션 필수** (베타 deploy.sh): `-Duser.timezone=Asia/Seoul` (EC2 OS는 UTC, JVM은 KST 강제)
  - Gemini는 Tier 1 유료 키 사용 중 (Free tier 429 회피)

## 프론트 작업 시 (★ 백엔드 작업 중 프론트도 손대게 될 때 필독)
- 프론트 프로젝트: `/Users/jongwan/Desktop/my_project/megalife-front`
- **CLAUDE.md가 영역별로 분리**돼 있음. 수정할 파일이 어느 영역인지 확인 후 해당 가이드를 먼저 읽을 것
  - 루트: `megalife-front/CLAUDE.md` (공통 규칙)
  - 관리자: `src/pages/admin/CLAUDE.md`
  - 일반 사용자: `src/pages/user/CLAUDE.md` (단, `LoginPage`/`FindAccountPage`/`SignUpPage`/`RoleSelectPage`는 MainLayout 바깥 인증 페이지 예외)
  - **FC(플래너): `src/pages/fc/CLAUDE.md`** ← FC 페이지 작업 시 필수
- 절대 위반 금지 3종:
  1. **색상은 CSS 변수만** — `var(--*)` 사용, `#xxx`/`rgb()` 하드코딩 금지 (다크모드 깨짐)
  2. **자체 SVG 함수 금지** — `function XxxIcon()` 페이지 내 정의 X, `src/components/shared/icons.tsx`에 추가 후 import
  3. **유틸 CSS 클래스는 `index.css` 맨 끝** Utility 섹션에만 추가 (cascade 충돌 사례 있음)
- 수정 후 검증 필수: `cd /Users/jongwan/Desktop/my_project/megalife-front && ./node_modules/.bin/tsc -b`
- FC 영역 특이: admin 컴포넌트(`FilterArea`/`DataTable`/`FormTable`/`OrgTree`) 사용 금지. 카드/모달/달력 패턴 + `PlannerLayout` 사용
- 세부 구조·현재 알려진 빌드 에러 등은 메모리 `reference_frontend_claudemd_structure.md` 참고

## 세부 사항은 메모리에
- 화면별 프론트↔백엔드 매핑, FC 페이지 전수 목록, 사이드바 메뉴 구조, 향후 엔드포인트 후보 등은 **메모리 시스템**(`~/.claude/projects/-Users-jongwan-Desktop-my-project-megalife-back/memory/`)에 기록
- 이 CLAUDE.md는 **모듈 공통 / 절대 규칙**만 유지 (방대해지지 않게 관리)
