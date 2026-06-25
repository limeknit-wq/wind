# FC(플래너) 영역 가이드

설계사(Financial Consultant)용 화면. **PlannerLayout** 기반의 카드/모달/달력 중심 UI로, 관리자·일반 사용자 영역과는 **별개의 디자인 시스템**을 사용합니다.

> 루트 [`/CLAUDE.md`](../../../CLAUDE.md)의 공통 규칙(기술 스택, 빌드, API, 다크모드 색상 등)은 그대로 적용됩니다. **단, admin/user의 UI 컴포넌트(FilterArea·DataTable·FormTable 등)는 FC에 사용하지 않습니다.**

---

## 0. 현재 상태 (반드시 인지)

FC 영역은 **프로토타입 → 실 API 연동 진행 중** 단계입니다. 도메인별 연동 현황:

**실 API 연동 완료** (`plannerApi.*`, 백엔드 `module-100-fc`):
- **오늘의 세일즈** — `PlannerTodaySales` (사이드바 홈 바로 아래, `/planner/today-sales`). **Figma 2패널 리디자인**(`fts-2col`: 좌 넓은 `fts-col-left` / 우 사이드 `fts-col-right` 380px, 다크/라이트). 좌: 상단 요약 3카드(`fts-sum` 영업 흐름·목표·보완 가이드)+청사진 배너 → 오늘 발굴할 고객(신규DB+진행중/클로징/취소 탭) → [고지질문|교육]. 우: 유지 고객 관리(`fts-crow`)·계약 진행건·진행할/준비할 상담(탭). **백엔드 변경 0건 — 기존 엔드포인트 재사용**. 공용 셸 `Panel`/`fts-panel`, 행 `fts-drow`(발굴)/`fts-deal`(계약)/`fts-crow`(유지·상담). 데이터: 영업흐름·목표(`goal`+statusCounts)·발굴(`customer.getList`+`recommendAi` Gemini)·유지(`customer.getList(계약)`)·상담(`schedule.getByDate` 고객미팅)·교육(`education.list`)=**실데이터**, 보완 가이드·계약 진행건(`todaySalesData.ts` DEAL mock)·고지질문(정적 공지)·자동발송=**UI**. 모달 **2종**: 목표 달성 가이드(5탭)/오늘 발굴할 고객(탭+자동발송). 자세히: 메모리 `reference_fc_today_sales.md`
- 공지사항 — `PlannerNotice*` / `plannerApi.notice`
- 1:1 문의 — `PlannerInquiry*` / `plannerApi.inquiry`
- 고객 관리 — `PlannerCustomers` / `PlannerCustomerDetail` / `plannerApi.customer` (접촉이력·즐겨찾기·엑셀·AI 추천·음성 분석 포함). 음성 분석은 **Gemini Pro + 5 카테고리 코칭**(목소리 톤/대화 내용/분위기·라포/스토리 연결/추천 멘트) 으로 표시되며, AI 코칭 라인 우측 **PDF 다운로드** 버튼(`components/fc/AiCoachingPdf` — react-pdf + NanumGothic) 제공
- 상담 실시간 녹음 — "DB 기획서 다운로드" 좌측 녹음 버튼 → 전역 싱글톤 `src/store/recordingStore.ts` (React 트리 바깥, **페이지 이동해도 녹음 유지**) + `PlannerLayout` 상주 `RecordingBar`. 종료 시 MP3 인코딩 → 음성탭 업로드+분석 자동. **★ lamejs 48kHz 무음 함정** → AudioContext 16kHz 생성 + 리샘플 폴백 (`recordingStore` 주석 참고). 음성 목록 휴지통 좌측 원본 다운로드 버튼(`plannerApi.customer.voice.downloadUrl`). 의존성 `@breezystack/lamejs`
- 일정 관리 — `PlannerSchedule` / `plannerApi.schedule`
- DB 스토어 (공용 풀 연동) — `PlannerDbStore` / `PlannerCart` / `plannerApi.dbstore` + `plannerApi.cart`
- 결제·포인트 (토스 위젯 v2) — `PlannerPointCharge` / `PlannerPayment*` / `plannerApi.payment` + `plannerApi.points`
- **유료 구독 + 기능 게이팅** — `PlannerSubscription`(구독 관리: 구독정보·결제내역 탭, 실데이터, 만료 D-day, Premium이면 업그레이드 버튼 숨김, 행클릭 PaymentDetailModal) / `PlannerSubscriptionUpgrade`(Basic·Premium 2플랜, 토스 + **포인트 결제** `fcdd-point-*` 재사용) / `plannerApi.subscription.me`
  - **플랜/주기 전환**: `changePreview(plan,cycle)` 로 전환 종류 판정 — PRORATE(차액·만료유지)/CYCLE_UP(크레딧 차감+새1년)/RENEWAL/DOWNGRADE(만료후 재구독, 결제 비활성). 패널에 정산 **수식 표시**(`fcsubu-formula`), 카드 하단 구독·취소 규정(`fcsubu-terms`). 백엔드 매트릭스: 메모리 `reference_fc_subscription.md`
  - **잠금**: `contexts/SubscriptionContext`(전역 구독상태, `PlannerLayout` Provider) + `components/fc/SubscriptionGate`(미구독 라우트→업그레이드 리다이렉트) + 사이드바 자물쇠. 게이트 경로 = `/planner/claim*` + `/planner/report` (설계요청·보험청구·실적리포트)
  - **★ 결제 직후 레이스**: payment-success 가 confirm(활성화)보다 먼저 구독상태 캐시 → `PlannerPaymentComplete`·`PlannerSubscription` 에서 `refetch()` 로 갱신 (새로고침으로도 해소)
  - 전체 흐름/백엔드: 메모리 `reference_fc_subscription.md`
