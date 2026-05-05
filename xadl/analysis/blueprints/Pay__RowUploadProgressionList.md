# Pay\RowUploadProgressionList.xfdl

## API Calls (1)

**1. line 68** — callback: `fn_afterSearch`
- args: `"구분=s 업적년월="+sDate`
- outDatasets: ds_list=ds_out_payupload

## DTOs (Datasets)

### `ds_list` (9 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 보험사코드 | STRING | 10 |
| 보험사명 | STRING | 50 |
| 마감여부 | STRING | 50 |
| 지사오픈여부 | STRING | 10 |
| 비고 | STRING | 500 |
| 등록사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 등록일자 | STRING | 22 |

### `ds_openCD` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 10 |
| 코드명 | STRING | 20 |

## UI Components

### Labels (8)
- `stc_40`: 15
- `sta_cdParentSearch`: 업적년월
- `stc_09`: 20
- `stc_00`: 15
- `stc_35`: 10
- `stc_01`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | 업적년월 | yyyy-MM |
| 2 | 보험사 | 보험사명 |  |
| 3 | 건벌업로드작업상태 | 건별마감 |  |
| 3 | 작업상태 | 건별마감 |  |
| 4 | 비고 | 건별마감_비고 |  |
| 5 | 지사수수료정산 | 수수료정산 |  |
| 5 | 마감
 상태 | 수수료정산 |  |
| 6 | 지사
 오픈 | 수수료정산_지사오픈 |  |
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
