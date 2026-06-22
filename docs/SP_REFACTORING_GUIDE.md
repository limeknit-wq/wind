``# SP 기반 리팩토링 가이드 (megalife-back 기존 프로젝트용)

## 개요

기존 `megalife-back` 프로젝트를 유지하면서, DB에 있는 **3,582개 SP + 239개 함수 + 144개 뷰**를 레퍼런스로 활용하여 비즈니스 로직을 검증/수정한다.

### 핵심 원칙
- **기존 QueryDSL 아키텍처 유지** — SP 직접 호출 X
- **SP 소스코드는 정답지** — Java 로직과 SP 로직을 비교해서 차이가 있으면 Java 수정
- **새 화면 추가 시** — SP 참고해서 QueryDSL로 구현
- **건수 검증** — MegaNet 서버 직접 요청 or SAZ 비교

### megalife-back_sp 실험 결과 요약
SP 프로젝트(`megalife-back_sp`)에서 얻은 교훈:
- SP 직접 호출은 동작하지만, SP 없는 화면이 130개+ → 테이블 역공학 필요
- **ColumnMapper 자동 추출** (8,609개 → 7,913개 유효 매핑) — 재사용 가능
- **F_ORG_TopDown 함수** 발견 — MegaNet 조직 하위 탐색의 정답
- Collation 충돌 (`Korean_Wansung_CI_AS` vs `SQL_Latin1_General_CP1_CI_AS`) — COLLATE 명시 필요

---

## 1. SP/함수/뷰 레퍼런스 위치

```
docs/stored_procedures/
├── procedures/          (3,582개 .sql) — 모든 SP 소스코드
├── functions/           (239개 .sql)   — 모든 함수 소스코드  
├── views/               (144개 .sql)   — 모든 뷰 소스코드
├── INDEX_BY_SIZE.md     — 크기순 TOP 100
├── INDEX_module-2-hr.md — 모듈별 SP 목록 + 참조 테이블
├── INDEX_module-3-contract.md
├── INDEX_module-4-stats.md
├── INDEX_module-5-commission.md
├── INDEX_module-6-accounting.md
├── INDEX_module-7-compliance.md
└── ...
```

### SP 매핑표
`docs/SP_MAPPING.md` — SAZ SQL_ID → SP 이름 → 프론트 페이지 매핑 (162개)

---

## 2. 화면별 리팩토링 절차

### Step 1: SP 찾기
```bash
# 해당 화면의 SAZ SQL_ID 확인 (docs/SP_MAPPING.md 참조)
# 또는 SP 소스코드에서 키워드 검색
grep -rl "키워드" docs/stored_procedures/procedures/ | head -5

# SP 파라미터 확인
head -30 docs/stored_procedures/procedures/P_SP이름.sql
```

### Step 2: SP와 Java 로직 비교
```bash
# SP가 사용하는 테이블/JOIN/WHERE 조건 확인
cat docs/stored_procedures/procedures/P_SP이름.sql

# Java Service에서 같은 기능의 메서드 확인
grep -n "메서드명\|테이블명" module-*/src/main/java/**/service/*.java
```

비교 포인트:
- **테이블**: SP가 참조하는 테이블과 Java Entity가 매핑하는 테이블이 같은지
- **JOIN**: SP의 JOIN 조건과 Java의 Specification/QueryDSL 조건이 같은지
- **WHERE**: SP의 필터 조건이 Java에서 빠져있지 않은지
- **ORDER BY**: 정렬 기준이 동일한지
- **집계**: GROUP BY, SUM, COUNT 등의 집계 로직이 동일한지

### Step 3: 차이 발견 시 수정
기존 QueryDSL 패턴을 유지하면서 SP 로직에 맞게 수정:
```java
// Specification에 필터 추가
if (param != null) {
    builder.and(entity.column.eq(param));
}

// JOIN 추가
query.leftJoin(otherEntity).on(entity.key.eq(otherEntity.key));
```

### Step 4: 검증
```bash
# MegaNet 서버 직접 요청으로 건수 비교
curl -s -o /tmp/resp.bin -X POST \
  -H "Content-Type: application/octet-stream" \
  --data-binary @req_body.bin \
  "http://mega.megafn.com:4050/fsp/XMain"
```

---

## 3. 핵심 DB 함수 (조직 관련)

MegaNet이 조직 필터에 사용하는 함수들. Java에서 직접 호출 가능.

