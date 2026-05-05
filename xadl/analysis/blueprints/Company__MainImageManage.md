# Company\MainImageManage.xfdl

## API Calls (2)

**1. line 45** — callback: `fn_afterSearch`
- outDatasets: ds_list=ds_output

**2. line 133** — callback: `fn_callback_db`
- args: `구분=IU`
- inDatasets: ds_input=ds_list00

## DTOs (Datasets)

### `ds_delete` (1 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | INT | 11 |

### `ds_list` (10 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | INT | 11 |
| 제목 | STRING | 200 |
| 순서 | INT | 11 |
| 게시시작일자 | STRING | 10 |
| 게시종료일자 | STRING | 10 |
| 이미지경로 | STRING | 200 |
| 비고 | STRING | 200 |
| 파일명 | STRING | 256 |
| 파일사이즈 | STRING | 256 |
| 폴더 | STRING | 256 |

### `ds_list00` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 일련번호 | INT | 11 |
| 제목 | STRING | 200 |
| 순서 | INT | 11 |
| 게시시작일자 | STRING | 10 |
| 게시종료일자 | STRING | 10 |
| 이미지경로 | STRING | 200 |
| 비고 | STRING | 200 |
| 파일명 | STRING | 256 |
| 파일사이즈 | STRING | 256 |
| 폴더 | STRING | 256 |

## UI Components

### Labels (11)
- `stc_06`: 3
- `stc_goodsImg`: 사진업로드
- `stc_cdProgram03`: 순서
- `stc_cdProgram`: 제목
- `stc_cdParent00`: 비고
- `stc_cdParent03`: 게시기간
- `Static00`: ~
- `st_Top01`: 메인이미지관리
- `stc_06`: 3
- `stc_03`: 15
- `stc_10`: 12

### Input Controls (6)
- **Edit** (3): Edit00, edt_Cnm_sawon02, edt_Cnm_sawon02
- **MaskEdit** (1): mae_03
- **Calendar** (2): Cal_sDate, Cal_eDate

### UI ↔ Dataset Bindings (5)
- `Div00.edt_Cnm_sawon02.value` ↔ `ds_list.제목`
- `Div00.mae_03.value` ↔ `ds_list.순서`
- `Div00.Cal_sDate.value` ↔ `ds_list.게시시작일자`
- `Div00.Cal_eDate.value` ↔ `ds_list.게시종료일자`
- `Div00.Edit00.value` ↔ `ds_list.비고`

### Grid Columns

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 순서 | 순서 |  |
| 2 | 게시시작일자 | 게시시작일자 |  |
| 3 | 게시종료일자 | 게시종료일자 |  |
| 4 | 비고 | 비고 |  |
|  | 제목 | 제목 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (9)

- **[business]** `ds_list00.rowcount == 0` → 삭제할 서류를 선택하세요.
- **[business]** `!Div00.edt_Cnm_sawon02.value` → 제목을 입력하세요 !
- **[business]** `!Div00.FileUpload001.value` → 업로드할 파일을 입력하세요 !
- **[range]** `nErrorCode < 0` → 업로드 실패 :
- **[range]** `nErrorCode < 0` → 삭제 실패 :
- **[range]** `nErrorCode < 0` → 삭제 실패 :
- **[range]** `nErrorCode < 0 ) alert(" 삭제 실패 : " + strErrorMsg` → 메인홍보화면 이미지 삭제 완료
- **[business]** `ds_list00.rowcount == 0` → 신규버튼 클릭 후 이미지를 추가하세요.
- **[business]** `e.datasets == null` → 업로드 실패
