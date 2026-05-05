# Pay\PayJungSanF.xfdl

## API Calls (5)

**1. line 105** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 245** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_basicCode=ds_output

**3. line 276** — callback: `fn_afterSearchIncome`
- inDatasets: ds_input=ds_input
- outDatasets: ds_income=ds_output

**4. line 330** — callback: `fn_afterSearchDetail`
- inDatasets: ds_input=ds_input
- outDatasets: ds_detail=ds_output

**5. line 358** — callback: `fn_afterSearchIncomeDetail`
- inDatasets: ds_input=ds_input, ds_input_d2=ds_input
- outDatasets: ds_incomeDetail=ds_output, ds_incomeDetail2=ds_output_d2

## DTOs (Datasets)

### `ds_basicCode` (5 cols)

| Column | Type | Size |
|---|---|---|
| 컬럼명 | STRING | 256 |
| 컬럼아이디 | STRING | 256 |
| 테이블명 | STRING | 256 |
| 타입 | STRING | 256 |
| Column1 | STRING | 256 |

### `ds_detail` (9 cols)

| Column | Type | Size |
|---|---|---|
| 사원명 | STRING | 256 |
| 지급_공제항목 | STRING | 256 |
| 지급액 | STRING | 256 |
| 공제액 | STRING | 256 |
| 비고 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |

### `ds_income` (8 cols)

| Column | Type | Size |
|---|---|---|
| 보험사구분 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 구분 | STRING | 256 |
| 건수 | STRING | 256 |
| 월보험료 | STRING | 256 |
| 환산 | STRING | 256 |
| 수수료 | STRING | 256 |

### `ds_incomeDetail` (4 cols)

| Column | Type | Size |
|---|---|---|
| 수수료명 | STRING | 256 |
| 초회지급액 | STRING | 256 |
| 유지지급액 | STRING | 256 |
| 합계 | STRING | 256 |

### `ds_input` (9 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 255 |
| 본부코드 | STRING | 255 |
| 지사코드 | STRING | 255 |
| 지점코드 | STRING | 255 |
| 예외처리구분 | STRING | 255 |
| 항목명 | STRING | 256 |
| 보험사 | STRING | 256 |
| 분담금조회구분 | STRING | 256 |
| 초회유지구분 | STRING | 256 |

### `ds_list` (4 cols)

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 256 |
| 항목명 | STRING | 256 |
| 항목상세 | STRING | 256 |
| 금액 | STRING | 256 |

## UI Components

### Labels (18)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 업적년월
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_02`: 15
- `stc_40`: 10
- `Static08`: 수수료 명세표
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `Static11`: 보험사 급여 상세
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `Static08`: 항목별 상세
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `Static08`: 수수료 명세 상세
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (1)
- **CheckBox** (1): chk_except

### Grid Columns

**`Grid06` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 컬럼명 | 컬럼명 |  |
| 1 | 컬럼아이디 | 컬럼아이디 |  |
| 2 | 테이블명 | 테이블명 |  |
| 3 | 타입 | 타입 |  |
| 4 | Column1 | Column1 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 금액 | 금액 |  |
|  | 수수료 정산 금액 계산 | 항목상세 |  |
|  | 항목명  (클릭=>상세) | 항목상세 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사 | 지급_공제항목 |  |
| 1 | 지급_공제항목 | 지급_공제항목 |  |
| 2 | 분류 | 지급액 |  |
| 2 | 지급액 | 지급액 |  |
| 3 | 건수 | 공제액 |  |
| 3 | 공제액 | 공제액 |  |
| 4 | 월보험료 | 비고 |  |
| 4 | 비고 | 비고 |  |
| 5 | 환산 | 증권번호 |  |
| 5 | 증권번호 | 증권번호 |  |
| 6 | 수수료 | 보험사명 |  |
| 6 | 보험사명 | 보험사명 |  |
| 7 | 지사명 | 지사명 |  |
| 8 | 지점명 | 지점명 |  |
|  | 구분 | 사원명 |  |
|  | 사원명 | 사원명 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 초회지급액 | 초회지급액 |  |
| 2 | 유지지급액 | 유지지급액 |  |
| 3 | 합계 | (expr) |  |
|  | 수수료명 | 수수료명 |  |

### Buttons (11)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_downExcel`: ** 엑셀 다운받기** → `Div00_Div00_btn_downExcel_onclick`
- `btn_printStatement`: **개별 명세서** → `Div00_Div00_btn_printStatement_onclick`
- `btn_downExcel2`: ** 엑셀 다운받기** → `Div00_Div01_btn_downExcel2_onclick`
- `btn_downExcel`: ** 엑셀 다운받기** → `Div01_btn_downExcel_onclick`
- `btn_downExcel`: ** 엑셀 다운받기** → `Div02_btn_downExcel_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
