# Car\CarSUAndBSF.xfdl

## API Calls (0)

## DTOs (Datasets)

### `ds_bohum` (6 cols)

| Column | Type | Size |
|---|---|---|
| 대표코드 | STRING | 256 |
| 대표명칭 | STRING | 256 |
| 상세코드 | STRING | 256 |
| 상세명칭 | STRING | 256 |
| 구분1 | STRING | 256 |
| 구분2 | STRING | 256 |

### `ds_list` (24 cols)

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 100 |
| 보험사명 | STRING | 100 |
| 보험종목명 | STRING | 100 |
| 계약자명 | STRING | 100 |
| 증권번호 | STRING | 100 |
| 계약일자 | STRING | 100 |
| 수금사원코드 | STRING | 100 |
| 수금사원명 | STRING | 100 |
| 보험시작일자 | STRING | 256 |
| 보험종료일자 | STRING | 256 |
| 물건구분 | STRING | 256 |
| 영수일자 | STRING | 100 |
| 회차 | STRING | 100 |
| 보험료 | STRING | 100 |
| 수납구분 | STRING | 100 |
| 배서구분 | STRING | 100 |
| 본부코드 | STRING | 100 |
| 본부명 | STRING | 100 |
| 지사코드 | STRING | 100 |
| 지사명 | STRING | 100 |
| 지점코드 | STRING | 100 |
| 지점명 | STRING | 100 |
| 팀코드 | STRING | 100 |
| 팀명 | STRING | 100 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (20)
- `stc_01`: 10
- `stc_00`: 10
- `sta_collectFP`: 설계사(FC)
- `stc_02`: 10
- `stc_35`: 10
- `sta_collectFP00`: 영업조직
- `sta_collectFP01`: 영수일자
- `sta_collectFP02`: 수납/배서구분
- `stc_03`: 10
- `sta_collectFP03`: 보험사
- `stc_04`: 10
- `stc_06`: 10
- `stc_05`: 15
- `stc_08`: 5
- `stc_09`: 5
- `stc_07`: 15
- `stc_10`: 20
- `stc_11`: 20
- `stc_12`: 20
- `stc_06`: 10

### Input Controls (5)
- **Edit** (2): edt_empCode, edt_empName
- **Combo** (3): cmb_company, cmb_sbGbn, cmb_empGbn

### Combo/Radio Options
- **cmb_sbGbn** (Combo): 전체 | 수납=수납 | 배서=배서
- **cmb_empGbn** (Combo): 전체=전체 | 수금사원=수금사원 | 설계사원=설계사원

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 차량번호 | 차량번호 |  |
| 2 | 피보험자명 | 피보험자명 |  |
| 3 | 보험사명 | 보험사명 |  |
| 4 | 보험종목 | 보험종목명 |  |
| 5 | 계약자 | 계약자명 |  |
| 6 | 증권번호 | 증권번호 |  |
| 7 | 계약일자 | 계약일자 |  |
| 8 | 보험시작일자 | 보험시작일자 |  |
| 9 | 보험종료일자 | 보험종료일자 |  |
| 10 | 물건구분 | 물건구분 |  |
| 11 | 영수일자 | 영수일자 |  |
| 12 | 회차 | 회차 |  |
| 13 | 보험료 | 보험료 |  |
| 14 | 수납구분 | 수납구분 |  |
| 15 | 배서구분 | 배서구분 |  |
| 16 | 사업단 | 사업단명 |  |
| 17 | 본부 | 본부명 |  |
| 18 | 지점 | 지점명 |  |
| 19 | 센터(팀) | 센터명 |  |
| 20 | 팀 | 팀명 |  |
| 21 | 수금사원코드 | 수금사원코드 |  |
| 22 | 수금사원명 | 수금사원명 |  |
| 23 | 설계사원코드 | 입력사원코드 |  |
| 24 | 설계사원명 | 입력사원명 |  |
|  | 수납/배서구분 | 구분 |  |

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

- **[range]** `nErrorCode < 0` → 조회실패:
