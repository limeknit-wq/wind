# Pay\JisaPayingInCheck.xfdl

## API Calls (3)

**1. line 93** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_Master=ds_output

**2. line 175** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_WSSCD=ds_output

**3. line 207** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_sum=ds_output

## DTOs (Datasets)

### `ds_Master` (58 cols)

| Column | Type | Size |
|---|---|---|
| MOD | STRING | 256 |
| CD_REGION | STRING | 50 |
| CD_DIVISION | STRING | 50 |
| CD_BRANCH | STRING | 50 |
| NM_REGION | STRING | 256 |
| NM_DIVISION | STRING | 256 |
| NM_BRANCH | STRING | 256 |
| ACCYYMM | STRING | 6 |
| CD_COMPANY | STRING | 10 |
| CD_OUT_COMPANY | STRING | 10 |
| NM_OUT_COMPANY | STRING | 10 |
| ISRCORPCD | STRING | 10 |
| CD_PAYTYPE | STRING | 10 |
| YN_SEND | STRING | 1 |
| PAYCHASU | STRING | 3 |
| SEQNO | STRING | 20 |
| PAYINGOUTDT | STRING | 8 |
| WIL_PAYMENT | BIGDECIMAL | 20 |
| DIVIDEAMOUNT | BIGDECIMAL | 20 |
| RETURNAMOUNT | BIGDECIMAL | 20 |
| CAPITALRATE | BIGDECIMAL | 12 |
| CAPITALAMOUNT | BIGDECIMAL | 20 |
| EXPENSERATE | BIGDECIMAL | 12 |
| EXPENSEAMOUNT | BIGDECIMAL | 20 |
| RESERVERATE | BIGDECIMAL | 12 |
| RESERVEAMOUNT | BIGDECIMAL | 20 |
| EVAL_DOWNRATE | BIGDECIMAL | 12 |
| EVAL_DOWNAMOUNT | BIGDECIMAL | 20 |
| PROPORRATE | BIGDECIMAL | 12 |
| PROPORAMOUNT | BIGDECIMAL | 20 |
| RECRUITRATE | BIGDECIMAL | 12 |
| RECRUITAMOUNT | BIGDECIMAL | 20 |
| INTRODUCTION_OLD | BIGDECIMAL | 20 |
| INTRODUCTION | BIGDECIMAL | 20 |
| DISCHARGE | BIGDECIMAL | 20 |
| RESERVERATE1 | BIGDECIMAL | 12 |
| RESERVEAMOUNT1 | BIGDECIMAL | 20 |
| TAXRATE | BIGDECIMAL | 12 |
| TAXAMOUNT | BIGDECIMAL | 20 |
| OPEREXPENSE | BIGDECIMAL | 20 |
| SYSTEMEXPENSE | BIGDECIMAL | 20 |
| BRANCHEXPENSE | BIGDECIMAL | 20 |
| ETC_DEMP1 | BIGDECIMAL | 20 |
| ETC_DEMP2 | BIGDECIMAL | 20 |
| LOANRATE | BIGDECIMAL | 12 |
| LOANAMOUNT | BIGDECIMAL | 20 |
| WAS_PAYMENT | BIGDECIMAL | 20 |
| PAYABLE | BIGDECIMAL | 20 |
| CHECK_REC | STRING | 1 |
| ACCOUNTNUM | STRING | 100 |
| DEPOSITOR | STRING | 30 |
| BANKNM | STRING | 30 |
| BIGO | STRING | 500 |
| GR_COMPANY | BIGDECIMAL | 12 |
| JISA_비례경비1 | BIGDECIMAL | 256 |
| JISA_비례경비금액1 | BIGDECIMAL | 256 |
| JISA_위험충당금1 | BIGDECIMAL | 256 |
| JISA_위험충당금금액1 | BIGDECIMAL | 256 |

### `ds_WSSCD` (3 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 256 |
| ISRCORPNM | STRING | 256 |
| NO_SORT | STRING | 256 |

### `ds_input` (8 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CD_DIVISION | STRING | 20 |
| 점포코드 | STRING | 20 |
| ACCYYMM | STRING | 12 |
| ISRCORPCD | STRING | 20 |
| PAYCHASU | STRING | 6 |
| CD_PAYTYPE | STRING | 20 |
| CD_SENDTYPE | STRING | 20 |
| GBN | STRING | 1 |

### `ds_sum` (17 cols)

| Column | Type | Size |
|---|---|---|
| 총수수료 | STRING | 256 |
| 실지급계 | STRING | 256 |
| 기본경비 | STRING | 256 |
| 비례경비I | STRING | 256 |
| 위험충당금I | STRING | 256 |
| 비례경비II | STRING | 256 |
| 리쿠르팅 | STRING | 256 |
| 위험충당금II | STRING | 256 |
| 지사경비 | STRING | 256 |
| 기타공제1 | STRING | 256 |
| 원천징수 | STRING | 256 |
| 기타공제2 | STRING | 256 |
| 도입 | STRING | 256 |
| 배출 | STRING | 256 |
| 개별지급계 | STRING | 256 |
| FP일괄송금 | STRING | 256 |
| FP일괄지급차 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (41)
- `sta_dept`: 조직
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 원수사
- `stc_01`: 15
- `stc_03`: 15
- `sta_cdAuthority00`: 업적년월
- `stc_02`: 15
- `stc_09`: 20
- `stc_12`: 15
- `sta_cdAuthority04`: 지급성격
- `stc_16`: 15
- `stc_17`: 15
- `sta_cdAuthority06`: 송금형태
- `stc_05`: 15
- `stc_40`: 15
- `stc_00`: 3
- `st_STitle01`: 정산내역(총액기준)
- `stc_boardId01`: 실지급계
- `stc_boardId10`: (+)도입
- `stc_cdProgram`: 총수수료
- `stc_boardId`: (-)기본경비
- `stc_boardId05`: (-)비례경비
- `stc_boardId00`: (-)위험충당금
- `stc_boardId02`: (-)지사경비
- `stc_boardId06`: (-)기타공제1
- `stc_boardId11`: (-)원천징수
- `stc_boardId08`: 리쿠르팅 오버라이딩
- `stc_boardId03`: FP일괄송금
- `stc_boardId14`: FP일괄지급차
- `stc_boardId04`: (-)기타공제2
- `stc_boardId07`: 개별지급계
- `stc_boardId03`: (-)비례경비II
- `stc_boardId04`: (-)비례경비III
- `stc_boardId02`: (-)위험충당금I
- `st_STitle00`: 입금내역
- `stc_03`: 3
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- _... and 1 more_

