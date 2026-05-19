# 계약관리 (module-3-contract) 검증 기록

## Repository 리팩토링 (2026-05-12~13)

### JPA Repository → QueryDSL 전환
- JPA Repository 인터페이스 13개 + Specification 5개 전부 삭제
- QueryDSL Repository 14개로 통합 (module-5-commission과 동일 패턴)
- `JPAQueryFactory` + `EntityManager` 직접 사용, MSSQL 2100 IN절 청크 분할 내장
- 리팩토링 전후 14개 API 전수 비교 → 100% 동일 결과 확인

### Employee 덤프 → SY_마감_사원마스터 최신월도 전환
- 기존: 조직필터 폴백/수금이관 대응 시 Employee 테이블(2026.3.31 덤프) 사용
- 변경: `SY_마감_사원마스터` 최신 월도(현재 202604) 기준으로 전환
- 적용 파일: ContractService, CollectionService, ContractClosingService의 `getCurrentEmpCodes()`, `resolveOrgEmpCodes()` 폴백, 확인서출력 폴백
- `orgFilterService.resolveEmployeeCodesByStoreCode()`, `employeeRepository.findByStoreCodeIn/DirectStoreIn` 참조 전부 제거

### 신계약마감 반송+미결 필터 추가
- CLAUDE.md에 명시되어 있었으나 코드에 미구현이었음
- `ContractClosingService.searchNewContractClosingResponse()`에 DTO 레벨 필터 추가:
  - 계약상세상태=06(반송) AND 원수사=미결/빈값 → 제외
  - 계약상세상태=04(취소) AND 원수사=미결 → 제외

### 미유지 VIEW 조건 SQL pushdown
- `ContractMasterQdslRepository.searchOverdueLapsed()`에 WHERE 조건 추가:
  - `contractStatus IN ('C01','C06','C07','C08')`
  - `contractType NOT IN ('자동차','일반')` (NULL 포함)
  - `paymentCycle = '월납'`
  - `contractDetailStatus NOT IN ('05','07','08','09','10','11','14','16','17','18','19','20','21','22')` (NULL 포함)
  - `lastPaymentMonth` 또는 `contractDate` 비어있지 않을 것
- 청크 사이즈 500 → 2000 (VIEW 조건으로 결과셋 축소)

### enrichDtoList N+1 → 배치 조회 전환
- 기존: `convertedP1stYear=0`인 DTO마다 `findByInsuranceCompanyCodeAndPolicyNumber()` 개별 DB 조회
- 변경: 키 수집 → `findByKeysWithConvertedPremium(keys)` 1회 배치 조회 (500쌍 청크)

---

## Fiddler SAZ 검증 결과

### 신계약마감조회 (ContractNewList)

**조건**: 조직=메가라이프(루트), 보험사=전체, 계약구분=전체

| 월 | SAZ (MegaNet) | 리팩토링 전 | 현재 (반송필터+스냅샷) | 개선 |
|:---:|:---:|:---:|:---:|:---:|
| **1월** | 2,011 | 2,025 (+14) | **2,008 (-3)** | 14→3건 차이 |
| **2월** | 1,706 | 미측정 | **1,744 (+38)** | — |
| **3월** | 2,297 | 미측정 | **2,304 (+7)** | — |

MegaNet 실시간 서버(`mega.megafn.com:4050`) 직접 요청으로도 SAZ와 동일 건수 확인.

**보험사별 비교 (1월)**:

| 보험사 | MegaNet | 로컬 | 차이 |
|:---:|:---:|:---:|:---:|
| ISR101 교보생명 | 6 | 6 | ✅ |
| ISR103 동양생명 | 121 | 117 | -4 |
| ISR110 알리안츠 | 12 | 15 | +3 |
| ISR205 메리츠화재 | 311 | 309 | -2 |

### 잔여 차이 원인 분류

#### 1. 반송+미결 필터 (해결됨)
- 1월 기준 16건이 제외되어야 했음 → 필터 적용으로 해결
- ISR103(동양생명) 12건: 상세=06+원수사=미결 → 제외 완료
- ISR103 1건: 상세=04+원수사=미결 → 제외 완료
- ISR110 3건: 상세=06/04+원수사≠미결 → 아래 3번 참조

