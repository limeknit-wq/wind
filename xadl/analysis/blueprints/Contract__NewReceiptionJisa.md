# Contract\NewReceiptionJisa.xfdl

## API Calls (11)

**1. line 207** — callback: `fv_callBackfnc_del`
- args: `fv_arg`
- inDatasets: ds_input=

**2. line 236** — callback: `fv_callBackfnc_del`
- args: `fv_arg`
- inDatasets: ds_input="+fv_targetDsTxt+":A

**3. line 271** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_conNewLongList:U

**4. line 681** — callback: ``

**5. line 702** — callback: ``

**6. line 719** — callback: ``

**7. line 857** — callback: `fn_afterSearch`
- args: `fv_schArg`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_output"

**8. line 900** — callback: `fn_afterUploadSearch`
- args: `fv_schArg`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_list"

**9. line 1164** — callback: `fn_afterMatchUdate`
- args: `oArgs`

**10. line 1322** — callback: ``

**11. line 1368** — callback: `fn_afterSearchTab4`
- args: `fv_arg`
- inDatasets: ds_input=
- outDatasets: ds_tab4_dtl=ds_output

## DTOs (Datasets)

### `ds_basicFormat` (16 cols)

| Column | Type | Size |
|---|---|---|
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| FP코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험료 | BIGDECIMAL | 256 |
| 계약일 | STRING | 256 |
| 영수일 | STRING | 256 |
| 계약자 | STRING | 256 |
| 상품코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 보종 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 배서구분 | STRING | 256 |
| 회차 | STRING | 256 |
| 보험만기일 | STRING | 256 |
| 비고 | STRING | 500 |

### `ds_basicNewCon` (16 cols)

| Column | Type | Size |
|---|---|---|
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험료 | BIGDECIMAL | 256 |
| 계약일 | STRING | 256 |
| 영수일 | STRING | 256 |
| 계약자 | STRING | 256 |
| 상품코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 배서구분 | STRING | 256 |
| 회차 | STRING | 256 |
| 보험만기일 | STRING | 256 |
| 비고 | STRING | 500 |
| 보종 | STRING | 256 |

