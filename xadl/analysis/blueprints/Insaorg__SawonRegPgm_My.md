# Insaorg\SawonRegPgm_My.xfdl

## API Calls (5)

**1. line 107** — callback: `fn_afterSearchDept`
- args: `구분=''`
- outDatasets: ds_dept_1=ds_output_1, ds_dept_2=ds_output_2, ds_dept_3=ds_output_3, ds_dept_4=ds_output_4

**2. line 197** — callback: `fn_afterSearchName`
- inDatasets: ds_input=ds_input
- outDatasets: ds_tree_sawon=ds_output

**3. line 222** — callback: `fn_afterSearchBCE`
- outDatasets: _ds_B00=ds_output, _ds_C00=ds_output1, _ds_E00=ds_output2

**4. line 242** — callback: `fn_afterSearchMnu`
- args: `"NO_EMP="+sNoEmp`
- outDatasets: ds_list=ds_output

**5. line 1227** — callback: `fn_afterSave`
- args: `GBN=P`
- inDatasets: ds_input=ds_person_mst:U

## DTOs (Datasets)

### `ds_dept_1` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_dept_2` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_dept_3` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_dept_4` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_input` (26 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| NM_KORNAME | string | 32 |
| NO_EMP | string | 32 |
| CD_DEPT01 | string | 32 |
| CD_DEPT02 | string | 32 |
| CD_DEPT03 | string | 32 |
| CD_DEPT04 | string | 32 |
| CD_DEPT05 | STRING | 256 |
| CD_DEPT06 | STRING | 256 |
| CD_DEPT07 | STRING | 256 |
| CD_DEPT08 | STRING | 256 |
| CD_DEPT09 | STRING | 256 |
| CD_DEPT10 | STRING | 256 |
| CD_JOBRES | string | 32 |
| CD_AUTHORITY | string | 32 |
| YN_RETIRE | string | 1 |
| CD_ORG | STRING | 256 |
| DT_IPSA1 | STRING | 256 |
| DT_IPSA2 | STRING | 256 |
| YN_CI | STRING | 1 |
| YN_REGISTER | STRING | 1 |
| YN_SUSPEND | STRING | 10 |
| YN_ENTRUST | STRING | 1 |
| DT_ENT1 | STRING | 256 |
| DT_ENT2 | STRING | 256 |
| NO_PHONE | STRING | 256 |
| NM_DEPT | STRING | 256 |

### `ds_list` (58 cols)

| Column | Type | Size |
|---|---|---|
| CD_PROGRAM | STRING | 15 |
| NM_PROGRAM | STRING | 100 |
| CD_PARENT | STRING | 15 |
| NO_LEVEL | BIGDECIMAL | 20 |
| CD_PROGRAMGBN | STRING | 50 |
| YN_USE | STRING | 1 |
| URL | STRING | 300 |
| NO_DISPLAY | BIGDECIMAL | 20 |
| BTN_SAVE | STRING | 1 |
| BTN_NEW | STRING | 1 |
| BTN_DEL | STRING | 1 |
| BTN_VIEW | STRING | 1 |
| BTN_PRT | STRING | 1 |
| BTN_EXCEL | STRING | 1 |
| BTN_NAM_01 | STRING | 50 |
| BTN_YN_01 | STRING | 1 |
| BTN_NAM_02 | STRING | 50 |
| BTN_YN_02 | STRING | 1 |
| BTN_NAM_03 | STRING | 50 |
| BTN_YN_03 | STRING | 1 |
| BTN_NAM_04 | STRING | 50 |
| BTN_YN_04 | STRING | 1 |
| BTN_NAM_05 | STRING | 50 |
| BTN_YN_05 | STRING | 1 |
| BTN_NAM_06 | STRING | 50 |
| BTN_YN_06 | STRING | 1 |
| BTN_NAM_07 | STRING | 50 |
| BTN_YN_07 | STRING | 1 |
| BTN_NAM_08 | STRING | 50 |
| BTN_YN_08 | STRING | 1 |
| BTN_NAM_09 | STRING | 50 |
| BTN_YN_09 | STRING | 1 |
| BTN_NAM_10 | STRING | 50 |
| BTN_YN_10 | STRING | 1 |
| BTN_NAM_11 | STRING | 50 |
| BTN_YN_11 | STRING | 1 |
| BTN_NAM_12 | STRING | 50 |
| BTN_YN_12 | STRING | 1 |
| BTN_NAM_13 | STRING | 50 |
| BTN_YN_13 | STRING | 1 |
| BTN_NAM_14 | STRING | 50 |
| BTN_YN_14 | STRING | 1 |
| BTN_NAM_15 | STRING | 50 |
| BTN_YN_15 | STRING | 1 |
| BTN_NAM_16 | STRING | 50 |
| BTN_YN_16 | STRING | 1 |
| BTN_NAM_17 | STRING | 50 |
| BTN_YN_17 | STRING | 1 |
| BTN_NAM_18 | STRING | 50 |
| BTN_YN_18 | STRING | 1 |
| BTN_NAM_19 | STRING | 50 |
| BTN_YN_19 | STRING | 1 |
| BTN_NAM_20 | STRING | 50 |
| BTN_YN_20 | STRING | 1 |
| REG_NOEMP | STRING | 10 |
| REG_DATE | DATETIME | 23 |
| EDT_NOEMP | STRING | 10 |
| EDT_DATE | DATETIME | 23 |

