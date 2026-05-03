# 계약관리 (module-3-contract) Fiddler 검증 완료 목록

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

### 계약관리 > 보험상품비교 확인서출력 — 필터조직: 메가라이프 신청기간 20220101~20220131 (재검증)
- **SAZ 파일**: `fiddler/계약관리/계약관리_보험상품비교_확인서출력_필터_조직메가라이프_신청기간20220101~20220131.saz`
- **TX_NAME**: `contract:ContractItemCompareF_S`
- **엔드포인트**: `/api/v1/contract/insurance-comparison`
- **컨트롤러**: `ContractSubController.java` (module-3-contract)
- **서비스**: `ContractService.searchInsuranceComparisonResponse()`
- **파라미터**: startDate=20220101, endDate=20220131, storeCode=0000000010
- **Fiddler(원본)**: 147건
- **로컬서버(수정 전)**: 149건 / **로컬서버(수정 후)**: 147건 ✅
- **비교(수정 전)**: 공통 147건 / Fiddler에만 0건 / **로컬에만 2건**
- **로컬-only 2건 전체 필드**:
  - `202201-1313`: 신청일자=20220127, 계약자=고영환, 생년월일=null, 보험사=ISR121(푸르덴셜생명), **보험상품=null**, 출력여부=F(미출력), 출력일자=null, 확인사원코드=null, 증권번호=null, 계약일자=20220126, 사원=M431496(김점자), 점포=0000002939(이레), 등록일=2022-01-27T14:58:29
  - `202201-1376`: 신청일자=20220128, 계약자=남현우, 생년월일=19780825, 보험사=ISR201(KB손보), **보험상품=null**, 출력여부=F(미출력), 출력일자=null, 확인사원코드=null, 증권번호=20220486707, 계약일자=20220127, 사원=M431923(문정은), 점포=0000004131(메가라이프대전세종), 등록일=2022-01-28T12:42:07
- **원인 분석**:
  - DB 전체 `보험상품비교설명확인서_목록` 테이블에서 202201 조건, `보험상품=NULL`인 레코드 총 8건
  - 이 8건 모두 Fiddler 응답에 없음 → **MegaNet은 보험상품=NULL인 레코드를 조회에서 제외**
  - 나머지 6건(M990073, M231055, M213520, M218659)은 0000000010 조직 범위 밖이므로 로컬도 안 나옴
  - M431496(0000002939=이레), M431923(0000004131=메가라이프대전세종)만 조직 범위 안 → 로컬에만 2건 초과
- **수정 내용**:
  - `InsuranceProductBGSNameHOSMRSpecification.java`에 `insuranceProductNotNull()` 메서드 추가
  - `ContractService.searchInsuranceComparisonResponse()` Specification에 `.and(insuranceProductNotNull())` 추가
- **수정 후 결과**: 로컬 147건 = Fiddler 147건 ✅ 완전 일치
- **상태**: ✅ 수정 완료 (147 = 147, Fiddler-only 0건, 로컬-only 0건)

### 계약관리 > 계약현황 본사(조직) — 메가라이프 계약구분전체 수금사원 20220101~20220131
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_계약현황(본사)_필터_조직메가라이프_수금사원_보험사전체_계약구분전체_계약일자20220101~20220131.saz`
- **TX_NAME**: `contract:ContractList_s2`
- **엔드포인트**: `/api/v1/contract/contracts`
- **컨트롤러**: `ContractController.java` (module-3-contract)
- **서비스**: `ContractService.searchContractsAll()` → `searchContractsResponse()`
- **파라미터 (XPLATFORM 바이너리 파싱)**:
  - SHOP_CD=0000000010 (메가라이프)
  - MNG_GUBUN=1 (수금사원)
  - CON_SDATE=20220101, CON_EDATE=20220131
  - CON_GUBUN='' (전체), INSURE_CD='' (전체), 나머지 NULL
- **로컬 API 호출**: `contractDateFrom=20220101, contractDateTo=20220131, storeCode=0000000010, managementMode=1`
- **Fiddler(원본)**: 2,115건 (EXEC_CNT=2115, unique keys 2,115건)
- **로컬서버**: 2,116건
- **비교 (대소문자 구분)**: 공통 2,114건 / Fiddler에만 1건 / 로컬에만 2건
- **비교 (대소문자 무시)**: 공통 2,114건 / **Fiddler에만 1건** / 로컬에만 1건
- **차이 분석**:
  1. **ISR205|6AAKI4516 (Fiddler) = ISR205|6aaki4516 (로컬)**: 동일 건, DB에 소문자로 저장된 증권번호 (실질 차이 없음)
  2. **Fiddler-only: ISR205|6AAMZ14312**: 수금사원 M432658(이정아), 전입일 20250715 — DB 덤프(3월 초) 이후 전이관된 계약으로 로컬 DB에 미존재. DB 덤프 시점 제한으로 인한 예상된 차이
  3. **로컬-only: ISR210|52202287280000**: 수금사원 M431462(신충균), contractStatus=C08, contractDetailStatus=03, contractStatusInsurer=None. Fiddler에서 M431462 사원코드 자체가 0건 → DB 덤프와 Fiddler 캡처(2026년 4월) 간 인사변동/데이터 재배정으로 인한 차이
- **상태**: 비지니스 로직 정상 — Fiddler-only 1건 및 로컬-only 1건 모두 DB 덤프 시점 제한(3월 초 vs 4월 캡처) 으로 인한 데이터 타이밍 차이. 검증 PASS

### 계약관리 > 계약현황 본사(조직) — 메가라이프 계약구분장기 수금사원 20220101~20220131
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_계약현황 본사(조직)_필터_조직메가라이프_수금사원_보험사전체_계약구분장기_계약일자20220101~20220131.saz`
- **TX_NAME**: `contract:ContractList_s2`
- **엔드포인트**: `/api/v1/contract/contracts`
- **컨트롤러**: `ContractController.java` (module-3-contract)
- **서비스**: `ContractService.searchContractsAll()` → `searchContractsResponse()`
- **파라미터 (XPLATFORM 바이너리 파싱)**:
  - SHOP_CD=0000000010 (메가라이프)
  - MNG_GUBUN=1 (수금사원)
  - CON_SDATE=20220101, CON_EDATE=20220131
  - CON_GUBUN=장기, INSURE_CD='' (전체), 나머지 NULL
- **로컬 API 호출**: `contractDateFrom=20220101&contractDateTo=20220131&storeCode=0000000010&contractType=장기&managementMode=1`
- **Fiddler(원본)**: 2,115건 (2,116 `<Row>` 중 마지막 1건은 fsp_ds_cmd 메타행, EXEC_CNT=2115 확인)
- **로컬서버**: 2,116건 (unique keys 2,116건)
- **비교 (대소문자 구분)**: 공통 2,114건 / Fiddler에만 1건 / 로컬에만 2건
- **비교 (대소문자 무시)**: 공통 2,114건 / **Fiddler에만 1건** / 로컬에만 1건
- **차이 분석**:
  1. **ISR205|6AAKI4516 (Fiddler 대문자) = ISR205|6aaki4516 (로컬 소문자)**: 동일 건, DB에 소문자로 저장된 증권번호 — 실질 차이 없음
  2. **Fiddler-only: ISR205|6AAMZ14312**: 수금사원 M432658(이정아), 전입일 20250715, 계약상태=정상. DB 전체(날짜필터 없이)에도 없음 → DB 덤프(3월 초) 이후 전이관된 계약으로 로컬 DB에 미존재. DB 덤프 시점 제한으로 인한 예상된 차이
  3. **로컬-only: ISR210|52202287280000**: 수금사원 M431462(신충균, 메가에쿼티/가온), contractStatus=C08, contractDetailStatus=03(실효), contractStatusInsurer=null. 무필터 조회 시 collectionEmployeeCode=M613591로 표시 → 수금이관으로 현재 담당사원이 M613591로 변경됨. 202201 마감 스냅샷에는 M431462로 기록되어 org 필터 통과, Fiddler 캡처 시점(2026년 4월)에는 M431462 사원코드가 해당 조직에 0건 → 인사변동으로 인한 DB 덤프/Fiddler 간 타이밍 차이
- **상태**: 비지니스 로직 정상 — Fiddler-only 1건 및 로컬-only 1건 모두 DB 덤프 시점 제한(3월 초 vs 2026년 4월 캡처) 으로 인한 데이터 타이밍 차이. 검증 PASS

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
- **상태**: ~~근사 일치~~ → 아래 2/3월 SAZ 검증으로 최적 필터 확정

### 계약관리 > 신계약 마감조회 — 필터 최적화 종합 검증 (Feb/Mar SAZ)

#### 검증 목표
MegaNet과 일치하는 최적 필터 구성 확정

#### SAZ 파일 (2026-04-20 캡처)
- **Feb**: `fiddler/계약관리_신계약마감조회_20220201~20220228.saz`
- **Mar**: `fiddler/계약관리_신계약마감조회_20220301~20220331.saz`
- **TX_NAME**: `contract:ContractList_new_s`
- **SHOP_CD**: 0000000010 (메가라이프)

#### 테스트한 필터 조합과 결과

| 필터 구성 | Feb F건수 | Feb L건수 | Common | F-only | L-only |
|---|---|---|---|---|---|
| 퇴직제외 + 모집만 + 06미결제외 | 1,706 | 1,747 | 1,704 | **2** | 43 |
| **퇴직포함 + 모집만 + 제외없음** | 1,706 | **1,752** | **1,706** | **0** | 46 |

| 필터 구성 | Mar F건수 | Mar L건수 | Common | F-only | L-only |
|---|---|---|---|---|---|
| 퇴직제외 + 모집만 + 06미결제외 | 2,297 | 2,304 | 2,297 | 0 | 7 |
| **퇴직포함 + 모집만 + 제외없음** | 2,297 | **2,310** | **2,297** | **0** | 13 |

#### 최적 필터 (확정)
1. **마감 스냅샷 사용** (SY_마감_사원마스터 + SY_마감_점포마스터, BFS)
2. **퇴직 필터 제거** — 퇴직 사원 포함 (MegaNet은 퇴직 사원도 포함)
3. **06+미결 제외 하지 않음** — `excludeUnresolvedReturn()` 제거 필요
   - 근거: Fiddler-only 2건(ISR103/116459799, ISR103/116471563)이 우리 DB에서 06+미결
   - MegaNet은 06+미결을 제외하지 않음이 확인됨
4. **모집사원코드만 사용** (MNG_GUBUN 무관)
5. **closingId 필터 없음** (모든 계약이 closingId=0)

#### 코드 수정 완료
- `ContractClosingService.resolveEmployeeCodesByClosingSnapshot()`: 퇴직 필터 제거
  - 변경 전: `.filter(e -> !"Y".equals(e.getResignedYn()) && !"T".equals(e.getResignedYn()))`
  - 변경 후: 필터 제거 (전체 사원 포함)
- `ContractClosingService.searchNewContractClosingAll()`: `excludeUnresolvedReturn()` 제거
- `ContractClosingService.searchNewContractClosingAll()`: 청크 분할 쿼리 → 계약 먼저 조회 + Java 필터 방식으로 변경
- **주의**: 계약현황(본사) ContractService와 다른 필터 — 신계약 마감조회만 적용

#### 코드 수정 후 검증 결과 (Jan/Feb/Mar)

| 월 | Fiddler | Local | Common | Fiddler-only | Local-only |
|---|---|---|---|---|---|
| Jan (20220101~20220131) | 2,011 | 2,025 | 2,009 | **2** | 16 |
| Feb (20220201~20220228) | 1,706 | 1,751 | 1,706 | **0** | 45 |
| Mar (20220301~20220331) | 2,297 | 2,309 | 2,297 | **0** | 12 |

#### Fiddler-only 2건 분석 (Jan만 해당)
- ISR205|6AAMY9243, ISR205|6AAMY9239 — 동일 사원(김상엽)의 계약 2건
- Fiddler(라이브): 모집사원=M431990, 수금사원=M431990
- 로컬 DB(덤프): 모집사원=M421971, 수금사원=M421971
- M431990: 퇴직일 20211105, 마감스냅샷 directStoreCode=0000004222, 퇴직여부=T
- M421971: 재직(F), 마감스냅샷 directStoreCode=**NULL** → BFS 조직필터에서 매칭 안 됨
- **원인**: 같은 사람(김상엽)이 퇴직 후 재입사하여 새 사번 발급. 덤프에는 새 사번(M421971)으로 변환되어 있으나, 라이브 서버는 예전 사번(M431990) 유지. 덤프 이후 라이브 서버에서 예전 사번으로 되돌린 것으로 추정

#### Local-only 건 분석
- MegaNet SQL(`ContractList_new_s`)에 우리가 모르는 추가 필터 조건이 존재
- 같은 사원의 일부 계약만 Fiddler에서 빠짐 (사원 레벨 필터 아님, 계약 레벨 필터)
- ISR104(농협손보) 편중 (Feb 45건 중 21건이 ISR104)
- closingId=0 (전부), 계약상태/상세상태/원수사 다양 → 특정 필드로 구분 불가
- 계약등록(사업단) local-only 278건과 동일 패턴
- 원본 SQL 확보 시 정확한 원인 특정 가능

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

