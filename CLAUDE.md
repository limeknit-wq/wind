이 프로젝트는 윈도우에서 사용하는 프로그램인 Meganet이란 프로그램을 그대로 구현하는 프로젝트다.
Meganet을 개발한 업체로부터 덤프파일을 받아서 데이터와 테이블은 완벽하게 복구했다.
나머지 비지니스 로직을 복구중이다.
fiddler를 이용해서 request, response 정보를 이용해 복구할것이다.
아직 POST 요청은 할 단계가 아님

## 프로젝트 경로 및 환경

백엔드 디렉토리 /Users/kimkinam/Desktop/megalife/megalife-back
프론트 디렉토리 /Users/kimkinam/Desktop/megalife/megalife-front
정리표 https://docs.google.com/spreadsheets/d/16NGnFFJA8-lKPD0CCHaFNbBeeTYlTewtTq5xwRmO37Y/edit?usp=sharing
- Google Sheets API 수정 가능
  - GCP 프로젝트 `subway-schedule-476a7`의 서비스 계정 사용
  - 서비스 계정 이메일: `firebase-adminsdk-fbsvc@subway-schedule-476a7.iam.gserviceaccount.com`
  - 키 파일: `~/service-account.json`
  - 해당 서비스 계정이 이 스프레드시트에 편집자로 공유되어 있음
  - GCP 콘솔에서 Google Sheets API 사용 설정 완료
  - Python 라이브러리: `gspread` + `google-auth` (--break-system-packages로 설치됨)
서버 실행: `cd /Users/kimkinam/Desktop/megalife/megalife_back && ./gradlew :app:bootRun` (포트 8080)

---

## 자율 작업 가이드 (이 파일만으로 작업 가능하도록)

이 CLAUDE.md를 읽는 것만으로 다음 클로드 세션이 자율적으로 작업할 수 있어야 한다.
작업의 핵심은 **MegaNet 원본 화면을 100% 동일하게 재현**하는 것이다.

### 참조 자료 위치 (fiddler/ 디렉토리)
```
fiddler/
├── 1_인사조직/       (HR/조직 관련 화면)
├── 2_계약관리/       (계약 관련 화면)
└── 3_통계관리/       (통계/마감 관련 화면)
```
각 화면 디렉토리에 3종 파일:
- **`.png` (스크린샷)**: MegaNet 원본 UI — **필터 종류/배치/옵션값/라벨**의 정답
- **`.txt` (필드목록)**: 해당 화면 데이터 테이블의 **컬럼 헤더** 정의 (탭 구분)
- **`.saz` (트래픽)**: 실제 HTTP 요청/응답 — **데이터 건수 검증**용

### 파일명 규칙
파일명이 곧 필터 조건: `[메뉴경로]_필터_[조직]_[날짜범위]_[보험사]_[기타필터].확장자`
예: `통계관리_마감현황(본사DATA)_업적총괄_필터_조직메가라이프_조회기간 220101~220131_보험사생보교보생명.png`

---

## 프론트엔드 화면 구현 작업 절차

**작업 대상**: 프론트 소스 `/Users/kimkinam/Desktop/megalife/megalife-front/src/pages/`

### 1단계: 스크린샷(.png) 기반 필터 검증/수정

스크린샷은 MegaNet 원본 UI의 정답이다. 프론트엔드 페이지의 필터가 스크린샷과 불일치하면 수정해야 한다.

**검증 항목**:
1. **필터 종류**: 스크린샷에 있는 필터가 프론트에도 있는지 (예: 조직, 보험사, 계약구분, 관리구분, 조회기간, 계약상태, 수납상태, 상품구분, 납입방법, 재직구분, 사번 등)
2. **필터 옵션값**: 라디오/셀렉트의 옵션이 스크린샷과 동일한지
   - 예: 보험사 라디오 → 스크린샷에 "전체/생보/손보" 3개 있으면 동일하게
   - 예: 관리구분 → 스크린샷에 "수금사원/모집사원" 있으면 동일하게
3. **필터 배치/순서**: FilterRow 안에서의 배치가 스크린샷과 일치하는지
4. **기본 선택값**: 스크린샷에서 선택되어 있는 기본값과 프론트의 기본 state가 일치하는지
5. **필터 라벨**: 스크린샷의 라벨명("·조직", "·보험사", "·조회기간" 등)과 프론트 라벨 일치 여부

**주의사항**:
- 필터 value는 반드시 DB 실제 저장값 사용 (한글: '장기','일반' / 영문코드 금지)
- 프론트 상수 파일: `/src/constants/options.ts` — 가능하면 여기서 공통 옵션 가져올 것
- 페이지별 하드코딩된 옵션이 스크린샷과 불일치하면 스크린샷 기준으로 수정

### 1-1단계: 프론트-백엔드 파라미터 동기화 (필수)

**현재 문제**: 프론트에서 스크린샷 기준으로 필터를 추가/수정했지만, 백엔드 컨트롤러/서비스가 해당 파라미터를 아직 안 받는 경우가 많다.
프론트에서 보내는 파라미터가 백엔드에서 무시되면 필터가 작동하지 않는다.

**프론트 필터 수정 시 반드시 함께 확인할 것**:
1. 프론트 API 호출부 확인: `src/api/` 해당 API 파일에서 어떤 파라미터를 보내는지 확인
2. 백엔드 컨트롤러 확인: 해당 엔드포인트의 `@RequestParam` 목록과 대조
3. **프론트가 보내는데 백엔드가 안 받는 파라미터** → 백엔드 컨트롤러 + 서비스 + Specification에 추가
4. 백엔드 수정 범위:
   - **Controller**: `@RequestParam` 파라미터 추가
   - **Service**: 파라미터를 Specification/쿼리에 전달
   - **Specification** (JPA): 해당 필터 조건 추가 (equals, contains, between 등)
   - **DTO/Response**: 필요시 응답 필드 추가

**파라미터 이름은 스크린샷 기준**:
- 어떤 파라미터가 필요한지는 해당 화면의 `.png` 스크린샷에 보이는 필터가 정답
- 스크린샷에 있는 필터 → 프론트에 구현 → 백엔드에서도 받아서 처리
- 스크린샷에 없는 필터 → 프론트/백엔드 모두 불필요

### 2단계: 필드목록(.txt) 기반 테이블 컬럼 매칭

`.txt` 파일은 해당 화면의 데이터 그리드에 표시되어야 할 컬럼 목록이다.

**txt 파일 형식**:
- 탭 구분으로 컬럼 헤더 나열
- 다중 그리드 화면은 빈 줄로 섹션 구분 (예: 상단 목록 + 하단 상세)
- 괄호로 그룹 헤더 표시: `건수(생보계-생명보험)` → 상위 헤더 "생보계-생명보험" 아래 "건수"

