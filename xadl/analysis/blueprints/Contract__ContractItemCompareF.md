# Contract\ContractItemCompareF.xfdl

## API Calls (1)

**1. line 217** — callback: `callbackName`
- args: `args`

## DTOs (Datasets)

### `ds_dti` (9 cols)

| Column | Type | Size |
|---|---|---|
| 상세일련번호 | STRING | 256 |
| 신청년월 | STRING | 256 |
| 신청년월일련번호 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 보험상품 | STRING | 256 |
| 비고 | STRING | 256 |
| 등록사원코드 | STRING | 256 |
| 등록일자 | STRING | 256 |

### `ds_list` (22 cols)

| Column | Type | Size |
|---|---|---|
| 신청년월 | STRING | 6 |
| 신청년월일련번호 | INT | 11 |
| 문서번호 | STRING | 13 |
| 신청일자 | STRING | 8 |
| 계약자 | STRING | 50 |
| 계약자생년월일 | STRING | 8 |
| 사업자번호 | STRING | 15 |
| 보험사코드 | STRING | 10 |
| 보험사명 | STRING | 40 |
| 보험상품 | STRING | 100 |
| 설계사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 출력여부 | STRING | 8 |
| 증권번호 | STRING | 50 |
| 계약일자 | STRING | 8 |
| 등록사원코드 | STRING | 10 |
| 등록사원명 | STRING | 40 |

## UI Components

### Labels (17)
- `sta_upGridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_collectFP00`: 영업조직
- `stc_35`: 10
- `stc_00`: 10
- `sta_collectFP01`: 신청기간
- `stc_01`: 10
- `sta_collectFP03`: 사원
- `stc_04`: 10
- `sta_collectFP02`: 보험사
- `stc_02`: 25
- `stc_03`: 10
- `sta_collectFP04`: 계약자명
- `stc_05`: 25
- `sta_collectFP05`: 보험상품명
- `stc_06`: 10
- `stc_08`: 10
- `stc_07`: 10

### Input Controls (5)
- **Edit** (4): edt_empCode, edt_empName, edt_ctrName, edt_itemName
- **Combo** (1): cmb_insu

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 신청일자 | 신청일자 |  |
| 2 | 계약자 | 계약자 |  |
| 3 | 계약자생년월일 | 계약자생년월일 |  |
| 4 | 사업자번호 | 사업자번호 |  |
| 5 | 보험사명 | 보험사명 |  |
| 6 | 보험상품 | 보험상품 |  |
| 7 | 설계사원코드 | 설계사원코드 |  |
| 8 | 사원명 | 사원명 |  |
| 9 | 사업단명 | 사업단명 |  |
| 10 | 본부 | 본부명 |  |
| 11 | 지점 | 지점명 |  |
| 12 | 센터(팀) | 센터명 |  |
| 13 | 팀 | 팀명 |  |
| 14 | 출력여부 | 출력여부 |  |
| 15 | 증권번호 | 증권번호 |  |
| 16 | 계약일자 | 계약일자 |  |
| 17 | 등록사원코드 | 등록사원코드 |  |
| 18 | 등록사원명 | 등록사원명 |  |
|  | 신청번호 | 문서번호 |  |

### Buttons (11)
- `btn_update`: **수정** → `fn_btn_open_popup_onclick`
- `btn_itemL`: ** 상품비교공시 생보** → `fn_btn_itemInfo_onclick`
- `btn_itemS`: ** 상품비교공시 손보** → `fn_btn_itemInfo_onclick`
- `btn_addNew`: **신규 확인서 추가** → `div_main_btn_addOpt_onclick`
- `btn_clearEmp`: **..** → `div_top_btn_clearEmp_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