- **교육/특강** — `PlannerEducation` / `PlannerEduDetail` / `PlannerEduPlayer` / `PlannerEducationMyClassroom` / `plannerApi.education`
  - 카탈로그/상세/결제 + Mux Player + 진도 monotonic 누적(maxReached) + 시간 가중 진도율 + 이어보기(lastPositionSeconds) + 90% 자동 완료
  - Player tick PATCH 10초 간격 + 강 전환/페이지 hide flush
  - **배너**: 3:1 고정. `PlannerEduDetail` 은 hero 박스 대신 풀폭 `.fced-top-banner` (url 있으면 항상). `PlannerEducation` 상단은 `bannerVisible='T'` 인 코스만 모아 `.fce-banner-carousel` (viewport+track translateX, 3초 자동, 대시보드 추천상품 패턴 미러)
  - 자세한 정책: 메모리 `reference_fc_education_domain.md`
- 뉴스 — `plannerApi.news` (root-common proxy)
- 외부 API: `src/components/fc/insurance_report/` (Codef NHIS 등) — 해당 영역 별도 가이드
- **대시보드** — `PlannerDashboard` 대부분 실 API 연동 완료:
  - hero 카드: 이번 달 목표(`goal.getCurrent`), 오늘의 운세(`fortune.getToday` + 3s 폴링), 날씨(`weather.getCurrent` + `navigator.geolocation`, 권한 거부 시 서울시청 폴백)
  - 그 외: 오늘의 일정(`schedule.getByDate`), 최근 상담(`customer.getList`), 주요 소식(`news.getList` + `notice.getList`), 추천 교육 영상(`education.list`), 영업궁합(`match.getToday` + 3s 폴링 + 변경 모달)
  - 남은 mock: 예상 정산금, 추천 보험 상품