### `ds_conNewBasicList` (32 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 256 |
| SEQ | STRING | 256 |
| 작업일자 | STRING | 8 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 증권번호 | STRING | 20 |
| 보험사코드 | STRING | 15 |
| 보험사명 | STRING | 40 |
| 업로드구분 | STRING | 256 |
| 관리인사용인코드 | STRING | 50 |
| 관리인사원코드 | STRING | 50 |
| 관리인사원명 | STRING | 50 |
| 모집인사용인코드 | STRING | 50 |
| 모집인사원코드 | STRING | 50 |
| 모집인사원명 | STRING | 50 |
| 보험료 | STRING | 20 |
| 계약일자 | STRING | 10 |
| 영수일자 | STRING | 10 |
| 계약자명 | STRING | 50 |
| 상품코드 | STRING | 20 |
| 상품명 | STRING | 100 |
| 보종코드 | STRING | 256 |
| 보험종목 | STRING | 40 |
| 납입방법 | STRING | 10 |
| 배서구분 | STRING | 50 |
| 회차 | STRING | 20 |
| 보험만기일 | STRING | 256 |
| 계약반영여부 | STRING | 256 |
| 계약미반영사유 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_conNewLongList` (31 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 1 |
| 사업단 | STRING | 10 |
| 작업일자 | STRING | 8 |
| 보험사코드 | STRING | 10 |
| 증권번호 | STRING | 50 |
| 모집사원코드 | STRING | 15 |
| 모집사원명 | STRING | 40 |
| 수금사원코드 | STRING | 15 |
| 수금사원명 | STRING | 40 |
| 계약자 | STRING | 50 |
| 계약자_생년월일 | STRING | 8 |
| 계약자_휴대폰 | STRING | 15 |
| 피보험자 | STRING | 50 |
| 피보험자_생년월일 | STRING | 8 |
| 피보험자_휴대폰 | STRING | 15 |
| 상품명 | STRING | 250 |
| 계약일자 | STRING | 10 |
| 보험시작일자 | STRING | 10 |
| 보험종료일자 | STRING | 10 |
| 납입보험료 | BIGDECIMAL | 20 |
| 환산보험료 | BIGDECIMAL | 20 |
| 수금방법 | STRING | 20 |
| 이체일자 | STRING | 10 |
| 납입방법 | STRING | 20 |
| 납입기간_년납 | BIGDECIMAL | 20 |
| 납입기간_세납 | BIGDECIMAL | 20 |
| 계약상태 | STRING | 10 |
| 계약존재여부 | STRING | 1 |
| 계약반영여부 | STRING | 1 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 23 |

### `ds_excel` (6 cols)

| Column | Type | Size |
|---|---|---|
| 주민번호 | STRING | 20 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 본부명 | STRING | 100 |
| 지사명 | STRING | 100 |
| 지점명 | STRING | 256 |

### `ds_excel_insure` (1 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사업단 | STRING | 256 |
| 작업일자 | STRING | 256 |
| 모집인사원코드 | STRING | 256 |
| 제휴사구분 | STRING | 256 |
| 제휴사 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 모집인사원명 | STRING | 256 |

### `ds_insure` (1 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |

### `ds_list` (11 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 사용인코드 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 비고 | STRING | 256 |
| 검증 | STRING | 256 |
| 본부 | STRING | 256 |
| 지사 | STRING | 256 |
| 지점 | STRING | 256 |
| 보험사코드 | STRING | 256 |

### `ds_longFormat` (33 cols)

| Column | Type | Size |
|---|---|---|
| 모집사원명 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원검색 | STRING | 256 |
| 수금사원명 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 수금사원검색 | STRING | 256 |
| 계약자 | STRING | 256 |
| 계약자_생년월일 | STRING | 256 |
| 계약자_휴대폰 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 피보험자_생년월일 | STRING | 256 |
| 피보험자_휴대폰 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 상품검색 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 보험시작일자 | STRING | 256 |
| 보험종료일자 | STRING | 256 |
| 납입보험료 | BIGDECIMAL | 256 |
| 환산보험료 | BIGDECIMAL | 256 |
| 납입방법 | STRING | 256 |
| 수금방법 | STRING | 256 |
| 이체일자 | STRING | 256 |
| 납입기간_년납 | BIGDECIMAL | 256 |
| 납입기간_세납 | BIGDECIMAL | 256 |
| 계약상태 | STRING | 256 |
| 업로드유무 | STRING | 256 |
| 보종코드 | STRING | 256 |
| 사업단 | STRING | 256 |
| 작업일자 | STRING | 256 |
| 계약존재여부 | STRING | 256 |
| 계약반영여부 | STRING | 256 |

### `ds_longNewCon` (33 cols)

| Column | Type | Size |
|---|---|---|
| 모집사원명 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원검색 | STRING | 256 |
| 수금사원명 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 수금사원검색 | STRING | 256 |
| 계약자 | STRING | 256 |
| 계약자_생년월일 | STRING | 256 |
| 계약자_휴대폰 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 피보험자_생년월일 | STRING | 256 |
| 피보험자_휴대폰 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 상품검색 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 보험시작일자 | STRING | 256 |
| 보험종료일자 | STRING | 256 |
| 납입보험료 | BIGDECIMAL | 256 |
| 환산보험료 | BIGDECIMAL | 256 |
| 납입방법 | STRING | 256 |
| 수금방법 | STRING | 256 |
| 이체일자 | STRING | 256 |
| 납입기간_년납 | BIGDECIMAL | 256 |
| 납입기간_세납 | BIGDECIMAL | 256 |
| 계약상태 | STRING | 256 |
| 업로드유무 | STRING | 256 |
| 보종코드 | STRING | 256 |
| 사업단 | STRING | 256 |
| 작업일자 | STRING | 256 |
| 계약존재여부 | STRING | 256 |
| 계약반영여부 | STRING | 256 |

### `ds_org` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 50 |

### `ds_result_txt` (1 cols)

| Column | Type | Size |
|---|---|---|
| 결과 | STRING | 256 |

### `ds_sawonSimple` (2 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_tab4_dtl` (27 cols)

| Column | Type | Size |
|---|---|---|
| 사업단 | STRING | 10 |
| 작업일자 | STRING | 8 |
| 제휴사 | STRING | 10 |
| 증권번호 | STRING | 50 |
| 모집사원코드 | STRING | 15 |
| 수금사원코드 | STRING | 15 |
| 계약자 | STRING | 50 |
| 계약자_생년월일 | STRING | 8 |
| 계약자_휴대폰 | STRING | 15 |
| 피보험자 | STRING | 50 |
| 피보험자_생년월일 | STRING | 8 |
| 피보험자_휴대폰 | STRING | 15 |
| 상품명 | STRING | 250 |
| 계약일자 | STRING | 10 |
| 보험시작일자 | STRING | 10 |
| 보험종료일자 | STRING | 10 |
| 납입보험료 | BIGDECIMAL | 20 |
| 환산보험료 | BIGDECIMAL | 20 |
| 수금방법 | STRING | 20 |
| 이체일자 | STRING | 10 |
| 납입방법 | STRING | 20 |
| 납입기간_년납 | BIGDECIMAL | 20 |
| 납입기간_세납 | BIGDECIMAL | 20 |
| 계약상태 | STRING | 10 |
| 계약존재여부 | STRING | 1 |
| 계약반영여부 | STRING | 1 |
| 수금사용인코드 | STRING | 30 |

