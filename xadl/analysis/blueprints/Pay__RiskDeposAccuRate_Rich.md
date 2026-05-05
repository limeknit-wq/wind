# Pay\RiskDeposAccuRate_Rich.xfdl

## API Calls (3)

**1. line 105** — callback: `fn_afterSearch`
- inDatasets: ds_input_close=ds_input, ds_input=ds_input
- outDatasets: ds_endState=ds_output_close, ds_list=ds_output

**2. line 145** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 388** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_in_ruleCopy:U

## DTOs (Datasets)

### `ds_endState` (4 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 위험예치적립율마감 | STRING | 1 |
| 마감여부 | STRING | 4 |
| 작업자 | STRING | 20 |

### `ds_ex` (3 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 적립율 | BIGDECIMAL | 9 |
| 비고 | STRING | 200 |

### `ds_in_ruleCopy` (2 cols)

| Column | Type | Size |
|---|---|---|
| 적용업적년월 | STRING | 6 |
| 본부코드 | STRING | 10 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 사원코드 | STRING | 10 |
| 본부코드 | STRING | 10 |
| 지사코드 | STRING | 10 |
| 지점코드 | STRING | 10 |

### `ds_list` (21 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 적립율 | BIGDECIMAL | 9 |
| 적립금한도액 | BIGDECIMAL | 20 |
| 비고 | STRING | 200 |
| 등록자 | STRING | 10 |
| 등록자명 | STRING | 40 |
| 등록일자 | DATETIME | 23 |
| 수정자 | STRING | 10 |
| 수정일자 | DATETIME | 23 |
| 입사일자 | STRING | 8 |
| 위촉일자 | STRING | 8 |
| 본부코드 | STRING | 10 |
| 본부명 | STRING | 80 |
| 지사코드 | STRING | 10 |
| 지사명 | STRING | 80 |
| 지점코드 | STRING | 10 |
| 지점명 | STRING | 80 |
| 마감여부 | STRING | 1 |
| 신규등록자 | STRING | 1 |

## UI Components

### Labels (17)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_21`: ※ 전월 복사시 업적년월기준-1달+재직 대상자 기준으로 자료 생성 됨.
- `stc_09`: 20
- `stc_35`: 10
- `stc_04`: 10
- `sta_gbn`: 조직
- `stc_05`: 15
- `stc_13`: 15
- `stc_02`: 20
- `sta_gbnDt01`: 사원
- `stc_10`: 15
- `stc_00`: 15
- `sta_gbnDt00`: 업적년월
- `stc_17`: 15
- `stc_19`: 10
- `stc_40`: 10

### Input Controls (3)
- **Edit** (3): edt_empNo, edt_empNm, edt_close

### Grid Columns

**`grid_exSample` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 적립율 | 적립율 |  |
| 2 | 비고 | 비고 |  |
|  | 사원코드 | 사원코드 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 2 | 사원명 | 사원명 |  |
| 3 | 입사일자 | 입사일자 |  |
| 4 | 퇴사일자 | 퇴사일자 |  |
| 5 | 재직구분 | 재직구분명 |  |
| 6 | 위촉
 차월 | 위촉차월수 |  |
| 7 | 본부명 | 지사명 |  |
| 8 | 지점명 | 지점명 |  |
| 9 | 적립율 | 적립율 | 0.000 |
| 10 | 비고 | 비고 |  |
| 11 | 신규
 등록자 | 신규등록자 |  |
| 12 | 등록자 | 등록자명 |  |
| 13 | 등록일자 | 등록일자 |  |
|  | 사원코드 | 사원코드 |  |

### Buttons (13)
- `btn_initCollectSw`: **..** → `div_search_btn_initCollectSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_baseRuleSet`: **전월복사** → `btn_basicSet_onclick`
- `btn_closeMng`: **마감관리** → `btn_closeMng_onclick`
- `btn_add`: **행추가** → `btn_add_onclick`
- `btn_del`: **행삭제** → `btn_del_onclick`
- `btn_ExcelUP`: **엑셀자료 업로드** → `btn_ExcelUP_onclick`
- `btn_ExcelFormDown`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[required]** `Base.isEmpty(sDeptCd[0].code)` → 사업단을 선택하세요.
- **[business]** `fv_closeYn == "T"` → 이미 마감된 업적월입니다.
- **[business]** `fv_closeYn == "T"` → 이미 마감된 업적월입니다.
