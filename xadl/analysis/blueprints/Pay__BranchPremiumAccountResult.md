# Pay\BranchPremiumAccountResult.xfdl

## API Calls (5)

**1. line 202** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input_sel

**2. line 284** — callback: `fn_afterSave`
- inDatasets: ds_input="+sInds+":U

**3. line 441** — callback: ``
- args: `구분=A`
- outDatasets: ds_isrcorpcd=ds_output

**4. line 503** — callback: `fn_afterBatch`
- inDatasets: ds_input=ds_input_batch:U

**5. line 743** — callback: `fn_afterExcel`
- inDatasets: ds_input=ds_input_sel
- outDatasets: ds_tab03_excel=ds_output

## DTOs (Datasets)

### `ds_input_batch` (3 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 조직코드 | STRING | 256 |
| TABINDEX | STRING | 256 |

### `ds_input_sel` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 12 |
| 조직코드 | STRING | 20 |
| 보험사코드 | STRING | 20 |
| 수수료구분 | STRING | 20 |
| TABINDEX | STRING | 2 |

### `ds_isrcorpcd` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_sheet03` (9 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 50 |
| 보험사명 | STRING | 50 |
| 공제구분 | STRING | 50 |
| 공제명 | STRING | 10 |
| 과세여부 | STRING | 10 |
| 공제금액 | STRING | 20 |
| 비고 | STRING | 300 |

### `ds_tab00` (25 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 6 |
| CD_DIVISION | STRING | 10 |
| NM_DIVISION | STRING | 50 |
| CD_BRANCH | STRING | 10 |
| NM_BRANCH | STRING | 50 |
| ISR_GB | STRING | 10 |
| ISRCORPCD | STRING | 10 |
| PREMIUM_GB | STRING | 10 |
| NEWREC_CNT | INT | 11 |
| NEWREC_MNP | BIGDECIMAL | 20 |
| S_AMOUNT | BIGDECIMAL | 20 |
| M_AMOUNT | BIGDECIMAL | 20 |
| U_AMOUNT | BIGDECIMAL | 20 |
| E_AMOUNT | BIGDECIMAL | 20 |
| RETURN_AMOUNT | BIGDECIMAL | 20 |
| BF_PREMIUM_TOTAL | BIGDECIMAL | 20 |
| PAY_RATE | BIGDECIMAL | 12 |
| BF_DEDUCT_AMOUNT | BIGDECIMAL | 20 |
| TAXBASE_AMOUNT | BIGDECIMAL | 20 |
| TAX_RATE | BIGDECIMAL | 12 |
| TAX_AMOUNT | BIGDECIMAL | 20 |
| AF_PREMIUM_AMOUNT | BIGDECIMAL | 20 |
| AF_DEDUCT_AMOUNT | BIGDECIMAL | 20 |
| SEND_AMOUNT | BIGDECIMAL | 20 |
| YN_CLOSE | STRING | 1 |

### `ds_tab01` (23 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 6 |
| CD_DIVISION | STRING | 10 |
| NM_DIVISION | STRING | 50 |
| CD_BRANCH | STRING | 10 |
| NM_BRANCH | STRING | 50 |
| ISRCORPCD | STRING | 10 |
| PREMIUM_GB | STRING | 10 |
| NEWREC_CNT | INT | 11 |
| NEWREC_MNP | BIGDECIMAL | 20 |
| DV_PROMOTION1 | BIGDECIMAL | 20 |
| DV_PROMOTION2 | BIGDECIMAL | 20 |
| BR_PROMOTION1 | BIGDECIMAL | 20 |
| FP_PROMOTION1 | BIGDECIMAL | 20 |
| BF_PREMIUM_TOTAL | BIGDECIMAL | 20 |
| PAY_RATE | BIGDECIMAL | 12 |
| BF_DEDUCT_AMOUNT | BIGDECIMAL | 20 |
| TAXBASE_AMOUNT | BIGDECIMAL | 20 |
| TAX_RATE | BIGDECIMAL | 12 |
| TAX_AMOUNT | BIGDECIMAL | 20 |
| AF_PREMIUM_AMOUNT | BIGDECIMAL | 20 |
| AF_DEDUCT_AMOUNT | BIGDECIMAL | 20 |
| SEND_AMOUNT | BIGDECIMAL | 20 |
| YN_CLOSE | STRING | 1 |

