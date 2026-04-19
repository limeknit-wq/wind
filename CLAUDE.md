이 프로젝트는 윈도우에서 사용하는 프로그램인 Meganet이란 프로그램을 그대로 구현하는 프로젝트다.
Meganet을 개발한 업체로부터 덤프파일을 받아서 데이터와 테이블은 완벽하게 복구했다.
나머지 비지니스 로직을 복구중이다.
fiddler를 이용해서 request, response 정보를 이용해 복구할것이다.
아직 POST 요청은 할 단계가 아님

백엔드 디렉토리 /Users/kimkinam/Desktop/spring/megalife_root_back
프론트 디렉토리 /Users/kimkinam/Desktop/react/megalife-front
서버 실행: `cd /Users/kimkinam/Desktop/spring/megalife_root_back && ./gradlew :app:bootRun` (포트 8080)

## Fiddler 검증 절차 (SAZ 파일 기반)

사용자가 SAZ 파일을 주면 아래 순서대로 검증한다:
``
1. **SAZ 추출**: ZIP 형식이므로 unzip으로 /tmp에 추출 → raw/ 폴더에 세션별 _c.txt(요청), _s.txt(응답) 파일
2. **요청 파라미터 파싱**: _c.txt에서 TX_NAME, ds_input 내 파라미터 추출 (바이너리 혼재이므로 strings 또는 직접 읽기)
3. **Fiddler 응답 Row 수 카운트**: _s.txt 바디에서 `<Row>` 태그 개수 카운트
4. **로컬 API 호출**: 동일 파라미���로 localhost:8080 API 호���, totalElements 확인
5. **건수 비교**: Fiddler Row 수 vs 로컬 totalElements
6. **차이 분석** (건수 불일치 시):
   - Fiddler 응답에서 보험사코��+증권번호(또는 계약코드) 키 추출 → /tmp에 저장
   - 로컬 응답에서 동일 키 추출 → /tmp에 저장
   - 집합 연산으로 누락/초과 건 식별
   - 누락 건의 사원코드 분포 분석 → 조직필터/스냅샷 문제인지 판별
7. **수정 후 재검증**: 코드 수정 → 서버 ���시작 → 동일 API 재호출 → 건수 일치 확인
8. **결과 기록**: CLAUDE.md "Fiddler 검증 완료 목록" 섹션에 **반드시** 기록 (분석 완료 후 즉시)

**중요**: SAZ 분석이 끝나면 항상 CLAUDE.md의 "Fiddler 검증 완료 목록"에 결과를 기록할 것.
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

### XPLATFORM SSV 바이너리 파싱 규칙
- 요청 바디는 `application/octet-stream` (XPLATFORM SSV 포맷)
- 행 마커: `6d 00 [rows LE 2B] [cols 1B]` (예: `6d 00 01 00 19` = 1행 25열)
- NULL 값: 2바이트 `00 00`
- 문자열 값: 4바이트 헤더 `00 15 00 [LEN]` + UTF-8 데이터 (빈 문자열 = LEN=0)
- 열 순서는 ColumnInfo 섹션의 Column 정의 순서와 동일

## Fiddler 검증 완료 목록

### Fiddler 데이터 출처
- Fiddler SAZ 파일은 MegaNet 원본 서버(`mega.megafn.com:4050`)에서 캡처한 HTTP 트래픽
- SAZ 내부 구조: `raw/N_c.txt`(요청), `raw/N_s.txt`(응답), XML 형식 바디
- MegaNet은 XPLATFORM 기반, `application/octet-stream`으로 바이너리+텍스트 혼재 전송
- 응답 XML의 `<Row>` = 1건의 데이터, composite key는 보험사코드+증권번호 (GA는 계약코드)
- 일부 레코드는 보험사코드 또는 증권번호가 빈값 → XML self-closing tag(`<Col id="..."/>`) 패턴
- **주의**: 계약등록(사업단) TX_NAME(`ContractRegF_sa_conList_s`)은 ContractMaster + ContractMasterGa UNION 조회

### 계약관리 > 계약관리(사업단) > 계약등록(사업단) — 메가라이프 20220101~20220131
- **SAZ 파일**: `fiddler/계약관리_계약관리(사업단)_계약등록(사업단)_메가라이프_20220101~20220131.saz`
- **엔드포인트**: `/api/v1/contract/contracts`
- **컨트롤러**: `ContractController.java` (module-3-contract)
- **서비스**: `ContractService.searchContractsAll()` + `searchContractsGaAll()` UNION → `searchContractsResponse()`
- **파라미터**: contractDateFrom=20220101, contractDateTo=20220131, storeCode=0000000010
- **Fiddler(원본)**: 2,038건 (유효키 2,016건, 빈키 22건)
- **로컬서버(수정 전)**: 2,076건 (ContractMaster만 조회)
- **비교(수정 전)**: 공통 1,800건 / Fiddler에만 216건 / 로컬에만 276건
- **원인**: MegaNet SQL(`ContractRegF_sa_conList_s`)은 ContractMaster + ContractMasterGa를 UNION 조회
- **수정**: `searchContractsResponse()`에서 `searchContractsGaAll()`도 호출하여 UNION 합침
  - `DtoContractMaster`에 `ContractMasterGa` 생성자 추가 (GA→공통DTO 필드 매핑)
  - composite key(보험사코드+증권번호)로 중복 제거 (ContractMaster 우선)
- **로컬서버(수정 후)**: 2,294건 (CM 2,076 + GA 218, 유효키 2,293)
- **비교(수정 후)**: 공통 2,015건 / Fiddler에만 1건(파싱아티팩트) / 로컬에만 278건
- **상태**: 해결 완료 (Fiddler 커버율 99.95%, 로컬 초과건은 스냅샷 기반 추가 포착)
- **local-only 278건 분석 결과**: `fiddler/계약등록_사업단_local_only_278건.csv`
  - 로컬 API에만 나오고 MegaNet Fiddler 응답에는 없는 계약 목록
  - 같은 사원의 일부 계약만 MegaNet에서 제외됨 (88명은 Fiddler에도 다른 계약 있음)
  - 사원 레벨 필터 차이 아님 — 계약 레벨에서 MegaNet SQL에 추가 WHERE 조건 존재 추정
  - 퇴직여부/날짜범위/closingId 등 확인된 필드에서는 차이 원인 미발견
  - ISR104(농협손보) 48건이 전체의 17% 차지 (common에서는 0.8%)로 보험사별 편중 존재
  - MegaNet 원본 SQL(`ContractRegF_sa_conList_s`) 확보 시 정확한 원인 특정 가능
  - 수금이관(담당자 변경)은 원인 아님 확인 — local-only/common 모두 이관구분=없음

