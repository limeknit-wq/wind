# Account\EtcDeduct02_Pgm.xfdl

## API Calls (5)

**1. line 119** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input

**2. line 189** — callback: `fn_afterSave`

**3. line 403** — callback: ``
- args: `구분=XX`
- outDatasets: ds_DeptList=ds_output

**4. line 420** — callback: `fn_afteritemCD`
- args: `TABINDEX=C`
- outDatasets: ds_itemCD_s=ds_output

**5. line 601** — callback: `fn_afterBatch`
- args: `"TABINDEX="+iTabIdx+
			 " 점포코드="+sDeptCd+
			 " 업적년월="+sDate`
- outDatasets: ds_tab00=ds_output

## DTOs (Datasets)

### `ds_DeptList` (3 cols)

| Column | Type | Size |
|---|---|---|
| 과거조직코드 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| TABINDEX | STRING | 4 |
| CD_DEPT | STRING | 20 |
| 업적년월 | STRING | 16 |
| 상태 | STRING | 20 |
| 회차 | STRING | 20 |
| 항목코드 | STRING | 20 |

### `ds_itemCD_s` (2 cols)

| Column | Type | Size |
|---|---|---|
| 항목코드 | STRING | 10 |
| 항목명 | STRING | 256 |

### `ds_tab00` (11 cols)

| Column | Type | Size |
|---|---|---|
| 항목구분 | STRING | 10 |
| 업적년월 | STRING | 8 |
| 일련번호 | STRING | 20 |
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 256 |
| 입력구분 | STRING | 10 |
| 회차 | INT | 11 |
| 공제금액 | BIGDECIMAL | 20 |
| 공제내용 | STRING | 100 |
| 비고 | STRING | 100 |
| 상태 | STRING | 10 |

### `ds_tab01` (11 cols)

| Column | Type | Size |
|---|---|---|
| 차입기준일 | STRING | 8 |
| 관리번호 | STRING | 256 |
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 256 |
| 차입원금 | BIGDECIMAL | 20 |
| 차입상환일 | STRING | 8 |
| 상환 | BIGDECIMAL | 20 |
| 이자 | BIGDECIMAL | 20 |
| 금월공제액 | BIGDECIMAL | 20 |
| 비고 | STRING | 200 |
| 상태 | STRING | 10 |

### `ds_tab02` (10 cols)

| Column | Type | Size |
|---|---|---|
| 항목구분 | STRING | 10 |
| 업적년월 | STRING | 8 |
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 256 |
| 입력구분 | STRING | 10 |
| 회차 | INT | 11 |
| 공제금액 | BIGDECIMAL | 20 |
| 공제내용 | STRING | 100 |
| 비고 | STRING | 100 |
| 일련번호 | STRING | 20 |

## UI Components

### Labels (18)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_status`: 상태
- `stc_01`: 15
- `sta_cdAuthority00`: 업적년월
- `stc_02`: 15
- `stc_03`: 15
- `stc_04`: 15
- `stc_05`: 15
- `sta_count`: 회차
- `stc_40`: 15
- `stc_23`: 5
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (2)
- **Edit** (1): edt_count
- **Combo** (1): cbo_status

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | 업적년월 |  |
| 2 | 점포코드 | 점포코드 |  |
| 3 | 점포명 | 점포명 |  |
| 4 | 입력구분 | 입력구분 |  |
| 5 | 회차 | 회차 |  |
| 6 | 공제금액 | 공제금액 |  |
| 7 | 공제내용 | 공제내용 |  |
| 8 | 비고 | 비고 |  |
|  | 항목구분 | 항목구분 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | 항목구분 |  |
| 1 | 지사명 | 항목구분 |  |
| 1 | 항목구분 | 항목구분 |  |
| 2 | 지점명 | 점포명 |  |
| 2 | 관리번호 | 점포명 |  |
| 2 | 점포명 | 점포명 |  |
| 3 | 차입기준일 |  |  |
| 4 | 입력구분 | 입력구분 |  |
| 4 | 차입원금 | 입력구분 |  |
| 4 | 입력구분 | 입력구분 |  |
| 5 | 회차 | 회차 |  |
| 5 | 차입상환일 | 회차 |  |
| 5 | 회차 | 회차 |  |
| 6 | 공제금액 | 공제금액 |  |
| 6 | 상환 | 공제금액 |  |
| 6 | 공제금액 | 공제금액 |  |
| 7 | 공제내용 | 공제내용 |  |
| 7 | 추가공제 | 공제내용 |  |
| 7 | 공제내용 | 공제내용 |  |
| 8 | 비고 | 비고 |  |
| 8 | 금월공제액 | 비고 |  |
| 8 | 비고 | 비고 |  |
| 9 | 상태 | 비고 |  |
| 9 | 비고 | 비고 |  |
| 10 | 상태 | 상태 |  |
|  | NO | 업적년월 | ####-## |
|  | NO | 업적년월 | ####-## |
|  | 업적년월 | 업적년월 | ####-## |

### Buttons (12)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **추가공제 엑셀 업로드** → `btn_ExcelUP_onclick`
- `btn_03`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_03`: **행복사** → `btn_03_onclick`
- `btn_04`: **전월복사** → `btn_04_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[business]** `ds_tab00.rowcount == 0` → 복사할 행이 없습니다.
- **[required]** `rtn[2] == ""` → 지사이하 조직을 선택하세요.
- **[business]** `dsGbn==true` → 수정중 탭 이동 불가
