# Car\CarEstimateReqList.xfdl

## API Calls (0)

## DTOs (Datasets)

### `ds_insuType` (5 cols)

| Column | Type | Size |
|---|---|---|
| 대표코드 | STRING | 256 |
| 대표명칭 | STRING | 256 |
| 상세코드 | STRING | 256 |
| 상세명칭 | STRING | 256 |
| 구분1 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (13)
- `stc_35`: 10
- `stc_01`: 10
- `sta_collectFP01`: 신청일자
- `stc_02`: 10
- `sta_collectFP00`: 보험종목
- `sta_collectFP02`: 직접입력
- `sta_collectFP03`: 담당FC
- `stc_03`: 10
- `stc_04`: 10
- `stc_07`: 25
- `stc_05`: 25
- `stc_00`: 10
- `sta_collectFP04`: 영업조직

### Input Controls (5)
- **Edit** (3): edt_empCode, edt_empName, edt_filter
- **Combo** (2): cmb_bohumKind, cmb_filter

### Combo/Radio Options
- **cmb_filter** (Combo):  | 피보험자번호=피보험자번호 | 피보험자명=피보험자명 | 차량번호=차량번호

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 신청 
사원코드 | 신청사원코드 |  |
| 2 | 신청 
사원명 | 신청사원명 |  |
| 3 | 처리 
사원코드 | 처리사원코드 |  |
| 4 | 처리 
사원명 | 처리사원명 |  |
| 5 | 상태 | 상태 |  |
| 7 | 피보험자 | 피보험자명 |  |
| 8 | 피보험자번호 | 피보험자번호_B |  |
| 9 | 차량번호 | 차량번호 |  |
| 10 | 보험종목 | 보험종목명 |  |
| 11 | 사업단 | 본부명 |  |
| 12 | 본부 | 지사명 |  |
| 13 | 지점 | 지점명 |  |
| 14 | 팀 | 팀명 |  |
|  | 신청일자 | 신청일자 |  |

### Buttons (7)
- `btn_clearEmp`: **...** → `fn_clearEmp_onclick`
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
