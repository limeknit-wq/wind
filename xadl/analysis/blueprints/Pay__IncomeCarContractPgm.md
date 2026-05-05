# Pay\IncomeCarContractPgm.xfdl

## API Calls (1)

**1. line 122** — callback: `fn_afterSearch`
- args: `fv_schArg`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_list

## DTOs (Datasets)

### `ds_carKeepList` (52 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 영수일자 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 모집사용인코드 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 상품코드 | STRING | 256 |
| 보종 | STRING | 256 |
| 물건구분 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 계약자 | STRING | 256 |
| 보험료 | STRING | 256 |
| 책임보험료 | STRING | 256 |
| 임의보험료 | STRING | 256 |
| 보험개시일자 | STRING | 256 |
| 보험종기일자 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 영수구분 | STRING | 256 |
| 등지구분 | STRING | 256 |
| 차량종류 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 차량용도 | STRING | 256 |
| 할인할증율 | STRING | 256 |
| 집중관리계약 | STRING | 256 |
| 결제방법 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 나눔특약 | STRING | 256 |
| 성과우대 | STRING | 256 |
| 성과지급여부 | STRING | 256 |
| 업무구분 | STRING | 256 |
| 수수료등급 | STRING | 256 |
| 비례수수료 | STRING | 256 |
| 성과수수료 | STRING | 256 |
| 성과수수료2 | STRING | 256 |
| 성과수수료3 | STRING | 256 |
| 수수료합계 | STRING | 256 |
| 지급율 | STRING | 256 |
| 책임수수료 | STRING | 256 |
| 임의수수료 | STRING | 256 |
| 수수료공제액 | STRING | 256 |
| 수수료지급액 | STRING | 256 |
| 배서구분 | STRING | 256 |
| 처리구분 | STRING | 256 |
| 처리사유 | STRING | 256 |

### `ds_input` (18 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| CD_DEPT01 | STRING | 256 |
| CD_DEPT02 | STRING | 256 |
| CD_DEPT03 | STRING | 256 |
| CD_DEPT04 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 계약자 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 영수시작일자 | STRING | 256 |
| 영수종료일자 | STRING | 256 |
| 모집인사원코드 | STRING | 256 |
| 모집인사원명 | STRING | 256 |
| 관리인사원코드 | STRING | 256 |
| 관리인사원명 | STRING | 256 |

### `ds_list` (34 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 모집사용인코드 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 사용인코드 | STRING | 256 |
| 보험종목 | STRING | 256 |
| 물건구분 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 영수일자 | STRING | 256 |
| 영수금액 | STRING | 256 |
| 보험시기 | STRING | 256 |
| 영수유형 | STRING | 256 |
| 인수구분 | STRING | 256 |
| 결제방법 | STRING | 256 |
| 물건명 | STRING | 256 |
| 업무구분 | STRING | 256 |
| 비례수수료 | STRING | 256 |
| 성과수수료 | STRING | 256 |
| 수수료합계 | STRING | 256 |
| 지급율 | STRING | 256 |
| 지사지급수수료 | STRING | 256 |
| 지사공제액 | STRING | 256 |
| FP지급율I | STRING | 256 |
| FP지급수수료I | STRING | 256 |
| FP지급율II | STRING | 256 |
| FP지급수수료II | STRING | 256 |
| FP수수료합계 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (36)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_23`: 5
- `sta_recruitFP`: 모집인(FP)
- `stc_03`: 5
- `sta_insure`: 보험사
- `stc_10`: 15
- `stc_11`: 15
- `sta_insureNum`: 증권번호
- `stc_12`: 15
- `stc_14`: 15
- `stc_01`: 15
- `sta_monthCal`: 업적년월
- `stc_07`: 15
- `stc_08`: 5
- `stc_13`: 15
- `stc_16`: 15
- `sta_carNum`: 차량번호
- `stc_17`: 15
- `stc_20`: 15
- `sta_receiptDate`: 영수일자
- `stc_21`: 15
- `stc_26`: 15
- `stc_00`: 15
- `stc_18`: 5
- `stc_25`: 15
- `stc_19`: 15
- `stc_22`: 15
- `sta_contractName`: 계약자
- `sta_insuredName`: 피보험자
- `stc_00`: 10
- `st_STitle`: 조회건수
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10

### Input Controls (8)
- **Edit** (6): edt_insureNum, edt_recruitFP_cd, edt_recruitFP_nm, edt_carNum, edt_contractName, edt_insuredName
- **Combo** (1): cbo_insure
- **Radio** (1): rdo_match

### Combo/Radio Options
- **rdo_match** (Radio): 전체 | N=매칭 | Y=비매칭

### UI ↔ Dataset Bindings (7)
- `div_search.edt_recruitFP_cd.value` ↔ `ds_input.모집인사원코드`
- `div_search.edt_recruitFP_nm.value` ↔ `ds_input.모집인사원명`
- `div_search.edt_insureNum.value` ↔ `ds_input.증권번호`
- `div_search.edt_carNum.value` ↔ `ds_input.차량번호`
- `div_search.edt_insuredName.value` ↔ `ds_input.피보험자`
- `div_search.edt_contractName.value` ↔ `ds_input.계약자`
- `div_search.cbo_insure.value` ↔ `ds_input.보험사코드`

### Grid Columns

**`grd_conCarKeepList` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 본부명 |  |
| 2 | 지사명 | 지사명 |  |
| 3 | 지점명 | 지점명 |  |
| 4 | 팀명 | 팀명 |  |
| 5 | 보험사명 | 보험사명 |  |
| 6 | 증권번호 | 증권번호 |  |
| 7 | 모집사용인코드 | 모집사용인코드 |  |
| 8 | 모집사원코드 | 모집사원코드 |  |
| 9 | 모집사원명 | 모집사원명 |  |
| 10 | 차량번호 | 차량번호 |  |
| 11 | 보험종목 | 보험종목 |  |
| 12 | 공동여부 | 물건구분 |  |
| 13 | 피보험자 | 피보험자 |  |
| 14 | 영수일자 | 영수일자 |  |
| 15 | 영수금액 | 영수금액 |  |
| 16 | 보험시기 | 보험시기 |  |
| 17 | 영수유형 | 영수유형 |  |
| 18 | 인수구분 | 인수구분 |  |
| 19 | 결제방법 | 결제방법 |  |
| 20 | 물건명 | 물건명 |  |
| 21 | 업무구분 | 업무구분 |  |
| 22 | 비례수수료 | 비례수수료 |  |
| 23 | 성과수수료 | 성과수수료 |  |
| 24 | 수수료합계 | 수수료합계 |  |
| 25 | 수수료율(%) | 지급율 |  |
| 26 | 지사지급수수료 | 지사지급수수료 |  |
| 27 | 지사공제액 | 지사공제액 |  |
|  | 업적년월 | 업적년월 |  |

### Buttons (8)
- `btn_initRecruitFP`: **..** → `Tab00_tabpage2_div_search_btn_initRecruitFP_onclick`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