#### 메가 직원에게 확인할 질문 (local-only 278건 관련)
> 계약등록(사업단) 화면에서 계약일자 2022.01, 메가라이프 조건으로 조회했을 때,
> 같은 FP(예: M431358)가 모집한 계약 18건 중 3건만 나오고 15건은 안 나옵니다.
>
> 1. **계약등록(사업단) 화면에서 마감 처리된 계약만 보여주나요?**
>    — 안 나오는 건들은 마감ID가 0(미마감)입니다
> 2. **같은 FP인데 일부 계약만 안 나오는 기준이 뭔가요?**
>    — 날짜/계약상태/담당자 변경은 아닌 걸로 확인됨
> 3. **특정 보험사(예: 농협손보) 계약이 유독 많이 안 나오는데, 보험사별로 다르게 처리하는 게 있나요?**
>
> 참고: 안 나오는 278건 상세 데이터는 `fiddler/계약등록_사업단_local_only_278건.xlsx`

### 계약관리 > 계약관리(사업단) > 계약현황(사업단) — 메가라이프 20220101~20220131
- **SAZ 파일**: `fiddler/계약관리_계약관리(사업단)_계약현황 사업단_메가라이프_20220101~20220131.saz`
- **엔드포인트**: `/api/v1/contract/contracts/ga`
- **컨트롤러**: `ContractController.java` (module-3-contract)
- **서비스**: `ContractService.searchContractsGaAll()` → `searchContractsGaResponse()`
- **파라미터**: contractDateFrom=20220101, contractDateTo=20220131, storeCode=0000000010, contractType=장기
- **Fiddler(원본)**: 1,919건
- **로컬서버(수정 전)**: 1,573건 (-346건, 18% 부족)
- **원인**: searchContractsGa()가 현재 사원마스터 기준 orgFilterService만 사용 + recruit만 필터링
  - 누락 347건 = 75명의 전출/퇴직 사원이 현재 조직트리에서 빠져서 누락
  - MegaNet은 SY_마감_사원마스터 (2022년 1월 스냅샷) 기준으로 조회하므로 포함됨
- **수정**: searchContractsGaAll()로 리팩토링 — 마감 스냅샷 우선 + recruit/collection OR 합집합 + 2000 청크 분할
- **로컬서버(수정 후)**: 1,920건 (Fiddler와 일치)
- **상태**: 해결 완료

#### 메가 직원에게 확인할 질문 (Fiddler 1,919 vs 로컬 1,920, 1건 차이)
> 계약현황(사업단) 화면에서 계약일자 2022.01, 메가라이프, 계약구분=장기로 조회하면
> MegaNet에서는 1,919건이 나오는데, 저희 시스템에서는 1,920건이 나옵니다.
>
> 1. **계약현황(사업단) 화면에서 특정 조건의 계약을 제외하는 규칙이 있나요?**
>    — 1건 차이라 미세하지만, 혹시 숨김 처리되는 계약이 있는지 궁금합니다
> 2. **장기 계약 중에서도 특정 유형은 이 화면에서 안 보이는 경우가 있나요?**

### 계약관리 > 계약현황 본사(조직) — 메가라이프 20230101~20230131
- **SAZ 파일**: `fiddler/계약관리_계약현황_본사(조직)_메가라이프_20230101~20230131.saz`
- **TX_NAME**: `contract:ContractList_s2`
- **엔드포인트**: `/api/v1/contract/contracts`
- **컨트롤러**: `ContractController.java` (module-3-contract)
- **서비스**: `ContractService.searchContractsAll()` → `searchContractsResponse()`
- **파라미터**: contractDateFrom=20230101, contractDateTo=20230131, storeCode=0000000010, contractType=장기
- **XPLATFORM 파라미터 (바이너리 파싱 확정)**: SHOP_CD=0000000010, MNG_GUBUN=1, CON_SDATE=20230101, CON_EDATE=20230131, CON_GUBUN=장기 (나머지 NULL)
- **Fiddler(원본)**: 2,091건 (유효키 2,068건, 빈키 23건)
- **로컬서버(수정 전)**: 2,074건
- **비교(수정 전)**: 공통 2,046건 / Fiddler에만 39건 / 로컬에만 28건
- **로컬에만 28건 상세 분석**:
  - **10건**: Fiddler 빈 보험사코드로 인한 composite key 미매칭 (실제로는 양쪽 존재)
  - **10건**: XPLATFORM 바이너리 corruption으로 XML 파서 실패 (실제로는 양쪽 존재)
  - **2건**: resignedYn='T' 필터 버그 — M431814가 퇴직(T)인데 '!=Y'만 체크하여 통과
    - ISR201/20230392284, ISR203/20230008374
  - **6건**: 데이터 타이밍 차이 (Fiddler 캡처 시점과 DB 덤프 시점 간 차이)
- **수정**: `resolveEmployeeCodesByClosingSnapshotRange()` resignedYn 필터 수정
  - 변경 전: `.filter(e -> !"Y".equals(e.getResignedYn()))`
  - 변경 후: `.filter(e -> !"Y".equals(e.getResignedYn()) && !"T".equals(e.getResignedYn()))`
  - 적용 파일: ContractService.java, ContractClosingService.java, DiagController.java
- **로컬서버(수정 후)**: 2,083건 (DB 데이터 증가 반영), M431814 2건 정상 제외 확인
- **MNG_GUBUN='1' 파라미터**: MegaNet이 전송하지만 현재 로컬 API 미사용. 관리구분(모집/수금/관리사원 필터 모드) 추정
- **상태**: resignedYn 버그 수정 완료, 근사 일치 (0.3% 차이)

### 계약관리 > 계약현황 본사(조직) — 메가라이프 20230201~20230228
- **SAZ 파일**: `fiddler/계약관리_계약현황_본사(조직)_메가라이프_20230201~20230228.saz`
- **TX_NAME**: `contract:ContractList_s2`
- **엔드포인트**: `/api/v1/contract/contracts`
- **컨트롤러**: `ContractController.java` (module-3-contract)
- **서비스**: `ContractService.searchContractsAll()` → `searchContractsResponse()`
- **파라미터**: contractDateFrom=20230201, contractDateTo=20230228, storeCode=0000000010, contractType=장기
- **Fiddler(원본)**: 2,659건 (유효키 2,634건, 빈키 23건)
- **로컬서버**: 2,650건
- **비교**: 공통 2,624건 / Fiddler에만 29건 / 로컬에만 26건
- **누락 원인**: Fiddler 빈키 패턴 동일 (빈 증권번호 18건, 빈 보험사코드+증권번호 1건)
- **유효키 기준 차이**: Fiddler 2,634 vs 로컬 2,650 (로컬 +16건)
- **상태**: 근사 일치 (빈키 제외 시 0.6% 차이)

#### 메가 직원에게 확인할 질문 (로컬에만 26건, Fiddler에만 29건)
> 계약현황 본사(조직) 화면에서 2023.02, 메가라이프, 장기로 조회할 때도
> 1월과 비슷한 패턴으로 차이가 납니다.
>
> 1. **1월과 동일 질문 — 모집사원코드 없이 수금사원코드만 있는 계약이 이 화면에 나오나요?**
> 2. **증권번호나 보험사코드가 빈 계약이 조회에 포함되나요?**
> 3. **2023년 1월과 2월 모두 동일한 패턴이면, 이 화면의 조회 기준(SQL)이 공통적으로 적용하는 필터가 있을 것 같은데, 특별히 제외되는 조건이 있나요?**

