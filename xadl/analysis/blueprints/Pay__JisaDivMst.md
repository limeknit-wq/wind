# Pay\JisaDivMst.xfdl

## API Calls (3)

**1. line 56** — callback: `fn_afterSearch`
- args: `"조직코드="+sDeptCd+" 반영유형s="+sType+" 분담금대상여부="+sGbn`
- outDatasets: ds_list=ds_output_div

**2. line 101** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 200** — callback: `fn_afterSave`
- args: `"업적년월="+sYYMM`

## DTOs (Datasets)

### `ds_divType` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_divType00` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_divyn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 20 |
| 값 | STRING | 20 |

### `ds_list` (24 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 점포코드 | STRING | 256 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 256 |
| 분담금대상여부 | STRING | 1 |
| 수수료총액 | FLOAT | 256 |
| 정산월초 | FLOAT | 256 |
| 분담금총액 | FLOAT | 20 |
| 생보분담율 | STRING | 10 |
| 생보분담금 | FLOAT | 20 |
| 손보분담율 | STRING | 10 |
| 손보분담금 | FLOAT | 20 |
| 자동차분담율 | STRING | 10 |
| 자동차분담금 | FLOAT | 20 |
| 일반분담율 | STRING | 10 |
| 일반분담금 | FLOAT | 20 |
| 구지사분담율 | STRING | 10 |
| 구지사분담금 | FLOAT | 20 |
| 비고 | STRING | 100 |
| 업로드 | STRING | 1 |
| 반영유형 | STRING | 3 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (14)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority02`: 분담금대상여부
- `stc_01`: 15
- `sta_cdAuthority00`: 반영유형
- `stc_02`: 15
- `stc_40`: 15
- `stc_02`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `Static00`:  혼합사용(B) 타입시, 자동계산을 적용하려면, 분담율 = 'N' 으로 셋팅, 분담율 적용안하면=0 으로 셋팅

### Input Controls (2)
- **Combo** (2): cbo_cdType, Combo00

### Combo/Radio Options
- **cbo_cdType** (Combo): - 전체 - | T=예 | F=아니오

### UI ↔ Dataset Bindings (1)
- `div_search.cbo_cdType.value` ↔ `ds_input.직할여부`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지사명 | 지사명 |  |
| 2 | 지사코드 | 점포코드 |  |
| 3 | 지사장 | 사원코드 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 사원명 | 사원명 |  |
| 6 |  분담금 대상여부 | 분담금대상여부 |  |
| 7 | 반영유형 | 반영유형 |  |
| 8 | 생보분담율 | 생보분담율 |  |
| 9 | 손보분담율 | 손보분담율 |  |
| 10 | 자동차분담율 | 자동차분담율 |  |
| 11 | 일반분담율 | 일반분담율 |  |
| 12 | 구지사분담율 | 구지사분담율 |  |
| 13 | 비고 | 비고 |  |
|  | 조직정보 | 본부명 |  |
|  | 본부명 | 본부명 |  |

### Buttons (11)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_uploadExcel`: **csLife 지사분담금 엑셀 업로드** → `btn_uploadExcel_onclick`
- `btn_downExcel`: **양식 다운로드** → `btn_downExcel_onclick`
- `btn_02`: **행추가** → `btn_02_onclick`
- `btn_01`: **행삭제** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
