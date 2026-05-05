# Pay\PayShareEmpListF.xfdl

## API Calls (1)

**1. line 54** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input:A
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 사원코드 | STRING | 256 |

### `ds_list` (15 cols)

| Column | Type | Size |
|---|---|---|
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 관리사원코드 | STRING | 256 |
| 관리_사원명 | STRING | 256 |
| 관리_본부명 | STRING | 256 |
| 관리_지사명 | STRING | 256 |
| 관리_지점명 | STRING | 256 |
| 관리_팀명 | STRING | 256 |
| 공유_사원코드 | STRING | 256 |
| 공유_사원명 | STRING | 256 |
| 공유_본부먕 | STRING | 256 |
| 공유_지사명 | STRING | 256 |
| 공유_지점명 | STRING | 256 |
| 공유_팀명 | STRING | 256 |
| 공유율 | STRING | 256 |

## UI Components

### Labels (12)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `stc_00`: 10
- `Static02`: 리스트
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `sta_recruitFP`: 관리사원
- `stc_01`: 15
- `stc_37`: 10
- `stc_02`: 20

### Input Controls (2)
- **Edit** (2): edt_empCode, edt_empName

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 증권번호 | 증권번호 |  |
| 2 | 계약관리자 | 관리사원코드 |  |
| 3 | 계약관리자명 | 관리_사원명 |  |
| 4 | 소속 | 관리_본부명 |  |
| 4 | 본부 | 관리_본부명 |  |
| 5 | 지사 | 관리_지사명 |  |
| 6 | 지점 | 관리_지점명 |  |
| 7 | 팀 | 관리_팀명 |  |
| 8 | 공유자 | 공유사원코드 |  |
| 9 | 공유자명 | 공유_사원명 |  |
| 10 | 소속 | 공유_본부명 |  |
| 10 | 본부 | 공유_본부명 |  |
| 11 | 지사 | 공유_지사명 |  |
| 12 | 지점 | 공유_지점명 |  |
| 13 | 팀 | 공유_팀명 |  |
| 14 | 공유율(%) | 공유율 |  |
|  | 보험사명 | 보험사명 |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_empClear`: **...** → `div_search_btn_empClear_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
