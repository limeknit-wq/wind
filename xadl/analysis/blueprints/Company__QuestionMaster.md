# Company\QuestionMaster.xfdl

## API Calls (2)

**1. line 120** — callback: `fn_afterSave`
- args: `"GBN="+sGbn`

**2. line 368** — callback: `fn_afterSearch`
- inDatasets: ds_input_QM=ds_input_QM

## DTOs (Datasets)

### `ds_detail` (16 cols)

| Column | Type | Size |
|---|---|---|
| 대분류 | INT | 11 |
| 중분류 | INT | 11 |
| 소분류 | INT | 11 |
| 모드 | STRING | 50 |
| 제목 | STRING | 500 |
| 부제 | STRING | 500 |
| 문항 | STRING | 500 |
| 답변 | STRING | 500 |
| 보기타입 | STRING | 50 |
| 보기갯수 | INT | 11 |
| 직접입력여부 | INT | 11 |
| 점수 | INT | 11 |
| 시작일자 | STRING | 8 |
| 종료일자 | STRING | 8 |
| 순서 | INT | 11 |
| 사용여부 | INT | 11 |

### `ds_input_QM` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| MOD | STRING | 4 |
| 대분류 | INT | 4 |
| 중분류 | INT | 4 |
| 제목 | STRING | 1000 |

### `ds_main` (16 cols)

| Column | Type | Size |
|---|---|---|
| 대분류 | INT | 11 |
| 중분류 | INT | 11 |
| 소분류 | INT | 11 |
| 모드 | STRING | 50 |
| 제목 | STRING | 500 |
| 부제 | STRING | 500 |
| 문항 | STRING | 500 |
| 답변 | STRING | 500 |
| 보기타입 | STRING | 50 |
| 보기갯수 | INT | 11 |
| 직접입력여부 | INT | 11 |
| 점수 | INT | 11 |
| 시작일자 | STRING | 8 |
| 종료일자 | STRING | 8 |
| 순서 | INT | 11 |
| 사용여부 | INT | 11 |

### `ds_middle` (16 cols)

| Column | Type | Size |
|---|---|---|
| 대분류 | INT | 11 |
| 중분류 | INT | 11 |
| 소분류 | INT | 11 |
| 모드 | STRING | 50 |
| 제목 | STRING | 500 |
| 부제 | STRING | 500 |
| 문항 | STRING | 500 |
| 답변 | STRING | 500 |
| 보기타입 | STRING | 50 |
| 보기갯수 | INT | 11 |
| 직접입력여부 | INT | 11 |
| 점수 | INT | 11 |
| 시작일자 | STRING | 8 |
| 종료일자 | STRING | 8 |
| 순서 | INT | 11 |
| 사용여부 | INT | 11 |

### `ds_type` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 50 |
| 코드명 | STRING | 50 |

## UI Components

### Labels (15)
- `stc_40`: 15
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 설문조사 제목
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `st_STitle01`: 설문 문항
- `stc_06`: 10
- `sta_gridListCnt01`: [총 <b v='true'>0</b> 건]
- `st_STitle02`: 보기 내용
- `stc_09`: 20
- `stc_35`: 10
- `stc_05`: 15
- `stc_02`: 15
- `stc_06`: 10
- `sta_dept`: 제목

### Input Controls (1)
- **Edit** (1): edt_title

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 부제 | 부제 |  |
| 2 | 시작일자 | 시작일자 |  |
| 3 | 종료일자 | 종료일자 |  |
| 4 | 순서 | 순서 |  |
| 5 | 사용
 여부 | 사용여부 |  |
| 6 | 미리
 보기 |  |  |
|  | 제목 | 제목 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보기타입 | 보기타입 |  |
| 2 | 보기
 갯수 | 보기갯수 |  |
| 3 | 순서 | 순서 |  |
| 4 | 사용
 여부 | 사용여부 |  |
|  | 문항 | 문항 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 직접
 입력 | 직접입력여부 |  |
| 2 | 점수 | 점수 |  |
| 3 | 순서 | 순서 |  |
| 4 | 사용
 여부 | 사용여부 |  |
|  | 답변 | 답변 |  |

### Buttons (12)
- `btn_02`: **행삭제** → `btn_del`
- `btn_01`: **행추가** → `btn_add`
- `btn_03`: **행추가** → `btn_add`
- `btn_05`: **행추가** → `btn_add`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_06`: **행삭제** → `btn_del`
- `btn_04`: **행삭제** → `btn_del`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (7)

- **[business]** `ds_middle.rowcount == 0) return; if(fn_DataUpdateChk("ds_detail")) return; var s` → 보기갯수를 초과했습니다.
- **[business]** `comSys.isDsUpdateChk(ds_middle)` → 문항이 수정되었습니다. 저장 먼저 하세요.
- **[business]** `comSys.isDsUpdateChk(ds_detail)` → 보기가 수정되었습니다. 저장먼저하세요.
- **[business]** `comSys.isDsUpdateChk(ds_main)` → 제목이 수정되었습니다. 저장먼저하세요.
- **[business]** `comSys.isDsUpdateChk(ds_detail)` → 보기가 수정되었습니다. 저장먼저하세요.
- **[business]** `comSys.isDsUpdateChk(ds_main)` → 제목이 수정되었습니다. 저장먼저하세요.
- **[business]** `comSys.isDsUpdateChk(ds_middle)` → 문항이 수정되었습니다. 저장 먼저 하세요.
