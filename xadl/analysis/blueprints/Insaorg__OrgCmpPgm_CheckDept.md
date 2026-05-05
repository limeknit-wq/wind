# Insaorg\OrgCmpPgm_CheckDept.xfdl

## API Calls (5)

**1. line 107** — callback: `fn_afterSearch`
- args: `MOD=OrgCmpPgm_CheckDept`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 184** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 218** — callback: `fn_afterSaveFile`
- args: `"점포코드="+fv_sCdDept+" 등록사원코드="+gv_userId`
- inDatasets: ds_input=ds_file:U

**4. line 237** — callback: `fn_afterSearchDept`
- outDatasets: ds_dept=ds_output

**5. line 470** — callback: `fn_afterSearchFile`
- args: `MOD=s`
- inDatasets: ds_input=ds_input
- outDatasets: ds_file=ds_output

## DTOs (Datasets)

### `ds_dept` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_file` (6 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | BIGDECIMAL | 256 |
| FILE_NAME | STRING | 256 |
| FILE_URL | STRING | 256 |
| FILE_SIZE | STRING | 256 |
| BINFILE | BLOB | 256 |
| CHK | STRING | 256 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 255 |
| 주소 | STRING | 256 |

### `ds_list` (11 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 점검자 | STRING | 256 |
| 기타점검자 | STRING | 256 |
| 실사시작일 | STRING | 256 |
| 실사종료일 | STRING | 256 |
| 점검방법 | STRING | 256 |
| 점검내용 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 등록사원코드 | STRING | 256 |

## UI Components

### Labels (16)
- `stc_40`: 15
- `st_STitle`: 점포 점검 현황
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 5
- `stc_35`: 10
- `stc_00`: 15
- `stc_01`: 10
- `stc_02`: 15
- `sta_cdAuthority02`: 주소
- `stc_02`: 15
- `st_STitle00`: 첨부
- `stc_fileInfo`: * 첨부파일은 <b v='true'><fc v='red'>100M</fc></b> 까지 업로드 할수 있습니다.
- `stc_01`: 3

### Input Controls (1)
- **Edit** (1): edt_address

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 기타점검자 | 기타점검자 |  |
| 2 | 점검일자 | 실사시작일 |  |
| 2 | 시작일 | 실사시작일 |  |
| 3 | 종료일 | 실사종료일 |  |
| 4 | 점검점포 |  |  |
| 6 | 점검방법 | 점검방법 |  |
| 7 | 점검내용 | 점검내용 |  |
| 8 | 주소지 |  |  |
| 8 | 우편번호 |  |  |
| 10 | 주소 | 주소 |  |
|  | 점검자 | 점검자 |  |

### Buttons (11)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_add`: **행추가** → `fn_new`
- `btn_del`: **행삭제** → `btn_del_onclick`
- `btn_addFile`: **파일첨부** → `btn_addFile_onclick`
- `btn_delFile`: **파일삭제** → `btn_delFile_onclick`
- `btn_downFile`: **다운로드** → `btn_downFile_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
