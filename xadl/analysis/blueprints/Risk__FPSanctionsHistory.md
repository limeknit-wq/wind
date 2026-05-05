# Risk\FPSanctionsHistory.xfdl

## API Calls (2)

**1. line 90** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 141** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_YnCd` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 10 |
| 코드명 | STRING | 10 |

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 20 |
| 시작일자 | STRING | 16 |
| 종료일자 | STRING | 16 |
| 제재FP사원코드 | STRING | 20 |
| 보험사코드 | STRING | 20 |

### `ds_list` (20 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 20 |
| 접수일자 | STRING | 8 |
| 보험사코드 | STRING | 10 |
| 제재FP사원코드 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 제재FP소속코드 | STRING | 10 |
| 제재FP사원명 | STRING | 30 |
| 제재사유 | STRING | 100 |
| 처리결과 | STRING | 100 |
| 영업정지시작일자 | STRING | 8 |
| 영업정지종료일자 | STRING | 8 |
| 비고 | STRING | 50 |
| 금융사고유무 | STRING | 1 |
| 사고명 | STRING | 200 |
| 사고발생일 | STRING | 8 |
| 사고종료일 | STRING | 8 |
| 제재명 | STRING | 200 |
| 제재일 | STRING | 8 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (18)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_04`: 10
- `sta_FP`: 제재(FP)
- `stc_05`: 15
- `stc_08`: 15
- `stc_02`: 15
- `sta_state`: 보험사
- `stc_10`: 15
- `sta_riceiveDT`: 신청일자
- `stc_01`: 15
- `stc_40`: 15
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: FP제재이력

### Input Controls (3)
- **Edit** (2): edt_FPnm, edt_FPcd
- **Combo** (1): cbo_Insure

### UI ↔ Dataset Bindings (2)
- `div_search.edt_FPcd.value` ↔ `ds_info.사원코드`
- `div_search.edt_FPnm.value` ↔ `ds_info.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 접수일 | 접수일자 |  |
| 2 | 보험사 | 보험사코드 |  |
| 3 | 제재FP | 본부명 |  |
| 3 | 본부 | 본부명 |  |
| 4 | 지사 | 지사명 |  |
| 5 | 지점 | 지점명 |  |
| 6 | 사원번호 | 제재FP사원코드 |  |
| 8 | 사원명 | 제재FP사원명 |  |
| 9 | 사유 | 제재사유 |  |
| 10 | 처분결과 | 처리결과 |  |
| 11 | 영업정지 | 영업정지시작일자 |  |
| 11 | 시작일자 | 영업정지시작일자 |  |
| 12 | 종료일자 | 영업정지종료일자 |  |
| 13 | 공문제목 | 비고 |  |
| 14 | 금융
 사고
 유무 | 금융사고유무 |  |
| 15 | 사고명 | 사고명 |  |
| 16 | 사고기간 | 사고발생일 |  |
| 18 | 제재명 | 제재명 |  |
| 19 | 제재일 | 제재일 |  |
|  | No |  |  |

### Buttons (8)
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
