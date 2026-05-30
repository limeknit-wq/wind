# 수수료 OV 정률 자동화 — 테스트 계획

## 목표

현재 수작업 5건의 OV 산출을 SP(TEST_P_수수료상세_사원_CJLIFE)에 통합하여,
**파일1(전체)만 업로드해도 파일3(수작업대상 제거) + 수작업OV와 동일한 결과**가 나오게 한다.

```
전 (현재 수작업):
  파일3(174,572건) + 예외처리(3,325건) + 유지수수료원본(5,282건) → 현재SP → 결과A

후 (자동화):
  파일1(175,229건) + 예외처리(3,325건) + 순수유지수수료(5,059건) → 수정SP → 결과B

결과A == 결과B 이면 성공
```

## 파일 관계 정리

### 계약건별현황 1 → 2 → 3

| 파일 | 건수 | 차이 | 용도 |
|------|------|------|------|
| _1 | 175,229 | 전체 (수작업대상 포함) | 1차 업로드 (수기대상 파악용) |
| _2 | 174,572 | _1에서 533건 삭제 | 수기대상 제거 후 재업로드 |
| _3 | 174,572 | _2와 완전 동일 | 최종 확정본 |

### 삭제된 533건 (21명)

| 분류 | 사원 | 건수 | 소재 |
|------|------|------|------|
| 직영(청주) | 고춘국(157), 임은옥(177), 신현숙1(27), 이정아(10) | 371건 | 유지수수료 184건 매칭 |
| 메가테크 관련 | 김진희(37), 유경용(17), 박시현(11), 나준건(11), 민경호(7), 김여림(5), 조재경(3), 채병준(2), 최승권(1), 이연수(1), 이영란1(1) | 96건 | 유지수수료 매칭 |
| 원탑(양산) | 강영민(2) | 2건 | 유지수수료 매칭 |
| 메가테크 해촉자 | 염미례(30), 민지연(23), 윤수현(2), 이은비(1) | 56건 | 메가테크 기유지수수료업로드에 존재 |
| AIG 철회 | 노성열(8) | 8건 | 예외처리에만 존재 (수작업OV 무관) |

### 유지수수료 원본 vs 순수유지수수료

| 항목 | 건수 |
|------|------|
| 유지수수료 원본 | 5,282건 |
| 수작업 OV 대상 제거 | -223건 (16명) |
| **순수 유지수수료** | **5,059건** |
| 파일 | `메가라이프_유지수수료업로드_2602_순수유지수수료.xlsx` |

---

## Phase 1: 기준값 확보 (결과A — 현재 수작업 방식)

```bash
# 1. TEST 테이블 전체 비우기
DELETE FROM TEST_수수료계약업로드_수입
DELETE FROM TEST_Pay_수수료_예외처리2
DELETE FROM TEST_수수료기유지지급액업로드
DELETE FROM TEST_수수료상세_사원
DELETE FROM TEST_수수료집계_사원

# 2. 계약건별현황_3 업로드 (신규) → 174,572건
POST /api/v1/commission/regulation/contract-upload/upload
  file=메가라이프_계약건별현황_2602(업로드용)_3.xlsx, applyMonth=202602, uploadType=신규

# 3. 예외처리_1~7 업로드
POST /api/v1/commission/regulation/exception-upload/upload × 7회
  file=메가라이프_예외처리_2602(업로드용)_{1~7}.xlsx, applyMonth=202602, exceptionType=지급

# 4. 유지수수료 원본 업로드 (수작업OV 포함) → 5,282건
POST /api/v1/commission/regulation/maintenance-upload/upload
  file=메가라이프_유지수수료업로드_2602(업로드용)_1.xlsx, applyMonth=202602, uploadType=신규

# 5. SP 실행
POST /api/v1/commission/regulation/commission-calc/execute
  closingDate=202602, headquartersCode=0000000010, registrar=M432164

# 6. 결과A 저장
SELECT 사원코드, 지급수수료, 환수수수료, 기타지급세전, 기타공제세전, 세전지급액, 소득세, 세후지급액, 실지급액
FROM TEST_수수료집계_사원 WHERE 업적년월='202602'
→ CSV로 저장: 결과A_수수료집계.csv
```

### 결과A에서 특히 확인할 사원 (수작업 대상)

