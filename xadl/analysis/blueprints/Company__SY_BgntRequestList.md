# Company\SY_BgntRequestList.xfdl

## API Calls (6)

**1. line 69** — callback: `fn_afterSyBgntWeeklyReport_user`
- outDatasets: ds_SyBgntWeeklyReport_user=ds_SyBgntWeeklyReport_user

**2. line 91** — callback: `fn_afteradmin`
- outDatasets: ds_sawon=ds_sawon

**3. line 114** — callback: `readCheck`
- inDatasets: ds_input=ds_check
- outDatasets: ds_idx=ds_output

**4. line 141** — callback: ``
- args: `"BOARD_ID="+fv_boardId+" BOARD_IDX="+sIdx+" NO_EMP="+gv_userId`

**5. line 158** — callback: `fn_afterSearchBoardInfo`
- args: `"BOARD_ID="+fv_boardId`
- outDatasets: ds_boardInfo=ds_output_boardinfo

**6. line 195** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_SyBgntWeeklyReport_user` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |

### `ds_boardInfo` (25 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | INT | 11 |
| BOARD_ID | STRING | 5 |
| BOARDNAME | STRING | 100 |
| ADMIN_ID | STRING | 256 |
| VIEWCNT | STRING | 19 |
| SUBJECTLIMIT | INT | 11 |
| AUTHORLIMIT | INT | 11 |
| NOTICENUM | INT | 11 |
| PAGESIZE | INT | 11 |
| USEREPLY | INT | 11 |
| USEFILE | INT | 11 |
| USEMOVE | INT | 11 |
| FILEMAXLIMIT | INT | 11 |
| FILEMAXNUM | INT | 11 |
| USECATEGORY | INT | 11 |
| CATEGORIES | STRING | 10 |
| VIEWLEVEL | STRING | 100 |
| WRITELEVEL | STRING | 100 |
| REPLYLEVEL | STRING | 100 |
| DELETELEVEL | STRING | 100 |
| NOTICEWRITELEVEL | STRING | 100 |
| ARTICLENUM | INT | 11 |
| NOWDATE | DATETIME | 23 |
| REGDATE | DATETIME | 23 |
| EDITDATE | DATETIME | 23 |

### `ds_check` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| BOARD_ID | STRING | 256 |
| BOARD_IDX | STRING | 256 |
| NO_EMP | STRING | 256 |
| BOARD_TABLE | STRING | 256 |

### `ds_icon` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_idx` (1 cols)

| Column | Type | Size |
|---|---|---|
| IDX | STRING | 256 |

### `ds_input` (11 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| SEARCH_FIELD | STRING | 256 |
| SEARCH_TEXT | STRING | 256 |
| CATEGORY | STRING | 256 |
| BOARD_TABLE | STRING | 256 |
| BOARD_ID | STRING | 256 |
| NOTICENUM | INT | 256 |
| DATE_S | STRING | 256 |
| DATE_E | STRING | 256 |
| IS_ME | STRING | 256 |
| EMP_REQUEST | STRING | 256 |
| EMP_DEV | STRING | 256 |

### `ds_keydown` (1 cols)

| Column | Type | Size |
|---|---|---|
| SEARCH_TEXT | STRING | 256 |

### `ds_list` (22 cols)

| Column | Type | Size |
|---|---|---|
| IDX | BIGDECIMAL | 20 |
| CATEGORY | STRING | 10 |
| USENOTICE | INT | 11 |
| NOTICEFROM | STRING | 8 |
| NOTICETO | STRING | 8 |
| USEIMPORTANT | INT | 11 |
| NO_EMP | STRING | 10 |
| NM_KORNAME | STRING | 40 |
| TITLE | STRING | 100 |
| REPLYCOUNT | INT | 11 |
| READCOUNT | INT | 11 |
| FILECOUNT | STRING | 100 |
| MOVEGBN | STRING | 256 |
| VOTE | INT | 11 |
| DELYN | INT | 11 |
| BO_NEW_TYPE | STRING | 256 |
| BO_IMP_TYPE | STRING | 256 |
| BO_NOTICE_TYPE | STRING | 256 |
| MOVIEURL | STRING | 256 |
| Bbground | STRING | 256 |
| Bfont | STRING | 256 |
| Bpadding | STRING | 256 |

### `ds_page` (2 cols)

| Column | Type | Size |
|---|---|---|
| idx | STRING | 256 |
| flag | STRING | 256 |

### `ds_readuser` (4 cols)

| Column | Type | Size |
|---|---|---|
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |
| 조직명 | STRING | 256 |
| 조회날짜 | STRING | 256 |

### `ds_sawon` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_searchField` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_status` (2 cols)

| Column | Type | Size |
|---|---|---|
| ID | STRING | 256 |
| DATA | STRING | 256 |

### `ds_tab` (2 cols)

| Column | Type | Size |
|---|---|---|
| ObjID | STRING | 256 |
| ObjName | STRING | 256 |

### `ds_txt_Nm_Search` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

## UI Components

### Labels (22)
- `stc_40`: 15
- `Static02`: 게시판 목록
- `stc_00`: 3
- `stc_16`: 8
- `sta_cdParentSearch`: 상태
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_10`: 15
- `stc_00`: 15
- `stc_03`: 15
- `sta_SEQNO_VIEW`: 요청일자
- `stc_05`: 15
- `stc_06`: 15
- `stc_07`: 15
- `sta_ds_SyBgntWeeklyReport_user`: 본사직원
- `stc_08`: 15
- `sta_cdParentSearch01`: 개발자
- `stc_11`: 15
- `stc_01`: 15
- `stc_00`: 3
- `sta_gridListCnt`: [<b v='true'>1 / 1</b> Page]

### Input Controls (4)
- **Combo** (3): cbo_searchField, combo_SyBgntWeeklyReport_user, cbo_searchField_dev
- **CheckBox** (1): CHK_IS_ME

### UI ↔ Dataset Bindings (3)
- `div_search.cbo_searchField.value` ↔ `ds_input.SEARCH_FIELD`
- `div_search.combo_SyBgntWeeklyReport_user.value` ↔ `ds_input.EMP_REQUEST`
- `div_search.cbo_searchField_dev.value` ↔ `ds_input.EMP_DEV`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | expr:fn_getGridFileIcon(1) | FILECOUNT |  |
| 2 | expr:fn_getGridViewIcon(-1) | (expr) |  |
| 3 | 제목 | BO_NEW_TYPE |  |
| 7 | 조회수 | READCOUNT |  |
| 8 | 등록자 | NM_KORNAME |  |
| 9 | 등록일 | REGDATE |  |
| 10 | 접수인 | REP_NOEMP |  |
| 11 | 진행상태 | REP_STATUS |  |
|  | 번호 | IDX |  |

### Buttons (16)
- `btn_no1`: **1**
- `btn_no2`: **2**
- `btn_no3`: **3**
- `btn_no4`: **4**
- `btn_no5`: **5**
- `btn_no6`: **6**
- `btn_no7`: **7**
- `btn_no8`: **8**
- `btn_no9`: **9**
- `btn_no10`: **10**
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_edit`: **신규** → `fn_edit`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[business]** `` → 삭제
- **[business]** `` → 출력
- **[business]** `` → 엑셀
