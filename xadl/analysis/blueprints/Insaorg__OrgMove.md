# Insaorg\OrgMove.xfdl

## API Calls (4)

**1. line 125** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_tree=ds_output

**2. line 191** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input00
- outDatasets: ds_list=ds_output

**3. line 377** — callback: `fn_afterSave`
- args: `"GBN=M 최종조직변경일="+chkYYMM`
- inDatasets: ds_input=ds_move:U

**4. line 411** — callback: `fn_afterSave_detail`
- args: `"GBN=I 최종조직변경일="+chkYYMM`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 256 |
| 사용여부 | STRING | 256 |
| 점포명 | STRING | 256 |
| teamGBN | STRING | 256 |
| 폐쇄조직포함 | STRING | 256 |

### `ds_input00` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 10 |
| CD_JOBRES | STRING | 10 |
| YN_RETIRE | STRING | 1 |
| 업적년월 | STRING | 6 |

### `ds_list` (12 cols)

| Column | Type | Size |
|---|---|---|
| 선택 | STRING | 1 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 직책 | STRING | 10 |
| 입사일자 | STRING | 8 |
| 퇴직여부 | STRING | 1 |
| 퇴직일자 | STRING | 8 |
| 변경조직명 | STRING | 256 |
| 이동조직코드 | STRING | 10 |
| 현재조직코드 | STRING | 10 |
| SPIN조직코드 | STRING | 10 |
| SPIN조직명 | STRING | 256 |

### `ds_move` (3 cols)

| Column | Type | Size |
|---|---|---|
| 이동조직코드 | STRING | 10 |
| 현재조직코드 | STRING | 10 |
| SPIN조직코드 | STRING | 10 |

### `ds_tree` (9 cols)

| Column | Type | Size |
|---|---|---|
| lvl | INT | 11 |
| 점포코드 | STRING | 50 |
| 직상점포코드 | STRING | 50 |
| 점포명 | STRING | 256 |
| 레벨 | STRING | 256 |
| 사용여부 | STRING | 256 |
| 시작일 | STRING | 256 |
| 종료일 | STRING | 256 |
| 직상점포명 | STRING | 256 |

## UI Components

### Labels (13)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_01`: 20
- `stc_03`: 15
- `sta_ynRetire00`: 업적(수수료)적용년월
- `stc_40`: 15
- `st_STitle00`: 이동 대상 사원 선택
- `stc_01`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (2)
- **CheckBox** (2): chk_retired, CheckBox00

### Grid Columns

**`grd_tree` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 조직명 | 점포명 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 직책 | 직책 |  |
| 4 | 입사일자 | 입사일자 |  |
| 5 | 퇴직일자 | 퇴직일자 |  |
| 6 | 변경 조직명 | 변경조직명 |  |
|  |  | 선택 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **이동 조직선택** → `btn_01_onclick`
- `btn_02`: **선택초기화** → `btn_02_onclick`
- `btn_03`: **SPIN 조직선택** → `btn_03_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
