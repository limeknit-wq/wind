# Contract\MonthlySalesRpt.xfdl

## API Calls (1)

**1. line 106** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 접수구분 | STRING | 256 |
| 업적년월 | STRING | 256 |

### `ds_list` (40 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 순서4 | int | 10 |
| 재적_전체 | int | 10 |
| 재적_Mentor | int | 10 |
| 재적_FP | int | 10 |
| 재적_위촉 | int | 10 |
| 재적_해촉 | int | 10 |
| 가동_생손보 | STRING | 256 |
| 가동_생손보율 | STRING | 256 |
| 가동_타생보 | STRING | 256 |
| 가동_타생보율 | STRING | 256 |
| 가동_MLK | STRING | 256 |
| 가동_MLK율 | STRING | 256 |
| 업적_생손보건수 | int | 256 |
| 업적_타생보건수 | int | 256 |
| 업적_MLK건수 | INT | 256 |
| 업적_생손보MIP | STRING | 256 |
| 업적_타생보MIP | STRING | 256 |
| 업적_MLKMIP | STRING | 256 |
| 업적_타생보MC | STRING | 256 |
| 업적_MLKMC | STRING | 256 |
| 생산성_생손보건수 | STRING | 256 |
| 생산성_타생보건수 | STRING | 256 |
| 생산성_MLK건수 | STRING | 256 |
| 생산성_생손보MIP | STRING | 256 |
| 생산성_타생보MIP | STRING | 256 |
| 생산성_MLKMIP | STRING | 256 |
| 생산성_타생보MC | STRING | 256 |
| 생산성_MLKMC | STRING | 256 |
| 유지율_26응당 | STRING | 256 |
| 유지율_213확정 | STRING | 256 |
| 유지율_225확정 | STRING | 256 |
| 유지율_13확정 | STRING | 256 |
| 유지율_25확정 | STRING | 256 |
| sup_본부 | STRING | 256 |
| sup_지점 | STRING | 256 |
| sup_팀 | STRING | 256 |

### `ds_maxDate` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종작업일시 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (19)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_10`: 15
- `stc_18`: 20
- `stc_01`: 5
- `stc_06`: 15
- `sta_ynRetire02`: 조회기준
- `stc_08`: 15
- `sta_FP`: 업적년월
- `stc_11`: 20
- `stc_02`: 15
- `sta_type`: 실적기준
- `stc_14`: 15

### Input Controls (3)
- **Combo** (1): cbo_type
- **Radio** (1): Radio00
- **CheckBox** (1): CheckBox00

### Combo/Radio Options
- **Radio00** (Radio): A=본부별 | B=지점별 | C=팀별

### UI ↔ Dataset Bindings (1)
- `div_search.cbo_type.value` ↔ `ds_input.접수구분`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점명 | 지점명 |  |
| 2 | 팀명 | 팀명 |  |
| 3 | 조직 | 재적_전체 |  |
| 3 | 재적 | 재적_전체 |  |
| 3 | 전체 | 재적_전체 |  |
| 4 | Mentor | 재적_Mentor |  |
| 5 | FP | 재적_FP |  |
| 6 | 위촉 | 재적_위촉 |  |
| 7 | 해촉 | 재적_해촉 |  |
| 8 | 가동 | 가동_생손보 |  |
| 8 | 생손보 | 가동_생손보 |  |
| 9 | 가동율(%) | 가동_생손보율 |  |
| 10 | 생보 | 가동_타생보 |  |
| 11 | 가동율(%) | 가동_타생보율 |  |
| 12 | MLK | 가동_MLK |  |
| 13 | 가동율(%) | 가동_MLK율 |  |
| 14 | 업적 | 업적_생손보건수 |  |
| 14 | Case | 업적_생손보건수 |  |
| 14 | 생손보 | 업적_생손보건수 |  |
| 15 | 생보 | 업적_타생보건수 |  |
| 16 | MLK | 업적_MLK건수 |  |
| 17 | MIP | 업적_생손보MIP |  |
| 17 | 생손보 | 업적_생손보MIP |  |
| 18 | 생보 | 업적_타생보MIP |  |
| 19 | MLK | 업적_MLKMIP |  |
| 20 | MC | 업적_타생보MC |  |
| 20 | 생보 | 업적_타생보MC |  |
| 21 | MLK | 업적_MLKMC |  |
| 22 | 생산성 | 생산성_생손보건수 |  |
| 22 | 인당 건수 | 생산성_생손보건수 |  |
| 22 | 생손보 | 생산성_생손보건수 |  |
| 23 | 생보 | 생산성_타생보건수 |  |
| 24 | MLK | 생산성_MLK건수 |  |
| 25 | MIP | 생산성_생손보MIP |  |
| 25 | 생손보 | 생산성_생손보MIP |  |
| 26 | 생보 | 생산성_타생보MIP |  |
| 27 | MLK | 생산성_MLKMIP |  |
| 28 | MC | 생산성_타생보MC |  |
| 28 | 생보 | 생산성_타생보MC |  |
| 29 | MLK | 생산성_MLKMC |  |
| 30 | 유지율 | 유지율_26응당 | 0.0 |
| 30 | 2~6회 
 응당
 유지율 | 유지율_26응당 | 0.0 |
| 31 | 2~13회 
  확정
 유지율 | 유지율_213확정 | 0.0 |
| 32 | 2~25회
 확정
 유지율 | 유지율_225확정 | 0.0 |
| 33 | 13회
 확정
 유지율 | 유지율_13확정 | 0.0 |
| 34 | 25회
 확정
 유지율 | 유지율_25확정 | 0.0 |
|  | 조직구분 | 본부명 |  |
|  | 본부명 | 본부명 |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button01`: **엑셀2** → `div_search_Button01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
