# Community\Bo_BoardList.xfdl

## API Calls (4)

**1. line 140** — callback: `readCheck`
- inDatasets: ds_input=ds_check
- outDatasets: ds_idx=ds_output

**2. line 166** — callback: ``
- args: `"BOARD_ID="+fv_boardId+" BOARD_IDX="+sIdx+" NO_EMP="+gv_userId`

**3. line 184** — callback: `fn_afterSearchBoardInfo`
- args: `"BOARD_ID="+fv_boardId`
- outDatasets: ds_boardInfo=ds_output_boardinfo

**4. line 248** — callback: `fn_afterSearch`
- args: `"조직권한코드="+fv_OrgAuthCode`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_board_list

## DTOs (Datasets)

### `ds_boardInfo` (28 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | INT | 11 |
| BOARD_ID | STRING | 10 |
| BOARDNAME | STRING | 100 |
| ADMIN_ID | STRING | 256 |
| VIEWCNT | STRING | 19 |
| SUBJECTLIMIT | INT | 11 |
| AUTHORLIMIT | INT | 11 |
| NOTICENUM | INT | 11 |
| PAGESIZE | INT | 11 |
| USEREPLY | INT | 11 |
| USEANSWER | INT | 11 |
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
| USE_DEPT | INT | 11 |
| USETYPE | STRING | 50 |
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

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| SEARCH_FIELD | STRING | 256 |
| SEARCH_TEXT | STRING | 256 |
| CATEGORY | STRING | 256 |
| BOARD_TABLE | STRING | 256 |
| BOARD_ID | STRING | 256 |
| NOTICENUM | INT | 256 |
| INSURE | STRING | 256 |

### `ds_list` (24 cols)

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
| 지점명 | STRING | 256 |
| EDITDATE | STRING | 256 |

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

### `ds_searchField` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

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

### Labels (20)
- `stc_40`: 15
- `Static02`: 게시판이름
- `stc_00`: 3
- `stc_16`: 8
- `sta_cdParentSearch`: 검색필드
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_10`: 15
- `stc_00`: 15
- `sta_cdParentSearch00`: 검색어
- `stc_01`: 15
- `sta_category`: 카테고리
- `stc_02`: 15
- `stc_03`: 15
- `sta_insure`: 보험사
- `stc_04`: 15
- `stc_05`: 15
- `stc_00`: 3
- `sta_gridListCnt`: [<b v='true'>1 / 1</b> Page]

### Input Controls (4)
- **Edit** (1): edt_nmProgram
- **Combo** (3): cbo_searchField, cbo_category, cbo_insure

### UI ↔ Dataset Bindings (4)
- `div_search.cbo_searchField.value` ↔ `ds_input.SEARCH_FIELD`
- `div_search.edt_nmProgram.value` ↔ `ds_input.SEARCH_TEXT`
- `div_search.cbo_category.value` ↔ `ds_input.CATEGORY`
- `div_search.cbo_insure.value` ↔ `ds_input.INSURE`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 |  | FILECOUNT |  |
| 2 | expr:fn_getGridViewIcon(-1) | (expr) |  |
| 3 |  | BO_NEW_TYPE |  |
| 4 |  | BO_IMP_TYPE |  |
| 5 | 제목 | TITLE |  |
| 6 | 조회수 | READCOUNT |  |
| 7 | 수정자 | 수정자명 |  |
| 8 | 수정일 | EDITDATE |  |
| 9 | 등록자 | NM_KORNAME |  |
| 10 | 등록일 | REGDATE |  |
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

## Validations (4)

- **[business]** `comSys.transNullToEmpty(div_search.edt_nmProgram.value)!=""` → 검색필드를 선택하세요 !!
- **[business]** `fv_boardId == '00038'` → 삭제
- **[business]** `fv_boardId == '00038'` → 출력
- **[business]** `Div00.visible == false` → 엑셀
