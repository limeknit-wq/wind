# Company\IncomeCalItemMaster.xfdl

## API Calls (10)

**1. line 133** — callback: `fn_afterSearch`
- args: `"gbn=main ISRCORPCD="+gbnWSS+" INITEMGBCD="+gbnCode+" INITEMGBNM="+gbnName	
					+" 보험사명="+sTblNm
					+" 보험사코드="+gbnWSS`
- outDatasets: ds_main=ds_output", ds_tbl=ds_output_tbl", ds_rptList00=ds_output_rpt

**2. line 203** — callback: `fn_afterSave`
- args: `"gbn="+sArgs`

**3. line 289** — callback: ``
- outDatasets: ds_WSSCD=ds_output_insure

**4. line 335** — callback: ``
- args: `"보험사코드="+sInsuCode
			+" 항목구분코드="+sINITEMGBCD
			+" 항목코드="+sINITEMCD`
- outDatasets: ds_SQL=ds_output_calc", ds_SQL_his=ds_output_his

**5. line 407** — callback: `fn_afterSearch`
- args: `gbn='detail' ISRCORPCD="+wrapQuote(gbnWWS)+" INITEMGBCD="+wrapQuote(gbnCD)+" 분류코드='C01'`
- outDatasets: ds_detail=ds_output", ds_payul00=ds_output_rate

**6. line 575** — callback: ``
- args: `"테이블명="+sTblNm`
- outDatasets: ds_column=ds_output_col

**7. line 716** — callback: ``
- args: `"NO_EMP="+gv_userId`
- inDatasets: ds_input=ds_SQL:U

**8. line 887** — callback: ``
- args: `"마감년월="+sDate+" 원수사코드="+sInsureCd+" 작업항목구분코드="+sInitemgbCd+" 작업항목코드="+sInitemCd+" 일련번호="+sSeq`
- outDatasets: ds_income_result=ds_output_incal

**9. line 938** — callback: ``
- args: `"gbn=detail ISRCORPCD="+gbnWWS+" 분류코드="+gbnCD`
- outDatasets: ds_payul01=ds_output_rate

**10. line 966** — callback: ``
- args: `"사원코드="+gv_userId+" 사원명="+gv_userName`
- outDatasets: ds_work_wonsusa=ds_output

## DTOs (Datasets)

### `ds_CSDBFAF` (2 cols)

| Column | Type | Size |
|---|---|---|
| cd | STRING | 256 |
| data | STRING | 256 |

### `ds_SQL` (19 cols)

| Column | Type | Size |
|---|---|---|
| 항목명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 항목구분코드 | STRING | 256 |
| 항목코드 | STRING | 256 |
| 구분 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 적용지급율01 | STRING | 256 |
| 적용지급율02 | STRING | 256 |
| 적용지급율03 | STRING | 256 |
| 적용지급율04 | STRING | 256 |
| 칼럼01 | STRING | 256 |
| 칼럼부호 | STRING | 256 |
| 테이블명 | STRING | 256 |
| 조건01 | STRING | 500 |
| 조건02 | STRING | 500 |
| 계산식 | STRING | 256 |
| SP명 | STRING | 256 |
| 비고 | STRING | 5000 |
| 계산식명칭 | STRING | 256 |

### `ds_SQL_his` (21 cols)

| Column | Type | Size |
|---|---|---|
| 처리구분 | STRING | 256 |
| 항목명 | STRING | 256 |
| 수정일자 | DATE | 256 |
| 항목구분코드 | STRING | 256 |
| 항목코드 | STRING | 256 |
| 구분 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 적용지급율01 | STRING | 256 |
| 적용지급율02 | STRING | 256 |
| 적용지급율03 | STRING | 256 |
| 적용지급율04 | STRING | 256 |
| 칼럼01 | STRING | 256 |
| 칼럼부호 | STRING | 256 |
| 테이블명 | STRING | 256 |
| 조건01 | STRING | 256 |
| 조건02 | STRING | 256 |
| 계산식 | STRING | 256 |
| SP명 | STRING | 256 |
| 수정자 | STRING | 256 |
| 계산식명칭 | STRING | 256 |
| 비고 | STRING | 500 |

### `ds_WSSCD` (4 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 256 |
| ISRCORPNM | STRING | 256 |
| NO_SORT | STRING | 256 |
| STR_RELATION10 | STRING | 256 |

### `ds_calcType` (2 cols)

| Column | Type | Size |
|---|---|---|
| INITEMGBCD | STRING | 256 |
| INITEMGBNM | STRING | 256 |

### `ds_column` (1 cols)

| Column | Type | Size |
|---|---|---|
| 항목명 | STRING | 256 |

