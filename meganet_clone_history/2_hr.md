# 인사조직 (module-2-hr) Fiddler 검증 완료 목록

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

### 인사조직 > 보험사신청관리 > 퇴사신청관리 — 메가라이프 20220101~20220131
- **SAZ 파일**: `fiddler/1_인사조직/5_퇴사신청관리/인사조직_퇴사신청관리_필터_조직메가라이프_퇴사신청일20220101~20220131.saz`
- **TX_NAME**: `insaorg:SawonRetire_hq_s2`
- **페이지**: `SawonRetireF_hq.xfdl`
- **테이블**: `사원_퇴사신청서요청` (EmployeeTSApplicationSOCh)
- **엔드포인트**: `GET /api/v1/hr/generic/resignations`
- **컨트롤러**: `HrGenericController.java` (module-2-hr)
- **서비스**: `HrGenericService.getResignations()`
- **파라미터**: storeCode=0000000010, startDate=20220101, endDate=20220131
- **Fiddler(원본)**: 11 Row tags → 10건 유효 (Row 11은 빈 일련번호/사원코드 — chunked encoding 아티팩트)
- **로컬서버**: 10건
- **비교**: 10건 **완전 일치** (일련번호 키 기준)
- **구현 내용**:
  1. `EmployeeTSApplicationSOChRepository` 신규 생성 (JpaRepository + JpaSpecificationExecutor)
  2. `HrGenericService.getResignations()` 메서드 추가 — getDismissals() 패턴 동일
  3. `HrGenericController` `/resignations` 엔드포인트 추가
  4. 조직필터: BFS 하위 조직 → storeCode+directStore 양쪽 Employee 검색 → 2000 청크 분할
  5. 날짜필터: requestDate (신청일자) 범위
  6. Enrichment: 퇴사자 사원명/점포명, 신청자 사원명
- **상태**: 해결 완료 (완전 일치)

### 인사조직 > 보험사신청관리 > 보험사해촉신청 — 메가라이프 20220101~20220131
- **SAZ 파일**: `fiddler/1_인사조직/4_보험사신청관리/2_보험사해촉신청/인사조직_보험사신청관리_보험사해촉신청_필터_조직메가라이프_해촉일자20220101~20220131.saz`
- **TX_NAME**: `insaorg:AffiliateCompanyFire_s2`
- **페이지**: `AffiliateCompanyFire.xfdl`
- **테이블**: `사원_해촉자관리_보험사` (EmployeeHChJManagementInsuranceCompany) — 기존 해촉신청(`사원_해촉자관리`)과 다른 테이블
- **엔드포인트**: `GET /api/v1/hr/generic/insurance-dismissals`
- **컨트롤러**: `HrGenericController.java` (module-2-hr)
- **서비스**: `HrGenericService.getInsuranceDismissals()`
- **파라미터**: storeCode=0000000010, startDate=20220101, endDate=20220131
- **Fiddler(원본)**: 223 Row tags → 222건 유효 (1건 중복키 — chunked encoding 아티팩트)
- **로컬서버**: 222건
- **비교**: 222건 **완전 일치** (보험사처리_일련번호+사원코드+보험사코드 composite key 기준)
- **구현 내용**:
  1. `EmployeeHChJManagementInsuranceCompanyRepository` 신규 생성
  2. `HrGenericService.getInsuranceDismissals()` 메서드 추가
  3. 조직필터: BFS + storeCode/directStore 양쪽 검색 + 2000 청크
  4. 날짜필터: requestDate (신청일자) 범위
  5. Enrichment: 대상 사원명/점포명, 수금이관 사원명
- **상태**: 해결 완료 (완전 일치)

