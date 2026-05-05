# Insaorg\DigitalSignatureExF.xfdl

## API Calls (2)

**1. line 85** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 123** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 사원코드 | STRING | 256 |

### `ds_list` (16 cols)

| Column | Type | Size |
|---|---|---|
| 사업단 | STRING | 255 |
| 본부 | STRING | 255 |
| 지점 | STRING | 255 |
| 센터 | STRING | 255 |
| 팀 | STRING | 255 |
| 사업단명 | STRING | 255 |
| 본부명 | STRING | 255 |
| 지점명 | STRING | 255 |
| 센터명 | STRING | 255 |
| 팀명 | STRING | 255 |
| 사원코드 | STRING | 255 |
| 사원명 | STRING | 255 |
| 등록기준사업단코드 | STRING | 255 |
| 등록기준사업단명 | STRING | 255 |
| 비고 | STRING | 255 |
| 등록일자 | STRING | 255 |

## UI Components

### Labels (18)
- `stc_40`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_11`: 20
- `stc_01`: 15
- `sta_recruitFP`: 사원
- `stc_04`: 5
- `stc_05`: 20
- `stc_06`: 15
- `sta_FP01`: 조직
- `sta_state`: 등록일자
- `stc_02`: 15
- `stc_07`: ※ 전자서명이 최종완료된 사원은 등록/삭제 불가능
- `stc_00`: 10
- `st_STitle`: 전자서명 예외사원관리

### Input Controls (2)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 본부명 |  |
| 2 | 지점명 | 지점명 |  |
| 3 | 센터(팀)명 | 센터명 |  |
| 4 | 팀명 | 팀명 |  |
| 5 | 등록시점 
사업단명 | 등록기준사업단명 |  |
| 6 | 사원코드 | 사원코드 |  |
| 7 | 사원명 | 사원명 |  |
| 9 | 등록일자 | 등록일자 | yyyy-MM-dd |
|  | 사업단명 | 사업단명 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