### `ds_detail` (25 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 10 |
| INITEMGBCD | STRING | 10 |
| INITEMCD | STRING | 10 |
| INITEMNM | STRING | 50 |
| SORTNUM | INT | 6 |
| USEYN | STRING | 1 |
| BIGO | STRING | 100 |
| CSDBFAF | STRING | 2 |
| YN_FPTARGET | STRING | 1 |
| YN_INCOMESUM | STRING | 1 |
| YN_RETURNSUM | STRING | 1 |
| YN_RATE | STRING | 1 |
| CALCNUM | INT | 6 |
| CALCYN | STRING | 1 |
| REDISTYN | STRING | 1 |
| YN_INCOMESUM_COMP | STRING | 1 |
| YN_INCOMESUM_JISA | STRING | 1 |
| RPT_INITEMCD_DTL | STRING | 256 |
| RPT_INITEMCD_TOT | STRING | 256 |
| RPT_INITEMCD_OUT | STRING | 256 |
| FP_INITEMCD | STRING | 256 |
| YN_CALC_BTN | STRING | 1 |
| YN_RPT_INCOME | STRING | 1 |
| INITEMNO | INT | 11 |
| FP_RATE | FLOAT | 10 |

### `ds_income_result` (1 cols)

| Column | Type | Size |
|---|---|---|
| 금액 | STRING | 255 |

### `ds_main` (5 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 10 |
| INITEMGBCD | STRING | 10 |
| INITEMGBNM | STRING | 30 |
| SORTNUM | INT | 6 |
| USEYN | STRING | 1 |

### `ds_payul00` (6 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 256 |
| INITEMGBCD | STRING | 256 |
| INITEMCD | STRING | 256 |
| INITEMNM | STRING | 256 |
| YN_RATE | STRING | 256 |
| itmCD | STRING | 256 |

### `ds_payul01` (6 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 256 |
| INITEMGBCD | STRING | 256 |
| INITEMCD | STRING | 256 |
| INITEMNM | STRING | 256 |
| YN_RATE | STRING | 256 |
| itmCD | STRING | 256 |

### `ds_payul02` (6 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 256 |
| INITEMGBCD | STRING | 256 |
| INITEMCD | STRING | 256 |
| INITEMNM | STRING | 256 |
| YN_RATE | STRING | 256 |
| itmCD | STRING | 256 |

### `ds_payul03` (6 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 256 |
| INITEMGBCD | STRING | 256 |
| INITEMCD | STRING | 256 |
| INITEMNM | STRING | 256 |
| YN_RATE | STRING | 256 |
| itmCD | STRING | 256 |

### `ds_payul04` (6 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 256 |
| INITEMGBCD | STRING | 256 |
| INITEMCD | STRING | 256 |
| INITEMNM | STRING | 256 |
| YN_RATE | STRING | 256 |
| itmCD | STRING | 256 |

### `ds_rptList00` (4 cols)

| Column | Type | Size |
|---|---|---|
| 항목구분코드 | STRING | 256 |
| 항목코드 | STRING | 256 |
| 항목명 | STRING | 256 |
| 순서 | STRING | 256 |

### `ds_rptList01` (4 cols)

| Column | Type | Size |
|---|---|---|
| 항목구분코드 | STRING | 256 |
| 항목코드 | STRING | 256 |
| 항목명 | STRING | 256 |
| 순서 | STRING | 256 |

### `ds_rptList02` (4 cols)

| Column | Type | Size |
|---|---|---|
| 항목구분코드 | STRING | 256 |
| 항목코드 | STRING | 256 |
| 항목명 | STRING | 256 |
| 순서 | STRING | 256 |

### `ds_rptList03` (4 cols)

| Column | Type | Size |
|---|---|---|
| 항목구분코드 | STRING | 256 |
| 항목코드 | STRING | 256 |
| 항목명 | STRING | 256 |
| 순서 | STRING | 256 |

### `ds_rptList04` (4 cols)

| Column | Type | Size |
|---|---|---|
| 항목구분코드 | STRING | 256 |
| 항목코드 | STRING | 256 |
| 항목명 | STRING | 256 |
| 순서 | STRING | 256 |

### `ds_tbl` (2 cols)

