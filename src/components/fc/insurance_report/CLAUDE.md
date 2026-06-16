# insurance_report 폴더 가이드

**AI · 빅데이터 기반 복합융질 보장분석 리포트** PDF 생성 시스템. `@react-pdf/renderer` 기반으로 NHIS 건강검진 + credit4u 보험계약 데이터를 받아 ~50페이지 종합 보고서를 만든다.

진입점: FC 영역 `/planner/dev-test/jongwan` 페이지의 "픽스처 / 조회" 버튼 → `Report.tsx`.

---

## 폴더 구조

```
insurance_report/
├── Report.tsx                        # 최상위 Document — 페이지 조립
├── Cover.tsx                         # 표지
├── IntroPage.tsx                     # 소개
├── RiskGuidePage.tsx                 # 위험도 등급 가이드
├── ContentsPage.tsx                  # 목차 (2열, 9개 INDEX)
├── IndexCover.tsx                    # 각 INDEX 표지 (재사용)
├── PageChrome.tsx                    # SectionHeader · CustomerStrip 공통 부품
│
├── HoldingsSummary.tsx               # INDEX1 — 보험계약 현황 + 보유 계약 리스트
├── OnePageCoverage.tsx               # INDEX1 — 한장 보장 현황 (38담보 매트릭스)
├── ContractDetailPage.tsx            # INDEX1 — 계약 1건당 1페이지 상세
├── HoldingsAppendix.tsx              # INDEX1 — 정적 안내 6종
├── PaymentHistoryPage.tsx            # INDEX1 — 청구 지급 내역
│
├── BioAgePage.tsx                    # INDEX2 — 생체나이
├── IndexOverallDisease/Cancer/Medical/Retirement.tsx  # INDEX3 — 종합 분석
├── HealthAnalysisPage.tsx            # INDEX4 — 건강분석 (정밀 검진 추천)
├── TreatmentPage.tsx                 # INDEX4 직후 — 진료/투약 (NHIS /nhis-treatment, 진료 1건=카드, 내부 처방약 미니 테이블)
├── DiseasePage.tsx                   # INDEX5 — 질병 1종/페이지 (9종)
├── CancerPage.tsx                    # INDEX6 — 암 1종/페이지 (10종)
├── RecommendedProductsPage.tsx       # INDEX7 — 이번달 추천 상품 (고객 strip 제거 + "현재 부족한 보장" 표 + 갭 매칭 카드 2페이지)
├── RecommendedProductsFcPage.tsx     # INDEX7 — FC 전용(시책·수수료 표시), 기본 OFF
├── SajuPage.tsx                      # INDEX8 — 사주풀이 ① 종합운세 (4기둥 + 4구역 + 월별 12개월)
├── SajuTojeongPage.tsx               # INDEX8 — 사주풀이 ② 토정비결 (본괘 + 풀이 + 12개월 표 + 종합 코멘트)
├── SajuIdiomsPage.tsx                # INDEX8 — 사주풀이 ③ 사자성어 5 + 음양오행 3-card / ④ 시각화 + 음양 비율 + 코칭 (한 컴포넌트 안에 두 Page)
├── IndexAppendix.tsx                 # INDEX9 — 부록
│
│   ── advanced 전용 (analysisLevel='advanced' 시 6 INDEX 추가, 16-INDEX 합계) ──
├── AdvancedPageChrome.tsx            # advanced 공통 부품 (PageBody / PageTitle / BlockLabel)
├── SurveySummaryPage.tsx             # INDEX10 — 설문 요약 (Q1~Q10 표)
├── PersonalityAnalysisPage.tsx       # INDEX11 — 성향 분석 (6대 축 + 접근법 카드)
├── FinanceCoachingPage.tsx           # INDEX12 — 재무 코칭 (현금흐름 + 대차 + 은퇴 시뮬)
├── CareerAnalysisPage.tsx            # INDEX13 — 직업/직군 (리스크 + 시나리오 4)
├── FamilyAnalysisPage.tsx            # INDEX14 — 가족 (구성원 + 샌드위치 + 결론)
├── KeyConcernCoachingPage.tsx        # INDEX15 — 핵심 고민 코칭 (Q10 + 4과제 + 로드맵 + 편지체 + 타임라인)
│
├── tokens.ts                         # 색상/폰트/간격 토큰 (FONT.family='NanumGothic')
├── fonts.ts                          # NanumGothic OTF 4종 vendor (한자 글리프 — KS X 1001 한자 커버)
├── utils.ts                          # 나이/날짜 계산
│
├── mapper.ts                         # CODEF 응답 → 도메인 모델 변환
├── coverage-matrix.ts                # 38담보 매트릭스 + 가입금액 합산
├── coverage-recommend.ts             # 권장금액 산출 (Python catalog 포팅)
├── family-history.ts                 # NHIS 11종 → Python 6요인 매핑
├── screening-data.ts                 # 정밀 검진 추천 룰 (암 10 + 심뇌 4 + 치매 1)
├── monthly-products-data.ts          # 이달의 추천 상품 데이터 (메가라이프 5월 상품전략)
├── disease-data.ts / cancer-data.ts  # 질병/암 페이지 정적 정보
│
├── engines/                          # 산출 엔진
│   ├── bio-age-engine.ts             # KDM + MLR (Kang 2018)
│   ├── heart-age-engine.ts           # NHIMC 2016 한국형 심장나이
│   ├── organ-age-engine.ts           # 신장/간/췌장/체형 (자체 분해)
│   ├── disease-risk-engine.ts        # Cox PH 9종
│   ├── cancer-risk-engine.ts         # NCC 2022 발생률 + 갑년 기반 흡연 팩터
│   ├── medical-cost-engine.ts        # Linear/Gamma + Survival
│   ├── lifespan-engine.ts            # Life Table + Gompertz
│   └── saju-engine.ts                # 백엔드 사주 endpoint 호출 (`POST /api/v1/fc/ai/saju`) + 한자 후처리
│
├── visual/
│   ├── HumanBody.tsx                 # 인체 다이어그램 (질병 9 / 암 10)
│   ├── OrganIcons.tsx                # 장기 아이콘
│   ├── PeerCompareBar.tsx            # 동년배 비교바
│   └── RiskGauges.tsx                # 8/5등급 위험도 게이지
│
├── PreviewPanel.tsx                  # 화면 미리보기 + PDF 다운로드
├── loadFixtures.ts                   # dev 전용 픽스처 로더
└── __fixtures__/                     # 픽스처 (gitignore됨)
    ├── jongwan/   (김종완)
    ├── second/    (황옥이)
    ├── third/     (송병태)
    └── fourth/    (장원기)
```