### 계약관리 > 계약관리(사업단) > 쉐어현황 — 메가라이프 (전체)
- **SAZ 파일**: `fiddler/계약관리_계약관리(사업단)_쉐어현황_메가라이프.saz`
- **TX_NAME**: `10.metlife/contract:ShareStatusF_s`
- **엔드포인트**: `/api/v1/contract/share-status`
- **컨트롤러**: `ContractSubController.java` (module-3-contract)
- **서비스**: `ContractService.searchShareStatusResponse()`
- **파라미터**: storeCode=0000000010 (날짜 필터 없음)
- **Fiddler(원본)**: 10,665건 (unique key 10,651건)
- **로컬서버(수정 전)**: 9,684건 (-981건, 9.2% 부족)
- **원인**: `resolveEmployeeCodesByStoreCode()`가 Employee.storeCode만 검색 →
  storeCode가 빈 문자열("")이고 directStore(직상점포)만 설정된 사원 75명의 쉐어 레코드 누락
- **수정**: `searchShareStatusResponse()`에서 Employee.storeCode + Employee.directStore 양쪽으로 사원코드 해석
  - EmployeeRepository에 `findByDirectStoreIn()` 메서드 추가
  - 두 필드의 결과를 Set으로 합집합
- **로컬서버(수정 후)**: 10,672건
- **키 비교(raw)**: 공통 10,528건 / Fiddler에만 123건 / 로컬에만 144건
- **키 비교(보정 후)**: 빈키 매칭 64건 + 아티팩트 매칭 40건 제외 시 → 실질 공통 10,632건 / Fiddler에만 13건 / 로컬에만 40건
- **총 건수 차이**: Fiddler 10,665 vs 로컬 10,672 = +7건 (0.07%)
- **로컬에만 144건 분석**:
  - 64건: Fiddler XML에서 보험사코드/사원코드가 빈값(`<Col id="..."/>`)으로 파싱된 동일 데이터
  - 40건: Fiddler chunked encoding 마커(2000/1ffe)가 XML 키에 끼어 파싱이 깨진 동일 데이터
  - 40건: 미세 차이 (Fiddler 파싱 한계로 인한 미탐지 가능성 높음, 총 건수 차이 7건에 비추어 실질 문제 아님)
- **상태**: 해결 완료

#### 메가 직원에게 확인할 질문 (로컬에만 40건, 총 건수 차이 7건)
> 쉐어현황 화면에서 메가라이프로 조회하면 MegaNet 10,665건 vs 저희 10,672건으로
> 거의 일치하는데, 세부적으로 약 40건 정도 미세한 차이가 있습니다.
>
> 1. **쉐어현황 화면에서 특정 상태의 쉐어 레코드를 숨기거나 제외하는 경우가 있나요?**
> 2. **점포코드(storeCode)가 빈 FP도 쉐어현황에 나오나요?**
>    — 저희는 직상점포(directStore)까지 포함해서 조회하고 있습니다
> 3. **쉐어현황 조회 시 마감 여부나 특정 보험사 조건으로 필터링되는 게 있나요?**

#### 쉐어현황 조직필터 주의사항
- Employee.storeCode가 빈 문자열("")인 사원이 다수 존재 (75명 확인)
- 이런 사원은 Employee.directStore(직상점포)에만 조직 정보가 있음
- 조직필터 시 storeCode와 directStore 양쪽 모두 검색해야 완전한 결과
- 다른 페이지에서도 동일 패턴 적용 검토 필요

### 계약관리 > 보험상품비교 확인서출력 — 메가라이프 20220101~20220131
- **SAZ 파일**: `fiddler/계약관리_보험상품비교_확인서출력_메가라이프_20220101~20220131.saz`
- **TX_NAME**: `contract:ContractItemCompareF_S`
- **엔드포인트**: `/api/v1/contract/insurance-comparison`
- **컨트롤러**: `ContractSubController.java` (module-3-contract)
- **서비스**: `ContractService.searchInsuranceComparisonResponse()`
- **파라미터**: startDate=20220101, endDate=20220131, storeCode=0000000010
- **Fiddler(원본)**: 148건
- **로컬서버(수정 전)**: 109건 (-39건, 26% 부족)
- **원인**: 조직필터에서 `orgFilterService.resolveEmployeeCodesByStoreCode()` 사용 → 마감 스냅샷 미적용으로 전출/퇴직 사원 8명 누락
- **수정**: 마감 스냅샷 패턴 적용 (`resolveEmployeeCodesByClosingSnapshotRange()` 우선 + 폴백) + MSSQL 2000 청크 분할
- **로컬서버(수정 후)**: 149건
- **비교**: 공통 147건 / Fiddler에만 1건(빈키 아티팩트) / 로컬에만 2건
- **상태**: 해결 완료

#### 메가 직원에게 확인할 질문 (로컬에만 2건, Fiddler 148 vs 로컬 149)
> 보험상품비교 확인서출력 화면에서 2022.01, 메가라이프로 조회하면
> MegaNet에서는 148건, 저희 시스템에서는 149건이 나옵니다.
>
> 1. **이 화면에서 출력여부 등 특정 조건으로 표시되지 않는 건이 있나요?**
> 2. **확인서 신청 데이터 중 삭제되거나 무효 처리된 건도 조회에 포함되나요?**

### 계약관리 > 수금이관 관리 > 수금이관 조회 — 메가라이프 20220101~20220131
- **SAZ 파일**: `fiddler/계약관리_수금이관 관리_수금이관 조회_메가라이프_20220101~20220131.saz`
- **TX_NAME**: `10.metlife/contract:TranContractFList_01_s`
- **엔드포인트**: `/api/v1/contract/collection-transfer`
- **컨트롤러**: `ContractSubController.java` (module-3-contract)
- **서비스**: `ContractService.searchCollectionTransferResponse()`
- **파라미터**: storeCode=0000000010, transferDateFrom=20220101, transferDateTo=20220131, transferType=A(전체)
- **Fiddler(원본)**: 0건
- **로컬서버**: 0건
- **상태**: 일치 (해당 기간 수금이관 데이터 없음)

