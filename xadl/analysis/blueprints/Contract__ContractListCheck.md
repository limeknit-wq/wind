# Contract\ContractListCheck.xfdl

## API Calls (2)

**1. line 195** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_output"

**2. line 625** — callback: `fn_afterSave`
- args: `"CON_GUBUN="+fv_conGbn`
- inDatasets: ds_input="+sTargetDstxt+":U

## DTOs (Datasets)

### `ds_basicList` (48 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 256 |
| 접수정산 | STRING | 256 |
| 계약상태_원수사 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 계약상태_지사 | STRING | 256 |
| 지사_계약상태 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 구증권번호 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 주피보험자명 | STRING | 256 |
| 보험료 | STRING | 256 |
| 월납P | STRING | 256 |
| 보험가입금액 | STRING | 256 |
| 총환산P | STRING | 256 |
| 계약일자 | STRING | 256 |
| 최종납입월도 | STRING | 256 |
| 최종납입일 | STRING | 256 |
| 당월입금일 | STRING | 256 |
| 당월최종월도 | STRING | 256 |
| 전월입금일 | STRING | 256 |
| 전월최종월도 | STRING | 256 |
| 전전월입금일 | STRING | 256 |
| 전전월최종월도 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 도래회차 | STRING | 256 |
| 보험종목 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 보험기간 | STRING | 256 |
| 상품명 | STRING | 256 |
| 가상계좌 | STRING | 256 |
| 소멸일자 | STRING | 256 |
| 모집FP코드 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 관리사원코드 | STRING | 256 |
| 관리사원명 | STRING | 256 |
| 수금FP코드 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 수금사원명 | STRING | 256 |
| 계약자수정여부 | STRING | 1 |
| 비교확인서여부 | STRING | 1 |

### `ds_carList` (29 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 관리FP코드 | STRING | 256 |
| 관리사원코드 | STRING | 256 |
| 관리사원명 | STRING | 256 |
| 모집FP코드 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 보험료 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 주피보험자명 | STRING | 256 |
| 상품명 | STRING | 256 |
| uid | STRING | 256 |
| 보험개시일자 | STRING | 256 |
| 보험종기일자 | STRING | 256 |
| 물건구분 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 결제방법 | STRING | 256 |
| 비교확인서여부 | STRING | 1 |

### `ds_input` (23 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| SHOP_CD | STRING | 256 |
| RECSAWON_CD | STRING | 256 |
| COLSAWON_CD | STRING | 256 |
| MNGSAWON_CD | STRING | 256 |
| INSURE_CD | STRING | 256 |
| CON_NAME | STRING | 256 |
| INSURED_NAME | STRING | 256 |
| CON_SDATE | STRING | 256 |
| CON_EDATE | STRING | 256 |
| INSURE_NUM | STRING | 256 |
| OVERDUE_S | STRING | 256 |
| OVERDUE_E | STRING | 256 |
| ACC_STATE | STRING | 256 |
| PAY_KIND | STRING | 256 |
| MNG_GUBUN | STRING | 256 |
| INSURE_OLDNUM | STRING | 256 |
| CON_JUMIN | STRING | 256 |
| LPAY_SDATE | STRING | 256 |
| LPAY_EDATE | STRING | 256 |
| CON_STATE | STRING | 256 |
| CON_GUBUN | STRING | 256 |
| CAR_NUM | STRING | 256 |
| JUBSU_YB | STRING | 256 |