### Input Controls (20)
- **Combo** (3): cbo_type01, cbo_type02, cbo_Insure
- **MaskEdit** (17): MaskEdit00, MaskEdit01, MaskEdit02, MaskEdit12, MaskEdit03, MaskEdit07, MaskEdit04, MaskEdit09, MaskEdit14, MaskEdit05, MaskEdit10, MaskEdit06, MaskEdit11, MaskEdit08, MaskEdit13, MaskEdit15, MaskEdit16

### UI ↔ Dataset Bindings (17)
- `div_detail00.MaskEdit00.value` ↔ `ds_sum.총수수료`
- `div_detail00.MaskEdit01.value` ↔ `ds_sum.기본경비`
- `div_detail00.MaskEdit02.value` ↔ `ds_sum.위험충당금I`
- `div_detail00.MaskEdit12.value` ↔ `ds_sum.도입`
- `div_detail00.MaskEdit03.value` ↔ `ds_sum.배출`
- `div_detail00.MaskEdit07.value` ↔ `ds_sum.지사경비`
- `div_detail00.MaskEdit04.value` ↔ `ds_sum.개별지급계`
- `div_detail00.MaskEdit09.value` ↔ `ds_sum.기타공제1`
- `div_detail00.MaskEdit14.value` ↔ `ds_sum.위험충당금I`
- `div_detail00.MaskEdit05.value` ↔ `ds_sum.FP일괄송금`
- `div_detail00.MaskEdit10.value` ↔ `ds_sum.원천징수`
- `div_detail00.MaskEdit06.value` ↔ `ds_sum.FP일괄지급차`
- `div_detail00.MaskEdit11.value` ↔ `ds_sum.기타공제2`
- `div_detail00.MaskEdit08.value` ↔ `ds_sum.실지급계`
- `MaskEdit13.value` ↔ `ds_sum.비례경비I`
- `MaskEdit15.value` ↔ `ds_sum.비례경비II`
- `MaskEdit16.value` ↔ `ds_sum.리쿠르팅`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | ACCYYMM | expr:getRowLevel(currow)>0 ? "":"@@@@-@@" |
| 2 | 원수사 | ISRCORPCD |  |
| 3 | 지점 | NM_BRANCH |  |
| 4 |  | YN_SEND |  |
| 5 |  | CD_PAYTYPE |  |
| 6 |  | PAYCHASU |  |
| 7 | 입금일자 | PAYINGOUTDT |  |
| 8 | 총수수료 | WIL_PAYMENT |  |
| 9 | 분할차감/지급 | DIVIDEAMOUNT |  |
| 10 | 수수료환수 | RETURNAMOUNT |  |
| 11 | 기본경비 | OPEREXPENSE |  |
| 12 | 비례경비 | JISA_비례경비1 | 0.00 |
| 12 | 비율(%) | JISA_비례경비1 | 0.00 |
| 13 | 비례경비 | JISA_비례경비금액1 |  |
| 14 | 비율(%) | JISA_위험충당금1 | 0.00 |
| 15 | 위험충당금 | JISA_위험충당금금액1 |  |
| 16 | 점포평가반영 | EVAL_DOWNRATE | 0.00 |
| 16 | 비율(%) | EVAL_DOWNRATE | 0.00 |
| 17 | 평가공제 | EVAL_DOWNAMOUNT |  |
| 18 | 지사경비이체 | BRANCHEXPENSE |  |
| 19 | 기타공제 | ETC_DEMP1 |  |
| 20 | 세금(원천징수 3.3%) | TAXRATE | 0.00 |
| 20 | 비율(%) | TAXRATE | 0.00 |
| 21 | 금액 | TAXAMOUNT |  |
| 22 | 기타공제2 | ETC_DEMP2 |  |
| 23 |    리쿠르팅   오버라이딩 | DISCHARGE |  |
| 24 | 실지급액 | WAS_PAYMENT |  |
| 25 | 배출지사 | NM_OUT_COMPANY |  |
| 26 | 비고 | BIGO |  |
|  | No |  |  |
|  | 송금 |  |  |
|  | 형태 |  |  |
|  | 지급 |  |  |
|  | 성격 |  |  |
|  | 지급 |  |  |
|  | 차수 |  |  |

### Buttons (9)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **리쿠르팅오버라이딩** → `btn_01_onclick`
- `btn_02`: **점포 기타공제 조회** → `fn_searchDeduct`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[required]** `Base.isEmpty(aData[2].code)` → 지점을 선택하세요
