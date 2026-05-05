# Account\FPWithHoldingReportList.xfdl

## API Calls (1)

**1. line 47** — callback: `fn_afterSearch`
- args: `"업적년월="+sDate`
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_list` (9 cols)

| Column | Type | Size |
|---|---|---|
| 지사 | STRING | 50 |
| 등록인원 | BIGDECIMAL | 20 |
| 등록자신고액 | BIGDECIMAL | 20 |
| 미등록인원 | BIGDECIMAL | 20 |
| 미등록자신고액 | BIGDECIMAL | 20 |
| 퇴사자인원 | BIGDECIMAL | 20 |
| 퇴사자신고액 | BIGDECIMAL | 20 |
| 임원및관리자인원 | BIGDECIMAL | 20 |
| 임원및관리자신고액 | BIGDECIMAL | 20 |

## UI Components

### Labels (9)
- `stc_40`: 15
- `stc_35`: 10
- `stc_18`: 20
- `stc_01`: 15
- `sta_wonsusa`: 업적년월
- `stc_05`: 10
- `stc_00`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 등록자 | 등록인원 |  |
| 1 | 인원 | 등록인원 |  |
| 2 | 신고액 | 등록자신고액 |  |
| 3 | 미등록자 | 미등록인원 |  |
| 3 | 인원 | 미등록인원 |  |
| 4 | 신고액 | 미등록자신고액 |  |
| 5 | 퇴사자 | 퇴사자인원 |  |
| 5 | 인원 | 퇴사자인원 |  |
| 6 | 신고액 | 퇴사자신고액 |  |
| 7 | 관리자(지사장,총무외) | 임원및관리자인원 |  |
| 7 | 인원 | 임원및관리자인원 |  |
| 8 | 신고액 | 임원및관리자신고액 |  |
|  | 지사 | 지사 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규**
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
