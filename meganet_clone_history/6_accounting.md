# 경리회계 (module-6-accounting) 검증 기록

## 필터 수정 완료 (2026-05-19)

### P0: HoldPerson holdType vs seizureType 파라미터 불일치 수정
- **문제**: 프론트는 `holdType`, 백엔드 Controller는 `seizureType`으로 수신 → 필터 미작동
- **수정**: Controller에 `@RequestParam(name = "holdType")` alias 추가
- **수정 파일**: `HoldPersonController.java`

### P1: CashStatement 5개 필터 파라미터 누락 복원
- **문제**: Controller에서 8개 파라미터를 받지만 Service에 3개만 전달
- **수정**: Controller→Service→Repository 전체 체인에 5개 파라미터 추가 (startDate, endDate, accountNumber, accountSubject, voucherType)
- **수정 파일**: `CashStatementController.java`, `CashStatementService.java`, `CashStatementBankQdslRepository.java`

### P2: HoldPerson storeCode + employeeName 필터 추가
- **문제**: 조직 필터, 사원명 필터 미구현
- **수정**:
  - storeCode → ClosingDataCacheService BFS로 하위 조직 사원코드 조회 후 Java stream filter (IN절 제한 예외)
  - employeeName → 캐시 기반 사원명 lookup 후 contains 매칭
- **수정 파일**: `HoldPersonController.java`, `HoldPersonService.java`, `AccountingExternalBondSeizureManagementQdslRepository.java`

### P3: BuProfitLoss 날짜 범위 지원
- **문제**: Controller가 `performanceMonth` 단일값만 수신, 프론트는 startDate/endDate 전송
- **수정**: Controller에 startDate, endDate 파라미터 추가, Repository에 goe/loe 조건 추가
- **수정 파일**: `ProfitLossController.java`, `ProfitLossService.java`, `BranchProfitLossQdslRepository.java`

### P4: storeMasterRepository.findAll() → 캐시 전환
- **문제**: CashStatementService, TaxInvoiceService에서 매 API마다 StoreMaster 전체 로드
- **수정**: `ClosingDataCacheService.getStoreNameMap()` 사용으로 대체
- **수정 파일**: `CashStatementService.java`, `TaxInvoiceService.java`

### P5: FC계좌이체 프론트 employeeCode 필터 추가
- **문제**: 블루프린트에 사원코드 필터 있으나 프론트 미구현
- **수정**: employeeCode 입력 필드 + API 파라미터 추가
- **수정 파일**: `0_FcAccountTransfer.tsx`

### 프론트 수정
- `1_HoldPerson.tsx`: HOLD_TYPE_OPTIONS 값을 한글('수수료보류')에서 DB코드('01','02')로 변경
- `0_FcAccountTransfer.tsx`: employeeCode 검색 입력 필드 추가
- `6_accounting.ts`: getHoldPersons params에 employeeName 추가

---

## SAZ 기반 건수 검증 (2026-05-19)

### 검증 조건: 202201 (2022년 1월), storeCode=0000000010 (메가라이프)

| 화면 | SAZ EXEC_CNT | MegaNet Live | Local API | 일치 | 비고 |
|------|-------------|-------------|-----------|------|------|
| FC계좌이체 | 282 | 281 | 282 | O | Live -1건=최근변동, SAZ=Local 일치 |
| 보류자관리 | 0 | 0 | 0 | O | 데이터 없음 |
| 통장시재표 | 353 | 353 | 353 | O | 정확 일치 |
| 업로드통계(통장) | 17 | 17 | 17 | O | 정확 일치 |
| 기타시재표(store=10) | 0 | 0 | 0 | O | 해당 점포 데이터 없음 |
| 기타업로드통계 | 3 | 3 | 3 | O | 정확 일치 |
| 기타시재표(전체) | 227 | - | 227 | O | storeCode 미지정=전체 |
| 본사업로드 | 97 | 97 | 97 | O | 정확 일치 |
| 사업단업로드 | 82 | 82 | 82 | O | 정확 일치 |
| 종이계산서 | 0 | 0 | 0 | O | 데이터 없음 |
| 사업단손익 | 0 | 0 | 0 | O | 데이터 없음 |

