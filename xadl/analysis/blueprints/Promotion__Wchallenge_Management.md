# Promotion\Wchallenge_Management.xfdl

## API Calls (5)

**1. line 80** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 143** — callback: `fn_afterSave`

**3. line 174** — callback: `fn_afterSave`

**4. line 326** — callback: `fn_afterSearchDetail`
- args: `"사원코드="+empCode`
- outDatasets: ds_detail=ds_output

**5. line 341** — callback: `fn_afterSearchContract`
- args: `"모집사원코드="+empCode`
- inDatasets: ds_input=ds_input
- outDatasets: ds_contract=ds_output

## DTOs (Datasets)

### `ds_contract` (9 cols)

| Column | Type | Size |
|---|---|---|
| 계약일자 | STRING | 8 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 보험사 | STRING | 10 |
| 보험사명 | STRING | 100 |
| 증권번호 | STRING | 50 |
| 계약상태 | STRING | 10 |
| 계약상태명 | STRING | 100 |
| 월납P | BIGDECIMAL | 18 |

### `ds_detail` (5 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 사원코드 | STRING | 10 |
| 도전주차 | INT | 256 |
| 자동_인정계약건수 | INT | 256 |
| 수기_인정계약건수 | INT | 256 |

### `ds_evaluation` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종평가 | STRING | 1 |

### `ds_input` (8 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 도전부문 | STRING | 3 |
| 도전년월 | STRING | 6 |
| 조회조건포함여부 | STRING | 1 |
| 누적달성주차_시작 | STRING | 2 |
| 누적달성주차_종료 | STRING | 2 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |

### `ds_list` (16 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 본부 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 도전일자 | STRING | 8 |
| 도전부문 | STRING | 3 |
| 누적성공주차 | INT | 256 |
| 청약철회반송 | BIGDECIMAL | 256 |
| 구분 | STRING | 2 |
| 최종평가 | STRING | 1 |
| 유지율2_6응당 | BIGDECIMAL | 256 |
| 유지율2_7확정 | BIGDECIMAL | 256 |
| 유지율2_13확정 | BIGDECIMAL | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (27)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_04`: 10
- `sta_FP`: 누적달성주차
- `stc_05`: 15
- `sta_FP00`: Mentee
- `stc_01`: 15
- `sta_state`: 도전년월
- `stc_02`: 15
- `stc_23`: 5
- `stc_03`: 15
- `stc_06`: 15
- `sta_FP01`: 도전부문
- `stc_07`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `stc_40`: 15
- `st_STitle`: W-Challenge 평가현황
- `stc_23`: 5
- `st_STitle00`: W-Challenge 계약현황
- `sta_gridListCnt01`: [총 <b v='true'>0</b> 건]
- `stc_01`: 3
- `stc_02`: 3
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `st_STitle01`: W-Challenge 평가 상세현황

### Input Controls (5)
- **Edit** (2): edt_FPcd00, edt_FPnm00
- **Combo** (1): Combo00
- **Radio** (1): Radio00
- **CheckBox** (1): chk_monthCal00

### Combo/Radio Options
- **Radio00** (Radio): -1=전체 | 12=12주 | 25=25주 | 50=50주

### UI ↔ Dataset Bindings (2)
- `div_search.edt_FPcd00.value` ↔ `ds_input.사원코드`
- `div_search.edt_FPnm00.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점 | 지점명 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 도전정보 | 도전일자 |  |
| 4 | 도전일자 | 도전일자 |  |
| 5 | 부문 | 도전부문 |  |
| 6 | 누적성공주차 | 누적성공주차 |  |
| 7 | 유예기간
 (개별) |  |  |
| 8 | 청약철회 반송 | 청약철회반송 |  |
| 9 | 유지율 | 유지율2_6응당 |  |
| 9 | 12주 연속 달성 | 유지율2_6응당 |  |
| 9 | 2-6 응당 | 유지율2_6응당 |  |
| 10 | 25주 연속 달성 | 유지율2_7확정 |  |
| 10 | 2-7 확정 | 유지율2_7확정 |  |
| 11 | 50주 연속 달성 | 유지율2_13확정 |  |
| 11 | 2~13 확정 | 유지율2_13확정 |  |
| 12 | 최종평가 | 최종평가 |  |
|  | 사원정보 | 본부명 |  |
|  | 본부 | 본부명 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 보험사 | 보험사명 |  |
| 4 | 증권번호 | 증권번호 |  |
| 5 | 계약상태 | 계약상태명 |  |
| 6 | 월납P | 월납P |  |
|  | 계약일자 | 계약일자 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 자동계약건수 | 자동_인정계약건수 |  |
| 2 | 수기계약건수 | 수기_인정계약건수 |  |
|  | 주차 | 도전주차 |  |

**`exGrid03` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점 | 지점명 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 도전정보 | 도전일자 |  |
| 4 | 도전일자 | 도전일자 |  |
| 5 | 부문 | 도전부문 |  |
| 6 | 누적성공주차 | 누적성공주차 |  |
| 7 | 청약철회 반송 | 청약철회반송 |  |
| 8 | 유지율 | 유지율2_6응당 |  |
| 8 | 12주 연속 달성 | 유지율2_6응당 |  |
| 8 | 2-6 응당 | 유지율2_6응당 |  |
| 9 | 25주 연속 달성 | 유지율2_7확정 |  |
| 9 | 2-7 확정 | 유지율2_7확정 |  |
| 10 | 50주 연속 달성 | 유지율2_13확정 |  |
| 10 | 2~13 확정 | 유지율2_13확정 |  |
| 11 | 최종평가 | 최종평가 |  |
|  | 사원정보 | 본부명 |  |
|  | 본부 | 본부명 |  |

### Buttons (8)
- `btn_initSawon`: **..** → `div_search_btn_sawonReset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_add`: **유예기간 등록(전체)** → `btn_add_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
