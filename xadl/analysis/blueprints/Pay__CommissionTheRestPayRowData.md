# Pay\CommissionTheRestPayRowData.xfdl

## API Calls (5)

**1. line 100** — callback: `fn_afterSearch`
- args: `"TABINDEX="+TabGbn+" 점포코드="+sDeptCd+" 시작년월="+sDateS+" 종료년월="+sDateE`
- inDatasets: ds_input=ds_input

**2. line 158** — callback: `fn_afterSave`
- args: `"TABINDEX="+TabGbn`

**3. line 410** — callback: `fn_afterExcel`
- args: `"TABINDEX="+TabGbn+" AGENCYCODE="+sData+" ISRCORPCD="+sInsure`
- outDatasets: ds_excelData=ds_output

**4. line 436** — callback: `fn_afterExcel`
- args: `"TABINDEX="+TabGbn+" ISRCORPCD="+sInsure+" JOINCODE="+sData`
- outDatasets: ds_excelData=ds_output

**5. line 462** — callback: `fn_afterSearch1`
- args: `사용여부=Y 점포레벨=`
- outDatasets: ds_DeptList=ds_output1

## DTOs (Datasets)

### `ds_DeptList` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_excelData` (6 cols)

| Column | Type | Size |
|---|---|---|
| 본부 | STRING | 10 |
| 지사 | STRING | 10 |
| 지점 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |

### `ds_input` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 10 |

### `ds_tab00` (10 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 6 |
| ISRCORPCD | STRING | 10 |
| AGENCY_CODE | STRING | 20 |
| AGENCY_NAME | STRING | 50 |
| PAY_AMOUNT | BIGDECIMAL | 20 |
| ETC_BIGO | STRING | 50 |
| CD_REGION | STRING | 10 |
| CD_DIVISION | STRING | 10 |
| CD_BRANCH | STRING | 10 |
| SEQNO | STRING | 20 |

### `ds_tab01` (12 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 6 |
| ISRCORPCD | STRING | 10 |
| JOIN_CODE | STRING | 20 |
| JOIN_NAME | STRING | 30 |
| PAY_AMOUNT | BIGDECIMAL | 20 |
| ETC_BIGO | STRING | 50 |
| CD_REGION | STRING | 10 |
| CD_DIVISION | STRING | 10 |
| CD_BRANCH | STRING | 10 |
| NO_EMP | STRING | 10 |
| 사원명 | STRING | 50 |
| SEQNO | STRING | 20 |

## UI Components

### Labels (15)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_01`: 15
- `stc_10`: 15
- `sta_cdAuthority00`: 보험사
- `sta_cdAuthority01`: 업적년월
- `stc_02`: 15
- `stc_40`: 15
- `stc_23`: 5
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3

### Input Controls (1)
- **Combo** (1): cbo_insure

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 원수사명 |  |  |
| 2 | 지점코드 |  |  |
| 3 | 지점명 |  |  |
| 4 | 금액 |  |  |
| 5 | 비고 |  |  |
|  | 업적년월 |  | ####-## |

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 원수사명 |  |  |
| 2 | 설계사코드 |  |  |
| 3 | 설계사명 |  |  |
| 4 | 금액 |  |  |
| 5 | 비고 |  |  |
|  | 업적년월 |  |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 소속 | CD_REGION |  |
| 1 | 본부 | CD_REGION |  |
| 1 | 소속 | CD_REGION |  |
| 1 | 본부 | CD_REGION |  |
| 2 | 지사 | CD_DIVISION |  |
| 2 | 지사 | CD_DIVISION |  |
| 3 | 지점 | CD_BRANCH |  |
| 3 | 지점 | CD_BRANCH |  |
| 4 | 보험사 | ISRCORPCD |  |
| 4 | 보험사 | ISRCORPCD |  |
| 5 | 지점코드 | NO_EMP |  |
| 5 | 사번 | NO_EMP |  |
| 6 | 지점명 | 사원명 |  |
| 6 | 성명 | 사원명 |  |
| 7 | 금액 | JOIN_CODE |  |
| 7 | 설계사코드 | JOIN_CODE |  |
| 8 | 비고 | JOIN_NAME |  |
| 8 | 설계사명 | JOIN_NAME |  |
| 9 | 금액 | PAY_AMOUNT |  |
| 10 | 비고 | ETC_BIGO |  |
|  | 업적년월 | ACCYYMM | ####-## |
|  | 업적년월 | ACCYYMM | ####-## |

### Buttons (10)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행삭제** → `btn_02_onclick`
- `btn_02`: **수수료 외 지급 엑셀자료 업로드** → `btn_ExcelUP_onclick`
- `btn_03`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
