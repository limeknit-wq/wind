# Company\IAAGoodHisPgm.xfdl

## API Calls (1)

**1. line 196** — callback: `callbackName`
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

### `ds_list` (18 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | BIGDECIMAL | 20 |
| 설계신청번호 | STRING | 17 |
| 신청일자 | STRING | 8 |
| 고객명 | STRING | 80 |
| 고객생년월일 | STRING | 8 |
| 사업자번호 | STRING | 30 |
| 청약상품_보험사 | STRING | 40 |
| 청약상품명 | STRING | 300 |
| 비교상품군분류 | STRING | 412 |
| 증권번호 | STRING | 50 |
| 계약일자 | STRING | 8 |
| 설계사원코드 | STRING | 10 |
| 설계사원명 | STRING | 40 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 생성여부 | STRING | 1 |

## UI Components

### Labels (26)
- `sta_collectFP00`: 영업조직
- `stc_35`: 10
- `stc_00`: 10
- `sta_collectFP01`: 신청기간
- `stc_01`: 10
- `sta_collectFP03`: 사원
- `stc_04`: 10
- `sta_collectFP02`: 청약보험사
- `stc_02`: 25
- `stc_03`: 10
- `sta_collectFP04`: 고객명
- `stc_05`: 25
- `sta_collectFP05`: 증권번호
- `stc_06`: 10
- `stc_08`: 10
- `stc_09`: 10
- `stc_10`: 10
- `stc_11`: 10
- `sta_collectFP06`: 청약상품명
- `stc_07`: 25
- `stc_13`: 10
- `stc_12`: 10
- `stc_12`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `Static02`: 상품비교조회
- `stc_00`: 10

### Input Controls (6)
- **Edit** (5): edt_empCode, edt_empName, edt_ctrName, edt_insuNum, edt_itemName
- **Combo** (1): cmb_insu

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 고객명 | 고객명 |  |
| 2 | 고객 
생년월일 | 고객생년월일 |  |
| 3 | 사업자번호 | 사업자번호 |  |
| 4 | 청약보험사 | 청약상품_보험사 |  |
| 5 | 청약상품명 | 청약상품명 |  |
| 6 | 비교상품군분류 | 비교상품군분류 |  |
| 7 | 증권번호 | 증권번호 |  |
| 8 | 계약일자 | 계약일자 |  |
| 9 | 설계 
사원코드 | 설계사원코드 |  |
| 10 | 설계사원명 | 설계사원명 |  |
| 11 | 본부명 | 본부명 |  |
| 12 | 지사명 | 지사명 |  |
| 13 | 지점명 | 지점명 |  |
| 14 | 팀명 | 팀명 |  |
| 15 | 생성여부 |  |  |
|  | 신청일자 | 신청일자 |  |

### Buttons (8)
- `btn_clearEmp`: **..** → `div_top_btn_clearEmp_onclick`
- `Button00`: **상품 비교확인서 작성** → `div_top_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
