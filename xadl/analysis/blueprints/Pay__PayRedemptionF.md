# Pay\PayRedemptionF.xfdl

## API Calls (4)

**1. line 91** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 135** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_listDetail:U

**3. line 271** — callback: `fn_afterSearchDetail`
- inDatasets: ds_input=ds_inputD
- outDatasets: ds_listDetail=ds_output

**4. line 311** — callback: `fn_afterSearchDetail`
- inDatasets: ds_input=ds_inputD
- outDatasets: ds_listDetail=ds_output

## DTOs (Datasets)

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_inputD` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 사원코드 | STRING | 256 |

### `ds_listDetail` (9 cols)

| Column | Type | Size |
|---|---|---|
| 미환수_본부코드 | STRING | 256 |
| 미환수일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 업무구분 | STRING | 256 |
| 전일금액 | BIGDECIMAL | 256 |
| 환수금액 | BIGDECIMAL | 256 |
| 당일금액 | BIGDECIMAL | 256 |
| 비고 | STRING | 256 |

### `ds_payGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

## UI Components

### Labels (21)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 기준일자
- `stc_01`: 15
- `sta_dept`: 조직
- `sta_sawon`: 사원
- `stc_03`: 15
- `stc_02`: 15
- `stc_40`: 10
- `st_STitle`: 미환수 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_01`: 10
- `st_STitle`: 미환수 상세내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 10
- `stc_00`: 10
- `stc_03`: 10

### Input Controls (2)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 본부명 |  |
| 2 | 지점명 | 지점명 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 사원명 | 사원명 |  |
| 5 | 업무구분 | 업무구분 |  |
| 6 | 건수 | 건수 |  |
| 7 | 전월금액 | 전일금액 |  |
| 8 | 당월환수금액 | 환수금액 |  |
| 9 | 당월미환수잔액 | 당일금액 |  |
|  | 사업단명 | 사업단명 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 4 | 업무구분 | 업무구분 |  |
| 5 | 전일금액 | 전일금액 |  |
| 6 | 환수금액 | 환수금액 |  |
| 7 | 당일금액 | 당일금액 |  |
| 8 | 비고 | 비고 |  |
|  | 미환수일자 | 미환수일자 |  |

**`grd_ex` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 업무구분 | 업무구분 |  |
| 4 | 전일금액 | 전일금액 |  |
| 5 | 환수금액 | 환수금액 |  |
| 6 | 당일금액 | 당일금액 |  |
| 7 | 비고 | 비고 |  |
|  | 미환수일자 | 미환수일자 |  |

### Buttons (12)
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_add`: **행추가** → `Div00_btn_add_onclick`
- `btn_del`: **행삭제** → `Div00_btn_del_onclick`
- `btn_addSawon`: **신규사원추가** → `Div00_btn_addSawon_onclick`
- `btn_04`: **전체사원조회** → `Div00_btn_04_onclick`
- `btn_05`: ** 엑셀다운로드** → `Div00_btn_05_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
