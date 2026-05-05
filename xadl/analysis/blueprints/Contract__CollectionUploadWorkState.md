# Contract\CollectionUploadWorkState.xfdl

## API Calls (4)

**1. line 84** — callback: `fn_afterSearch`
- args: `"업적년월="+sYYMM`
- outDatasets: ds_note=ds_output_1, ds_list=ds_output_2

**2. line 124** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 206** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_input

**4. line 303** — callback: `fn_afterSave`
- args: `MOD=N`
- inDatasets: ds_input=ds_note:U

## DTOs (Datasets)

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| MOD | STRING | 1 |
| 업적년월 | STRING | 6 |

### `ds_list` (9 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 구분 | STRING | 4 |
| 보험사코드 | STRING | 10 |
| 담당자 | STRING | 50 |
| 작업일자_10 | STRING | 2 |
| 작업일자_20 | STRING | 2 |
| 작업일자_25 | STRING | 2 |
| 작업일자_최종 | STRING | 2 |
| 비고 | STRING | 500 |

### `ds_note` (3 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 내용 | STRING | 10000 |
| old_내용 | STRING | 10000 |

## UI Components

### Labels (9)
- `stc_00`: 3
- `st_STitle`: 작엽상태
- `stc_09`: 20
- `stc_35`: 10
- `stc_01`: 15
- `sta_ynRetire01`: 수납년월
- `stc_15`: 10
- `stc_01`: 15
- `st_STitle`: 유의사항

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 수납년월 | 업적년월 | yyyy-MM |
| 2 | 구분 | 구분 |  |
| 3 | 보험사 | 보험사코드 |  |
| 4 | 담당자 | 담당자 |  |
| 5 | 이체일자別 작업상태 | 작업일자_10 |  |
| 5 | ① | 작업일자_10 |  |
| 5 | 10일자 | 작업일자_10 |  |
| 5 | (11) | 작업일자_10 |  |
| 6 | ② | 작업일자_20 |  |
| 6 | 20일자 | 작업일자_20 |  |
| 6 | (15,21) | 작업일자_20 |  |
| 7 | ③ | 작업일자_25 |  |
| 7 | 25일자 | 작업일자_25 |  |
| 7 |  | 작업일자_25 |  |
| 8 | ④ | 작업일자_최종 |  |
| 8 | 최종분 | 작업일자_최종 |  |
| 9 | 특이사항 | 비고 |  |
| 9 | ★작업횟수: 월4회 반영 / 작업일 -> 이체일+2~3일 | 비고 |  |
| 9 | ★20일자: 수수료 작업기간과 겹쳐 25일에 반영함 | 비고 |  |
| 9 | ★건벌조회: 수금리스트등록/조회 or 보유계약조회/수정 | 비고 |  |
|  | NO | (expr) |  |

### Buttons (11)
- `btn_04`: **행삭제** → `btn_03_onclick`
- `btn_03`: **행추가** → `btn_02_onclick`
- `btn_saveRemoveOption`: **저장** → `fn_save`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **유의사항 저장** → `fn_noteSave`
- `btn_01`: **편집** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[business]** `btn_01.text == "취소"` → 취소 또는 저장 후 조회하세요
- **[business]** `btn_01.text == "편집"` → 편집을 누른 뒤 수정 후 저장하세요.
