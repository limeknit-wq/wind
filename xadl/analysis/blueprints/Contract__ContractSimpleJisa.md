# Contract\ContractSimpleJisa.xfdl

## API Calls (2)

**1. line 118** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_longNewCon=ds_output

**2. line 158** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_longNewCon:U

## DTOs (Datasets)

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 계약시작일자 | STRING | 256 |
| 계약종료일자 | STRING | 256 |

### `ds_longNewCon` (37 cols)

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
| 상품코드 | STRING | 30 |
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
| 사업단 | STRING | 256 |
| 작업일자 | STRING | 256 |
| 계약존재여부 | STRING | 256 |
| 계약반영여부 | STRING | 256 |
| 신상정보동일 | STRING | 1 |
| 비고 | STRING | 200 |
| 보종코드 | STRING | 256 |
| 보종상세 | STRING | 256 |
| 상품종류 | STRING | 256 |

## UI Components

### Labels (16)
- `st_STitle`: 계약간편등록
- `stc_00`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_05`: 15
- `stc_02`: 15
- `stc_40`: 10
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_04`: 5
- `sta_date`: 계약일자
- `stc_01`: 20
- `stc_02`: 15
- `stc_03`: 10
- `Static00`: ※ 본 메뉴는 빠른 계약입력을 위한 메뉴로 계약 입력 후 저장만 가능합니다. 입력된 계약의 수정, 삭제처리는 [계약등록(사업단)] 메뉴에서 처리 바랍니다.

### Grid Columns

**`exGrid_longNewCon` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 모집사원코드 |  |
| 3 | 수금사원 | 수금사원명 |  |
| 3 | 사원명 | 수금사원명 |  |
| 4 | 사원코드 | 수금사원코드 |  |
| 6 | 계약자 | 계약자 |  |
| 6 | 계약자명 | 계약자 |  |
| 7 | 생년월일 | 계약자_생년월일 |  |
| 8 | 휴대폰 | 계약자_휴대폰 | ###-####-#### |
| 9 | 신상
 정보
 동일 | 신상정보동일 |  |
| 10 | 피보험자 | 피보험자 |  |
| 10 | 피보험자명 | 피보험자 |  |
| 11 | 생년월일 | 피보험자_생년월일 |  |
| 12 | 휴대폰 | 피보험자_휴대폰 | ###-####-#### |
| 13 | 보험사 | 보험사코드 |  |
| 14 | 상품명 | 상품명 |  |
| 15 |  |  |  |
| 16 | 증권번호 | 증권번호 |  |
| 17 | 계약일자 | 계약일자 |  |
| 18 | 보험기간 | 보험시작일자 |  |
| 18 | 시작일자 | 보험시작일자 |  |
| 19 | 종료일자 | 보험종료일자 |  |
| 20 | 납입보험료 | 납입보험료 |  |
| 21 | 환산보험료 | 환산보험료 |  |
| 22 | 납입방법 | 납입방법 |  |
| 23 | 수금방법 | 수금방법 |  |
| 24 | 수납일 | 이체일자 | ## |
| 25 | 납입기간 | 납입기간_년납 | ## |
| 25 | 년납 | 납입기간_년납 | ## |
| 26 | 세납 | 납입기간_세납 | ### |
| 27 | 계약상태 | 계약상태 |  |
| 28 | 비고 | 비고 |  |
|  | 모집사원 | 모집사원명 |  |
|  | 사원명 | 모집사원명 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_del`: **행삭제** → `Tab00_tabpage1_btn_del_onclick`
- `btn_add`: **행추가** → `Tab00_tabpage1_btn_add_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
