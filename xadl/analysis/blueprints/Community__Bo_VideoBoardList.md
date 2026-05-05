# Community\Bo_VideoBoardList.xfdl

## API Calls (8)

**1. line 73** — callback: `readCheck`
- inDatasets: ds_input=ds_check
- outDatasets: ds_idx=ds_output

**2. line 95** — callback: ``
- inDatasets: ds_input=ds_check
- outDatasets: ds_readuser=ds_output

**3. line 123** — callback: ``
- args: `"BOARD_ID="+fv_boardId+" BOARD_IDX="+sIdx+" NO_EMP="+gv_userId`

**4. line 142** — callback: `fn_afterSearchBoardInfo`
- args: `"BOARD_ID="+fv_boardId`
- outDatasets: ds_boardInfo=ds_output_boardinfo

**5. line 189** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**6. line 261** — callback: `fn_afterSave`
- args: `"BOARD_TABLE="+fv_boardPreFix+sBoardId`
- inDatasets: ds_input=ds_detail:U

**7. line 711** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_detail=ds_output, ds_video=ds_video, ds_file=ds_file

**8. line 721** — callback: ``

## DTOs (Datasets)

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

### `ds_detail` (35 cols)

| Column | Type | Size |
|---|---|---|
| IDX | BIGDECIMAL | 20 |
| ParentIDX | BIGDECIMAL | 20 |
| ParentSEQ | INT | 11 |
| ParentLVL | INT | 11 |
| CATEGORY | STRING | 10 |
| USENOTICE | INT | 11 |
| NOTICEFROM | STRING | 8 |
| NOTICETO | STRING | 8 |
| USEIMPORTANT | INT | 11 |
| NO_EMP | STRING | 10 |
| 사원코드 | STRING | 10 |
| NM_KORNAME | STRING | 40 |
| TITLE | STRING | 100 |
| CONTENTS | STRING | 10000 |
| MOVEGBN | INT | 11 |
| SND_BOARDID | STRING | 100 |
| READLEVEL | STRING | 300 |
| ORGREAD | STRING | 300 |
| READNAME | STRING | 40 |
| REPLYCOUNT | INT | 11 |
| READCOUNT | INT | 11 |
| FILECOUNT | INT | 11 |
| GSEQ | INT | 11 |
| VOTE | INT | 11 |
| DELYN | INT | 11 |
| IP_REG | STRING | 100 |
| REGDATE | DATETIME | 23 |
| IP_EDIT | STRING | 100 |
| EDITDATE | DATETIME | 23 |
| EDIT_NO_EMP | STRING | 10 |
| URL | STRING | 200 |
| ORG_IDX | BIGDECIMAL | 20 |
| FILEDOWNYN | INT | 11 |
| 소속조직명 | STRING | 405 |
| 전화번호 | STRING | 1 |

### `ds_file` (8 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| SEQ | BIGDECIMAL | 256 |
| BOARD_ID | STRING | 256 |
| IDX | BIGDECIMAL | 256 |
| FILE_NAME | STRING | 256 |
| FILE_URL | STRING | 256 |
| FILE_SIZE | BIGDECIMAL | 256 |
| BINFILE | BLOB | 256 |
| CHK | STRING | 256 |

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
| IDX | STRING | 256 |

### `ds_list` (17 cols)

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
| FILECOUNT | INT | 11 |
| MOVEGBN | STRING | 256 |
| VOTE | INT | 11 |
| DELYN | INT | 11 |
| BO_TYPE | STRING | 256 |
| MOVIEURL | STRING | 256 |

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

### `ds_size` (10 cols)

| Column | Type | Size |
|---|---|---|
| col0 | INT | 256 |
| col1 | INT | 256 |
| col2 | INT | 256 |
| col3 | INT | 256 |
| col4 | INT | 256 |
| col5 | INT | 256 |
| col6 | INT | 256 |
| col7 | INT | 256 |
| col8 | STRING | 256 |
| col9 | STRING | 256 |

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

### `ds_video` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| TITLE | STRING | 256 |
| URL | STRING | 256 |

## UI Components

### Labels (18)
- `stc_40`: 15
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
- `stc_00`: 3
- `sta_gridListCnt`: [<b v='true'>1 / 1</b> Page]
- `Static02`: 게시글 리스트
- `stc_00`: 3
- `sta_gridListCnt`: [<b v='true'>1 / 1</b> Page]
- `stc_16`: 8

### Input Controls (3)
- **Edit** (1): edt_nmProgram
- **Combo** (2): cbo_searchField, cbo_category

### UI ↔ Dataset Bindings (3)
- `div_search.cbo_searchField.value` ↔ `ds_input.SEARCH_FIELD`
- `div_search.edt_nmProgram.value` ↔ `ds_input.SEARCH_TEXT`
- `div_search.cbo_category.value` ↔ `ds_input.CATEGORY`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | expr:fn_getGridFileIcon(1) | FILECOUNT |  |
| 2 | expr:fn_getGridViewIcon(-1) | (expr) |  |
| 3 | 제목 | TITLE |  |
| 4 | 조회수 | READCOUNT |  |
| 5 | 등록자 | NM_KORNAME |  |
| 6 | 등록일 | REGDATE |  |
|  | 번호 | IDX |  |

### Buttons (19)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_edit`: **신규** → `fn_edit`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **+** → `btn_01_onclick`
- `btn_modify`: **수정** → `btn_modify_onclick`
- `btn_list`: **목록** → `Div02_btn_list_onclick`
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

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[range]** `ds_check.rowcount < 1` → 삭제
- **[range]** `ds_check.rowcount < 1` → 출력
- **[range]** `ds_check.rowcount < 1` → 엑셀