### F_ORG_TopDown (하위조직 전체 조회)
```sql
-- 점포코드의 모든 하위 조직 반환 (재귀 BFS)
SELECT * FROM F_ORG_TopDown('0000000010') ORDER BY 순서3
```
- **현재 Java 대안**: `ClosingDataCacheService.getOrgStoreCodes()` (캐시 기반 BFS)
- **차이점**: F_ORG_TopDown은 사용여부/폐쇄여부 포함 전체 조직, Java는 마감 스냅샷 기준

### F_ORG_TopDown_현시점 (현재 활성 조직만)
```sql
-- 사용여부='T'인 조직만 반환
SELECT * FROM F_ORG_TopDown_현시점('0000000010')
```

### F_ORG_TopDown_과거시점조직연동 (특정 월도 기준)
```sql
-- 점포마스터_시점별V 사용, 시작년월/종료년월 범위 내 조직
SELECT * FROM F_ORG_TopDown_과거시점조직연동('0000000010', '202201')
```
- **현재 Java 대안**: `SyClosingStoreMasterQdslRepository.searchStoreHierarchy()`

### F_ORG_사원_현시점 (점포코드 → 사원 목록)
```sql
-- 해당 점포 하위의 사원 목록 (현재 사원마스터 기준)
SELECT * FROM F_ORG_사원_현시점('0000000010')
```
- **현재 Java 대안**: `OrgFilterService.resolveEmployeeCodesByStoreCode()`

### 사용 시 주의사항
- 이 함수들은 **MSSQL Table-Valued Function**이므로 JPA `@Query`에서 직접 사용 가능:
  ```java
  @Query(value = "SELECT 점포코드 FROM F_ORG_TopDown(:storeCode)", nativeQuery = true)
  List<String> findDescendantStores(@Param("storeCode") String storeCode);
  ```
- 성능: F_ORG_TopDown은 재귀 CTE라서 대량 호출 시 느릴 수 있음 → 캐시 우선 사용

---

## 4. SP 없는 화면 대응 (인라인 SQL)

SAZ SQL_ID가 있지만 DB에 SP가 없는 경우 (XPLATFORM XML 매퍼에 인라인 SQL로 정의):

### 대응 방법
1. **xadl 블루프린트** 확인 → 테이블/컬럼 정보 파악
   ```bash
   cat xadl/analysis/blueprints/Pay__PayMasterF.md
   ```
2. **SAZ 응답** 분석 → 실제 반환 컬럼/건수 확인
3. **기존 Java 코드 유지** — 이미 구현된 QueryDSL 로직 그대로 사용

### 인라인 SQL 화면 목록 (SP 없음)
| SAZ SQL_ID | 화면 | 현재 Java 구현 |
|---|---|---|
| `pay:PayMasterF_s` | 수수료집계 | CommissionSummaryService ✅ |
| `pay:PayJungSanF_s` | 정산 | CommissionPaymentService ✅ |
| `pay:PayContractDetailList_STD_s` | 수수료상세 | CommissionPaymentService ✅ |
| `pay:PayGrpListF_s2` | 그룹별 | CommissionPaymentService ✅ |
| `account:AccPayBankF_s` | 이체관리 | AccountTransferService ✅ |
| `account:AccSijaeMag_s` | 시재관리 | CashStatementService ✅ |
| `account:AccProfitMag_s` | 손익관리 | ProfitLossService ✅ |
| `contract:ContractList_new_s` | 계약현황 | ContractService ✅ |
| `contract:ContracDataListF_GA_s` | GA계약 | ContractService ✅ |
| `insaorg:EquipmentSaupdanPgm_s` | 사업단자산 | HrGenericService ✅ |
| `insaorg:EquipmentAdministrationPgm_s` | 본사자산 | HrGenericService ✅ |

→ **이미 Java로 구현 완료**. SP가 없어도 문제 없음.

---

## 5. Collation 충돌 해결

### 문제
일부 테이블의 varchar 컬럼이 서로 다른 collation을 사용:
- `Korean_Wansung_CI_AS` (대부분)
- `SQL_Latin1_General_CP1_CI_AS` (SY_HRCODE 등)

### 해결
JOIN 시 `COLLATE` 명시:
```sql
-- Native Query에서
SELECT a.*, b.NM_CODE AS 보험사명
FROM 점포_원수사등록지사코드 a
LEFT JOIN SY_HRCODE b 
  ON a.보험사코드 COLLATE SQL_Latin1_General_CP1_CI_AS = b.CD_CODE
  AND b.CL_CODE = 'IS01'
```

```java
// QueryDSL에서는 Expressions.stringTemplate 사용
BooleanExpression collateJoin = Expressions.stringTemplate(
    "{0} COLLATE SQL_Latin1_General_CP1_CI_AS", entity.insurerCode)
    .eq(syHrcode.cdCode);
```

