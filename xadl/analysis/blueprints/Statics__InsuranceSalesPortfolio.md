# Statics\InsuranceSalesPortfolio.xfdl

## API Calls (2)

**1. line 84** — callback: `fn_afterSearch`
- inDatasets: ds_input_isp=ds_input

**2. line 216** — callback: `fn_afterCdDept`
- args: `구분=AL`
- outDatasets: ds_cdDept=ds_output

## DTOs (Datasets)

### `ds_ISR1` (20 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 50 |
| ISRCORPNM | STRING | 40 |
| CNT1 | INT | 11 |
| AMT1 | BIGDECIMAL | 40 |
| RAT1 | BIGDECIMAL | 40 |
| CNT2 | INT | 11 |
| AMT2 | BIGDECIMAL | 40 |
| RAT2 | BIGDECIMAL | 40 |
| CNT3 | INT | 11 |
| AMT3 | BIGDECIMAL | 40 |
| RAT3 | BIGDECIMAL | 40 |
| CNT4 | INT | 11 |
| AMT4 | BIGDECIMAL | 40 |
| RAT4 | BIGDECIMAL | 40 |
| CNT5 | INT | 11 |
| AMT5 | BIGDECIMAL | 40 |
| RAT5 | BIGDECIMAL | 40 |
| CNT_TOTAL | INT | 11 |
| AMT_TOTAL | BIGDECIMAL | 40 |
| NO_SORT | INT | 11 |

### `ds_ISR2` (20 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 50 |
| ISRCORPNM | STRING | 40 |
| CNT1 | INT | 11 |
| AMT1 | BIGDECIMAL | 40 |
| RAT1 | BIGDECIMAL | 40 |
| CNT2 | INT | 11 |
| AMT2 | BIGDECIMAL | 40 |
| RAT2 | BIGDECIMAL | 40 |
| CNT3 | INT | 11 |
| AMT3 | BIGDECIMAL | 40 |
| RAT3 | BIGDECIMAL | 40 |
| CNT4 | INT | 11 |
| AMT4 | BIGDECIMAL | 40 |
| RAT4 | BIGDECIMAL | 40 |
| CNT5 | INT | 11 |
| AMT5 | BIGDECIMAL | 40 |
| RAT5 | BIGDECIMAL | 40 |
| CNT_TOTAL | INT | 11 |
| AMT_TOTAL | BIGDECIMAL | 40 |
| NO_SORT | INT | 11 |

### `ds_all` (36 cols)

| Column | Type | Size |
|---|---|---|
| CNT1_100 | INT | 11 |
| AMT1_100 | BIGDECIMAL | 40 |
| RAT1_100 | BIGDECIMAL | 40 |
| CNT2_100 | INT | 11 |
| AMT2_100 | BIGDECIMAL | 40 |
| RAT2_100 | BIGDECIMAL | 40 |
| CNT3_100 | INT | 11 |
| AMT3_100 | BIGDECIMAL | 40 |
| RAT3_100 | BIGDECIMAL | 40 |
| CNT4_100 | INT | 11 |
| AMT4_100 | BIGDECIMAL | 40 |
| RAT4_100 | BIGDECIMAL | 40 |
| CNT5_100 | INT | 11 |
| AMT5_100 | BIGDECIMAL | 40 |
| RAT5_100 | BIGDECIMAL | 40 |
| CNT_TOTAL_100 | INT | 11 |
| AMT_TOTAL_100 | BIGDECIMAL | 40 |
| CNT1_200 | INT | 11 |
| AMT1_200 | BIGDECIMAL | 40 |
| RAT1_200 | BIGDECIMAL | 40 |
| CNT2_200 | INT | 11 |
| AMT2_200 | BIGDECIMAL | 40 |
| RAT2_200 | BIGDECIMAL | 40 |
| CNT3_200 | INT | 11 |
| AMT3_200 | BIGDECIMAL | 40 |
| RAT3_200 | BIGDECIMAL | 40 |
| CNT4_200 | INT | 11 |
| AMT4_200 | BIGDECIMAL | 40 |
| RAT4_200 | BIGDECIMAL | 40 |
| CNT5_200 | INT | 11 |
| AMT5_200 | BIGDECIMAL | 40 |
| RAT5_200 | BIGDECIMAL | 40 |
| CNT_TOTAL_200 | INT | 11 |
| AMT_TOTAL_200 | BIGDECIMAL | 40 |
| CNT_TOTAL | INT | 11 |
| AMT_TOTAL | BIGDECIMAL | 40 |

### `ds_cdDept` (4 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 50 |
| 점포분류 | STRING | 10 |
| 직상점포코드 | STRING | 10 |

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| TABINDEX | STRING | 1 |
| 점포코드 | STRING | 10 |
| 실적기준 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 시작일자 | STRING | 8 |
| 종료일자 | STRING | 8 |

### `ds_sel1` (6 cols)

| Column | Type | Size |
|---|---|---|
| 상품명 | STRING | 100 |
| 보험사명 | STRING | 40 |
| 판매건수 | INT | 11 |
| 원보험료 | BIGDECIMAL | 40 |
| 월납P | BIGDECIMAL | 40 |
| 보종코드 | STRING | 10 |