**작업 방법**:
1. txt 파일에서 컬럼 목록 확인
2. 프론트 페이지의 테이블 컬럼 정의와 비교
3. 누락/초과/순서 불일치 컬럼 수정
4. 컬럼명(한글 헤더)이 txt와 일치하도록 맞춤
5. 백엔드 API 응답에 해당 필드가 있는지 확인 → 없으면 백엔드도 수정

### 3단계: SAZ 기반 데이터 건수 검증

아래 "Fiddler 검증 절차" 섹션 참조. 백엔드 비즈니스 로직이 구현된 화면에서 수행.

### 작업 우선순위
1. 스크린샷과 필터가 안 맞는 페이지 → **프론트 필터 수정 + 백엔드 파라미터 동기화** (가장 시급)
2. txt 컬럼과 테이블이 안 맞는 페이지 → 컬럼 수정
3. SAZ 건수 불일치 → 백엔드 비즈니스 로직 수정
4. 백엔드 미구현 화면 → 새로 구현

**주의**: 1번 작업 시 프론트만 고치고 백엔드를 안 고치면 필터가 동작하지 않는다. 반드시 프론트+백엔드 세트로 수정할 것.

### 작업 완료 후 기록
- 작업한 내용을 `meganet_clone_history/` 해당 모듈 파일에 기록
- 이 CLAUDE.md에 새로 발견한 필터 규칙/주의사항 추가

---

## Fiddler 검증 절차 (SAZ 파일 기반)

사용자가 SAZ 파일을 주면 아래 순서대로 검증한다:
``
1. **SAZ 추출**: ZIP 형식이므로 unzip으로 /tmp에 추출 → raw/ 폴더에 세션별 _c.txt(요청), _s.txt(응답) 파일
2. **요청 파라미터 파싱**: _c.txt에서 TX_NAME, ds_input 내 파라미터 추출 (바이너리 혼재이므로 strings 또는 직접 읽기)
3. **Fiddler 응답 Row 수 카운트**: _s.txt 바디에서 `<Row>` 태그 개수 카운트
4. **로컬 API 호출**: 동일 파라미터로 localhost:8080 API 호출, totalElements 확인
5. **건수 비교**: Fiddler Row 수 vs 로컬 totalElements
6. **차이 분석** (건수 불일치 시):
   - Fiddler 응답에서 보험사코드+증권번호(또는 계약코드) 키 추출 → /tmp에 저장
   - 로컬 응답에서 동일 키 추출 → /tmp에 저장
   - 집합 연산으로 누락/초과 건 식별
   - 누락 건의 사원코드 분포 분석 → 조직필터/스냅샷 문제인지 판별
7. **수정 후 재검증**: 코드 수정 → 서버 재시작 → 동일 API 재호출 → 건수 일치 확인
8. **결과 기록**: 해당 모듈의 검증 기록 파일에 **반드시** 기록 (분석 완료 후 즉시)

**중요**: SAZ 분석이 끝나면 항상 해당 모듈의 검증 기록 파일에 결과를 기록할 것.
기록 양식: SAZ파일명, TX_NAME, 엔드포인트, 컨트롤러/서비스, 파라미터, Fiddler건수, 로컬건수(수정전/후), 원인, 수정내용, 상태

### 주요 차이 원인 패턴
- **로컬이 부족**: 조직필터에서 마감 스냅샷 미적용 → 전출/퇴직 사원 누락
- **로컬이 부족**: Employee.storeCode 빈값 사원 → directStore(직상점포) 병행 검색 필요
- **로컬이 초과**: 필터 조건 누락 또는 다른 비지니스 로직 차이
- **빈키/아티팩트**: Fiddler chunked encoding 마커(2000/1ffe/1fff)가 XML에 끼어 키 파싱 오류 → 실질 차이 아님
- **SAZ 파싱 필수**: 응답 XML 파싱 전 반드시 HTTP chunked encoding 마커 제거 → `re.sub(b'\r\n[0-9a-fA-F]+\r\n', b'', raw)` 적용
- **GA 테이블 필드명 주의**: 로컬 API의 partnerCompany = Fiddler의 보험사코드

조회 필터 위주로 비지니스 로직을 구현해야함
필터시 주의 사항을 앞으로 작업할때마다 여기에 지속적으로 기록해서 다음 클로드 작업시 반영하도록 할 것

프론트엔드
- FilterField.tsx에 getStoreCode() 유틸 함수 추가 — 4단계 tuple [string,
  string, string, string]에서 가장 깊은 값 추출
- 93개 페이지: orgValues 상태 + OrgFilter UI 연결 + storeCode:
  getStoreCode(orgValues) API 파라미터 전달
- 8개 API 파일 (src/api/): 모든 inline params 타입에 storeCode?: string 추가
- 30개 UI 전용 페이지: OrgFilter UI만 연결 (백엔드 엔드포인트 미구현)

백엔드 (이전 세션)
- module-0-common에 OrgFilterService 인터페이스 생성 — Javadoc으로 사용법/코드
  예시 문서화
- module-2-hr의 OrganizationService가 구현체
- findDescendantStoreCodes(): BFS로 하위 조직 코드 전체 조회
- resolveEmployeeCodesByStoreCode(): 조직 → 소속 사원코드 Set 변환
- module-3-contract 등에서 OrgFilterService로 의존성 변경

orgStore.ts 트리 빌드 수정
- 루트 노드(메가(주)) 감지 로직 수정: directStoreCode가 map에 없는 값("0")을
  가리키는 경우 루트로 인식
- 1단계 드롭다운에 19개 회사 정상 노출 확인

## 조직 필터 + 마감 스냅샷 패턴 (앱 전체 적용 필수)

### 문제
- 현재 사원마스터(Employee.storeCode)만으로 조직 필터를 하면, 전출/퇴직된
  사원의 계약이 누락됨 (storeCode가 비어있거나 다른 조직으로 변경)
- MegaNet은 SY_마감_사원마스터 (월도별 스냅샷)을 기준으로 조회하므로 결과가 다름

### 해결 패턴
1. **마감 스냅샷 우선**: contractDateFrom에서 performanceMonth(YYYYMM) 도출
2. `SyClosingStoreMaster`(SY_마감_점포마스터)에서 해당 월도의 점포 계층을 BFS 탐색
3. `SyClosingEmployeeMaster`(SY_마감_사원마스터)에서 해당 점포 소속 사원코드 조회
4. **폴백**: 스냅샷 데이터가 없으면 기존 `OrgFilterService.resolveEmployeeCodesByStoreCode()` 사용

### MSSQL IN절 2100 파라미터 제한
- 사원코드 2000개씩 청크 분할하여 여러 번 쿼리 후 합집합
- 모집사원코드(recruit) + 수금사원코드(collection) 각각 별도 쿼리 후 merge
- composite key (보험사코드 + 증권번호)로 중복 제거

