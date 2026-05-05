# Company\JisaCalcPayRateExPgm.xfdl

## API Calls (4)

**1. line 69** — callback: `fn_afterSearch`
- args: `"시작년월="+sDateS+" 종료년월="+sDateE`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 117** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 178** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**4. line 255** — callback: `fn_search`
- args: `MOD=3`
- outDatasets: ds_insure=ds_output

## DTOs (Datasets)

### `ds_input` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 10 |

### `ds_insure` (3 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 10 |
| ISRCORPNM | STRING | 40 |
| NO_SORT | INT | 11 |

### `ds_list` (5 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 20 |
| 보험사코드 | STRING | 10 |
| 업적년월 | STRING | 8 |
| 제목 | STRING | 100 |
| 내용 | STRING | 10000 |

## UI Components

### Labels (15)
- `sta_dept`: 보험사
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority00`: 업적년월
- `stc_02`: 15
- `stc_01`: 15
- `stc_40`: 15
- `st_STitle`: 지급율 예시 리스트
- `stc_category`: 보험사
- `stc_title00`: 업적년월
- `stc_title`: 제목
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle00`: 상세정보

### Input Controls (4)
- **Edit** (1): edt_title
- **Combo** (2): cbo_insure, cbo_insure
- **MaskEdit** (1): Medt_mon

### UI ↔ Dataset Bindings (3)
- `Div00.cbo_insure.value` ↔ `ds_list.보험사코드`
- `Div00.edt_title.value` ↔ `ds_list.제목`
- `Div00.Medt_mon.value` ↔ `ds_list.업적년월`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | 업적년월 | ####-## |
|  | 보험사 | 보험사코드 |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **편집** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (4)

- **[business]** `ds_list.rowcount == 0) return; if(!comValid.isValid(Div00)) return; var sContent` → 내용을 입력하세요
- **[business]** `btn_01.text == "취소"` → 취소 또는 저장 후 추가하세요
- **[business]** `nRowType == 2` → 저장 또는 삭제 후 이동하세요
- **[business]** `btn_01.text == "취소"` → 취소 또는 저장 후 이동하세요
