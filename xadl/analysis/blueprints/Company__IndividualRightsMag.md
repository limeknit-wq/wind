# Company\IndividualRightsMag.xfdl

## API Calls (6)

**1. line 74** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 98** — callback: ``
- args: `"구분=DT 사원코드="+sawonCD`
- outDatasets: ds_detail=ds_output

**3. line 140** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_detail:U

**4. line 184** — callback: `fn_afterDelete`
- inDatasets: ds_input=ds_list:U

**5. line 224** — callback: `fn_afterDelete`
- inDatasets: ds_input_dt=ds_detail:U

**6. line 244** — callback: ``
- args: `구분=s1 구분2=s2`
- outDatasets: ds_syAuth=ds_output", ds_orgAuth=ds_output2

## DTOs (Datasets)

### `ds_detail` (19 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | INT | 11 |
| 사원명 | STRING | 40 |
| 권한명 | STRING | 50 |
| 조직권한코드 | STRING | 10 |
| 사업단명 | STRING | 50 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 50 |
| 순서3 | BIGDECIMAL | 20 |
| 사원코드 | STRING | 10 |
| 직책구분 | STRING | 10 |
| 사업단 | STRING | 256 |
| 본부 | STRING | 10 |
| 지점 | STRING | 10 |
| 센터 | STRING | 256 |
| 팀 | STRING | 256 |
| 시작년월 | STRING | 6 |
| 종료년월 | STRING | 6 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_list` (18 cols)

| Column | Type | Size |
|---|---|---|
| 사원명 | STRING | 40 |
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 50 |
| 조직권한코드 | STRING | 10 |
| 소속 | STRING | 256 |
| 사업단 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 50 |
| 센터 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀 | STRING | 256 |
| 팀명 | STRING | 256 |
| 순서3 | BIGDECIMAL | 20 |
| 사원코드 | STRING | 10 |
| 직책구분 | STRING | 10 |

### `ds_orgAuth` (3 cols)

| Column | Type | Size |
|---|---|---|
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |

### `ds_syAuth` (5 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 256 |
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |

## UI Components

### Labels (18)
- `stc_09`: 20
- `stc_04`: 10
- `sta_dept01`: 조직
- `stc_11`: 20
- `stc_15`: 5
- `stc_12`: 10
- `stc_13`: 15
- `sta_FP00`: 사번
- `stc_02`: 15
- `Static00`: * 현재 소속된 상위조직 이하의, 해당 조직권한 내에서 추가 조직 사용권한 이용가능
- `stc_40`: 15
- `stc_15`: 10
- `stc_16`: 15
- `stc_00`: 15
- `st_Top01`: 사원목록
- `st_Top00`: 관리조직
- `stc_02`: 15
- `stc_01`: 15

### Input Controls (2)
- **Edit** (2): edt_FPcd, edt_FPnm

### UI ↔ Dataset Bindings (2)
- `div_search.edt_FPcd.value` ↔ `ds_input.사원코드`
- `div_search.edt_FPnm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 3 | 권한 | 권한코드 |  |
| 4 | 조직권한 | 조직권한코드 |  |
| 5 | 소속 | 소속 |  |
|  | 사원코드 | 사원코드 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 센터(팀) | 센터명 |  |
| 4 | 팀 | 팀명 |  |
| 6 | 시작년월 | 시작년월 | yyyy-MM |
| 7 | 종료년월 | 종료년월 | yyyy-MM |
|  | 사업단 | 사업단명 |  |

### Buttons (13)
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_03`: **행추가** → `btn_03_onclick`
- `btn_04`: **행삭제** → `btn_04_onclick`
- `btn_download`: **Excel 내려받기** → `fn_excel1`
- `btn_download00`: **Excel 내려받기** → `fn_excel2`
- `btn_02`: **일괄삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (6)

- **[business]** `ds_list.rowposition == -1` → 삭제할 사원을 선택하세요.
- **[business]** `nSaupDan != rtn[0]` → 기본소속 사업단내에서 , 멀티 조직권한을 가질수 있습니다! (사업단 선택을 다시 하세요)
- **[required]** `rtn[2] == ""` → 최소 본부까지는 선택해야 , 멀티 조직권한을 가질수 있습니다! (본부까지 선택을 다시 하세요)
- **[business]** `nOrg2 != rtn[2]` → 기본소속 본부내에서 , 멀티 조직권한을 가질수 있습니다! (사업단-본부를 다시 선택 하세요)
- **[business]** `nOrg4 != rtn[4]` → 기본소속 지점내에서 , 멀티 조직권한을 가질수 있습니다! (사업단-본부-지점를 다시 선택 하세요)
- **[business]** `nOrg5 != rtn[6]` → 기본소속 센터내에서 , 멀티 조직권한을 가질수 있습니다! (사업단-본부-지점-센터를 다시 선택 하세요)