### 관련 테이블/엔티티
- `SY_마감_점포마스터` → SyClosingStoreMaster (module-9-system)
  - PK: performanceMonth + storeCode
  - directStoreCode로 점포 계층 구성
- `SY_마감_사원마스터` → SyClosingEmployeeMaster (module-9-system)
  - PK: performanceMonth + employeeCode
  - directStoreCode가 사원의 해당 월도 소속 점포

### Repository (module-9-system)
- SyClosingStoreMasterRepository: findByPerformanceMonth()
- SyClosingEmployeeMasterRepository: findByPerformanceMonthAndDirectStoreCodeIn()

### 참고 구현: ContractClosingService.java (module-3-contract)
- resolveEmployeeCodesByClosingSnapshot(): 마감 스냅샷 기반 사원코드 조회
- searchNewContractClosingAll(): 청크 분할 + recruit/collection OR 합집합

### 적용 시 주의사항
- module-3-contract/build.gradle에 `api project(':module-9-system')` 의존성 필요
- 날짜 범위가 있는 조회에서만 적용 (날짜 없으면 폴백)
- 모든 마감 관련 조회 페이지에 동일 패턴 적용 필요
- **resignedYn 필터 주의**: SY_마감_사원마스터의 퇴직여부는 'Y'/'N'이 아니라 'T'/'F' 값 사용
  - 반드시 `!"Y".equals(e.getResignedYn()) && !"T".equals(e.getResignedYn())` 으로 양쪽 체크
  - Employee(사원마스터)는 'Y'/'N' 사용, SyClosingEmployeeMaster(마감사원마스터)는 'T'/'F' 사용

### MSSQL IN절 청크 사이즈 정책
- **ContractService 계약마스터/GA 메인 쿼리**: `500` 청크 (대형 테이블 → MSSQL 옵티마이저가 인덱스 시크 선택)
- **ContractClosingService 신계약마감 쿼리**: `2000` 청크 (500일 때 33.3s → 2000일 때 ~1s)
- **Enrichment 쿼리 (사원명, 마감스냅샷)**: `2000` 청크 (작은 테이블 → 라운드트립 최소화)
- **소형 테이블 쿼리 (유지율, 확인서출력, 쉐어)**: `2000` 청크
- MSSQL 하드 리밋: 2100 파라미터 → 2000이 안전 최대치
- 계약마스터에 인덱스 추가됨: `idx_계약마스터_수금사원코드`, `idx_계약마스터_모집사원코드`, `idx_계약마스터_계약일자_수금사원`, `idx_계약마스터_계약일자_모집사원`, `idx_계약마스터_최종납입월도`
- **주의**: 500↔2000 변경 시 반드시 실측 벤치마크로 확인할 것 (MSSQL 쿼리 플랜이 청크 사이즈에 따라 극적으로 달라짐)

### managementMode 기본값 = "1" (수금사원)
- MegaNet 기본 초기관리구분: MNG_GUBUN=1 (수금사원)
- managementMode=null → "1"로 기본 설정 (searchContractsAll, searchContractsGaAll)
- "1": 수금사원코드 기준만 조직필터, "2": 모집사원코드 기준만

### 수금이관 대응 패턴 (계약현황 등 적용)
- **문제**: 모집사원코드=NULL + 수금사원이 계약일자 시점 스냅샷에 없는 계약 누락
  - 수금이관으로 나중에 배정된 사원(M4326xx~)은 과거 스냅샷에 미존재
  - 해당 기간 계약 634건이 모집사원코드=NULL (DB 전체 기준)
- **해결**: 수금사원 매칭에 현재 Employee 테이블도 병행 사용
  - 모집사원: 마감 스냅샷 사원코드만 사용 (계약 시점의 조직 반영)
  - 수금사원: 마감 스냅샷 + 현재 orgFilterService 합집합 (수금이관 반영)
- **적용 파일**: ContractService.searchContractsAll(), searchContractsGaAll()

### contractType=NULL 포함 필터
- MegaNet은 contractType=장기 조회 시 계약구분=NULL인 건도 포함
- `ContractMasterSpecification.contractTypeEquals()`에서 `cb.or(equals, isNull)` 처리
- GA Specification도 동일 적용

### 원수사 미응답 건 제외 (DTO 레벨)
- **계약상세상태=01(미결) + 계약상태_원수사=빈값** → 제외 (93건 감소)
- **계약상세상태=06(반송) + 계약상태_원수사=빈값** → 제외 (2건 감소)
- GA 테이블에는 계약상태_원수사 컬럼 없음 → Spec 레벨 불가, DTO 레벨 필터 필수
- 적용 위치: ContractService.searchContractsResponse() 내 merged 후 stream filter

### 미유지(연체,실효) 조직필터 패턴
- **현재 Employee 테이블 기준** (마감 스냅샷 아님) — 미유지는 현재 수금 담당자 기준 조회
- **수금사원코드만 사용** (모집사원코드 미사용) — Fiddler 응답에 모집사원코드 컬럼 없음
- Employee.storeCode + Employee.directStore 양쪽 검색 필수
- 적용 파일: `ContractService.searchOverdueLapsedResponse()`

### 미유지(연체,실효) 수납상태 계산 로직 (계약마스터_통계_미유지V 기반)
- **저장 프로시저**: `P_OverdueORLapsedContract_미유지_연체실효`
- **VIEW**: `계약마스터_통계_미유지V` — 수납상태를 `datediff(month, 최종납입월도, getdate())`로 동적 계산
- **gap = (현재년월) - (최종납입월도)** (월 단위 차이)
  - 일반: gap==2→연체, gap==3→실효예정, gap>3→실효
  - **농협 예외**: ISR116(NH생명)/ISR212(농협손보)는 gap==3→연체, gap==4→실효예정, gap>4→실효
- **VIEW 필터 조건** (computeCollectionStatus에 전부 반영):
  - 계약상태=C01(유지) 필수 (C07/C06/C08은 '실효' 직접 반환)
  - 계약구분 NOT IN ('자동차','일반')
  - 납입주기='월납'
  - 계약상세상태 NOT IN ('05','07','08','09','10','11','14','16','17','18','19','20','21','22')
  - 최종납입월도 ISDATE 유효성 검사
- **미사용 파라미터** (저장 프로시저에서 주석처리됨 — Specification에서 제외):
  - 계약년월시작/종료 (lastPaymentMonthBetween)
  - 시작회차/종료회차 (lastPaymentInstallmentBetween)
  - 상품종류 (productGroupContains)
- **Fiddler 비교 시 주의**: getdate() 시점 차이로 수납상태가 변동 → 저장 프로시저 직접 실행으로 비교