### `ds_sel2` (6 cols)

| Column | Type | Size |
|---|---|---|
| 상품명 | STRING | 100 |
| 보험사명 | STRING | 40 |
| 판매건수 | INT | 11 |
| 원보험료 | BIGDECIMAL | 40 |
| 월납P | BIGDECIMAL | 40 |
| 보종코드 | STRING | 10 |

### `ds_selAll` (6 cols)

| Column | Type | Size |
|---|---|---|
| 상품명 | STRING | 100 |
| 보험사명 | STRING | 40 |
| 판매건수 | INT | 11 |
| 원보험료 | BIGDECIMAL | 40 |
| 월납P | BIGDECIMAL | 40 |
| 보종코드 | STRING | 10 |

## UI Components

### Labels (16)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_ynRetire`: 계약일자
- `stc_10`: 15
- `stc_18`: 20
- `stc_13`: 15
- `stc_16`: 15
- `stc_02`: 10
- `stc_01`: 15
- `stc_00`: 10
- `st_STitle`: 판매순위(생손보전체)
- `st_STitle00`: 판매순위(생보사)
- `st_STitle01`: 판매순위(손보사)

### Input Controls (1)
- **CheckBox** (1): chk_all

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 종신 | 보종코드 |  |
| 1 | 건 | 보종코드 |  |
| 1 | 보종 | 보종코드 |  |
| 2 | 월납P | 상품명 |  |
| 2 | 상품명 | 상품명 |  |
| 3 | 점유율
 (%) | 판매건수 |  |
| 3 | 건수 | 판매건수 |  |
| 4 | 보장 | 원보험료 |  |
| 4 | 건 | 원보험료 |  |
| 4 | 보험료 | 원보험료 |  |
| 5 | 월납P | 월납P |  |
| 5 | 월납P | 월납P |  |
| 6 | 점유율
 (%) | RAT2 | 0.00 |
| 7 | 연금 | CNT3 |  |
| 7 | 건 | CNT3 |  |
| 8 | 월납P | AMT3 |  |
| 9 | 점유율
 (%) | RAT3 | 0.00 |
| 10 | 저축 | CNT4 |  |
| 10 | 건 | CNT4 |  |
| 11 | 월납P | AMT4 |  |
| 12 | 점유율
 (%) | RAT4 | 0.00 |
| 13 | 기타 | CNT5 |  |
| 13 | 건 | CNT5 |  |
| 14 | 월납P | AMT5 |  |
| 15 | 점유율
 (%) | RAT5 | 0.00 |
| 16 | 합계 | CNT_TOTAL |  |
| 16 | 건 | CNT_TOTAL |  |
| 17 | 금액 | AMT_TOTAL |  |
|  | 보험사 | 보험사명 |  |
|  | 보험사 | 보험사명 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보장 | 보종코드 |  |
| 1 | 건 | 보종코드 |  |
| 1 | 보종 | 보종코드 |  |
| 2 | 월납P | 상품명 |  |
| 2 | 상품명 | 상품명 |  |
| 3 | 점유율
 (%) | 판매건수 |  |
| 3 | 건수 | 판매건수 |  |
| 4 | 연금 | 원보험료 |  |
| 4 | 건 | 원보험료 |  |
| 4 | 보험료 | 원보험료 |  |
| 5 | 월납P | 월납P |  |
| 5 | 월납P | 월납P |  |
| 6 | 점유율
 (%) | RAT2 | 0.00 |
| 7 | 저축 | CNT3 |  |
| 7 | 건 | CNT3 |  |
| 8 | 월납P | AMT3 |  |
| 9 | 점유율
 (%) | RAT3 | 0.00 |
| 10 | 일반 | CNT4 |  |
| 10 | 건 | CNT4 |  |
| 11 | 월납P | AMT4 |  |
| 12 | 점유율
 (%) | RAT4 | 0.00 |
| 13 | 기타 | CNT5 |  |
| 13 | 건 | CNT5 |  |
| 14 | 월납P | AMT5 |  |
| 15 | 점유율
 (%) | RAT5 | 0.00 |
| 16 | 합계 | CNT_TOTAL |  |
| 16 | 건 | CNT_TOTAL |  |
| 17 | 금액 | AMT_TOTAL |  |
|  | 보험사 | 보험사명 |  |
|  | 보험사 | 보험사명 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보종 | 보종코드 |  |
| 2 | 상품명 | 상품명 |  |
| 3 | 건수 | 판매건수 |  |
| 4 | 보험료 | 원보험료 |  |
| 5 | 월납P | 월납P |  |
|  | 보험사 | 보험사명 |  |

### Buttons (11)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button01`: **엑셀2** → `div_searchf1_Button01_onclick`
- `Button00`: **엑셀2** → `div_searchf1_Button00_onclick`
- `Button03`: **엑셀2** → `div_searchf1_Button03_onclick`
- `Button04`: **엑셀2** → `div_searchf1_Button04_onclick`
- `Button05`: **엑셀2** → `div_searchf1_Button05_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
