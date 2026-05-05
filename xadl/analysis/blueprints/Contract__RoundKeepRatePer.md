# Contract\RoundKeepRatePer.xfdl

## API Calls (1)

**1. line 115** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (9 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| CD_DEPT01 | STRING | 256 |
| CD_DEPT02 | STRING | 256 |
| CD_DEPT03 | STRING | 256 |
| CD_DEPT04 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 기준년월 | STRING | 256 |
| 월마감기준 | STRING | 256 |
| 멘티12차월 | STRING | 256 |

### `ds_list` (70 cols)

| Column | Type | Size |
|---|---|---|
| 모집년월 | STRING | 256 |
| 모집고02 | BIGDECIMAL | 256 |
| 유지고02 | BIGDECIMAL | 256 |
| 유지율02 | BIGDECIMAL | 256 |
| 모집고03 | BIGDECIMAL | 256 |
| 유지고03 | BIGDECIMAL | 256 |
| 유지율03 | BIGDECIMAL | 256 |
| 모집고04 | BIGDECIMAL | 256 |
| 유지고04 | BIGDECIMAL | 256 |
| 유지율04 | BIGDECIMAL | 256 |
| 모집고05 | BIGDECIMAL | 256 |
| 유지고05 | BIGDECIMAL | 256 |
| 유지율05 | BIGDECIMAL | 256 |
| 모집고06 | BIGDECIMAL | 256 |
| 유지고06 | BIGDECIMAL | 256 |
| 유지율06 | BIGDECIMAL | 256 |
| 모집고07 | BIGDECIMAL | 256 |
| 유지고07 | BIGDECIMAL | 256 |
| 유지율07 | BIGDECIMAL | 256 |
| 모집고08 | BIGDECIMAL | 256 |
| 유지고08 | BIGDECIMAL | 256 |
| 유지율08 | BIGDECIMAL | 256 |
| 모집고09 | BIGDECIMAL | 256 |
| 유지고09 | BIGDECIMAL | 256 |
| 유지율09 | BIGDECIMAL | 256 |
| 모집고10 | BIGDECIMAL | 256 |
| 유지고10 | BIGDECIMAL | 256 |
| 유지율10 | BIGDECIMAL | 256 |
| 모집고11 | BIGDECIMAL | 256 |
| 유지고11 | BIGDECIMAL | 256 |
| 유지율11 | BIGDECIMAL | 256 |
| 모집고12 | BIGDECIMAL | 256 |
| 유지고12 | BIGDECIMAL | 256 |
| 유지율12 | BIGDECIMAL | 256 |
| 모집고13 | BIGDECIMAL | 256 |
| 유지고13 | BIGDECIMAL | 256 |
| 유지율13 | BIGDECIMAL | 256 |
| 모집고14 | BIGDECIMAL | 256 |
| 유지고14 | BIGDECIMAL | 256 |
| 유지율14 | BIGDECIMAL | 256 |
| 모집고15 | BIGDECIMAL | 256 |
| 유지고15 | BIGDECIMAL | 256 |
| 유지율15 | BIGDECIMAL | 256 |
| 모집고16 | BIGDECIMAL | 256 |
| 유지고16 | BIGDECIMAL | 256 |
| 유지율16 | BIGDECIMAL | 256 |
| 모집고17 | BIGDECIMAL | 256 |
| 유지고17 | BIGDECIMAL | 256 |
| 유지율17 | BIGDECIMAL | 256 |
| 모집고18 | BIGDECIMAL | 256 |
| 유지고18 | BIGDECIMAL | 256 |
| 유지율18 | BIGDECIMAL | 256 |
| 모집고19 | BIGDECIMAL | 256 |
| 유지고19 | BIGDECIMAL | 256 |
| 유지율19 | BIGDECIMAL | 256 |
| 모집고20 | BIGDECIMAL | 256 |
| 유지고20 | BIGDECIMAL | 256 |
| 유지율20 | BIGDECIMAL | 256 |
| 모집고21 | BIGDECIMAL | 256 |
| 유지고21 | BIGDECIMAL | 256 |
| 유지율21 | BIGDECIMAL | 256 |
| 모집고22 | BIGDECIMAL | 256 |
| 유지고22 | BIGDECIMAL | 256 |
| 유지율22 | BIGDECIMAL | 256 |
| 모집고23 | BIGDECIMAL | 256 |
| 유지고23 | BIGDECIMAL | 256 |
| 유지율23 | BIGDECIMAL | 256 |
| 모집고24 | BIGDECIMAL | 256 |
| 유지고24 | BIGDECIMAL | 256 |
| 유지율24 | BIGDECIMAL | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (19)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_08`: 5
- `stc_00`: 15
- `sta_dept`: 조직
- `sta_recruitFP`: FP
- `stc_01`: 15
- `stc_07`: 15
- `sta_payNum00`: 월마감기준
- `stc_18`: 15
- `stc_04`: 5
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 조회건수
- `stc_01`: 10
- `stc_15`: 10
- `sta_monthCal`: 산출월
- `stc_05`: 15
- `stc_00`: 15

### Input Controls (4)
- **Edit** (2): edt_recruitFP_cd, edt_recruitFP_nm
- **Radio** (1): rdo_endGbn
- **CheckBox** (1): chk_mentee12m

### Combo/Radio Options
- **rdo_endGbn** (Radio): 확정=확정 | 응당=응당

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 회차 유지율 | 유지율02 | 0.0 |
| 1 | 2회 | 유지율02 | 0.0 |
| 2 | 3회 | 유지율03 | 0.0 |
| 3 | 4회 | 유지율04 | 0.0 |
| 4 | 5회 | 유지율05 | 0.0 |
| 5 | 6회 | 유지율06 | 0.0 |
| 6 | 7회 | 유지율07 | 0.0 |
| 7 | 8회 | 유지율08 | 0.0 |
| 8 | 9회 | 유지율09 | 0.0 |
| 9 | 10회 | 유지율10 | 0.0 |
| 10 | 11회 | 유지율11 | 0.0 |
| 11 | 12회 | 유지율12 | 0.0 |
| 12 | 13회 | 유지율13 | 0.0 |
| 13 | 14회 | 유지율14 | 0.0 |
| 14 | 15회 | 유지율15 | 0.0 |
| 15 | 16회 | 유지율16 | 0.0 |
| 16 | 17회 | 유지율17 | 0.0 |
| 17 | 18회 | 유지율18 | 0.0 |
| 18 | 19회 | 유지율19 | 0.0 |
| 19 | 20회 | 유지율20 | 0.0 |
| 20 | 21회 | 유지율21 | 0.0 |
| 21 | 22회 | 유지율22 | 0.0 |
| 22 | 23회 | 유지율23 | 0.0 |
| 23 | 24회 | 유지율24 | 0.0 |
|  | 모집년월 | 모집년월 |  |

### Buttons (7)
- `btn_initRecruitFP`: **..** → `div_search_btn_initRecruitFP_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