### 신계약 마감조회 반송+미결 건 제외
- `contractDetailStatus='06'(반송)` AND (`contractStatusInsurer`='' 또는 '미결') → 제외
- 적용 파일: `ContractClosingService.searchNewContractClosingResponse()` — stream filter 추가

### 프론트엔드 필터 값은 반드시 DB 실제 값과 일치시킬 것
- RadioFilter/SelectFilter의 `value`는 DB 컬럼의 실제 저장값을 사용해야 함
- 예: 계약구분 → `'장기'`, `'일반'` (영문 `'longterm'`/`'general'` 사용 금지)
- `DailyReport.tsx`는 올바르게 한글 값 사용, `ContractStatusHQ.tsx` 등 5개 파일은 수정 완료
- 새 필터 추가 시 반드시 DB 값 확인 후 매핑할 것

### XPLATFORM SSV 바이너리 파싱 규칙
- 요청 바디는 `application/octet-stream` (XPLATFORM SSV 포맷)
- 행 마커: `6d 00 [rows LE 2B] [cols 1B]` (예: `6d 00 01 00 19` = 1행 25열)
- NULL 값: 2바이트 `00 00`
- 문자열 값: 4바이트 헤더 `00 15 00 [LEN]` + UTF-8 데이터 (빈 문자열 = LEN=0)
- 열 순서는 ColumnInfo 섹션의 Column 정의 순서와 동일

### 통계 화면 보험료 필드 매핑 규칙

수수료상세_사원(CommissionDetailEmployee) 필드와 MegaNet 통계 화면 컬럼 매핑:
- **월초보험료(초회보험료)** = `paidPremium` (납입보험료) — 그대로 합산
- **월납화보험료** = `paidPremium / 납입주기계수` — 계약마스터(ContractMaster.paymentCycle) 조회 필요
  - 월납: ÷1, 2월납: ÷2, 3월납: ÷3, 6월납: ÷6, 연납: ÷12, 일시납: 0 (제외)
  - 구현: `StatsService.calcMonthlyNormalized()` + `getPaymentCycleDivisor()`
- **환산보험료** = `convertedPremium` (DB 환산보험료) — 사업단DATA에서 실제값 사용 확인 (본사DATA에서는 0이었으나 사업단DATA에서 DB값 확인)
- **총보험료** = 월초보험료와 동일
- `settlementMonthPremium` (정산월초): 항상 0

### 통계 검증 공통 잔여 차이 (본사DATA, ISR101 기준)
- **이은경(M430069) ↔ 이호문(M430540)**: 2건/56,545원 귀속 차이 — MegaNet SP 내부 사원 귀속 로직
- **김미화(M432117)**: 1건/20,000,000원 추가 — MegaNet SP 내부 제외 조건 추정
- 위 2건 차이는 #1 영업일보, #3 업적총괄, #4 보험사별현황, #6 부문별업적순위에서 동일하게 나타남
- #5 월별업적현황은 김미화 포함(6건) → 건수/월초 완전일치 (월납화는 일시납=0 처리)

## Fiddler 검증 완료 목록

### Fiddler 디렉토리 구조
- `fiddler/1_인사조직/`, `fiddler/2_계약관리/` 등 메뉴 구조별 정리
- 각 디렉토리에 `.saz`(트래픽 캡처), `.png`(스크린샷), `.txt`(해당 화면에서 사용하는 MegaNet DB 테이블 필드 목록) 파일 포함

### Fiddler 데이터 출처
- Fiddler SAZ 파일은 MegaNet 원본 서버(`mega.megafn.com:4050`)에서 캡처한 HTTP 트래픽
- SAZ 내부 구조: `raw/N_c.txt`(요청), `raw/N_s.txt`(응답), XML 형식 바디
- MegaNet은 XPLATFORM 기반, `application/octet-stream`으로 바이너리+텍스트 혼재 전송
- 응답 XML의 `<Row>` = 1건의 데이터, composite key는 보험사코드+증권번호 (GA는 계약코드)
- 일부 레코드는 보험사코드 또는 증권번호가 빈값 → XML self-closing tag(`<Col id="..."/>`) 패턴
- **주의**: 계약등록(사업단) TX_NAME(`ContractRegF_sa_conList_s`)은 ContractMaster + ContractMasterGa UNION 조회

### 모듈별 상세 검증 기록
- **인사조직 (module-2-hr)**: `meganet_clone_history/2_hr.md`
- **계약관리 (module-3-contract)**: `meganet_clone_history/3_contract.md`
- **통계관리 (module-4-stats)**: `meganet_clone_history/4_statistics.md`

## Fiddler 참조 파일 인벤토리

총 158개 파일 (29 txt, 65 saz, 64 png) — 아래는 화면별 매핑

### 1_인사조직 (44 png, 42 saz, 17 txt)
| 화면 | png | txt | saz | 프론트 페이지 경로 |
|------|-----|-----|-----|-------------------|
| 조직(지점코드) 관리 | O | - | O | `2_hr/0_org-basic/` |
| 조직현황 | O | - | O | `2_hr/0_org-basic/` |
| 보험사지점코드조회 | O | - | O | `2_hr/0_org-basic/` |
| 보험사지점코드관리(본사) | O | - | O | `2_hr/0_org-basic/` |
| 협회_개설,변경,폐점 신청 | O | - | O | `2_hr/0_org-basic/` |
| 협회_지점현황 | O | - | O | `2_hr/0_org-basic/` |
| 직무담당 연락망 (사업단/지점) | O×2 | - | O | `2_hr/0_org-basic/` |
| 보험사전산신청 | O | - | O | `2_hr/1_branch-asset/` |
| 사업단(전산,비품)관리 | O | - | O | `2_hr/1_branch-asset/` |
| 후보자등록 | O | - | O | `2_hr/2_candidate/` |
| 재입사(전출입)신청 | O | - | O | `2_hr/2_candidate/` |
| 사원정보(관리자) | O | - | O | `2_hr/3_employee/` |
| 사원정보 | O | - | O | `2_hr/3_employee/` |
| 사원현황조회 | O | - | O | `2_hr/3_employee/` |
| 지점별 재적 | O | - | O | `2_hr/3_employee/` |
| 사용인코드(사업단/보험사/사원) | O×3 | - | O | `2_hr/3_employee/` |
| 보수교육관리 | O | - | O | `2_hr/3_employee/` |
| 위촉신청(지점) | O | **O** | O | `2_hr/4_insurance-app/` |
| 위촉신청관리(사업단,본사) | O | **O** | O | `2_hr/4_insurance-app/` |
| 보험사해촉신청 | O | **O** | O | `2_hr/4_insurance-app/` |
| 보험사소속이동신청 | O | **O** | O | `2_hr/4_insurance-app/` |
| 보험사지점코드신청 | O×2 | **O** | O | `2_hr/4_insurance-app/` |
| FC인사양식 | O | **O** | O | `2_hr/4_insurance-app/` |
| 퇴사신청관리 | O | **O** | O | `2_hr/5_resignation/` |
| 증명서발급관리 | O | **O** | O | `2_hr/6_certificate/` |
| FC소득신고리스트 | O | **O** | O | `2_hr/6_certificate/` |
| 서울보증보험관리 | O×3 | **O** | O | `2_hr/7_financial-guarantee/` |
| 재정보증이력조회 | O | **O** | O | `2_hr/7_financial-guarantee/` |
| 법원서류관리 | O | **O** | O | `2_hr/7_financial-guarantee/` |
| 본사(전산,비품)관리 | O | **O** | O | `2_hr/8_office-staff/` |
| 법인서류신청 | O | **O** | O | `2_hr/9_business-support/` |
| 사용인감대장 | O×2 | **O** | O | `2_hr/9_business-support/` |
| 사업단비번관리 | O | **O** | O | `2_hr/9_business-support/` |