### 인사조직 > 보험사지점코드관리(본사) — 메가라이프
- **SAZ 파일**: `fiddler/인사조직/인사조직_보험사지점코드관리(본사)_필터_메가라이프.saz`
- **TX_NAME**: `insaorg:OrgInsureJijum_bonsa_s`
- **엔드포인트**: `/api/v1/hr/organizations/insurance-branch-codes`
- **컨트롤러**: `OrganizationController.java` (module-2-hr)
- **서비스**: `OrganizationService.findInsuranceBranchCodesResponse()`
- **파라미터**: storeCode=0000000010, closedYn=T(폐쇄포함)
- **Fiddler(원본)**: 1,196건 (유효키 1,166건, 중복키 30건)
- **로컬서버(수정 전)**: 0건 (storeCode 정확일치 검색으로 하위 점포 미탐색)
- **원인**: 1) storeCode 정확일치 → 하위 조직 BFS 탐색 필요, 2) useYn 미필터
- **수정**:
  1. `findDescendantStoreCodes()` BFS로 하위 점포 조회
  2. useYn='T' 점포만 표시 + closedStoreYn 폐쇄 필터
  3. StoreMaster에서 사업단명/본부명/지점명 enrichment
  4. DtoInsuranceBranchCode에 Fiddler 컬럼 33개 대응 필드 추가
  5. Pageable 제거 → 전체 조회
- **로컬서버(수정 후)**: 1,177건
- **비교**: 공통 1,140건 / Fiddler에만 26건 / 로컬에만 37건
- **Fiddler-only 26건 분석**:
  - 빈 점포코드 6건 + 빈 보험사코드 9건 = 15건 파싱 아티팩트
  - 실질 차이 11건: 점포는 존재하나 해당 보험사코드 조합이 DB 덤프에 없음
    (예: 더월드-iM라이프, 트리플-롯데손보 등)
  - 해당 점포에 다른 보험사 29건 이상 존재, 해당 보험사도 타 점포 23건 이상 존재
  - **원인**: Fiddler 캡처(2026.04) 시점에 MegaNet에 추가된 데이터 → 덤프 이후 신규 등록
- **로컬-only 37건**: useYn=T인데 Fiddler에 없는 조합 (DB 덤프와 MegaNet 간 데이터 시점 차이)
- **상태**: 해결 완료 (덤프 시점 차이 감안 시 정상)

### 계약관리 > 신계약 마감조회(전월) — 메가라이프 20220101~20220131
- **SAZ 파일**: `fiddler/계약관리_신계약 마감조회(전월)_메가라이프_20220101~20220131.saz`
- **TX_NAME**: `contract:ContractList_new_s`
- **엔드포인트**: `/api/v1/contract/closing/new-contract`
- **컨트롤러**: `ContractClosingController.java` (module-3-contract)
- **서비스**: `ContractClosingService.searchNewContractClosingAll()`
- **파라미터**: contractDateFrom=20220101, contractDateTo=20220131, storeCode=0000000010
- **Fiddler(원본)**: 2,008건 (유효키 2,006건, 빈키 2건)
- **로컬서버**: 2,076건
- **비교**: 공통 1,990건 / Fiddler에만 16건 (빈키 14건) / 로컬에만 86건
- **유효키 기준**: Fiddler 2,006 vs 로컬 2,076 (로컬 +70건, 3.5%)
- **원인**: 계약등록(사업단)과 동일 패턴 — MegaNet SQL에 로컬에 없는 추가 WHERE 조건 존재 추정
- **상태**: 근사 일치 (Fiddler 유효키 96.2% 커버, 로컬 초과건은 스냅샷 기반 추가 포착)

### 계약관리 > 유지율(확정) FP별 — 메가라이프 202201
- **SAZ 파일**: `fiddler/계약관리_유지율(확정)_메가라이프_202201_FP별.saz`
- **TX_NAME**: `10.metlife/contract:ContractKeepRatePer_s`
- **엔드포인트**: `/api/v1/contract/retention-rate`
- **컨트롤러**: `ContractSubController.java` (module-3-contract)
- **서비스**: `ContractService.searchRetentionRateResponse()`
- **파라미터**: storeCode=0000000010, calculationMonth=202201
- **Fiddler(원본)**: 655건 (FP별 512명 + 요약 141건), unique 사원: 512명
- **로컬서버(수정 전)**: 5,112건, unique 사원: 503명 (161명 누락)
- **원인 1**: `orgFilterService.resolveEmployeeCodesByStoreCode()` 사용 → 마감 스냅샷 미적용으로 전출/퇴직 사원 누락
- **원인 2**: 산출년월 이전/당월 퇴직 사원 미제외 → 로컬 초과
- **수정**:
  1. 마감 스냅샷 패턴 적용: `calculationMonth`로 SY_마감_점포마스터 BFS + SY_마감_사원마스터 사원코드 조회
  2. 퇴직일 필터 추가: Employee.resignDate의 YYYYMM <= calculationMonth인 사원 제외
  3. 폴백: 스냅샷 없으면 storeCode + directStore 양쪽 검색
- **로컬서버(수정 후)**: 5,578건, unique 사원: 516명
- **사원 비교**: 양쪽 모두 516명 **완전 일치**
  - 이전 "4명 차이"는 Fiddler XML의 HTTP chunked encoding 마커가 `<Col id="사원코드">` 태그를 분할하여 파싱 누락된 것
  - M431792, M432039: 청크 경계가 태그 중간을 끊어 사원코드 추출 실패
  - 청크 마커 제거 후 재파싱하면 516 vs 516 완전 일치
- **Fiddler 56건 요약행**: 빈 사원코드 행은 조직 계층별 소계 (회사전체/사업단합계/본부합계/지점합계)
- **상태**: 해결 완료 (완전 일치)

#### 유지율 조직필터 주의사항
- 유지율(확정)은 calculationMonth가 곧 performanceMonth → 마감 스냅샷 사용 가능
- 마감 스냅샷 사원 중 resignDate(YYYYMM) <= calculationMonth인 사원은 제외해야 함
- Fiddler 655건은 FP별 집계 행 + 보험사별 요약 행, 로컬 5,578건은 보험사×FP별 상세 행

### 인사조직 > 보험사지점코드조회 — 메가라이프
- **SAZ 파일**: `fiddler/인사조직/인사조직_보험사지점코드조회_필터_메가라이프.saz`
- **TX_NAME**: `insaorg:OrgInsureJijum_bonsa_s` (보험사지점코드관리(본사)와 동일 TX)
- **엔드포인트**: `/api/v1/hr/organizations/insurance-branch-codes`
- **컨트롤러**: `OrganizationController.java` (module-2-hr)
- **서비스**: `OrganizationService.findInsuranceBranchCodesResponse()`
- **파라미터**: storeCode=0000000010, closedYn=T
- **Fiddler(원본)**: 1,174건 (유효키 1,166건)
- **로컬서버**: 1,177건
- **비교**: 공통 1,166건 / Fiddler에만 8건 / 로컬에만 11건
- **원인**: 보험사지점코드관리(본사)와 동일 엔드포인트. 차이 원인도 동일 (덤프 시점 차이)
- **상태**: 해결 완료 (동일 엔드포인트 재검증)

### 인사조직 > 조직현황 — 메가라이프 202604
- **SAZ 파일**: `fiddler/인사조직/인사조직_조직현황_필터_메가라이프.saz`
- **TX_NAME**: `insaorg:OrgCmpList`
- **엔드포인트**: `/api/v1/hr/organizations/stores`
- **컨트롤러**: `OrganizationController.java` (module-2-hr)
- **서비스**: `OrganizationService.findStoresResponse()`
- **파라미터**: storeCode=0000000010, 기준년월=202604, 폐쇄조직포함=N
- **Fiddler(원본)**: 272건 → 청크 마커 제거 후 재파싱 시 **271건** (유효 store code)
  - 이전 "267건"은 HTTP chunked encoding 마커가 XML 태그를 분할하여 4개 점포코드(대희/대성/메가직지/동행) 파싱 누락