### 영향 받는 테이블
- `SY_HRCODE` (CD_CODE: SQL_Latin1)
- `점포_원수사등록지사코드` (보험사코드: Korean_Wansung)
- 기타 varchar 컬럼 간 JOIN 시 확인 필요

---

## 6. ColumnMapper (자동 추출 결과)

기존 Entity의 `@Column(name="한글")` → Java 필드명 매핑을 자동 추출한 결과.
**7,913개** 매핑이 `megalife-back_sp`에 생성되어 있음.

### 파일 위치
```
megalife-back_sp/module-0-common/src/main/java/.../util/ColumnMapper.java
```

### 활용 방법
SP 직접 호출 시 응답의 한글 컬럼명을 영어 camelCase로 변환할 때 사용.
기존 `megalife-back`에서는 Entity가 이 역할을 하므로 **직접 사용할 필요 없음**.

### 매핑 우선순위 규칙
동일 한글 컬럼이 여러 Entity에서 다른 필드명으로 매핑된 경우:
1. **StoreMaster, Employee, ContractMaster** 등 핵심 Entity 우선
2. `colUnnamed` 자동생성 필드명 제외
3. 첫 번째 등록된 매핑 유지

### 주요 매핑 예시
| DB 컬럼 | Java 필드 | Entity |
|---------|----------|--------|
| 사원코드 | employeeCode | Employee |
| 사원명 | employeeName | Employee |
| 점포코드 | storeCode | StoreMaster |
| 점포명 | storeName | StoreMaster |
| 보험사코드 | insuranceCompanyCode | ContractMaster |
| 증권번호 | policyNumber | ContractMaster |
| 계약일자 | contractDate | ContractMaster |
| 주소 | address | StoreMaster |
| 전화번호 | phoneNumber | StoreMaster |
| 협회지점번호 | associationBranchNumber | StoreMaster |

---

## 7. DB 직접 쿼리 유틸

### pymssql로 SP 실행
```python
import pymssql
conn = pymssql.connect(
    server='beta-mssql-web.c74aeios2tah.ap-northeast-2.rds.amazonaws.com',
    port=1433, user='admin', password='zhRlfl1!', database='mega2014'
)
c = conn.cursor()

# SP 실행
c.execute("EXEC P_OverdueORLapsedContract_미유지_연체실효 '0000000010','','연체','','','','','','','','','','',0,0")
print(f'건수: {len(c.fetchall())}')

# F_ORG_TopDown 함수 실행
c.execute("SELECT 점포코드, 점포명 FROM F_ORG_TopDown('0000000010') ORDER BY 순서3")
for r in c.fetchall(): print(r)

conn.close()
```

### SP 소스 검색
```bash
# 키워드로 SP 찾기
grep -rl "키워드" docs/stored_procedures/procedures/

# SP 파라미터 확인
head -30 docs/stored_procedures/procedures/P_SP이름.sql

# SP가 참조하는 테이블 찾기
grep -i "FROM\|JOIN" docs/stored_procedures/procedures/P_SP이름.sql
```

### MegaNet 서버 직접 비교
```bash
# SAZ 요청 바이너리로 MegaNet 직접 호출
curl -s -o /tmp/resp.bin -X POST \
  -H "Content-Type: application/octet-stream" \
  -H "Referer: http://mega.megafn.com/mega/MegaNet/..." \
  --data-binary @/tmp/req_body.bin \
  "http://mega.megafn.com:4050/fsp/XMain"

# 응답에서 건수 확인
python3 -c "
import re
raw = open('/tmp/resp.bin','rb').read()
print(f'Row: {len(re.findall(rb\"<Row>\", raw))}')
exec_cnt = re.search(rb'EXEC_CNT[^>]*>(\d+)<', raw)
if exec_cnt: print(f'EXEC_CNT: {exec_cnt.group(1).decode()}')
"
```

---

## 8. 모듈별 SP 대응 현황

### module-3-contract (계약관리)
| 화면 | SP | Java Service | 검증 |
|------|-----|-------------|------|
| 미유지(연체,실효) | `P_OverdueORLapsedContract_미유지_연체실효` | ContractService.searchOverdueLapsedResponse() | ✅ SAZ 검증 완료 |
| 유지율 | `P_ContractKeepRatePer_유지율_조회` | ContractService.searchRetentionRate() | - |
| 수금이관 | `P_TranContractFList_수금이관현황_조회` | CollectionService | - |
| 확인서출력 | `P_보험상품비교설명확인서_조회` | ContractService | - |
| 계약현황 | ❌ 인라인 SQL | ContractService.searchContractsAll() | ✅ SAZ 검증 완료 |
| 신계약마감 | ❌ 인라인 SQL | ContractClosingService | ✅ SAZ 검증 완료 |

