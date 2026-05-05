# Pay\FPIncomeCalcDataPgmView.xfdl

## API Calls (4)

**1. line 144** — callback: `fn_afterDataSearch`
- args: `MOD=CONT CL_CODE=IS74`
- outDatasets: ds_IS74=ds_output

**2. line 167** — callback: `fn_afterDataSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_InsureCD=ds_output

**3. line 186** — callback: `fn_afterSearch1`
- args: `사용여부=Y 점포레벨=`
- outDatasets: ds_dept=ds_output1

**4. line 358** — callback: `fn_afterDataSearch`
- inDatasets: ds_input=ds_input
- outDatasets: sDs+"=ds_output"

## DTOs (Datasets)

### `ds_IS74` (17 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 10 |
| CD_CODE | STRING | 10 |
| NM_CODE | STRING | 40 |
| NM_REMARK | STRING | 200 |
| YN_USE | STRING | 1 |
| STR_RELATION1 | STRING | 60 |
| STR_RELATION2 | STRING | 60 |
| STR_RELATION3 | STRING | 60 |
| STR_RELATION4 | STRING | 60 |
| STR_RELATION5 | STRING | 60 |
| STR_RELATION6 | STRING | 60 |
| NUM_RELATION1 | BIGDECIMAL | 20 |
| NUM_RELATION2 | BIGDECIMAL | 20 |
| NUM_RELATION3 | BIGDECIMAL | 20 |
| NUM_RELATION4 | BIGDECIMAL | 20 |
| YN_SYSTEM | STRING | 1 |
| NO_SORT | INT | 11 |

### `ds_InsureCD` (4 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 256 |
| ISRCORPNM | STRING | 256 |
| STR_RELATION2 | STRING | 256 |
| NO_SORT | STRING | 256 |

### `ds_basicCode` (7 cols)

| Column | Type | Size |
|---|---|---|
| 항목구분코드 | STRING | 256 |
| 항목코드 | STRING | 256 |
| 실제칼럼명 | STRING | 256 |
| 컬럼ID | STRING | 256 |
| user_type_id | STRING | 256 |
| max_length | STRING | 256 |
| 항목명 | STRING | 256 |

### `ds_dept` (3 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 사용여부 | STRING | 256 |

### `ds_input` (14 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 시작회차 | STRING | 256 |
| 종료회차 | STRING | 256 |
| 계약시작일 | STRING | 256 |
| 계약종료일 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 조회시작년월 | STRING | 256 |
| 조회종료년월 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 조회구분 | STRING | 256 |

### `ds_susuBasic_mst` (39 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 자동차상세구분 | STRING | 256 |
| 납입방법 | STRING | 256 |
| SEQ | STRING | 256 |
| 계약상태명 | STRING | 256 |
| 보험사계약상태 | STRING | 256 |
| 보험사계약상세상태 | STRING | 256 |
| 보험사납입방법 | STRING | 256 |
| 연체회차 | STRING | 256 |
| 미유지회차 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 원계약청약일자 | STRING | 256 |
| 상품구분 | STRING | 256 |
| 상품명 | STRING | 256 |
| 보종 | STRING | 256 |
| 지급타입 | STRING | 256 |
| 계약자 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 보험료 | FLOAT | 256 |
| 환산보험료 | FLOAT | 256 |
| 초년도환산보험료 | FLOAT | 256 |
| 최종납입일 | STRING | 256 |
| 연체여부 | STRING | 256 |
| 정산대상여부 | STRING | 256 |
| 마감여부 | STRING | 256 |
| 본부 | STRING | 256 |
| 지사 | STRING | 256 |
| 지점 | STRING | 256 |
| 팀 | STRING | 256 |
| 모집사원 | STRING | 256 |
| 수금사원 | STRING | 256 |
| 자료구분 | STRING | 256 |
| 용도구분 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (42)
- `st_STitle00`: 상세현황
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority00`: 업적년월
- `stc_03`: 15
- `stc_11`: 15
- `sta_cdAuthority`: 구분
- `stc_01`: 15
- `stc_06`: 15
- `sta_cdAuthority01`: 보험사
- `stc_02`: 15
- `stc_05`: 15
- `sta_cdAuthority03`: 회차
- `Static00`: ~
- `stc_17`: 15
- `sta_cdAuthority06`: 계약일자
- `stc_14`: 15
- `stc_19`: 10
- `stc_08`: 15
- `stc_20`: 20
- `stc_21`: 20
- `stc_13`: 10
- `stc_22`: 20
- `stc_24`: 15
- `sta_cdAuthority05`: 계약상태
- `sta_cdAuthority02`: FP사번
- `stc_04`: 15
- `sta_cdAuthority04`: 증권번호
- `sta_cdAuthority08`: 조회년월
- `stc_07`: 10
- `stc_16`: 15
- `stc_18`: 20
- `stc_25`: 15
- `stc_26`: 15
- `stc_27`: 15
- _... and 2 more_

