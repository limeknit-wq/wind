# Company\SysLoginUserList.xfdl

## API Calls (6)

**1. line 137** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input

**2. line 155** — callback: `fn_afterSearch`
- args: `cdProgramGbn= nmProgram= url= ynUse=1`
- outDatasets: ds_mnu_tree=ds_output

**3. line 219** — callback: `fn_afterSave`

**4. line 365** — callback: `fn_afterSearchOrg`
- args: `구분=A`
- outDatasets: ds_org=ds_output

**5. line 383** — callback: ``
- args: `구분=s1 구분2=s2`
- outDatasets: ds_syAuth=ds_output", ds_orgAuth=ds_output2

**6. line 460** — callback: `fn_afterSearch`
- args: `"메뉴코드="+cd_program`
- outDatasets: ds_mnu_list=ds_output3

## DTOs (Datasets)

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 20 |
| 사원코드 | STRING | 20 |
| 사원명 | STRING | 60 |
| 시작일 | STRING | 10 |
| 종료일 | STRING | 10 |
| 본사제외 | STRING | 1 |

### `ds_list` (13 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 직책 | STRING | 256 |
| 권한명 | STRING | 256 |
| 조직권한명 | STRING | 256 |
| 접속일시 | DATETIME | 256 |
| IP | STRING | 256 |
| MAC | STRING | 256 |

### `ds_mnu_list` (9 cols)

| Column | Type | Size |
|---|---|---|
| 메뉴명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 권한명 | STRING | 256 |
| 사용여부 | STRING | 1 |
| 저장 | STRING | 1 |
| 조회 | STRING | 1 |
| 신규 | STRING | 1 |
| 삭제 | STRING | 1 |

### `ds_mnu_tree` (62 cols)

| Column | Type | Size |
|---|---|---|
| CD_PROGRAM | STRING | 15 |
| NM_PROGRAM | STRING | 100 |
| CD_PARENT | STRING | 15 |
| NO_LEVEL | BIGDECIMAL | 20 |
| BOARD_ID | STRING | 256 |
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
| MENU_IDX | INT | 256 |
| MENU_BO_IDX | INT | 256 |
| MENU_BOLD | STRING | 1 |
| MENU_BOLD_COLOR | STRING | 50 |
| REG_NOEMP | STRING | 10 |
| REG_DATE | DATETIME | 23 |
| EDT_DATE | DATETIME | 23 |

### `ds_mnu_user` (12 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |
| 권한명 | STRING | 256 |
| 조직권한명 | STRING | 256 |
| 메뉴명 | STRING | 256 |
| 메뉴코드 | STRING | 256 |
| 접속일시 | STRING | 256 |

### `ds_org` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_pass_change_log` (27 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 사업단 | STRING | 10 |
| 사업단명 | STRING | 80 |
| 본부 | STRING | 10 |
| 본부명 | STRING | 80 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 80 |
| 센터 | STRING | 10 |
| 센터명 | STRING | 80 |
| 팀 | STRING | 10 |
| 팀명 | STRING | 80 |
| 직책코드 | STRING | 10 |
| 직책명 | STRING | 100 |
| 직급코드_new | STRING | 10 |
| 직급명_new | STRING | 100 |
| 직책코드_new | STRING | 10 |
| 직책명_new | STRING | 50 |
| 권한코드 | STRING | 10 |
| 권한명 | STRING | 50 |
| 조직권한코드 | STRING | 10 |
| 조직권한명 | STRING | 40 |
| 조직권한레벨 | STRING | 11 |
| 변경일시 | STRING | 20 |
| IP | STRING | 30 |
| 변경구분 | STRING | 50 |
| 접속시도횟수 | STRING | 11 |

### `ds_tab4_combo` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_tab4_list` (7 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | INT | 10 |
| 메뉴버전 | BIGDECIMAL | 20 |
| 사용여부 | STRING | 10 |
| 알림메시지 | STRING | 200 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | STRING | 50 |
| 등록사원명 | STRING | 256 |

### `ds_tab5_list` (11 cols)

| Column | Type | Size |
|---|---|---|
| 사원명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 로그인상태 | STRING | 256 |
| 로그인시간 | STRING | 256 |
| 자동로그인 | STRING | 256 |
| 모델명 | STRING | 256 |
| 플랫폼 | STRING | 256 |
| 버전 | STRING | 256 |

## UI Components