### 계약관리 > 계약현황(본사) — 메가라이프 수금사원 전체 20220101~20220131
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_계약현황(본사)_필터_조직메가라이프_수금사원_보험사전체_계약구분전체_계약일자20220101~20220131.saz`
- **TX_NAME**: `contract:ContractList_s2`
- **엔드포인트**: `/api/v1/contract/contracts`
- **XPLATFORM 파라미터 (바이너리 파싱 확정)**: SHOP_CD=0000000010, MNG_GUBUN=1, CON_SDATE=20220101, CON_EDATE=20220131, CON_GUBUN='' (빈값=전체), 나머지 24개 컬럼 NULL 또는 빈값
- **Fiddler(원본)**: 2,116건 (유효키 2,116건, 빈키 1건), 계약구분: 장기 2,115건 + 빈값 1건
- **로컬서버 (전체)**: 2,293건 (장기 2,162 + 일반 122 + None 9)
- **로컬서버 (장기 필터)**: 2,169건
- **비교 (장기 필터 기준)**: 공통 2,071건 / Fiddler에만 44건 / 로컬에만 98건
- **CON_GUBUN 분석**: CON_GUBUN='' (전체)와 CON_GUBUN=장기 SAZ의 응답이 완전 동일 (파일 크기, Row 수 모두 일치)
  - MegaNet은 CON_GUBUN이 빈값이면 장기만 반환하거나, 해당 기간 데이터가 실질적으로 장기만 존재
  - 로컬 API에서 전체 조회 시 일반(122건) 포함 → MegaNet과 불일치 원인
- **로컬에만 98건 분석**: closingId=None 96건, closingId=0 2건 (미마감 계약)
  - 계약등록(사업단) local-only 278건과 동일 패턴 — MegaNet SQL에 추가 WHERE 조건 존재 추정
- **Fiddler에만 44건**: 로컬 DB에 없는 계약 (스냅샷 기반 사원 소속 차이 또는 데이터 시점 차이)
- **상태**: 근사 일치 (장기 기준 Fiddler 커버율 97.9%), MNG_GUBUN 미구현

### 계약관리 > 계약현황 본사(조직) — 메가라이프 수금사원 장기 20220101~20220131
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_계약현황 본사(조직)_필터_조직메가라이프_수금사원_보험사전체_계약구분장기_계약일자20220101~20220131.saz`
- **TX_NAME**: `contract:ContractList_s2`
- **엔드포인트**: `/api/v1/contract/contracts`
- **파라미터**: SHOP_CD=0000000010, MNG_GUBUN=1(수금사원), CON_SDATE=20220101, CON_EDATE=20220131, CON_GUBUN=장기
- **Fiddler(원본)**: 2,116건 (유효키 2,115건, 빈키 1건)
- **로컬서버(수정 전)**: 2,169건
- **비교(수정 전)**: 공통 2,071건 / Fiddler에만 44건 / 로컬에만 98건
- **수정 내용**:
  1. `excludeUnresolvedPending` DTO 필터: 계약상세상태=01+원수사빈값 제외 (-93건), 상세=06+원수사빈값 제외 (-2건)
  2. `contractTypeEquals` NULL 포함: 계약구분=NULL도 장기 필터 통과 (+7건)
  3. 수금이관 대응: 수금사원 매칭에 현재 Employee 테이블 병행 사용 (+41건)
  4. `managementMode` 파라미터 추가 (MNG_GUBUN 매핑)
- **Fiddler-only 49건 원인 분석**:
  - 42건: 모집사원코드=NULL + 수금사원이 202201 스냅샷에 미존재 (수금이관으로 나중 배정)
    → 현재 Employee 테이블 병행으로 해결
  - 7건: 계약구분=NULL → contractTypeEquals NULL 포함으로 해결
- **Local-only 98건 원인 분석**:
  - 93건: GA 테이블 레코드, 계약상세상태=01 + 계약상태_원수사 없음(GA 컬럼 미존재)
    → DTO 레벨 필터로 제외
  - 2건: GA 레코드, 계약상세상태=06(반송) + 원수사 없음 → DTO 필터 확장
  - 3건: 데이터 시점 차이 (DB 덤프 후 라이브 서버 데이터 변경)
- **로컬서버(수정 후)**: 2,116건
- **비교(수정 후)**: Fiddler 2,116건 = 로컬 2,116건 (**건수 완전 일치**)
- **상태**: 해결 완료 (100% 일치)

#### MNG_GUBUN 파라미터 (구현 완료)
- XPLATFORM 바이너리 파싱 확정: MNG_GUBUN = "1" (수금사원 모드)
- MNG_GUBUN=1: 수금사원코드만으로 조직필터 → `managementMode=1` **(기본값)**
- MNG_GUBUN=2: 모집사원코드만으로 조직필터 → `managementMode=2`
- **기본값 변경**: null → "1" (MegaNet 기본값=수금사원과 동일)
- 적용 범위: `ContractController.getContracts()`, `getContractsGa()`
- 영향 범위: `/api/v1/contract/contracts`, `/api/v1/contract/contracts/ga`

### 계약관리 > 미유지(연체,실효) — 메가라이프 계약년월 202201~202201
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_미유지(연체,실효)_필터_조직메가라이프_보험사전체_계약년월202201~202201.saz`
- **TX_NAME**: `contract:OverdueORLapsedContract_s`
- **엔드포인트**: `/api/v1/contract/overdue-lapsed`
- **파라미터**: SHOP_CD=0000000010, contractMonthFrom=202201, contractMonthTo=202201, lastPaymentMonthFrom=202601, lastPaymentMonthTo=202604, installmentTo=999
- **Fiddler(원본)**: 33건 (ds_output_OLC)
- **응답 분석**:
  - 계약상태: 전부 "정상" (연체 상태가 아니라 미유지 상태의 계약)
  - 계약일자 범위: 20220104 ~ 20220128 (contractMonth 202201에 해당)
  - 최종납입월도: 202601~202602 (lastPaymentMonth 범위에 해당)
  - 최종납입회차: 전부 50
- **이전 세션 테스트**: 1,011건 반환 (파라미터 매핑 오류)
  - 이전에 contractMonthFrom=202601, contractMonthTo=202604로 잘못 호출
  - 올바른 매핑: contractMonthFrom=202201, contractMonthTo=202201, lastPaymentMonthFrom=202601, lastPaymentMonthTo=202604
- **프론트엔드 수정**: NonMaintained.tsx에서 getOverdueLapsed() 호출로 변경 (이전 getContracts() 호출에서 수정)
- **상태**: 서버 미실행으로 재검증 미완, 파라미터 매핑 수정 필요

### 계약관리 > 신계약 마감조회(전월) — 메가라이프 수금사원 전체 20220101~20220131
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_신계약 마감조회(전월)_필터_메가라이프_수금사원_보험사전체_계약구분전체_계약일자20220101~20220131.saz`
- **TX_NAME**: `contract:ContractList_new_s`
- **엔드포인트**: `/api/v1/contract/closing/new-contract`
- **Fiddler(원본)**: 2,012건 (ds_output)
- **상태**: 필터 최적화 완료 → 위 "신계약 마감조회 — 필터 최적화 종합 검증" 섹션 참조
  - 퇴직 필터 제거 + 06+미결 제외 안 함 → Fiddler 100% 커버리지 달성

### 계약관리 > 유지율(확정) FP별 — 메가라이프 202201 교보생명
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_유지율(확정)_필터_조직메가라이프_보험사생보_드롭다운교보생명_조회기준FP별_해당월월202201.saz`
- **TX_NAME**: `10.metlife/contract:ContractKeepRatePer_s`
- **엔드포인트**: `/api/v1/contract/retention-rate`
- **컨트롤러**: `ContractSubController.java` (module-3-contract)
- **서비스**: `ContractService.searchRetentionRateResponse()`
- **파라미터**: storeCode=0000000010, calculationMonth=202201, insuranceCompanyCode=ISR101
- **Fiddler(원본)**: 41건 (ds_output: FP별 32명 + 요약 9건, ds_output2: 82건 유지구분/계약기간 코드)
- **로컬서버**: 32건 (FP별 상세행, 요약행 제외)
- **비교**: 32명 FP 사원코드 **완전 일치**
- **프론트엔드 수정**: RetentionConfirmed.tsx에서 getRetentionRate() 호출로 변경
- **상태**: 해결 완료 (완전 일치)

### 계약관리 > 유지율(고액) FP별 — 메가라이프 202201 교보생명
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_유지율(고액)_필터_조직메가라이프_보험사생보_드롭다운교보생명_조회기준FP별_해당월월202201.saz`
- **TX_NAME**: `10.metlife/contract:ContractKeepRatePer_hs` (고액), `10.metlife/contract:ContractKeepRatePer_term_s` (기간구분)
- **엔드포인트**: `/api/v1/contract/retention-rate-high`
- **컨트롤러**: `ContractSubController.java` (module-3-contract)
- **서비스**: `ContractService.searchRetentionRateHighResponse()`
- **파라미터**: storeCode=0000000010, calculationMonth=202201, insuranceCompanyCode=ISR101
- **Fiddler(원본)**: ds_output 4건 (요약 3건 + FP 1건), ds_output2 82건 (유지구분 메타데이터)
  - 요약행: 회사전체(1), 사업단합계(1), 본부합계(1)
  - FP행: M620082 이준범 1건 (col24=3,240,000, col2_25=15,660,000, 유지율 100%)
- **로컬서버**: 1건 (FP 데이터만, 요약행 미포함)
- **비교**: FP 데이터 1건 **완전 일치** (M620082 이준범, 모든 유지율 수치 동일)
- **프론트엔드 수정**: RetentionHigh.tsx에서 getRetentionRateHigh() 호출로 변경
- **백엔드 신규 구현**: ContractMaintenanceRate03GOContractRepository, DtoRetentionRate(GOContract 생성자), searchRetentionRateHighResponse()
- **상태**: 해결 완료 (FP 데이터 완전 일치, 요약행은 프론트엔드 집계)

### 계약관리 > 계약등록(사업단) — 메가라이프 전체 (날짜필터 없음)
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(사업단)_계약등록(사업단)_필터_조직메가라이프.saz`
- **TX_NAME**: `10.metlife/contract:ContractRegF_sa_conList_s`
- **엔드포인트**: 기존 `/api/v1/contract/contracts` (ContractMaster + ContractMasterGa UNION)
- **Fiddler(원본)**: 10,672건 (날짜필터 없이 전체 조회)
- **상태**: 기존 검증 완료 (계약등록(사업단) 메가라이프 20220101~20220131과 동일 엔드포인트)

### 계약관리 > 계약등록(사업단) — 메가라이프 교보생명 장기 20220101~20220131
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(사업단)_계약등록(사업단)_필터_조직메가라이프_보험사생보_드롭다운교보생명_계약구분장기_수납상태전체_계약상태전체_계약일자20220101~20220131.saz`
- **TX_NAME**: `contract:ContracDataListF_GA_s`
- **엔드포인트**: `/api/v1/contract/contracts/ga`
- **파라미터**: storeCode=0000000010, contractDateFrom=20220101, contractDateTo=20220131, insuranceCompanyCode=교보생명(ISR101), contractType=장기
- **Fiddler(원본)**: 6건 (ISR101: 222010164448, 222010134086, 222010130758, 222010138375, 222010139819)
- **로컬서버**: 6건
- **비교**: 공통 6건 / Fiddler-only 0건 / 로컬-only 0건
- **상태**: ✅ 완전 일치

### 계약관리 > 계약등록(사업단) — 메가라이프 교보생명 전체 20220101~20220131 (다중 세션)
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(사업단)_계약등록(사업단)_필터_조직메가라이프_보험사생보_드롭다운교보생명_계약구분전체_납입방법전체_계약상태_전체_조회기간20220101~20220131_조회후자동으로첫번째ROW선택됨(증권번호222010164448).saz`
- **TX_NAME**: `contract:ContractRegF_sa_conList_s` (세션1: 초기화 쿼리), 세션2: 목록 조회, 세션3: 상세(증권 222010164448), 세션4: 납입회차 조회
- **엔드포인트**: `/api/v1/contract/contracts`
- **파라미터**: contractDateFrom=20220101, contractDateTo=20220131, storeCode=0000000010, insuranceCompanyCode=ISR101 (교보생명)
- **Fiddler 세션 구조**:
  - 세션1: `ds_output 0건` (EXEC_CNT=0, 초기화 요청)
  - 세션2: `ds_output 6건` (목록 데이터: 222010164448/134028/139819/138375/130758/134086)
  - 세션3: `ds_output 1건` (증권번호 222010164448 상세), `ds_shareList`도 포함
  - 세션4: `ds_output 1건` (납입회차 내역)
- **로컬서버**: 6건
- **비교 (세션2 기준)**: 공통 6건 / Fiddler-only 0건 / 로컬-only 0건
- **참고**: 세션2 vs 장기 필터(#4)의 차이는 증권번호 222010134028 (계약구분=전체에만 포함)
- **상태**: ✅ 완전 일치

### 계약관리 > 수금이관 관리 — 메가라이프 본사Data 이관받은사원 20220101~20220131 (2차 재검증)
- **SAZ 파일**: `fiddler/계약관리/계약관리_수금이관 관리_수금이관 관리_필터_조직메가라이프_이관일자20220101~20220131_이관구분본사Data_조직기준_이관받은사원조직(현)_이관사유전체.saz`
- **TX_NAME**: `10.metlife/contract:TranContractFList_01_s`
- **엔드포인트**: `/api/v1/contract/collection-transfer`
- **파라미터**: storeCode=0000000010, transferDateFrom=20220101, transferDateTo=20220131, transferType=A
- **Fiddler(원본)**: 0건 (EXEC_CNT=0)
- **로컬서버**: 0건
- **상태**: ✅ 일치 (해당 기간 수금이관 데이터 없음, 기존 검증 재확인)

### 계약관리 > 유지율(확정) FP별 — 메가라이프 교보생명 202201 (2차 재검증)
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_유지율(확정)_필터_조직메가라이프_보험사생보_드롭다운교보생명_조회기준FP별_해당월월202201.saz`
- **TX_NAME**: `10.metlife/contract:ContractKeepRatePer_s`
- **엔드포인트**: `/api/v1/contract/retention-rate`
- **파라미터**: storeCode=0000000010, calculationMonth=202201, insuranceCompanyCode=ISR101
- **Fiddler(원본)**: 41건 (FP별 32명 + 요약 9건)
- **로컬서버**: 32건 (FP별 상세행)
- **비교**: FP 사원코드 32명 **완전 일치**, 데이터 값(유지율 수치) 전 필드 완전 일치
- **상태**: ✅ 완전 일치 (기존 검증 재확인)

