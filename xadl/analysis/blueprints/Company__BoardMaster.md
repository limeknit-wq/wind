# Company\BoardMaster.xfdl

## API Calls (5)

**1. line 62** — callback: ``
- outDatasets: ds_bonbuCd=ds_out_bonbu

**2. line 82** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**3. line 149** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**4. line 183** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**5. line 291** — callback: `fn_afterOnload`
- args: `구분=s1`
- outDatasets: ds_syAuth=ds_output

## DTOs (Datasets)

### `ds_bonbuCd` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 100 |

### `ds_cdParent` (4 cols)

| Column | Type | Size |
|---|---|---|
| CD_PROGRAM | STRING | 15 |
| NM_PROGRAM | STRING | 100 |
| MNU | STRING | 117 |
| NO_LEVEL | BIGDECIMAL | 20 |

### `ds_cdParentSearch` (4 cols)

| Column | Type | Size |
|---|---|---|
| CD_PROGRAM | STRING | 15 |
| NM_PROGRAM | STRING | 100 |
| MNU | STRING | 117 |
| NO_LEVEL | BIGDECIMAL | 20 |

### `ds_fileCntLimit` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_fileLImit` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| cdProgramGbn | string | 32 |
| nmProgram | string | 32 |
| url | STRING | 256 |
| ynUse | STRING | 256 |

### `ds_list` (35 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | INT | 11 |
| BOARD_ID | STRING | 5 |
| BOARDNAME | STRING | 100 |
| VIEWCNT | STRING | 19 |
| USEYN | INT | 2 |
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
| ADMIN_ID | STRING | 256 |
| ADMIN_NM | STRING | 256 |
| ARTICLENUM | INT | 11 |
| VIEWTYPE | STRING | 10 |
| MAINPAGEYN | INT | 10 |
| POINTYN | INT | 10 |
| MOVIEYN | INT | 10 |
| USETYPE | STRING | 50 |
| NOWDATE | DATETIME | 23 |
| REGDATE | DATETIME | 23 |
| EDITDATE | DATETIME | 23 |
| DEPTCODE | STRING | 10 |
| MEMO | STRING | 256 |

### `ds_syAuth` (6 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 256 |
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |
| 사용여부 | STRING | 256 |

### `innerdataset` (6 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (32)
- `sta_cdParentSearch`: 조회조건
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_10`: 15
- `stc_00`: 15
- `sta_cdParentSearch00`: 사업단별
- `stc_01`: 15
- `stc_boardId`: 게시판ID
- `stc_boardName`: 게시판명
- `stc_noticeNum`: 공지사항갯수
- `stc_subjectLimit`: 게시판제목 Limit
- `stc_pageSize`: 페이지 사이즈
- `stc_boardFunc`: 기능적용
- `stc_cateId`: 카테고리아이디
- `stc_fileLImit`: 첨부파일 용량제한
- `stc_fileCntLimit`: 파일갯수제한
- `stc_viewLevel`: 읽기권한
- `stc_viewLevel00`: 쓰기권한
- `stc_viewLevel01`: 삭제권한
- `stc_viewLevel02`: 댓글권한
- `stc_viewLevel03`: 공지사항쓰기권한
- `stc_viewLevel04`: 관리자
- `Static00`: 추가기능
- `stc_cateId00`: 사용여부
- `stc_fileCntLimit00`: 소속사업단
- `Static02`: 게시판 목록
- `stc_40`: 15
- `stc_00`: 3
- `Static00`: 게시판 관리 상세
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_01`: 15

### Input Controls (27)
- **Edit** (12): edt_nmProgram, edt_boardId, edt_boardName, edt_pageSize, edt_cateId, edt_subjectLimit, edt_viewAuth, edt_writeAuth, edt_deleteAuth, edt_replyAuth, edt_noticeAuth, edt_adminAuth
- **Combo** (8): cbo_cdParent, Combo00, cbo_noticeNum, cbo_fileLImit, cbo_fileCntLimit, Combo00, Combo01, Combo02
- **CheckBox** (7): chk_reply, chk_file, chk_btnDelete, chk_move, CheckBox01, CheckBox02, CheckBox00

### Combo/Radio Options
- **cbo_noticeNum** (Combo): 없음 | 5=5 | 10=10 | 15=15 | 20=20 | 25=25 | 30=30 | 40=40 | 50=50
- **Combo00** (Combo): ::없음:: | insure=보험사 | org=조직사용
- **Combo01** (Combo): 1=사용 | 0=미사용

### UI ↔ Dataset Bindings (20)
- `div_detail.edt_boardId.value` ↔ `ds_list.BOARD_ID`
- `div_detail.edt_boardName.value` ↔ `ds_list.BOARDNAME`
- `div_detail.cbo_noticeNum.value` ↔ `ds_list.NOTICENUM`
- `div_detail.edt_pageSize.value` ↔ `ds_list.PAGESIZE`
- `div_detail.chk_reply.value` ↔ `ds_list.USEREPLY`
- `div_detail.chk_file.value` ↔ `ds_list.USEFILE`
- `div_detail.chk_btnDelete.value` ↔ `ds_list.USECATEGORY`
- `div_search.cbo_cdParent.value` ↔ `ds_input.cdProgramGbn`
- `div_detail.edt_cateId.value` ↔ `ds_list.CATEGORIES`
- `div_detail.chk_move.value` ↔ `ds_list.USEANSWER`
- `div_detail.edt_subjectLimit.value` ↔ `ds_list.SUBJECTLIMIT`
- `div_detail.cbo_fileLImit.value` ↔ `ds_list.FILEMAXLIMIT`
- `div_detail.cbo_fileCntLimit.value` ↔ `ds_list.FILEMAXNUM`
- `div_detail.edt_adminAuth.value` ↔ `ds_list.ADMIN_NM`
- `div_detail.CheckBox01.value` ↔ `ds_list.POINTYN`
- `div_detail.CheckBox02.value` ↔ `ds_list.MOVIEYN`
- `div_detail.Combo00.value` ↔ `ds_list.USETYPE`
- `div_detail.Combo01.value` ↔ `ds_list.USEYN`
- `div_detail.CheckBox00.value` ↔ `ds_list.USEMOVE`
- `div_detail.Combo02.value` ↔ `ds_list.DEPTCODE`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단 | DEPTCODE |  |
| 2 | 게시판ID | BOARD_ID |  |
| 3 | 게시판명 | BOARDNAME |  |
| 4 | 비고 | MEMO |  |
| 5 | 오늘조회 / 총조회 | VIEWCNT |  |
| 6 | 공지사항갯수 | NOTICENUM |  |
| 7 | 댓글 | USEREPLY |  |
| 8 | 파일 | USEFILE |  |
| 9 | 카테고리 | USECATEGORY |  |
| 10 | 등록일 | REGDATE |  |
|  | 번호 | SEQ |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_edit`: **수정** → `fn_edit`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_04`: **행복사** → `btn_04_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (5)

- **[business]** `!comValid.isValid(div_search)) return; fsp_clear(); fsp_addSearch("company:Board` → 수정
- **[business]** `!comValid.isValid(div_search)) return; fsp_clear(); fsp_addSearch("company:Board` → 삭제
- **[business]** `ds_list.getRowType(ds_list.rowposition) == Dataset.ROWTYPE_INSERT` → 출력
- **[business]** `ds_list.getRowType(ds_list.rowposition) == Dataset.ROWTYPE_INSERT` → 엑셀
- **[business]** `ds_list.rowcount == 0` → 복사할 행이 없습니다.