- **이번 달 목표** — `PlannerReport` + `plannerApi.goal` (`FC_월간목표` CRUD, 본인 1행)
- **영업궁합** — `plannerApi.match` (selector 룰베이스로 1명 자동 선정 + Gemini Flash 2.5 응답, 변경 시 `PlannerCustomerPickerModal` 로 본인 고객 검색·선택)
- **오늘의 운세** — `plannerApi.fortune` (Gemini lazy, PENDING 응답 시 3초 폴링 — `PlannerDashboard` 모달)
- **날씨** — `plannerApi.weather` (OpenWeather + Kakao reverse)
- **AI 사전 설문지** — `PlannerInsuranceDesign` 고급분석(`?analysis=advanced`) 전용 + `PlannerCustomerSurvey` 공개 페이지. `PlannerSurveyModal` (2-tab: 알림톡 발송/불러오기) + `plannerApi.survey`. 알림톡으로 발송 (NCP 검수 통과 2026-06-17). 비상 시 env 강제 SMS 폴백 가능. 응답은 백엔드 `FC_AI사전설문` 테이블 저장. 공개 라우트 `/survey/:token` 은 `App.tsx` 의 AppRouter 가 인증 분기 **이전에** 매칭 (인증 무관). 적용된 응답은 보고서 페이지 navigate state `survey` + `analysisLevel='advanced'` 로 전달. **크레딧포유 자격증명 입력(선택, 2026-06-23)**: 공개 설문 ② credit4u 동의 체크 시 ID/비번 입력란 노출(둘 다 채워야 전송, 비번은 서버 AES 암호화 저장) → 불러오기 시 `PlannerInsuranceDesign.onApply` 가 폼이 **빈 값일 때만** 채움 → 고객 픽 시 `getDetail` 이 채운 FC_고객 저장값이 항상 우선
- **AI 고급 보고서 (16-INDEX)** — `PlannerInsuranceReport` 가 `analysisLevel='advanced'` + 설문 적용 상태일 때 `plannerApi.advancedReport.getOrTrigger()` 호출 → 사주풀이와 동일 PENDING 응답 시 3초 폴링. ready 시 react-pdf 6 INDEX 신규 페이지(`SurveySummaryPage` / `PersonalityAnalysisPage` / `FinanceCoachingPage` / `CareerAnalysisPage` / `FamilyAnalysisPage` / `KeyConcernCoachingPage` + `RecommendedProductsFcPage` FC 전용 시책/수수료, 기본 OFF) 추가 — 공통 부품 `AdvancedPageChrome`. 사주 + advanced enrichment 둘 다 ready 일 때만 `reportWithSaju` 합성 → PDFViewer 1회 마운트(재렌더 차단). 자동 보관은 advanced 일 때 12s 지연. 로딩 stage 4단계(advanced 시 'AI 멘토링 코칭' 추가). Cover 타이틀은 advanced 일 때 '복합융질 퍼스널 멘토링 보고서'
- **ROOT AI 챗봇 FAB** — `PlannerChatbotFab` 가 `PlannerLayout` 에 마운트되어 모든 planner 페이지 우측 하단에 노출. 알림 팝업과 동일 패턴(FAB → 카드 팝업: 헤더/메시지 영역/입력창). 봇 메시지 좌측(회색, 아바타 `/chatbot.png`), 사용자 메시지 우측(보라). typing 인디케이터 3 dot bounce, 시각 표시(오전/오후 H:MM). 현재는 placeholder 응답 — 실 AI 연동은 백엔드 엔드포인트 만들면 fetch 한 줄로 교체 예정
- **편의 기능** (`PlannerConvenience*`, 사이드바 "편의 기능" = 보험 청구 하위, 아이콘 `/sidebar/tools.svg` outline) — 5개 하위 탭: ① **사주풀이** `PlannerConvenienceSaju` (`/planner/convenience/saju`) → `plannerApi.saju.compute(ctx)` = `POST /v1/fc/ai/saju-public` (**구독 불필요 무료** 엔드포인트, Gemini Pro 단일 호출 ~30s). 입력 이름·성별·생년월일·양음력·태어난시·분 → 종합분석 + 5운(건강/금전/가족/커리어/연애·결혼) 카드. ② **계산기 모음** `PlannerConvenienceCalculators` — 순수 프론트(갱신/비갱신·보험나이·면책감액·복리적립, 금액 입력은 `MoneyInput` 천단위 콤마). ③ **보험사 사이트** `PlannerConvenienceInsurerSites` + `src/constants/insurerSites.ts`(로고/전산·약관 URL/연락처, `logoScale` 개별 조정). ④ 진료내역 청구분석 ⑤ ROOT Talk = 아직 `PlannerPlaceholder`. 모든 탭 헤더는 `PlannerPageHeader` 사용
- **실험실 — 설계사 정보 조회** — `PlannerDevTestEmployee` (`/planner/dev-test/employee`) + `plannerApi.lab.eclean.lookup({name, uno})` + `components/fc/eclean/EcleanReport.tsx`. 이름·고유번호 입력 → 백엔드 e-클린 스크래핑 → react-pdf 2페이지(기본정보 + 신뢰도) PDFViewer 미리보기 + `이클린서비스_{이름}.pdf` 다운로드. 모집실적/교육정보는 본인 인증 흐름이라 제외. 페이지 셸은 `fch-page` (라이트/다크 자동). 평균 표는 column-major 레이아웃(rowspan 흉내 — react-pdf 미지원) 으로 라인 정렬 보장