### 2_계약관리 (13 png, 15 saz, 0 txt)
| 화면 | png | txt | saz | 프론트 페이지 경로 |
|------|-----|-----|-----|-------------------|
| 신계약 마감조회(전월) | O | - | O | `3_contract/0_contract-hq/` |
| 계약현황(본사) | O | - | O | `3_contract/0_contract-hq/` |
| 계약현황 본사(조직) | O | - | O | `3_contract/0_contract-hq/` |
| 미유지(연체,실효) | O | - | O | `3_contract/0_contract-hq/` |
| 유지율(확정) | O | - | O | `3_contract/0_contract-hq/` |
| 유지율(고액) | O | - | O | `3_contract/0_contract-hq/` |
| 계약등록(사업단) | O | - | O | `3_contract/1_contract-bu/` |
| 계약현황 사업단(조직) | O | - | O | `3_contract/1_contract-bu/` |
| 계약간편등록(사업단) | O | - | O | `3_contract/1_contract-bu/` |
| 쉐어현황 | O | - | O | `3_contract/1_contract-bu/` |
| 확인서출력 | O | - | O | `3_contract/2_product-compare/` |
| 수금이관 조회 | O | - | O | `3_contract/3_collection-transfer/` |

### 3_통계관리 (12 png, 8 saz, 12 txt)
본사DATA와 사업단DATA 각각 동일 6개 화면
| 화면 | png | txt | saz | 프론트 페이지 경로 |
|------|-----|-----|-----|-------------------|
| 영업일보(인별,조직) | O×2 | **O×2** | O | `4_stats/` |
| 보험사별 실적순위 | O×2 | **O×2** | O | `4_stats/` |
| 업적총괄 | O×2 | **O×2** | O | `4_stats/` |
| 보험사별현황 | O×2 | **O×2** | O | `4_stats/` |
| 월별업적현황 | O×2 | **O×2** | O | `4_stats/` |
| 부문별업적순위 | O×2 | **O×2** | O | `4_stats/` |

### 프론트↔Fiddler 매핑 규칙
- 프론트 `src/pages/` 번호 = Fiddler 디렉토리 번호와 1칸 차이
  - fiddler `1_인사조직` → 프론트 `2_hr`
  - fiddler `2_계약관리` → 프론트 `3_contract`
  - fiddler `3_통계관리` → 프론트 `4_stats`

---

## xadl 정적 분석 파이프라인 (2026-05-05 추가)

기존 fiddler 워크플로우는 **서버 동작(ground truth)** 검증용으로 유지. xadl 정적 분석은
**전 화면 메타데이터 일괄 추출** 용도로 추가 — 캡쳐 안 한 화면까지 커버.

### 디렉토리 구조 (`xadl/`)

```
xadl/
├── source/                              # 원본 xfdl/xadl 459개 (mega.megafn.com에서 다운)
│   ├── MegaNet.xadl                     # 엔트리 (앱 쉘)
│   ├── default_typedef.xml              # URL alias 정의 (frame::, Insaorg:: 등)
│   ├── globalvars.xml                   # 전역 변수 + Dataset 정의 (gds_menu, gds_userInfo 등)
│   ├── frame/    (9 xfdl, 앱 프레임/로그인)
│   ├── Insaorg/  (91 xfdl)              # 인사
│   ├── Pay/     (143 xfdl)              # 수수료 (가장 큼)
│   ├── Contract/ (45 xfdl)              # 계약
│   ├── Company/  (47 xfdl)              # 회사/권한
│   ├── Risk/     (48 xfdl)              # 리스크
│   ├── Account/  (27 xfdl)              # 회계
│   ├── Statics/  (19 xfdl)              # 통계
│   ├── Mypage/   (11 xfdl)              # 마이페이지
│   ├── Car/       (7 xfdl)              # 자동차
│   ├── Community/ (5 xfdl)              # 게시판 (메뉴 198개가 5개 xfdl 공유, BOARD_ID로 구분)
│   ├── Promotion/ (3 xfdl)
│   └── Report/    (1 xfdl)
├── menu.csv                             # SY_MENU_MST에서 추출 (709행, URL 컬럼이 xfdl 경로)
├── parse_xadl.py                        # transaction/Dataset/Script 추출 파서
├── diff_controllers.py                  # 1차 갭 분석 (직접 매칭)
├── translate_diff.py                    # 2차 갭 분석 (번역 매핑 적용 ★ 메인)
└── analysis/
    ├── api_catalog.csv                  # 1755 transaction 호출 (file, line, inDs, outDs, args, callback)
    ├── datasets.csv                     # 41,204 Dataset 컬럼 (id, type, size)
    ├── xadl_params.csv                  # 207 xadl args 고유 파라미터
    ├── backend_params.csv               # 146 백엔드 @RequestParam 고유
    ├── translation_table.csv            # 113 KO/EN 매핑 (편집 가능)
    ├── controller_gap_report.md         # 갭 리포트 4개 섹션
    └── scripts/                         # 457개 화면 Script .js로 분리 추출
```

### 재실행 방법

Python: `C:\Users\SBT\AppData\Local\Programs\Python\Python312\python.exe`

```powershell
# 메인 파서
python xadl/parse_xadl.py xadl/source xadl/analysis

# 갭 분석 (백엔드 .java 파싱 포함)
python xadl/translate_diff.py
```

### 핵심 발견

1. **transaction wrapper는 `fsp_callService(svcID, url, inDs, outDs, args, callback, async)`**
   - XPlatform 표준 `transaction()`의 프로젝트 wrapper. 시그니처 동일.
   - `svcID`/`url`은 거의 빈 문자열로 호출됨 → wrapper가 form context로 자동 결정 (정적 분석 한계)
   - inDs/outDs/args/callback은 풍부 (각 99%/99%/90%/93% 채워짐)