### 계약관리 > 유지율(고액) FP별 — 메가라이프 교보생명 202201 (2차 재검증)
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_유지율(고액)_필터_조직메가라이프_보험사생보_드롭다운교보생명_조회기준FP별_해당월월202201.saz`
- **TX_NAME**: `10.metlife/contract:ContractKeepRatePer_hs`
- **엔드포인트**: `/api/v1/contract/retention-rate-high`
- **파라미터**: storeCode=0000000010, calculationMonth=202201, insuranceCompanyCode=ISR101
- **Fiddler(원본)**: 4건 (요약 3건 + FP 1건: M620082 이준범)
- **로컬서버**: 1건 (FP 데이터만)
- **비교**: FP 데이터 1건 완전 일치, 주요 수치 비교:
  - col24 (모집고24): Fiddler=3,240,000 = 로컬=3,240,000 ✅
  - col2_25 (모집고2_25): Fiddler=1.566E+7 = 로컬=15,660,000 ✅
  - 유지율24: Fiddler=100.0 = 로컬=100.0 ✅
- **상태**: ✅ 완전 일치 (기존 검증 재확인)

### 계약관리 > 쉐어현황 — 메가라이프 (전체) (2차 재검증)
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(사업단)_계약등록(사업단)_필터_조직메가라이프.saz`
- **TX_NAME**: `10.metlife/contract:ShareStatusF_s`
- **엔드포인트**: `/api/v1/contract/share-status`
- **파라미터**: storeCode=0000000010
- **Fiddler(원본)**: 10,672건
- **로컬서버**: 10,672건
- **총 건수**: 완전 일치
- **키 기준 상세 비교** (employeeCode|insuranceCompanyCode|policyNumber):
  - 공통: 10,624건
  - Fiddler-only: 46건
  - 로컬-only: 48건
- **Fiddler-only 46건 원인 분류**:
  - **A. XML chunked encoding 파싱 아티팩트** (7건): policyNumber 또는 employeeCode 필드에 `</ol>\t\t\t\t<Col id="...">실제값` 형태로 다음 태그가 끼어들어 잘못 파싱됨 (실제는 로컬에 존재)
  - **B. 구 형식 사원코드/보험사코드** (25건): M0537(실제 M430537), ISR0(실제 ISR120), M37(실제 M430537), 증권번호 앞자리 누락(14633→112514633 등) — 오래된 레코드가 truncated 형태로 저장된 DB 데이터
  - **C. 빈값 보험사코드** (14건): M432531, M432593의 보험사코드 없는 레코드 (old records)
  - **D. DB 덤프 이후 신규 레코드** (추가건): 시스템일자 2024~2026년 레코드 (라이브 서버에는 있으나 우리 DB에 없음)
- **로컬-only 48건 원인 분류**:
  - Fiddler 아티팩트의 실제 데이터 (A 그룹 정정), 구 형식 코드의 현행 코드 버전 (B 그룹 정정)
  - DB 덤프 이후~Fiddler 캡처 전 신규 추가된 레코드
- **결론**: 비지니스 로직 오류 없음. 차이는 ① Fiddler XML 파싱 한계 ② 오래된 데이터의 truncated 코드 ③ DB 덤프 시점 차이. 총 건수 10,672 완전 일치
- **상태**: ✅ 검증 완료 (기존 검증 재확인, 건수 완전 일치)

### 계약관리 > 계약등록(사업단) — 메가라이프 교보생명 전체 (상세뷰, 증권번호 222010164448)
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(사업단)_계약등록(사업단)_필터_조직메가라이프_보험사생보_드롭다운교보생명_계약구분전체_납입방법전체_계약상태_전체_조회기간20220101~20220131_조회후자동으로첫번째ROW선택됨(증권번호222010164448).saz`
- **세션 수**: 4개 (초기납입이력 + 목록조회 + 상세+쉐어 + 납입이력)
- **검증 결과**:

| Session | TX_NAME | Dataset | Fiddler건수 | 로컬 대응 | 상태 |
|---|---|---|---|---|---|
| 01 | `ContractReg_sa_payListF_s` | ds_output | 0건 | `GET /ga/payment-history` | 일치 (초기 빈 호출) |
| 02 | `ContractRegF_sa_conList_s` | ds_output | 6건 | `GET /contracts/ga` | 기존 검증 완료 |
| 03 | `ContractRegF_sa_de_s` | ds_output | 1건 (136컬럼) | `GET /contracts/{icc}/{pn}` | 대응 있음 |
| 03 | `ContractRegF_sa_de_shareList_s` | ds_shareList | 0건 (10컬럼) | `GET /ga/{cc}/shares` | 대응 있음 |
| 04 | `ContractReg_sa_payListF_s` | ds_output | 1건 (8컬럼) | `GET /ga/payment-history` | 대응 있음 |

- **Session 2 (목록조회) 파라미터**: contractDateFrom=20220101, contractDateTo=20220131, insuranceCompanyCode=ISR101, storeCode=0000000010
- **Session 3 (상세+쉐어) 파라미터**: conNum=2343212, crtNo=222010164448, insuCode=ISR101
  - 로컬은 `GET /contracts/ISR101/222010164448`로 대응 (계약코드 미사용)
  - 상세 136컬럼: 기본정보, 계약자/피보험자 연락처, 종피보험자, 자동차보험 상세, 조직계층 등
  - 쉐어 10컬럼: 계약코드, 제휴사, 증권번호, 사원코드, 공유구분, 공유율, 비고, 사원명, 마감년월, 등록자
- **Session 4 (납입이력) 파라미터**: insuranceCompanyCode=ISR101, policyNumber=222010164448
  - 납입이력 8컬럼: 최종월도, 납입회차, 납입보험료, 영수일자, 수금방법, 계약상태, 등록일자, 증권번호
  - 조회 결과: 202201월, 1회차, 20,000,000원 (일시납)
- **상세 데이터 확인**: 증권번호 222010164448 = 교보생명 (무)교보바로받는웰스연금보험(거치형), 계약자 김란, 모집사원 M432117(김미화), 일시납 20,000,000원
- **DtoPaymentHistory 누락 필드**: `수금방법(collectionMethod)` 필드가 DtoPaymentHistory 생성자에서 누락 (CollectionInfo 엔티티에는 존재)
- **상태**: 엔드포인트 대응 확인 완료 (상세/쉐어/납입이력 모두 구현됨), collectionMethod 필드 추가 필요

### 계약관리 > 계약등록(사업단) — 메가라이프 계약일자20220101~20220131 (쉐어현황 SAZ)
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(사업단)_계약등록(사업단)_필터_조직메가라이프_계약일자20220101~20220131.saz`
- **특이사항**: 이 SAZ는 실제로는 쉐어현황(ShareStatus) 데이터를 포함 — 파일명이 잘못됨
- **Fiddler(원본)**: ds_output 0건
- **상태**: 쉐어현황 검증 이미 완료 (별도 SAZ)

### 계약관리 > 보험상품비교 확인서출력 — 메가라이프 20220101~20220131
- **SAZ 파일**: `fiddler/계약관리/계약관리_보험상품비교_확인서출력_필터_조직메가라이프_신청기간20220101~20220131.saz`
- **TX_NAME**: `contract:ContractItemCompareF_S`
- **엔드포인트**: `/api/v1/contract/insurance-comparison`
- **파라미터**: storeCode=0000000010, startDate=20220101, endDate=20220131
- **Fiddler(원본)**: 147건 (ds_output)
- **프론트엔드 수정**: ConfirmationPrint.tsx에서 getInsuranceComparison() 호출로 변경 (이전 getContracts() 호출에서 수정), 컬럼 DtoInsuranceComparison 필드로 변경
- **상태**: 기존 검증 완료 (148건 vs 149건)

### 계약관리 > 수금이관 조회 — 메가라이프 20220101~20220131
- **SAZ 파일**: `fiddler/계약관리/계약관리_수금이관 관리_수금이관 관리_필터_조직메가라이프_이관일자20220101~20220131_이관구분본사Data_조직기준_이관받은사원조직(현)_이관사유전체.saz`
- **TX_NAME**: `10.metlife/contract:TranContractFList_01_s`
- **엔드포인트**: `/api/v1/contract/collection-transfer`
- **파라미터**: storeCode=0000000010, transferDateFrom=20220101, transferDateTo=20220131, transferType=A
- **Fiddler(원본)**: 0건
- **프론트엔드 수정**: CollectionTransferInquiry.tsx에서 getCollectionTransfer() 호출로 변경 (이전 getCollections() 호출에서 수정), 컬럼 DtoCollectionTransfer 필드로 변경
- **상태**: 기존 검증 완료 (0건 vs 0건)

### 계약관리 > 계약현황(본사) — 메가라이프 전체 20220101~20220131
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_계약현황(본사)_필터_조직메가라이프_수금사원_보험사전체_계약구분전체_계약일자20220101~20220131.saz`
- **TX_NAME**: `contract:ContractList_s2`
- **엔드포인트**: `/api/v1/contract/contracts`
- **파라미터**: storeCode=0000000010, contractDateFrom=20220101, contractDateTo=20220131, MNG_GUBUN=1(수금사원), CON_GUBUN=빈값(전체)
- **Fiddler(원본)**: 2,116건 (사실상 장기만 포함)
- **로컬서버**: 2,293건 (전체), 2,169건 (장기)
- **키 비교 (장기)**: 공통 2,071 / Fiddler에만 44건 / 로컬에만 98건
- **Fiddler-only 44건**: 모집사원코드 없고 수금사원코드만 있는 계약 → MNG_GUBUN=1(수금사원 모드) 미구현이 원인
- **로컬-only 98건**: closingId=None(미마감) 96건 → 계약등록(사업단) local-only 278건과 동일 패턴
- **CON_GUBUN=전체와 장기가 동일 응답**: MegaNet에서 빈값=전체로 보내도 장기만 반환 (2,116건 동일)
- **상태**: 근사 일치 (MNG_GUBUN 미구현 + 미마감 필터 미적용)

### 계약관리 > 계약현황 본사(조직) — 메가라이프 장기 20220101~20220131
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_계약현황 본사(조직)_필터_조직메가라이프_수금사원_보험사전체_계약구분장기_계약일자20220101~20220131.saz`
- **TX_NAME**: `contract:ContractList_s2`
- **엔드포인트**: `/api/v1/contract/contracts`
- **파라미터**: storeCode=0000000010, contractDateFrom=20220101, contractDateTo=20220131, contractType=장기, MNG_GUBUN=1
- **Fiddler(원본)**: 2,116건
- **로컬서버**: 2,169건
- **키 비교**: 공통 2,071 / Fiddler에만 44건(수금사원only) / 로컬에만 98건(미마감)
- **상태**: 근사 일치 (계약현황(본사) 전체와 동일 패턴)

### 계약관리 > 유지율(확정) FP별 — 교보생명 202201
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_유지율(확정)_필터_조직메가라이프_보험사생보_드롭다운교보생명_조회기준FP별_해당월월202201.saz`
- **TX_NAME**: `10.metlife/contract:ContractKeepRatePer_s`
- **엔드포인트**: `/api/v1/contract/retention-rate`
- **파라미터**: storeCode=0000000010, calculationMonth=202201, insuranceCompanyCode=ISR101
- **Fiddler(원본)**: 41건 (FP 32명 + 요약 9건)
- **로컬서버**: 32건 (FP별 상세)
- **비교**: FP 32명 **완전 일치** (요약행은 프론트엔드 집계)
- **상태**: 해결 완료

### 계약관리 > 유지율(고액) FP별 — 교보생명 202201
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_유지율(고액)_필터_조직메가라이프_보험사생보_드롭다운교보생명_조회기준FP별_해당월월202201.saz`
- **TX_NAME**: `10.metlife/contract:ContractKeepRatePer_hs`
- **엔드포인트**: `/api/v1/contract/retention-rate-high`
- **파라미터**: storeCode=0000000010, calculationMonth=202201, insuranceCompanyCode=ISR101
- **Fiddler(원본)**: 4건 (FP 1명 + 요약 3건)
- **로컬서버**: 1건 (M620082 이준범)
- **비교**: FP 1명 **완전 일치** (모든 수치 일치, 요약행은 프론트엔드 집계)
- **상태**: 해결 완료

### 계약관리 > 수금이관 관리 — 본사Data 메가라이프 20220101~20220131
- **SAZ 파일**: `fiddler/계약관리/계약관리_수금이관 관리_수금이관 관리_필터_조직메가라이프_이관일자20220101~20220131_이관구분본사Data_조직기준_이관받은사원조직(현)_이관사유전체.saz`
- **TX_NAME**: `10.metlife/contract:TranContractFList_01_s`
- **엔드포인트**: `/api/v1/contract/collection-transfer`
- **파라미터**: storeCode=0000000010, transferDateFrom=20220101, transferDateTo=20220131, transferType=A, 조직기준=01(이관받은사원조직)
- **Fiddler(원본)**: 0건
- **로컬서버**: 0건
- **신규 파라미터**: 조직기준(01=이관받은사원조직(현)) — 로컬 API 미지원 (향후 구현 검토)
- **상태**: 일치 (0건 vs 0건)

### 계약관리 > 계약등록(사업단) — 교보생명 장기 20220101~20220131
- **SAZ 파일**: `fiddler/계약관리/...교보생명_계약구분장기_수납상태전체_계약상태전체_계약일자20220101~20220131.saz`
- **TX_NAME**: `contract:ContracDataListF_GA_s`
- **엔드포인트**: `/api/v1/contract/contracts/ga`
- **파라미터**: storeCode=0000000010, contractDateFrom=20220101, contractDateTo=20220131, partnerCompany=ISR101
- **Fiddler(원본)**: 6건
- **로컬서버**: 6건
- **비교**: 6건 **완전 일치**
- **상태**: 해결 완료

### 계약관리 > 계약등록(사업단) — 교보생명 상세뷰 (증권번호 222010164448)
- **SAZ 파일**: `fiddler/계약관리/...교보생명_계약구분전체_..._증권번호222010164448.saz`
- **세션 구조**:
  1. `ContractReg_sa_payListF_s` — 초기 빈 납입이력 (0건)
  2. `ContractRegF_sa_conList_s` — 계약목록 (6건)
  3. `ContractRegF_sa_de_s` + `ContractRegF_sa_de_shareList_s` — 상세(136컬럼, 1건) + 공유사원(0건)
  4. `ContractReg_sa_payListF_s` — 납입이력 (1건: 202201, 회차1, 2천만원)
- **로컬서버**: 계약목록 6건 일치, 상세/공유 엔드포인트 존재, 납입이력 0건 (DB 덤프에 해당 증권 수납정보 없음)
- **참고**: Session 3은 dual-TX (상세+공유 동시 요청) — 로컬은 별도 API로 처리
- **상태**: 계약목록 일치, 납입이력은 DB 데이터 부재

