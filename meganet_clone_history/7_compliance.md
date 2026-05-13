# 준법감시 (module-7-compliance) 구현 기록

## 검증 결과 요약 (2026-05-14 최종 업데이트)

### ✅ 완전 일치 (16개)

| 화면 | SAZ EXEC_CNT | Local | 엔드포인트 | 비고 |
|------|-------------|-------|-----------|------|
| VOC 민원현황 | 50 | 50 | `/complaints/insurance-company` | 리스크_보험사VOC민원 |
| VOC 비매칭 | 4 | 4 | `/complaints/insurance-company?unmatchedOnly=true` | 매칭여부='N' |
| 불완전판매현황 | 32 | 32 | `/complaints/imperfect-sales` | 리스크_불완전판매 |
| 불완전판매통계 | 32 | 32 | `/complaints/imperfect-sales/stats` | 동일 데이터소스 |
| RMS 가중치설정 | 12 | 12 | `/rms/weights?clCode=MRM001` | SY_HRCODE 테이블 |
| RMS 결과조회 | 405 | 405 | `/rms/results?applyMonth=202201` | RMS_산출결과 |
| 비가동자 | 61 | 61 | `/monitoring/inactive-agents?baseMonth=202201` | 리스크_비가동자 |
| 동일계약자분산(설계사별) | 476 | 476 | `/monitoring/duplicate-contracts?baseMonth=202312` | baseMonth=202312! |
| 계약다건설계사 | 2 | 2 | `/monitoring/contract-multi?baseMonth=202201` | 리스크_계약다건설계사_당월 |
| 자기계약 | 337 | 337 | `/monitoring/self-contracts?baseMonth=202201` | 리스크_자기계약_당월 |
| 모집자수금자상이 | 8 | 8 | `/generic/recruiter-collector-diff?baseMonth=202201&insuranceCompanyCode=ISR101` | ISR101(교보생명) 필터 |
| 기관제재등록관리 | 17 | 17 | `/sanctions?startDate=20220101&endDate=20220630` | 리스크_기관제재등록관리 |
| 현장점검이력관리 | 4 | 4 | `/generic/field-inspection-history` | 리스크_현장점검이력관리 |
| 현장점검통계 | 4 | 4 | `/generic/field-inspection-history` | 동일 엔드포인트 |
| 월말월초집중계약(신계약) | 25 | 25 | `/monitoring/month-end-concentrated?category=신계약` | category 필터 필수 |
| RMS 가중치 코드목록 | 11 | 11 | `/rms/weight-codes` | MRM 드롭다운 |

### ⚠️ 근사 일치 (1개)

| 화면 | SAZ | Local | 엔드포인트 | 비고 |
|------|-----|-------|-----------|------|
| RMS 사업단별분포 | 5918 | 5917 | `/rms/bu-distribution?applyMonth=202201` | 17개 BU 중 16개 완전일치, 인슈에셋만 1명 차이 |

### ⚠️ 구조적 차이 (1개)

| 화면 | SAZ | Local | 엔드포인트 | 비고 |
|------|-----|-------|-----------|------|
| 조직별잔존리스크 | 4199 (계층형 트리) | 5918 (플랫) | `/rms/org-residual-risk?applyMonth=202201` | SAZ=53BU+206본부+803지점+3133사원, Local=전체사원 |

### ⚠️ 데이터 빈티지/SP 차이 (4개)

| 화면 | SAZ | Local | 상태 | 원인 |
|------|-----|-------|------|------|
| 민원관리 | 4 | 577 | ⚠️ | DB덤프 전체이력 vs 운영서버 활성건 |
| 유지율상세 | 680 | 23,062* | ⚠️ 월도불일치 | SAZ 202201, DB에 202103만 존재 |
| 연체율 | 1,461 | 0 | ⚠️ | 리스크_미유지율 테이블 비어있음 |
| 동일계약자분산(계약자별) | 1,535 | 0 | ⚠️ | SP 동적 생성 데이터, DB에 미존재 |

### ❌ 데이터 없음 (1개)

| 화면 | SAZ | Local | 상태 | 원인 |
|------|-----|-------|------|------|
| 교육과정이수현황 | 3+44 | 0 | ❌ | 리스크_교육과정이수현황 테이블 비어있음 |

