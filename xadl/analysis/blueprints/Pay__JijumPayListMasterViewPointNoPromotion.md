# Pay\JijumPayListMasterViewPointNoPromotion.xfdl

## API Calls (5)

**1. line 113** — callback: `fn_afterSearch`
- inDatasets: ds_input_s=ds_input_s

**2. line 175** — callback: `fn_afterSave`
- args: `"TABINDEX="+fv_TabIndex`
- inDatasets: ds_input=ds_tab02:U

**3. line 419** — callback: `fn_aftergetInsureCD`
- outDatasets: ds_insureCD=ds_output_insure

**4. line 483** — callback: `fn_afterBatch`
- inDatasets: ds_input=ds_input_b:U

**5. line 632** — callback: `fn_afterExcel`
- args: `"지사코드="+gv_org4+" 업적년월="+sYYMM`
- outDatasets: ds_tab02_excel=ds_output

## DTOs (Datasets)

### `ds_deductGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_input_b` (6 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 256 |
| CD_BRANCH | STRING | 256 |
| TABINDEX | STRING | 256 |
| MOD | STRING | 256 |
| ISRCORPCD | STRING | 256 |
| PREMIUM_GB | STRING | 256 |

### `ds_input_s` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| TABINDEX | STRING | 2 |
| 점포코드 | STRING | 20 |
| 업적년월 | STRING | 12 |
| 보험사코드 | STRING | 20 |
| 수수료구분 | STRING | 20 |

### `ds_insureCD` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_tab00` (36 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 6 |
| CD_REGION | STRING | 10 |
| NM_REGION | STRING | 50 |
| CD_DIVISION | STRING | 10 |
| NM_DIVISION | STRING | 50 |
| CD_BRANCH | STRING | 10 |
| NM_BRANCH | STRING | 50 |
| CD_TEAM | STRING | 10 |
| NM_TEAM | STRING | 50 |
| LONGSHORT_GB | STRING | 10 |
| ISRCORPCD | STRING | 10 |
| NEWREC_CNT | INT | 11 |
| NEWREC_MNP | BIGDECIMAL | 20 |
| CONVERTP | BIGDECIMAL | 20 |
| ACCP_CAR1 | BIGDECIMAL | 20 |
| ACCP_CAR2 | BIGDECIMAL | 20 |
| LIFE213_GNR | BIGDECIMAL | 20 |
| GNRREC_CNT | BIGDECIMAL | 20 |
| GNRREC_INSURANCE | BIGDECIMAL | 20 |
| S_AMOUNT | BIGDECIMAL | 20 |
| M_AMOUNT | BIGDECIMAL | 20 |
| U_AMOUNT | BIGDECIMAL | 20 |
| A_AMOUNT | BIGDECIMAL | 20 |
| C_AMOUNT | BIGDECIMAL | 20 |
| E_AMOUNT | BIGDECIMAL | 20 |
| GNR_AMOUNT | BIGDECIMAL | 20 |
| RETURN_AMT | BIGDECIMAL | 20 |
| LEASERETURN_AMT | BIGDECIMAL | 20 |
| DV_PROMOTION1 | BIGDECIMAL | 20 |
| DV_PROMOTION2 | BIGDECIMAL | 20 |
| BR_PROMOTION1 | BIGDECIMAL | 20 |
| FP_PROMOTION1 | BIGDECIMAL | 20 |
| PROMO_TOTAL | BIGDECIMAL | 20 |
| PREMIUM_TOTAL | BIGDECIMAL | 20 |
| PREMIUM_MINUS_PROMO | BIGDECIMAL | 20 |
| PROMO_TOTAL_MINUS_DV | BIGDECIMAL | 20 |

### `ds_tab01` (26 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 6 |
| CD_REGION | STRING | 10 |
| NM_REGION | STRING | 50 |
| CD_DIVISION | STRING | 10 |
| NM_DIVISION | STRING | 50 |
| CD_BRANCH | STRING | 10 |
| NM_BRANCH | STRING | 50 |
| CD_COMPANY | STRING | 10 |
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

### `ds_tab02` (11 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 50 |
| 일련번호 | STRING | 10 |
| 지사코드 | STRING | 10 |
| 지사명 | STRING | 50 |
| 공제명 | STRING | 50 |
| 공제구분 | STRING | 10 |
| 과세여부 | STRING | 10 |
| 공제금액 | FLOAT | 20 |
| 비고 | STRING | 300 |

### `ds_tab02_excel` (10 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 지사코드 | STRING | 10 |
| 지사명 | STRING | 50 |
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 50 |
| 공제구분 | STRING | 50 |
| 공제명 | STRING | 50 |
| 과세여부 | STRING | 20 |
| 공제금액 | STRING | 20 |
| 비고 | STRING | 300 |

