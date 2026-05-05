# Mypage\OrgEmpAttendanceList_FP.xfdl

## API Calls (1)

**1. line 48** — callback: `fn_afterSearch`
- inDatasets: ds_input_fp=ds_input_EAL
- outDatasets: ds_list=ds_output_fp

## DTOs (Datasets)

### `ds_input_EAL` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 조회년도 | STRING | 12 |
| 사원코드 | STRING | 20 |

### `ds_list` (36 cols)

| Column | Type | Size |
|---|---|---|
| 점포명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 월 | STRING | 10 |
| 출석일수 | INT | 11 |
| 1일 | INT | 11 |
| 2일 | INT | 11 |
| 3일 | INT | 11 |
| 4일 | INT | 11 |
| 5일 | INT | 11 |
| 6일 | INT | 11 |
| 7일 | INT | 11 |
| 8일 | INT | 11 |
| 9일 | INT | 11 |
| 10일 | INT | 11 |
| 11일 | INT | 11 |
| 12일 | INT | 11 |
| 13일 | INT | 11 |
| 14일 | INT | 11 |
| 15일 | INT | 11 |
| 16일 | INT | 11 |
| 17일 | INT | 11 |
| 18일 | INT | 11 |
| 19일 | INT | 11 |
| 20일 | INT | 11 |
| 21일 | INT | 11 |
| 22일 | INT | 11 |
| 23일 | INT | 11 |
| 24일 | INT | 11 |
| 25일 | INT | 11 |
| 26일 | INT | 11 |
| 27일 | INT | 11 |
| 28일 | INT | 11 |
| 29일 | INT | 11 |
| 30일 | INT | 11 |
| 31일 | INT | 11 |

## UI Components

### Labels (11)
- `sta_nmCUSTOMER`: 조회년월
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_07`: 15
- `stc_06`: 15
- `sta_recruitFP`: 사원코드
- `stc_01`: 15
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3

### Input Controls (2)
- **Edit** (2): edt_FPnm, edt_FPcd

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 출석
 일수 | 출석일수 |  |
| 2 | 1일 | 1일 |  |
| 3 | 2일 | 2일 |  |
| 4 | 3일 | 3일 |  |
| 5 | 4일 | 4일 |  |
| 6 | 5일 | 5일 |  |
| 7 | 6일 | 6일 |  |
| 8 | 7일 | 7일 |  |
| 9 | 8일 | 8일 |  |
| 10 | 9일 | 9일 |  |
| 11 | 10일 | 10일 |  |
| 12 | 11일 | 11일 |  |
| 13 | 12일 | 12일 |  |
| 14 | 13일 | 13일 |  |
| 15 | 14일 | 14일 |  |
| 16 | 15일 | 15일 |  |
| 17 | 16일 | 16일 |  |
| 18 | 17일 | 17일 |  |
| 19 | 18일 | 18일 |  |
| 20 | 19일 | 19일 |  |
| 21 | 20일 | 20일 |  |
| 22 | 21일 | 21일 |  |
| 23 | 22일 | 22일 |  |
| 24 | 23일 | 23일 |  |
| 25 | 24일 | 24일 |  |
| 26 | 25일 | 25일 |  |
| 27 | 26일 | 26일 |  |
| 28 | 27일 | 27일 |  |
| 29 | 28일 | 28일 |  |
| 30 | 29일 | 29일 |  |
| 31 | 30일 | 30일 |  |
| 32 | 31일 | 31일 |  |
|  | 월 | 월 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