**검증 결과: 11개 화면 전부 일치 (100%)**

### 필터 변형 테스트 (다양한 월도)

#### FC계좌이체 (storeCode=0000000010, excludeRetired=Y)
| 월도 | MegaNet | Local | 차이 |
|------|---------|-------|------|
| 202201 | 281 | 282 | +1 |
| 202202 | 289 | 290 | +1 |
| 202203 | 300 | 301 | +1 |
| 202301 | 329 | 330 | +1 |
| 202401 | 399 | 401 | +2 |
| 202501 | 435 | 437 | +2 |

**패턴**: Local이 일관되게 +1~+2건. MegaNet 라이브에서 DB 덤프 이후 퇴직/삭제된 건.

#### 통장시재표 (storeCode=0000000010)
| 월도 | MegaNet | Local | 차이 |
|------|---------|-------|------|
| 202201 | 353 | 353 | 0 |
| 202202 | 353 | 353 | 0 |
| 202203 | 371 | 371 | 0 |
| 202301 | 394 | 394 | 0 |
| 202401 | 450 | 450 | 0 |

**100% 완전 일치** — 시재표 데이터는 변동 없음.

#### 전자(세금)계산서 — 본사업로드
| 월도 | MegaNet | Local | 차이 |
|------|---------|-------|------|
| 202201 | 97 | 97 | 0 |
| 202206 | 109 | 109 | 0 |
| 202301 | 90 | 90 | 0 |
| 202401 | 116 | 116 | 0 |

**100% 완전 일치**

#### 전자(세금)계산서 — 사업단업로드 (storeCode=0000000010)
| 월도 | MegaNet | Local | 차이 |
|------|---------|-------|------|
| 202201 | 82 | 82 | 0 |
| 202206 | 83 | 83 | 0 |
| 202301 | 77 | 77 | 0 |
| 202401 | 82 | 82 | 0 |

**100% 완전 일치**

---

## 응답 시간 측정 (2026-05-19)

| 엔드포인트 | 시간(ms) | 건수 | 평가 |
|-----------|---------|------|------|
| FC계좌이체 | ~1000 | 282 | 정상 (enrichment 포함) |
| 보류자관리 | ~63 | 0 | 빠름 |
| 통장시재표 | ~186 | 353 | 빠름 |
| 업로드통계(통장) | ~335 | 17 | 정상 |
| 기타시재표 | ~80 | 227 | 빠름 |
| 본사업로드 | ~98 | 97 | 빠름 |
| 사업단업로드 | ~97 | 82 | 빠름 |
| 종이계산서 | ~56 | 0 | 빠름 |
| 사업단손익 | ~59 | 0 | 빠름 |
| FC소득내역 | ~84 | - | 빠름 |

**결론**: 인덱스 추가 불필요. 모든 엔드포인트 1초 이내 응답.

---

## SAZ 파라미터 참조 (TX_NAME별)

| TX_NAME | 파라미터 | 비고 |
|---------|---------|------|
| AccPayBankF_s | 점포코드, 업적년월, 보류여부, 퇴직자제외, 사원코드, 사원명 | FC계좌이체 |
| PayDeferManage_s | 사원코드, 사원명, 보류구분, 기준년월, 점포코드 | 보류자관리 |
| AccSijaeMag_s | 구분(s/t), 시재년월, 본부코드, 계좌번호 | 통장시재표/업로드통계 |
| AccEtcSijaeMag_s | 구분(s/t), 결재년월, 본부코드, 계좌번호 | 기타시재표/업로드통계 |
| AccElctrTaxin_s | 탭구분(본사/사업단), 확정년월, 점포코드, 시작년월, 종료년월 | 전자계산서 |
| AccElctrTaxFile_s | 탭구분, 확정년월, 점포코드, 시작년월, 종료년월 | 종이계산서 |
| AccProfitMag_s | 구분(S), 점포코드, 시작년월, 종료년월 | 사업단손익 |
