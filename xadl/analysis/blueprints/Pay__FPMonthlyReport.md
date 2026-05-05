# Pay\FPMonthlyReport.xfdl

## API Calls (1)

**1. line 43** — callback: `fn_afterSearch`
- args: `"점포코드="+sDeptCd+" 업적년월="+sYYMM`
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_list` (16 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 구분 | STRING | 10 |
| 모집 | BIGDECIMAL | 20 |
| 성과 | BIGDECIMAL | 20 |
| 유지 | BIGDECIMAL | 20 |
| 정착지원 | BIGDECIMAL | 20 |
| 도입양성 | BIGDECIMAL | 20 |
| 표준FP | BIGDECIMAL | 20 |
| 일시납 | BIGDECIMAL | 20 |
| 일반 | BIGDECIMAL | 20 |
| 자동차 | BIGDECIMAL | 20 |
| 기타 | BIGDECIMAL | 20 |
| 계 | BIGDECIMAL | 20 |
| ROW_COLOR | STRING | 1 |

## UI Components

### Labels (12)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority00`: 업적년월
- `stc_03`: 15
- `stc_01`: 20
- `stc_12`: 10
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 소속 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 2 | 지사 | 지사명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 구분 | 구분 |  |
| 5 | 모집 | 모집 |  |
| 6 | 성과 | 성과 |  |
| 7 | 유지 | 유지 |  |
| 8 | 정착지원 | 정착지원 |  |
| 9 | 도입양성 | 도입양성 |  |
| 10 | 표준FP | 표준FP |  |
| 11 | 일시납 | 일시납 |  |
| 12 | 일반 | 일반 |  |
| 13 | 자동차 | 자동차 |  |
| 14 | 기타 | 기타 |  |
| 15 | 계 | 계 |  |
|  | No |  |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