### `ds_uploadLog` (5 cols)

| Column | Type | Size |
|---|---|---|
| 기준일자 | STRING | 8 |
| 보험사코드 | STRING | 15 |
| 보험사명 | STRING | 50 |
| 대상건수 | INT | 11 |
| 처리건수 | INT | 11 |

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

### Labels (66)
- `stc_40`: 10
- `st_STitle`: 신계약업로드(사업단)
- `stc_00`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_04`: 5
- `sta_date`: 작업일자
- `stc_01`: 20
- `stc_02`: 15
- `stc_03`: 10
- `stc_05`: 15
- `stc_01`: 5
- `stc_05`: 15
- `Static02`: ※ 행추가 버튼 클릭시 계약 건별 직접 입력 후 저장 가능합니다.(계약간편입력 기능)
- `stc_02`: 15
- `Static01`: 양식그리드
- `Static00`: 액셀다운그리드
- `stc_40`: 10
- `st_STitle`: 업로드 결과 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_04`: 5
- `sta_date`: 작업일자
- `stc_01`: 20
- `stc_02`: 15
- `stc_03`: 10
- `sta_recruitFP`: 계약사원
- `stc_06`: 15
- `stc_07`: 15
- `stc_11`: 20
- `stc_12`: 5
- `stc_13`: 15
- `sta_date00`: 보험사
- _... and 26 more_

### Input Controls (8)
- **Edit** (3): edt_recruitFP_cd, edt_recruitFP_nm, edt_insureNum
- **Combo** (2): cbo_insure, cbo_insure
- **Radio** (2): Radio02, Radio00
- **CheckBox** (1): delChk

### Combo/Radio Options
- **Radio02** (Radio): 전체 | L=생보 | N=손보
- **Radio00** (Radio): 전체 | L=생보 | N=손보

### UI ↔ Dataset Bindings (3)
- `Tab00.tabpage2.div_search.edt_recruitFP_cd.value` ↔ `ds_input.모집인사원코드`
- `Tab00.tabpage2.div_search.edt_recruitFP_nm.value` ↔ `ds_input.모집인사원코드`
- `Tab00.tabpage2.div_search.edt_insureNum.value` ↔ `ds_input.INSURE_NUM`

### Grid Columns

**`grd_insure` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 보험사명 | NM_CODE |  |

**`exGrid_longNewCon` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 모집사원코드 |  |
| 2 |  |  |  |
| 3 | 수금사원 | 수금사원명 |  |
| 3 | 사원명 | 수금사원명 |  |
| 4 | 사원코드 | 수금사원코드 |  |
| 5 |  |  |  |
| 6 | 계약자 | 계약자 |  |
| 6 | 계약자명 | 계약자 |  |
| 7 | 생년월일 | 계약자_생년월일 |  |
| 8 | 휴대폰 | 계약자_휴대폰 | ###-####-#### |
| 9 | 피보험자 | 피보험자 |  |
| 9 | 피보험자명 | 피보험자 |  |
| 10 | 생년월일 | 피보험자_생년월일 |  |
| 11 | 휴대폰 | 피보험자_휴대폰 | ###-####-#### |
| 12 | 보험사 | 보험사코드 |  |
| 13 | 상품명 | 상품명 |  |
| 14 |  |  |  |
| 15 | 증권번호 | 증권번호 |  |
| 16 | 계약일자 | 계약일자 |  |
| 17 | 보험기간 | 보험시작일자 |  |
| 17 | 시작일자 | 보험시작일자 |  |
| 18 | 종료일자 | 보험종료일자 |  |
| 19 | 납입보험료 | 납입보험료 |  |
| 20 | 환산보험료 | 환산보험료 |  |
| 21 | 납입방법 | 납입방법 |  |
| 22 | 수금방법 | 수금방법 |  |
| 23 | 수납일 | 이체일자 | ## |
| 24 | 납입기간 | 납입기간_년납 | ## |
| 24 | 년납 | 납입기간_년납 | ## |
| 25 | 세납 | 납입기간_세납 | ## |
| 26 | 계약상태 | 계약상태 |  |
|  | 계약사원 | 모집사원명 |  |
|  | 사원명 | 모집사원명 |  |