#### 2. 사원코드 스냅샷 매핑 차이 (미해결)
- **증상**: C01(정상)+상세01인 건이 로컬에는 있지만 MegaNet에 없음 (2월 19건)
- **원인**: 해당 월도 중에 퇴직/전출된 사원의 계약
- **예시**: M431998, M431496 — 1월 MegaNet에는 있지만 2월에는 없음
- **메커니즘**: SY_마감_사원마스터 스냅샷은 월초 기준이라 월 중 퇴직자가 아직 재직('F')으로 남아있음. MegaNet SP는 퇴직일자를 직접 확인하거나 사원마스터V(VIEW)의 더 엄격한 재직구분 조건을 사용하는 것으로 추정
- **영향**: 2월에 크게 나타남 (+19건), 1월/3월은 적음

#### 3. 계약상태 변경 시점 차이 (미해결)
- **증상**: 사원은 MegaNet에 있지만, 해당 계약만 없음 (2월 17건)
- **원인**: 계약일자 당시에는 정상이었지만, 이후 해약(C08)/실효(C07)/해지(C02)로 변경된 건
- **예시**: ISR102|105363589 — 상태=C08, 상세=03, 원수사=정상 → MegaNet에서 제외
- **메커니즘**: MegaNet SP 내부에서 계약상태가 변경된 건을 제외하는 로직이 있는 것으로 추정. 단, 모든 C08/C07을 제외하는 것은 아님 (MegaNet에 해약/실효 건도 포함되므로). SP의 JOIN 조건이나 상태변경일 기반 필터로 추정
- **참고**: MegaNet의 계약상태는 한글로 표시 (정상/반송/청약철회/해지) — 로컬 코드(C01~C09)와 매핑

#### 4. SAZ 누락건 (미해결)
- ISR103(동양생명) 4~5건, ISR205(메리츠화재) 2건이 SAZ에는 있지만 로컬에 없음
- 사원코드-점포 매핑 차이로 추정 (해당 사원이 로컬 스냅샷 BFS에서 누락)

### MegaNet 계약상태 한글 매핑 (SP 응답 분석)

| MegaNet 한글 | 로컬 코드 | 비고 |
|:---:|:---:|---|
| 정상 | C01, C08, C07 등 | SP가 코드→한글 변환, 대부분 '정상'으로 표시 |
| 반송 | C04 | 계약상세상태=06이면 '반송' |
| 청약철회 | C05 | |
| 해지 | C02, C09 | 소멸 포함 |

### MegaNet 응답 컬럼 (신계약마감)
```
모집사용인코드, 모집사원코드, 모집사원명, 수금사용인코드, 수금사원코드, 수금사원명,
보험사코드, 보험사명, 생손보구분, 증권번호, 계약자, 피보험자, 월납화보험료, 보험료,
환산보험료, 조정환산액, 계약상태, 계약상세상태, 계약일자, 납입방법, 납입회차,
최종납일, 최종월도, 상품명, 상품종류, 납입기간, 사업단명, 센터명, 상태변경일,
현재수금사용인코드
```

---

## 계약상태 업데이트 가능성 분석 (2026-05-13)

### 화면별 계약상태 응답 비교

| 화면 (TX_NAME) | 계약상태 형식 | 실효/유지 구분 |
|:---:|:---:|:---:|
| **신계약마감** (ContractList_new_s) | 한글 (정상/반송/청약철회/해지) | ❌ 해약/실효가 전부 "정상"으로 합쳐짐 |
| **계약현황(본사)** (ContractList_s) | 한글 (정상/해약/실효/반송/청약철회/해지/소멸) | ✅ 구분 가능 |
| **미유지** (OverdueORLapsedContract) | VIEW 동적 계산 (연체/실효예정/실효) | 수납상태만 (계약상태 아님) |

### 계약현황 API 한글→코드 매핑

SAZ 응답 분석 결과 (2022년 1월, 메가라이프 루트, 전체 2115건):

| MegaNet 한글 | 로컬 코드 | 건수 |
|:---:|:---:|:---:|
| 정상 | C01 | 1,095 |
| 해약 | C08 | 684 |
| 실효 | C07 | 215 |
| 반송 | C04 | 49 |
| 청약철회 | C05 | 43 |
| 해지 | C02 | 22 |
| 소멸 | C09 | 7 |

### 계약마스터 상태 업데이트 방법

1. **계약현황 API** (`ContractList_s`)를 MegaNet 서버에 요청
2. 응답의 `계약상태` 한글을 코드로 역매핑
3. 로컬 계약마스터의 `계약상태` 컬럼 UPDATE
4. PK: `보험사코드 + 증권번호`

