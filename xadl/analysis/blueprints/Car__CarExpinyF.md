# Car\CarExpinyF.xfdl

## API Calls (0)

## DTOs (Datasets)

### `ds_list` (24 cols)

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 만기일자 | STRING | 256 |
| 피보험자명 | STRING | 256 |
| 피보험자번호 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 차명코드 | STRING | 256 |
| 연식 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 최종보험료 | STRING | 256 |
| 운전자한정 | STRING | 256 |
| 담보사항 | STRING | 256 |
| 콜센터번호 | STRING | 256 |
| 계약자 | STRING | 256 |
| 만기차월 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 휴대폰 | STRING | 256 |
| 모집사원 | STRING | 256 |
| 수금사원 | STRING | 256 |
| 사업단 | STRING | 256 |
| 본부 | STRING | 256 |
| 지점 | STRING | 256 |
| 팀 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (11)
- `sta_collectFP`: 수금사원
- `stc_35`: 10
- `sta_collectFP00`: 영업조직
- `stc_00`: 10
- `stc_01`: 10
- `sta_collectFP01`: 만기차월
- `stc_02`: 10
- `stc_05`: 10
- `sta_collectFP03`: 직접입력
- `stc_04`: 10
- `stc_06`: 10

### Input Controls (5)
- **Edit** (3): edt_empCode, edt_empName, edt_filter
- **Combo** (1): cmb_filter
- **Radio** (1): rdo_searchMonth

### Combo/Radio Options
- **cmb_filter** (Combo):  | 증권번호=증권번호 | 피보험자번호=피보험자번호 | 피보험자명=피보험자명 | 차량번호=차량번호
- **rdo_searchMonth** (Radio): 0=당월 | 1=1개월전 | 2=2개월전 | 3=3개월전

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 계약일자 | 계약일자 |  |
| 2 | 만기일자 | 보험종료일자 |  |
| 3 | 피보험자명 | 피보험자명 |  |
| 4 | 피보험자번호 | 피보험자번호 |  |
| 5 | 차량번호 | 차량번호 |  |
| 6 | 차명코드 | 차명코드 |  |
| 7 | 연식 | 연식 |  |
| 8 | 보험사명 | 보험사명 |  |
| 9 | 납입방법 | 납입방법 |  |
| 10 | 보험료 | 최종보험료 |  |
| 11 | 연령한정 | 연령한정 |  |
| 12 | 운전자한정 | 운전자한정 |  |
| 13 | 담보사항 | 담보사항 |  |
| 14 | 계약자 | 계약자명 |  |
| 15 | 증권번호 | 증권번호 |  |
| 16 | 휴대폰 | 휴대폰 |  |
| 17 | 모집사원 | 모집사원명 |  |
| 18 | 수금사원 | 수금사원명 |  |
| 19 | 사업단 | 사업단명 |  |
| 20 | 본부 | 본부명 |  |
| 21 | 지점 | 지점명 |  |
| 22 | 센터(팀) | 센터명 |  |
| 23 | 팀 | 팀명 |  |
|  | 구분 | 구분 |  |

### Buttons (8)
- `btn_clearEmp`: **..** → `div_search_btn_clearEmp_onclick`
- `btn_CSV`: **CSV** → `fn_csv`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[range]** `0 < nErrorCode` → 조회실패 :