---

## SAZ 필터 조건 (storeCode 주의!)

- **storeCode = `0000000010`** (이전에 `0000000009`로 잘못 사용했었음)
  - `0000000010`이 메가라이프 전체 조직의 root storeCode
  - `0000000009`는 다른 코드 (결과 0건)
- 날짜 범위: 20220101~20220630
- **동일계약자분산 SAZ는 baseMonth=202312 사용!** (다른 화면은 대부분 202201)

## 2026-05-14 세션 추가 작업 내역

### RMS 사업단별분포 FC 카운트 수정
- **이전**: 퇴직자 필터(resignedYn='Y'/'T') + 공문제외 필터 적용 → 5767 (SAZ와 849 차이)
- **수정**: MegaNet SP는 퇴직 여부 무관하게 전체 포함 → 필터 제거
- **결과**: 5917 vs SAZ 5918 (1명 차이, 인슈에셋 BU에서 발생)
- 16/17 BU 완전 일치, 등급별 분포도 1-3명 차이 (평가 임계값 차이 추정)

### 전체 컴플라이언스 SAZ 대조 완료
- Sales Monitoring (6개 화면), 점검관리 (2개), 제재현황 (2개), RMS (4개) 모두 검증
- 세부 결과는 위 요약 표 참조

### SAZ별 TX_NAME / SQL_ID 정리

| 화면 | TX_NAME / SQL_ID | 비고 |
|------|-----------------|------|
| RMS 결과조회 | risk:RMSResultF_s | 28개 컬럼 |
| RMS 가중치설정 | risk:RMSRisk_SetWeightF_s | SY_HRCODE 테이블 |
| RMS 사업단별분포 | risk:RMSGrpDistF_s | 10개 컬럼 |
| RMS 조직별잔존리스크 | risk:RMSExtantRiskF_s | 21개 컬럼, 계층형 |
| 비가동자 | risk:NonOperator_s | 26개 컬럼 |
| 동일계약자분산 | risk:DispersalContract_s1 | 3개 그리드 |
| 월말월초집중계약 | risk:MonthCentralContract_s | 25개 컬럼, 2개 카테고리 |
| 모집자수금자상이 | risk:MojipSugeumContract_s | 23개 컬럼 |
| 계약다건설계사 | risk:ManyContract_s | 27개 컬럼 |
| 자기계약 | risk:ManyArchitect_s | 27개 컬럼 |
| 유지율상세 | risk:RetentionRateDetail_s | 95개 컬럼 (피벗) |
| 연체율 | risk:DelinquencyRate_s | 43개 컬럼 (피벗) |
| 현장점검이력/통계 | P_RiskContractCheckListRank_s | 저장프로시저 |
| 기관제재등록관리 | risk:SanctionsHis_s | 17개 컬럼 |
| 메가제재등록관리 | P_RISK_FPSanctionsHis_s | 저장프로시저 |

---

## VOC 테이블 교체 (핵심 변경)

### 문제
- 기존 구현: `리스크_보험사민원` (RiskInsuranceCompanyComplaint) 사용
  - PK: (수금_사원코드, 일련번호) — 구형 사원코드 포맷 ("000018")
  - 데이터: 281건 (2016~2019년만), 2022년 데이터 없음
  - 필드 구조가 블루프린트(VOCHistoryPgm_NEW)와 불일치

### 해결
- 올바른 테이블: `리스크_보험사VOC민원` (RiskInsuranceCompanyVOCComplaint)
  - PK: 접수번호 (Integer) — 단순 PK
  - 관련사원코드: M4xxxxx 포맷 (현행 사원코드와 일치)
  - 데이터: 11,370건 (2022년 데이터 포함)
  - 블루프린트 Risk__VOCHistoryPgm_NEW.md의 ds_list 컬럼과 정확히 일치

### 변경 파일
1. `RiskInsuranceCompanyVOCComplaintRepository.java` (신규 생성)
2. `ComplaintService.java` — searchVOCComplaints() 메서드 추가, 신규 테이블 사용
3. `ComplaintController.java` — unmatchedOnly 파라미터 추가
4. `ResponseInsuranceCompanyComplaintPage.java` — content 타입 Map으로 변경