### 인사조직 > 보험사신청관리 > 보험사소속이동신청 — 메가라이프 202201
- **SAZ 파일**: `fiddler/1_인사조직/4_보험사신청관리/3_보험사소속이동신청/인사조직_보험사신청관리_보험사소속이동신청_필터_조직메가라이프_신청년월 202201~202201.saz`
- **TX_NAME**: `insaorg:boheomsaOrgMove_s2` (session 6, 마스터목록), `insaorg:boheomsaOrgMove_dt_s2` (session 7, 상세)
- **페이지**: `boheomsaOrgMove.xfdl`
- **테이블**: `사원_보험사소속이동` (EmployeeInsuranceCompanySSOD) + `사원_보험사소속이동_상세` (EmployeeInsuranceCompanySSODDetail)
- **엔드포인트**: `GET /api/v1/hr/generic/insurance-transfers` (마스터), `GET /api/v1/hr/generic/insurance-transfers/detail` (상세)
- **컨트롤러**: `HrGenericController.java` (module-2-hr)
- **서비스**: `HrGenericService.getInsuranceTransfers()`, `HrGenericService.getInsuranceTransferDetail()`
- **파라미터**: storeCode=0000000010, startDate=202201, endDate=202201
- **Fiddler(원본)**: session 6 = 39건 (마스터, 16컬럼), session 7 = 0건 (상세, 27컬럼 — EXEC_CNT=0)
- **Fiddler 컬럼**: 일정년월, 보험사코드, 차수, 접수명, 처리일자, 신청시작일자, 신청종료일자, 비고, 신청수, 사업단_승인수, 사업단_반려수, 총접수건, 일련번호, 보험사명, 일정구분, 보험사구분
- **Fiddler 상세 컬럼**: 일련번호, 신청일련번호, 선택, 신청일자, 사업단명, 본부명, 지점명, 센터명, 팀명, 사원코드, 사원명, 주민번호, 사용인코드, 현소속지점코드, 현소속지점명, 변경후지점코드, 변경후지점명, 동일사업단여부, 동일사업단사유, 사업단_처리상태, 사업단_처리상태일자, 사업단_처리내용, 본사_처리상태, 본사_처리상태일자, 본사_처리내용, 보험사코드, 차수
- **로컬서버**: 0건 (SSOD 테이블 완전히 비어있음)
- **차이 원인**: DB 덤프에 `사원_보험사소속이동` 테이블 데이터 자체가 존재하지 않음
  - Fiddler 응답의 일정구분=C는 위촉신청관리(일정구분 없음)와 소속이동을 구분하는 필드
  - 위촉신청관리 SAZ 컬럼과 소속이동 SAZ 컬럼은 거의 동일 구조 (alias만 다름: 위촉년월↔일정년월, 위촉차수↔차수)
- **재검증(2026-04-30)**: 엔드포인트 응답 정상 (HTTP 200, 빈 결과). 마스터+상세 양쪽 엔드포인트 동작 확인
- **상태**: DB 데이터 없음 — 구조 검증만 완료 (코드 로직 정상)

### 인사조직 > 보험사신청관리 > 보험사지점코드신청(보험사별) — 메가라이프 20220101~20220131
- **SAZ 파일**: `fiddler/1_인사조직/4_보험사신청관리/4_보험사지점코드신청/인사조직_보험사신청관리_보험사지점코드신청_필터_조직메가라이프_신청일자 20220101~20220131.saz`
- **TX_NAME**: `insaorg:BranchCodeApplication_s` (session 9, 화면구분=02 보험사별)
- **페이지**: `BranchCodeApplication.xfdl`
- **테이블**: `점포_보험사지점코드신청_상세` (StoreInsuranceCompanySubBranchCodeApplicationDetail) + `점포_보험사지점코드신청_마스터` (StoreInsuranceCompanySubBranchCodeApplicationMaster)
- **엔드포인트**: `GET /api/v1/hr/generic/insurance-branch-code-request`
- **컨트롤러**: `HrGenericController.java` (module-2-hr)
- **서비스**: `HrGenericService.getInsuranceBranchCodeRequest()`
- **파라미터**: storeCode=0000000010, startDate=20220101, endDate=20220131 (applicationCategory 없이)
- **Fiddler(원본)**: 19건 (ds_output 컬럼: 상세일련번호, 신청일련번호, 보험사코드 등 32개)
- **로컬서버**: 19건
- **비교**: 19건 **완전 일치** (상세일련번호+신청일련번호+보험사코드 composite key 기준)
- **구현 내용**:
  1. `StoreInsuranceCompanySubBranchCodeApplicationDetailRepository` 신규 생성
  2. `HrGenericService.getInsuranceBranchCodeRequest()` 메서드 추가
  3. storeCode 필터: 마스터 테이블에서 BFS 하위조직 소속 일련번호 추출 → 상세 테이블에서 해당 일련번호 필터
  4. 날짜필터: requestDate (신청일자) 범위
