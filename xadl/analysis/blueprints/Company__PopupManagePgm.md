# Company\PopupManagePgm.xfdl

## API Calls (5)

**1. line 94** — callback: `fn_afterSearch`
- inDatasets: ds_input_POP=ds_input_POP
- outDatasets: ds_list=ds_output_POP

**2. line 174** — callback: `fn_afterSave`
- inDatasets: ds_input_POP=ds_list:U

**3. line 269** — callback: `fn_afterSave`
- inDatasets: ds_input_POP=ds_list:U

**4. line 376** — callback: ``
- args: `"MOD=C 레벨=1 점포코드="+fv_deptCd`
- outDatasets: ds_board=ds_output_POP

**5. line 405** — callback: `after_channelGbn`
- outDatasets: ds_channelGbn=ds_output

## DTOs (Datasets)

### `ds_board` (4 cols)

| Column | Type | Size |
|---|---|---|
| CD_PROGRAM | STRING | 10 |
| NM_PROGRAM | STRING | 256 |
| BOARD_ID | STRING | 5 |
| YN_USE | STRING | 1 |

### `ds_input_POP` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| MOD | STRING | 4 |
| 시작일자 | STRING | 16 |
| 종료일자 | STRING | 16 |
| 제목 | STRING | 200 |
| 사용유무 | STRING | 4 |
| 점포코드 | STRING | 256 |

### `ds_list` (26 cols)

| Column | Type | Size |
|---|---|---|
| NSEQNO | STRING | 20 |
| REG_CD_DEPT | STRING | 256 |
| CD_DEPT | STRING | 256 |
| TITLE | STRING | 100 |
| EXPIRY_DT_FROM | STRING | 8 |
| EXPIRY_DT_TO | STRING | 8 |
| OPEN_WIDTH | INT | 11 |
| OPEN_HEIGHT | INT | 11 |
| OPEN_TOP | INT | 11 |
| OPEN_LEFT | INT | 11 |
| BBS_NO | STRING | 10 |
| LINK_NO | STRING | 20 |
| OPEN_TYPE | STRING | 10 |
| POPUP_TYPE | STRING | 10 |
| POPUP_PATH | STRING | 200 |
| NO_SORT | INT | 11 |
| USEYN | STRING | 2 |
| CON1 | STRING | 2000 |
| CON2 | STRING | 2000 |
| CON3 | STRING | 2000 |
| CON4 | STRING | 2000 |
| CON5 | STRING | 2000 |
| CON6 | STRING | 2000 |
| CON7 | STRING | 2000 |
| CON8 | STRING | 2000 |
| CON9 | STRING | 2000 |

### `innerdataset` (8 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (31)
- `sta_dept`: 게시기간
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority00`: 제목
- `stc_02`: 15
- `stc_01`: 15
- `sta_cdAuthority01`: 사용유무
- `stc_03`: 15
- `stc_04`: 15
- `sta_dept00`: 사업단
- `stc_05`: 15
- `stc_06`: 15
- `stc_40`: 15
- `st_STitle`: 팝업리스트
- `stc_category`: 팝업종류
- `stc_title00`: 게시기간 *
- `stc_title`: 제목
- `st_STitle`: 상세정보
- `Static00`: ※ 팝업의 크기는 원본 사진의 가로크기 + 50, 세로크기 + 227 을 더해서 입력하시면 적정 크기로 출력됩니다.
- `stc_title01`: 크기
- `stc_title02`: 게시순서
- `Static01`: 가로 :
- `Static02`: 세로 :
- `stc_title04`: 닫기종류
- `stc_title05`: 사용유무
- `stc_title06`: 연결커뮤니티
- `stc_title07`: 연결게시물번호
- `stc_title03`: 사업단
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (13)
- **Edit** (6): edt_S_Title, edt_title, edt_title00, edt_width, edt_height, edt_title04
- **Combo** (6): cbo_S_YN, cbo_org, cbo_type, cbo_close, cbo_YN, cbo_rink
- **CheckBox** (1): chk_all

### Combo/Radio Options
- **cbo_S_YN** (Combo): - 전체 - | T=예 | F=아니오
- **cbo_type** (Combo): 01=내용입력
- **cbo_close** (Combo): 01=하루동안열지않기 | 02=다시열지않기 | 03=강제로계속열기
- **cbo_YN** (Combo): T=예 | F=아니오

### UI ↔ Dataset Bindings (9)
- `Div00.edt_title.value` ↔ `ds_list.TITLE`
- `Div00.edt_width.value` ↔ `ds_list.OPEN_WIDTH`
- `Div00.edt_height.value` ↔ `ds_list.OPEN_HEIGHT`
- `Div00.edt_title00.value` ↔ `ds_list.NO_SORT`
- `Div00.cbo_type.value` ↔ `ds_list.POPUP_TYPE`
- `Div00.cbo_close.value` ↔ `ds_list.OPEN_TYPE`
- `Div00.cbo_YN.value` ↔ `ds_list.USEYN`
- `Div00.edt_title04.value` ↔ `ds_list.LINK_NO`
- `Div00.cbo_rink.value` ↔ `ds_list.BBS_NO`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 제목 | TITLE |  |
| 2 | 사용
 유무 | USEYN |  |
|  | NO | (expr) |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **미리보기** → `Div00_Button00_onclick`
- `btn_01`: **편집** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (5)

- **[business]** `ds_list.rowcount == 0) return; if(!comValid.isValid(Div00)) return; var sContent` → 내용을 입력하세요
- **[business]** `btn_01.text == "취소"` → 취소 또는 저장 후 추가하세요
- **[business]** `nRowType == 2` → 저장 또는 삭제 후 이동하세요
- **[business]** `btn_01.text == "취소"` → 취소 또는 저장 후 이동하세요
- **[business]** `ds_list.rowcount == 0) return; if(!comValid.isValid(Div00)) return; var sContent` → 내용을 입력하세요