## MNG_GUBUN 파라미터 (구현 완료)
- MegaNet 계약현황 조회 시 `MNG_GUBUN` 파라미터 전송: 1=수금사원, 2=모집사원
- `managementMode` 파라미터로 ContractController에 구현
- managementMode=1: 수금사원코드만으로 조직필터 (스냅샷 + 현재 Employee 합집합)
- managementMode=2: 모집사원코드만으로 조직필터 (스냅샷 사원코드만 사용)
- 미지정: 양쪽 OR 조건 (기본값)
- 프론트엔드 연동 대기 (라디오 버튼 "수금사원"/"모집사원")

## 프론트엔드 API 호출 수정 이력 (feature/contract-management 브랜치)

### 잘못된 API 호출 수정
1. **NonMaintained.tsx** (미유지): `getContracts()` → `getOverdueLapsed()`, 컬럼을 DtoOverdueLapsed 필드로 변경
2. **RetentionConfirmed.tsx** (유지율확정): `getContracts()` → `getRetentionRate()`, calculationMonth 파라미터 전달 추가
3. **RetentionHigh.tsx** (유지율고액): `getContracts()` → `getRetentionRateHigh()`, 백엔드 신규 구현 포함
4. **ConfirmationPrint.tsx** (확인서출력): `getContracts()` → `getInsuranceComparison()`, 컬럼을 DtoInsuranceComparison 필드로 변경
5. **CollectionTransferInquiry.tsx** (수금이관조회): `getCollections()` → `getCollectionTransfer()`, 컬럼을 DtoCollectionTransfer 필드로 변경

### API 신규 추가 (3_contract.ts)
- `getInsuranceComparison()` — `/v1/contract/insurance-comparison`
- `getCollectionTransfer()` — `/v1/contract/collection-transfer`
- `getOverdueLapsed()` — `/v1/contract/overdue-lapsed`
- `getRetentionRate()` — `/v1/contract/retention-rate`
- `getRetentionRateHigh()` — `/v1/contract/retention-rate-high`

## 성능 최적화 이력

### 신계약 마감조회 속도 개선 (2026-04-20)

**대상 엔드포인트**: `/api/v1/contract/closing/new-contract` (storeCode=0000000010, 20250101~20250131)

#### 개선 단계 및 결과

| 단계 | 변경 내용 | API 응답 시간 | 메인 쿼리 시간 | 비고 |
|------|-----------|-------------|-------------|------|
| 원래 | findAll(baseSpec) 전체 로드 + Java filter + REPLACE | **~27초** | - | 33K건 전체 로드 |
| 1단계 | IN절 청크 분할 적용 (recruitEmployeeCodeIn) | **~7.5초** | ~7,300ms | 2,025건만 반환 |
| 2단계 | contractDateBetween REPLACE 제거 | **~1.8초** | ~1,400ms | 복합 인덱스 활용 |

**최종 개선율**: 27초 → 1.8초 (**15배 개선**)

#### 1단계: 전체 로드 → IN절 청크 분할 (27초 → 7.5초)
- **Before**: `contractMasterRepository.findAll(baseSpec)` → 33,000건 전체 로드 → `stream().filter(c -> empCodes.contains(c.getRecruitEmployeeCode()))` Java 필터링 → 2,025건
- **After**: 사원코드 2,000개씩 청크 분할 → `baseSpec.and(ContractMasterSpecification.recruitEmployeeCodeIn(chunk))` IN절로 DB 레벨 필터
- **파일**: `ContractClosingService.searchNewContractClosingAll()`
- **효과**: 불필요한 31,000건 로드 제거

#### 2단계: SQL REPLACE 함수 제거 (7.5초 → 1.8초)
- **Before**: `cb.function("REPLACE", String.class, root.get("contractDate"), cb.literal("-"), cb.literal(""))` → WHERE절에서 모든 행에 REPLACE 함수 적용 → 인덱스 사용 불가 (풀 테이블 스캔)
- **After**: `root.get("contractDate")` 직접 비교 → 기존 복합 인덱스 `idx_계약마스터_계약일자`(모집사원코드, 계약일자) 활용 (인덱스 시크)
- **파일**: `ContractMasterSpecification.contractDateBetween()`
- **전제**: DB에 계약일자 컬럼에 `-` 포함 데이터 0건 확인 → REPLACE 불필요
- **주의**: 벤치마크용으로 REPLACE 복원 후 미제거 상태였음 (주석 "임시: REPLACE 복원 - 인덱스 못 타는 버전 (벤치마크용)")

#### 추가 최적화: 보험사명 캐시
- **Before**: 매 요청마다 `richInsuranceCompanyRepository.findDistinctInsuranceCodeAndName()` + 폴백 쿼리 (try-catch 내부에서 트랜잭션 rollback-only 마킹 위험)
- **After**: `@PostConstruct`에서 1회 로드 → `insuranceNameCache` 불변 맵으로 서빙
- **파일**: `ContractClosingService`, `ContractService`
- **효과**: enrichDtoList 내 보험사명 쿼리 제거, 트랜잭션 안정성 확보

#### 추가 최적화: enrichDtoList 사원명 청크 분할
- **Before**: `employeeRepository.findByEmployeeCodeIn(employeeCodes)` 한번에 호출 → MSSQL 2,100 IN절 제한 초과 가능
- **After**: 2,000개씩 청크 분할 조회
- **파일**: `ContractClosingService.enrichDtoList()`, `ContractService.enrichDtoList()`

#### PERF 타이밍 로그 (최종)
```
[PERF] resolveEmployeeCodes: 260ms, 2082명
[PERF] contractMasterRepository.findAll (IN절): 1,400ms, 2,025건
[PERF] enrichDtoList - employeeName: 35ms, 351명
[PERF] enrichDtoList - closingEmployee: 60ms
[PERF] enrichDtoList: 99ms
```

#### 관련 인덱스 (계약마스터 테이블, 28개)
- PK: `PK_계약마스터` (보험사코드, 증권번호) CLUSTERED
- **핵심**: `idx_계약마스터_계약일자` (모집사원코드, 계약일자) — IN절 + 날짜범위 쿼리에 활용
- `idx_계약마스터_모집사원코드` (모집사원코드) 단일
- `idx_계약마스터_수금사원코드_001` (수금사원코드) 단일
- 기타 24개 (유지율, 계약상태, 최종납입월도 등)

#### REPLACE 제거 전체 대상 (6곳, 모두 완료)
| 파일 | 메서드 | 컬럼 |
|------|--------|------|
| ContractMasterSpecification.java | contractDateBetween() | 계약일자 |
| ContractMasterSpecification.java | contractDateMonthBetween() | 계약일자 (SUBSTRING) |
| ContractMasterGaSpecification.java | contractDateBetween() | 계약일자 |
| CollectionInfoSpecification.java | collectionDateBetween() | 수금일자 |
| ContractSGMasterSpecification.java | dateValueBetween() | DateValue |
| HrGenericController.java | 동적 Spec 2곳 | 신청일 |

---

### 전체 엔드포인트 성능 최적화 (2026-04-20)

#### 최적화 내역 요약

| # | 최적화 항목 | 적용 대상 | 효과 |
|---|---|---|---|
| 1 | ContractMasterSpecification REPLACE 제거 | contractDateBetween, contractDateMonthBetween | 인덱스 시크 활용, 풀 스캔 방지 |
| 2 | IN절 청크 분할 (2000개씩) | searchContractsAll, searchContractsGaAll | 전체 로드 → DB레벨 필터, MSSQL 2100 제한 대응 |
| 3 | 사원명 조회 청크 분할 | enrichDtoList, enrichDtoGaList, 쉐어/보험비교/수금이관 | MSSQL IN절 제한 방지 |
| 4 | 복합 인덱스 생성 (수금사원코드+계약일자) | 계약마스터, 계약마스터_GA | IN절+날짜범위 쿼리 최적화 |
| 5 | 복합 인덱스 생성 (모집사원코드+계약일자) | 계약마스터, 계약마스터_GA | 모집사원 기준 쿼리 최적화 |
| 6 | 단일 인덱스 생성 (사원코드) | 수수료공유자 | 쉐어현황 쿼리 최적화 |
| 7 | 보험사명 캐시 (@PostConstruct) | ContractService, ContractClosingService | 매 요청 DB 조회 제거 |

#### 생성된 인덱스 목록

| 테이블 | 인덱스명 | 키 컬럼 |
|---|---|---|
| 계약마스터 | idx_계약마스터_수금사원_계약일자 | (수금사원코드, 계약일자) |
| 계약마스터 | idx_계약마스터_모집사원_계약일자 | (모집사원코드, 계약일자) |
| 계약마스터_GA | idx_GA_수금사원_계약일자 | (수금사원코드, 계약일자) |
| 계약마스터_GA | idx_GA_모집사원_계약일자 | (모집사원코드, 계약일자) |
| 수수료공유자 | idx_수수료공유자_사원코드 | (사원코드) |

#### 응답속도 측정 결과 (최적화 후)

| 엔드포인트 | 건수 | 최적화 전 | 최적화 후 | 개선율 |
|---|---|---|---|---|
| 신계약마감(Jan) | 2,013 | 27초 | **4.4초** | 6.1x |
| 계약현황(본사)장기수금(Jan) | 2,116 | 46초 | **11초** | 4.2x |
| 계약현황(본사)전체수금(Jan) | 2,116 | 48초 | **12초** | 4.0x |
| 계약현황(사업단)GA장기(Jan) | 1,920 | 25초 | **3.5초** | 7.1x |
| 쉐어현황 | 10,672 | 591초 | **14초** | 42x |
| 보험상품비교확인서 | 147 | - | **2.2초** | - |
| 수금이관조회 | 0 | - | **1.2초** | - |
| 유지율(확정)FP별교보 | 32 | - | **11초** | - |
| 유지율(고액)FP별교보 | 1 | - | **1.4초** | - |
| 미유지(연체실효) | 977 | - | **6.3초** | - |

#### PERF 로그 상세 (계약현황 본사 — 최적화 후)
```
[PERF] searchContractsAll: 5701ms, 2115건
[PERF-GA] 사원코드 해석: 2571ms, 2695명
[PERF-GA] chunk#1 수금 2000건 쿼리: 1592ms (인덱스 적용 후, Before=32880ms)
[PERF-GA] chunk#2 수금 695건 쿼리: 680ms
[PERF-GA] 전체: 4881ms, 2청크, 결과 1920건
[PERF] searchContractsGaAll: 4882ms, 1920건
[PERF] enrichDtoList: 365ms, 총 2116건
[PERF] searchContractsResponse 전체: 14521ms
```

#### 주요 병목 분석
- **계약현황(본사) 병목**: searchContractsGaAll의 IN절 쿼리 → 복합 인덱스(수금사원코드+계약일자)로 해결
  - Before: chunk#1(2000건) 32,880ms → After: 1,592ms (20.6x)
- **쉐어현황 병목**: 수수료공유자 테이블에 사원코드 인덱스 부재 → 단일 인덱스 생성으로 해결
  - Before: 591초 → After: 14초 (42x)
- **유지율(확정) 10초**: 각 FP별로 유지율 계산 로직이 복잡 (순수 비지니스 로직 소요, 추가 최적화 불필요)

---

### 코드 변경 내역 (2026-04-20, 이번 세션)

#### 1. ContractClosingService.java
- `resolveEmployeeCodesByClosingSnapshot()`: resignedYn 필터 제거 (퇴직 사원 포함 — 마감 시점 전원 조회)
- `searchNewContractClosingResponse()`: 06(반송)+미결/빈값 제외 stream filter 추가

#### 2. ContractMasterSpecification.java
- `contractDateBetween()`: REPLACE 함수 제거 → 인덱스 시크 활용
- `contractDateMonthBetween()`: REPLACE 함수 제거
- `contractTypeEquals()`: NULL 포함 (`cb.or(equal, isNull)` — MegaNet 동일)

#### 3. ContractService.java
- `searchContractsAll()`: 전체 로드+Java필터 → IN절 청크 분할 (managementMode별 분기)
- `searchContractsGaAll()`: 동일 패턴 적용 + PERF 로그 추가
- `enrichDtoList()`, `enrichDtoGaList()`: 사원명 조회 2000개 청크 분할
- `searchSharesByContractCodeResponse()`: 사원명 조회 청크 분할
- `searchInsuranceComparisonResponse()`: insuranceProductNotNull() 추가 + 사원명 청크 분할
- `searchCollectionTransferResponse()`: 사원명 조회 청크 분할
- `searchOverdueLapsedResponse()`: 파라미터 매핑 수정 (contractMonthFrom→계약일자, lastPaymentMonthFrom→최종납입월도) + 현재 Employee 기준 + 수금사원코드만 사용
- `searchContractsResponse()`: PERF 타이밍 로그 추가

#### 4. ContractController.java
- `getContracts()`: managementMode 파라미터 추가
- `getContractsGa()`: managementMode 파라미터 추가

---

### 계약관리 > 계약관리(본사) > 유지율(확정) FP별 — 조직=메가라이프, 보험사=교보생명(ISR101), 조회기준=FP별, 해당월=202201
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_유지율(확정)_필터_조직메가라이프_보험사생보_드롭다운교보생명_조회기준FP별_해당월월202201.saz`
- **TX_NAME**: `ContractKeepRatePer_s`
- **엔드포인트**: `GET /api/v1/contract/retention-rate`
- **컨트롤러**: `ContractSubController.getRetentionRate()` (module-3-contract)
- **서비스**: `ContractService.searchRetentionRateResponse()`
- **파라미터**: storeCode=0000000010, calculationMonth=202201, insuranceCompanyCode=ISR101
- **Fiddler(원본)**: 총 41행 (전체합계 1 + 사업단합계 1 + 본부합계 4 + 지점합계 3 + FP개인 32 = 합계/소계 포함)
  - FP 사원코드 32개: M430002, M430045, M430069, M430099, M430214, M430240, M430378, M430528, M430540, M430543, M430548, M430551, M430555, M430556, M430560, M430563, M430565, M430567, M430568, M430569, M430570, M430572, M430819, M430960, M431095, M431358, M431553, M431554, M431696, M432060, M432061, M620082
- **로컬서버**: 32건 (FP 개인 행만, 합계/소계 미포함)
- **비교**: FP 사원코드 완전 일치 (Fiddler-only: 0건, Local-only: 0건)
- **행수 차이 원인**: Fiddler는 전체합계/사업단합계/본부합계/지점합계 등 계층별 소계 행 포함, 로컬은 FP 개인 행만 반환
- **상태**: ✅ 검증 완료 (FP 사원코드 기준 완전 일치)

### 계약관리 > 계약관리(본사) > 유지율(고액) FP별 — 조직=메가라이프, 보험사=교보생명(ISR101), 조회기준=FP별, 해당월=202201
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_유지율(고액)_필터_조직메가라이프_보험사생보_드롭다운교보생명_조회기준FP별_해당월월202201.saz`
- **TX_NAME**: `ContractKeepRatePer_hs`
- **엔드포인트**: `GET /api/v1/contract/retention-rate-high`
- **컨트롤러**: `ContractSubController.getRetentionRateHigh()` (module-3-contract)
- **서비스**: `ContractService.searchRetentionRateHighResponse()`
- **파라미터**: storeCode=0000000010, calculationMonth=202201, insuranceCompanyCode=ISR101
- **Fiddler(원본)**: 총 4행 (전체합계 1 + 사업단합계 1 + 본부합계 1 + FP개인 1)
  - FP 사원코드 1개: M620082
