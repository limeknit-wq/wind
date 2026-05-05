# Contract\TranContractF.xfdl

## API Calls (2)

**1. line 75** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 130** — callback: `fn_afterSave`
- args: `"이관구분="+TranGbn
				+" 이관수금사원코드="+TranSacode
				+" 이관할수금사원코드="+TranNewSacode
				+" 이관일자="+TranDate
				+" 이관사유="+TranWhy`
- inDatasets: ds_input=ds_conList:U

## DTOs (Datasets)

### `ds_input` (16 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 이관대상_사원코드 | STRING | 256 |
| 이관대상_사원명 | STRING | 256 |
| 이관대상_조직 | STRING | 256 |
| 이관대상_사원구분 | STRING | 256 |
| 이관대상_이관구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 적용대상_사원코드 | STRING | 256 |
| 적용대상_사원명 | STRING | 256 |
| 적용대상_조직 | STRING | 256 |
| 적용대상_사원구분 | STRING | 256 |
| 적용대상_이관구분 | STRING | 256 |
| 적용대상_이관구분명 | STRING | 256 |
| 적용대상_이관일자 | STRING | 256 |
| 적용대상_이관사유 | STRING | 256 |

### `ds_list` (24 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 수금사원명 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 수납상태 | STRING | 256 |
| 최종납입회차 | STRING | 256 |
| 최종납입일자 | STRING | 256 |
| 최종납입월도 | STRING | 256 |
| 보종 | STRING | 256 |
| 상품명 | STRING | 256 |
| 납입보험료 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 피보험자명 | STRING | 256 |
| 자동차계약코드 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 데이터구분 | STRING | 256 |
| 선택여부 | STRING | 256 |
| 이관대상 | STRING | 256 |

### `ds_moveType` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `innerdataset` (6 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (42)
- `sta_dept02`: 소속조직
- `sta_dept`: 사원
- `stc_09`: 20
- `stc_15`: 10
- `stc_00`: 15
- `stc_01`: 20
- `stc_03`: 15
- `stc_23`: 5
- `stc_35`: 10
- `sta_dept00`: 이관구분
- `stc_02`: 5
- `sta_insure`: 보험사
- `sta_insureNum`: 차량번호
- `stc_06`: 15
- `stc_08`: 20
- `sta_dept01`: 증권번호
- `stc_11`: 15
- `stc_17`: 15
- `stc_18`: 20
- `stc_19`: 20
- `stc_20`: 15
- `stc_21`: 20
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 사원
- `stc_09`: 20
- `stc_15`: 10
- `stc_00`: 15
- `stc_01`: 20
- `stc_23`: 5
- `stc_35`: 10
- `sta_dept01`: 이관일자
- `stc_11`: 15
- `stc_07`: 20
- `sta_insureNum`: 이관사유
- `stc_06`: 15
- `sta_dept02`: 소속조직
- `stc_19`: 20
- `stc_17`: 15
- `stc_04`: 20
- `sta_dept00`: 이관구분
- _... and 2 more_

### Input Controls (15)
- **Edit** (10): edt_empCodeOld, edt_empNameOld, edt_dept, edt_carNo, edt_cntrNo, edt_empCodeNew, edt_empNameNew, edt_empType, edt_dept, edt_moveType
- **Combo** (2): cmb_insure, cmb_moveType
- **Radio** (2): rdo_dataType, rdo_empType
- **Calendar** (1): cal_moveDay

### Combo/Radio Options
- **rdo_dataType** (Radio): A=본사 | B=사업단 | C=자동차
- **rdo_empType** (Radio): 수금사원=수금사원 | 모집사원=모집사원