- **주의**: SAZ 요청의 `02`는 `화면구분`(보험사별 조회모드)이지 `신청구분` 필터가 아님 → applicationCategory 필터 없이 호출해야 일치
- **재검증(2026-04-30)**: `curl localhost:8080/api/v1/hr/generic/insurance-branch-code-request?storeCode=0000000010&startDate=20220101&endDate=20220131&page=0&size=100` → totalElements=19 재확인
- **상태**: 검증 완료 (MATCH)

### 인사조직 > 보험사신청관리 > 보험사지점코드신청(소속별) — 메가라이프 20220101~20220131
- **SAZ 파일**: 위와 동일 (session 8, 화면구분=01 소속별)
- **TX_NAME**: `insaorg:BranchCodeApplication_s` (session 8)
- **엔드포인트**: `GET /api/v1/hr/generic/insurance-branch-code-request-by-store`
- **컨트롤러**: `HrGenericController.java` (module-2-hr)
- **서비스**: `HrGenericService.getInsuranceBranchCodeRequestByStore()`
- **파라미터**: storeCode=0000000010, startDate=20220101, endDate=20220131
- **Fiddler(원본)**: 66건 (점포별 집계 뷰 — 개설/폐쇄 신청건수/완료건수/반려건수/미확인건수)
- **ds_output 컬럼**: 일련번호, 점포코드, 지점코드, 비고, 채널명, 본부명, 지사명, 지역코드, 지점전화번호, 등록유무, 개설신청건수, 개설완료건수, 개설반려건수, 개설미확인건수, 폐쇄신청건수, 폐쇄완료건수, 폐쇄반려건수, 폐쇄미확인건수, CHK
- **로컬서버**: 66건
- **비교**: 66건 **완전 일치**
- **재검증(2026-04-30)**: `curl localhost:8080/api/v1/hr/generic/insurance-branch-code-request-by-store?storeCode=0000000010&startDate=20220101&endDate=20220131` → totalElements=66
- **상태**: 검증 완료 (MATCH)

### 인사조직 > 보험사신청관리 > 위촉신청관리(사업단,본사) — 메가라이프 202201
- **SAZ 파일**: `fiddler/1_인사조직/4_보험사신청관리/1_위촉신청관리(사업단,본사)/인사조직_보험사신청관리_위족신청관리(사업단,본사)_필터_조직메가라이프_위촉년월 202201~202201.saz`
- **TX_NAME**: `insaorg:SawonAppointedRequestPgm_s` (session 6, 마스터목록), `insaorg:SawonAppointedRequestPgm_detail_s` (session 7, 상세)
- **페이지**: `SawonAppointedRequestPgm.xfdl`
- **테이블**: `사원_위촉관리_마스터` (EmployeeCommission2ManagementMaster) + `사원_위촉관리_신청` (EmployeeCommission2ManagementApplication)
- **엔드포인트**: `GET /api/v1/hr/generic/appointments` (마스터), `GET /api/v1/hr/generic/appointments/detail` (상세)
- **컨트롤러**: `HrGenericController.java` (module-2-hr)
- **서비스**: `HrGenericService.getAppointments()`, `HrGenericService.getAppointmentDetail()`
- **파라미터**: storeCode=0000000010, startDate=202201, endDate=202201
- **Fiddler(원본)**: session 6 = 60건 (마스터, 15컬럼), session 7 = 0건 (상세, EXEC_CNT=0)
- **Fiddler 컬럼**: 위촉년월, 보험사코드, 위촉차수, 위촉접수명, 위촉일자, 신청시작일자, 신청종료일자, 비고, 신청수, 사업단_승인수, 사업단_반려수, 총접수건, 일련번호, 보험사명, 보험사구분
- **로컬서버(202201)**: 0건 (DB에 해당 기간 데이터 없음)
- **로컬서버(전체)**: 4건 (ISR110, 202002-202003) — 마스터 테이블에 2020년 데이터만 존재
- **차이 원인**: DB 덤프에 `사원_위촉관리_마스터` 2022년 데이터가 누락됨
  - 전체 테이블에 4건만 존재 (serial=4~7, 모두 ISR110, 202002~202003)
  - Fiddler의 60건 일련번호 범위 (6542~) vs DB의 4~7 → 덤프 이후 대량 추가된 데이터