### `ds_tree` (6 cols)

| Column | Type | Size |
|---|---|---|
| lvl | INT | 11 |
| 점포코드 | STRING | 50 |
| 점포명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| NM_CODE | STRING | 40 |

### `ds_tree_sawon` (15 cols)

| Column | Type | Size |
|---|---|---|
| lvl | INT | 256 |
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 회사코드 | STRING | 256 |
| 회사명 | STRING | 256 |
| 본부 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀 | STRING | 256 |
| 팀명 | STRING | 256 |

### `ds_userList` (5 cols)

| Column | Type | Size |
|---|---|---|
| ID_USER | string | 32 |
| NO_EMP | string | 32 |
| NM_KORNAME | string | 32 |
| CD_JOBRES | string | 32 |
| CD_AUTHORITY | string | 32 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (38)
- `st_STitle`: 조직
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 성명
- `stc_01`: 15
- `stc_06`: 15
- `sta_cdJobres`: 사번
- `stc_07`: 15
- `stc_08`: 15
- `sta_ynRetire`: 입사일
- `stc_10`: 15
- `sta_ynRetire00`: 전화번호
- `stc_02`: 15
- `stc_12`: 5
- `stc_13`: 15
- `sta_ynRetire01`: 모집정지 대상
- `stc_14`: 15
- `stc_16`: 15
- `sta_ynRetire02`: 위촉자
- `stc_17`: 15
- `stc_03`: 15
- `stc_18`: 20
- `stc_19`: 15
- `stc_20`: 15
- `stc_21`: 15
- `sta_cdAuthority00`: 직책
- `stc_05`: 15
- `stc_04`: 15
- `sta_cdJobres00`: 권한
- `stc_11`: 15
- `stc_22`: 15
- `stc_40`: 15
- `stc_00`: 15
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]

### Input Controls (14)
- **Edit** (3): edt_nmKorname00, edt_nmKorname01, edt_nmKorname02
- **Combo** (7): Combo00, cbo_cdJobres, cbo_cdAuthority, cbo_Dept01, cbo_Dept02, cbo_Dept03, cbo_Dept04
- **CheckBox** (4): CheckBox00, CheckBox01, CheckBox02, CheckBox03

### Combo/Radio Options
- **Combo00** (Combo): - 선택 - | 99=둘다 | 01=생보 | 02=손보

### UI ↔ Dataset Bindings (6)
- `div_search.edt_nmKorname01.value` ↔ `ds_input.NM_KORNAME`
- `div_search.edt_nmKorname02.value` ↔ `ds_input.NO_EMP`
- `div_search.cbo_cdJobres.value` ↔ `ds_input.CD_JOBRES`
- `div_search.cbo_cdAuthority.value` ↔ `ds_input.CD_AUTHORITY`
- `div_search.CheckBox01.value` ↔ `ds_input.YN_RETIRE`
- `div_search.edt_nmKorname00.value` ↔ `ds_input.`

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[business]** `bindlist[i] == "[object Dataset]"` → 엑셀
