# Insaorg\SawonWorkDayMng.xfdl

## API Calls (6)

**1. line 73** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 88** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list_tab=ds_output

**3. line 165** — callback: `fn_afterSave`
- args: `"사업단코드="+sDeptCd[0].code`
- inDatasets: ds_in_del=ds_in_del, ds_input=ds_list:A

**4. line 358** — callback: `fn_afterDataCheckDel`
- inDatasets: ds_input=ds_input

**5. line 390** — callback: `fn_callback`
- inDatasets: ds_input=ds_chkData:U

**6. line 413** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_ExUpWorkDay` (6 cols)

| Column | Type | Size |
|---|---|---|
| 영업일 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 출근여부 | STRING | 256 |
| 교육참석 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_ExUpWorkDay00` (6 cols)

| Column | Type | Size |
|---|---|---|
| 영업일 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 출근여부 | STRING | 256 |
| 교육참석 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_chkData` (8 cols)

| Column | Type | Size |
|---|---|---|
| 작업일자 | STRING | 256 |
| 검증항목1 | STRING | 256 |
| 입력항목1 | STRING | 256 |
| 입력항목2 | STRING | 256 |
| 입력항목3 | STRING | 256 |
| 입력항목4 | STRING | 256 |
| 입력항목5 | STRING | 256 |
| 입력항목6 | STRING | 256 |

### `ds_in_del` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사업단코드 | STRING | 256 |
| 영업일 | STRING | 256 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 기준년월 | STRING | 256 |

### `ds_list` (12 cols)

| Column | Type | Size |
|---|---|---|
| 영업일 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 출근여부 | STRING | 256 |
| 교육참석 | STRING | 256 |
| 비고 | STRING | 256 |
| 조직정보 | STRING | 256 |
| 영업일확인 | STRING | 256 |
| 사원코드확인 | STRING | 256 |
| 사원중복확인 | STRING | 256 |
| CHK | STRING | 256 |
| SEQ | STRING | 256 |

### `ds_list_tab` (5 cols)

| Column | Type | Size |
|---|---|---|
| 영업일 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 출근일수 | STRING | 256 |
| 교육참석일수 | STRING | 256 |

## UI Components

### Labels (22)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_04`: 10
- `stc_01`: 20
- `stc_03`: 15
- `sta_state00`: 마감월
- `stc_10`: 15
- `stc_01`: 10
- `stc_00`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_gridListCnt00`: 오류 건수: <b v='true'>0</b> 건
- `stc_10`: 15
- `stc_02`: 15
- `st_STitle`: 사원출근(교육)관리
- `stc_01`: 10
- `stc_00`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 사원출근(교육)관리
- `stc_01`: 15

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드확인 | 사원코드 |  |
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원중복확인 | 사원명 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 영업일 | 출근일수 |  |
| 3 | 출근일수 | 출근일수 |  |
| 4 | 사원코드 | 교육참석일수 |  |
| 4 | 교육참석일수 | 교육참석일수 |  |
| 5 | 사원명 | 사원명 |  |
| 6 | 출근여부 | 출근여부 |  |
| 7 | 교육참석 | 교육참석 |  |
| 8 | 조직정보 | 조직정보 |  |
|  | 영업일확인 | 영업일 | yyyy-MM |
|  | 마감월 | 영업일 | yyyy-MM |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 영업일 | 영업일 |  |
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 출근여부 | 출근여부 |  |
| 4 | 교육참석 | 교육참석 |  |
| 5 | 비고 | 비고 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 검증항목1 | 검증항목1 |  |
| 1 | 입력항목1 | 입력항목1 |  |
| 2 | 입력항목2 | 입력항목2 |  |
| 3 | 입력항목3 | 입력항목3 |  |
| 4 | 입력항목4 | 입력항목4 |  |
| 5 | 입력항목5 | 입력항목5 |  |
| 6 | 입력항목6 | 입력항목6 |  |

**`exGrid03` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 영업일 | 영업일 |  |
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 출근여부 | 출근여부 |  |
| 4 | 교육참석 | 교육참석 |  |
| 5 | 비고 | 비고 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_03`: **엑셀파일 업로드** → `btn_ExcelUP_onclick`
- `btn_04`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (6)

- **[range]** `errorNum > 0` → 엑셀로 업로드 하신 자료에 오류가
- **[range]** `ErrorCode > -1` → EXCEL 업로드 작업이 완료되었습니다.
- **[range]** `nErrorCode < 0` → 데이터 처리에 오류가 발생 하였습니다.![
- **[range]** `nErrorCode < 0` → 데이터 저장이 완료되었습니다.
- **[range]** `nErrorCode < 0` → EXCEL 업로드 작업이 완료되었습니다.
- **[range]** `nErrorCode < 0` → 삭제되었습니다.
