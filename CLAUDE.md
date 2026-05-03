이 프로젝트는 윈도우에서 사용하는 프로그램인 Meganet이란 프로그램을 그대로 구현하는 프로젝트다.
Meganet을 개발한 업체로부터 덤프파일을 받아서 데이터와 테이블은 완벽하게 복구했다.
나머지 비지니스 로직을 복구중이다.
fiddler를 이용해서 request, response 정보를 이용해 복구할것이다.
아직 POST 요청은 할 단계가 아님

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
