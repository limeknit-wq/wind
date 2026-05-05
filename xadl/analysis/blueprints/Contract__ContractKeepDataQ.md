# Contract\ContractKeepDataQ.xfdl

## API Calls (1)

**1. line 133** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_list", "2=ds_list2"

## DTOs (Datasets)

### `ds_input` (11 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| CD_DEPT01 | STRING | 256 |
| CD_DEPT02 | STRING | 256 |
| CD_DEPT03 | STRING | 256 |
| CD_DEPT04 | STRING | 256 |
| 기준년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 조회시작회차 | STRING | 256 |
| 조회종료회차 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_list` (29 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 단축본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 회차 | STRING | 256 |
| 상품명 | STRING | 256 |
| 계약년월 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 수금방법 | STRING | 256 |
| 보험료 | STRING | 256 |
| 유지보험료 | STRING | 256 |
| 모집환산료 | STRING | 256 |
| 유지환산료 | STRING | 256 |
| 최종월도 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 이체일자 | STRING | 256 |
| 사용인코드 | STRING | 256 |
| 사용인명 | STRING | 256 |
| 순서1 | STRING | 256 |
| 순서2 | STRING | 256 |
| 순서3 | STRING | 256 |

### `ds_list2` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종작업일자 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (22)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_05`: 15
- `stc_08`: 5
- `stc_00`: 15
- `sta_dept`: 조직
- `stc_22`: 15
- `sta_monthCal`: 기준년월
- `stc_03`: 15
- `sta_payNum`: 회차
- `Static00`: ~
- `stc_01`: 15
- `sta_recruitFP`: 모집인(FP)
- `sta_insure`: 보험사
- `stc_07`: 15
- `stc_14`: 15
- `stc_16`: 15
- `stc_00`: 10
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 조회건수
- `stc_15`: 10

### Input Controls (6)
- **Edit** (3): edt_recruitFP_cd, edt_recruitFP_nm, Edit00
- **Combo** (1): cbo_insure
- **MaskEdit** (2): mae_sPayNum, mae_ePayNum

### UI ↔ Dataset Bindings (6)
- `div_search.mae_sPayNum.value` ↔ `ds_input.조회시작회차`
- `div_search.mae_ePayNum.value` ↔ `ds_input.조회종료회차`
- `div_search.edt_recruitFP_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_recruitFP_nm.value` ↔ `ds_input.사원명`
- `div_search.cbo_insure.value` ↔ `ds_input.보험사코드`
- `Edit00.value` ↔ `ds_list2.최종작업일자`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지사 | 지사명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 팀 | 팀명 |  |
| 5 | 보험사 | 보험사명 |  |
| 6 | 회차 | 회차 |  |
| 7 | 증권번호 | 증권번호 |  |
| 8 | 상품명 | 상품명 |  |
| 9 | 계약월 | 계약년월 | yyyy-MM |
| 10 | 계약자명 | 계약자명 |  |
| 11 | 수금방법 | 수금방법 |  |
| 12 | 보험료 | 보험료 |  |
| 13 | 유지보험료 | 유지보험료 |  |
| 14 | 모집환산료 | 모집환산료 |  |
| 15 | 유지환산료 | 유지환산료 |  |
| 16 | 최종월도 | 최종월도 | yyyy-MM |
| 17 | 계약상태 | 계약상태 |  |
| 18 | 이체일자 | 이체일자 |  |
| 19 | FP코드 | 사용인코드 |  |
| 20 | FP명 | 사용인명 |  |
|  | No |  |  |

### Buttons (7)
- `btn_initRecruitFP`: **..** → `div_search_btn_initRecruitFP_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[business]** `` → 출력