**`grd_Proc` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 업로드 처리 결과 | 결과 |  |

**`exGrid_longFormat` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 모집사원코드 |  |
| 2 |  |  |  |
| 3 | 수금사원 | 수금사원명 |  |
| 3 | 사원명 | 수금사원명 |  |
| 4 | 사원코드 | 수금사원코드 |  |
| 5 |  |  |  |
| 6 | 계약자 | 계약자 |  |
| 6 | 계약자명 | 계약자 |  |
| 7 | 생년월일 | 계약자_생년월일 |  |
| 8 | 휴대폰 | 계약자_휴대폰 | ###-####-#### |
| 9 | 피보험자 | 피보험자 |  |
| 9 | 피보험자명 | 피보험자 |  |
| 10 | 생년월일 | 피보험자_생년월일 |  |
| 11 | 휴대폰 | 피보험자_휴대폰 | ###-####-#### |
| 12 | 보험사 | 보험사코드 |  |
| 13 | 상품명 | 상품명 |  |
| 14 |  |  |  |
| 15 | 증권번호 | 증권번호 |  |
| 16 | 계약일자 | 계약일자 |  |
| 17 | 보험기간 | 보험시작일자 |  |
| 17 | 시작일자 | 보험시작일자 |  |
| 18 | 종료일자 | 보험종료일자 |  |
| 19 | 납입보험료 | 납입보험료 |  |
| 20 | 환산보험료 | 환산보험료 |  |
| 21 | 납입방법 | 납입방법 |  |
| 22 | 수금방법 | 수금방법 |  |
| 23 | 수납일 | 이체일자 | ## |
| 24 | 납입기간 | 납입기간_년납 | ## |
| 24 | 년납 | 납입기간_년납 | ## |
| 25 | 세납 | 납입기간_세납 | ## |
| 26 | 계약상태 | 계약상태 |  |
|  | 계약사원 | 모집사원명 |  |
|  | 사원명 | 모집사원명 |  |

**`exGrid_basicNewCon` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 모집사원코드 |  |
| 2 |  |  |  |
| 3 | 수금사원 | 수금사원명 |  |
| 3 | 사원명 | 수금사원명 |  |
| 4 | 사원코드 | 수금사원코드 |  |
| 5 |  |  |  |
| 6 | 계약자 | 계약자 |  |
| 6 | 계약자명 | 계약자 |  |
| 7 | 생년월일 | 계약자_생년월일 |  |
| 8 | 휴대폰 | 계약자_휴대폰 | ###-####-#### |
| 9 | 피보험자 | 피보험자 |  |
| 9 | 피보험자명 | 피보험자 |  |
| 10 | 생년월일 | 피보험자_생년월일 |  |
| 11 | 휴대폰 | 피보험자_휴대폰 | ###-####-#### |
| 12 | 보험사 | 보험사코드 |  |
| 13 | 상품명 | 상품명 |  |
| 14 |  |  |  |
| 15 | 증권번호 | 증권번호 |  |
| 16 | 계약일자 | 계약일자 |  |
| 17 | 보험기간 | 보험시작일자 |  |
| 17 | 시작일자 | 보험시작일자 |  |
| 18 | 종료일자 | 보험종료일자 |  |
| 19 | 납입보험료 | 납입보험료 |  |
| 20 | 환산보험료 | 환산보험료 |  |
| 21 | 납입방법 | 납입방법 |  |
| 22 | 수금방법 | 수금방법 |  |
| 23 | 수납일 | 이체일자 | ## |
| 24 | 납입기간 | 납입기간_년납 | ## |
| 24 | 년납 | 납입기간_년납 | ## |
| 25 | 세납 | 납입기간_세납 | ## |
| 26 | 계약상태 | 계약상태 |  |
|  | 계약사원 | 모집사원명 |  |
|  | 사원명 | 모집사원명 |  |

**`grd_conNewLongList` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 계약
 존재
 여부 | 계약존재여부 |  |
| 2 | 계약
 반영
 여부 | 계약반영여부 |  |
