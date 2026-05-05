# Insaorg\SawonCertF_TEST.xfdl

## API Calls (6)

**1. line 47** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_insureCode=ds_output

**2. line 63** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_insureCode00=ds_output

**3. line 79** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_insureCode01=ds_output

**4. line 96** — callback: `fn_afterSearch`
- args: `"isCode="+FPID`
- inDatasets: ds_input=ds_input
- outDatasets: ds_file=ds_output

**5. line 142** — callback: `fn_afterSearch_memo`
- args: `"보험사코드="+rdoVal`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**6. line 191** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_file` (7 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | BIGDECIMAL | 256 |
| FILE_NAME | STRING | 256 |
| FILE_URL | STRING | 256 |
| FILE_SIZE | STRING | 256 |
| BINFILE | BLOB | 256 |
| CHK | STRING | 256 |
| GBN | STRING | 256 |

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

### Input Controls (4)
- **Radio** (3): rdoSonBo, rdo_format, rdoSangBo
- **TextArea** (1): TextArea00

### UI ↔ Dataset Bindings (1)
- `TextArea00.value` ↔ `ds_list.비고`

### Buttons (12)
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
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (10)

- **[range]** `nCD < 0` → 실패
- **[business]** `svcID == "Del_All"` → 삭제 되었습니다.
- **[business]** `svcID == "Del_All"` → FILE/multi_filedelete_FCinsa.jsp?cmpNam=
- **[business]** `ds_file.rowcount ==0` → 저장할 파일이 없습니다.
- **[range]** `ds_file.rowcount > 0 && ds_file.getCaseCount("CHK==true")<1` → 파일 선택이 되지 않았습니다.
- **[range]** `cnt > 50` → 최대 업로드 갯수는 50개 입니다.!
- **[business]** `e.errorcode == 0` → 저장 되었습니다.
- **[business]** `e.errorcode == 500` → 파일 업로드를 완료하지 못했습니다.!
- **[range]** `e.errorcode < 0` → 체크된 파일 중 이미 저장된 파일이 있습니다.
- **[business]** `e.errormsg == "Success_dwn"` → download success