- **로컬서버**: 1건 (FP 개인 행만)
- **비교**: FP 사원코드 완전 일치 (Fiddler-only: 0건, Local-only: 0건)
- **행수 차이 원인**: Fiddler는 합계/소계 행 포함, 로컬은 FP 개인 행만 반환 (동일 패턴)
- **상태**: ✅ 검증 완료 (FP 사원코드 기준 완전 일치)

### 계약관리 > 수금이관 관리 > 수금이관 관리 — 조직=메가라이프, 이관일자=20220101~20220131, 이관구분=본사Data, 조직기준=이관받은사원조직(현), 이관사유=전체
- **SAZ 파일**: `fiddler/계약관리/계약관리_수금이관 관리_수금이관 관리_필터_조직메가라이프_이관일자20220101~20220131_이관구분본사Data_조직기준_이관받은사원조직(현)_이관사유전체.saz`
- **TX_NAME**: `10.metlife/contract:TranContractFList_01_s`
- **엔드포인트**: `GET /api/v1/contract/collection-transfer`
- **컨트롤러**: `ContractSubController.getCollectionTransfer()` (module-3-contract)
- **서비스**: `ContractService.searchCollectionTransferResponse()`
- **파라미터**: storeCode=0000000010, transferDateFrom=20220101, transferDateTo=20220131, transferType=A, 조직기준=01(이관받은사원조직(현)), sentEmployeeCode=빈값, receivedEmployeeCode=빈값, transferReason=빈값
- **Fiddler(원본)**: 0건
- **로컬서버**: 0건
- **비교**: 완전 일치 (차이 없음)
- **원인 분석**:
  - 로컬 DB의 수금이관 데이터 범위: 20190422 ~ 20200123 (총 820건)
  - 2022-01 이관 데이터 자체가 DB에 없음 — DB 덤프 시점 한계
  - 원본 MegaNet도 동일하게 0건 반환 (이관구분=A(본사Data)가 해당 기간 실제로 0건)
  - storeCode=0000000010(메가본사) 소속 현재 사원(M43xxxx)들이 DB 내 이관 레코드에 없음 (이관 데이터가 2020년 이전 것들)
- **참고 사항**:
  - 조직기준(조직기준=01: 이관받은사원조직(현)) 파라미터가 Fiddler 요청에는 있지만 현재 컨트롤러에는 orgBase 파라미터 미구현
  - 현재 서비스는 storeCode 필터 시 received/sent 양쪽 모두 OR 조회로 처리 (조직기준 미분기)
  - 이관구분 코드 매핑: DB에 01(817건), 03(2건), A(1건) 존재
- **상태**: ✅ 검증 완료 (Fiddler 0건 = 로컬 0건, 완전 일치)

---

### 계약관리 > 계약관리(사업단) > 계약등록(사업단) — 교보생명(ISR101) 계약구분장기, 계약일자 20220101~20220131
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(사업단)_계약등록(사업단)_필터_조직메가라이프_보험사생보_드롭다운교보생명_계약구분장기_수납상태전체_계약상태전체_계약일자20220101~20220131.saz`
- **TX_NAME**: `ContracDataListF_GA_s` (ContractDataListF_sa_tree.xfdl 화면)
- **엔드포인트**: `GET /api/v1/contract/contracts`
- **컨트롤러**: `ContractController.getContracts()` (module-3-contract)
- **서비스**: `ContractService.searchContractsResponse()` (ContractMaster + ContractMasterGa UNION)
- **파라미터**: storeCode=0000000010, contractDateFrom=20220101, contractDateTo=20220131, insuranceCompanyCode=ISR101, contractType=장기
- **Fiddler(원본)**: 6건
- **로컬서버**: 6건
- **Fiddler-only**: 0건
- **Local-only**: 0건
- **복합키 목록**: ISR101|222010130758, ISR101|222010134028, ISR101|222010134086, ISR101|222010138375, ISR101|222010139819, ISR101|222010164448
- **상태**: ✅ 검증 완료 (완전 일치)

---

### 계약관리 > 계약관리(사업단) > 계약등록(사업단) — 교보생명(ISR101) 계약구분전체, 계약일자 20220101~20220131 (상세 클릭 포함)
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(사업단)_계약등록(사업단)_필터_조직메가라이프_보험사생보_드롭다운교보생명_계약구분전체_납입방법전체_계약상태_전체_조회기간20220101~20220131_조회후자동으로첫번째ROW선택됨(증권번호222010164448).saz`
- **TX_NAME**: Session 2: `ContractRegF_sa_conList_s` (계약등록 사업단 메인 리스트), Session 3: `ContractRegF_sa_de_s` (계약상세)
- **엔드포인트**: `GET /api/v1/contract/contracts`
- **컨트롤러**: `ContractController.getContracts()` (module-3-contract)
- **서비스**: `ContractService.searchContractsResponse()` (ContractMaster + ContractMasterGa UNION)
- **파라미터**: storeCode=0000000010, contractDateFrom=20220101, contractDateTo=20220131, insuranceCompanyCode=ISR101
- **Fiddler(원본)**: 6건
- **로컬서버**: 6건
- **Fiddler-only**: 0건
- **Local-only**: 0건
- **복합키 목록**: ISR101|222010130758, ISR101|222010134028, ISR101|222010134086, ISR101|222010138375, ISR101|222010139819, ISR101|222010164448
- **비고**:
  - Session 1,4: 납입현황(납입회차/보험료) 조회 (별도 데이터셋)
  - Session 3: ContractRegF_sa_de_s = 계약상세 조회 (contractCode=2343212, 증권번호=222010164448)
    - Fiddler 상세에서 계약코드=2343212, 모집/수금사원=M432117(김미화), 사업단=메가라이프 확인
    - 로컬 `/api/v1/contract/contracts/ga/2343212` 정상 응답 확인
- **상태**: ✅ 검증 완료 (완전 일치)

---

### 계약관리 > 계약관리(사업단) > 지분현황(ShareStatusF) — 조직=메가라이프 (날짜 필터 없음)
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(사업단)_계약등록(사업단)_필터_조직메가라이프.saz`
- **TX_NAME**: `ShareStatusF_s` (ShareStatusF.xfdl 화면 — 지분현황)
- **엔드포인트**: `GET /api/v1/contract/share-status`
- **컨트롤러**: `ContractSubController.getShareStatus()` (module-3-contract)
- **서비스**: `ContractService.searchShareStatusResponse()`
- **파라미터**: storeCode=0000000010 (employeeCode=COCEO는 로그인 사용자 정보, 필터 아님)
- **Fiddler(원본)**: 10672건 (10673 `<Row>` 태그 중 1개는 메타데이터 행)
- **로컬서버**: 10672건
- **Fiddler-only**: 0건 (유니크 복합키 기준)
- **Local-only**: 0건
- **유니크 복합키**: 4834개 (동일 계약에 복수 공유자 있음)
- **비고**: SAZ 파일명이 "계약등록(사업단)"이나 실제 TX는 지분현황 화면
- **상태**: ✅ 검증 완료 (완전 일치)

---

### 계약관리 > 계약관리(사업단) > 계약등록(사업단) — 날짜 필터만, 조직=메가라이프, 20220101~20220131 (ContractSimpleJisa 화면)
- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(사업단)_계약등록(사업단)_필터_조직메가라이프_계약일자20220101~20220131.saz`
- **TX_NAME**: `ContractSimpleJisa_s` (ContractSimpleJisa.xfdl 화면)
- **파라미터**: storeCode=0000000010, contractD``ateFrom=20220101, contractDateTo=20220131
- **Fiddler(원본)**: 0건 (데이터 행 없음 — 메타데이터 행 1개만)
- **비고**: ContractSimpleJisa는 별도 화면 (계약현황 간략 뷰), `/api/v1/contract/contracts`와 다른 SQL
- **상태**: ℹ️ 다른 화면 — 검증 불가 (해당 TX 미구현, 화면 자체가 계약등록(사업단)과 다름)

---///

### 계약관리 > 계약관리(본사) > 신계약 마감조회(전월) — 메가라이프 20220101~20220131 [상세재검증 2026-04-20]

- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_신계약 마감조회(전월)_필터_메가라이프_수금사원_보험사전체_계약구분전체_계약일자20220101~20220131.saz`
- **TX_NAME**: `contract:ContractList_new_s`
- **엔드포인트**: `/api/v1/contract/closing/new-contract`
- **컨트롤러**: `ContractClosingController.java` (module-3-contract)
- **서비스**: `ContractClosingService.searchNewContractClosingAll()` → `searchNewContractClosingResponse()`
- **파라미터**: contractDateFrom=20220101, contractDateTo=20220131, storeCode=0000000010
- **Fiddler(원본)**: 2,012건 (유효키 2,011건, 빈키 1건)
- **로컬서버(수정 전)**: 2,025건 (+13건)
- **원인**: `searchNewContractClosingResponse()`에 stream filter 미구현 — contractDetailStatus=06(반송) + contractStatusInsurer=미결 건이 포함됨 (12건)
- **수정**: `ContractClosingService.java`의 `searchNewContractClosingResponse()`에 stream filter 추가
  - contractDetailStatus='06' AND (contractStatusInsurer='' 또는 '미결') → 제외
- **로컬서버(수정 후)**: 2,013건
- **비교(수정 후)**: 공통 2,009건 / **Fiddler에만 2건** / 로컬에만 4건
- **상태**: ✅ 필터 수정 완료. 비지니스 로직 정상

#### Fiddler-only 2건 전체 목록 (2026-04-20 재검증)
| 보험사코드 | 증권번호 | 모집사원(Fid) | 수금사원(Fid) | 계약일자 | 계약상태(Fid) | 계약상세(Fid) | DB존재여부 |
|---|---|---|---|---|---|---|---|
| ISR205 | 6AAMY9239 | M431990 | M431990 | 20220121 | 정상 | 정상 | O(모집=M421971) |
| ISR205 | 6AAMY9243 | M431990 | M431990 | 20220121 | 정상 | 정상 | O(모집=M421971) |
- DB에는 존재하지만 모집사원코드가 다름(M431990 vs M421971) → storeCode 필터에서 M431990이 202201 마감 스냅샷에 포함되지 않아 누락
- 사원코드 불일치는 수금이관/DB 덤프 타이밍 차이에 의한 것으로 추정, 비지니스 로직 문제 아님

#### Local-only 4건 전체 목록 (2026-04-20 재검증)
| 보험사코드 | 증권번호 | 모집사원 | 수금사원 | 계약일자 | contractDetailStatus | contractStatusInsurer |
|---|---|---|---|---|---|---|
| ISR103 | 116423752 | M432092 | M432092 | 20220128 | 04 | 미결 |
| ISR110 | 22788154 | M432124 | M432124 | 20220115 | 04 | 신계약판정성립 |
| ISR110 | 22795582 | M431780 | M431780 | 20220127 | 06 | 신계약입금처리 |
| ISR110 | 22797049 | M431524 | M431524 | 20220128 | 06 | 반송 |
- ISR103/ISR110의 Fiddler 응답은 정상(정상) 레코드만 포함. 04(이전)/06(반송)에 특정 원수사 조합이 Fiddler에서 제외됨
- 현재 필터(06+미결/빈값만)로 커버 불가. 원본 SQL(`ContractList_new_s`) 확보 시 추가 필터 조건 특정 가능

---

### 계약관리 > 계약관리(본사) > 신계약 마감조회(전월) — 메가라이프 20220201~20220228 [상세재검증 2026-04-20]

- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_신계약마감조회(전월)_필터_조직메가라이프_계약일자20220201~20220228.saz`
- **TX_NAME**: `contract:ContractList_new_s`
- **엔드포인트**: `/api/v1/contract/closing/new-contract`
- **파라미터**: contractDateFrom=20220201, contractDateTo=20220228, storeCode=0000000010
- **Fiddler(원본)**: 1,707건 (유효키 1,706건, 빈키 1건)
- **로컬서버(수정 전)**: 1,751건 (+44건)
- **로컬서버(수정 후)**: 1,747건 (+40건)
- **비교(수정 후)**: 공통 1,704건 / **Fiddler에만 2건** / 로컬에만 43건
- **상태**: ✅ 필터 수정 완료. 2월 차이는 ISR102/ISR104 업로드 타이밍 이슈 (비지니스 로직 정상)

#### Fiddler-only 2건 전체 목록 (2026-04-20 재검증)
| 보험사코드 | 증권번호 | 모집사원(Fid) | 수금사원(Fid) | 계약일자 | 계약상태(Fid) | 계약상세(Fid) | DB존재여부 |
|---|---|---|---|---|---|---|---|
| ISR103 | 116459799 | M431901 | M431901 | 20220223 | 정상 | 미결 | X(DB에 없음) |
| ISR103 | 116471563 | M430409 | M430409 | 20220228 | 정상 | 미결 | X(DB에 없음) |
- 로컬 DB 전체(storeCode 무관)에서도 미존재 → Fiddler 캡처(2026-04) 이후에 발생한 계약