---

## 데이터 흐름

```
사용자 입력 (간편인증 / credit4u ID-PW)
        ↓
   src/api/codef.ts
        ↓
   HealthCheckupData / ContractInfoData / treatment(NHIS) (CODEF 원본 응답)
        ↓
   mapper.ts → buildReport({ health, contract, treatment, customer })
        ↓
   InsuranceReport (도메인 모델, treatments?: TreatmentVisit[] 포함)
        ↓
   computeSaju() (비동기 Gemini 호출, 결과는 estimates.saju에 주입)
        ↓
   (advanced 분기) advancedReport.getOrTrigger() (사주풀이와 동일 PENDING + 3s 폴링)
        → enrichment 를 reportWithSaju 에 합성 → 사주 + advanced 둘 다 ready 일 때만 PDFViewer 1회 마운트
        ↓
   Report.tsx → Cover/IntroPage/.../각 INDEX 페이지 (treatments 있으면 TreatmentPage 자동 삽입)
        ↓
   @react-pdf/renderer → PDFViewer + PDFDownloadLink
```

진료/투약 도메인:
- `types/insurance_report.ts`: `TreatmentMedication`, `TreatmentVisit`, `InsuranceReport.treatments?`
- `mapper.ts`: `mapTreatment(unknown) → TreatmentVisit[]` (URL-decode/숫자변환/날짜 desc)
- `TreatmentPage.tsx`: 진료 1회차=1블록(wrap=false), 상단 진료시작일·병원·진료유형 + 메타(내원/처방/투약 횟수) + 내부 처방약 미니 테이블 7컬럼

