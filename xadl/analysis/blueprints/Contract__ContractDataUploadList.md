# Contract\ContractDataUploadList.xfdl

## API Calls (2)

**1. line 59** — callback: `fn_afterSearch`
- outDatasets: ds_list=ds_output

**2. line 108** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_dateGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 10 |
| 코드명 | STRING | 50 |

### `ds_list` (11 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 10 |
| 보험사명 | STRING | 40 |
| 보험사구분 | STRING | 60 |
| 신계약업로드일자 | STRING | 20 |
| 수금반영일자 | STRING | 10 |
| 수금업로드일자 | STRING | 20 |
| 보유반영기준월 | STRING | 10 |
| 보유업로드일자 | STRING | 10 |
| 비고 | STRING | 200 |
| 최종작업일 | STRING | 10 |
| 색상 | STRING | 256 |

## UI Components

### Labels (20)
- `stc_40`: 15
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `sta_cdParentSearch`: 작성일자
- `stc_00`: 15
- `stc_01`: 5
- `Static00`: ※ 메가넷 본사DATA 업로드 일정은 [필독]사용방법 버튼을 누르시면 월 업로드 일정이 첨부되어있습니다. 해당 일정 참고 하시기바랍니다
- `Static01`: ※ 수금데이터 반영 일정은 원수사 사정에 의하여 일부 변동 및 반영시점이 변경 될 수 있습니다.
- `Static02`: ※ 수금데이터 업로드는 15일, 20일, 25일, 말일자 를 기준으로 업로드가 진행됩니다.
- `Static03`: ※ 동양생명, DB생명, 라이나생명, 삼성생명, DB손보,메리츠화재, MG손보 의 경우 원수사 최종 수금 반영 시점이 D+3일 입니다.
- `stc_02`: 15
- `stc_03`: 15
- `stc_04`: 15
- `stc_05`: 15
- `stc_06`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3
- `st_STitle`: 메가넷업로드현황
- `stc_00`: 15

### Input Controls (4)
- **Edit** (1): edt_baseYYMM
- **Combo** (1): cbo_appDate
- **Calendar** (2): cal_workDate, cal_upWorkDate

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 보험사명 |  |
| 2 | 신계약
 업로드
 작업일자 | 신계약업로드일자 |  |
| 3 | 수금 | 수금반영일자 |  |
| 3 | 수금반영일자 | 수금반영일자 |  |
| 4 | 업로드
 작업일자 | 수금업로드일자 |  |
| 5 | 보유 | 보유반영기준월 |  |
| 5 | 반영기준월 | 보유반영기준월 |  |
| 6 | 업로드
 작업일자 | 보유업로드일자 |  |
| 7 | 비고 | 비고 |  |
|  | 구분 | 보험사구분 |  |

### Buttons (9)
- `btn_baseYYMM`: **반영기준월 일괄 적용** → `fn_appBatch`
- `btn_upWorkDate`: **보유 업로드 작업일자 일괄 적용** → `fn_appBatch`
- `btn_appDate`: **수금반영일자 일괄 적용** → `fn_appBatch`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_edit`: **수정** → `fn_edit`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
