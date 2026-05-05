# Account\LoanMaster.xfdl

## API Calls (2)

**1. line 98** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_master=ds_output

**2. line 151** — callback: `fn_afterSave`
- args: `"등록사원코드="+gv_userId`
- inDatasets: ds_input=ds_master:U

## DTOs (Datasets)

### `ds_Tax` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 코드값 | STRING | 256 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 256 |
| 지사 | STRING | 256 |
| 상태 | STRING | 256 |
| 작업년도 | STRING | 256 |
| 최종상태 | STRING | 256 |

### `ds_master` (27 cols)

| Column | Type | Size |
|---|---|---|
| 본부 | STRING | 256 |
| 지사 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 상태 | STRING | 10 |
| 최종상태 | STRING | 256 |
| 비고 | STRING | 200 |
| 선지급금 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 세전세후 | STRING | 256 |
| 선지급1월 | BIGDECIMAL | 20 |
| 선지급2월 | BIGDECIMAL | 20 |
| 선지급3월 | BIGDECIMAL | 20 |
| 선지급4월 | BIGDECIMAL | 20 |
| 선지급5월 | BIGDECIMAL | 20 |
| 선지급6월 | BIGDECIMAL | 20 |
| 선지급7월 | BIGDECIMAL | 20 |
| 선지급8월 | BIGDECIMAL | 20 |
| 선지급9월 | BIGDECIMAL | 20 |
| 선지급10월 | BIGDECIMAL | 20 |
| 선지급11월 | BIGDECIMAL | 20 |
| 선지급12월 | BIGDECIMAL | 20 |
| 남은금액 | BIGDECIMAL | 20 |
| 작업용남은금액 | BIGDECIMAL | 256 |
| 작업년도 | STRING | 256 |
| 지급일자 | STRING | 256 |

## UI Components

### Labels (17)
- `stc_02`: 3
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 상태
- `stc_01`: 15
- `sta_cdAuthority00`: 상환기준년
- `stc_02`: 15
- `stc_03`: 15
- `stc_40`: 15
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 선입금등록

### Input Controls (2)
- **Combo** (1): cbo_status
- **CheckBox** (1): CheckBox00

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지사 | 지사명 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 5 | 지급일자 | 지급일자 |  |
| 6 | 선지급금 | 선지급금 | #,##0 |
| 7 | 세전
 세후 | 세전세후 |  |
| 8 | 상태 | 상태 |  |
| 9 | 최종
 상태 | 최종상태 |  |
| 10 | 남은금액 | 남은금액 | ##,##0 |
| 11 |  | 선지급1월 | ##,##0 |
| 11 | 1월 | 선지급1월 | ##,##0 |
| 12 | 2월 | 선지급2월 | ##,##0 |
| 13 | 3월 | 선지급3월 | ##,##0 |
| 14 | 4월 | 선지급4월 | ##,##0 |
| 15 | 5월 | 선지급5월 | ##,##0 |
| 16 | 6월 | 선지급6월 | ##,##0 |
| 17 | 7월 | 선지급7월 | ##,##0 |
| 18 | 8월 | 선지급8월 | ##,##0 |
| 19 | 9월 | 선지급9월 | ##,##0 |
| 20 | 10월 | 선지급10월 | ##,##0 |
| 21 | 11월 | 선지급11월 | ##,##0 |
| 22 | 12월 | 선지급12월 | ##,##0 |
| 23 | 비고 | 비고 |  |
|  | 본부 | 본부명 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지사 | 지사명 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 지급일자 | 지급일자 |  |
| 5 | 선지급금 | 선지급금 | #,##0 |
| 6 | 세전
 세후 | 세전세후 |  |
| 7 | 상태 | 상태 |  |
| 8 | 남은금액 | 남은금액 | ##,##0 |
| 9 |  | 선지급1월 | ##,##0 |
| 9 | 1월 | 선지급1월 | ##,##0 |
| 10 | 2월 | 선지급2월 | ##,##0 |
| 11 | 3월 | 선지급3월 | ##,##0 |
| 12 | 4월 | 선지급4월 | ##,##0 |
| 13 | 5월 | 선지급5월 | ##,##0 |
| 14 | 6월 | 선지급6월 | ##,##0 |
| 15 | 7월 | 선지급7월 | ##,##0 |
| 16 | 8월 | 선지급8월 | ##,##0 |
| 17 | 9월 | 선지급9월 | ##,##0 |
| 18 | 10월 | 선지급10월 | ##,##0 |
| 19 | 11월 | 선지급11월 | ##,##0 |
| 20 | 12월 | 선지급12월 | ##,##0 |
| 21 | 비고 | 비고 |  |
|  | 본부 | 본부명 |  |

### Buttons (10)
- `btn_04`: **행삭제** → `btn_del`
- `btn_03`: **행추가** → `btn_add`
- `btn_02`: **행삭제** → `btn_del`
- `btn_01`: **행추가** → `btn_add`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
