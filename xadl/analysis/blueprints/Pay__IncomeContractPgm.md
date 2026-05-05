# Pay\IncomeContractPgm.xfdl

## API Calls (3)

**1. line 165** — callback: `fn_afterDataSearch`
- args: `MOD=CONT CL_CODE=IS74`
- outDatasets: ds_IS74=ds_output

**2. line 187** — callback: `fn_afterDataSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_InsureCD=ds_output

**3. line 385** — callback: `fn_afterDataSearch`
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

### `ds_input` (16 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 10 |
| 점포코드 | STRING | 10 |
| 보험사구분 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 시작회차 | INT | 2 |
| 종료회차 | INT | 2 |
| 계약시작일자 | STRING | 8 |
| 계약종료일자 | STRING | 8 |
| 증권번호 | STRING | 20 |
| 조회시작년월 | STRING | 6 |
| 조회종료년월 | STRING | 6 |
| 계약상태 | STRING | 100 |
| 조회구분 | STRING | 10 |
| 작업자 | STRING | 10 |
| 권한 | STRING | 256 |
| FP사원 | STRING | 256 |

### `ds_susuBasic_mst` (48 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 10 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 점포명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호CSV | STRING | 256 |
| FP코드 | STRING | 256 |
| FP명 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 계약구분정보 | STRING | 256 |
| 계약구분정보명 | STRING | 256 |
| 계약상세정보 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 피보험자명 | STRING | 256 |
| 상품명 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 최종월도 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 입금건수 | STRING | 256 |
| 보험료 | BIGDECIMAL | 20 |
| 환산성적 | BIGDECIMAL | 20 |
| 환수성적 | BIGDECIMAL | 20 |
| 부활성적 | BIGDECIMAL | 20 |
| 성과지급율 | STRING | 20 |
| 성과수수료 | BIGDECIMAL | 20 |
| 모집유지수수료 | BIGDECIMAL | 20 |
| 기타수수료 | BIGDECIMAL | 20 |
| 환수수수료 | BIGDECIMAL | 20 |
| 일반수수료 | BIGDECIMAL | 20 |
| 일반성과수수료 | BIGDECIMAL | 20 |
| 자동차수수료 | BIGDECIMAL | 20 |
| 자동차성과수수료 | BIGDECIMAL | 20 |
| 수수료합계 | BIGDECIMAL | 20 |
| 비고 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 원장건수 | STRING | 256 |
| 증권번호건수 | STRING | 256 |
| 보험료최소값 | STRING | 256 |
| 보험료최대값 | STRING | 256 |
| 보험료합계 | STRING | 256 |
| 성적최소값 | STRING | 256 |
| 성적최대값 | STRING | 256 |
| 성적합계 | STRING | 256 |
| FP금액 | BIGDECIMAL | 20 |
| FP기준금액 | BIGDECIMAL | 20 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (43)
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
- `stc_07`: 10
- `stc_11`: 15
- `sta_cdAuthority`: 구분
- `stc_01`: 15
- `stc_06`: 15
- `stc_10`: 15
- `sta_cdAuthority01`: 보험사
- `stc_02`: 15
- `stc_05`: 15
- `sta_cdAuthority03`: 회차
- `Static00`: ~
- `stc_17`: 15
- `sta_cdAuthority06`: 계약일자
- `stc_18`: 15
- `stc_14`: 15
- `stc_19`: 10
- `sta_cdAuthority05`: 계약상태
- `stc_08`: 15
- `stc_20`: 20
- `stc_21`: 20
- `sta_cdAuthority02`: 조회년월
- `stc_13`: 10
- `stc_22`: 20
- `sta_cdAuthority07`: 증권번호
- `stc_24`: 15
- `stc_25`: 20
- `stc_04`: 15
- `stc_12`: 15
- `sta_procSw`: 사원
- `stc_16`: 15
- _... and 3 more_

### Input Controls (10)
- **Edit** (5): edt_Time_s, edt_Time_e, edt_ContractNo, edt_procSw_cd, edt_procSw_nm
- **Combo** (1): cbo_Insure
- **Radio** (2): Radio00, Radio00
- **CheckBox** (2): CheckBox00, cb_ISRALL

### Combo/Radio Options
- **Radio00** (Radio): L=생보 | N=손보 | 보기=보기 | 숨김=숨김

### Grid Columns

**`exGrd_detail` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | 업적년월 | expr:getRowLevel(currow) > 0 ? '': '####-##' |
| 2 | 본부명 | 본부명 |  |
| 3 | 지점명 | 지점명 |  |
| 4 | 팀명 | 팀명 |  |
| 5 | 보험사명 | 보험사명 |  |
| 6 | 증권번호 | 증권번호 |  |
| 7 | FP코드 | FP코드 |  |
| 8 | FP명 | FP명 |  |
| 9 | 계약구분 | 계약구분 |  |
| 10 | 계약상태 | 계약구분정보명 |  |
| 11 | 계약상세 | 계약상세정보 |  |
| 12 | 계약일자 | 계약일자 |  |
| 13 | 계약자 | 계약자명 |  |
| 14 | 피보험자 | 피보험자명 |  |
| 15 | 상품명 | 상품명 |  |
| 16 | 납입방법 | 납입방법 |  |
| 17 | 최종월도 | 최종월도 |  |
| 18 | 납입
 회차 | 납입회차 |  |
| 19 | 입금
 건수 | 입금건수 |  |
| 20 | 보험료 | 보험료 |  |
| 21 | 환산성적 | 환산성적 |  |
| 22 | 환수성적 | 환수성적 |  |
| 23 | 부활성적 | 부활성적 |  |
| 24 | 성과
 지급율 | 성과지급율 |  |
| 25 | 성과수수료 | 성과수수료 |  |
| 26 | 모집유지
 수수료 | 모집유지수수료 |  |
| 27 | 기타수수료 | 기타수수료 |  |
| 28 | 환수수수료 | 환수수수료 |  |
| 29 | 일반
 수수료 | 일반수수료 |  |
| 30 | 일반
 성과수수료 | 일반성과수수료 |  |
| 31 | 자동차
 수수료 | 자동차수수료 |  |
| 32 | 자동차
 성과수수료 | 자동차성과수수료 |  |
| 33 | 수수료합계
 (원수사수입금액) | 수수료합계 |  |
| 34 | FP기준금액 | FP기준금액 |  |
| 35 | FP금액 | FP금액 |  |
| 36 | 비고 | 비고 |  |
|  | No |  |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Btn_Gugan_Search`: **구간조회** → `div_search_Btn_Gugan_Search_onclick`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_initProcSw`: **..** → `div_search_btn_initProcSw_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[required]** `Base.isEmpty(sIS)` → 보험사를 선택하세요
- **[required]** `Base.isEmpty(aData[2].code)` → 지점을 선택하세요.
- **[required]** `(Base.isEmpty(sIS)) \|\| (sIS == "ISR000") \|\| (sIS == "ISR100") \|\| (sIS == "ISR200` → 보험사를 선택하세요.[전체]를 선택할 수 없습니다.