### module-4-stats (통계관리)
| 화면 | SP | Java Service | 검증 |
|------|-----|-------------|------|
| 영업일보 | `P_통계_영업일보_총괄` (1,310줄) | StatsService.getDailyReport() | ✅ 부분 검증 |
| 업적총괄 | `P_AchievementInDecrease_업적증감` | StatsService.getPerformanceSummary() | ✅ |
| 보험사별현황 | `P_MonthlyAchievementStatus_보험사월별매출` (448줄) | StatsService.getInsuranceStatus() | - |
| 월별업적 | ❌ 인라인 SQL | StatsService.getMonthlyPerformance() | - |

### module-5-commission (수수료)
| 화면 | SP | Java Service | 검증 |
|------|-----|-------------|------|
| 수수료집계 | ❌ 인라인 SQL | CommissionSummaryService | ✅ MegaNet 동기화 |
| 수수료상세 | ❌ 인라인 SQL | CommissionPaymentService | - |
| 정산 | ❌ 인라인 SQL | CommissionPaymentService | - |
| 수당명세서 | ❌ 인라인 SQL | TransferFundStatementService | ✅ |

### module-2-hr (인사조직)
| 화면 | SP | Java Service |
|------|-----|-------------|
| 위촉관리 | `P_SawonAppointedRequest_사원_위촉관리_마스터_조회` | HrGenericService.getAppointments() |
| 퇴사신청 | `P_ResignationApplicationPgm_조회` | HrGenericService.getResignations() |
| 보험사해촉 | `P_AffiliateCompanyFire_보험사해촉_조회` | HrGenericService.getInsuranceDismissals() |
| 보험사소속이동 | `P_boheomsaOrgMove_보험사소속이동_조회` | HrGenericService.getInsuranceTransfers() |
| 보수교육 | `P_FPBosuEducationRenewal_보수교육관리_조회` | HrGenericService.getContinuingEducation() |
| 후보자등록 | `P_FpNewMember_입사신청서_조회` | HrGenericService.getCandidates() |
| 인감대장 | `P_사원_사용인감대장_조회` | HrGenericService.getSealLedger() |
| 본사자산 | ❌ 인라인 SQL | HrGenericService.getHqEquipment() |
| 점포별재적 | `P_BranchEnrollmentCurrentStatus_점포별재적조회` (1,795줄) | BranchEnrollmentService |

### module-7-compliance (준법감시)
| 화면 | SP | Java Service |
|------|-----|-------------|
| VOC민원 | `P_VOCHistoryPgm_VOC보험사민원_조회` | ComplaintService |
| 불완전판매 | `P_ContractImperfectSalesRowData_불완전판매_조회` | ComplaintService |
| 다건설계사 | `P_리스크_계약다건설계사_조회` | MonitoringService |
| 연체율 | `P_리스크_연체율_조회` | MonitoringService |
| 비가동 | `P_리스크_비가동_조회` | MonitoringService |
| 제재이력 | `P_FP제재이력_조회` | SanctionService |
| 유지율상세 | `P_리스크_유지율상세_조회` (1,214줄) | MonitoringService |

---

## 9. 주의사항

### 테이블명 혼동
| 용도 | 올바른 테이블 | 잘못 쓰기 쉬운 테이블 |
|------|-------------|-------------------|
| 보험사지점코드 조회 | `점포_원수사등록지사코드` | `점포_보험사지점코드신청_마스터` (신청용) |
| 수수료집계 | `수수료집계_사원` | `수수료집계_사원_메가넷` (사용 금지) |
| 게시판 | `metlife.dbo.BO_BOARD_XXXXX` | `mega2014.dbo.BO_BOARD_XXXXX` (구 데이터) |
| 보험사명 코드 | `SY_HRCODE.NM_CODE` | `SY_HRCODE.CD_NAME` (존재하지 않음) |

### MSSQL 성능
- `sendStringParametersAsUnicode=false` JDBC URL에 필수 (varchar 인덱스 무효화 방지)
- IN절 2,100 파라미터 제한 → 2,000개씩 청크 분할
- 계약마스터 메인 쿼리는 500 청크, 소형 테이블은 2,000 청크

### 게시판 데이터
- beta RDS의 `BO_BOARD_XXXXX`는 2016년 구 데이터 (mega2014 DB)
- MegaNet 라이브는 `metlife` DB에 최신 데이터 보관
- beta RDS에 `metlife` DB가 없으므로 게시판 최신 데이터 확인 불가