**남은 mock 페이지** (백엔드 자체 미구현 / 우선순위 낮음):
- 대시보드의 예상 정산금, 영업궁합, 추천 보험 상품
- 일부 기획/CMS 화면

**공통 함정 — 새 페이지 작성 시 반드시 확인**:
- **★ 라이트모드 배경 검정 (새 탭/페이지 만들 때마다 반복되는 실수)**: FC 페이지는 **다크 기본 hex + `[data-theme="light"]` 오버라이드** 구조다. 페이지 셸·카드·탭 배경을 `var(--*)` 토큰만으로 지정하면 **라이트모드에서 배경이 검정으로 남는다**(토큰이 FC 다크 기준이라 라이트로 안 뒤집힘). 새 페이지는 반드시 **(1) 다크 hex 기본값 + (2) `[data-theme="light"] .xxx { background/color/border ... }` 오버라이드**를 한 쌍으로 작성할 것. 표준 값 — 페이지 셸: `#101015`→라이트 `#F8F9FA`(+text `#1C1C1C`) / 카드: `#191c23`→`#FFFFFF`, border `#2c2d33`→`#DBDBDE` / 버튼·인풋 surface: `#15171d`→`#FFFFFF`, border `#2c2d33`→`#E3E3E3` / muted 텍스트: `#9aa0ab`→`#696969`. 참고 구현: `.fcclm-page`/`.fcclm-card`, `.fcis-page`/`.fcis-card`(보험사 사이트). 텍스트/액센트/보더 등 **개별 색**은 `var(--accent)` 등 토큰 OK이지만 **surface 배경은 위 오버라이드 패턴 필수**.
- **새 탭 헤더/여백은 표준 부품으로**: 페이지 제목·설명은 커스텀 `<h1>`/`<p>` 대신 **`PlannerPageHeader`(title/subtitle)** 사용(고객관리와 동일 스타일). 콘텐츠 래퍼 padding 은 **데스크톱 `28px 36px`, 모바일 `20px`** 로 맞춰야 툴바~제목 여백이 다른 탭과 일치(`.fcc-content` 기준). 상단 0 으로 두면 제목이 툴바에 붙는다.
- **탭 좌우 패딩**: `.fcdd-tabs`/`.fcdd-tab` 기본 탭은 좌우 패딩이 없다(`padding: 12px 0`). 고객관리처럼 각 탭에 내부 좌우 패딩이 필요하면 `.{영역}-tabs .fcdd-tab { padding: 12px 10px; }` + `.fcdd-tab.active::after { left:0; right:0; }` 를 추가(고객관리 `.fcc-status-tabs` 패턴).
- **multipart 업로드/S3 다운로드**: `client.ts` 요청 인터셉터가 `FormData`일 때 `Content-Type` 헤더를 자동 제거하므로 직접 주입 X (boundary 깨져 415). S3 첨부 다운로드는 presigned URL을 `fetch` → `Blob URL`로 받아 `<a download>` 클릭 (브라우저 cross-origin 다운로드 경고 회피).
- **중복 인라인 SVG**: 페이지 안에 `function XxxIcon()` SVG 정의 금지 — `src/components/shared/icons.tsx` 에 추가 후 import.
- **색상 하드코딩**: `#064e3b` 같은 raw 색상값 금지 — `var(--accent)`, `var(--text-primary)` 등 CSS 변수만 사용 (다크/라이트 모드 자동 전환).
- **거대 페이지**: 단일 파일 500줄 초과 시 모달·패널·카드를 `src/components/fc/` 로 추출 권장. 기존에 큰 페이지는 그대로 유지하되 신규는 분리 원칙.