---

## INDEX 구성 (최대 10개 — 출력 항목 설정으로 동적 토글)

`Report.tsx` 의 `ALL_SECTION_KEYS` 가 단일 진실 소스. `enabledSections` prop 으로 활성 섹션만 PDF 에 포함하고, ContentsPage 와 각 IndexCover 의 번호는 활성 순서대로 1..N 으로 재배정된다.

### 데이터-주도 자동 생략 (2026-06-12)

`Report.tsx` 의 `sectionAvailable(k)` — 토글이 ON 이어도 데이터가 비면 enabledOrdered / idx / TOC / `on()` 에서 한꺼번에 제외. 현재 `treatment` 만 등록 (`report.treatments?.length > 0`). 신규 섹션에 데이터-주도 skip 이 필요하면 이 함수에 한 줄 추가하면 끝.

자동 보관(`reportArchive.upload`) 은 `enabledSections` 미지정 → 전체 풀 버전 PDF 로 저장. 토글 패널과 무관. 단, 데이터 빈 섹션은 풀 버전에도 빠짐 (sectionAvailable 통과 못 함). 의도적 — 빈 페이지는 분쟁 시점에도 의미 없음.

| 기본# | key | 섹션 | 페이지 |
|---|---|---|---|
| 1 | holdings    | 보유계약 리스트 | HoldingsSummary + OnePageCoverage + ContractDetailPage(다수) + HoldingsAppendix + PaymentHistoryPage |
| 2 | treatment   | 진료 및 투약 내역 | TreatmentPage (NHIS `/nhis-treatment`, `report.treatments?.length > 0` 일 때만) |
| 3 | bioAge      | 생체나이 분석 | BioAgePage |
| 4 | overall     | 종합 분석 | IndexOverallDisease/Cancer/Medical/Retirement |
| 5 | health      | 건강분석 | HealthAnalysisPage (정밀 검진 추천) |
| 6 | diseaseRisk | 질병 위험도 | DiseasePage × 9 |
| 7 | cancerRisk  | 암 위험도 | CancerPage × 10 |
| 8 | recommended | 이번달 추천 상품 | RecommendedProductsPage (2페이지) |
| 9 | saju        | 사주풀이 | SajuPage(①) + SajuTojeongPage(②) + SajuIdiomsPage(③/④, 두 Page) — 총 4 Page |
| 10 | appendix   | 부록 | AppendixStatsAndAnticancer + AppendixAdvancedAndActualLoss |

— 표지/소개/위험도 가이드/목차는 항상 포함 (토글 X)
— `SECTION_LABELS` (Report.tsx) 가 ContentsPage 및 IndexCover 의 한글/영문 라벨을 동시 공급

### advanced 분기 (analysisLevel='advanced' + 설문 적용 시 추가, 16-INDEX)

| 기본# | key | 섹션 | 페이지 |
|---|---|---|---|
| 10 | surveySummary       | 설문 요약 | SurveySummaryPage |
| 11 | personalityAnalysis | 성향 분석 | PersonalityAnalysisPage |
| 12 | financeCoaching     | 재무 코칭 | FinanceCoachingPage |
| 13 | careerAnalysis      | 직업/직군 | CareerAnalysisPage |
| 14 | familyAnalysis      | 가족 분석 | FamilyAnalysisPage |
| 15 | keyConcernCoaching  | 핵심 고민 코칭 | KeyConcernCoachingPage |
| —  | recommendedFc       | FC 전용 추천 (시책·수수료) | RecommendedProductsFcPage (기본 OFF) |

— Cover 타이틀은 advanced 일 때 '복합융질 퍼스널 멘토링 보고서'
— 로딩 stage 4단계 (advanced 시 'AI 멘토링 코칭' 추가)
— 자동 보관(`reportArchive.upload`) 지연: advanced 12s / 기본 6s

---

## 핵심 규약

### 1. Sentinel 값 처리 (CODEF 원본의 특수값)

