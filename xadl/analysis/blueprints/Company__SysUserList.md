# Company\SysUserList.xfdl

## API Calls (6)

**1. line 94** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 163** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 283** — callback: `fn_afterSearchOrg`
- args: `구분=A`
- outDatasets: ds_org=ds_output

**4. line 301** — callback: ``
- args: `구분=s1 구분2=s2`
- outDatasets: ds_syAuth=ds_output", ds_orgAuth=ds_output2

**5. line 355** — callback: `fn_afterPwdSave`
- inDatasets: ds_input=ds_input_pwd:U

**6. line 409** — callback: `fn_afterUserCheck`
- args: `"ID_USER="+ID_USER`
- outDatasets: ds_out_check=ds_out_check

## DTOs (Datasets)

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 지점 | STRING | 20 |
| 사원코드 | STRING | 20 |
| 아이디 | STRING | 30 |
| 사원명 | STRING | 60 |
| 퇴직여부 | STRING | 2 |

### `ds_input_pwd` (2 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 20 |
| 비밀번호 | STRING | 100 |

### `ds_list` (32 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 50 |
| ID_USER | STRING | 15 |
| NO_EMP | STRING | 10 |
| 사원명 | STRING | 30 |
| 부서 | STRING | 50 |
| 직위코드 | STRING | 10 |
| 직책코드 | STRING | 10 |
| 입사일자 | STRING | 8 |
| YN_ADMIN | STRING | 1 |
| CD_AUTHORITY | STRING | 10 |
| CD_ORG_AUTHORITY | STRING | 10 |
| AuthName | STRING | 256 |
| AuthOrgName | STRING | 256 |
| CD_AUTHORITY2 | STRING | 10 |
| CD_ORG_AUTHORITY2 | STRING | 10 |
| CD_AUTHORITY3 | STRING | 10 |
| CD_ORG_AUTHORITY3 | STRING | 10 |
| 퇴직여부 | STRING | 1 |
| NO_PASSWORD | STRING | 100 |
| NO_BFPASSWORD | STRING | 100 |
| DescPWD | STRING | 100 |
| YN_USE | STRING | 1 |
| NO_CRYP_PASSWORD | STRING | 100 |
| NO_DECRYP_PASSWORD | STRING | 100 |
| DT_PASSWORD | STRING | 8 |
| NO_PASSPERIOD | STRING | 8 |
| 주민번호뒷자리 | STRING | 256 |
| IMSI_PWD | STRING | 256 |
| 주민번호앞자리 | STRING | 256 |

### `ds_org` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_orgAuth` (3 cols)

| Column | Type | Size |
|---|---|---|
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |

### `ds_out_check` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| RTNVAL | STRING | 256 |

### `ds_syAuth` (5 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 256 |
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |

## UI Components

### Labels (35)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `stc_40`: 15
- `st_STitle`: 사원리스트
- `stc_09`: 20
- `stc_04`: 10
- `sta_FP`: 사원번호
- `stc_05`: 15
- `sta_FP00`: 사용자ID
- `stc_02`: 15
- `sta_FP01`: 사용자명
- `stc_06`: 15
- `stc_07`: 15
- `sta_dept00`: 퇴직자
- `stc_08`: 15
- `stc_10`: 15
- `sta_dept01`: 조직
- `stc_11`: 20
- `stc_15`: 5
- `stc_12`: 10
- `stc_13`: 15
- `stc_cdProgram`: 사용자ID
- `stc_cdProgram00`: 사용자명
- `stc_authBtn00`: 권한그룹(대표)
- `stc_cdProgram03`: 사원번호
- `stc_cdProgram04`: 패스워드
- `st_STitle00`: 로그인정보
- `stc_authBtn01`: 사용유무
- `stc_cdProgram02`: 권한그룹2
- `stc_cdProgram01`: 패스워드 확인
- `stc_cdProgram06`: 관리자유무
- `stc_cdProgram07`: 권한그룹3
- `Static00`: (조직)
- `Static00`: 비밀번호 :
- `stc_02`: 10

### Input Controls (18)
- **Edit** (9): edt_FPcd, edt_useId, edt_useNm, Edit00, Edit01, Edit05, Edit04, Edit00, Edit02
- **Combo** (8): cbo_admin, cbo_CA, cbo_use, cbo_ORG, cbo_CA00, cbo_CA01, cbo_ORG00, cbo_ORG01
- **CheckBox** (1): chk_YN

### UI ↔ Dataset Bindings (17)
- `div_search.edt_FPcd.value` ↔ `ds_info.사원코드`
- `div_search.edt_useId.value` ↔ `ds_info.사원코드`
- `div_search.edt_useNm.value` ↔ `ds_info.사원코드`
- `div_detail01.Edit01.value` ↔ `ds_list.ID_USER`
- `div_detail01.Edit05.value` ↔ `ds_list.NO_EMP`
- `div_detail01.Edit04.value` ↔ `ds_list.사원명`
- `div_detail01.Edit00.value` ↔ `ds_list.IMSI_PWD`
- `div_detail01.cbo_admin.value` ↔ `ds_list.YN_ADMIN`
- `div_detail01.cbo_CA.value` ↔ `ds_list.CD_AUTHORITY`
- `div_detail01.cbo_use.value` ↔ `ds_list.YN_USE`
- `div_detail01.cbo_CA00.value` ↔ `ds_list.CD_AUTHORITY2`
- `div_detail01.cbo_CA01.value` ↔ `ds_list.CD_AUTHORITY3`
- `div_detail01.cbo_ORG.value` ↔ `ds_list.CD_ORG_AUTHORITY`
- `div_detail01.cbo_ORG00.value` ↔ `ds_list.CD_ORG_AUTHORITY2`
- `div_detail01.cbo_ORG01.value` ↔ `ds_list.CD_ORG_AUTHORITY3`
- `div_detail01.Div00.Edit00.value` ↔ `ds_list.DescPWD`
- `div_detail01.Edit02.value` ↔ `ds_list.IMSI_PWD`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 사용자ID | ID_USER |  |
| 4 | 사원번호 | NO_EMP |  |
| 5 | 사용자명 | 사원명 |  |
| 6 | 직위 | 직위코드 |  |
| 7 | 직책 | 직책코드 |  |
| 8 | 입사일자 | 입사일자 |  |
| 9 | 관리자 | YN_ADMIN |  |
| 10 | 권한그룹(대표) | AuthName |  |
| 11 | 조직권한 | AuthOrgName |  |
| 12 | 퇴직여부 | 퇴직여부 |  |
|  | 사업단 | 사업단명 |  |

### Buttons (12)
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_03`: **초기화** → `div_detail01_btn_03_onclick`
- `Button00`: **비번변경** → `div_detail01_Div00_Button00_onclick`
- `btn_FPsc00`: **중복체크** → `div_detail01_btn_FPsc00_onclick`
- `Button01`: **비번초기화** → `div_detail01_Div00_Button01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