2. **xadl args는 한국어 + XPlatform 약어, 백엔드는 100% camelCase 영문**
   - 직접 매칭 0건 (case-insensitive로도 1건만)
   - `translation_table.csv`로 113개 매핑 hand-craft → 매칭 39건
   - 백엔드 추가 후보(impl-gap) 26건 식별

3. **메뉴 → xfdl 경로 매핑은 DB의 `SY_MENU_MST.URL` 컬럼**
   - 베타 RDS 접속해서 추출함 (709행, 그 중 453 unique URL)
   - URL 형식: `prefix::filename.xfdl` (예: `Insaorg::SawonRegPgm.xfdl`)
   - prefix는 `default_typedef.xml`의 alias로 실제 폴더 매핑

### 베타 RDS 접속 정보 (SY_MENU_MST 같은 시스템 테이블 조회용)

```
host: beta-mssql-rds-public.c74aeios2tah.ap-northeast-2.rds.amazonaws.com:1433
db  : mega2014
auth: admin / 11111111  (application-beta.yml 참조)
```

PowerShell `System.Data.SqlClient`로 직접 접속 가능 (sqlcmd 없이도).

⚠️ application-beta.yml에 DB 비밀번호 + AWS access key 평문 — 개선 필요.

### 백엔드 구현 자동화 가능 영역 — 무엇이 쉬워졌나

| 레이어 | 자동화 정도 | 근거 |
|---|---|---|
| Controller 시그니처 (URL, method, @RequestParam) | ★★★★★ | api_catalog.csv |
| Request/Response DTO 클래스 (필드/타입/크기) | ★★★★★ | datasets.csv |
| Validation 어노테이션 (@Size, @NotNull) | ★★★★ | Dataset.size + Script if문 |
| Permission (@PreAuthorize 메뉴 룩업) | ★★★★ | menu.csv BTN_* |
| JPA Specification 필드 매핑 | ★★★ | 한국어 컬럼끼리 매칭 |
| Service 메서드 본문 (비즈니스 로직) | ★ | 여전히 fiddler+DB 필요 |
| 저장 프로시저 동작 (gap 계산 등) | - | xadl로는 못 얻음 |

### CLAUDE.md "1-1단계 (프론트↔백엔드 파라미터 동기화)" 자동화

기존: 화면 들어가서 발견 → 백엔드 수정 (반복 노동)
지금: `controller_gap_report.md` "1) 구현 갭" 섹션에 26개 자동 정리됨.
다음 화면 작업 시 그 화면의 `api_catalog.csv` 행만 보면 끝.

### 추출 완료 영역 (extract_all.py 실행 결과)

`xadl/extract_all.py` 실행으로 아래 항목 모두 CSV로 추출됨. 재실행:
```powershell
python C:\Users\SBT\Desktop\megalife\megalife-back\xadl\extract_all.py
```

| CSV 파일 | 행 수 | 내용 | 활용처 |
|---|---:|---|---|
| `bindings.csv` | 2,206 | UI 컨트롤 ↔ Dataset 컬럼 (`compid`, `propid`, `datasetid`, `columnid`) | 필터 UI 자동 생성, JPA Spec 매핑 |
| `labels.csv` | 11,724 | Static 한국어 UI 라벨 | Swagger description, DTO 주석, i18n |
| `grid_columns.csv` | 59,245 | Grid Cell 표시 컬럼 + 헤더(한국어) + displaytype | Response DTO 노출 필드 식별 |
| `dataset_rows.csv` | 6,537 | Dataset 내 정적 코드 데이터 | 코드 마스터 시드, 선택지 목록 |
| `formats.csv` | 1,806 | Format/MaskEdit 마스크 (`###,###`, `@@@@-@@-@@`) | 백엔드 직렬화/검증 형식 |
| `controls.csv` | 3,292 | Edit/Combo/Radio/CheckBox/MaskEdit 컨트롤 | 화면별 입력 필드 카탈로그 |
| `buttons.csv` | 5,521 | Button + onclick 매핑 | 사용자 액션 → 함수 매핑 |
| `popups.csv` | 449 | PopupDiv 정의 | 팝업 화면 인벤토리 |
| `combo_options.csv` | 1,875 | Combo/Radio 인라인 옵션 (코드/라벨) | "필터 옵션값 일치" 자동 검증 |
| `validations.csv` | 839 | Script에서 추출한 검증 룰 (조건+메시지) | 백엔드 @Valid 누락 발굴 |

**검증 룰 분류** (validations.csv):
- required: 202 (`Base.isEmpty(...)`, `== ""` 패턴)
- range: 193 (rowcount/findRow 결과 비교)
- business: 441 (일반 비즈니스 룰 — 가장 큼)
- length: 1 / format: 2

**자주 등장 마스크 (formats.csv)**:
- `###,###.000` (166건), `###,###` (155건) — 금액
- `###-####-####` (6건) — 전화번호
- `@@@@-@@-@@` (6건) — 날짜
- `999,999,999` (11건) — 큰 금액

**버튼 텍스트 빈도 (buttons.csv)**:
- 저장(500), 조회(465), 엑셀(463), 삭제(453), 출력(443), 신규(432), 행삭제(250), 행추가(203)
- → 표준 CRUD 패턴 + 엑셀/출력. 권한 체크 매핑 시 그대로 활용.

### 미수확 영역 (가치 낮음, 필요 시만 추가)

- **`<exOrgan>`** (337건) — 조직 트리 커스텀 컴포넌트. 거의 표준 사용 → 데이터 동일.
- **`<cp_monthCal>` / `<cp_periodCal_btn>`** (176/85건) — 커스텀 캘린더. UI 표현일 뿐.
- **`<Tabpage>` / `<Tab>`** (314/115건) — 화면 내 탭 구조. 화면 단위 분석엔 큰 가치 없음.
- **`<Layout>` / `<SplitterItem>`** — 레이아웃 좌표/크기. 새 UI 디자인 시 무관.
- **Form 메타데이터** (title, size, onload event name) — 추가하면 화면 인덱스 풍부해짐.

### 다음 세션 작업 추천 순서

1. **`controller_gap_report.md` "1) 구현 갭" 26건** — 백엔드 `@RequestParam` 추가 (★ 가장 즉시 가능)
2. **컨트롤러 자동 생성기 작성** — `api_catalog.csv` + `datasets.csv` + `bindings.csv` 종합해 미구현 화면 스캐폴딩
3. **검증 룰 백엔드 이식** — `validations.csv` "required" 202건을 `@NotBlank` / `@NotNull`로 자동 적용
4. **필터 옵션 검증** — `combo_options.csv`로 프론트 옵션값과 백엔드 enum/code 매칭
5. **`translation_table.csv` 확장** — 미번역 142개 중 빈도 높은 것 채우고 `translate_diff.py` 재실행