### Labels (23)
- `stc_00`: 3
- `stc_40`: 15
- `stc_09`: 20
- `stc_04`: 10
- `sta_FP`: 사원번호
- `stc_05`: 15
- `stc_03`: 15
- `sta_FP01`: 사용자명
- `sta_dept01`: 조직
- `stc_11`: 20
- `stc_15`: 5
- `stc_12`: 10
- `stc_13`: 15
- `stc_00`: 15
- `sta_FP00`: 조회기간
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_01`: 5
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 변경 당시 기준 정보입니다.

### Input Controls (3)
- **Edit** (2): edt_FPcd, edt_useNm
- **CheckBox** (1): CheckBox00

### UI ↔ Dataset Bindings (59)
- `div_search.edt_FPcd.value` ↔ `ds_info.사원코드`
- `div_search.edt_useNm.value` ↔ `ds_info.사원코드`
- `edt_cdProgram.value` ↔ `ds_list.CD_PROGRAM`
- `cbo_cdParent.value` ↔ `ds_list.CD_PARENT`
- `cbo_cdProgramGbn.value` ↔ `ds_list.CD_PROGRAMGBN`
- `edt_nmProgram.value` ↔ `ds_list.NM_PROGRAM`
- `edt_noLevel.value` ↔ `ds_list.NO_LEVEL`
- `edt_url.value` ↔ `ds_list.URL`
- `chk_ynUse.value` ↔ `ds_list.YN_USE`
- `edt_btn01Nm.value` ↔ `ds_list.BTN_NAM_01`
- `chk_btnYn01.value` ↔ `ds_list.BTN_YN_01`
- `edt_btn02Nm.value` ↔ `ds_list.BTN_NAM_02`
- `chk_btnYn02.value` ↔ `ds_list.BTN_YN_02`
- `edt_btn03Nm.value` ↔ `ds_list.BTN_NAM_03`
- `chk_btnYn03.value` ↔ `ds_list.BTN_YN_03`
- `edt_btn04Nm.value` ↔ `ds_list.BTN_NAM_04`
- `chk_btnYn04.value` ↔ `ds_list.BTN_YN_04`
- `edt_btn05Nm.value` ↔ `ds_list.BTN_NAM_05`
- `chk_btnYn05.value` ↔ `ds_list.BTN_YN_05`
- `edt_btn06Nm.value` ↔ `ds_list.BTN_NAM_06`
- `chk_btnYn06.value` ↔ `ds_list.BTN_YN_06`
- `edt_btn07Nm.value` ↔ `ds_list.BTN_NAM_07`
- `chk_btnYn07.value` ↔ `ds_list.BTN_YN_07`
- `edt_btn08Nm.value` ↔ `ds_list.BTN_NAM_08`
- `chk_btnYn08.value` ↔ `ds_list.BTN_YN_08`
- `edt_btn09Nm.value` ↔ `ds_list.BTN_NAM_09`
- `chk_btnYn09.value` ↔ `ds_list.BTN_YN_09`
- `edt_btn10Nm.value` ↔ `ds_list.BTN_NAM_10`
- `chk_btnYn10.value` ↔ `ds_list.BTN_YN_10`
- `edt_btn11Nm.value` ↔ `ds_list.BTN_NAM_11`
- _... and 29 more_

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 사업단 | 사업단명 |  |
| 3 | 본부 | 본부명 |  |
| 4 | 지점 | 지점명 |  |
| 5 | 센터 | 센터명 |  |
| 6 | 팀 | 팀명 |  |
| 7 | 직책 | 직책명 |  |
| 8 | 권한명 | 권한명 |  |
| 9 | 조직권한명 | 조직권한명 |  |
| 10 | 변경일시 | 변경일시 |  |
| 11 | IP | IP |  |
| 12 | 변경구분 | 변경구분 |  |
| 13 | 접속시도횟수 | 접속시도횟수 |  |
|  | 프로그램명 | 사원코드 |  |
|  | 사원코드 | 사원코드 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원코드 |  |
| 1 | 본부 | 사원코드 |  |
| 1 | 사원코드 | 사원코드 |  |
| 1 | 메뉴버전 | 사원코드 |  |
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사업단 | 본부명 |  |
| 2 | 지점 | 본부명 |  |
| 2 | 사원명 | 본부명 |  |
| 2 | 사용여부 | 본부명 |  |
| 2 | 본부명 | 본부명 |  |
| 3 | 본부 | 지사명 |  |
| 3 | 사원코드 | 지사명 |  |
| 3 | 사업단 | 지사명 |  |
| 3 | 알림메시지 | 지사명 |  |
| 3 | 지사명 | 지사명 |  |
| 4 | 지점 | 지점명 |  |
| 4 | 사원명 | 지점명 |  |
| 4 | 권한명 | 지점명 |  |
| 4 | 등록사원명 | 지점명 |  |
| 4 | 지점명 | 지점명 |  |
| 5 | 센터 | 로그인상태 |  |
| 5 | 직책 | 로그인상태 |  |
| 5 | 사용여부 | 로그인상태 |  |
| 5 | 사원코드 | 로그인상태 |  |
| 5 | 로그인상태 | 로그인상태 |  |
| 6 | 팀 | 로그인시간 |  |
| 6 | 권한명 | 로그인시간 |  |
| 6 | 신규 | 로그인시간 |  |
| 6 | 등록일자 | 로그인시간 |  |
| 6 | 로그인시간 | 로그인시간 |  |
| 7 | 직책 | 모델명 |  |
| 7 | 조직권한명 | 모델명 |  |
| 7 | 조회 | 모델명 |  |
| 7 | 모델명 | 모델명 |  |
| 8 | 권한명 | 플랫폼 |  |
| 8 | 메뉴명 | 플랫폼 |  |
| 8 | 저장 | 플랫폼 |  |
| 8 | 플랫폼 | 플랫폼 |  |
| 9 | 조직권한 | 버전 |  |
| 9 | 메뉴코드 | 버전 |  |
| 9 | 삭제 | 버전 |  |
| 9 | 버전 | 버전 |  |
| 10 | 접속일시 | BTN_NAM_01 |  |
| 10 | 접속일시 | BTN_NAM_01 |  |
| 10 | 버튼명1 | BTN_NAM_01 |  |
| 11 | IP | BTN_YN_01 |  |
| 11 | 버튼사용1 | BTN_YN_01 |  |
| 12 | MAC | BTN_NAM_02 |  |
| 12 | 버튼명2 | BTN_NAM_02 |  |
| 13 | 버튼사용2 | BTN_YN_02 |  |
| 14 | 버튼명3 | BTN_NAM_03 |  |
| 15 | 버튼사용3 | BTN_YN_03 |  |
| 16 | 버튼명4 | BTN_NAM_04 |  |
| 17 | 버튼사용4 | BTN_YN_04 |  |
| 18 | 버튼명5 | BTN_NAM_05 |  |
| 19 | 버튼사용5 | BTN_YN_05 |  |
| 20 | 버튼명6 | BTN_NAM_06 |  |
| 21 | 버튼사용6 | BTN_YN_06 |  |
| 22 | 버튼명7 | BTN_NAM_07 |  |
| 23 | 버튼사용7 | BTN_YN_07 |  |
| 24 | 버튼명8 | BTN_NAM_08 |  |
| 25 | 버튼사용8 | BTN_YN_08 |  |
| 26 | 버튼명9 | BTN_NAM_09 |  |
| 27 | 버튼사용9 | BTN_YN_09 |  |
| 28 | 버튼명10 | BTN_NAM_10 |  |
| 29 | 버튼사용10 | BTN_YN_10 |  |
| 30 | 버튼명11 | BTN_NAM_11 |  |
| 31 | 버튼사용11 | BTN_YN_11 |  |
| 32 | 버튼명12 | BTN_NAM_12 |  |
| 33 | 버튼사용12 | BTN_YN_12 |  |
| 34 | 버튼명13 | BTN_NAM_13 |  |
| 35 | 버튼사용13 | BTN_YN_13 |  |
| 36 | 버튼명14 | BTN_NAM_14 |  |
| 37 | 버튼사용14 | BTN_YN_14 |  |
| 38 | 버튼명15 | BTN_NAM_15 |  |
| 39 | 버튼사용15 | BTN_YN_15 |  |
| 40 | 버튼명16 | BTN_NAM_16 |  |
| 41 | 버튼사용16 | BTN_YN_16 |  |
| 42 | 버튼명17 | BTN_NAM_17 |  |
| 43 | 버튼사용17 | BTN_YN_17 |  |
| 44 | 버튼명18 | BTN_NAM_18 |  |
| 45 | 버튼사용18 | BTN_YN_18 |  |
| 46 | 버튼명19 | BTN_NAM_19 |  |
| 47 | 버튼사용19 | BTN_YN_19 |  |
| 48 | 버튼명20 | BTN_NAM_20 |  |
| 49 | 버튼사용20 | BTN_YN_20 |  |
|  | 사원코드 | 사원명 |  |
|  | 사업단 | 사원명 |  |
|  | 메뉴명 | 사원명 |  |
|  | 일련번호 | 사원명 |  |
|  | 사원명 | 사원명 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btnA_01`: **행추가** → `btnA_01_onclick`
- `btnA_02`: **행삭제** → `Tab00_tabpage4_btnA_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