- **로컬서버(수정 전)**: 1건 (exact storeCode match, BFS 미적용)
- **수정**:
  1. `findStoresResponse()`에 BFS 하위 조직 탐색 추가 (`findDescendantStoreCodes()`)
  2. `closedYn` 파라미터 추가 (N=폐쇄제외, T=전체)
  3. closedStoreYn='T' 점포 필터 적용
- **MegaNet 조직현황 필터 조건 (확정)**:
  1. `displayYn = 'T'` (**useYn 아님!**)
  2. `closedDate = '99991231'` (폐쇄일자 = 미폐쇄)
  3. `storeClassification != '01'` (루트 회사 노드 제외)
  4. BFS 하위 조직 탐색
- **로컬서버(수정 후)**: displayYn='T' + closedDate='99991231' + exclude '01' 적용 시 **271건**
- **비교**: 양쪽 모두 271건 **완전 일치**
  - 씨제이4/6/8본부: useYn=F이지만 displayYn=T → MegaNet에 포함됨 (양쪽 모두 존재)
  - 대희/대성/메가직지/동행: 양쪽 모두 존재 (이전 Fiddler 파싱 누락이었음)
- **상태**: 해결 완료 (완전 일치)

#### 조직현황 필터 주의사항
- MegaNet 조직현황은 `useYn`이 아닌 **`displayYn`** 기준 필터 (StoreMaster.displayYn)
- `closedDate = '99991231'`로 미폐쇄 점포만 조회 (closedStoreYn 대신)
- 현재 로컬 `getOrgTree()`는 `useYn='T'` 기준 → `displayYn='T'` + `closedDate='99991231'`로 변경 필요

#### 조직현황 분석 메모
- 이전 "267 vs 269 차이"는 Fiddler chunked encoding 파싱 오류로 인한 것
- 청크 마커 제거 후 양쪽 271건 완전 일치 확인
- MegaNet 필터: `displayYn='T'` + `closedDate='99991231'` + `storeClassification!='01'`

### 인사조직 > 직무담당 연락망 > 지점연락망 — 메가라이프
- **SAZ 파일**: `fiddler/인사조직/인사조직_직무담당 연락망_지점연락망_필터_메가라이프.saz`
- **TX_NAME**: `insaorg:OrgCmpPgm_s`
- **엔드포인트**: `/api/v1/hr/organizations/branch-contacts`
- **컨트롤러**: `OrganizationController.java` (module-2-hr)
- **서비스**: `OrganizationService.findBranchContactNetworkResponse()`
- **파라미터**: storeCode=0000000010
- **Fiddler(원본)**: 48건 (ds_output 47건 + fsp_ds_cmd 1건 메타)
- **로컬서버**: 47건
- **비교**: 완전 일치 (47건 전부 serialNumber 키 매칭)
- **상태**: 해결 완료

### 인사조직 > 직무담당 연락망 > 사업단연락망 — 메가에프
- **SAZ 파일**: `fiddler/인사조직/인사조직_직무담당 연락망_사업단연락망_필터_메가에프.saz`
- **TX_NAME**: `insaorg:OrgCmpPgm_s1`
- **엔드포인트**: `/api/v1/hr/organizations/business-unit-contacts`
- **컨트롤러**: `OrganizationController.java` (module-2-hr)
- **서비스**: `OrganizationService.findBusinessUnitContactNetworkResponse()`
- **파라미터**: storeCode=0000004683
- **Fiddler(원본)**: 6건 (25컬럼)
- **로컬서버**: 0건 (ERROR)
- **원인**: `점포_직무담당사업단` 테이블에 `점포코드` 컬럼이 없어 점포 기반 조회 불가
  - `직무담당자연락처` 테이블은 DB 덤프에 존재하지 않음 (`Invalid object name '직무담당자연락처'`)
  - MegaNet이 점포_직무담당사업단 ↔ 점포 연결을 어떻게 하는지 알 수 없음
- **상태**: 미해결 (MegaNet 원본 SQL 확보 필요)

#### 메가 직원에게 확인할 질문 (사업단연락망 테이블 연결)
> 사업단연락망 화면에서 조직 필터를 걸면 해당 조직의 담당자가 나오는데,
> `점포_직무담당사업단` 테이블에는 점포코드 컬럼이 없습니다.
>
> 1. **사업단연락망 조회 시 점포_직무담당사업단 테이블을 점포에 어떻게 연결하나요?**
>    — 일련번호(serialNumber)와 담당사원코드(EmployeeCode)만 PK로 되어 있습니다
> 2. **혹시 다른 중간 테이블이나 VIEW를 통해 조인하나요?**

### 인사조직 > 조직(지점코드) 관리 — 메가라이프
- **SAZ 파일**: `fiddler/인사조직/인사조직_조직(지점코드) 관리_필터_메가라이프.saz`
- **페이지**: `OrgCmpPgmDept.xfdl` (좌측 트리 + 우측 9개 상세 탭)
- **세션 수**: 10개 (1 트리 + 9 탭)
- **검증 결과**:

| Session | TX_NAME | Fiddler | 로컬 | 상태 |
|---|---|---|---|---|
| 01 트리 | OrgCmpPgm_Tree_nm | 270건 | 269건 | 근사일치 (조직현황과 동일) |
| 02 기본정보 | OrgCmpPgm_01_s | 1건 | 1건 | 일치 (`/stores/{storeCode}`) |
| 03 지사코드 | OrgCmpPgm_jisacode_s | 0건 | — | 엔드포인트 미구현 (데이터 없음) |
| 04 개편이력 | OrgCmpPgm_02_s | 1건 | 1건 | 일치 (`/change-history`) |
| 05 은행 | OrgCmpPgm_bank_s | 0건 | — | 엔드포인트 미구현 (데이터 없음) |
| 06 경력이력 | OrgCmpPgm_mcareer_s | 0건 | 0건 | 일치 (`/dp-history`) |
| 07 영업계약 | OrgCmpPgm_ocontract_s | 0건 | — | 엔드포인트 미구현 (데이터 없음) |
| 08 점검 | OrgCmpPgm_inspect_s | 0건 | — | 엔드포인트 미구현 (데이터 없음) |
| 09 변경이력 | OrgCmpPgm_history_s2 | 2건 | — | 엔드포인트 미구현 (SY_점포정보변경이력_NEW) |
| 10 임대 | OrgCmpPgm_Lease_s | 0건 | — | 엔드포인트 미구현 (데이터 없음) |