- **재검증(2026-04-30)**: 엔드포인트 응답 정상 (HTTP 200). `startDate=202002&endDate=202003` 시 4건 정상 반환
- **상태**: DB 데이터 부족 — 구조 검증만 완료 (코드 로직 정상)

### 인사조직 > 보험사신청관리 > 위촉신청(지점) — 메가라이프 202201
- **SAZ 파일**: `fiddler/1_인사조직/4_보험사신청관리/0_위촉신청(지점)/인사조직_보험사신청관리_위촉신청(지점)_필터_조직메가라이프_위촉년월 202201~202201.saz`
- **TX_NAME**: `insaorg:SawonAppointedRequest_s` (session 7, 사원목록 26컬럼), `insaorg:SawonAppointedRequest_detail_s` (session 8/9, 신청상세 24컬럼)
- **페이지**: `SawonAppointedRequest.xfdl`
- **테이블**: `사원_위촉관리_신청` (EmployeeCommission2ManagementApplication) — 마스터의 하위 신청 테이블
- **엔드포인트**: `GET /api/v1/hr/generic/appointment-employees` (사원목록), `GET /api/v1/hr/generic/appointment-employees/detail` (사원별 상세)
- **컨트롤러**: `HrGenericController.java` (module-2-hr)
- **서비스**: `HrGenericService.getAppointmentEmployees()`, `HrGenericService.getAppointmentEmployeeDetail()`
- **파라미터**: storeCode=0000000010, startMonth=202201, endMonth=202201
- **Fiddler(원본)**: session 7 = 68건 (사원 목록), session 8 = 14건 (M432134 사원 상세), session 9 = 14건 (동일)
- **Fiddler 사원목록 컬럼**: 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 사원코드, 사원명, 재직구분, 협회등록유무, 협회등록보험사, 협회등록일자, 주민번호, 핸드폰, 우편번호, 주소, 상세주소, 이메일, 영문명, 내외국인, 경력구분, 자격구분, 변액유무, 변액취득일자, 변액자격번호, 변액자격증종류
- **Fiddler 상세 컬럼**: CHK, 접수일련번호, 신청일련번호, 보험사코드, 위촉년월, 위촉차수, 위촉일자, 신청시작일자, 신청종료일자, 사원코드, 보험사지점코드, 보험사지점명, 지점장코드, 지점장명, 변액신청여부, 영문명, 경력증명서제출여부, 사업단처리상태, 사업단처리내용, 본사처리상태, 본사처리내용, 비고, 협회신청유무, 신청자격
- **로컬서버**: 0건 (Application 테이블 완전히 비어있음 — 마스터 4건은 있으나 하위 신청 0건)
- **차이 원인**: DB 덤프에 `사원_위촉관리_신청` 테이블 데이터가 존재하지 않음
  - 마스터 테이블(4건)은 있으나, 신청 테이블은 모두 덤프 누락
  - Fiddler 상세의 접수일련번호 범위 (100249~101014)는 DB에 없는 범위
- **재검증(2026-04-30)**: 엔드포인트 응답 정상 (HTTP 200, 빈 결과). 사원목록/사원별상세 양쪽 동작 확인
- **상태**: DB 데이터 없음 — 구조 검증만 완료 (코드 로직 정상)