| 사원코드 | 사원명 | 확인 포인트 |
|---------|--------|-----------|
| M431805 | 고춘국 | 직영(청주) — 시기별 OV 수령자 변경 |
| M432512 | 신현숙1 | 직영(청주) |
| M432658 | 이정아 | 직영(청주) |
| M430045 | 임은옥 | 직영(청주) |
| M432586 | 강영민 | 원탑(양산) — 환산보험료 × 보험사별% |
| M432587 | 김은빈 | 원탑(양산) |
| M432588 | 우혜영 | 원탑(양산) |
| M432664 | 채병준 | 메가테크 — FC지급액 × 15% |
| M432663 | 김진희 | 메가테크 관련 |
| M432670 | 유경용 | 메가테크 관련 |
| M432533 | 김진환 | 원탑 OV 수령자 (지사장) |
| M430468 | 우부영 | 직영(청주) OV 수령자 |
| M432432 | 노성열 | AIG 철회 — OV 무관, 수수료 차이 있을 수 있음 |

---

## Phase 2: SP 수정

### 2-1. TEST_P_수수료상세_사원_CJLIFE 수정 항목

**#임시_계약마스터에 컬럼 5개 추가**:
```sql
,OV산출방식       VARCHAR(10) DEFAULT '차감'
,정률OV수령자직책 VARCHAR(10) COLLATE DATABASE_DEFAULT
,정률OV수령자코드 VARCHAR(15) COLLATE DATABASE_DEFAULT
,정률OV비율       NUMERIC(5,2) DEFAULT 0
,정률OV기준       VARCHAR(10) COLLATE DATABASE_DEFAULT
```

**Step 1.5 추가 (Step 1 뒤, Step 2 앞)**:
```sql
-- OV_정률규정 매칭
UPDATE a
SET    OV산출방식 = '정률',
       정률OV수령자직책 = r.OV수령자직책,
       정률OV수령자코드 = r.OV수령자코드,
       정률OV비율 = r.OV비율,
       정률OV기준 = r.OV기준
FROM   #임시_계약마스터 a
       INNER JOIN TEST_OV_정률규정 r
         ON a.지점코드 = r.지점코드
         AND (r.FC코드 IS NULL OR a.수금사원코드 = r.FC코드)
         AND (r.보험사코드 IS NULL OR a.보험사코드 = r.보험사코드)
         AND a.계약일자 >= r.시작일
         AND a.계약일자 <= r.종료일
```

**Step 2 수정**: 팀장/지점장/본부장 지급율 산출에 `WHERE OV산출방식 = '차감'` 추가
- FC 본인 지급율은 분기 없음 (정률 대상이어도 FC 수수료는 동일 계산)

**Step 3 수정**: 차감 OV 금액 계산에 `WHERE OV산출방식 = '차감'` 추가

**Step 3.5 추가 (Step 3 뒤, Step 4 앞)**:
```sql
-- 정률 OV 수령자 결정 + 금액 계산
UPDATE a
SET    팀장코드 = CASE
         WHEN 정률OV수령자직책 = '팀장'   THEN (SELECT TOP 1 사원코드 FROM #임시_사원마스터 WHERE ... AND 직급명='팀장')
         WHEN 정률OV수령자직책 = '지점장' THEN (SELECT TOP 1 사원코드 FROM #임시_사원마스터 WHERE ... AND 직급명='지점장')
         WHEN 정률OV수령자직책 = '본부장' THEN (SELECT TOP 1 사원코드 FROM #임시_사원마스터 WHERE ... AND 직급명='본부장')
         ELSE 정률OV수령자코드
       END,
       팀장금액 = CASE 정률OV기준
         WHEN 'FC지급액'   THEN (초회수수료금액 + 유지수수료금액) * 정률OV비율 / 100.0
         WHEN '환산보험료'  THEN 환산보험료 * 정률OV비율 / 100.0
         WHEN '수입금액'   THEN 수입수수료 * 정률OV비율 / 100.0
       END,
       팀장기본지급율 = 정률OV비율,
       지점장코드 = '', 지점장금액 = 0,
       본부장코드 = '', 본부장금액 = 0
FROM   #임시_계약마스터 a
WHERE  OV산출방식 = '정률'
```

### 2-2. SP 수정 전 백업

```sql
-- 원본 SP 백업
EXEC sp_rename 'TEST_P_수수료상세_사원_CJLIFE', 'TEST_P_수수료상세_사원_CJLIFE_BACKUP_20260530'
-- 수정본 생성
CREATE PROCEDURE TEST_P_수수료상세_사원_CJLIFE ...
```

---

## Phase 3: 수정 SP로 테스트 (결과B)

