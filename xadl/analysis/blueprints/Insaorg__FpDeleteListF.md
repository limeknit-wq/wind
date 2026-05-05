# Insaorg\FpDeleteListF.xfdl

## API Calls (2)

**1. line 42** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 69** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_input` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 기준년월 | STRING | 10 |

### `ds_list` (11 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 회사명 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 입사일자 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 해촉일자 | STRING | 256 |

## UI Components

### Labels (10)
- `stc_15`: 10
- `stc_35`: 10
- `stc_09`: 20
- `sta_FP00`: 기준년월
- `stc_00`: 15
- `stc_40`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 후보자 삭제리스트
- `stc_00`: 10
- `Static00`: * 해당 리스트는 기준년월의 1일 기준 자료입니다.

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 회사명 | 회사명 |  |
| 3 | 사업단명 | 사업단명 |  |
| 4 | 본부명 | 본부명 |  |
| 5 | 지점명 | 지점명 |  |
| 6 | 센터명 | 센터명 |  |
| 7 | 팀명 | 팀명 |  |
| 8 | 입사일자 | 입사일자 |  |
| 9 | 위촉일자 | 위촉일자 |  |
| 10 | 해촉일자 | 해촉일자 |  |
| 11 | 계약유무 | 계약유무 |  |
| 12 | 사용인유무 | 사용인유무 |  |
| 13 | 수수료지급여부 | 수수료지급여부 |  |
|  | 사원코드 | 사원코드 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