### 비매칭 탭 구현
- `unmatchedOnly=true` 파라미터로 비매칭 레코드 필터
- 비매칭 레코드는 관련사원코드=NULL → org 필터 skip (storeCode 무시)
- 매칭여부='N'인 레코드만 반환

## OrgFilterService directStore 추가

### 문제
- OrganizationService.resolveEmployeeCodesByStoreCode()가 점포코드만 검색
- 15,577명의 사원이 점포코드 빈값 + 직상점포에 유효값 보유
- 불완전판매 6건 → 32건 누락

### 해결
- OrganizationService에 findByDirectStoreIn() 쿼리 추가
- 점포코드 + 직상점포 양쪽에서 사원 검색
- 불완전판매 32건 완전일치 달성

## 민원관리 데이터 빈티지 차이 분석

- SAZ 4건: 접수번호 2256(2023.10), 2374(2023.12), 3741(2026.04), 3767(2026.05)
- 로컬 DB: 접수번호 2256, 2374 존재 / 3741, 3767 미존재 (덤프 이후 데이터)
- 로컬 577건은 전체 이력 (2020~2024), SAZ 4건은 활성 건만
- MegaNet SP가 등록자사업단코드, 로그인사원코드 등 추가 필터 적용 추정

## RMS 사업단별분포 주의사항

- MegaNet SP(`RMSGrpDistF_s`)는 **퇴직 여부와 무관하게** 모든 RMS 산출 사원을 포함
- resignedYn 필터, 공문제외 필터 적용하면 안됨 (적용 시 5767, 미적용 시 5917)
- evaluationGrade=null/empty만 제외 (등급 미산출 건)

## 조직별잔존리스크 구조 차이 분석

- SAZ 4199행 = 계층형 트리 (53 BU + 206 본부 + 803 지점 + 3133 사원)
- Local 5918행 = 플랫 사원 리스트 (전체 RMS 산출 사원)
- SAZ는 3133 사원만 포함 (5918과 2785 차이) — SP 내부 필터 로직 미해독
- 현재 구현: 플랫 리스트로 제공, 프론트에서 계층 구조 렌더링 시 별도 처리 필요

## 관련 테이블 정리

| 테이블명 | 엔티티 | 용도 | 데이터량 |
|---------|--------|------|---------|
| 리스크_보험사VOC민원 | RiskInsuranceCompanyVOCComplaint | ✅ VOC 민원현황/비매칭 | 11,370 |
| 리스크_보험사VOC민원_비매칭 | RiskInsuranceCompanyVOCComplaintBMCh | 비매칭 별도 테이블 (미사용) | 미확인 |
| 리스크_보험사민원 | RiskInsuranceCompanyComplaint | ❌ 구형 VOC (사용 안 함) | 281 |
| 리스크_VOC민원 | RiskVOCComplaint | 또 다른 구형 VOC | 미확인 |
| 리스크_민원관리 | RiskComplaintManagement | 민원관리 | 3,640+ |
| 리스크_불완전판매 | RiskImperfectSales | 불완전판매현황/통계 | 1,185 |
| RMS_산출결과 | RmsSChResult | RMS 결과/분포/잔존리스크 | 5,918 (202201) |
| SY_HRCODE | SyHRCODE | RMS 가중치설정 | MRM 코드 12건 |
| 리스크_동일계약자_통계 | RiskDuplicateContractStatistics | 동일계약자분산 | 1,027,019 |
| 리스크_비가동자 | RiskInactiveAgent | 비가동자 | - |
| 리스크_계약다건설계사_당월 | RiskContractDGSGSCurrentMonth | 계약다건설계사 | - |
| 리스크_자기계약_당월 | RiskSelfContractCurrentMonth | 자기계약 | - |
| 리스크_월말월초집중계약 | RiskOMOChJJContract | 월말월초집중계약 | 91 (202201) |
| 리스크_기관제재등록관리 | RiskGGSanctionRegistrationManagement | 기관제재 | - |
| 리스크_현장점검이력관리 | RiskHJJGHistory | 현장점검이력/통계 | - |
| 리스크_미유지율_상세 | RiskOChRateDetail | 유지율상세 | 897,385 |
| 리스크_미유지율 | RiskOChRate | 연체율 | 0 (비어있음) |
