# Contract\ProductCompareExplain.xfdl

## API Calls (2)

**1. line 107** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 252** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 출력번호 | STRING | 256 |

### `ds_list` (15 cols)

| Column | Type | Size |
|---|---|---|
| IDX | STRING | 256 |
| 본부 | STRING | 50 |
| 지사 | STRING | 50 |
| 지점 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 직책 | STRING | 30 |
| 계약자 | STRING | 255 |
| 생년월일 | DATE | 255 |
| 보험사 | STRING | 255 |
| 상품 | STRING | 255 |
| 등록일자 | STRING | 256 |
| 신청사원명 | STRING | 256 |
| STATUS_CD | STRING | 256 |
| INSURE_NUM | STRING | 256 |

## UI Components

### Labels (18)
- `stc_09`: 20
- `stc_35`: 10
- `stc_06`: 10
- `stc_04`: 5
- `stc_07`: 20
- `sta_dept`: 조직
- `stc_00`: 15
- `stc_10`: 15
- `sta_date02`: 등록일자
- `sta_recruitFP`: 설계사
- `stc_01`: 15
- `stc_02`: 15
- `stc_11`: 15
- `sta_cdParentSearch01`: 출력번호
- `stc_08`: 15
- `stc_40`: 15
- `stc_04`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (3)
- **Edit** (3): edt_FPemp, edt_FPnm, edt_PrintNo

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부 |  |
| 2 | 지사 | 지사 |  |
| 3 | 지점 | 지점 |  |
| 4 | 사원코드 | 사원코드 |  |
| 5 | 사원명 | 사원명 |  |
| 6 | 직책 | 직책 |  |
| 7 | 출력번호 | IDX |  |
| 8 | 계약자 | 계약자 |  |
| 9 | 생년월일 | 생년월일 |  |
| 10 | 보험사 | 보험사 |  |
| 11 | 상품 | 상품 |  |
| 12 | 등록일 | 등록일자 |  |
|  | No |  |  |

### Buttons (7)
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