**주의사항**:
- 계약현황 API도 SP가 JOIN한 결과이므로 계약마스터 원본 테이블 전체가 아님
- 날짜 범위 + 조직 필터가 필수 → 전체 데이터를 받으려면 월도별 반복 호출 필요
- `계약상태_원수사`, `계약상세상태` 등 다른 상태 컬럼은 한글로 변환되어 오므로 코드 역매핑 정확도 확인 필요

---

## 기타 API 검증 (2026-05-12)

스냅샷 전환 전후 비교 (storeCode=루트, 2022년 1월):

| API | Employee 덤프 | 최신 스냅샷(202604) | 변화 원인 |
|:---:|:---:|:---:|---|
| 계약현황 | 2,076 | 측정 필요 | — |
| 계약현황GA | 2,042 | 2,042 | 동일 (날짜 기준 스냅샷 우선) |
| 신계약마감 | 2,025 | 2,008 | 반송필터 적용 |
| 미유지 | 317,669 | 278,047 | 퇴직 사원 계약 제외 |
| 쉐어현황 | 10,672 | 8,147 | 퇴직 사원 쉐어 제외 |
| 확인서출력 | 147 | 147 | 동일 |
| 유지율 | 5,557 | 5,557 | 동일 (calculationMonth 기준) |
| 유지율(고액) | 130 | 130 | 동일 |

---

## fiddler_필터변경 SAZ 기반 정합성 검증 (2026-05-17)

### 검증 방법
- `fiddler_필터변경/2_계약관리(필터변경)/` SAZ 파일에서 필터 조건 ��출
- 동일 필터로 localhost:8080 API 호출하��� 건수/PK 비교
- MegaNet 직접 요청 시도 (서버 응답 없어 SAZ 데이터��� 사용)

### 우선순위 A 결과

| 화면 | SAZ 건수 | 로컬 건수 | 차이 | 원인 | 조치 |
|:---:|:---:|:---:|:---:|:---:|:---:|
| 미유지(연체,실효) | 1 | 21 | +20 | 데이터 신선도(최종납입월도 업데이트) | 코드 버그 수정 (사원코드→수금사원코드) |
| 유지율(고액) ISR100 | 48 (24 FP+24 요약행) | 24 | — | 개인 FP 24건 완전일치, 요약행은 프론트 집계 | 기능 미구현(요약행 생성) |
| 계약등록(사업단) narrow | 22 | 22 | 0 | 완전 일치 | — |
| 유지율(확정) ISR101 | 41 (32 FP+9 요약행) | 32 | — | 개인 FP 32건 완전일치, 요약행은 프론트 집계 | Google Sheet 확인: "FP사원코드32명 완전일치" |

### 우선순위 B 결과

| 화면 | SAZ 건수 | 로컬 건수 | 차이 | 원인 | 조치 |
|:---:|:---:|:---:|:---:|:---:|:---:|
| 수금계약조회 ISR101+202201 | 626 | 627 | +1 | 데이터 신선도 (1건 차이) | 24개 컬럼 매핑 완전 일치 확인 |
| 신계약마감 ISR101+장기+정상+6개월 | 36 | 39→35 (수정후) | -1 | contractStatus 미적용 ���그 수정 | **코드 수정**: searchNewContractClosing에 contractStatus 추가 |

### 우선순위 C 결과

| 화면 | SAZ 건수 | 로컬 건수 | 차이 | 원인 |
|:---:|:---:|:---:|:---:|:---:|
| 계약현황(본사) ISR101+장기+정상+수금정상+재직 | 21 | 22 | +1 | 수금사원재직구분 ���터 미구현 |
| 계약현황 사업단(조직) 동일 필터 | 19 | 22 | +3 | 수금사원재직구분 필터 미구현 (동일 원인) |

### 수정된 코드

#### 1. ContractMasterQdslRepository.java �� 미유지 사원코드 필터 방향 수정
- **line 171**: `checkRecruitEmployeeCode(employeeCode)` → `checkCollectionEmployeeCode(employeeCode)`
- 사유: MegaNet의 `@사원코드` 파라미터는 수금사원코드 기준 필터

#### 2. ContractMasterQdslRepository.java — 신계약마감 contractStatus 누락 수정
- `searchNewContractClosing()` ��라미터에 `String contractStatus` 추가
- base 빌더에 `.and(checkContractStatus(contractStatus))` 추가
- 사유: Controller→Service 경로에서 contractStatus가 전달되지만 Repository 쿼리에 적용 안 됨