따라서 **이 가이드는 "현재 코드를 그대로 모방하라"가 아니라, "이 방향으로 점진 표준화한다"는 목표**입니다. 새 코드를 작성할 때는 가능하면 이 가이드의 권장을 따르고, 기존 코드 수정 시에는 기회가 있을 때 같이 정리하세요.

---

## 1. 영역 구조

```
src/pages/fc/                          # 26개 페이지 (PlannerXxx.tsx)
src/components/layout/
├── PlannerLayout.tsx                  # FC 루트 레이아웃 (Sidebar + Outlet)
├── PlannerSidebar.tsx                 # FC 전용 사이드바 (Material Symbols 아이콘)
└── PlannerEducationLayout.tsx         # 교육 섹션 중첩 레이아웃
```

라우팅은 `App.tsx`의 `PlannerRoutes()`에서 `/planner/*` 하위로 묶여 있습니다.

---

## 2. 디자인 시스템 (FC 전용)

### 사용하는 패턴
- **카드 그리드** — 대시보드/상품 목록/장바구니 (`PlannerDashboard`, `PlannerDbStore`, `PlannerCart`)
- **모달 다이얼로그** — 고객 등록, 결제 등
- **달력/스케줄** — `PlannerSchedule`
- **사이드바 + 메인** — `PlannerLayout` (헤더 없음, 사이드바에 메뉴/뱃지)
- **Material Symbols** 아이콘 — 사이드바 전용 (`<span className="material-symbols-outlined">`)
- **모바일 친화 폼** — 큰 입력 영역, 한 줄당 1~2개 필드

### 사용하지 않는 패턴 (관리자 영역 전용이라 FC에서는 부적합)
- `FilterArea` / `FilterRow` / `FilterField`
- `DataTable` (그리드 테이블)
- `FormTable` (라벨-값 그리드 폼)
- `OrgTree` (점포 트리)
- `BoardPage`

---

## 3. 공통 규칙 (모든 영역과 동일)

색상 변수·유틸 클래스 위치·빌드 검증 등의 공통 규칙은 루트 [`/CLAUDE.md`](../../../CLAUDE.md)를 그대로 따릅니다. FC 전용 예외는 없습니다.

---

## 4. FC 영역 권장 패턴 (점진 표준화 목표)

### 4-1. 아이콘은 공용 모듈로 흡수
페이지 안에서 `function SearchIcon() {...}`처럼 SVG를 정의하지 말고, `src/components/shared/icons.tsx`에 추가 후 import 사용:

```tsx
// ❌ 페이지 내부에 SVG 함수 정의 (현재 다수)
function CartIcon() {
  return <svg>...</svg>;
}

// ✅ 공용 아이콘 모듈 사용
import { CartIcon } from '../components/shared/icons';
```

사이드바 등 layout 영역의 Material Symbols는 그대로 사용 가능합니다 (`PlannerSidebar.tsx`).

### 4-2. 색상은 CSS 변수만
```tsx
// ❌ 현재 코드 (PlannerDbStore 등)
const PRODUCT_CATEGORIES = [
  { iconBg: '#064e3b' },
  { iconBg: '#1e3a8a' },
];

// ✅ 권장
const PRODUCT_CATEGORIES = [
  { iconBg: 'var(--accent-subtle)' },
  { iconBg: 'var(--bg-tertiary)' },
];
```

기존 디자인에 필요한 색상이 CSS 변수로 없으면 먼저 `index.css`에 변수로 추가 후 사용하세요.