---

## xadl 분석 데이터의 프론트엔드 활용 (megalife-front)

xadl 분석 데이터는 백엔드보다 **프론트가 더 직접적인 활용처**. 백엔드는 클라이언트
정보를 "참고"하는 거지만, 프론트는 클라이언트 → 클라이언트로 그대로 옮기는 작업.

### CSV별 프론트 활용도

| CSV | 가치 | 매핑되는 프론트 산출물 |
|---|---|---|
| `labels.csv` (11,724) | ★★★★★ | 폼 라벨, i18n 키 (`locale/ko.json`) |
| `grid_columns.csv` (59,245) | ★★★★★ | DataTable/AG Grid 컬럼 정의 (헤더+순서+displaytype) |
| `combo_options.csv` (1,875) | ★★★★★ | RadioFilter/SelectFilter 옵션값 (★ DB 실제값) |
| `formats.csv` (1,806) | ★★★★★ | input mask (전화/날짜/금액 마스크) |
| `validations.csv` (839) | ★★★★★ | 그대로 프론트 validator로 이식 (한국어 메시지 포함) |
| `controls.csv` (3,292) | ★★★★ | 필드별 컴포넌트 타입 자동 결정 (Edit→TextInput, Combo→Select 등) |
| `bindings.csv` (2,206) | ★★★★ | 폼 state 매핑, 컨트롤 ID → 필드명 |
| `dataset_rows.csv` (6,537) | ★★★★ | `src/constants/options.ts` 자동 생성 |
| `datasets.csv` (41,204) | ★★★★ | TypeScript 인터페이스 자동 생성 |
| `buttons.csv` (5,521) | ★★★ | 화면별 ActionBar 일관성 검증 |
| `api_catalog.csv` (1,755) | ★★★ | `src/api/*.ts` 함수 시그니처 |
| `popups.csv` (449) | ★★ | 모달 컴포넌트 인벤토리 |

### 기존 프론트 워크플로우와 1:1 매핑 (자동화 후보)

CLAUDE.md "프론트엔드 화면 구현 작업 절차"의 단계와 직결:

**1단계 (스크린샷 기반 필터 검증/수정)** — PNG 보고 사람이 확인하던 항목 자동화 가능:
- 필터 종류 → `controls.csv` (화면별 컨트롤 목록)
- 필터 옵션값 → `combo_options.csv` (★ "필터 value는 DB 실제 저장값" 정답)
- 필터 라벨 → `labels.csv` ("·조직", "·보험사" 등)

**2단계 (필드목록(.txt) 기반 테이블 컬럼 매칭)** — 현재 .txt 29개(6% 커버)에서 `grid_columns.csv`로 459 화면 100% 커버 확장:
- Grid Cell의 `text`(헤더), `displaytype`(타입), `mask`(포맷)까지 추출됨
- band='head' 필터링하면 표시 헤더만 추출 가능

**1-1단계 (프론트↔백엔드 파라미터 동기화)** — 이미 `controller_gap_report.md` 26건으로 정리됨

### 프론트 자동 생성 매핑

```
xadl/analysis/                     →  megalife-front/src/
├── datasets.csv                       └── types/{Domain}/{Screen}.ts (Request/Response 인터페이스)
├── labels.csv + controls.csv      →  components/{Screen}/Filters.tsx
├── combo_options.csv               + constants/options.ts (자동 추출)
├── dataset_rows.csv                 + constants/codeMaster.ts
├── grid_columns.csv               →  components/{Screen}/Columns.ts (band='head' 필터)
├── formats.csv                    →  utils/masks.ts
├── validations.csv                →  utils/validators/{screen}.ts (한국어 메시지 포함)
├── api_catalog.csv                →  api/{domain}.ts (path + 파라미터)
└── buttons.csv                    →  화면별 ActionBar 검증
```

### 풀스택 스캐폴딩 — 화면 단위로 한 번에

한 화면(xfdl 파일) 단위로 다음을 모두 자동 생성 가능:

```
화면 X.xfdl 한 줄 입력 →
  백엔드:
    ├─ Controller signature (URL, @PostMapping, @RequestParam)
    ├─ Request DTO (datasets.csv inDataset)
    ├─ Response DTO (datasets.csv outDataset)
    └─ @Valid 어노테이션 (validations.csv "required")
  프론트:
    ├─ TS 인터페이스 (Request/Response)
    ├─ Filter 컴포넌트 (라벨+옵션+컨트롤 타입)
    ├─ Table 컴포넌트 (컬럼 정의+헤더+마스크)
    ├─ Validators (조건+한국어 메시지)
    ├─ API 호출 함수 (path+파라미터)
    └─ ActionBar (저장/조회/엑셀 버튼)
```

→ **Service 메서드 본문**만 사람이 짜면 끝. 단순 조회 화면은 거의 100% 자동.

### 프론트 작업 추천 순서

1. **`grid_columns.csv`로 .txt 파일 부족분 보완** (6% → 100% 커버) — CLAUDE.md 2단계 직격
2. **`combo_options.csv`로 옵션값 일제 점검** — 모든 화면 필터값 한 번에 검증
3. **`validations.csv`의 한국어 메시지 → 프론트 validator 일괄 이식**
4. **`labels.csv` → i18n 사전 자동 생성** — 미사용/누락 라벨 발견
5. **풀스택 스캐폴딩 스크립트** — 화면 하나 입력하면 백엔드+프론트 골격 동시 생성

---

## 다음 세션 핸드오프 (다른 환경/프로세스에서 이어받기)

작업 환경이 바뀌어도 CLAUDE.md만 보고 곧장 이어서 작업할 수 있도록 정리.

### 환경 주의사항

- xadl 분석은 **Windows 환경 (`C:\Users\SBT\Desktop\megalife\megalife-back`)** 에서 진행됨
- 실제 코드 작업(특히 프론트)은 **Mac 환경 (`/Users/kimkinam/Desktop/megalife/megalife-{back,front}`)** 에서 진행
- 분석 산출물(`xadl/analysis/*.csv`)는 **반드시 양쪽 환경 동기화** (git commit 또는 수동 복사)
- Python 경로 차이: Windows `C:\Users\SBT\AppData\Local\Programs\Python\Python312\python.exe` / Mac `python3`

### fiddler 워크플로우 효율화 — 가장 중요한 다음 작업

기존 fiddler 워크플로우는 그대로 유지(SAZ ground truth 검증은 대체 불가). 다만 **CLAUDE.md "프론트엔드 화면 구현 작업 절차" 1·2단계의 사람 노동 부분을 xadl 데이터로 자동화**하는 게 가장 큰 효율 개선.

#### ★ 우선순위 1: 컬럼 매칭기 (`column_matcher.py`)