| Column | Type | Size |
|---|---|---|
| 테이블명코드 | STRING | 256 |
| 테이블명 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (51)
- `stc_35`: 10
- `stc_18`: 20
- `stc_01`: 15
- `sta_wonsusa`: 보험사
- `stc_00`: 15
- `stc_02`: 15
- `sta_gbnNM`: 분류명
- `stc_03`: 15
- `sta_gbnCD`: 분류코드
- `stc_04`: 15
- `stc_05`: 10
- `stc_40`: 15
- `stc_02`: 3
- `Static02`: 분류
- `stc_00`: 3
- `Static00`: 상세정보
- `sta_gbnNM`: 산출식 설명
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_gbnCD`: 지급율1
- `stc_04`: 15
- `sta_gbnCD00`: 지급율2
- `sta_gbnCD01`: 지급율3
- `sta_gbnCD02`: 컬럼명
- `stc_05`: 15
- `sta_gbnCD03`: (계산식)
- `sta_gbnCD04`: 테이블
- `stc_07`: 15
- `sta_gbnCD05`: 조건절1
- `sta_gbnCD06`: 조건절2
- `stc_00`: 15
- `stc_01`: 15
- `stc_02`: 15
- `stc_03`: 15
- `Static00`: 마감년월
- `stc_06`: 15
- `sta_gbnCD07`: 지급율4
- `Static01`: (%)
- `sta_gbnCD`: 지급율1
- `stc_04`: 15
- `sta_gbnCD00`: 지급율2
- _... and 11 more_

### Input Controls (25)
- **Edit** (10): edt_gbnNM, edt_gbnCD, Edit00, Edit01, Edit02, Edit03, Edit04, Edit04, Edit00, Edit00
- **Combo** (11): cbo_WSS, Combo02, Combo03, Combo04, Combo00, Combo01, Combo00, Combo02, Combo03, Combo04, Combo01
- **MaskEdit** (1): MaskEdit00
- **TextArea** (3): TextArea01, TextArea00, TxtArea_Bigo

### Combo/Radio Options
- **Combo00** (Combo): -선택- | +=+ | -=- | *=x | ::선택:: | +=+ | -=- | *=x

### UI ↔ Dataset Bindings (19)
- `Div00.Tab00.tabpage2.TextArea01.value` ↔ `ds_SQL.계산식`
- `Div00.Edit00.value` ↔ `ds_detail.INITEMNM`
- `Div00.Tab00.tabpage1.Combo03.value` ↔ `ds_SQL.적용지급율02`
- `Div00.Tab00.tabpage1.Combo04.value` ↔ `ds_SQL.적용지급율03`
- `Div00.Tab00.tabpage1.Edit00.value` ↔ `ds_SQL.칼럼01`
- `Div00.Tab00.tabpage1.Edit02.value` ↔ `ds_SQL.조건01`
- `Div00.Tab00.tabpage1.Edit03.value` ↔ `ds_SQL.조건02`
- `Div00.Tab00.tabpage1.Combo00.value` ↔ `ds_SQL.칼럼부호`
- `Div00.Tab00.tabpage3.Edit00.value` ↔ `ds_SQL.SP명`
- `Div00.Tab00.tabpage2.TextArea00.value` ↔ `ds_SQL.계산식명칭`
- `Div00.Tab00.tabpage1.Combo02.value` ↔ `ds_SQL.적용지급율01`
- `Div00.Tab00.tabpage2.Combo02.value` ↔ `ds_SQL.적용지급율01`
- `Div00.Tab00.tabpage2.Combo03.value` ↔ `ds_SQL.적용지급율02`
- `Div00.Tab00.tabpage2.Combo04.value` ↔ `ds_SQL.적용지급율03`
- `Div00.Tab00.tabpage1.MaskEdit00.value` ↔ `ds_income_result.금액`
- `Div00.Tab00.tabpage1.Edit01.value` ↔ `ds_SQL.테이블명`
- `Div00.Tab00.tabpage1.Edit04.value` ↔ `ds_SQL.적용지급율04`
- `Div00.Tab00.tabpage2.Edit04.value` ↔ `ds_SQL.적용지급율04`
- `Div00.Tab00.tabpage3.TxtArea_Bigo.value` ↔ `ds_SQL.비고`

### Grid Columns

**`exGrd_main` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 분류명 | INITEMGBNM |  |
| 2 |  | SORTNUM |  |
| 3 |  | USEYN |  |
|  |  | INITEMGBCD |  |
|  | 분류 | INITEMGBCD |  |
|  | 코드 | INITEMGBCD |  |
|  | 표시 | INITEMGBCD |  |
|  | 순서 | INITEMGBCD |  |
|  | 사용 | INITEMGBCD |  |
|  | 유무 | INITEMGBCD |  |

**`exGrd_detail` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 |  | INITEMNM |  |
| 2 |  | SORTNUM |  |
| 3 |  | USEYN |  |
| 4 | FP정산 | YN_FPTARGET |  |
| 4 |  | YN_FPTARGET |  |
| 5 |  | FP_RATE |  |
| 6 | 수입수수료 | YN_RATE |  |
| 6 |  | YN_RATE |  |
| 7 |  | CALCNUM |  |
| 8 |  | CALCYN |  |
| 9 |  | YN_INCOMESUM_JISA |  |
| 10 |  | YN_INCOMESUM_COMP |  |
| 11 |  | YN_CALC_BTN |  |
| 12 |  | YN_RPT_INCOME |  |
| 13 |  | RPT_INITEMCD_DTL |  |
| 14 |  | RPT_INITEMCD_TOT |  |
| 15 |  | RPT_INITEMCD_OUT |  |
| 16 | 비고 | BIGO |  |
|  |  | INITEMCD |  |
|  |  | INITEMCD |  |
|  | 항목 | INITEMCD |  |
|  | 코드 | INITEMCD |  |
|  |  | INITEMCD |  |
|  | 항목명 | INITEMCD |  |
|  |  | INITEMCD |  |
|  |  | INITEMCD |  |
|  | 표시 | INITEMCD |  |
|  | 순서 | INITEMCD |  |
|  |  | INITEMCD |  |
|  | 사용 | INITEMCD |  |
|  | 유무 | INITEMCD |  |
|  | 대상 | INITEMCD |  |
|  | 유무 | INITEMCD |  |
|  | 지급율 | INITEMCD |  |
|  | (%) | INITEMCD |  |
|  | 지급 | INITEMCD |  |
|  | 율 | INITEMCD |  |
|  | 계산 | INITEMCD |  |
|  | 순서 | INITEMCD |  |
|  | 계산 | INITEMCD |  |
|  | 여부 | INITEMCD |  |
|  | 조직소득 | INITEMCD |  |
|  | 합산여부 | INITEMCD |  |
|  | 회사소득 | INITEMCD |  |
|  | 합산여부 | INITEMCD |  |
|  | 정산버튼 | INITEMCD |  |
|  | 활성여부 | INITEMCD |  |
|  | 명세서 | INITEMCD |  |
|  | 출력여부 | INITEMCD |  |
|  | 상세 | INITEMCD |  |
|  | 내역 | INITEMCD |  |
|  | 총괄 | INITEMCD |  |
|  | 내역 | INITEMCD |  |
|  | 출금 | INITEMCD |  |
|  | 자료 | INITEMCD |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 항목명 | 항목명 |  |
| 1 | 항목명 | 항목코드 |  |
| 1 | 항목코드 | 항목코드 |  |
| 2 | 수정일자 | 적용지급율01 |  |
| 2 | 적용지급율01 | 적용지급율01 |  |
| 3 | 적용지급율01 | 적용지급율02 |  |
| 3 | 적용지급율02 | 적용지급율02 |  |
| 4 | 적용지급율02 | 적용지급율03 |  |
| 4 | 적용지급율03 | 적용지급율03 |  |
| 5 | 적용지급율03 | 적용지급율04 |  |
| 5 | 적용지급율04 | 적용지급율04 |  |
| 6 | 적용지급율04 | 칼럼01 |  |
| 6 | 칼럼01 | 칼럼01 |  |
| 7 | 칼럼01 | 칼럼부호 |  |
| 7 | 칼럼부호 | 칼럼부호 |  |
| 8 | 칼럼부호 | 테이블명 |  |
| 8 | 테이블명 | 테이블명 |  |
| 9 | 테이블명 | 조건01 |  |
| 9 | 조건01 | 조건01 |  |
| 10 | 조건01 | 조건02 |  |
| 10 | 조건02 | 조건02 |  |
| 11 | 조건02 | 계산식 |  |
| 11 | 계산식 | 계산식 |  |
| 12 | 계산식 | SP명 |  |
| 12 | SP명 | SP명 |  |
| 13 | SP명 | 비고 |  |
| 13 | 비고 | 비고 |  |
| 14 | 계산식명칭 | 계산식명칭 |  |
| 15 | 비고 | 비고 |  |
| 16 | 수정자 | 수정자 |  |
|  | 처리구분 | 항목명 |  |
|  | 항목명 | 항목명 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 지급율 | INITEMNM |  |

### Buttons (17)
- `btn_03`: **행추가** → `btn_03_onclick`
- `btn_04`: **행삭제** → `btn_04_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규**
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `Button00`: **쿼리검증 및 결과** → `Div00_Tab00_tabpage1_Button00_onclick`
- `Button00`: **수식** → `Div00_Tab00_tabpage2_Button00_onclick`
- `Button01`: **초기화** → `Div00_Tab00_tabpage2_Button01_onclick`
- `Button00`: **추가** → `Div00_Tab00_tabpage3_Button00_onclick`
- `btn_ok`: **저장** → `Div00_btn_ok_onclick`
- `btn_03`: **행추가** → `Div00_btn_03_onclick`
- `btn_04`: **행삭제** → `Div00_btn_04_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[required]** `Base.isEmpty(gbnWWS)&&Base.isEmpty(gbnCD)` → 등록할 분류리스트의 원수사 정보가 없습니다.