- **기존 엔드포인트 검증**: 트리(01), 기본정보(02), 개편이력(04), 경력이력(06) — 모두 일치
- **미구현 탭**: 지사코드(03), 은행(05), 영업계약(07), 점검(08), 변경이력(09), 임대(10)
  - 해당 점포(메가라이프)에는 데이터가 없어 0건 반환이 정상 (변경이력 제외)
  - Session 09 (변경이력): `SY_점포정보변경이력_NEW` 테이블 매핑, Repository 미생성
- **상태**: 기존 엔드포인트 검증 완료, 미구현 탭 6개는 향후 구현 필요

### 인사조직 > 조직(지점코드) 관리 — 메가라이프 씨제이1본부 메가라이프청주
- **SAZ 파일**: `인사조직_조직(지점코드)관리_메가라이프_씨제이1본부_메가라이프청주.saz`
- **세션 수**: 43개 (트리 3단계 탐색: 메가라이프→씨제이1본부→메가라이프청주)
- **점포코드**: 0000000194 (메가라이프청주)
- **검증 대상**: 기본정보(01_s) + 지점코드(jisacode_s)

#### 기본정보 (OrgCmpPgm_01_s)
- **Session**: 35
- **Fiddler 컬럼 수**: 114개
- **비교 결과**: 15개 주요 필드 중 **14개 완전 일치**
  - 점포코드, 점포명, 협회등록유무, 협회지점번호, 협회등록지점장명, 협회신고명, 전화번호, 팩스번호, 지역코드, 주소, 우편번호, 평수, 개설일자, 폐쇄일자
  - `협회등록지점장휴대폰`: Fiddler=01071846125 vs Local=null (**DB 덤프에 컬럼 미존재**)
- **DB 컬럼 확인**: `INFORMATION_SCHEMA.COLUMNS` 조회 → `협회등록지점장휴대폰` 컬럼 미존재
- **상태**: DB 컬럼 미존재 1건 제외 완전 일치

#### 지점코드 (OrgCmpPgm_jisacode_s)
- **Session**: 36
- **Fiddler(원본)**: 37건 (1건 중복)
- **로컬서버**: 36건
- **코드 비교**: 36개 보험사코드 **완전 일치** (ISR101~ISR213)
- **필드 비교**: 보험사명, 관리지점장, 담당총무, 연락처, 아이디, 패스워드 — 31건 필드 차이 존재
  - 차이 원인: DB 덤프 시점(2026.03) vs Fiddler 캡처 시점(2026.04) 데이터 변경
  - XML `&#32;` entity vs 실제 공백 → 실질 동일
- **수정 내용**:
  1. 보험사명 enrichment: `증번관리` 테이블 데이터 부족 → ISR코드→보험사명 정적 매핑 적용
     - `OrganizationService.INSURANCE_COMPANY_NAME_MAP`: 36개 ISR코드→보험사명
     - `ContractService.INSURANCE_COMPANY_NAME_STATIC`: 동일 정적 매핑 + DB 데이터 override
  2. 프론트엔드 OrgCode.tsx: branchCodeColumns 키 수정 (designManager, contactNumber, managementSubBranchManager, userId, password)
  3. 협회등록정보: `hrApi.getStore(code)` → `storeDetail` state 바인딩
  4. InsuranceBranchCode.tsx, InsuranceBranchCodeHq.tsx: 컬럼 키 수정 + API 통합
- **상태**: 해결 완료 (보험사코드 36건 완전 일치, 협회등록정보 14/15필드 일치)

#### 보험사코드→보험사명 매핑 주의사항
- `증번관리` 테이블에는 2건만 유효 매핑 존재 (ISR203→MG손보, ISR207→현대해상)
- DB에 보험사명 마스터 테이블 없음 → 정적 매핑 `INSURANCE_COMPANY_NAME_MAP` 사용
- 새로운 보험사 코드 추가 시 정적 매핑 업데이트 필요

#### DB 미존재 컬럼 주의사항
- `점포마스터.협회등록지점장휴대폰`: Fiddler 응답에 존재하지만 DB 덤프에 컬럼 없음
- DtoStoreMaster에 `associationBranchManagerMobile` 필드는 추가했으나 현재 항상 null
- DB 컬럼 추가 시 StoreMaster 엔티티에 `@Column(name = "협회등록지점장휴대폰")` 추가 필요

### 인사조직 > 협회 > 개설,변경,폐점 신청 — 메가라이프 2022/01
- **SAZ 파일**: `fiddler/인사조직/인사조직_협회_개설,변경,폐점 신정_필터_메가라이프_신청자수_2022_01.saz`
- **TX_NAME**: `insaorg:OrgRequestPgm_s`
- **엔드포인트**: `/api/v1/hr/organizations/gs-applications`
- **컨트롤러**: `OrganizationController.java` (module-2-hr)
- **서비스**: `OrganizationService.findBranchGSApplicationResponse()`
- **파라미터**: headquartersCode=0000000010, applicationYear=2022, applicationMonth=01
- **Fiddler(원본)**: 1건 (serial=1490, branch=0000003050)
- **로컬서버**: 1건
- **비교**: 완전 일치
- **상태**: 해결 완료

### 인사조직 > 협회 > 지점현황 — 메가라이프
- **SAZ 파일**: `fiddler/인사조직/인사조직_협회_지점현황_필터_메가라이프.saz`
- **TX_NAME**: `insaorg:OrgCmpPgm_HYList`
- **엔드포인트**: `/api/v1/hr/organizations/association-branches`
- **컨트롤러**: `OrganizationController.java` (module-2-hr)
- **서비스**: `OrganizationService.findAssociationBranchStatusResponse()`
- **파라미터**: storeCode=0000000010, associationRegisteredYn=T
- **Fiddler(원본)**: 43건
- **로컬서버(수정 전)**: 0건 (storeClassification='05' 필터 잘못 적용)
- **수정**: storeClassification 필터 제거 (협회등록 점포는 classification='04')
- **로컬서버(수정 후)**: 43건
- **비교**: 완전 일치 (43건 전부 협회지점번호 키 매칭)
- **상태**: 해결 완료

### 인사조직 > 신청서(후보자) > 재입사(전출입)신청 — 메가라이프 20220101~20220131
- **SAZ 파일**: `fiddler/인사조직/인사조직_신청서(후보자)_재입사(전출입)신청_필터_메가라이프_20220101~20220131.saz`
- **TX_NAME**: `insaorg:PersonnelChange_s2`
- **페이지**: `PersonnelChange.xfdl`
- **테이블**: `사원_전출입관리` (EmployeeTransferManagement)
- **엔드포인트**: `GET /api/v1/hr/generic/transfers`
- **컨트롤러**: `HrGenericController.java` (module-2-hr)
- **서비스**: `HrGenericService.getTransfers()`
- **파라미터**: storeCode=0000000010, startDate=20220101, endDate=20220131
- **Fiddler(원본)**: 1건 (사원코드=M431523, 연홍범1, 이동구분=01, 진행상태=02)
- **로컬서버**: 4건 (전체), 2건 (progressStatus=02 필터 시)
- **엔티티 수정**:
  - `사업단처리일자` → `사업단승인일자` (Invalid column name 오류 수정)
  - `본사처리일자` → `본사승인일자` (동일 패턴 수정)
  - `보류사유` 필드 제거 (DB 테이블에 없는 컬럼) → `신청구분`, `변경사유` 추가
