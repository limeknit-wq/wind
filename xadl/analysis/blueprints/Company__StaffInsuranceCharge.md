# Company\StaffInsuranceCharge.xfdl

## API Calls (4)

**1. line 65** — callback: ``
- outDatasets: ds_Code=ds_output

**2. line 91** — callback: `fn_afterSearch`
- args: `"사원코드="+sFPcd+" 사원명="+sFPnm`
- outDatasets: ds_list=ds_output

**3. line 182** — callback: `fn_afterSave`
- args: `"NO_MODIFY="+gv_userId`
- inDatasets: ds_input=ds_list:U
- outDatasets: ds_list=ds_output

**4. line 271** — callback: `fn_afterApproval`
- args: `발급구분=A02 발급대상사번="+i_NO_EMP+" 일련번호="+SEQ_NO+" 점포코드="+i_CD_DEPT+" MOD=L`
- outDatasets: ds_approvalLine=ds_output

## DTOs (Datasets)

### `ds_Code` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_input` (2 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_list` (4 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 담당업무 | STRING | 256 |

## UI Components

### Labels (4)
- `sta_state`: 대상사원
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 담당 원수사

### Input Controls (2)
- **Edit** (2): edt_FPcd, Edit00

### UI ↔ Dataset Bindings (2)
- `div_search.edt_FPcd.value` ↔ `ds_info.사원코드`
- `div_search.Edit00.value` ↔ `ds_info.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 |  | 사원코드 |  |
| 1 |  | 사원코드 |  |
| 2 |  |  |  |
| 3 | 원수사 | 보험사코드 |  |
| 3 | 지역 | 보험사코드 |  |
| 4 | 주요업무 | 담당업무 |  |
| 5 | 퇴사 대상 기본 정보 |  |  |
|  | 사원 | 사원명 |  |
|  | 성명 | 사원명 |  |
|  | 사번 | 사원명 |  |

### Buttons (9)
- `Button00`: **리셋** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