```bash
# 1. TEST 테이블 전체 비우기

# 2. 계약건별현황_1 업로드 (신규) → 175,229건 (수작업대상 포함된 전체 데이터)
POST /api/v1/commission/regulation/contract-upload/upload
  file=메가라이프_계약건별현황_2602(업로드용)_1.xlsx, applyMonth=202602, uploadType=신규

# 3. 예외처리_1~7 업로드 (동일)

# 4. 순수유지수수료 업로드 (수작업OV 제외) → 5,059건
POST /api/v1/commission/regulation/maintenance-upload/upload
  file=메가라이프_유지수수료업로드_2602_순수유지수수료.xlsx, applyMonth=202602, uploadType=신규

# 5. 수정 SP 실행 (OV_정률규정 참조하여 자동 산출)
POST /api/v1/commission/regulation/commission-calc/execute
  closingDate=202602, headquartersCode=0000000010, registrar=M432164

# 6. 결과B 저장
→ CSV로 저장: 결과B_수수료집계.csv
```

### 전(파일3) vs 후(파일1)의 핵심 차이

파일1에는 파일3 대비 **533건이 추가**로 포함됨:
- 수작업 OV 대상 525건 → **수정SP가 OV_정률규정으로 자동 처리**해야 함
- 노성열 AIG 철회 8건 → **수정SP가 정상 처리** (차이 나면 그때 원인 파악)

---

## Phase 4: 결과 비교

### 4-1. 전체 비교

```python
# 결과A vs 결과B
# 비교 기준: 사원코드별 지급수수료, 환수수수료, 실지급액

# 기대 결과:
# - 전체 사원수 동일 (677명)
# - 수작업 대상 외 사원: 차이 0원
# - 수작업 대상 사원: 차이 = 수작업 엑셀의 OV 금액과 일치
```

### 4-2. 수작업 대상 사원별 검증

| 검증 항목 | 기대 결과 |
|----------|----------|
| 메가테크 FC들 | 결과A(유지수수료에서 OV 반영) = 결과B(SP에서 15% OV 자동 산출) |
| 광주 FC들 | 결과A = 결과B (1% OV 자동 산출) |
| 원탑(양산) FC들 | 결과A = 결과B (보험사별% OV 자동 산출) |
| 직영(청주) 4명 | 결과A = 결과B (시기별 수령자 분기 + 95% OV) |
| 메가중부 FC들 | 결과A = 결과B (시기별 10%/1% OV) |
| OV 수령자들 (김진환, 우부영 등) | 수령 OV 합계 동일 |
| 노성열 | 파일1에 AIG 철회 8건 추가로 포함 → **차이 발생 가능** |

### 4-3. 노성열 AIG 철회 8건

파일1에는 노성열의 AIG 철회 8건(-610만원)이 포함되어 있으나 파일3에서는 삭제됨.
OV 정률 대상이 아닌 별개 건. 수정SP가 정상 처리하면 결과A와 차이가 발생할 수 있음.
차이 나면 그때 원인 파악하여 대응.

---

## Phase 5: 검증 자동화 스크립트

```python
# 비교 스크립트 (python3 + pymssql)
# 1. 결과A 조회 (Phase 1 완료 후)
# 2. 결과B 조회 (Phase 3 완료 후)
# 3. 사원코드별 JOIN → 차이 계산
# 4. 차이 있는 사원 목록 출력
# 5. 차이 금액 vs 수작업 엑셀 OV 금액 대조
```

---

## 성공 기준

1. **전체 사원수 동일** (677명)
2. **수작업 대상 외 사원**: 지급수수료/실지급액 차이 **0원**
3. **수작업 대상 사원**: OV 금액이 수작업 엑셀 결과와 **±1원 이내** (반올림 차이 허용)
4. **OV 수령자**: 수령 OV 합계가 기존과 동일
5. **노성열**: 차이 원인 명확히 설명 가능

## 관련 파일

| 파일 | 경로 |
|------|------|
| 분석 문서 | `meganet_clone_history/5_2_commision.md` |
| SP 원본 | RDS `TEST_P_수수료상세_사원_CJLIFE` |
| OV 규정 테이블 | RDS `TEST_OV_정률규정` (9건) |
| Entity | `module-0-common/.../testEntity/TestOvFlatRateRule.java` |
| Repository | `TestOvFlatRateRuleRepository.java` |
| 순수유지수수료 | `docs/수수료/14.업로드/메가라이프_유지수수료업로드_2602_순수유지수수료.xlsx` |
| 수작업 엑셀 | `docs/수수료/15.기타평가(수작업)/*.xlsx` (5개) |
| 수수료작업과정 | `docs/수수료/260320 수수료작업과정.xlsx` (행21~33) |