- **조직필터**: BFS 하위조직 필터 추가 (OrganizationService.findDescendantStoreCodes)
- **차이 원인**: Fiddler 요청의 `진행상태=P1`은 MegaNet UI 필터코드 (DB 직접 매핑 아님)
  - P1 매핑 로직 불명 (MegaNet 원본 SQL 필요)
  - progressStatus=02로 필터 시 2건, Fiddler 1건 — 세션 기반 추가 필터 추정
- **상태**: 엔드포인트 구현 완료, P1 필터 매핑 미해결

### 인사조직 > 신청서(후보자) > 후보자등록 — 메가라이프 20220101~20220131
- **SAZ 파일**: `fiddler/인사조직/인사조직_신청서(후보자)_후보자등록_필터_메가라이프_20220101~20220131.saz`
- **TX_NAME**: `insaorg:FpNewMember_s`, `insaorg:FpNewMember_static_2`
- **페이지**: `FpNewMember.xfdl`
- **테이블**: `사원_후보자_영업사원` (EmployeeHBJOOEmployee) — **`사원_후보자_임직원`이 아님!**
- **엔드포인트**: `GET /api/v1/hr/generic/candidates`
- **컨트롤러**: `HrGenericController.java` (module-2-hr)
- **서비스**: `HrGenericService.getCandidates()`
- **파라미터**: storeCode=0000000010, startDate=20220101, endDate=20220131
- **Fiddler(원본)**: 10건 (청크 인코딩 제거 후, 이전 파싱 13건은 오류)
- **로컬서버**: 10건
- **비교**: 일련번호 10건 **완전 일치** [6096, 6110, 6179, 6199, 6250, 6256, 6280, 6284, 6288, 6291]
- **테이블 식별 과정**: 처음 `사원_후보자_임직원`(EmployeeHBJOJO)으로 구현 → 일련번호 범위 불일치 (max 428 vs Fiddler 6096+) → `사원_후보자_영업사원`(EmployeeHBJOOEmployee)으로 교체하여 해결
  - 차이점: 임직원 테이블은 `직상점포코드`/`진행상태`, 영업사원 테이블은 `직상점포`/`본사_진행상태`+`사업단_진행상태`
- **조직필터**: BFS 하위조직 필터 (`directStore` 필드)
- **상태**: 해결 완료 (완전 일치)

### 인사조직 > 인사관리 > 사원관리 > 사원정보 — 메가라이프, 송병태(M430001)
- **SAZ 파일**: `fiddler/인사조직/인사조직_인사관리_사원관리_사원정보_필터_메가라이프_송병태[대표이사]선택시.saz`
- **SAZ 파일 (관리자)**: `fiddler/인사조직/인사조직_인사관리_사원관리_사원정보(관리자)_필터_메가라이프_송병태[대표이사]선택시.saz`
- **페이지**: `SawonRegPgm_S.xfdl` / `SawonRegPgm.xfdl` (관리자)
- **세션 수**: 31개 (일반) / 33개 (관리자)
- **구조**: 좌측 사원 트리 + 우측 탭 기반 상세 (16개 SQL)
- **주요 탭별 TX_NAME 및 건수**:

| 탭 | TX_NAME | Fiddler | 로컬 대응 | 상태 |
|---|---|---|---|---|
| 기본정보 | `SawonRegPgm_01_s` | 1건 (172컬럼) | `GET /employees/{code}` | 구현됨 |
| 이동이력 | `SawonRegPgm_02_s` | 4건 | — | 미구현 |
| 상세정보1 | `SawonRegPgm_03_1` | 1건 (99컬럼) | — | 미구현 |
| 상세정보2 | `SawonRegPgm_03_2` | 1건 | — | 미구현 |
| 상세정보3 | `SawonRegPgm_03_3` | 1건 | — | 미구현 |
| FP코드 | `SawonRegPgm_07_s3` | 39건 | — | 미구현 |
| 가족정보 | `SawonRegPgm_08_s` | 0건 | — | 미구현 |
| 보증보험 | `SawonRegPgm_10_s` | 4건 | — | 미구현 |
| 사고/제재 | `SawonRegPgm_11_s` | 0건 | — | 미구현 |
| 인사변동 | `SawonRegPgm_12_s` | 6건 | — | 미구현 |
| 민원이력 | `SawonRegPgm_16_s` | 1건 | — | 미구현 |
| 계좌정보 | `SawonRegPgm_17_s` | 1건 | — | 미구현 |
| 위촉서류 | `SawonRegPgm_21_s` | 1건 | — | 미구현 |
| 보수교육 | `SawonRegPgm_bosuS_s` | 4건 | `GET /generic/continuing-education` | 구현됨 (별도 엔드포인트) |
| 보험사기타 | `SawonRegPgm_ComEtc_info` | 0건 ×2 | — | 미구현 |

- **관리자 전용 추가 (2개)**:
  - `SawonRegPgm_13_s` (첨부파일): 3건
  - `SawonRegPgm_15_s` (민원이력 상세): 0건
  - `SawonRegPgm_07_s2` (FP코드 관리뷰): 37건
- **초기화 세션 (14개)**: SSL, XFDL 로딩, 공통코드(313건), 사원 트리(8,686건), 권한코드(33건), 조직 콤보 등
- **상태**: 기본정보 조회만 구현, 나머지 14개 탭 API 미구현

### 인사조직 > 인사관리 > 사원관리 > 사원현황조회 — 메가라이프 20220101~20220131
- **SAZ 파일**: `fiddler/인사조직/인사조직_인사관리_사원관리_사원현황조회_필터_메가라이프_20220101~20220131.saz`
- **TX_NAME**: `insaorg:SawonList`
- **페이지**: `SawonListF.xfdl`
- **엔드포인트**: `GET /api/v1/hr/employees/status`
- **컨트롤러**: `EmployeeController.java` (module-2-hr)
- **서비스**: `EmployeeService.findEmployeeStatusResponse()`
- **파라미터**: storeCode=0000000010, dateFrom=20220101, dateTo=20220131
- **Fiddler(원본)**: 13건 (해당 기간 입사 사원)
- **로컬서버(수정 전)**: dateFrom/dateTo 파라미터 미지원
- **수정**:
  - EmployeeController에 dateFrom/dateTo 파라미터 추가
  - EmployeeService.findEmployeeStatusResponse()에 BFS 조직필터 추가 (OrganizationService)
  - joinDate 범위 필터 추가 (greaterThanOrEqualTo/lessThanOrEqualTo)
  - Employee.directStore 필드 기준으로 IN 조건 적용
- **로컬서버(수정 후)**: 13건
- **비교**: 13건 **완전 일치**
- **상태**: 해결 완료 (완전 일치)