**해결 대상**: CLAUDE.md 2단계 ".txt 컬럼 목록으로 테이블 컬럼 매칭". 현재 .txt 파일이 29개뿐(전체 459 화면 중 6%만 커버). xadl `grid_columns.csv`로 100% 커버 가능.

**입력 데이터** (`xadl/analysis/grid_columns.csv` 59,245행):
```csv
file,grid_kind,grid_id,binddataset,format_id,band,col,row,colspan,rowspan,text,displaytype,edittype,mask,expr
Insaorg\SawonRegPgm.xfdl,Grid,grd_list,ds_list,default,head,1,0,,,사원코드,,,,
Insaorg\SawonRegPgm.xfdl,Grid,grd_list,ds_list,default,body,1,0,,,bind:NO_EMP,text,,,
```

**핵심 처리**:
1. `band='head'` 행만 모으면 = 화면별 한국어 컬럼 헤더 (사람이 보는 표시명)
2. `band='body'` 행 = `bind:컬럼명` 또는 `expr:...` 형태 → 어느 Dataset 컬럼에 연결되는지
3. `(file, grid_id, format_id, col)` 키로 head/body 매칭하면 한 컬럼의 풀 정의: 헤더 + 바인딩 + displaytype + mask
4. `col`은 컬럼 인덱스 (정수) — 정렬해서 표시 순서 보존

**출력 포맷** (`xadl/analysis/screen_columns.csv`):
```csv
file,grid_id,format_id,col,header,bound_column,body_expr,displaytype,mask,edittype
Insaorg\SawonRegPgm.xfdl,grd_list,default,1,사원코드,NO_EMP,,text,,
Insaorg\SawonRegPgm.xfdl,grd_list,default,2,사원명,NM_KORNAME,,text,,
```

**프론트 매칭** (선택, frontend 접근 가능 시):
- `megalife-front/src/pages/**/*.tsx`에서 컬럼 정의 파싱
- 흔한 패턴: `columns: Column[] = [{ field: 'NO_EMP', headerName: '사원코드' }]` 또는 AG Grid `colDef` 배열
- `screen_columns.csv` ↔ 프론트 columns 비교 → 누락/초과/순서 불일치 리포트

**화면 매칭 전략**:
- xadl 파일명 → 프론트 페이지 경로 직접 매핑 어려움
- **Fiddler 인벤토리 표** (CLAUDE.md "1_인사조직", "2_계약관리" 표) 활용 — 화면명 ↔ 프론트 경로 이미 정리돼있음
- 그 표에 없는 화면은 도메인 폴더 + 파일명 유사도로 추정

**예상 산출**:
- `screen_columns.csv` — 약 30,000행 추정 (head+body 매칭 결과)
- 화면별 컬럼 reference로 .txt 파일 대체

#### ★ 우선순위 2: 필터 검증기 (`filter_validator.py`)

**해결 대상**: CLAUDE.md 1단계 "스크린샷(.png) 기반 필터 검증/수정". 현재 PNG 보고 사람이 옵션값/라벨/배치 확인. xadl로 자동화 가능.

**입력 데이터**:
- `combo_options.csv` (1,875행) — 컨트롤별 옵션 코드/라벨
  ```csv
  file,control_type,control_id,code,label,all_values
  Account\AccElctrTaxin.xfdl,Combo,Combo00,전자,전자,
  Account\AccElctrTaxin.xfdl,Combo,Combo00,종이,종이,
  ```
- `labels.csv` (11,724행) — Static 한국어 라벨
- `controls.csv` (3,292행) — 화면별 입력 컨트롤 인벤토리

**핵심 처리**:
1. 화면별로 `controls.csv`에서 모든 Edit/Combo/Radio/CheckBox/MaskEdit 추출
2. Combo/Radio는 `combo_options.csv`에서 옵션 리스트 매칭
3. 각 컨트롤 근처 `Static`(라벨)을 `taborder` 또는 `id` 명명규칙(`sta_*`, `st_*`)으로 인접 매칭
4. 결과: 화면별 [필터 라벨, 컨트롤 타입, 옵션값] 매트릭스

**출력 포맷** (`xadl/analysis/screen_filters.csv`):
```csv
file,control_id,control_type,label,options
Contract\ContractStatusHQ.xfdl,rdo_insurer,Radio,보험사,전체|생보|손보
Contract\ContractStatusHQ.xfdl,cmb_contract_type,Combo,계약구분,장기|일반
```

**프론트 매칭** (선택):
- `megalife-front/src/pages/**/*.tsx`에서 RadioFilter/SelectFilter props 파싱
- 패턴: `<RadioFilter options={[{value:'전체',label:'전체'}, ...]}>`
- `screen_filters.csv` ↔ 프론트 옵션 비교 → CLAUDE.md "필터 value는 DB 실제 저장값" 자동 검증

**주요 검증 포인트** (CLAUDE.md 1단계 명시):
1. 필터 종류 누락/초과
2. 옵션값 정확성 (한글: '장기','일반' / 영문코드 금지)
3. 필터 배치/순서 (taborder 활용)
4. 필터 라벨 일치

### 우선순위 3 이후: 위 둘 완료 후 검토

- 검증 룰 이식 (`validations.csv` 839개 → 프론트 validator)
- DTO 자동 생성 (`datasets.csv` → TypeScript interface + Java DTO)
- 컨트롤러 갭 26건 추가 (`controller_gap_report.md` 참고)
- BindItem JOIN으로 진짜 필터 파라미터 추출 (인풋 커버리지 args 10% → 80%)

### 작업 시 주의사항

- **xadl 분석 데이터는 정적 정보**. 서버 실제 동작은 여전히 fiddler/SAZ로 검증 필요 (CLAUDE.md "Fiddler 검증 절차" 그대로).
- 파라미터 카멜케이스 변환 시 기존 백엔드 컨트롤러 명명 규칙 따를 것 (`storeCode`, `employeeCode` 등 — `translation_table.csv` 참고).
- **xadl 화면 ↔ 프론트 페이지 매핑**은 자동 추론 어려움. CLAUDE.md "Fiddler 참조 파일 인벤토리" 표(이미 hand-curated됨)를 우선 활용.
- 파서 재실행이 필요하면: `python xadl/parse_xadl.py xadl/source xadl/analysis` → `python xadl/extract_all.py` → `python xadl/translate_diff.py`

### 사용된 도구/스택

- Python 3.12.10 (winget으로 설치, `C:\Users\SBT\AppData\Local\Programs\Python\Python312\python.exe`)
- PowerShell 5.1 (`-Parallel` 미지원 → 순차 처리)
- xfdl 다운로드: `Invoke-WebRequest -UseBasicParsing -TimeoutSec 30`
- DB 접속: `System.Data.SqlClient.SqlConnection` (모듈 설치 불요)
