# Pay\PayEmpReserveF_FF.xfdl

## API Calls (3)

**1. line 102** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_in_tree
- outDatasets: ds_tree=ds_output

**2. line 170** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**3. line 226** — callback: `fn_afterSave`
- args: `"업적년월="+yyyyMM`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_in_tree` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 256 |
| sGbn | STRING | 256 |

### `ds_input` (8 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 구분 | STRING | 256 |
| 사업단코드 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 센터코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_inputDel` (5 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 사업단코드 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 센터코드 | STRING | 256 |

### `ds_list` (20 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 256 |
| 업적년월 | STRING | 256 |
| 사업단코드 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터코드 | STRING | 256 |
| 센터명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직급코드 | STRING | 256 |
| 직급명 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 적립율 | STRING | 256 |
| 적립금한도액 | STRING | 256 |
| 구분 | STRING | 256 |

### `ds_tree` (7 cols)

| Column | Type | Size |
|---|---|---|
| lvl | INT | 11 |
| 점포코드 | STRING | 50 |
| 점포명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| NM_CODE | STRING | 40 |
| 퇴직색상 | STRING | 30 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (16)
- `stc_40`: 10
- `st_STitle`: 규정등록
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `sta_gbnDt01`: 사원
- `stc_16`: 10
- `stc_01`: 10
- `stc_02`: 20
- `st_STitle00`: 조직
- `stc_01`: 3
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `Static00`: 업적년월
- `stc_01`: 15

### Input Controls (5)
- **Edit** (2): edt_empNo, edt_empNm
- **Combo** (1): cmb_appAll
- **CheckBox** (1): chk_closeYn
- **MaskEdit** (1): mea_appAll

### Combo/Radio Options
- **cmb_appAll** (Combo): 적립율=적립율 | 적립금한도액=적립금한도액

### UI ↔ Dataset Bindings (2)
- `div_search.edt_empNo.value` ↔ `ds_input.사원코드`
- `div_search.edt_empNm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 센터 | 센터명 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 직급명 | 직급명 |  |
| 8 | 재직구분 | 재직구분 |  |
| 9 | 업적년월 | 종료일자 | yyyy-MM |
| 10 | 적립율 | 적립율 | ##0.00 |
| 11 | 적립금한도액 | 적립금한도액 |  |
|  |  | 규정삭제 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 센터 | 센터명 |  |
| 4 | 사원코드 | 사원코드 |  |
| 5 | 사원명 | 사원명 |  |
| 6 | 직급명 | 직급명 |  |
| 7 | 재직구분 | 재직구분 |  |
| 8 | 업적년월 | 종료일자 | yyyy-MM |
| 9 | 적립율 | 적립율 | ##0.00 |
| 10 | 적립금한도액 | 적립금한도액 |  |
|  | 사업단 | 사업단명 |  |

### Buttons (12)
- `btn_AllDel`: **전체삭제** → `btn_allDel_onclick`
- `btn_ruleCopy`: **복사** → `btn_ruleCopy_onclick`
- `btn_initCollectSw`: **..** → `div_search_btn_initCollectSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_ruleCopy00`: **전월복사** → `btn_ruleCopy00_onclick`
- `btn_appAll`: **일괄처리** → `btn_appAll_onclick`
- `btn_basicSet`: **기초설정** → `btn_basicSet_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
