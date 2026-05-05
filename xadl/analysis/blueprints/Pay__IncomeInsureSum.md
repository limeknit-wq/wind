# Pay\IncomeInsureSum.xfdl

## API Calls (1)

**1. line 75** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 6 |
| 구분 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 점포코드 | STRING | 10 |

### `ds_list` (66 cols)

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 6 |
| 업적년월 | STRING | 6 |
| 보험사코드 | STRING | 10 |
| 보험사명 | STRING | 50 |
| 보험사지급액_총액 | BIGDECIMAL | 18 |
| 실지급액_총액 | BIGDECIMAL | 18 |
| 수수료명_01 | STRING | 50 |
| 보험사지급액_01 | BIGDECIMAL | 18 |
| 실지급액_01 | BIGDECIMAL | 18 |
| 수수료명_02 | STRING | 50 |
| 보험사지급액_02 | BIGDECIMAL | 18 |
| 실지급액_02 | BIGDECIMAL | 18 |
| 수수료명_03 | STRING | 50 |
| 보험사지급액_03 | BIGDECIMAL | 18 |
| 실지급액_03 | BIGDECIMAL | 18 |
| 수수료명_04 | STRING | 50 |
| 보험사지급액_04 | BIGDECIMAL | 18 |
| 실지급액_04 | BIGDECIMAL | 18 |
| 수수료명_05 | STRING | 50 |
| 보험사지급액_05 | BIGDECIMAL | 18 |
| 실지급액_05 | BIGDECIMAL | 18 |
| 수수료명_06 | STRING | 50 |
| 보험사지급액_06 | BIGDECIMAL | 18 |
| 실지급액_06 | BIGDECIMAL | 18 |
| 수수료명_07 | STRING | 50 |
| 보험사지급액_07 | BIGDECIMAL | 18 |
| 실지급액_07 | BIGDECIMAL | 18 |
| 수수료명_08 | STRING | 50 |
| 보험사지급액_08 | BIGDECIMAL | 18 |
| 실지급액_08 | BIGDECIMAL | 18 |
| 수수료명_09 | STRING | 50 |
| 보험사지급액_09 | BIGDECIMAL | 18 |
| 실지급액_09 | BIGDECIMAL | 18 |
| 수수료명_10 | STRING | 50 |
| 보험사지급액_10 | BIGDECIMAL | 18 |
| 실지급액_10 | BIGDECIMAL | 18 |
| 수수료명_11 | STRING | 50 |
| 보험사지급액_11 | BIGDECIMAL | 18 |
| 실지급액_11 | BIGDECIMAL | 18 |
| 수수료명_12 | STRING | 50 |
| 보험사지급액_12 | BIGDECIMAL | 18 |
| 실지급액_12 | BIGDECIMAL | 18 |
| 수수료명_13 | STRING | 50 |
| 보험사지급액_13 | BIGDECIMAL | 18 |
| 실지급액_13 | BIGDECIMAL | 18 |
| 수수료명_14 | STRING | 50 |
| 보험사지급액_14 | BIGDECIMAL | 18 |
| 실지급액_14 | BIGDECIMAL | 18 |
| 수수료명_15 | STRING | 50 |
| 보험사지급액_15 | BIGDECIMAL | 18 |
| 실지급액_15 | BIGDECIMAL | 18 |
| 수수료명_16 | STRING | 50 |
| 보험사지급액_16 | BIGDECIMAL | 18 |
| 실지급액_16 | BIGDECIMAL | 18 |
| 수수료명_17 | STRING | 50 |
| 보험사지급액_17 | BIGDECIMAL | 18 |
| 실지급액_17 | BIGDECIMAL | 18 |
| 수수료명_18 | STRING | 50 |
| 보험사지급액_18 | BIGDECIMAL | 18 |
| 실지급액_18 | BIGDECIMAL | 18 |
| 수수료명_19 | STRING | 50 |
| 보험사지급액_19 | BIGDECIMAL | 18 |
| 실지급액_19 | BIGDECIMAL | 18 |
| 수수료명_20 | STRING | 50 |
| 보험사지급액_20 | BIGDECIMAL | 18 |
| 실지급액_20 | BIGDECIMAL | 18 |

## UI Components

### Labels (10)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_01`: 20
- `stc_08`: 15
- `sta_FP`: 지급년월
- `stc_40`: 15
- `stc_15`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 보험사별 합산현황

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사 | 보험사명 |  |
| 2 | 총계 | 보험사지급액_총액 |  |
| 3 | 수수료1 | 수수료명_01 |  |
| 4 | 금액1 | 보험사지급액_01 |  |
| 5 | 수수료2 | 수수료명_02 |  |
| 6 | 금액2 | 보험사지급액_02 |  |
| 7 | 수수료3 | 수수료명_03 |  |
| 8 | 금액3 | 보험사지급액_03 |  |
| 9 | 수수료4 | 수수료명_04 |  |
| 10 | 금액4 | 보험사지급액_04 |  |
| 11 | 수수료5 | 수수료명_05 |  |
| 12 | 금액5 | 보험사지급액_05 |  |
| 13 | 수수료6 | 수수료명_06 |  |
| 14 | 금액6 | 보험사지급액_06 |  |
| 15 | 수수료7 | 수수료명_07 |  |
| 16 | 금액7 | 보험사지급액_07 |  |
| 17 | 수수료8 | 수수료명_08 |  |
| 18 | 금액8 | 보험사지급액_08 |  |
| 19 | 수수료9 | 수수료명_09 |  |
| 20 | 금액9 | 보험사지급액_09 |  |
| 21 | 수수료10 | 수수료명_10 |  |
| 22 | 금액10 | 보험사지급액_10 |  |
| 23 | 수수료11 | 수수료명_11 |  |
| 24 | 금액11 | 보험사지급액_11 |  |
| 25 | 수수료12 | 수수료명_12 |  |
| 26 | 금액12 | 보험사지급액_12 |  |
| 27 | 수수료13 | 수수료명_13 |  |
| 28 | 금액13 | 보험사지급액_13 |  |
| 29 | 수수료14 | 수수료명_14 |  |
| 30 | 금액14 | 보험사지급액_14 |  |
| 31 | 수수료15 | 수수료명_15 |  |
| 32 | 금액15 | 보험사지급액_15 |  |
| 33 | 수수료16 | 수수료명_16 |  |
| 34 | 금액16 | 보험사지급액_16 |  |
| 35 | 수수료17 | 수수료명_17 |  |
| 36 | 금액17 | 보험사지급액_17 |  |
| 37 | 수수료18 | 수수료명_18 |  |
| 38 | 금액18 | 보험사지급액_18 |  |
| 39 | 수수료19 | 수수료명_19 |  |
| 40 | 금액19 | 보험사지급액_19 |  |
| 41 | 수수료20 | 수수료명_20 |  |
| 42 | 금액20 | 보험사지급액_20 |  |
|  | 지급년월 | 지급년월 | yyyy-MM |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