| 원본 값 | 의미 | 처리 |
|---|---|---|
| `resCoverageAmount: '999999999999'` (9 8자리+) | 한도 없음 (해외여행 보험 등) | `mapper.normalizeAmount()` → 문자열 `'무한'` |
| `commEndDate: '99999999'` | 종신/평생 만기 | `formatYm()` → `'종신'` (HoldingsSummary, ContractDetailPage) |

### 2. 본인 명의 계약 필터링 (`isContractForCustomer`)

`mapper.ts`의 `isContractForCustomer(contract, customerName)` 사용. 자녀/타인 피보험자 계약을 보고서에서 제외.

**룰**:
1. 보장 레벨에 피보험자가 명시된 경우 — 본인이 한 명이라도 포함되면 본인 계약
2. 보장 레벨에 피보험자 정보 없음 (화재특종 등) — 계약 레벨 피보험자/계약자로 폴백 판단

**적용 위치**:
- `Report.tsx`: `detailContracts` + `customerPayments`
- `HoldingsSummary.tsx`: rows + totals 재계산
- `IndexOverallCancer.tsx`: 가입담보현황 표
- `coverage-matrix.ts` `computeJoinedAmounts(contracts, customerName)`: 본인 보장만 합산 (혼합 계약 대응)

### 3. SectionHeader fixed 동작

`PageChrome.tsx`의 `SectionHeader`는 기본 `fixed=true` (overflow 페이지마다 반복).
- `fixed={false}`: 첫 페이지만 표시 (HoldingsSummary, HealthAnalysisPage, RecommendedProductsPage, SajuPage, SajuTojeongPage, SajuIdiomsPage)
- `paddingTop={0}`: SectionHeader 내부 paddingTop 제거 (Page paddingTop을 쓰는 페이지에서)

### 4. Buffer 폴리필

`@react-pdf/renderer`가 `Buffer.isBuffer` 등 전역 Buffer를 참조함. `src/main.tsx`에서 `globalThis.Buffer`에 `buffer` npm 패키지를 주입.

```ts
import { Buffer } from 'buffer'
const g = globalThis as unknown as { Buffer?: typeof Buffer }
if (typeof g.Buffer === 'undefined') g.Buffer = Buffer
```

### 5. 픽스처

- 위치: `__fixtures__/{name}/{health,contract,profile}.json`
- gitignore: `src/components/fc/insurance_report/__fixtures__/**/*.json` (개인정보 포함, 절대 커밋 금지)
- 새 픽스처 추가 시 `loadFixtures.ts`의 `AVAILABLE_FIXTURES` 배열에 폴더명 추가
- `health.json`의 `resResultList[].resOriGinalData` (base64 PDF, 200KB~1.7MB)는 매핑에 불필요 → `<TRUNCATED:Nchars>` 형식으로 치환
- 픽스처 등록 후 dev 화면 픽스처 버튼에서 선택 가능
- third / fourth는 "🔒 익명 다운" 버튼도 함께 노출 — 이름·생년월일 마스킹된 PDF 다운로드

---

## 외부 API

모든 외부 API 호출은 **백엔드 module-100-fc 프록시 경유**. 클라이언트는 키/시크릿/RSA 암호화/프롬프트/폴백 로직을 알 필요 없음.

### Codef (백엔드 프록시)
- **NHIS 건강검진**: `POST /api/v1/fc/codef/health/{start,resume}`
- **credit4u 계약정보**: `POST /api/v1/fc/codef/contract/{start,resume}`
- 응답 body 는 CODEF 원본(`{result, data}`) 그대로 — `api/codef.ts` 의 `isSuccess`/`isContinue2Way` 그대로 사용
- 비밀번호는 평문으로 보내고 백엔드가 RSA 암호화 (jsencrypt 제거됨)