### 4-2-1. FcSelect placeholder 톤은 같은 폼 input::placeholder 와 일치 ★ 자주 까먹음

같은 폼 안에 텍스트 input 과 FcSelect 가 섞여 있으면 placeholder 색을 명시적으로 통일하세요. FcSelect 의 기본 placeholder 톤이 다르면 시각적으로 어색해 보입니다.

```css
/* 영역별 wrapper 또는 부모 자손 셀렉터로 명시 */
.fcc-reg-select-wrap .fcdd-select--placeholder { color: #b2b5bd; font-weight: 400; }
.fccl-field         .fcdd-select--placeholder { color: #93969e; font-weight: 400; }
[data-theme="light"] .fcc-reg-select-wrap .fcdd-select--placeholder { color: #989898; }
[data-theme="light"] .fccl-field         .fcdd-select--placeholder { color: #989898; }
```

새 폼 페이지 만들 때: input placeholder 색 정한 직후 같은 폼의 FcSelect placeholder 색도 함께 매칭. 메모리 `feedback_select_placeholder_match_input.md` 참조.

### 4-3. mock → API 연동
```tsx
// ❌ 페이지 안 const CUSTOMERS = [{...}, {...}]
// ✅ src/api/에 도메인 모듈 추가 후 import
import { plannerApi } from '../api/planner';
useEffect(() => {
  plannerApi.getCustomers().then(res => setCustomers(res.data));
}, []);
```

응답 인터셉터가 backend wrapper를 자동 언래핑하므로 `res.data`만 사용 (루트 가이드 §API 패턴).

### 4-4. 드롭다운 표준 (확정)

**FC 영역의 모든 드롭다운은 `FcSelect` 컴포넌트를 사용한다.** (`src/components/fc/FcSelect.tsx`)

- native `<select>` 금지 (브라우저 기본 UI 일관성 안 맞음 + 다크모드 스타일 한계)
- 페이지 안에서 `useState(open)` + 자체 메뉴 div를 새로 만드는 패턴 금지 — 항상 `FcSelect` 사용

```tsx
import { FcSelect } from '../../components/fc';

const OPTIONS = ['전체', '대기', '진행', '계약', '취소'] as const;

<FcSelect
  value={status}
  onChange={setStatus}
  options={[...OPTIONS]}             // string[] 또는 { value, label }[]
  placeholder="상태 선택"             // value 가 옵션에 없을 때 표시
  width={200}                         // 선택 — 미지정 시 컨테이너 100%
  className="my-custom-wrap"          // wrap에 추가
  dropUp                              // 메뉴 위로 펼치기 (드물게만 사용)
  disabled={submitting}               // 비활성화
/>
```

**핵심 동작 — 모달 안에서도 안전:**
- `FcSelect`의 메뉴는 **`position: fixed` + `z-index: 10001`** 로 렌더링됨
- 이유: `.fc-modal-body`가 `overflow-y: auto`라 절대 위치 메뉴가 모달 footer/외부에 가려졌었음 (실제 발생 사례)
- 트리거 버튼의 `getBoundingClientRect()`로 좌표 계산, 외부 스크롤·리사이즈 시 자동으로 닫힘
- 메뉴 내부 스크롤(긴 옵션 리스트)은 `setOpen(false)` 안 되도록 예외 처리됨

**스타일 스펙 (`.fcdd-select` 유지):**
- height 42, border-radius 10, padding `0 14px`, font 14/500
- 라이트: bg `#FFFFFF`, border `#DBDBDE`, text `#404040`
- 다크: bg `#1A1C23`, border `#626468`, text `#e2e8f0`
- 우측 chevron-down (열림 시 180도 회전)
- 메뉴: 부모와 동일 bg/border + `box-shadow: 0 12px 32px rgba(0,0,0,0.35)` + 최대 240px 내부 스크롤