### `ds_tab02_tmp` (10 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 지사코드 | STRING | 10 |
| 지사명 | STRING | 50 |
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 50 |
| 공제구분 | STRING | 50 |
| 공제명 | STRING | 10 |
| 과세여부 | STRING | 10 |
| 공제금액 | STRING | 20 |
| 비고 | STRING | 300 |

### `ds_tab03` (15 cols)

| Column | Type | Size |
|---|---|---|
| SEQNO | STRING | 20 |
| ACCYYMM | STRING | 6 |
| CD_REGION | STRING | 10 |
| NM_REGION | STRING | 50 |
| CD_DIVISION | STRING | 10 |
| NM_DIVISION | STRING | 50 |
| CD_BRANCH | STRING | 10 |
| NM_BRANCH | STRING | 50 |
| CD_COMPANY | STRING | 10 |
| ISRCORPCD | STRING | 10 |
| PREMIUM_GB | STRING | 10 |
| DEDUCT_NAME | STRING | 30 |
| DEDUCT_AMOUNT | BIGDECIMAL | 20 |
| TAX_YN | STRING | 1 |
| ETC_BIGO | STRING | 50 |

### `ds_taxGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 1 |
| data | STRING | 10 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (17)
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
- `sta_gbn`: 수수료구분
- `stc_10`: 15
- `stc_02`: 15
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (2)
- **Combo** (2): cbo_insure, cbo_gbn

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지사코드 | 지사코드 |  |
| 2 | 지사명 | 지사명 |  |
| 3 | 점포코드 | 점포코드 |  |
| 4 | 점포명 | 점포명 |  |
| 5 | 공제구분 | 공제구분 |  |
| 6 | 공제명 | 공제명 |  |
| 7 | 과세여부 | 과세여부 |  |
| 8 | 공제금액 | 공제금액 |  |
| 9 | 비고 | 비고 |  |
|  | 업적년월 | 업적년월 |  |

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 업적년월 | 업적년월 |  |
| 1 | 지사코드 | 지사코드 |  |
| 2 | 지사명 | 지사명 |  |
| 3 | 점포코드 | 점포코드 |  |
| 4 | 점포명 | 점포명 |  |
| 5 | 공제구분 | 공제구분 |  |
| 6 | 공제명 | 공제명 |  |
| 7 | 과세여부 | 과세여부 |  |
| 8 | 공제금액 | 공제금액 |  |
| 9 | 비고 | 비고 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적
 년월 | 업적년월 | ####-## |
| 1 | 업적년월 | 업적년월 | ####-## |
| 2 | 보험사 | 지사명 |  |
| 2 | 지사 | 지사명 |  |
| 3 | 소속 | 점포명 |  |
| 3 | 본부 | 점포명 |  |
| 3 | 지점 | 점포명 |  |
| 4 | 지사 |  |  |
| 5 | 지점 | 공제구분 |  |
| 5 | 공제구분 | 공제구분 |  |
| 6 | 팀 | 공제명 |  |
| 6 | 공제명 | 공제명 |  |
| 7 | 업적부문 | 공제금액 |  |
| 7 | 신계약
 건수 | 공제금액 |  |
| 7 | 공제금액 | 공제금액 |  |
| 8 | 신계약
 월P | 과세여부 |  |
| 8 | 과세 | 과세여부 |  |
| 9 | [생]환산P
 [손]수정P | 비고 |  |
| 9 | 비고 | 비고 |  |
| 10 | [생]정산P
  | ACCP_CAR1 |  |
| 11 | [생]2-13유지율
 [손]일반 | LIFE213_GNR |  |
| 12 | 수수료부문 | S_AMOUNT |  |
| 12 | 성과수수료 | S_AMOUNT |  |
| 13 | [생]모집+유지
 [손]비례수수료 | M_AMOUNT |  |
| 14 | [생]기타수수료
 [손]일반+기타 | E_AMOUNT |  |
| 15 | 임차환수+환수 | RETURN_AMT |  |
| 16 | 
 [손]자동차 | ACCP_CAR2 |  |
| 17 | 프로모션 | FP_PROMOTION1 |  |
| 17 | FP | FP_PROMOTION1 |  |
| 18 | 수수료합계 | PREMIUM_MINUS_PROMO |  |
|  | NO |  |  |
|  | NO |  |  |

### Buttons (11)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **지점공제 엑셀 업로드** → `Tab00_tabpage4_btn_02_onclick`
- `btn_03`: **엑셀양식 다운로드** → `Tab00_tabpage4_btn_03_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (5)

- **[required]** `Base.isEmpty(aData[2].code)` → 지점을 선택하세요.
- **[required]** `Base.isEmpty(sInsureCD)` → 보험사를 선택하세요.
- **[required]** `Base.isEmpty(sCdGbn)` → 수수료구분을 선택하세요.
- **[required]** `Base.isEmpty(aData[1].code)` → 지사는 필수입니다.
- **[required]** `rtn[4] == ""` → 지사이하 조직을 선택하세요.