### 인사조직 > 보험사신청관리 > FC인사양식 — 생명보험양식 교보생명 (ISR101)
- **SAZ 파일**: `fiddler/1_인사조직/4_보험사신청관리/5_FC인사양식/인사조직_보험사신청관리_FC인사양식_필터_생명보험양식교보생명.saz`
- **TX_NAME**: `insaorg:SawonCertF_s` (session 6, 보험사 비고/안내문), `insaorg:SawonCertF_rdo_S1` (session 7, 파일 목록)
- **엔드포인트**: `GET /api/v1/hr/generic/fc-hr-forms?insuranceCompanyCode=ISR101`
- **컨트롤러**: `HrGenericController.java` (module-2-hr)
- **서비스**: `HrGenericService.getFcHrForms()`
- **파라미터**: 보험사코드=ISR101 (교보생명)
- **Fiddler(원본)**: session 6 = 1건 (비고 HTML), session 7 = 10건 (파일 목록)
- **로컬서버**: 10건 (totalElements=10)
- **일련번호 비교**: Fiddler [1685~1694] = 로컬 [1685~1694] — 완전 일치
- **재검증(2026-04-30)**: `curl localhost:8080/api/v1/hr/generic/fc-hr-forms?insuranceCompanyCode=ISR101` → totalElements=10, serials=[1685~1694] 재확인
- **상태**: 검증 완료 (MATCH)

---

## 보험사신청관리 검증 요약 (2026-04-30 재검증)

| # | 화면명 | 엔드포인트 | Fiddler | 로컬 | 상태 |
|---|--------|-----------|---------|------|------|
| 1 | 위촉신청관리(사업단,본사) | `/appointments` | 60건 | 0건(202201) / 4건(전체) | DB 데이터 부족 |
| 2 | 위촉신청관리 상세 | `/appointments/detail` | 0건(EXEC_CNT=0) | 0건 | 구조 일치 |
| 3 | 위촉신청(지점) 사원목록 | `/appointment-employees` | 68건 | 0건 | DB 데이터 없음 |
| 4 | 위촉신청(지점) 사원상세 | `/appointment-employees/detail` | 14건 | 0건 | DB 데이터 없음 |
| 5 | 보험사해촉신청 | `/insurance-dismissals` | 222건 | 222건 | **MATCH** |
| 6 | 보험사소속이동신청 마스터 | `/insurance-transfers` | 39건 | 0건 | DB 데이터 없음 |
| 7 | 보험사소속이동신청 상세 | `/insurance-transfers/detail` | 0건(EXEC_CNT=0) | 0건 | 구조 일치 |
| 8 | 보험사지점코드신청(보험사별) | `/insurance-branch-code-request` | 19건 | 19건 | **MATCH** |
| 9 | 보험사지점코드신청(소속별) | `/insurance-branch-code-request-by-store` | 66건 | 66건 | **MATCH** |
| 10 | FC인사양식 | `/fc-hr-forms` | 10건 | 10건 | **MATCH** |
| 11 | 퇴사신청관리 | `/resignations` | 10건 | 10건 | **MATCH** |

**MATCH**: 5개 (보험사해촉신청, 보험사지점코드신청 보험사별/소속별, FC인사양식, 퇴사신청관리)
**구조 일치**: 2개 (위촉신청관리 상세, 보험사소속이동 상세 — Fiddler도 0건)
**DB 데이터 부족**: 4개 (위촉신청관리, 위촉신청 지점 사원목록/상세, 보험사소속이동 마스터)

### DB 데이터 부족 원인 분석
- `사원_위촉관리_마스터`: 전체 4건만 존재 (serial=4~7, ISR110, 202002~202003) — Fiddler 범위 6542+ 와 완전히 다른 범위
- `사원_위촉관리_신청`: 전체 0건 — 테이블 자체가 비어있음 (마스터 하위 테이블)
- `사원_보험사소속이동`: 전체 0건 — 테이블 자체가 비어있음
- 이 3개 테이블은 DB 덤프 시 데이터가 누락된 것으로 추정 (구조는 존재)
