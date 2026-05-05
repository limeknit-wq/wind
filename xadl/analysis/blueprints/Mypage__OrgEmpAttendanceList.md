# Mypage\OrgEmpAttendanceList.xfdl

## API Calls (1)

**1. line 55** — callback: `fn_afterSearch`
- inDatasets: ds_input_EAL=ds_input_EAL
- outDatasets: ds_lastDay=ds_output_EAL_1, ds_list=ds_output_EAL_2

## DTOs (Datasets)

### `ds_input_EAL` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 20 |
| 조회년월 | STRING | 12 |
| 사원코드 | STRING | 20 |

### `ds_list` (38 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 점포명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 직책 | STRING | 20 |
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

### Labels (14)
- `sta_dept`: 조직
- `sta_nmCUSTOMER`: 조회년월
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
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
| 1 | 지사 | 지사명 |  |
| 2 | 지점 | 점포명 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 사원명 | 사원명 |  |
| 5 | 직책 | 직책 |  |
| 6 | 출석
 일수 | 출석일수 |  |
| 7 | 1일 | 1일 |  |
| 8 | 2일 | 2일 |  |
| 9 | 3일 | 3일 |  |
| 10 | 4일 | 4일 |  |
| 11 | 5일 | 5일 |  |
| 12 | 6일 | 6일 |  |
| 13 | 7일 | 7일 |  |
| 14 | 8일 | 8일 |  |
| 15 | 9일 | 9일 |  |
| 16 | 10일 | 10일 |  |
| 17 | 11일 | 11일 |  |
| 18 | 12일 | 12일 |  |
| 19 | 13일 | 13일 |  |
| 20 | 14일 | 14일 |  |
| 21 | 15일 | 15일 |  |
| 22 | 16일 | 16일 |  |
| 23 | 17일 | 17일 |  |
| 24 | 18일 | 18일 |  |
| 25 | 19일 | 19일 |  |
| 26 | 20일 | 20일 |  |
| 27 | 21일 | 21일 |  |
| 28 | 22일 | 22일 |  |
| 29 | 23일 | 23일 |  |
| 30 | 24일 | 24일 |  |
| 31 | 25일 | 25일 |  |
| 32 | 26일 | 26일 |  |
| 33 | 27일 | 27일 |  |
| 34 | 28일 | 28일 |  |
| 35 | 29일 | 29일 |  |
| 36 | 30일 | 30일 |  |
| 37 | 31일 | 31일 |  |
|  | 본부 | 본부명 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
