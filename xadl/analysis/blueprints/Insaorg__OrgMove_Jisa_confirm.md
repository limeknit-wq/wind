# Insaorg\OrgMove_Jisa_confirm.xfdl

## API Calls (4)

**1. line 113** — callback: ``
- args: `"점포코드="+sCd_Dept+" GBN=L 신청조회시작일="+div_search.cp_periodCal00.getData()[0]+" 신청조회종료일="+div_search.cp_periodCal00.getData()[1]+" 지사="+cbo_jisa`
- outDatasets: ds_master=ds_output

**2. line 193** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input00
- outDatasets: ds_list=ds_output

**3. line 269** — callback: `fn_afterSearch`
- args: `"GBN=S 신청일련번호="+sSEQ +" 점포코드="+sCd_Dept`
- outDatasets: ds_list=ds_output

**4. line 317** — callback: `fn_afterSave`
- args: `GBN=J`
- inDatasets: ds_input=ds_master:U

## DTOs (Datasets)

### `ds_` (6 cols)

| Column | Type | Size |
|---|---|---|
| 신청년월 | STRING | 10 |
| 이동조직 | STRING | 30 |
| 신청사원명 | STRING | 10 |
| 이동팀 | STRING | 8 |
| 이동지사 | STRING | 1 |
| 등록사원코드 | STRING | 8 |

### `ds_TF` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_bon_TF` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_input` (5 cols)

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

### `ds_list` (11 cols)

| Column | Type | Size |
|---|---|---|
| 선택 | STRING | 1 |
| 일련번호 | STRING | 256 |
| 사원코드 | STRING | 10 |
| 이동사원명 | STRING | 30 |
| 조직변경년월 | STRING | 256 |
| 직상점포 | STRING | 10 |
| 현재소속조직 | STRING | 8 |
| 이동할조직 | STRING | 1 |
| 승인여부 | STRING | 8 |
| 승인일자 | STRING | 256 |
| 이동팀명 | STRING | 256 |

### `ds_master` (11 cols)

| Column | Type | Size |
|---|---|---|
| 신청일련번호 | STRING | 10 |
| 신청일자 | STRING | 10 |
| 조직변경년월 | STRING | 256 |
| 지사장승인여부 | STRING | 1 |
| 이동조직 | STRING | 100 |
| 현재조직 | STRING | 256 |
| 신청사원명 | STRING | 10 |
| 이동팀 | STRING | 8 |
| 이동지사 | STRING | 1 |
| 등록사원코드 | STRING | 8 |
| 승인여부 | STRING | 1 |

### `ds_move` (1 cols)

| Column | Type | Size |
|---|---|---|
| 변경점포코드 | STRING | 256 |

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

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (18)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdJobres`: 승인
- `stc_10`: 15
- `stc_01`: 20
- `stc_02`: 15
- `sta_ynRetire01`: 신청기간
- `stc_04`: 15
- `stc_40`: 15
- `st_STitle`: 일자별 요청건
- `st_STitle00`: 팀이동 요청 상세내용
- `stc_01`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]

### Input Controls (1)
- **Combo** (1): cbo_jisa

### Combo/Radio Options
- **cbo_jisa** (Combo): - 전체 - | T=승인 | F=미승인

### Grid Columns

**`grd_tree` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 신청일자 | 신청일자 |  |
| 2 | 기준년월 | 조직변경년월 |  |
| 3 | 지사장 승인여부 | 지사장승인여부 |  |
| 4 |    본사   승인 | 승인여부 |  |
| 5 | 현재조직 | 현재조직 |  |
| 6 | 이동조직 | 이동조직 |  |
| 7 | 신청사원 | 신청사원명 |  |
|  | NO | 신청일련번호 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 |    이동   사원명 | 이동사원명 |  |
| 3 | 수수료지급 기준년월 | 조직변경년월 |  |
| 4 | 이동할팀 | 이동팀명 |  |
| 5 | 현재소속조직(팀) | 현재소속조직 |  |
| 6 | 이동할조직(팀) | 이동할조직 |  |
| 7 | 승인일자 | 승인일자 |  |
|  | No | (expr) |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행삭제** → `btn_01_onclick`
- `Button00`: **엑셀2** → `Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