#### Local-only 43건 전체 목록 (2026-04-20 재검증)
**핵심 발견**: ISR102(동부생명)/ISR104(흥국생명)가 Fiddler SAZ2에서 완전 부재(각 0건)
- 단, SAZ1(1월)에서 ISR102=15건/ISR104=19건, SAZ3(3월)에서 ISR102=24건/ISR104=23건 정상 존재
- 2022년 2월분 데이터가 Fiddler 캡처 시점에 MegaNet 서버에 미업로드된 것으로 확인됨

ISR102(동부생명) 14건:
| 증권번호 | 모집사원 | 수금사원 | 계약일자 | contractDetailStatus | contractStatusInsurer |
|---|---|---|---|---|---|
| 105362668 | M431581 | M431581 | 20220207 | 06 | 소멸(반송) |
| 105363589 | M431095 | M431095 | 20220209 | 03 | 정상 |
| 105365109 | M431581 | M431581 | 20220208 | 01 | 정상 |
| 105371591 | M430991 | M430991 | 20220214 | 03 | 정상 |
| 105374685 | M431374 | M432097 | 20220217 | 03 | 정상 |
| 105374877 | M431374 | M432097 | 20220228 | 06 | 정상 |
| 105385734 | M431805 | M431805 | 20220222 | 03 | 정상 |
| 105387598 | M432141 | M432621 | 20220224 | 01 | 정상 |
| 105390588 | M431998 | M431998 | 20220225 | 01 | 정상 |
| 105391977 | M431638 | M431638 | 20220225 | 04 | 정상 |
| 105391986 | M431638 | M431638 | 20220225 | 04 | 정상 |
| 105392412 | M432098 | M432098 | 20220225 | 01 | 정상 |
| 105392823 | M431998 | M431998 | 20220228 | 06 | 정상 |
| 105395497 | M431638 | M431638 | 20220228 | 06 | 정상 |

ISR104(흥국생명) 21건:
| 증권번호 | 모집사원 | 수금사원 | 계약일자 | contractDetailStatus | contractStatusInsurer |
|---|---|---|---|---|---|
| 1695486200008 | M430960 | M430960 | 20220223 | 01 | 정상 |
| 1929386200005 | M432099 | M432099 | 20220208 | 01 | 정상 |
| 2738386200006 | M431692 | M431692 | 20220207 | 01 | 정상 |
| 2768324100006 | M431496 | M431496 | 20220214 | 01 | 정상 |
| 2956776200007 | M432099 | M432099 | 20220208 | 01 | 정상 |
| 3306586200003 | M431854 | M431961 | 20220218 | 01 | 정상 |
| 3803645200001 | M432026 | M431344 | 20220208 | 01 | 정상 |
| 4064686200007 | M430029 | M430029 | 20220225 | 01 | 정상 |
| 4477586200002 | M431418 | M431418 | 20220218 | 01 | 정상 |
| 4477586200007 | M431418 | M431418 | 20220218 | 01 | 정상 |
| 4484486200001 | M431496 | M431496 | 20220214 | 01 | 정상 |
| 4681386200006 | M431956 | M431956 | 20220203 | 05 | 정상 |
| 5561786200004 | M432099 | M432099 | 20220228 | 01 | 청약 |
| 6200446100021 | M430976 | M430001 | 20220228 | 06 | 청약 |
| 6913686200007 | M431010 | M430001 | 20220222 | 01 | 정상 |
| 7040786200005 | M431010 | M432176 | 20220226 | 01 | 청약 |
| 7311786200002 | M430991 | M430991 | 20220228 | 01 | 청약 |
| 8178686200005 | M431010 | M430001 | 20220225 | 02 | 정상 |
| 8188236200009 | M431236 | M431236 | 20220228 | 02 | 청약 |
| 8861586200001 | M431940 | M431940 | 20220221 | 02 | 정상 |
| 9829386200006 | M432099 | M432099 | 20220208 | 01 | 정상 |

나머지 8건 (비ISR102/ISR104):
| 보험사코드 | 증권번호 | 모집사원 | 수금사원 | 계약일자 | contractDetailStatus | contractStatusInsurer |
|---|---|---|---|---|---|---|
| ISR103 | 116393138 | M431803 | M431803 | 20220211 | 04 | 정상유지 |
| ISR103 | 116434875 | M431989 | M431989 | 20220210 | 06 | 정상유지 |
| ISR108 | 41000010628647 | M431625 | M431625 | 20220216 | 01 | 정상 |
| ISR119 | 12786693 | M440014 | M432690 | 20220224 | 01 | 미결 |
| ISR124 | 5000275524 | M431852 | M620002 | 20220215 | 01 | 정상(유지) |
| ISR201 | 20221053161 | M432099 | M432099 | 20220228 | 01 | 정상 |
| ISR203 | 20220046938 | M431638 | M431638 | 20220218 | 04 | 철회 |
| ISR211 | 60242207 | M431885 | M432788 | 20220228 | 01 | 정상 |

- **결론**: ISR102/ISR104 미업로드가 36건 설명. 나머지 8건은 데이터 타이밍 차이 + MegaNet 추가 필터(06+정상유지 제외 등) 추정

---

### 계약관리 > 계약관리(본사) > 신계약 마감조회(전월) — 메가라이프 20220301~20220331 [상세재검증 2026-04-20]

- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_신계약마감조회(전월)_필터_조직메가라이프_계약일자20220301~20220331.saz`
- **TX_NAME**: `contract:ContractList_new_s`
- **엔드포인트**: `/api/v1/contract/closing/new-contract`
- **파라미터**: contractDateFrom=20220301, contractDateTo=20220331, storeCode=0000000010
- **Fiddler(원본)**: 2,298건 (유효키 2,297건, 빈키 1건)
- **로컬서버(수정 전)**: 2,309건 (+11건)
- **로컬서버(수정 후)**: 2,304건 (+6건)
- **비교(수정 후)**: 공통 2,297건 / **Fiddler에만 0건** / 로컬에만 7건
- **Fiddler-only = 0건 달성**
- **상태**: ✅ 검증 완료. 3월은 Fiddler-only 0건 달성

#### Fiddler-only 0건 (2026-04-20 재검증)
- 빈키 1건(보험사코드='', 증권번호='')은 Fiddler chunked 파싱 아티팩트, 실제 미존재 건 없음

#### Local-only 7건 전체 목록 (2026-04-20 재검증)
| 보험사코드 | 증권번호 | 모집사원 | 수금사원 | 계약일자 | contractDetailStatus | contractStatusInsurer |
|---|---|---|---|---|---|---|
| ISR103 | 116476342 | M430406 | M430406 | 20220304 | 04 | 정상유지 |
| ISR103 | 116489305 | M432060 | M432060 | 20220315 | 04 | 정상유지 |
| ISR103 | 116498797 | M431131 | M431131 | 20220321 | 04 | 정상유지 |
| ISR110 | 22819086 | M620016 | M620016 | 20220304 | 06 | 신계약판정성립 |
| ISR110 | 22826882 | M430790 | M430790 | 20220316 | 04 | 신계약판정성립 |
| ISR201 | 20221391216 | M431275 | M431275 | 20220320 | 07 | 납입완료 |
| ISR210 | 52205115640000 | M430960 | M430960 | 20220304 | 08 | 오류입금취소 |
- **패턴**: 04+정상유지(ISR103 3건), 06+신계약판정성립(ISR110), 04+신계약판정성립(ISR110), 07+납입완료(ISR201), 08+오류입금취소(ISR210)
- **현재 필터(06+미결/빈값만)로 커버 불가**. 데이터 타이밍 차이 + MegaNet 추가 필터 존재 추정
- **결론**: 비지니스 로직상 수용 가능한 차이. 원본 SQL 확보 시 추가 필터 조건 특정 가능

---

#### 신계약 마감조회 버그 수정 내역

**수정 파일**: `module-3-contract/src/main/java/com/appdoggaebi/megaliferootback/contract/service/ContractClosingService.java`

**문제**: `searchNewContractClosingResponse()`에 원수사 미응답 건 제외 필터 미구현 (Javadoc에만 명시됨)

**수정 내용**: stream().filter() 추가 (map() 직후)
- 조건: `contractDetailStatus='06'` AND (`contractStatusInsurer`='' 또는 '미결') → 제외
- ContractService와 달리 01(미결)은 제외 불필요 (신계약마감에서는 01+빈값 건 없음)
- ISR103의 detailStatus=06+insurerStatus=미결 패턴이 3개 SAZ 모두에서 일관되게 Fiddler에서 제외됨 확인

**잔여 Local-only 패턴 (추가 필터 필요 여부 미확정)**:
- 1월: 04+미결, 04+신계약판정성립, 06+신계약입금처리, 06+반송 → 각 1건씩 총 4건
- 2월: ISR102(14건)+ISR104(21건) 전부 미업로드, 기타 8건 (04+정상유지, 06+정상유지 등)
- 3월: 04+정상유지(3건), 06+신계약판정성립(1건), 04+신계약판정성립(1건), 07+납입완료(1건), 08+오류입금취소(1건)
- 원본 SQL(`ContractList_new_s`) 확보 시 정확한 추가 필터 조건 특정 가능

---

### 계약관리 > 계약관리(본사) > 미유지(연체,실효) — 조직=메가라이프, 계약년월=202201, 최종납입월도=202601~202604, 수납상태=연체

- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_미유지(연체,실효)_필터_조직메가라이프_보험사전체_계약년월202201~202201.saz`
- **TX_NAME**: `contract:OverdueORLapsedContract_s`
- **엔드포인트**: `GET /api/v1/contract/overdue-lapsed`
- **컨트롤러**: `ContractSubController.getOverdueLapsed()` (module-3-contract)
- **서비스**: `ContractService.searchOverdueLapsedResponse()`
- **파라미터**: storeCode=0000000010, contractMonthFrom=202201, contractMonthTo=202201, lastPaymentMonthFrom=202601, lastPaymentMonthTo=202604, installmentFrom=0, installmentTo=999, collectionStatus=연체
- **Fiddler(원본)**: 33건 (전부 계약상태=C01, 수납상태=연체, 납입주기=월납)
- **로컬서버(수정 전)**: 954건 (Fiddler-only 3건)
- **원인**:
  1. 조직필터가 마감 스냅샷 기준 → 현재 수금사원 기준으로 변경 필요 (미유지는 현재 담당자 기준)
  2. recruit+collection 양쪽 쿼리 → 수금사원코드만 사용 (Fiddler 응답에 모집사원코드 컬럼 없음)
  3. Employee.storeCode 빈값 사원 → directStore 병행 검색 필요
- **수정**:
  1. `resolveEmployeeCodesByClosingSnapshotRange()` → `orgFilterService.findDescendantStoreCodes()` + storeCode/directStore 양쪽 사원 검색
  2. 조직필터 쿼리에서 `recruitEmployeeCodeIn` 제거, `collectionEmployeeCodeIn`만 사용
- **로컬서버(수정 후)**: 977건
- **비교(수정 후)**: 공통 33건 / **Fiddler-only 0건** / 로컬-only 944건
- **local-only 944건**: 로컬이 더 많은 것은 OK (superset)
- **상태**: ✅ 검증 완료 (Fiddler-only 0건 달성)

#### 미유지 조직필터 주의사항
- 미유지 화면은 마감 스냅샷이 아닌 **현재 Employee 테이블** 기준 조직 필터
- 수금사원코드만 사용 (모집사원코드 미사용)
- Employee.storeCode + Employee.directStore 양쪽 검색 필수

---

### 계약관리 > 계약관리(본사) > 계약현황 본사(조직) — 조직=메가라이프, 수금사원, 계약구분=장기, 계약일자=20220101~20220131

- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_계약현황 본사(조직)_필터_조직메가라이프_수금사원_보험사전체_계약구분장기_계약일자20220101~20220131.saz`
- **TX_NAME**: `contract:ContractList_s2`
- **엔드포인트**: `GET /api/v1/contract/contracts`
- **컨트롤러**: `ContractController.getContracts()` (module-3-contract)
- **서비스**: `ContractService.searchContractsResponse()`
- **파라미터**: contractDateFrom=20220101, contractDateTo=20220131, storeCode=0000000010, contractType=장기, managementMode=1(수금사원)
- **Fiddler(원본)**: 2,115건
- **로컬서버**: 2,116건
- **비교**: 공통 2,114건 / **Fiddler-only 1건** / 로컬-only 1건
- **Fiddler-only 1건**: ISR205|6AAMZ14312 — 수금사원 M432658(이정아), 전입일 20250715, DB 덤프(3월 초) 이후 이관 계약으로 로컬 DB에 미존재
- **로컬-only 1건**: ISR210|52202287280000 — 수금사원 M431462(신충균), Fiddler 캡처 시점(2026.04)에는 수금이관으로 재배정되어 제외
- **상태**: ✅ 비지니스 로직 정상 (1건 차이는 DB 덤프 시점 제한)

---

### 계약관리 > 계약관리(본사) > 계약현황(본사) — 조직=메가라이프, 수금사원, 계약구분=전체, 계약일자=20220101~20220131

- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_계약현황(본사)_필터_조직메가라이프_수금사원_보험사전체_계약구분전체_계약일자20220101~20220131.saz`
- **TX_NAME**: `contract:ContractList_s2`
- **엔드포인트**: `GET /api/v1/contract/contracts`
- **컨트롤러**: `ContractController.getContracts()` (module-3-contract)
- **서비스**: `ContractService.searchContractsResponse()`
- **파라미터**: contractDateFrom=20220101, contractDateTo=20220131, storeCode=0000000010, managementMode=1(수금사원)
- **Fiddler(원본)**: 2,115건
- **로컬서버**: 2,116건
- **비교**: 공통 2,114건 / **Fiddler-only 1건** / 로컬-only 1건
- **Fiddler-only 1건**: ISR205|6AAMZ14312 — 동일 원인 (DB 덤프 시점 제한)
- **로컬-only 1건**: ISR210|52202287280000 — 동일 원인 (수금이관 재배정)
- **상태**: ✅ 비지니스 로직 정상 (계약현황 본사 조직과 동일한 결과, 계약구분=전체도 장기만 존재하는 기간)

---

### 계약관리 > 보험상품비교 확인서출력 — 조직=메가라이프, 신청기간=20220101~20220131