### UI ↔ Dataset Bindings (14)
- `div_oldEmp.div_search.edt_empCodeOld.value` ↔ `ds_input.이관대상_사원코드`
- `div_oldEmp.div_search.edt_empNameOld.value` ↔ `ds_input.이관대상_사원명`
- `div_oldEmp.div_search.rdo_empType.value` ↔ `ds_input.이관대상_사원구분`
- `div_oldEmp.div_search.edt_dept.value` ↔ `ds_input.이관대상_조직`
- `div_oldEmp.div_search.rdo_dataType.value` ↔ `ds_input.이관대상_이관구분`
- `div_oldEmp.div_search.cmb_insure.value` ↔ `ds_input.보험사코드`
- `div_oldEmp.div_search.edt_cntrNo.value` ↔ `ds_input.증권번호`
- `div_newEmp.div_search.edt_empCodeNew.value` ↔ `ds_input.적용대상_사원코드`
- `div_newEmp.div_search.edt_empNameNew.value` ↔ `ds_input.적용대상_사원명`
- `div_newEmp.div_search.edt_empType.value` ↔ `ds_input.적용대상_사원구분`
- `div_newEmp.div_search.edt_dept.value` ↔ `ds_input.적용대상_조직`
- `div_newEmp.div_search.cal_moveDay.value` ↔ `ds_input.적용대상_이관일자`
- `div_newEmp.div_search.cmb_moveType.value` ↔ `ds_input.적용대상_이관사유`
- `div_newEmp.div_search.edt_moveType.value` ↔ `ds_input.적용대상_이관구분명`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 데이터 
구분 | 데이터구분 |  |
| 1 | 데이터 
구분 | 데이터구분 |  |
| 2 | 보험사명 | 보험사명 |  |
| 2 | 보험사명 | 보험사명 |  |
| 3 | 증권번호 | 증권번호 |  |
| 3 | 증권번호 | 증권번호 |  |
| 4 | 모집 
사원코드 | 모집사원코드 |  |
| 4 | 모집 
사원코드 | 모집사원코드 |  |
| 5 | 모집 
사원명 | 모집사원명 |  |
| 5 | 모집 
사원명 | 모집사원명 |  |
| 6 | 수금 
사원코드 | 수금사원코드 |  |
| 6 | 수금 
사원코드 | 수금사원코드 |  |
| 7 | 수금 
사원명 | 수금사원명 |  |
| 7 | 수금 
사원명 | 수금사원명 |  |
| 8 | 계약일자 | 계약일자 |  |
| 8 | 계약일자 | 계약일자 |  |
| 9 | 계약 
상태 | 계약상태 |  |
| 9 | 계약 
상태 | 계약상태 |  |
| 10 | 수납 
상태 | 수납상태 |  |
| 10 | 수납 
상태 | 수납상태 |  |
| 11 | 최종 
납입회차 | 최종납입회차 |  |
| 11 | 최종 
납입회차 | 최종납입회차 |  |
| 12 | 최종 
납입일자 | 최종납입일자 |  |
| 12 | 최종 
납입일자 | 최종납입일자 |  |
| 13 | 최종 
납입월도 | 최종납입월도 | yyyy-MM |
| 13 | 최종 
납입월도 | 최종납입월도 | yyyy-MM |
| 14 | 보종 | 보종 |  |
| 14 | 보종 | 보종 |  |
| 15 | 상품명 | 상품명 |  |
| 15 | 상품명 | 상품명 |  |
| 16 | 납입보험료 | 납입보험료 |  |
| 16 | 납입보험료 | 납입보험료 |  |
| 17 | 납입 
방법 | 납입방법 |  |
| 17 | 납입 
방법 | 납입방법 |  |
| 18 | 계약자명 | 계약자명 |  |
| 18 | 계약자명 | 계약자명 |  |
| 19 | 피보험자명 | 피보험자명 |  |
| 19 | 피보험자명 | 피보험자명 |  |
| 20 | 차량번호 | 차량번호 |  |
| 20 | 차량번호 | 차량번호 |  |
|  | 0 | 선택여부 |  |
|  |  | 선택여부 |  |

### Buttons (11)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_empClear`: **..** → `div_oldEmp_div_search_btn_empClear_onclick`
- `btn_moveData`: **선택계약 변경대상으로 추가** → `div_oldEmp_btn_moveData_onclick`
- `btn_empClear`: **..** → `div_newEmp_div_search_btn_empClear_onclick`
- `btn_moveData`: **선택계약 변경대상에서 제외** → `div_newEmp_btn_moveData_onclick`
- `btn_dataFix`: **이관대상 -> 적용대상 사원변경 적용**

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[business]** `comSys.transNullToEmpty(div_search00.edt_sawon_cd00.value)==''` → 이관 대상 수금사원을 검색하세요 !
- **[business]** `div_search00.Combo03.index == 0` → 이관 사유를 선택하세요!
- **[business]** `fnc_chkGridVal(exGrid01) == 0` → 이관할 계약을 선택하세요 !