### Input Controls (9)
- **Edit** (5): edt_Time_s, edt_Time_e, edt_sawon_cd, edt_sawon_nm, edt_ContractNo
- **Combo** (1): cbo_Insure
- **Radio** (1): Radio00
- **CheckBox** (2): cb_ISRALL, CheckBox00

### Combo/Radio Options
- **Radio00** (Radio): L=생보 | N=손보

### UI ↔ Dataset Bindings (2)
- `div_search.edt_sawon_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_sawon_nm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrd_detail` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | 업적년월 | ####-## |
| 2 | 본부명 | 본부 |  |
| 3 | 지사명 | 지사 |  |
| 4 | 지점명 | 지점 |  |
| 5 | 팀명 | 팀 |  |
| 6 | 보험사명 | 보험사코드 |  |
| 7 | 증권번호 | 증권번호 |  |
| 8 | 납입
 회차 | 납입회차 |  |
| 9 | 상품
 종류 | 상품종류 |  |
| 10 | 자동차
 상세구분 | 자동차상세구분 |  |
| 11 | 납입
 방법 | 납입방법 |  |
| 12 | 계약
 상태 | 계약상태명 |  |
| 13 | 보험사
 계약상태 | 보험사계약상태 |  |
| 14 | 보험사계약
 상세상태 | 보험사계약상세상태 |  |
| 15 | 보험사
 납입방법 | 보험사납입방법 |  |
| 16 | 연체
 회차 | 연체회차 |  |
| 17 | 미유지
 회차 | 미유지회차 |  |
| 18 | 계약일자 | 계약일자 | expr:Base.isEmpty(계약일자) ? "" : 계약일자 == "" ? "" : "####-##-##" |
| 19 | 원계약
 청약일자 | 원계약청약일자 | expr:Base.isEmpty(원계약청약일자) ? "" : 원계약청약일자 == "" ? "" : "####-##-##" |
| 20 | 상품
 구분 | 상품구분 |  |
| 21 | 상품명 | 상품명 |  |
| 22 | 보종 | 보종 |  |
| 23 | 지급타입 | 지급타입 |  |
| 24 | 계약자 | 계약자 |  |
| 25 | 피보험자 | 피보험자 |  |
| 26 | 보험료 | 보험료 |  |
| 27 | 환산보험료 | 환산보험료 |  |
| 28 | 초년도환산보험료 | 초년도환산보험료 |  |
| 29 | 최종납입일 | 최종납입일 |  |
| 30 | 연체
 여부 | 연체여부 |  |
| 31 | 정산대상
 여부 | 정산대상여부 |  |
| 32 | 마감
 여부 | 마감여부 |  |
|  | NO |  |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initSawon`: **..** → `div_search_btn_initCollectSw_onclick`
- `Btn_Gugan_Search`: **구간조회** → `div_search_Btn_Gugan_Search_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[required]** `Base.isEmpty(sIS)` → 보험사를 선택하세요
- **[required]** `Base.isEmpty(aData[2].code)` → 지점을 선택하세요.
- **[required]** `(Base.isEmpty(sIS)) \|\| (sIS == "ISR000") \|\| (sIS == "ISR100") \|\| (sIS == "ISR200` → 보험사를 선택하세요.[전체]를 선택할 수 없습니다.