**dropUp이 필요한 시점:**
- 트리거가 화면 하단에 너무 가까워 아래로 펼치면 viewport 밖으로 나가는 경우만 한정
- 일반 모달에서는 fixed 포지셔닝으로 footer 위에 자연스럽게 떠 있으니 `dropUp` 불필요 (기본 false)

**커스텀 자동완성 (`fcba-dropdown` 등) 예외:**
- 키워드 입력 + hover index 기반 자동완성은 별 패턴 — `FcSelect` 강제 대상 아님
- 다만 모달 내부에 띄울 때는 동일하게 `position: fixed` 적용해서 클립 회피할 것

### 4-5. 거대 페이지 분리
한 파일이 ~500줄을 넘으면 모달/패널/카드를 별도 파일로 추출하세요. 권장 위치:

```
src/components/fc/
├── PlannerCustomerModal.tsx     # PlannerCustomers의 등록 모달
├── PlannerProductCard.tsx       # PlannerDbStore의 상품 카드
└── PlannerScheduleCalendar.tsx  # PlannerSchedule의 달력 뷰
```

> `src/components/fc/` 디렉터리는 아직 만들어지지 않았습니다. 첫 추출 시 함께 생성하세요.

---

## 5. PlannerLayout / PlannerSidebar 손댈 때 주의

- **사이드바 메뉴 추가/삭제**: `PlannerSidebar.tsx`의 메뉴 배열을 수정 (현재 12개 항목, 서브메뉴 지원, 뱃지 표시).
- **새 라우트 추가**: `App.tsx`의 `PlannerRoutes()` 안에 `<Route>` 추가.
- **교육 섹션 추가 페이지**: `PlannerEducationLayout` 하위 중첩 라우트로 연결.
- **PlannerTopBar.breadcrumb 자동 홈 prepend**: 컴포넌트 내부에서 모든 breadcrumb 앞에 `홈`(→`/planner/dashboard`)을 자동 추가. 호출처는 그 다음 단계만 넘기면 됨. 첫 항목이 이미 `홈`이면 중복 prepend X.
- **PlannerTopBar 카트 뱃지 — `PlannerCartContext` 자동 사용**: `PlannerLayout` 이 `PlannerCartProvider` 로 Outlet 을 감싸 모든 planner 페이지에서 `usePlannerCart()` 가능. TopBar 는 `cartCount` prop 우선, 미전달 시 Context 의 `count` 자동 사용 — 페이지마다 `cartCount={...}` 를 안 넘겨도 일관된 뱃지가 표시됨. `count === 0` 이면 뱃지 자체를 숨김(빈 카트 "0" 안 보이게). 카트 mutation 직후엔 `cartCtx?.refresh()` 한 줄로 동기화 (`PlannerCart` 의 4 mutation / `PlannerDbProductDetail` `PlannerEduDetail` 의 cart.add / `PlannerPaymentComplete` mount 시점). prop 으로 cartCount 를 넘기는 경우는 `PlannerCart` 자기 페이지에서 로컬 `totalCount` 가 더 정확해 우선 표시할 때만.

---

## 6. 보험분석 보고서 출력 (PlannerInsuranceDesign → PlannerInsuranceReport)

`/planner/claim/ai-analysis/design` → `/planner/claim/ai-analysis/report`. 자세한 흐름은 메모리 `reference_fc_insurance_report_flow.md`.

핵심 패턴:
- **좌측 고객정보 4종**(이름·생년월일·통신사·휴대전화) 미완성이면 NHIS/credit4u 인증 버튼 둘 다 `disabled` + 툴팁 안내
- **고객 검색 모달**: `mobileCarrier`/`credit4uId`/`credit4uPassword`가 응답에 있으면 해당 폼 state 자동 세팅 (비번은 password type이라 dot으로 표시)
- **자격증명 저장 트리거**:
  - 통신사 — 보고서 생성하기 클릭 시 (navigate 직전 fire-and-forget)
  - credit4u ID/PW — `CF-00000` 받은 직후 (1차 또는 resume) → 평문 전송 → 서버에서 AES 암호화 저장
