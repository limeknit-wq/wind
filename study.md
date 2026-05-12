# 통계 모듈 학습 노트

## 계약상태 코드별 의미 및 통계 제외 로직

### 제외 대상 (StatsQueryRepository / StatsService)

| 코드 | 의미 | 제외 이유 |
|------|------|-----------|
| C02 | 납입중지 | 보험료 납입이 중단된 계약 |
| C04 | 면제 | 보험료 납입이 면제된 계약 |
| C09 | 실효 | 효력이 상실된 계약 |
| C11 | 철회 | 계약자가 철회한 계약 |

이 4개는 실질적으로 영업 실적(업적)으로 인정되지 않는 계약 상태.

### 당월 vs 전월 필터 차이

- **당월 (`isCurrent=true`)**: `contractStatus = 'C01'(유지)`만 포함 — 현재 유효한 계약만 집계
- **전월 (`isCurrent=false`)**: 위 4개만 제외(`NOT IN`) — 미결, 반송 등 아직 확정되지 않은 건도 포함하여 더 넓게 집계

전월은 마감 전 데이터이므로 미결(01)/반송(06) 등 처리 중인 건까지 포함하되, 명백히 무효인 납입중지/면제/실효/철회만 빼는 로직.

### 전체 계약상태 코드표 (ContractService.java 기준)

| 코드 | 의미 |
|------|------|
| C01 | 유지 |
| C02 | 납입중지 |
| C03 | 납입완료 |
| C04 | 면제 |
| C05 | 해지 |
| C06 | 만기 |
| C07 | 소멸 |
| C08 | 취소 |
| C09 | 실효 |
| C10 | 부활 |
| C11 | 철회 |

### 관련 파일

- `module-4-stats/.../repository/StatsQueryRepository.java` (line 353, 425)
- `module-4-stats/.../service/StatsService.java` (line 794, 860)
- `module-3-contract/.../service/ContractService.java` (line 1182~ 코드표 정의)

---

## 조직 필터 구조: 직상점포 / F_ORG_TopDown / 양방향 검색

### 직상점포 (directStore / directStoreCode)

해당 조직의 **바로 위 상위 조직 코드**. 조직 계층 트리를 구성하는 부모 포인터 역할.

```
메가라이프(루트)
  └── 본부A (directStore = 메가라이프코드)
        └── 사업단B (directStore = 본부A코드)
              └── 지점C (directStore = 사업단B코드)
```

- **점포마스터(StoreMaster)**: `directStoreCode` = 상위 점포 코드 (조직 트리 구성용)
- **사원(Employee)**: `directStore` = 사원이 실제 소속된 점포 코드. `storeCode`와 별도로 존재하며, 데이터 입력 방식이나 이관 상황에 따라 두 값이 다를 수 있음.

### F_ORG_TopDown

MegaNet 원본의 **SQL Server 함수(UDF)**. 특정 조직 코드를 넣으면 그 하위 조직 코드를 전부 반환.

우리 프로젝트에서는 `orgFilterService.findDescendantStoreCodes(storeCode)`로 대체 구현.
BFS(너비 우선 탐색)로 점포마스터의 `directStoreCode` 관계를 따라가며 하위 조직을 전부 찾는다.

### 조직 필터가 하는 일 (resolveEmployeeCodesCurrentOrg)

조직 필터에서 "사업단B"를 선택하면, 사업단B 자체 + 하위 지점 전부의 소속 사원을 모두 조회해야 한다.

```
1. findDescendantStoreCodes(storeCode)
   → 선택한 조직의 하위 점포 코드 전부 수집 (BFS)

2. findByDirectStoreIn(descendantStores)
   → directStore 기준으로 소속 사원 조회

3. findByStoreCodeIn(descendantStores)
   → storeCode 기준으로도 소속 사원 조회

4. 두 결과를 합집합(Set)으로 합침
```

### 양쪽 다 검색하는 이유

일부 사원은 `storeCode`만 있고 `directStore`가 비어있거나, 반대 케이스도 존재.
한쪽만 조회하면 누락이 발생하므로 양쪽 모두 검색 후 합집합 처리.

### 관련 파일

- `module-4-stats/.../service/StatsService.java` — `resolveEmployeeCodesCurrentOrg()`
- `module-2-hr/.../service/OrganizationService.java` — `findDescendantStoreCodes()` 구현체
- `module-2-hr/.../repository/EmployeeRepository.java` — `findByDirectStoreIn()`, `findByStoreCodeIn()`