### `ds_longList` (49 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 256 |
| 접수정산 | STRING | 256 |
| 계약상태_원수사 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 계약상태_지사 | STRING | 256 |
| 지사_계약상태 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 구증권번호 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 주피보험자명 | STRING | 256 |
| 보험료 | STRING | 256 |
| 월납P | STRING | 256 |
| 월납환산P | STRING | 256 |
| 보험가입금액 | STRING | 256 |
| 총환산P | STRING | 256 |
| 계약일자 | STRING | 256 |
| 최종납입월도 | STRING | 256 |
| 최종납입일 | STRING | 256 |
| 당월입금일 | STRING | 256 |
| 당월최종월도 | STRING | 256 |
| 전월입금일 | STRING | 256 |
| 전월최종월도 | STRING | 256 |
| 전전월입금일 | STRING | 256 |
| 전전월최종월도 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 도래회차 | STRING | 256 |
| 보험종목 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 보험기간 | STRING | 256 |
| 상품명 | STRING | 256 |
| 가상계좌 | STRING | 256 |
| 소멸일자 | STRING | 256 |
| 모집FP코드 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 관리사원코드 | STRING | 256 |
| 관리사원명 | STRING | 256 |
| 수금FP코드 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 수금사원명 | STRING | 256 |
| 계약자수정여부 | STRING | 1 |
| 비교확인서여부 | STRING | 1 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (33)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_recruitFP`: 설계사
- `stc_01`: 15
- `stc_02`: 15
- `sta_insure`: 보험사
- `stc_10`: 15
- `stc_11`: 15
- `sta_insureNum`: 증권번호
- `stc_12`: 15
- `sta_conDate`: 계약일자
- `stc_16`: 15
- `stc_04`: 15
- `stc_03`: 15
- `sta_insureNum00`: 확인서접수
- `stc_05`: 15
- `stc_00`: 10
- `st_STitle`: 계약건수
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `stc_00`: 10
- `stc_00`: 10
- `st_STitle`: 계약건수
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `stc_00`: 10
- `st_STitle`: 계약건수
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10

### Input Controls (5)
- **Edit** (3): edt_conFP_cd, edt_insureNum, edt_conFP_nm
- **Combo** (2): cbo_insure, cbo_jubsu_yb

### Combo/Radio Options
- **cbo_insure** (Combo): - 전체 - | T=사용 | F=미사용
- **cbo_jubsu_yb** (Combo): - 전체 - | T=사용 | F=미사용

### UI ↔ Dataset Bindings (4)
- `div_search.edt_conFP_cd.value` ↔ `ds_input.MNGSAWON_CD`
- `div_search.cbo_insure.value` ↔ `ds_input.INSURE_CD`
- `div_search.edt_insureNum.value` ↔ `ds_input.INSURE_NUM`
- `div_search.cbo_jubsu_yb.value` ↔ `ds_input.JUBSU_YB`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 접수
 정산 | 접수정산 |  |
| 1 | 본부명 | 접수정산 |  |
| 1 | 접수
 정산 | 접수정산 |  |
| 2 | 본부명 | 본부명 |  |
| 2 | 지사명 | 본부명 |  |
| 2 | 본부명 | 본부명 |  |
| 3 | 지사명 | 지사명 |  |
| 3 | 지점명 | 지사명 |  |
| 3 | 지사명 | 지사명 |  |
| 4 | 지점명 | 지점명 |  |
| 4 | 보험사 | 지점명 |  |
| 4 | 지점명 | 지점명 |  |
| 5 | 설계사 | 증권번호 |  |
| 5 | 증권번호 | 증권번호 |  |
| 5 | 증권번호 | 증권번호 |  |
| 6 | 계약일자 | 보험사명 |  |
| 6 | 모집인
 사원명 | 보험사명 |  |
| 6 | 보험사 | 보험사명 |  |
| 7 | 계약자 | 계약자명 |  |
| 7 | 영수일자 | 계약자명 |  |
| 7 | 계약자 | 계약자명 |  |
| 8 | 피보험자 | 보험료 |  |
| 8 | 계약자 | 보험료 |  |
| 8 | 보험료 | 보험료 |  |
| 9 | 보험사 | 계약일자 | expr:Base.isEmpty(계약일자) ? '' : '####-##-##' |
| 9 | 피보험자 | 계약일자 | expr:Base.isEmpty(계약일자) ? '' : '####-##-##' |
| 9 | 영수일자 | 계약일자 | expr:Base.isEmpty(계약일자) ? '' : '####-##-##' |
| 10 | 증권번호 | 상품명 |  |
| 10 | 차량번호 | 상품명 |  |
| 10 | 상품명 | 상품명 |  |
| 11 | 상품명 | 비교확인서여부 |  |
| 11 | 상품명 | 비교확인서여부 |  |
| 11 | 확인서접수 | 비교확인서여부 |  |
| 12 | 보험료 | 보험종기일자 | expr:expr:Base.isEmpty(보험종기일자) ? '' : '####-##-##' |
| 12 | 보험종기 | 보험종기일자 | expr:expr:Base.isEmpty(보험종기일자) ? '' : '####-##-##' |
| 13 | 확인서
 접수 | 보험료 |  |
| 13 | 보험료 | 보험료 |  |
| 14 | 확인서접수 | 비교확인서여부 |  |
|  | NO |  |  |
|  | NO |  |  |
|  | NO |  |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
