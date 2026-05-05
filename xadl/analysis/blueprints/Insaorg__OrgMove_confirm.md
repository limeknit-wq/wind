# Insaorg\OrgMove_confirm.xfdl

## API Calls (6)

**1. line 135** — callback: `fn_afterSearch`
- args: `"점포코드="+sCd_Dept+" GBN=L 신청조회시작일="+div_search.cp_periodCal00.getData()[0]+" 신청조회종료일="+div_search.cp_periodCal00.getData()[1]+" 본사="+cbo_bonsa+" 지사="+cbo_jisa`
- outDatasets: ds_master=ds_output

**2. line 222** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input00
- outDatasets: ds_list=ds_output

**3. line 295** — callback: `fn_afterSearch2`
- args: `"GBN=S 신청일련번호="+sSEQ +" 점포코드="+sCd_Dept`
- outDatasets: ds_list=ds_output

**4. line 375** — callback: `fn_afterSave`
- args: `"GBN=C 최종조직변경일="+chkYYMM`
- inDatasets: ds_input=ds_list:U

**5. line 421** — callback: `fn_afterSave_master`
- args: `GBN=M`
- inDatasets: ds_input=ds_master:U

**6. line 470** — callback: `fn_afterSave_detail`
- args: `"GBN=D 최종조직변경일="+chkYYMM`
- inDatasets: ds_input=ds_list:U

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

### `ds_bon_return` (2 cols)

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

### `ds_list` (17 cols)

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
| 신청일련번호 | STRING | 256 |
| 이동조직코드 | STRING | 256 |
| 지사장승인일자 | STRING | 256 |
| 변경조직명 | STRING | 256 |
| SPIN조직코드 | STRING | 256 |
| SPIN조직명 | STRING | 256 |

### `ds_master` (16 cols)

| Column | Type | Size |
|---|---|---|
| 신청일련번호 | STRING | 10 |
| 신청일자 | STRING | 10 |
| 조직변경년월 | STRING | 256 |
| 지사장승인여부 | STRING | 1 |
| 지사장승인일자 | STRING | 10 |
| 이동조직 | STRING | 100 |
| 현재조직 | STRING | 256 |
| 신청사원명 | STRING | 10 |
| 이동팀 | STRING | 8 |
| 이동지사 | STRING | 1 |
| 등록사원코드 | STRING | 8 |
| 승인여부 | STRING | 1 |
| 승인일자 | STRING | 10 |
| 비고 | STRING | 500 |
| 반송처리 | STRING | 1 |
| SPIN조직명 | STRING | 256 |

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

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (23)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdJobres`: 본사승인
- `stc_07`: 15
- `sta_ynRetire`: 지사장승인
- `stc_10`: 15
- `stc_01`: 20
- `stc_02`: 15
- `stc_03`: 15
- `sta_ynRetire00`: 업적기준년월
- `sta_ynRetire01`: 신청기간
- `stc_04`: 15
- `stc_05`: 15
- `stc_40`: 15
- `st_STitle`: 일자별 요청건
- `st_STitle00`: 팀이동 요청 상세내용
- `stc_01`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_gridListCnt2`: [총 <b v='true'>0</b> 건]

### Input Controls (2)
- **Combo** (2): cbo_bonsa, cbo_jisa

### Combo/Radio Options
- **cbo_bonsa** (Combo): - 전체 - | T=승인 | F=미승인 | H=반송
- **cbo_jisa** (Combo): - 전체 - | T=승인 | F=미승인

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 이동사원명 | 이동사원명 |  |
| 3 | 기준년월 | 조직변경년월 |  |
| 4 | 이동팀 | 이동팀명 |  |
| 5 | 승인 | 승인여부 |  |
| 6 | 현재소속조직 | 현재소속조직 |  |
| 7 | 이동할조직 | 이동할조직 |  |
| 8 | 승인일자(본사) | 승인일자 |  |
|  |  | 선택 |  |

**`grd_tree` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 신청일자 | 신청일자 |  |
| 2 | 기준년월 | 조직변경년월 |  |
| 3 | 반송처리 | 반송처리 |  |
| 4 | 본사승인 | 승인여부 |  |
| 5 | 본사 승인일 | 승인일자 |  |
| 6 | 현재조직 | 현재조직 |  |
| 7 | 이동조직 | 이동조직 |  |
| 8 | 비고 | 비고 |  |
| 9 | 신청사원 | 신청사원명 |  |
|  | NO | 신청일련번호 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **선택건승인처리** → `btn_01_onclick`
- `btn_02`: **선택초기화** → `btn_02_onclick`
- `Button00`: **엑셀2** → `Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
