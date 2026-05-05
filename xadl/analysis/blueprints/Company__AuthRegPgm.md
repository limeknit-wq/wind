# Company\AuthRegPgm.xfdl

## API Calls (6)

**1. line 77** — callback: `fn_afterSearch`
- args: `MOD=L`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 126** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 237** — callback: ``
- args: `MOD=C`
- outDatasets: ds_combo=ds_output

**4. line 257** — callback: ``
- args: `구분=s1 구분2=s2`
- outDatasets: ds_syAuth=ds_output", ds_orgAuth=ds_output2

**5. line 283** — callback: `fn_afterSearch2`
- args: `"MOD=S 권한코드="+sRowData`
- outDatasets: ds_sawon=ds_output

**6. line 326** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_sawon:U

## DTOs (Datasets)

### `ds_cmpGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 값 | STRING | 256 |

### `ds_combo` (2 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 10 |
| 권한명 | STRING | 50 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 조직레벨 | STRING | 10 |
| 회사구분 | STRING | 256 |

### `ds_list` (12 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 5 |
| 권한명 | STRING | 50 |
| 권한분류 | STRING | 10 |
| 조직권한레벨 | STRING | 10 |
| 권한조회명칭 | STRING | 256 |
| 사용여부 | STRING | 1 |
| 순서 | INT | 20 |
| 회사구분 | STRING | 256 |
| 구분1 | STRING | 256 |
| 구분1_순서 | STRING | 256 |
| 구분2 | STRING | 256 |
| 구분2_순서 | STRING | 256 |

### `ds_orgAuth` (3 cols)

| Column | Type | Size |
|---|---|---|
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |

### `ds_sawon` (10 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 직책 | STRING | 10 |
| 권한코드 | STRING | 10 |
| 조직권한코드 | STRING | 256 |
| 로그인여부 | STRING | 256 |
| 조직권한명 | STRING | 256 |

### `ds_syAuth` (5 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 256 |
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (13)
- `stc_40`: 15
- `sta_cdParentSearch`: 조직레벨(분류)
- `stc_09`: 20
- `stc_15`: 10
- `stc_00`: 15
- `stc_35`: 10
- `sta_cdParentSearch00`: 회사구분
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3
- `st_STitle`: 권한리스트 [직책]
- `st_STitle00`: 사원리스트
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3

### Input Controls (2)
- **Combo** (2): cbo_gbn, Combo00

### Combo/Radio Options
- **Combo00** (Combo): -전체- | 공용=공용 | csLife=csLife

### UI ↔ Dataset Bindings (1)
- `div_search.Combo00.value` ↔ `ds_input.회사구분`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 권한[직책]명 | 권한명 |  |
| 2 | 권한분류(조직권한) | 권한분류 |  |
| 3 | 분류코드 | 권한분류 |  |
| 4 | 사용여부 | 사용여부 |  |
| 5 | 권한조회명칭 | 권한조회명칭 |  |
| 6 | 기본순서 | 순서 |  |
| 7 | 구분1 | 구분1 |  |
| 8 | 구분1_순서 | 구분1_순서 |  |
| 9 | 구분2 | 구분2 |  |
| 10 | 구분2_순서 | 구분2_순서 |  |
|  | 권한코드 | 권한코드 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지사 | 지사명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 사원명 | 사원명 |  |
| 5 | 직책 | 직책 |  |
| 6 | 권한(메뉴권한) | 권한코드 |  |
| 7 | 조직권한 | 조직권한명 |  |
| 8 | 로그인여부 | 로그인여부 |  |
|  | 본부 | 본부명 |  |

### Buttons (9)
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_edit`: **수정** → `fn_edit`
- `btn_save`: **저장** → `fn_save`
- `btn_03`: **권한변경(저장)** → `btn_03_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