- **보고서 페이지**: `navigate state`로 `{health, treatment, contract, customer}` 전달 → `buildReport()` → `ReportPreviewPanel`(PDF) — 좌측 "출력 항목 설정" 패널 + 우측 미리보기 2-컬럼
- **출력 항목 설정 패널** (`.fcir-output-panel`): 10개 INDEX 섹션 체크박스, 전체 선택 토글, 예상 페이지/선택 개수 표시. 항목 토글 시 PDF 의 해당 INDEX 와 목차 페이지에서 함께 제거, 인덱스는 활성 순서대로 재배정 (`Report.tsx` 의 `SECTION_LABELS` + `ALL_SECTION_KEYS` 가 단일 진실 소스). 자동 보관(S3 업로드)은 항상 풀 버전.
- **체크박스 즉시 반응**: `useDeferredValue(enabledSections)` 로 PDFViewer/다운로드 문서에만 지연 값 전달 → 좌측 UI 는 클릭과 동시에 갱신
- **입력 누락 경고**: ID/비번 비었을 때 카드 안 inline 에러 X → `FcModal` 팝업 통일
- **react-pdf 폰트 함정**: `fontStyle: 'italic'` 사용 금지 (Pretendard italic 미등록 → PDFViewer/Download 둘 다 throw). 메모리 `feedback_pdf_no_italic.md` 참조

---

## 6-1. 보험 청구 (팩스 전송 / 전체 청구 내역 / 보험사 번호)

서브메뉴 3종 — 모두 `/planner/claim/*` prefix.

| 경로 | 페이지 | 역할 |
|---|---|---|
| `/planner/claim` | `PlannerClaim` | 전체 청구 내역 — `GET /api/v1/fc/fax-claims` 페이지 조회 + 상태 chip(대기/전송중/성공/실패) |
| `/planner/claim/request` | `PlannerClaimRequest` | 팩스 전송 — 좌(미리보기 카드) + 우(수신처/성함/첨부) 1:1 |
| `/planner/claim/insurer-numbers` | `PlannerClaimInsurerNumbers` | 보험사 번호 관리 — 보험사·팩스번호·담당자번호·비고 CRUD, 행 클릭 → 수정 모달 |

**팩스 전송 핵심 패턴**:
- 수신처(원수사) 옵션 = `plannerApi.insurerNumber.getList()` 결과 (등록 0건이면 안내 placeholder)
- 성함 input = 고객 자동완성 (PlannerSchedule 고객 미팅 검색 패턴 미러, `plannerApi.customer.getList({keyword,size,sort})` 250ms debounce)
- 미리보기 카드: 첨부파일 있으면 이미지/PDF 직접 렌더 (`URL.createObjectURL` + `<iframe>` PDF), 없으면 placeholder
- 드롭존: dashed border, 높이 180, 안내 텍스트 14/regular/#1C1C1C + 13/regular/#989898
- 파일 썸네일: PDF는 `public/icons/pdf-icon.png`, 이미지는 실제 썸네일, 기타는 material-symbols `draft`
- 전송: multipart POST `/api/v1/fc/fax-claims` (files[]) → 즉시 응답, 발송은 백그라운드 — 성공 후 `/planner/claim` 으로 navigate

---

## 7. FC 영역 작업 전 체크리스트

루트 `CLAUDE.md`의 공통 체크리스트에 더해:

- [ ] 색상이 모두 `var(--*)`인가? (현재 코드도 수정 시 함께 정리)
- [ ] 페이지 안에 자체 `function XxxIcon()` SVG가 새로 추가되지 않았는가? (→ `icons.tsx`)
- [ ] 새 페이지를 만들었다면 mock이 아닌 `src/api/*` 모듈 호출 구조로 작성했는가?
- [ ] 단일 파일이 500줄을 넘지 않는가? (→ `src/components/fc/`로 분리)
- [ ] admin/user의 `FilterArea`/`DataTable`/`FormTable`을 잘못 가져다 쓰지 않았는가? (FC에는 부적합)
- [ ] 모바일 폭(예: 360~480px)에서도 레이아웃이 깨지지 않는가?
