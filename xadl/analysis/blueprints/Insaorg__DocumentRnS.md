# Insaorg\DocumentRnS.xfdl

## API Calls (3)

**1. line 49** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 99** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 213** — callback: `fn_afterDept`
- inDatasets: ds_input=ds_inputExcel
- outDatasets: ds_DeptList=ds_output

## DTOs (Datasets)

### `ds_DeptList` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_excel` (6 cols)

| Column | Type | Size |
|---|---|---|
| 지점코드 | STRING | 256 |
| 발신처 | STRING | 256 |
| 등기택배번호 | STRING | 256 |
| 본사서류접수일 | STRING | 256 |
| 서류내용 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | string | 10 |
| OLD_CD_DEPT | STRING | 10 |
| NO_EMP | STRING | 10 |
| NM_KORNAME | STRING | 30 |
| FROM_DATE | STRING | 8 |
| TO_DATE | STRING | 8 |

### `ds_inputExcel` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 직할여부 | STRING | 1 |
| 지역 | STRING | 3 |
| 주소 | STRING | 100 |
| 기준년월 | STRING | 6 |

### `ds_list` (9 cols)

| Column | Type | Size |
|---|---|---|
| CD_BRANCH | STRING | 10 |
| 점포명 | STRING | 50 |
| ISRCORP_NAME | STRING | 30 |
| DOC_NUMBER | STRING | 30 |
| RCV_DATE | STRING | 8 |
| DOC_CONTENT | STRING | 200 |
| ETC_BIGO | STRING | 100 |
| SEQNO | STRING | 20 |
| 엑셀 | STRING | 1 |

## UI Components

### Labels (13)
- `stc_40`: 15
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_ynRetire`: 접수일자
- `stc_10`: 15
- `stc_18`: 20
- `Static02`: 문서&우편물 수발현황 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_23`: 5

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점명 | 점포명 |  |
| 2 | 발신처 | 발신처 |  |
| 3 | 등기택배번호 | 등기택배번호 |  |
| 4 | 본사서류접수일 | 본사서류접수일 |  |
| 5 | 서류내용 | 서류내용 |  |
| 6 | 비고 | 비고 |  |
|  | 지점코드 | 점포코드 |  |

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점명 | 점포명 |  |
| 2 | 발신처 | ISRCORP_NAME |  |
| 3 |  | DOC_NUMBER |  |
| 4 |  | RCV_DATE |  |
| 5 | 서류내용 | DOC_CONTENT |  |
| 6 | 비고 | ETC_BIGO |  |
|  | NO |  |  |
|  | 등기번호 |  |  |
|  | 택배번호 |  |  |
|  | 본사서류 |  |  |
|  | 접수일자 |  |  |

### Buttons (10)
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_03`: **문서우편물 엑셀자료 업로드** → `btn_ExcelUP_onclick`
- `btn_04`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[required]** `Base.isEmpty(aData[2].code)` → 등록할 지점을 선택하세요
