# Insaorg\SawonCertF.xfdl

## API Calls (6)

**1. line 50** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_insureCode=ds_output

**2. line 66** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_insureCode00=ds_output

**3. line 82** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_insureCode01=ds_output

**4. line 99** — callback: `fn_afterSearch`
- args: `"isCode="+FPID`
- inDatasets: ds_input=ds_input
- outDatasets: ds_file=ds_output

**5. line 145** — callback: `fn_afterSearch_memo`
- args: `"보험사코드="+rdoVal`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**6. line 216** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_file` (22 cols)

| Column | Type | Size |
|---|---|---|
| CHK | INT | 11 |
| 일련번호 | INT | 11 |
| 보험사코드 | STRING | 10 |
| 코드분류 | STRING | 20 |
| 등록구분 | STRING | 20 |
| 명칭 | STRING | 100 |
| 파일구분 | STRING | 20 |
| 파일명 | STRING | 100 |
| 파일경로 | STRING | 500 |
| 파일사이즈 | INT | 11 |
| 파일종류 | STRING | 100 |
| 폴더 | STRING | 100 |
| 설명 | STRING | 500 |
| 등록사원코드 | STRING | 30 |
| 등록일자 | DATETIME | 23 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 23 |
| codeGbn | STRING | 20 |
| FILE_NAME | STRING | 100 |
| FILE_URL | STRING | 500 |
| FILE_SIZE | INT | 11 |
| 보험사명 | STRING | 40 |

### `ds_insureCode` (2 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |

### `ds_insureCode00` (2 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |

### `ds_insureCode01` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_list` (2 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 비고 | STRING | 256 |

## UI Components

### Labels (4)
- `stc_40`: 15
- `stc_06`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 메모

### Input Controls (3)
- **Radio** (3): rdoSonBo, rdo_format, rdoSangBo

### Buttons (13)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_03`: **파일저장** → `btn_save_onclick`
- `btn_01`: **파일첨부** → `btn_addFile2_onclick`
- `btn_02`: **파일삭제** → `btn_delFile_onclick`
- `btn_close00`: **닫기** → `btn_close_onclick`
- `btn_downFile`: **다운로드** → `btn_downFile_onclick`
- `btn_04`: **메모저장** → `fn_save`
- `btn_05`: **편집** → `btn_05_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (13)

- **[range]** `ds_list.rowposition < 0` → 선택된 양식이 없습니다.
- **[business]** `fv_viewMode` → 편집상태에서 저장이 가능합니다.
- **[required]** `bigo == fv_bigo_before && (Base.isEmpty(bigo) \|\| bigo == "<P></P>" \|\| bigo == "<` → 입력된 내용이 없습니다.
- **[range]** `nCD < 0` → 실패
- **[business]** `svcID == "Del_All"` → 삭제 되었습니다.
- **[range]** `ds_file.findRow("CHK",1) < 0` → 선택된 파일이 없습니다.
- **[business]** `ds_file.rowcount ==0` → 저장할 파일이 없습니다.
- **[range]** `ds_file.rowcount > 0 && ds_file.getCaseCount("CHK==true")<1` → 파일 선택이 되지 않았습니다.
- **[range]** `cnt > 50` → 최대 업로드 갯수는 50개 입니다.!
- **[business]** `e.errorcode == 0` → 저장 되었습니다.
- **[business]** `e.errorcode == 500` → 파일 업로드를 완료하지 못했습니다.!
- **[range]** `e.errorcode < 0` → 체크된 파일 중 이미 저장된 파일이 있습니다.
- **[business]** `e.errormsg == "Success_dwn"` → download success
