# Pay\FPPayHoldingRequest.xfdl

## API Calls (4)

**1. line 77** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 129** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 399** — callback: `fn_afterSearch2`
- args: `"NO_EMP="+sNo_Emp`
- outDatasets: ds_dept=ds_output

**4. line 427** — callback: `fn_afterClose`
- args: `"ACCYYMM="+sACCYYMM+" CD_DEPT="+sCD_DEPT`
- outDatasets: ds_close=ds_output

## DTOs (Datasets)

### `ds_close` (2 cols)

| Column | Type | Size |
|---|---|---|
| CLOSED | STRING | 1 |
| YN_ROWDATA | STRING | 1 |

### `ds_dept` (5 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 점포코드 | STRING | 10 |
| 사원명 | STRING | 30 |

### `ds_excel` (4 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 사원번호 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보류사유 | STRING | 256 |

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| NO_EMP | STRING | 10 |
| NM_EMP | STRING | 30 |

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 6 |
| CD_DEPT | STRING | 10 |
| NO_EMP | STRING | 10 |

### `ds_list` (15 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 6 |
| NO_EMP | STRING | 10 |
| NM_KORNAME | STRING | 30 |
| HOLD_REASON | STRING | 100 |
| CD_BRANCH | STRING | 10 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| CD_APPROVE | STRING | 10 |
| ID_APPROVE | STRING | 10 |
| CANCEL_REASON | STRING | 100 |
| AFTER_RESULT | STRING | 100 |
| NO_REGIST | STRING | 10 |
| NM_REGIST | STRING | 30 |
| DT_REGIST | STRING | 10 |

## UI Components

### Labels (17)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority00`: 업적년월
- `stc_03`: 15
- `stc_01`: 20
- `stc_12`: 10
- `stc_05`: 15
- `sta_FP`: 사원(FP)
- `stc_02`: 15
- `stc_40`: 15
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: FP정산 수수료 지급보류 대상
- `stc_23`: 5

### Input Controls (2)
- **Edit** (2): edt_FPcd, edt_FPnm

### UI ↔ Dataset Bindings (2)
- `div_search.edt_FPcd.value` ↔ `ds_info.NO_EMP`
- `div_search.edt_FPnm.value` ↔ `ds_info.NM_EMP`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | ACCYYMM | @@@@-@@ |
| 2 | 소속 | 본부명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 보류대상 FP | NO_EMP |  |
| 4 | 사번 | NO_EMP |  |
| 6 | 성명 | NM_KORNAME |  |
| 7 | 보류 사유 | HOLD_REASON |  |
| 8 |  | CD_APPROVE |  |
| 9 | 불승인 사유 | CANCEL_REASON |  |
| 10 | 보류후처리 | AFTER_RESULT |  |
| 11 | 등록자 | NO_REGIST |  |
| 11 | 사번 | NO_REGIST |  |
| 12 | 성명 | NM_REGIST |  |
| 13 | 최초등록일 | DT_REGIST |  |
|  | No |  |  |
|  | 신청 |  |  |
|  | 상태 |  |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원번호 | 사원번호 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 보류사유 | 보류사유 |  |
|  | 업적년월 | 업적년월 |  |

### Buttons (11)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_del`: **행삭제** → `btn_02_onclick`
- `btn_add`: **행추가** → `btn_01_onclick`
- `btn_ExcelUP`: **지급보류신청 엑셀업로드** → `btn_ExcelUP_onclick`
- `btn_ExcelFormDown`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[required]** `Base.isEmpty(aData[2].code)` → 등록할 지점을 선택하세요
