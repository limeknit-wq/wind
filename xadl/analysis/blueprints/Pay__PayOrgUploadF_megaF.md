# Pay\PayOrgUploadF_megaF.xfdl

## API Calls (2)

**1. line 66** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_payContract=ds_output

**2. line 228** — callback: `fn_afterSave`

## DTOs (Datasets)

### `ds_in_del` (2 cols)

| Column | Type | Size |
|---|---|---|
| 마감월 | STRING | 8 |
| 본부코드 | STRING | 15 |

### `ds_input` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 마감월 | STRING | 8 |

### `ds_payContract` (37 cols)

| Column | Type | Size |
|---|---|---|
| 마감월 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| SEQ | STRING | 256 |
| 생보관리자코드1 | STRING | 256 |
| 생보소장명 | STRING | 256 |
| 생보관리자코드2 | STRING | 256 |
| 생보지점장명 | STRING | 256 |
| 생보관리자코드3 | STRING | 256 |
| 생보지사장명 | STRING | 256 |
| 생보관리자코드4 | STRING | 256 |
| 생보H지사장명 | STRING | 256 |
| 생보관리자코드5 | STRING | 256 |
| 생보본부장명 | STRING | 256 |
| 생보관리자코드6 | STRING | 256 |
| 생보S본부장명 | STRING | 256 |
| 생보관리자코드7 | STRING | 256 |
| 생보사업단장명 | STRING | 256 |
| 손보관리자코드1 | STRING | 256 |
| 손보소장명 | STRING | 256 |
| 손보관리자코드2 | STRING | 256 |
| 손보지점장명 | STRING | 256 |
| 손보관리자코드3 | STRING | 256 |
| 손보지사장명 | STRING | 256 |
| 손보관리자코드4 | STRING | 256 |
| 손보H지사장명 | STRING | 256 |
| 손보관리자코드5 | STRING | 256 |
| 손보본부장명 | STRING | 256 |
| 손보관리자코드6 | STRING | 256 |
| 손보S본부장명 | STRING | 256 |
| 손보관리자코드7 | STRING | 256 |
| 손보사업단장명 | STRING | 256 |
| 비고 | STRING | 256 |
| 등록사원코드 | STRING | 256 |
| 수정사원코드 | STRING | 256 |

### `ds_upstate` (2 cols)

| Column | Type | Size |
|---|---|---|
| 건수 | STRING | 256 |
| 메세지 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (11)
- `stc_35`: 10
- `stc_18`: 20
- `stc_05`: 10
- `sta_wonsusa00`: 업적년월
- `stc_00`: 15
- `stc_03`: 15
- `sta_wonsusa01`: 선택
- `stc_01`: 15
- `stc_40`: 15
- `stc_02`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (1)
- **Radio** (1): rdo_type

### Combo/Radio Options
- **rdo_type** (Radio): 신규=신규 | 추가=추가

### Grid Columns

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | NM_CODE |  |
|  | 보험사코드 | CD_CODE |  |

**`grid_exSample` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 시작일자 | 시작일자 |  |
| 4 | 종료일자 | 종료일자 |  |
| 5 | SEQ | SEQ |  |
| 6 | 생보소장 | 생보관리자코드1 |  |
| 7 | 생보소장명 | 생보소장명 |  |
| 8 | 생보지점장 | 생보관리자코드2 |  |
| 9 | 생보지점장명 | 생보지점장명 |  |
| 10 | 생보지사장 | 생보관리자코드3 |  |
| 11 | 생보지사장명 | 생보지사장명 |  |
| 12 | 생보H지사장 | 생보관리자코드4 |  |
| 13 | 생보H지사장명 | 생보H지사장명 |  |
| 14 | 생보본부장 | 생보관리자코드5 |  |
| 15 | 생보본부장명 | 생보본부장명 |  |
| 16 | 생보S본부장 | 생보관리자코드6 |  |
| 17 | 생보S본부장명 | 생보S본부장명 |  |
| 18 | 생보사업단장 | 생보관리자코드7 |  |
| 19 | 생보사업단장명 | 생보사업단장명 |  |
| 20 | 손보소장 | 손보관리자코드1 |  |
| 21 | 손보소장명 | 손보소장명 |  |
| 22 | 손보지점장 | 손보관리자코드2 |  |
| 23 | 손보지점장명 | 손보지점장명 |  |
| 24 | 손보지사장 | 손보관리자코드3 |  |
| 25 | 손보지사장명 | 손보지사장명 |  |
| 26 | 손보H지사장 | 손보관리자코드4 |  |
| 27 | 손보H지사장명 | 손보H지사장명 |  |
| 28 | 손보본부장 | 손보관리자코드5 |  |
| 29 | 손보본부장명 | 손보본부장명 |  |
| 30 | 손보S본부장 | 손보관리자코드6 |  |
| 31 | 손보S본부장명 | 손보S본부장명 |  |
| 32 | 손보사업단장 | 손보관리자코드7 |  |
| 33 | 손보사업단장명 | 손보사업단장명 |  |
| 34 | 비고 | 비고 |  |
|  | 마감월 | 마감월 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 시작일자 | 시작일자 |  |
| 4 | 종료일자 | 종료일자 |  |
| 5 | SEQ | SEQ |  |
| 6 | 생보관리자코드1 | 생보관리자코드1 |  |
| 7 | 생보소장명 | 생보소장명 |  |
| 8 | 생보관리자코드2 | 생보관리자코드2 |  |
| 9 | 생보지점장명 | 생보지점장명 |  |
| 10 | 생보관리자코드3 | 생보관리자코드3 |  |
| 11 | 생보지사장명 | 생보지사장명 |  |
| 12 | 생보관리자코드4 | 생보관리자코드4 |  |
| 13 | 생보H지사장명 | 생보H지사장명 |  |
| 14 | 생보관리자코드5 | 생보관리자코드5 |  |
| 15 | 생보본부장명 | 생보본부장명 |  |
| 16 | 생보관리자코드6 | 생보관리자코드6 |  |
| 17 | 생보S본부장명 | 생보S본부장명 |  |
| 18 | 생보관리자코드7 | 생보관리자코드7 |  |
| 19 | 생보사업단장명 | 생보사업단장명 |  |
| 20 | 손보관리자코드1 | 손보관리자코드1 |  |
| 21 | 손보소장명 | 손보소장명 |  |
| 22 | 손보관리자코드2 | 손보관리자코드2 |  |
| 23 | 손보지점장명 | 손보지점장명 |  |
| 24 | 손보관리자코드3 | 손보관리자코드3 |  |
| 25 | 손보지사장명 | 손보지사장명 |  |
| 26 | 손보관리자코드4 | 손보관리자코드4 |  |
| 27 | 손보H지사장명 | 손보H지사장명 |  |
| 28 | 손보관리자코드5 | 손보관리자코드5 |  |
| 29 | 손보본부장명 | 손보본부장명 |  |
| 30 | 손보관리자코드6 | 손보관리자코드6 |  |
| 31 | 손보S본부장명 | 손보S본부장명 |  |
| 32 | 손보관리자코드7 | 손보관리자코드7 |  |
| 33 | 손보사업단장명 | 손보사업단장명 |  |
| 34 | 비고 | 비고 |  |
| 35 | 등록사원코드 | 등록사원코드 |  |
| 36 | 수정사원코드 | 수정사원코드 |  |
|  | 마감월 | 마감월 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_ExcelUP`: **엑셀자료 업로드** → `btn_ExcelUP_onclick`
- `btn_ExcelFormDown`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[range]** `fRow > -1` → 선택한 업적년월만 저장이 가능합니다.
