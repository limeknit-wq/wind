# Account\AccBondMag.xfdl

## API Calls (3)

**1. line 89** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 161** — callback: `fn_afterSave`
- args: `"gbn="+sDsGbn`

**3. line 294** — callback: `fn_afterSearchDetail`
- args: `"압류일련번호="+seizureNo`
- inDatasets: ds_input=
- outDatasets: ds_listDetail=ds_output

## DTOs (Datasets)

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 기준년월 | STRING | 6 |
| 압류상태 | STRING | 2 |
| 압류구분 | STRING | 2 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |

### `ds_list` (26 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 1 |
| 압류일련번호 | INT | 256 |
| 기준년월 | STRING | 6 |
| 본부 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 50 |
| 접수일자 | STRING | 8 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 사건번호 | STRING | 30 |
| 청구금액 | BIGDECIMAL | 18 |
| 압류상태 | STRING | 3 |
| 압류구분 | STRING | 3 |
| 월정액대상액 | BIGDECIMAL | 18 |
| 당월차인지급액 | BIGDECIMAL | 18 |
| 압류누계 | BIGDECIMAL | 18 |
| 압류잔액 | BIGDECIMAL | 18 |
| 해제일자 | STRING | 8 |
| 지급일자 | STRING | 8 |
| 지급금액 | BIGDECIMAL | 18 |
| 압류년월 | STRING | 6 |
| 수수료발생액 | BIGDECIMAL | 256 |
| 당월청구금액 | BIGDECIMAL | 256 |
| 당월압류금액 | BIGDECIMAL | 256 |
| 처리일자 | STRING | 8 |

### `ds_listDetail` (26 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 1 |
| 압류일련번호 | INT | 256 |
| 기준년월 | STRING | 6 |
| 본부 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 50 |
| 접수일자 | STRING | 8 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 사건번호 | STRING | 30 |
| 청구금액 | BIGDECIMAL | 18 |
| 압류상태 | STRING | 3 |
| 압류구분 | STRING | 3 |
| 월정액대상액 | BIGDECIMAL | 18 |
| 당월차인지급액 | BIGDECIMAL | 18 |
| 압류누계 | BIGDECIMAL | 18 |
| 압류잔액 | BIGDECIMAL | 18 |
| 해제일자 | STRING | 8 |
| 지급일자 | STRING | 8 |
| 지급금액 | BIGDECIMAL | 18 |
| 압류년월 | STRING | 6 |
| 수수료발생액 | BIGDECIMAL | 256 |
| 당월청구금액 | BIGDECIMAL | 256 |
| 당월압류금액 | BIGDECIMAL | 256 |
| 처리일자 | STRING | 8 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (28)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 기준년월
- `stc_01`: 15
- `sta_dept`: 조직
- `sta_sawon`: 설계사
- `stc_03`: 15
- `stc_02`: 15
- `sta_sawon00`: 압류상태
- `stc_04`: 15
- `sta_sawon01`: 압류구분
- `stc_05`: 15
- `stc_06`: 15
- `stc_07`: 15
- `stc_08`: 20
- `stc_40`: 10
- `st_STitle`: 채권압류 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_01`: 10
- `st_STitle`: 채권압류 상세내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 10
- `stc_00`: 10
- `stc_03`: 10

### Input Controls (4)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm
- **Combo** (2): Combo00, Combo01

### UI ↔ Dataset Bindings (4)
- `div_search.edt_sawon_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_sawon_nm.value` ↔ `ds_input.사원명`
- `div_search.Combo00.value` ↔ `ds_input.압류상태`
- `div_search.Combo01.value` ↔ `ds_input.압류구분`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 접수일자 | 접수일자 |  |
| 2 | 본부명 | 본부명 |  |
| 3 | 지점명 | 지점명 |  |
| 4 | 사원명 | 사원명 |  |
| 6 | 사건번호 | 사건번호 |  |
| 7 | 청구금액 | 청구금액 |  |
| 8 | 압류상태 | 압류상태 |  |
| 9 | 압류구분 | 압류구분 |  |
| 10 | 월정액대상액 | 월정액대상액 |  |
| 11 | 당월차인지급액 | 당월차인지급액 |  |
| 12 | 압류누계 | 압류누계 |  |
| 13 | 압류잔액 | 압류잔액 |  |
| 14 | 해제일자 | 해제일자 |  |
| 15 | 지급처리 | 지급일자 |  |
| 15 | 지급일자 | 지급일자 |  |
| 16 | 지급금액 | 지급금액 |  |
|  | CHK | CHK |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 압류구분 | 압류구분 |  |
| 2 | 수수료발생액 | 수수료발생액 |  |
| 3 | 당월청구금액 | 당월청구금액 |  |
| 4 | 당월압류금액 | 당월압류금액 |  |
| 5 | 처리일자 | 처리일자 | yyyy-MM-dd |
|  | 압류년월 | 압류년월 | yyyy-MM |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 본부명 |  |
| 2 | 지점명 | 지점명 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 사건번호 | 사건번호 |  |
| 5 | 청구금액 | 청구금액 |  |
| 6 | 압류상태 | 압류상태 |  |
| 7 | 압류구분 | 압류구분 |  |
| 8 | 월정액대상액 | 월정액대상액 |  |
| 9 | 당월차인지급액 | 당월차인지급액 |  |
| 10 | 압류누계 | 압류누계 |  |
| 11 | 압류잔액 | 압류잔액 |  |
| 12 | 해제일자 | 해제일자 |  |
| 13 | 지급처리 | 지급일자 |  |
| 13 | 지급일자 | 지급일자 |  |
| 14 | 지급금액 | 지급금액 |  |
|  | 접수일자 | 접수일자 |  |

### Buttons (12)
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_03`: **행추가** → `Div00_btn_03_onclick`
- `btn_04`: **행삭제** → `Div00_btn_04_onclick`
- `Button00`: **당월채권압류적용** → `Button00_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