#### 3. ContractClosingService.java — 호출부 수정
- `contractMasterQdslRepository.searchNewContractClosing(...)` 호출에 `contractStatus` 인자 추가

### 미구현 사항 (향후 작업)

1. **수금사원재직구분 필���**: 계약현황(본사/사업단) API에서 수금사원의 퇴직 여부로 필터링
   - SyClosingEmployeeMaster에서 해당 사원의 resignedYn='T' 체크 필요
   - 영향 화면: 계약현황(본사), 계약현황 본사(조직), 계약현황 사업단(조직)
   - 차이: 1~3건 수준

2. **유지율 요약행 생성**: 전체합계/사업단합���/본부합계/지점합계 행을 서버 또는 프론트에서 생성
   - 영향 화면: 유지율(확정), 유지율(고액)
   - Google Sheet: "요약행은 프론트집계" 확인됨 → 프론트엔드에서 구현 예정

---

## 조직필터 캐시 전환 + MegaNet 검증 (2026-05-20)

### 변경 내용: 과거 스냅샷 → 202604 캐시 전용

모든 조직필터를 `closingDataCacheService.getOrgEmployeeCodes(storeCode, true)` (인메모리 캐시, includeRetired=true)로 통일.
과거 월도별 스냅샷 DB 조회 제거 → DB 라운드트립 0회.

**변경 파일**:
| 파일 | 변경 메서드 | 이전 방식 |
|---|---|---|
| ContractService.java | getOrgEmpCodes() | 스냅샷 + 폴백 + 수금이관 merge |
| ContractService.java | 유지율(확정) | getOrgEmployeeCodesForMonth() |
| ContractService.java | 유지율(고액) | getOrgEmployeeCodesForMonth() |
| ContractService.java | 확인서비교 | getSnapshotEmpCodes() |
| ContractClosingService.java | searchNewContractClosing() | getSnapshotEmpCodesRange() + 폴백 |
| CollectionService.java | getCollectionOrgEmpCodes() | 스냅샷 + current merge |

**근거**: SY_마감_사원마스터는 누적 구조 — 202604 월도에 역대 전체 사원 38,307명 포함 (재직 6,800 + 퇴직 31,507). 과거 어떤 월도의 사원이든 202604에 전부 포함되어 있으므로 과거 조회 불필요.

### MegaNet 검증: 계약현황(본사) 20220101~20220630

| 구분 | 건수 |
|---|---|
| MegaNet (mega.megafn.com:4050) | 13,371 |
| 로컬 (캐시 전환 후) | 13,378 |
| 공통 PK | 13,360 |
| 로컬만 (초과) | 18 |
| MegaNet만 (부족) | 11 |
| 차이 | +7 |

### 로컬 초과 18건 원인: 원수사 빈값 필터 범위 부족

**100% `계약상태_원수사(contractStatusInsurer)`가 NULL/빈값**.

| 계약상태 | 계약상세상태 | 건수 |
|---|---|---|
| C08 (반송) | 03 (취소) | 9 |
| C02 (실효) | 04 (청약철회) | 6 |
| C04 (해약) | 02 (불완전판매) | 2 |
| C05 (기타) | 05 (기타) | 1 |

현재 코드는 상세상태='01'(미결) 또는 '06'(반송)일 때만 원수사 빈값을 제외.
**MegaNet은 원수사가 빈값이면 상세상태와 무관하게 전부 제외**.

→ **수정 제안**: contractStatusInsurer 빈값 레코드를 상세상태 관계없이 전부 제외

### MegaNet 초과 11건 원인: DB 동기화 차이 (코드 수정 불가)

- **8건**: 수금이관으로 사원코드 변경 (DB 덤프 이후)
- **3건**: DB 덤프 이후 신규 등록된 계약 (로컬 DB에 미존재)

### 여러 기간 교차 검증

| 기간 | Local | MegaNet | 차이 | 로컬초과 | MegaNet초과 |
|---|---|---|---|---|---|
| 2022.01 | 2,116 | 2,116 | 0 | 2 | 2 |
| 2022 Q1 | 6,304 | 6,304 | 0 | 7 | 7 |
| 2022 H1 | 13,378 | 13,371 | +7 | 18 | 11 |
| 2023 전체 | 35,493 | 35,502 | -9 | 17 | 26 |
| 2024 전체 | 39,016 | 39,033 | -17 | 27 | 44 |

로컬초과는 항상 원수사 빈값 패턴, MegaNet초과는 시간 경과에 따라 증가 (DB 덤프 이후 데이터 변경 누적).
