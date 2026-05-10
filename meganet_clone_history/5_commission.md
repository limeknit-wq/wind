# 수수료 모듈 (module-5-commission) 검증 기록

## 이전자금명세서 (2026-05-10)

### 참조 자료
- **SAZ**: `fiddler/4_수수료/0_수입수수료/0_수입수수료 등록/0_이전자금명세서/...202201.saz`
- **PNG**: 동일 경로 `.png`
- **TXT**: 동일 경로 `.txt` — `항목명(클릭=>상세) 금액` 2열
- **블루프린트**: `Pay__FPMonthlyReport.md` (참고용 — 실제 화면은 PayJungSanF 정산 화면)

### SAZ 분석
- TX_NAME: `pay:PayJungSanF_s` (Session 5)
- EXEC_CNT: 15 (15개 정산 항목 행)
- 필터 조건: 조직=메가라이프, 업적년월=202201

### SAZ 정산 금액 (ground truth)
| 항목 | 금액 |
|------|------|
| ① 수입수수료 | 1,473,996,630 |
| ② 분담금 반영 | -7,900,000 |
| ③ 분담금 미반영 | -83,588,585 |
| ④ 과표액 합계 | 1,382,508,045 |
| ⑤ 세액 | 45,622,760 |
| ⑥ (기)공제 세액 | 0 |
| ⑦ 세후지급액 | 1,336,885,285 |
| ⑧ (기)지급정산금 | 56,614,925 |
| ⑨ 최종세후지급액 | 1,280,270,360 |
| ⑩ 세후공제액 | 44,463,086 |
| ⑪ 최종지급액 | 1,235,807,274 |

### 프론트 수정
- `SelectFilter` → `MonthFilter` 변경 (업적년월 — YYYY-MM 입력+달력)
- 라벨 "지급정회" → "지급제외" (스크린샷 기준)
- 빠른버튼(당월/전월/전전월) 배치를 업적년월과 같은 행으로 이동
- `generateYearMonthOptions` import 제거 (불필요)
- `getMonthValue` 헬퍼 함수 제거 → `handleMonthQuick` 내부에서 YYYY-MM 직접 생성

### 백엔드 수정
- **Controller** (`TransferFundStatementController.java`): `/monthly` 엔드포인트에 `storeCode` @RequestParam 추가
- **Service** (`TransferFundStatementService.java`):
  - `OrgFilterService` 의존성 추가
  - `findMonthlySettlement()` 메서드에 `storeCode` 파라미터 추가
  - storeCode 있으면 OrgFilterService로 사원코드 해석 후 필터링

### 수정 파일 목록
1. `megalife-front/src/pages/user/5_commission/0_income/0_TransferFundStatement.tsx`
2. `module-5-commission/.../controller/TransferFundStatementController.java`
3. `module-5-commission/.../service/TransferFundStatementService.java`

### 상태: 프론트필터+백엔드파라미터 동기화 완료
- RDS 연결 필요 시 실데이터 검증 가능 (SAZ 대비 금액 비교)
- 현재 정산 로직은 CommissionSummaryEmployee 합산 방식 (MegaNet은 SP `PayJungSanF_s` 사용)