### Gemini 사주풀이 (백엔드 프록시) — 4 Page 구조
- **엔드포인트**: `POST /api/v1/fc/ai/saju`
- **입력**: `engines/saju-engine.ts` 의 `buildPromptContext()` 결과 (검진/위험도/보장갭 요약 JSON + customer.birthDate/calendarType/birthHour/birthMinute)
- 백엔드 책임:
  - **Deterministic 산출**: 4기둥 60갑자(`SajuPillarCalculator`), 오행 100분위(`SajuFiveElementCalculator`), 토정비결 본괘(`TojeongCalculator` + `KoreanLunarConverter`)
  - **AI 호출**: `gemini-2.5-pro` 전용 (flash 폴백 없음), 3-way **CompletableFuture 병렬** — main(①+④) / tojeong(②) / idiomsAndYinyang(③) 동시 호출 → 응답 35~40s
  - JSON 응답 파싱 + 한자 후처리. 본괘 풀이/종합 코멘트는 **정확히 3문장 제한 프롬프트** 적용
  - 전체 폴백 실패 시 `content=null` 반환 → 프론트 placeholder 처리
- **프론트 timeout**: `SAJU_TIMEOUT_MS = 120_000` (Phase C 추가 시 60s→120s 확장)
- API 키는 백엔드 `secrets-fc.yml` / SSM `/megalife/beta/gemini/*` 에 격리 (`VITE_GEMINI_API_KEY` 제거됨)

### Gemini AI 고급 보고서 (백엔드 프록시) — advanced 분기 전용
- **엔드포인트**: `POST /api/v1/fc/ai/advanced-report` (`plannerApi.advancedReport.getOrTrigger`)
- **입력**: `AdvancedReportContext` (surveyToken + customer + survey + bioAge + contractSummary)
- 백엔드 책임:
  - 사주풀이와 동일 lazy + 폴링 패턴 — `FC_고급보고서` 캐시 hit 시 즉시 READY, miss/90초 stale 시 PENDING + 비동기 트리거
  - `gemini-2.5-pro` **3-way 병렬 호출**: 성향+요약 / 재무+직업 / 가족+핵심고민 — 응답 합성 JSON 저장
  - `SurveyOptionDefaults`: 옵션만 응답한 케이스에서도 페이지가 비지 않도록 Q1·Q3·Q4·Q5·Q6·Q9 옵션별 통계 + 국가 통계 13종 주입
  - 호칭 강제 `customer.name + " 님"`, 이모지/군사 은유/과대평균 인용 금지
- **응답**: `{status: 'READY'|'PENDING'|'FAILED', payload?, errorMessage?}`. PENDING 응답 시 프론트 3초 폴링

---

## 페이지 분할 패턴

A4 한 페이지에 안 들어가는 콘텐츠는 명시적으로 여러 `<Page>`로 분할.

### HoldingsSummary (보유 계약 리스트)
- 1페이지: 1~6번 (분석 섹션 + 첫 6행)
- 이후 페이지: 11행씩 chunk → 별도 `<Page>` 각각 (no header/title) + 위/아래 50pt 동일 여백

### RecommendedProductsPage
- 1페이지: 갭 매칭 추천 카드 3개
- 2페이지: 신상품 라인업 8개 (2열 그리드)

### PaymentHistoryPage
- 단일 `<Page>`, 자동 wrap. 표 헤더는 `fixed`로 분할 페이지에 반복

### 일반 패턴
- 콘텐츠를 잘리지 않게 하려면 `<View wrap={false}>` 적용 — 들어갈 공간 부족하면 통째로 다음 페이지로
- 분할 페이지 위/아래 동일 여백 필요하면 `paddingTop: 50, paddingBottom: 50` 사용

---

## 환경 변수 (.env.local)

CODEF / Gemini 관련 키는 모두 **백엔드 `module-100-fc/secrets-fc.yml`** 로 이관됨. 프론트에는 더 이상 필요 없음.

---

## 향후 작업

- [x] ~~Gemini API 키 백엔드 프록시로 이전~~ (완료)
- [x] ~~CODEF client_secret 백엔드 프록시로 이전~~ (완료)
- [ ] 의료 마이데이터 (진료내역) 통합 시 사주풀이/추천 인사이트 강화
- [ ] 매월 갱신: `monthly-products-data.ts` (보험사 GA소식지 배포 후)

