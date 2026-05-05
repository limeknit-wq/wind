# Contract\InsureMonthlyAchievementStatus.xfdl

## API Calls (1)

**1. line 44** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년도 | STRING | 4 |

### `ds_list` (54 cols)

| Column | Type | Size |
|---|---|---|
| 업적년도 | STRING | 4 |
| 보험사코드 | STRING | 50 |
| 보험사명 | STRING | 40 |
| 건수_1월 | BIGDECIMAL | 256 |
| 월초_1월 | BIGDECIMAL | 256 |
| 환산_1월 | BIGDECIMAL | 256 |
| 건수_2월 | BIGDECIMAL | 256 |
| 월초_2월 | BIGDECIMAL | 256 |
| 환산_2월 | BIGDECIMAL | 256 |
| 건수_3월 | BIGDECIMAL | 256 |
| 월초_3월 | BIGDECIMAL | 256 |
| 환산_3월 | BIGDECIMAL | 256 |
| 건수_1Q | BIGDECIMAL | 256 |
| 월초_1Q | BIGDECIMAL | 256 |
| 환산_1Q | BIGDECIMAL | 256 |
| 건수_4월 | BIGDECIMAL | 256 |
| 월초_4월 | BIGDECIMAL | 256 |
| 환산_4월 | BIGDECIMAL | 256 |
| 건수_5월 | BIGDECIMAL | 256 |
| 월초_5월 | BIGDECIMAL | 256 |
| 환산_5월 | BIGDECIMAL | 256 |
| 건수_6월 | BIGDECIMAL | 256 |
| 월초_6월 | BIGDECIMAL | 256 |
| 환산_6월 | BIGDECIMAL | 256 |
| 건수_2Q | BIGDECIMAL | 256 |
| 월초_2Q | BIGDECIMAL | 256 |
| 환산_2Q | BIGDECIMAL | 256 |
| 건수_7월 | BIGDECIMAL | 256 |
| 월초_7월 | BIGDECIMAL | 256 |
| 환산_7월 | BIGDECIMAL | 256 |
| 건수_8월 | BIGDECIMAL | 256 |
| 월초_8월 | BIGDECIMAL | 256 |
| 환산_8월 | BIGDECIMAL | 256 |
| 건수_9월 | BIGDECIMAL | 256 |
| 월초_9월 | BIGDECIMAL | 256 |
| 환산_9월 | BIGDECIMAL | 256 |
| 건수_3Q | BIGDECIMAL | 256 |
| 월초_3Q | BIGDECIMAL | 256 |
| 환산_3Q | BIGDECIMAL | 256 |
| 건수_10월 | BIGDECIMAL | 256 |
| 월초_10월 | BIGDECIMAL | 256 |
| 환산_10월 | BIGDECIMAL | 256 |
| 건수_11월 | BIGDECIMAL | 256 |
| 월초_11월 | BIGDECIMAL | 256 |
| 환산_11월 | BIGDECIMAL | 256 |
| 건수_12월 | BIGDECIMAL | 256 |
| 월초_12월 | BIGDECIMAL | 256 |
| 환산_12월 | BIGDECIMAL | 256 |
| 건수_4Q | BIGDECIMAL | 256 |
| 월초_4Q | BIGDECIMAL | 256 |
| 환산_4Q | BIGDECIMAL | 256 |
| 건수_tot | BIGDECIMAL | 256 |
| 월초_tot | BIGDECIMAL | 256 |
| 환산_tot | BIGDECIMAL | 256 |

## UI Components

### Labels (11)
- `stc_40`: 15
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 보험사월별 매출 현황
- `sta_dept`: 조회년도
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_02`: 10
- `stc_03`: 15
- `st_STitle00`: (※ 2019.05월부터 신계약 정산분 반영됨)

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 |  | 건수_1월 |  |
| 1 | 건수 | 건수_1월 |  |
| 2 | 월초 | 월초_1월 |  |
| 3 | MC | 환산_1월 |  |
| 4 |  | 건수_2월 |  |
| 4 | 건수 | 건수_2월 |  |
| 5 | 월초 | 월초_2월 |  |
| 6 | MC | 환산_2월 |  |
| 7 |  | 건수_3월 |  |
| 7 | 건수 | 건수_3월 |  |
| 8 | 월초 | 월초_3월 |  |
| 9 | MC | 환산_3월 |  |
| 10 |  | 건수_1Q |  |
| 10 | 건수 | 건수_1Q |  |
| 11 | 월초 | 월초_1Q |  |
| 12 | MC | 환산_1Q |  |
| 13 |  | 건수_4월 |  |
| 13 | 건수 | 건수_4월 |  |
| 14 | 월초 | 월초_4월 |  |
| 15 | MC | 환산_4월 |  |
| 16 |  | 건수_5월 |  |
| 16 | 건수 | 건수_5월 |  |
| 17 | 월초 | 월초_5월 |  |
| 18 | MC | 환산_5월 |  |
| 19 |  | 건수_6월 |  |
| 19 | 건수 | 건수_6월 |  |
| 20 | 월초 | 월초_6월 |  |
| 21 | MC | 환산_6월 |  |
| 22 |  | 건수_2Q |  |
| 22 | 건수 | 건수_2Q |  |
| 23 | 월초 | 월초_2Q |  |
| 24 | MC | 환산_2Q |  |
| 25 |  | 건수_7월 |  |
| 25 | 건수 | 건수_7월 |  |
| 26 | 월초 | 월초_7월 |  |
| 27 | MC | 환산_7월 |  |
| 28 |  | 건수_8월 |  |
| 28 | 건수 | 건수_8월 |  |
| 29 | 월초 | 월초_8월 |  |
| 30 | MC | 환산_8월 |  |
| 31 |  | 건수_9월 |  |
| 31 | 건수 | 건수_9월 |  |
| 32 | 월초 | 월초_9월 |  |
| 33 | MC | 환산_9월 |  |
| 34 |  | 건수_3Q |  |
| 34 | 건수 | 건수_3Q |  |
| 35 | 월초 | 월초_3Q |  |
| 36 | MC | 환산_3Q |  |
| 37 |  | 건수_10월 |  |
| 37 | 건수 | 건수_10월 |  |
| 38 | 월초 | 월초_10월 |  |
| 39 | MC | 환산_10월 |  |
| 40 |  | 건수_11월 |  |
| 40 | 건수 | 건수_11월 |  |
| 41 | 월초 | 월초_11월 |  |
| 42 | MC | 환산_11월 |  |
| 43 |  | 건수_12월 |  |
| 43 | 건수 | 건수_12월 |  |
| 44 | 월초 | 월초_12월 |  |
| 45 | MC | 환산_12월 |  |
| 46 |  | 건수_4Q |  |
| 46 | 건수 | 건수_4Q |  |
| 47 | 월초 | 월초_4Q |  |
| 48 | MC | 환산_4Q |  |
| 49 | Total | 건수_tot |  |
| 49 | 건수 | 건수_tot |  |
| 50 | 월초 | 월초_tot |  |
| 51 | MC | 환산_tot |  |
|  | 보험사 | 보험사명 |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