### `ds_tab02` (21 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 6 |
| CD_DIVISION | STRING | 10 |
| NM_DIVISION | STRING | 50 |
| CD_BRANCH | STRING | 10 |
| NM_BRANCH | STRING | 50 |
| ISRCORPCD | STRING | 10 |
| PREMIUM_GB | STRING | 10 |
| NEWREC_CNT | INT | 11 |
| NEWREC_MNP | BIGDECIMAL | 20 |
| C_AMOUNT | BIGDECIMAL | 20 |
| RETURN_AMOUNT | BIGDECIMAL | 20 |
| BF_PREMIUM_TOTAL | BIGDECIMAL | 20 |
| PAY_RATE | BIGDECIMAL | 12 |
| BF_DEDUCT_AMOUNT | BIGDECIMAL | 20 |
| TAXBASE_AMOUNT | BIGDECIMAL | 20 |
| TAX_RATE | BIGDECIMAL | 12 |
| TAX_AMOUNT | BIGDECIMAL | 20 |
| AF_PREMIUM_AMOUNT | BIGDECIMAL | 20 |
| AF_DEDUCT_AMOUNT | BIGDECIMAL | 20 |
| SEND_AMOUNT | BIGDECIMAL | 20 |
| YN_CLOSE | STRING | 1 |

### `ds_tab03` (12 cols)

| Column | Type | Size |
|---|---|---|
| SEQNO | STRING | 20 |
| ACCYYMM | STRING | 6 |
| CD_DIVISION | STRING | 10 |
| NM_DIVISION | STRING | 50 |
| CD_BRANCH | STRING | 10 |
| NM_BRANCH | STRING | 50 |
| ISRCORPCD | STRING | 10 |
| PREMIUM_GB | STRING | 10 |
| DEDUCT_NAME | STRING | 30 |
| DEDUCT_AMOUNT | BIGDECIMAL | 20 |
| TAX_YN | STRING | 1 |
| ETC_BIGO | STRING | 50 |

### `ds_tab03_excel` (9 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 50 |
| 보험사명 | STRING | 50 |
| 공제구분 | STRING | 50 |
| 공제명 | STRING | 50 |
| 과세여부 | STRING | 20 |
| 공제금액 | STRING | 20 |
| 비고 | STRING | 300 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (22)
- `stc_40`: 15
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_01`: 15
- `sta_cdAuthority00`: 업적년월
- `stc_03`: 15
- `sta_cdAuthority02`: 보험사
- `stc_04`: 15
- `sta_gbn`: 공제구분
- `stc_10`: 15
- `stc_02`: 15
- `stc_00`: 3
- `sta_date`: 소계
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_03`: 15
- `sta_riceiveDT00`: 공제지급율
- `Static00`: %
- `stc_01`: 15

### Input Controls (4)
- **Edit** (1): Edit00
- **Combo** (2): cbo_insure, cbo_gbn
- **Radio** (1): Radio00

### Combo/Radio Options
- **Radio00** (Radio): 보기=보기 | 숨김=숨김

### Grid Columns

**`Grid_Excel` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 점포코드 | 점포코드 |  |
| 2 | 점포명 | 점포명 |  |
| 3 | 보험사명 | 보험사명 |  |
| 4 | 공제구분 | 공제구분 |  |
| 5 | 공제명 | 공제명 |  |
| 6 | 과세여부 | 과세여부 |  |
| 7 | 공제금액 | 공제금액 |  |
| 8 | 비고 | 비고 |  |
|  | 업적년월 | 업적년월 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 마감
 유무 | ACCYYMM | yyyy-MM |
| 1 | 마감
 유무 | ACCYYMM | yyyy-MM |
| 1 | 마감
 유무 | ACCYYMM | yyyy-MM |
| 1 | 업적년월 | ACCYYMM | yyyy-MM |
| 2 | 업적
 년월 | NM_DIVISION |  |
| 2 | 업적
 년월 | NM_DIVISION |  |
| 2 | 업적
 년월 | NM_DIVISION |  |
| 2 | 소속 | NM_DIVISION |  |
| 2 | 지사 | NM_DIVISION |  |
| 3 | 보험사 | NM_BRANCH |  |
| 3 | 보험사 | NM_BRANCH |  |
| 3 | 보험사 | NM_BRANCH |  |
| 3 | 지점 | NM_BRANCH |  |
| 4 | 소속 | ISRCORPCD |  |
| 4 | 지사 | ISRCORPCD |  |
| 4 | 소속 | ISRCORPCD |  |
| 4 | 지사 | ISRCORPCD |  |
| 4 | 소속 | ISRCORPCD |  |
| 4 | 지사 | ISRCORPCD |  |
| 4 | 보험사 | ISRCORPCD |  |
| 5 | 지점 | PREMIUM_GB |  |
| 5 | 지점 | PREMIUM_GB |  |
| 5 | 지점 | PREMIUM_GB |  |
| 5 | 공제
 구분 | PREMIUM_GB |  |
| 6 | 업적 부문 | DEDUCT_NAME |  |
| 6 | 신계약
 건수 | DEDUCT_NAME |  |