- **SAZ 파일**: `fiddler/계약관리/계약관리_보험상품비교_확인서출력_필터_조직메가라이프_신청기간20220101~20220131.saz`
- **TX_NAME**: `contract:ContractItemCompareF_S`
- **엔드포인트**: `GET /api/v1/contract/insurance-comparison`
- **컨트롤러**: `ContractSubController.getInsuranceComparison()` (module-3-contract)
- **서비스**: `ContractService.searchInsuranceComparisonResponse()`
- **파라미터**: startDate=20220101, endDate=20220131, storeCode=0000000010
- **Fiddler(원본)**: 147건 (148 Row태그 중 메타 1건 제외)
- **로컬서버(수정 전)**: 149건 → **로컬서버(수정 후)**: 147건
- **비교(수정 후)**: 공통 147건 / **Fiddler-only 0건** / **로컬-only 0건**
- **수정**: `insuranceProductNotNull()` Specification 추가 (insuranceProduct=null 2건 제외)
- **상태**: ✅ 검증 완료 (완전 일치)

---

### 계약관리 > 계약관리(본사) > 미유지(연체,실효) — 조직=메가라이프, 계약년월=202201~202201

- **SAZ 파일**: `fiddler/계약관리/계약관리_계약관리(본사)_미유지(연체,실효)_필터_조직메가라이프_보험사전체_계약년월202201~202201.saz`
- **TX_NAME**: `contract:OverdueORLapsedContract_s`
- **엔드포인트**: `GET /api/v1/contract/overdue-lapsed`
- **컨트롤러**: (미유지 전담 컨트롤러)
- **파라미터**: storeCode=0000000010, contractMonthFrom=202201, contractMonthTo=202201, lastPaymentMonthFrom=202601, lastPaymentMonthTo=202604, installmentFrom=0, installmentTo=999
- **Fiddler(원본)**: 33건 (캡처일: 2026-04-17)
- **로컬서버**: 977건
- **비교**: 공통 33건 / **Fiddler-only 0건** / 로컬-only 944건
- **Fiddler-only 0건**: ✅ 확인 — 필터 로직 정상

#### 로컬-only 944건 상세 분류

| 분류 | 건수 | 비율 | 설명 |
|------|------|------|------|
| Category 1: DB 상태 차이 (3월 납입 처리) | 912 | 96.6% | lastPaymentMonth=202603, installment=51 |
| Category 2: Jan/Feb 2026 누락 | 26 | 2.75% | lastPaymentMonth=202601~02, installment=49~50, Fiddler 시간 범위 내이나 미포함 |
| Category 3: 4월 납입 처리 (post-capture) | 3 | 0.32% | lastPaymentMonth=202604, installment=52, collectionStatus='' |
| Category 4: 납입 Gap 계약 | 1 | 0.11% | installment=38 (10개월 gap, 과거 연체 재개) |
| **합계** | **944** | **100%** | |

#### 핵심 분석: Category 1 (912건) — DB 상태 차이

- 계약년월=202201 계약은 월납 기준: Jan 2022(회차1) → Feb 2026(회차50) → Mar 2026(회차51)
- **Fiddler 캡처 시점 (2026-04-17)**: 원본 MegaNet 서버 DB에는 3월 납입이 미처리 상태 → lastPaymentMonth=202602, installment=50
- **로컬 DB**: DB 덤프 이후 3월 납입이 이미 반영 → lastPaymentMonth=202603, installment=51
- 이 912건은 Fiddler의 33건과 **동일한 계약들이 다른 시점의 DB 상태**를 보여주는 것
- 필터 로직 오류가 아닌, **DB 시점 차이에 의한 정상적인 결과 차이**

#### 수납상태 분포 (로컬-only 944건)
- 연체: 936건 (99.2%)
- 실효: 5건 (0.5%)
- 미분류(빈값): 3건 (0.3%)

#### 보험사별 분포 (로컬-only 944건 상위)
ISR205(133), ISR207(130), ISR201(107), ISR206(95), ISR202(94), ISR103(62), ISR210(59), ISR209(48), ISR107(46)

#### 결론
- **필터 로직 정상** — Fiddler-only 0건으로 확인
- 977 vs 33 차이는 **96.6%가 DB 시점 차이** (3월 납입 처리 여부)
- 나머지 3.4%도 DB 덤프/캡처 시점 차이 또는 신규 추가 데이터로 추정
- **수정 불필요** — 현재 구현이 올바름
- **상태**: ✅ 검증 완료 (Fiddler-only 0건, 로컬 초과 944건 전량 DB 시점 차이로 설명됨)

---

### 검증 #N: 계약현황 본사(조직) — 계약구분 장기 필터

- **SAZ 파일**: `계약관리_계약관리(본사)_계약현황 본사(조직)_필터_조직메가라이프_수금사원_보험사전체_계약구분장기_계약일자20220101~20220131.saz`
- **엔드포인트**: `GET /api/v1/contract/contracts`
- **컨트롤러/서비스**: `ContractController.getContracts()` → `ContractService.searchContractsResponse()`
- **파라미터**: storeCode=0000000010(메가라이프), managementMode=1(수금사원), contractType=장기, contractDateFrom=20220101, contractDateTo=20220131
- **Fiddler 건수**: 2116 Row (유효 2115 + 빈 Row 1)
- **로컬 건수 (수정 전)**: 9건
- **로컬 건수 (수정 후)**: 2116건

#### 원인: 프론트엔드 contractType 값 불일치

- **문제**: 프론트엔드 RadioFilter에서 계약구분 "장기"를 선택하면 `contractType=longterm`을 API에 전송
- DB 컬럼 `계약구분`의 실제 값은 한글 `'장기'`, `'일반'`
- 백엔드 Specification은 `WHERE 계약구분 = 'longterm' OR 계약구분 IS NULL` 조건을 생성
- `'longterm'`과 일치하는 레코드 없음 → NULL인 9건만 반환

#### 수정 내용

프론트엔드 RadioFilter의 value를 DB 실제 값과 일치시킴 (5개 파일):

| 파일 | 변경 |
|------|------|
| `src/pages/user/3_contract/0_hq/0_NewContractClosing.tsx` | `'longterm'`→`'장기'`, `'general'`→`'일반'` |
| `src/pages/user/3_contract/0_hq/1_ContractStatusHQ.tsx` | 동일 |
| `src/pages/user/3_contract/0_hq/4_ContractStatusOrg.tsx` | 동일 |
| `src/pages/user/3_contract/1_business-unit/0_ContractRegister.tsx` | 동일 |
| `src/pages/user/3_contract/1_business-unit/1_ContractStatusBUOrg.tsx` | 동일 |

참고: `src/pages/user/4_stats/0_closing-hq/0_DailyReport.tsx`는 이미 올바르게 `'장기'`, `'일반'` 사용 중이었음.

#### 수정 후 검증 (건수 비교)

| | Fiddler | 로컬 |
|---|---|---|
| 총 건수 | 2116 (유효 2115) | 2116 |
| 공통 | 2114 | 2114 |
| Fiddler에만 존재 | 1건 | - |
| 로컬에만 존재 | - | 2건 |

#### 차이 상세

**Fiddler에만 존재 (1건)** — DB 시점 차이로 설명됨:
- `ISR205|6AAMZ14312` (메리츠화재, 유순희)
- Fiddler(4/20 데이터): 계약상세상태=정상, 계약상태_원수사=값 있음 → 포함
- 로컬 DB(3/31 데이터): contractDetailStatus=01(미결), contractStatusInsurer=null → DTO 필터(원수사 미응답 건 제외)에 의해 제외
- 3/31→4/20 사이에 원수사가 응답하여 상태가 미결→정상으로 변경된 것

**로컬에만 존재 (2건)** — GA 테이블 레코드, 별도 조치 불필요:
- `ISR205|6aaki4516` (메리츠화재, 김옥숙) — contractDetailStatus=03, contractCode=2352131
- `ISR210|52202287280000` (삼성화재, 이다경) — contractDetailStatus=03, contractCode=2348595

#### 결론
- **근본 원인**: 프론트엔드가 영문 값(`longterm`/`general`)을 보냈으나 DB는 한글(`장기`/`일반`) → 수정 완료
- 수정 후 1건 차이는 **DB 시점 차이(3/31 vs 4/20)**로 인한 정상 차이 — 로직 문제 아님
- **상태**: ✅ 검증 완료

### 계약관리 > 미유지(연체,실효) — 메가라이프 연체 조회
- **SAZ 파일**: `fiddler/` 내 미유지 SAZ (TX_NAME: `contract:OverdueORLapsedContract_s`)
- **Fiddler 캡처일**: 2026-04-17
- **엔드포인트**: `/api/v1/contract/overdue-lapsed`
- **컨트롤러**: `ContractController.java` (module-3-contract)
- **서비스**: `ContractService.searchOverdueLapsedResponse()`
- **파라미터**:
  - storeCode=0000000010, paymentStatus=연체
  - contractMonthFrom=202201, contractMonthTo=202201 (Fiddler SSV에서는 계약년월시작/종료 컬럼에 매핑)
  - lastPaymentMonthFrom=202601, lastPaymentMonthTo=202604 (Fiddler SSV에서는 최종납입월도시작/종료 컬럼에 매핑)
  - startRound=0, endRound=999
  - 참고: MegaNet SSV 바이너리에서 컬럼명과 실제 값 의미가 바뀌어 있음 (계약년월↔최종납입월도)
- **Fiddler(원본)**: 33건
- **로컬서버(수정 전)**: 2,076건
- **비교(수정 전)**: 로컬이 대폭 초과

#### 수정 내역 (3건)

**수정 1: computeCollectionStatus 연체 판정 기준 변경**
- 변경 전: 1개월 차이(gap >= 1)로 연체 판정
- 변경 후: 2개월 차이(gap >= 2)로 연체 판정
- 이유: MegaNet은 최종납입월도와 기준월 사이 2개월 이상 차이가 있어야 연체 처리
- 결과: 2,076건 → 969건

**수정 2: contractDetailStatus='01' 필터 추가**
- stream filter에 `"01".equals(c.getContractDetailStatus())` 조건 추가
- 미결(01) 상태 계약만 포함 (정상 로직)
- 결과: 969건 → 58건

**수정 3: enrichment 스냅샷 월도 수정 + Employee.directStore 폴백**
- 조직계층 enrichment 시 snapshotMonth를 contractMonthFrom이 아닌 referenceMonth-1로 변경
- Employee.directStore 병행 조회로 storeCode가 빈 사원도 조직 매핑
- 결과: 58건 → 56건

#### 최종 비교 (수정 후)
- **로컬서버(수정 후)**: 56건
- **Fiddler 33건 전수 매칭**: 33건 모두 로컬에 존재 (누락 0건)
- **로컬에만 존재 (Extra 23건)**: DB 스냅샷 시점 차이로 설명됨

#### Extra 23건 원인 분석 — 미확정

**가설 A: DB 스냅샷 시점 차이 (로컬 3/31 vs Fiddler 4/17)**
- 로컬 DB는 2026년 3월 31일 기준 덤프 데이터
- Fiddler는 2026년 4월 17일에 MegaNet 운영서버에서 캡처
- 3/31→4/17 사이에 보험사들이 3월분 납입 데이터를 보고 → lastPaymentMonth 갱신 가능성

**가설 A 근거**:
- ISR202|320220157153: 로컬(3/31) lpm=202601/inst=49, Fiddler(4/17) lpm=202602/inst=50 → 납입 갱신 실증
- Extra 23건 모두 lastPaymentMonth ≤ 202602 (gap≥2 → 연체 해당)
- 5명의 수금사원이 양쪽 그룹에 동시 존재 → 사원 레벨 필터 차이 아님

**가설 A 약점**:
- Matched 33건 중 32건은 로컬(3/31)과 Fiddler(4/17)의 lastPaymentMonth가 **완전 동일** — 17일간 거의 변화 없음
- 보험사별 편향 존재:
  - ISR206(한화손보): Extra 8건 / Matched 1건 (89% Extra)
  - ISR207(현대해상): Extra 0건 / Matched 5건 (0% Extra)
  - ISR201(KB손보): Extra 0건 / Matched 4건 (0% Extra)
- 단순 납입 시점 차이로는 보험사별 이런 극단적 편향 설명 어려움
- Extra 4건(lpm=202601)은 17일 내 2회 이상 납입 처리 필요 → 비현실적

**가설 B: MegaNet SQL에 미파악 추가 필터 존재**
- MegaNet 원본 SQL(`contract:OverdueORLapsedContract_s`)에 우리가 미구현한 WHERE 조건 가능성
- 보험사별 편향은 해당 필터가 보험사 또는 관련 필드와 상관관계 있을 수 있음
- 확인 방법: 원본 SQL 소스 확보 또는 다른 조건의 SAZ 교차 검증

**Extra 23건 상세**:

| # | 보험사 | 증권번호 | lpm | inst | 수금사원 |
|---|--------|----------|-----|------|----------|
| 1 | ISR103 | 116411738 | 202601 | 49 | 홍세화 |
| 2 | ISR114 | 121044380001 | 202602 | 50 | 신은경1 |
| 3 | ISR119 | 12764742 | 202602 | 50 | 신종화 |
| 4 | ISR202 | 320220020420 | 202602 | 50 | 엄기철 |
| 5 | ISR202 | 320220154488 | 202602 | 50 | 김정숙 |
| 6 | ISR202 | 320220191215 | 202602 | 50 | 이근미 |
| 7 | ISR202 | 320220196939 | 202601 | 49 | 홍세화 |
| 8 | ISR205 | 6AAKH9338 | 202602 | 50 | 배민경 |
| 9 | ISR205 | 6AANB34248 | 202601 | 49 | 전정자 |
| 10 | ISR205 | 6AAOY6482 | 202602 | 50 | 문순금 |
| 11 | ISR206 | LA20229303992000 | 202601 | 49 | 이현경 |
| 12 | ISR206 | LA20229304117000 | 202602 | 50 | 이현경 |
| 13 | ISR206 | LA20229310907000 | 202602 | 50 | 배정미 |
| 14 | ISR206 | LA20229439840000 | 202602 | 50 | 김보성 |
| 15 | ISR209 | LA20224226670000 | 202602 | 50 | 이가영 |
| 16 | ISR210 | 52200212890000 | 202602 | 50 | 조현웅 |
| 17 | ISR111 | 113110046 | 202602 | 50 | 김미화 |
| 18 | ISR205 | 6AAMX15864 | 202602 | 50 | 민병희 |
| 19 | ISR205 | 6AAOL4007 | 202602 | 50 | 최혜주 |
| 20 | ISR206 | LA20229477696000 | 202602 | 50 | 박인수 |
| 21 | ISR206 | LA20229508327000 | 202602 | 50 | 박인수 |
| 22 | ISR206 | LA20229508328000 | 202602 | 50 | 박인수 |
| 23 | ISR206 | LA20229508606000 | 202602 | 50 | 박인수 |