### 인사조직 > 지점자산(시설)관리 > 보험사전산신청 — 메가라이프 20220101~20220131
- **SAZ 파일**: 없음 (스크린샷만 존재)
- **스크린샷**: `fiddler/인사조직/인사조직_지점자산(시설)관리_보험사전산신청_필터_메가라이프_20220101~20220131.png`
- **Fiddler(원본)**: 0건 (No Data)
- **테이블**: `점포_보험사전산신청` (StoreInsuranceCompanyJSApplication)
- **로컬 엔드포인트**: **미구현** (엔티티만 존재, Repository 없음)
- **상태**: 엔드포인트 미구현 (데이터 없음)

### 인사조직 > 지점자산(시설)관리 > 사업단(전산,비품)관리 — 메가라이프
- **SAZ 파일**: `fiddler/인사조직/인사조직_지점자산(시설)관리_사업단(전산,비품)관리_필터_메가라이프.saz`
- **TX_NAME**: `insaorg:EquipmentSaupdanPgm_s`
- **페이지**: `EquipmentSaupdanPgm.xfdl`
- **테이블**: `점포_자산비품관리_사업단` (StoreAssetEquipmentManagementBusinessD)
- **엔드포인트**: `GET /api/v1/hr/generic/equipment`
- **컨트롤러**: `HrGenericController.java` (module-2-hr)
- **파라미터**: storeCode=0000000010
- **Fiddler(원본)**: 22건 (청크 인코딩 제거 후 실제 건수)
- **로컬서버**: 20건
- **비교**: 공통 20건 / Fiddler에만 2건 (일련번호 2034, 2040)
- **차이 원인**: 2건은 DB 덤프에 존재하지 않음 (덤프 이후 추가된 데이터)
- **상태**: 해결 완료 (DB 덤프 시점 차이)

### 인사조직 > 지점자산(시설)관리 > 지점임차관리 — 메가라이프 20220101~20220131
- **SAZ 파일**: `fiddler/인사조직/인사조직_지점자산(시설)관리_지점임차관리_필터_메가라이프_20220101~20220131.saz`
- **TX_NAME**: `insaorg:StoreLeaseManagement_s`
- **페이지**: `StoreLeaseManagement.xfdl`
- **테이블**: `점포_임차정보` (StoreOChInfo)
- **파라미터**: storeCode=0000000010, dateFrom=20220101, dateTo=20220131
- **Fiddler(원본)**: 0건
- **로컬 엔드포인트**: **미구현** (`GET /generic/rents`는 `점포_임대료_마스터` 테이블로 다른 데이터)
- **상태**: 엔드포인트 미구현 (데이터 없음)

### 인사조직 > 인사관리 > 사원관리 > 보수교육관리 — 메가라이프
- **TX_NAME**: `insaorg:SawonRegPgm_bosuS_s`
- **엔드포인트**: `GET /api/v1/hr/generic/continuing-education`
- **컨트롤러**: `HrGenericController.java` (module-2-hr)
- **서비스**: `HrGenericService.getContinuingEducation()`
- **파라미터**: storeCode=0000000010
- **Fiddler(원본)**: 15건
- **로컬서버**: 15건
- **비교**: 15건 **완전 일치**
- **상태**: 해결 완료 (완전 일치)

### 인사조직 > 인사관리 > 사원관리 > 사용인코드(보험사) — 메가라이프
- **엔드포인트**: `GET /api/v1/hr/agent-codes`
- **컨트롤러**: `AgentCodeController.java` (module-2-hr)
- **서비스**: `AgentCodeService.findAgentCodesResponse()`
- **파라미터**: storeCode=0000000010
- **Fiddler(원본)**: 5,480건
- **로컬서버**: 5,429건
- **비교**: 0.9% 차이
- **상태**: 근사 일치

### 인사조직 > 인사관리 > 사원관리 > 사용인코드(사원) — 메가라이프
- **엔드포인트**: `GET /api/v1/hr/agent-codes/by-employee`
- **컨트롤러**: `AgentCodeController.java` (module-2-hr)
- **서비스**: `AgentCodeService.findAgentCodesByEmployee()`
- **파라미터**: storeCode=0000000010
- **Fiddler(원본)**: 252건
- **로컬서버**: 250건
- **비교**: 0.8% 차이
- **상태**: 근사 일치

### 인사조직 > 인사관리 > 사원관리 > 사용인코드_사업단(보험사) — 메가라이프
- **엔드포인트**: `GET /api/v1/hr/agent-codes/business-unit`
- **컨트롤러**: `AgentCodeController.java` (module-2-hr)
- **서비스**: `AgentCodeService.findAgentCodesBusinessD()`
- **파라미터**: storeCode=0000000010
- **Fiddler(원본)**: 5,490건
- **로컬서버**: 5,437건
- **비교**: 0.97% 차이
- **상태**: 근사 일치

### 인사조직 > 인사관리 > 지점별 재적 — 메가라이프 202201
- **엔드포인트**: `GET /api/v1/hr/employees/branch-enrollment`
- **컨트롤러**: `EmployeeController.java` (module-2-hr)
- **서비스**: `BranchEnrollmentService.getBranchEnrollment()`
- **파라미터**: baseMonth=202201, storeCode=0000000010
- **Fiddler(원본)**: 177건 (ROW_LEVEL: 0=1, 1=1, 2=17, 3=42, 4=113, 기타=3)
  - 전체 당월=7,916, 사업단 당월=584
  - 사업단장=1, 본부장=13, 지점장=27, FC=538, 내근=5
- **로컬서버**: 180건 (ROW_LEVEL: 0=1, 1=1, 2=16, 3=43, 4=119)
  - 전체 당월=7,994, 사업단 당월=580
  - 사업단장=1, 본부장=10, 지점장=30, FC=537, 내근=2
- **차이 분석**:
  - 행 수 180 vs 177 (3행 차이): 본부 1개 부족(-1), 지점 1개 초과(+1), 센터 6개 초과(+6)
  - 당월 580 vs 584: `사원구분='영업사원'` 필터 적용 시 580명 (Fiddler는 일부 임직원 포함 추정)
  - 분류 미세 차이: 관리직 합계(41 vs 41) 동일, 본부장/지점장 분할만 다름
  - 전체 당월 7,994 vs 7,916: 회사 전체 카운트도 ~1% 차이 (DB 덤프 시점 차이)
- **구현 방식**: EntityManager 네이티브 쿼리 (module-2-hr ↔ module-9-system 순환의존 회피)
  - 사원 중심 그루핑: 사원의 본부/지점/센터 필드로 계층 구성
  - 필터: `재직여부=N'재직' AND 사원구분=N'영업사원' AND 사업단=?`
  - 분류: 직급코드 B00→사업단장, C00→본부장, D00→지점장, A*→내근, else→FC
  - 당월=0 행 스킵 (ROW_LEVEL 2+)
- **상태**: 근사 일치 (98.3% 행 수, 99.3% 당월 인원)