| 6 | 업적 부문 | DEDUCT_NAME |  |
| 6 | 신계약
 건수 | DEDUCT_NAME |  |
| 6 | 업적 부문 | DEDUCT_NAME |  |
| 6 | 신계약
 건수 | DEDUCT_NAME |  |
| 6 | 공제명 | DEDUCT_NAME |  |
| 7 | 신계약
 월P | DEDUCT_AMOUNT |  |
| 7 | 신계약
 월P | DEDUCT_AMOUNT |  |
| 7 | 신계약
 월P | DEDUCT_AMOUNT |  |
| 7 | 공제금액 | DEDUCT_AMOUNT |  |
| 8 | 수수료 부문 | TAX_YN |  |
| 8 | 성과
 수수료 | TAX_YN |  |
| 8 | 수수료 부문 | TAX_YN |  |
| 8 | 지사/지점
 시상1 | TAX_YN |  |
| 8 | 수수료 부문 | TAX_YN |  |
| 8 | 자동차
 수수료 | TAX_YN |  |
| 8 | 과세 | TAX_YN |  |
| 9 | 모집
 수수료 | ETC_BIGO |  |
| 9 | 지사/지점
 시상2 | ETC_BIGO |  |
| 9 | 환수
 수수료 | ETC_BIGO |  |
| 9 | 비고 | ETC_BIGO |  |
| 10 | 유지
 수수료 | BF_PREMIUM_TOTAL |  |
| 10 | 지역시상 | BF_PREMIUM_TOTAL |  |
| 10 | 수수료
 합계 | BF_PREMIUM_TOTAL |  |
| 11 | [생]기타
 [손]일반 | PAY_RATE | 0.00 |
| 11 | FP시상 | PAY_RATE | 0.00 |
| 11 | 공제 금액 | PAY_RATE | 0.00 |
| 11 | 지급율
 (%) | PAY_RATE | 0.00 |
| 12 | 환수
 수수료 | BF_DEDUCT_AMOUNT |  |
| 12 | 수수료
 합계 | BF_DEDUCT_AMOUNT |  |
| 12 | 세전
 공제금액 | BF_DEDUCT_AMOUNT |  |
| 13 | 수수료
 합계 | TAXBASE_AMOUNT |  |
| 13 | 공제 금액 | TAXBASE_AMOUNT |  |
| 13 | 지급율
 (%) | TAXBASE_AMOUNT |  |
| 13 | 과세표준
 산출액 | TAXBASE_AMOUNT |  |
| 14 | 공제 금액 | TAX_AMOUNT |  |
| 14 | 지급율
 (%) | TAX_AMOUNT |  |
| 14 | 세전
 공제금액 | TAX_AMOUNT |  |
| 14 | 원천징수
 (3.3%) | TAX_AMOUNT |  |
| 15 | 세전
 공제금액 | AF_PREMIUM_AMOUNT |  |
| 15 | 과세표준
 산출액 | AF_PREMIUM_AMOUNT |  |
| 15 | 산출액 | AF_PREMIUM_AMOUNT |  |
| 16 | 과세표준
 산출액 | AF_DEDUCT_AMOUNT |  |
| 16 | 원천징수
 (3.3%) | AF_DEDUCT_AMOUNT |  |
| 16 | 세후
 공제금액 | AF_DEDUCT_AMOUNT |  |
| 17 | 원천징수
 (3.3%) | SEND_AMOUNT |  |
| 17 | 산출액 | SEND_AMOUNT |  |
| 17 | 송금액 | SEND_AMOUNT |  |
| 18 | 산출액 | AF_DEDUCT_AMOUNT |  |
| 18 | 세후
 공제금액 | AF_DEDUCT_AMOUNT |  |
| 19 | 세후
 공제금액 | SEND_AMOUNT |  |
| 19 | 송금액 | SEND_AMOUNT |  |
| 20 | 송금액 | SEND_AMOUNT |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |

### Buttons (11)
- `btn_01`: **자료생성** → `fn_batch`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_03`: **지점공제 엑셀 업로드** → `Tab00_tabpage4_btn_03_onclick`
- `btn_04`: **엑셀양식 다운로드** → `Tab00_tabpage4_btn_04_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_05`: **일괄적용** → `btn_05_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (6)

- **[required]** `Base.isEmpty(aData[2].code)` → 지점을 선택하세요.
- **[required]** `Base.isEmpty(sInsureCD)` → 보험사를 선택하세요.
- **[required]** `Base.isEmpty(sCdGbn)` → 수수료구분을 선택하세요.
- **[required]** `Base.isEmpty(aData[1].code)` → 지사는 필수입니다.
- **[required]** `Base.isEmpty(aData[2].code)` → 지점을 선택하세요.
- **[required]** `Base.isEmpty(aData[2].code)` → 지점을 선택하세요.
