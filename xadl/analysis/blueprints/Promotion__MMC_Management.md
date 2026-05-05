# Promotion\MMC_Management.xfdl

## API Calls (2)

**1. line 101** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 241** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 조회년도시작 | STRING | 4 |
| 조회년도종료 | STRING | 4 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |

### `ds_list` (17 cols)

| Column | Type | Size |
|---|---|---|
| 달성년도 | STRING | 4 |
| 지점명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 위촉일자 | STRING | 8 |
| MMC | BIGDECIMAL | 256 |
| 235MDRT | BIGDECIMAL | 256 |
| Grade | STRING | 10 |
| Point | BIGDECIMAL | 256 |
| 통산유지율 | BIGDECIMAL | 256 |
| 영윤위결과 | STRING | 10 |
| 남은점수_MMC | BIGDECIMAL | 256 |
| 남은점수_DMMC | BIGDECIMAL | 256 |
| 남은점수_COT | BIGDECIMAL | 256 |
| 남은점수_TOT | BIGDECIMAL | 256 |
| 남은점수_235MDRT | BIGDECIMAL | 256 |
| 비고 | STRING | 256 |

## UI Components

### Labels (17)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_23`: 5
- `stc_01`: 20
- `sta_dept`: 조직
- `stc_00`: 15
- `stc_08`: 15
- `sta_FP`: 조회년도
- `stc_02`: 15
- `sta_recruitFP`: 사원
- `stc_03`: 15
- `Static00`: ~
- `stc_40`: 15
- `stc_15`: 10
- `stc_23`: 5
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (2)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm

### UI ↔ Dataset Bindings (2)
- `div_search.edt_sawon_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_sawon_nm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 달성년도 | 달성년도 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 사번 | 사원코드 |  |
| 4 | 성명 | 사원명 |  |
| 5 | 위촉일 | 위촉일자 |  |
| 6 | Grade | Grade |  |
| 7 | POINT | Point |  |
| 8 | 통산유지(%) | 통산유지율 |  |
| 9 | 영업윤리위원회 | 영윤위결과 |  |
| 10 | 남은점수 | 남은점수_MMC |  |
| 10 | MMC | 남은점수_MMC |  |
| 11 | DMMC | 남은점수_DMMC |  |
| 12 | COT | 남은점수_COT |  |
| 13 | TOT | 남은점수_TOT |  |
| 14 | 235MDRT | 남은점수_235MDRT |  |
| 15 | 비고 | 비고 |  |
|  | NO | (expr) |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점 | 지점명 |  |
| 2 | 사번 | 사원코드 |  |
| 3 | 성명 | 사원명 |  |
| 4 | 위촉일 | 위촉일자 |  |
| 5 | Grade |  |  |
| 6 | POINT | Point |  |
| 7 | 통산유지(%) | 통산유지율 |  |
| 8 | 영업윤리위원회 | 영윤위결과 |  |
| 9 | 남은점수 | 남은점수_MMC |  |
| 9 | MMC | 남은점수_MMC |  |
| 10 | DMMC | 남은점수_DMMC |  |
| 11 | COT | 남은점수_COT |  |
| 12 | TOT | 남은점수_TOT |  |
| 13 | 235MDRT | 남은점수_235MDRT |  |
| 14 | 비고 | 비고 |  |
|  | 달성년도 | 달성년도 |  |

### Buttons (11)
- `btn_initSawon`: **..** → `div_search_btn_sawonReset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_ExcelUP`: **MMC 관리 엑셀파일 업로드** → `btn_ExcelUP_onclick`
- `btn_ExcelFormDown`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_del`: **행삭제** → `btn_del_onclick`
- `btn_add`: **MMC Point 기준 등록** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[range]** `schDateS > schDateE` → 조회년도 to date가 from date보다 작을 수 없습니다.