| 3 | 계약사원 | 모집사원명 |  |
| 3 | 사원명 | 모집사원명 |  |
| 4 | 사원코드 | 모집사원코드 |  |
| 5 | 수금사원 | 수금사원명 |  |
| 5 | 사원명 | 수금사원명 |  |
| 6 | 사원코드 | 수금사원코드 |  |
| 7 | 계약자 | 계약자 |  |
| 7 | 계약자명 | 계약자 |  |
| 8 | 생년월일 | 계약자_생년월일 |  |
| 9 | 휴대폰 | 계약자_휴대폰 |  |
| 10 | 피보험자 | 피보험자 |  |
| 10 | 피보험자명 | 피보험자 |  |
| 11 | 생년월일 | 피보험자_생년월일 |  |
| 12 | 휴대폰 | 피보험자_휴대폰 |  |
| 13 | 보험사 | 보험사코드 |  |
| 14 | 상품명 | 상품명 |  |
| 15 | 증권번호 | 증권번호 |  |
| 16 | 계약일자 | 계약일자 |  |
| 17 | 보험기간 | 보험시작일자 |  |
| 17 | 시작일자 | 보험시작일자 |  |
| 18 | 종료일자 | 보험종료일자 |  |
| 19 | 납입보험료 | 납입보험료 |  |
| 20 | 환산보험료 | 환산보험료 |  |
| 21 | 납입방법 | 납입방법 |  |
| 22 | 수금방법 | 수금방법 |  |
| 23 | 수납일 | 이체일자 |  |
| 24 | 납입기간 | 납입기간_년납 |  |
| 24 | 년납 | 납입기간_년납 |  |
| 25 | 세납 | 납입기간_세납 |  |
| 26 | 계약상태 | 계약상태 |  |
|  |  | 체크 |  |

**`grd_conLongList` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 보험사명 |  |
| 2 | 대상건수 | 대상건수 |  |
| 3 | 처리건수 | 처리건수 |  |
|  | 작업일자 | 기준일자 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 모집사원코드 |  |
| 2 | 수금사원 | 수금사원명 |  |
| 2 | 사원명 | 수금사원명 |  |
| 3 | 사원코드 | 수금사원코드 |  |
| 4 | 계약자 | 계약자 |  |
| 4 | 계약자명 | 계약자 |  |
| 5 | 생년월일 | 계약자_생년월일 |  |
| 6 | 휴대폰 | 계약자_휴대폰 |  |
| 7 | 피보험자 | 피보험자 |  |
| 7 | 피보험자명 | 피보험자 |  |
| 8 | 생년월일 | 피보험자_생년월일 |  |
| 9 | 휴대폰 | 피보험자_휴대폰 |  |
| 10 | 보험사 | 보험사코드 |  |
| 11 | 상품명 | 상품명 |  |
| 12 |  |  |  |
| 13 | 증권번호 | 증권번호 |  |
| 14 | 계약일자 | 계약일자 |  |
| 15 | 보험기간 | 보험시작일자 |  |
| 15 | 시작일자 | 보험시작일자 |  |
| 16 | 종료일자 | 보험종료일자 |  |
| 17 | 납입보험료 | 납입보험료 |  |
| 18 | 환산보험료 | 환산보험료 |  |
| 19 | 납입방법 | 납입방법 |  |
| 20 | 수금방법 | 수금방법 |  |
| 21 | 수납일 | 이체일자 |  |
| 22 | 납입기간 | 납입기간_년납 |  |
| 22 | 년납 | 납입기간_년납 |  |
| 23 | 세납 | 납입기간_세납 |  |
| 24 | 계약상태 | 계약상태 |  |
|  | 계약사원 | 모집사원명 |  |
|  | 사원명 | 모집사원명 |  |

### Buttons (18)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_ExcelUP`: **엑셀파일 업로드** → `btn_ExcelUP_onclick`
- `btn_ExcelFormDown`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_del`: **행삭제** → `Tab00_tabpage1_btn_del_onclick`
- `btn_add`: **행추가** → `Tab00_tabpage1_btn_add_onclick`
- `btn_minus00`: **-** → `fn_monthDecrease`
- `btn_plus00`: **+** → `fn_monthIncrease`
- `btn_minus00`: **-** → `fn_monthDecrease`
- `btn_plus00`: **+** → `fn_monthIncrease`
- `btn_initRecruitFP`: **..** → `Tab00_tabpage3_div_search_btn_initRecruitFP_onclick`
- `Button00`: **체크 계약반영** → `Tab00_tabpage2_Button00_onclick`
- `btn_minus`: **-** → `fn_monthDecrease`
- `btn_plus`: **+** → `fn_monthIncrease`

### Popups (1)
- `pdp_commonBtn`: url=``