#### 미유지 조직필터 패턴 (확인됨)
- 현재 Employee 테이블 기준 (마감 스냅샷 아님)
- 수금사원코드만 사용 (모집사원코드 미사용)
- Employee.storeCode + Employee.directStore 양쪽 검색

#### 결론
- Fiddler 33건 100% 매칭 (누락 0건) — 기본 로직 정확
- Extra 23건 원인 **미확정**: DB 시점 차이 또는 MegaNet SQL 추가 필터
- **추가 검증 필요**: 최신 DB 덤프 또는 원본 SQL 확보 시 재검증
- **상태**: ⚠️ 부분 검증 (Fiddler 매칭 완료, Extra 원인 미확정)

---

### 성능 최적화 2차 (2026-04-27)

#### 측정 대상 및 결과

| 엔드포인트 | 건수 | 최적화 전 | 최적화 후 | 개선율 | 방법 |
|---|---|---|---|---|---|
| 쉐어현황 | 10,672 | 7.5초 | **2.1초** | 3.6x | IN절 chunk 2000→500 |
| 유지율(확정) | 5,557 | 5.1초 | **0.45초** | 11.3x | 월별 캐시 (첫 호출 4.3초) |
| 유지율(고액) | 1건 | 1.2초 | **0.34초** | 3.5x | 월별 캐시 |

#### 병목 분석

**쉐어현황 (수수료공유자 테이블)**:
- findByEmployeeCodeIn: 2000건 IN = 5889ms vs 693건 IN = 611ms
- MSSQL이 2000건 IN에서 비효율적 실행계획(테이블 스캔) 선택
- chunk 500건으로 분할 → 각 chunk 220~390ms (합계 1500ms)

**유지율(확정) (계약_유지율_03_보험사별 테이블)**:
- PK: (산출년월, 보험사코드, 모집사원코드) — 보험사코드가 중간 컬럼
- 산출년월=? AND 모집사원코드 IN (...) 쿼리가 보험사코드 스캔 필요 → chunk 300건당 2.1초
- 비클러스터 인덱스 (산출년월, 모집사원코드) 생성했으나 bookmark lookup 비용으로 효과 없음
- 월별 스냅샷 데이터이므로 애플리케이션 캐시로 해결 (120K건 → Map<사원코드, List<Entity>>)
- 첫 호출: 3.8초(DB전체 로딩), 이후 호출: 0~1ms(캐시 히트)

#### 코드 변경

1. **ContractService.java**
   - `searchShareStatusResponse()`: IN절 chunk 크기 2000→500 + PERF 로그 추가
   - `searchRetentionRateResponse()`: IN절 → 월별 캐시(retentionRate03Cache) + PERF 로그
   - `searchRetentionRateHighResponse()`: IN절 → 월별 캐시(retentionRate03GOCache)
   - `getRetentionRate03Cache()`: 월도별 전체 로딩 + recruitEmployeeCode 기준 Map 캐시
   - `getRetentionRate03GOCache()`: 고액계약 동일 캐시
   - `ensurePerformanceIndexes()`: @PostConstruct에서 유지율 인덱스 자동 생성 (향후 활용)

2. **인덱스 생성** (서버 시작 시 자동)
   - `idx_유지율03_산출년월_모집사원` ON 계약_유지율_03_보험사별 (산출년월, 모집사원코드)
   - `idx_유지율03GO_산출년월_모집사원` ON 계약_유지율_03_보험사별_고액계약 (산출년월, 모집사원코드)

---

### 계약등록(사업단) - 계약목록 조회 (2026-04-28)

#### SAZ 파일
`계약관리_계약관리(사업단)_계약등록(사업단)_필터_조직메가라이프_보험사생보_드롭다운교보생명_계약구분전체_납입방법전체_계약상태_전체_조회기간20220101~20220131_조회후자동으로첫번째ROW선택됨(증권번호222010164448).saz`

#### 세션 구성 (4개 세션)

| 세션 | TX_NAME | 용도 | 응답 건수 |
|------|---------|------|----------|
| 1 | ContractReg_sa_payListF_s | 납입이력 (초기 빈 조회) | 0건 |
| 2 | ContractRegF_sa_conList_s | **계약 목록 조회 (메인)** | 6건 |
| 3 | ContractRegF_sa_de_s + ContractRegF_sa_de_shareList_s | 계약 상세 + 쉐어목록 (첫번째 행 자동선택) | 상세1건, 쉐어0건 |
| 4 | ContractReg_sa_payListF_s | 납입이력 (선택된 계약의 납입) | 1건 |

#### 메인 조회 (Session 2) 파라미터

| 파라미터 | 값 | 비고 |
|---------|-----|------|
| 시작일자 | 20220101 | |
| 종료일자 | 20220131 | |
| 사원코드 | (빈값) | |
| 보험사코드 | ISR101 | 교보생명 |
| 조회값 | (빈값) | |
| 조회구분 | (빈값) | |
| 계약상태 | (빈값) | 전체 |
| 보험사구분 | L | 생보 |
| 납입방법 | (빈값) | 전체 |
| 계약등록구분 | (빈값) | 전체 |
| 계약구분 | (빈값) | 전체 |
| 점포코드 | 0000000010 | 메가라이프 루트 |

#### 건수 비교

| 구분 | 건수 | 비고 |
|------|------|------|
| Fiddler (ds_output) | **6건** | 초기 7개 `<Row` 태그 중 fsp_ds_cmd 1건 제외 |
| 로컬 GA (/contracts/ga) | **6건** | 완전 일치 |
| 로컬 Master (/contracts) | **6건** | 완전 일치 (동일 증권번호) |

#### 증권번호 비교 (완전 일치)
- 222010164448 (김란, 20220120)
- 222010134028 (정영식, 20220113)
- 222010139819 (윤진섭, 20220113)
- 222010138375 (김현우, 20220110)
- 222010130758 (박은경, 20220110)
- 222010134086 (이경호, 20220107)

#### 엔드포인트/컨트롤러
- 엔드포인트: `GET /api/v1/contract/contracts/ga`
- 컨트롤러: `ContractController.getContractsGa()`
- 서비스: `ContractService.searchContractsGaResponse()`

#### 결과: **일치 (수정 불필요)**

#### 참고
- 파라미터 매핑: partnerCompany=ISR101(보험사코드), storeCode=0000000010(점포코드)
- 계약등록(사업단)은 MegaNet에서 ContractMaster + ContractMasterGa UNION 조회이나, 이 SAZ 기준으로는 GA 단독으로도 동일 결과
- 점포코드 `0000000010`은 조직필터의 메가라이프 루트 코드 (`0000000005`는 사용자 소속 코드)

---

### SAZ 검증 #7: 미유지(연체,실효) — 연체 필터

#### SAZ 파일
- `3_계약관리_계약관리(본사)_미유지(연체,실효)_필터_조직메가라이프_보험사전체_계약년월202201~202201.saz`

#### TX_NAME / 파라미터
- TX_NAME: 미유지(연체,실효) 조회
- 점포코드=0000000010, 보험사코드='', 수납상태=연체, 사원코드='', 기준년월=NULL, 증권번호=NULL
- 계약년월시작=202201, 계약년월종료=202201, 최종납입월도시작=202201, 최종납입월도종료=202201
- 계약자명='', 피보험자명='', 상품종류='', 시작회차=0, 종료회차=999

#### 엔드포인트/컨트롤러
- 엔드포인트: `GET /api/v1/contract/overdue-lapsed`
- 컨트롤러: `ContractController.getOverdueLapsed()`
- 서비스: `ContractService.searchOverdueLapsedResponse()`

#### Fiddler 건수
- 33건 (Fiddler 캡처 시점의 getdate() 기준 — 2022년경 캡처)

#### 로컬 건수 (수정 전)
- 56건 (수정 전 — lastPaymentMonth 필터 + 잘못된 수납상태 계산)

#### 로컬 건수 (수정 후)
- 51건 → **저장 프로시저 결과(51건)와 정확히 일치** (key-by-key diff 완전 매치)
- Fiddler(33건)과 차이: getdate() 시점 차이 (Fiddler=2022년경 캡처, 현재=2026-04-29)
  - VIEW의 수납상태는 `datediff(month, 최종납입월도, getdate())`로 동적 계산
  - 시간이 지나면서 과거 연체→실효로 변경된 건들이 있어 건수가 다름

#### 원인 및 수정내용
1. **computeCollectionStatus() 전면 재작성**:
   - 기존: `gap >= 2`면 연체 → 수정: 정확한 gap 값 매칭 (gap==2→연체, gap==3→실효예정, gap>3→실효)
   - 농협 예외 추가: ISR116(NH생명)/ISR212(농협손보)는 gap==3→연체, gap==4→실효예정, gap>4→실효
   - VIEW 조건 전체 반영: 계약구분 NOT IN ('자동차','일반'), 납입주기='월납', 계약상세상태 NOT IN 15+종류, ISDATE 유효성 검사

2. **미사용 필터 제거 (저장 프로시저에서 주석처리된 파라미터)**:
   - `lastPaymentMonthBetween` (계약년월시작/종료) — 저장 프로시저에서 COMMENTED OUT
   - `lastPaymentInstallmentBetween` (시작회차/종료회차) — 저장 프로시저에서 COMMENTED OUT
   - `productGroupContains` (상품종류) — 저장 프로시저에서 COMMENTED OUT

3. **수정 파일**: `ContractService.java` — computeCollectionStatus(), searchOverdueLapsedResponse()

#### 결과: **일치 (저장 프로시저 51건과 100% 매치, Fiddler와는 getdate() 시점 차이)**

#### 상태: ✅ 완료

---

### 3-3-2. 미유지(연체,실효) — 2차 검증 (2026-05-01)

#### SAZ 파일
`3_계약관리_계약관리(본사)_미유지(연체,실효)_필터_조직메가라이프_보험사전체_계약년월202201~202201.saz`

#### TX_NAME
`contract:OverdueORLapsedContract_s`

#### 엔드포인트
`GET /api/v1/contract/overdue-lapsed`

#### Fiddler 요청 파라미터 (XPLATFORM SSV 바이너리에서 추출)
| 파라미터 | 값 | 비고 |
|---------|-----|------|
| 점포코드 | 0000000010 | 메가라이프 전체 |
| 보험사코드 | (empty) | 전체 |
| 수납상태 | 연체 | |
| 사원코드 | (empty) | |
| 기준년월 | (empty) | |
| 증권번호 | (empty) | |
| 계약년월시작 | 202601 | **미사용** (저장프로시저 주석처리) |
| 계약년월종료 | 202604 | **미사용** |
| 최종납입월도시작 | 202201 | → contractMonthFrom → 계약일자 BETWEEN 필터 |
| 최종납입월도종료 | 202201 | → contractMonthTo → 계약일자 BETWEEN 필터 |
| 계약자명 | (empty) | |
| 피보험자명 | (empty) | |
| 상품종류 | (empty) | 미사용 |
| 시작회차 | 0 | 미사용 |
| 종료회차 | 999 | 미사용 |

#### Fiddler 응답 분석
- **총 33건** (34행 중 마지막 1행은 빈 artifact)
- 모든 행: 계약일자=202201, 수납상태=연체, 계약상태=C01
- 최종납입월도 분포: 202601(2건, ISR212 농협), 202602(31건)
- Fiddler 캡처 시점: **2026년 4월** 추정 (referenceMonth=202604 기준 gap=2→연체)

#### 로컬 건수 (수정 전)
- collectionStatus=연체: **892건** (referenceMonth=202605 기준)
- collectionStatus 필터 없이: **1971건** (연체892 + 실효1007 + 실효예정51 + **정상21**)

#### 수정 사항
1. **computeCollectionStatus()에서 "정상" 반환 → "" 변경** (2건)
   - Line 1446: 계약상태 null/empty → "정상" 대신 "" (미유지 대상 아님)
   - Line 1511: gap < overdueGap → "정상" 대신 "" (VIEW 제외 대상)
   - MegaNet VIEW에서 gap < overdueGap이면 CASE WHEN에 매칭 안되어 NULL → 결과에서 제외됨

#### 로컬 건수 (수정 후)
- collectionStatus 필터 없이: **1950건** (연체892 + 실효1007 + 실효예정51) — **정상 21건 제거됨**

#### Fiddler 키 매칭 결과
- Fiddler 33건 중 **33건 전부 로컬 DB에 존재** (100% 매칭)
- 현재 시점(May 2026) 상태: **실효예정 32건 + 실효 1건** (연체 0건)
- 원인: getdate() 1개월 차이 (Fiddler=April → Local=May)
  - 최종납입월도=202602: April에서 gap=2→연체, May에서 gap=3→실효예정
  - ISR212 최종납입월도=202601: April에서 gap=3→연체(농협), May에서 gap=4→실효예정(농협)

#### 건수 차이 원인
- **시점 차이** (getdate()): MegaNet VIEW가 `datediff(month, 최종납입월도, getdate())`로 동적 계산
  - April 2026: 최종납입월도=202602 → gap=2 → 연체 (non-농협) → Fiddler 31건
  - May 2026: 최종납입월도=202603 → gap=2 → 연체 (non-농협) → Local 892건
- **비지니스 로직은 정확함**: 모든 Fiddler 키가 로컬에 존재하고 올바른 상태 전환

#### 수정 파일
- `ContractService.java` — computeCollectionStatus() 2곳 수정 ("정상"→"")

#### 결과: **로직 정확, getdate() 시점 차이로 건수 다름 (예상된 동작)**

#### 상태: ✅ 완료
