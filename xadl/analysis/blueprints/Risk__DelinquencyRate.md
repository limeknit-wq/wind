# Risk\DelinquencyRate.xfdl

## API Calls (6)

**1. line 116** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 153** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 297** — callback: ``
- inDatasets: ds_input=ds_input_GenDate
- outDatasets: ds_genDate=ds_output

**4. line 331** — callback: `fn_afterSearch_det`
- inDatasets: ds_input=ds_in_detail
- outDatasets: ds_detail=ds_output

**5. line 519** — callback: ``

**6. line 556** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input_GenDate

## DTOs (Datasets)

### `ds_detail` (17 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 지점 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 보험사 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보종 | STRING | 256 |
| 상품명 | STRING | 256 |
| 계약자 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 최종납입월 | STRING | 256 |
| 경과회차 | STRING | 256 |
| 최종회차 | STRING | 256 |
| 모집고 | STRING | 256 |
| 연체유지고 | STRING | 256 |

### `ds_genDate` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종작업년월 | STRING | 256 |

### `ds_in_detail` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 산출년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 회차 | INT | 256 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 산출년월 | STRING | 6 |
| 점포코드 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |

### `ds_input_GenDate` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 6 |
| 산출년월 | STRING | 10 |

### `ds_list` (31 cols)

| Column | Type | Size |
|---|---|---|
| 사업단 | STRING | 256 |
| 본부 | STRING | 256 |
| 지점 | STRING | 256 |
| 센터 | STRING | 256 |
| 팀 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 모집고00 | STRING | 256 |
| 연체유지고00 | STRING | 256 |
| 연체율00 | STRING | 256 |
| 모집고01 | STRING | 256 |
| 연체유지고01 | STRING | 256 |
| 연체율01 | STRING | 256 |
| 모집고02 | STRING | 256 |
| 연체유지고02 | STRING | 256 |
| 연체율02 | STRING | 256 |
| 모집고03 | STRING | 256 |
| 연체유지고03 | STRING | 256 |
| 연체율03 | STRING | 256 |
| 모집고04 | STRING | 256 |
| 연체유지고04 | STRING | 256 |
| 연체율04 | STRING | 256 |
| 모집고05 | STRING | 256 |
| 연체유지고05 | STRING | 256 |
| 연체율05 | STRING | 256 |
| sup_사업단 | STRING | 1 |
| sup_본부 | STRING | 1 |
| sup_지점 | STRING | 1 |
| sup_센터 | STRING | 1 |
| sup_팀 | STRING | 1 |

### `innerdataset` (8 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (30)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `sta_gridListCnt2`: [총 <b v='true'>0</b> 건]
- `stc_01`: 10
- `stc_03`: 10
- `st_STitle`: 연체율 상세
- `Static00`: ※ 매월 15일 자동추출되는 데이터로 현재의 상태와는 상이할 수 있습니다.
- `st_STitle00`: 계약리스트
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_08`: 5
- `stc_00`: 15
- `sta_dept`: 조직
- `sta_01`: 조회년월
- `stc_02`: 15
- `sta_05`: 보험사
- `stc_06`: 15
- `stc_04`: 20
- `stc_07`: 5
- `stc_11`: 5
- `sta_06`: 사원
- `sta_FP03`: 최종추출년월 : 
- `stc_22`: 15
- `stc_01`: 15
- `stc_10`: 20
- `stc_12`: 15
- `sta_00`: 고액여부
- `sta_caseGbn00`: 조회기준
- `stc_05`: 15

### Input Controls (7)
- **Edit** (2): edt_SawonCd, edt_recruitFP_nm
- **Combo** (2): cbo_insure, cbo_reason00
- **Radio** (2): Radio02, rdo_caseGbn
- **CheckBox** (1): CheckBox00

### Combo/Radio Options
- **cbo_reason00** (Combo): - 전체 - | A=보장성50만 | B=저축성150만
- **Radio02** (Radio): 전체 | L=생보 | N=손보
- **rdo_caseGbn** (Radio): A=사업단 | B=본부 | C=지점 | D=센터 | E=팀 | F=FP

### UI ↔ Dataset Bindings (1)
- `div_search.sta_FP03.accessibility` ↔ `ds_genDate.`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 센터 | 센터명 |  |
| 4 | 팀 | 팀명 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 재직구분 | 재직구분 |  |
| 8 | 당월(M) | 모집고00 |  |
| 8 | 모집고 | 모집고00 |  |
| 9 | 연체유지고 | 연체유지고00 |  |
| 10 | 연체율 | 연체율00 |  |
| 11 | M-1 | 모집고01 |  |
| 11 | 모집고 | 모집고01 |  |
| 12 | 연체유지고 | 연체유지고01 |  |
| 13 | 연체율 | 연체율01 |  |
| 14 | M-2 | 모집고02 |  |
| 14 | 모집고 | 모집고02 |  |
| 15 | 연체유지고 | 연체유지고02 |  |
| 16 | 연체율 | 연체율02 |  |
| 17 | M-3 | 모집고03 |  |
| 17 | 모집고 | 모집고03 |  |
| 18 | 연체유지고 | 연체유지고03 |  |
| 19 | 연체율 | 연체율03 |  |
| 20 | M-4 | 모집고04 |  |
| 20 | 모집고 | 모집고04 |  |
| 21 | 연체유지고 | 연체유지고04 |  |
| 22 | 연체율 | 연체율04 |  |
| 23 | M-5 | 모집고05 |  |
| 23 | 모집고 | 모집고05 |  |
| 24 | 연체유지고 | 연체유지고05 |  |
| 25 | 연체율 | 연체율05 |  |
|  | 사업단 | 사업단명 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점 | 지점 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 모집사원명 |  |
| 4 | 재직구분 | 재직구분명 |  |
| 5 | 보험사 | 보험사명 |  |
| 6 | 증권번호 | 증권번호 |  |
| 7 | 보종 | 보종코드 |  |
| 8 | 상품명 | 상품명 |  |
| 9 | 계약자 | 계약자명 |  |
| 10 | 계약일자 | 계약일자 |  |
| 11 | 계약상태 | 계약상태명 |  |
| 12 | 최종납입월 | 최종납입월도 |  |
| 13 | 경과회차 | 경과회차 |  |
| 14 | 최종회차 | 최종납입회차 |  |
| 15 | 모집고 | 모집고 |  |
| 16 | 연체유지고 | 연체유지고 |  |
|  | 사업단 | 사업단명 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **엑셀** → `fn_excel`
- `btn_initRecruitFP`: **..** → `div_search_btn_initRecruitFP_onclick`
- `btn_05`: **연체건 추출** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
