# Risk\JudicialAffairsManagementPgm.xfdl

## API Calls (2)

**1. line 128** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 172** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_gbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 10 |
| 코드명 | STRING | 10 |

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 조건 | STRING | 256 |
| 입력조건 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_list` (20 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | INT | 11 |
| 접수일 | STRING | 10 |
| 사업단코드 | STRING | 15 |
| 사업단명 | STRING | 256 |
| 수신자 | STRING | 50 |
| 수신자명 | STRING | 256 |
| 내선 | STRING | 256 |
| 휴대폰 | STRING | 256 |
| 사건번호 | STRING | 100 |
| 채권자 | STRING | 50 |
| 채무자 | STRING | 50 |
| 내용 | STRING | 100 |
| 압류일 | DATETIME | 10 |
| 압류해제일 | DATETIME | 10 |
| 구분 | STRING | 100 |
| 발신처 | STRING | 100 |
| 금액 | BIGDECIMAL | 20 |
| 첨부파일 | STRING | 200 |
| 파일경로 | STRING | 1000 |
| 비고 | STRING | 1000 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (22)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_04`: 10
- `stc_01`: 20
- `stc_03`: 15
- `sta_state00`: 접수일자
- `stc_10`: 15
- `stc_11`: 20
- `stc_13`: 5
- `stc_12`: 15
- `sta_target`: 수신자
- `stc_08`: 15
- `stc_06`: 15
- `sta_state`: 구분
- `stc_01`: 15
- `stc_15`: 10
- `stc_16`: 15
- `st_STitle`: 법원서류

### Input Controls (4)
- **Edit** (3): edt_SawonCd, edt_SawonNm, edt_gbn
- **Combo** (1): Combo00

### Combo/Radio Options
- **Combo00** (Combo): 0=전체 | 1=사건번호 | 2=채권자 | 3=채무자

### UI ↔ Dataset Bindings (2)
- `div_search.edt_SawonCd.value` ↔ `ds_input.사원코드`
- `div_search.edt_SawonNm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단 | 사업단명 |  |
| 2 | 수신자 | 수신자명 |  |
| 4 | 연락처(휴대폰) | 휴대폰 |  |
| 5 | 연락처(내선) | 내선 |  |
| 6 | 사건번호 | 사건번호 |  |
| 7 | 채권자 | 채권자 |  |
| 8 | 채무자 | 채무자 |  |
| 10 | 내용 | 내용 |  |
| 11 | 압류일 | 압류일 |  |
| 12 | 압류해제일 | 압류해제일 |  |
| 13 | 구분 | 구분 |  |
| 14 | 발신처 | 발신처 |  |
| 15 | 금액 | 금액 |  |
| 16 | 첨부파일 | 첨부파일 |  |
| 20 | 비고 | 비고 |  |
|  | 접수일 | 접수일 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단 | 사업단명 |  |
| 2 | 수신자 | 수신자명 |  |
| 3 | 사건번호 | 사건번호 |  |
| 4 | 채권자 | 채권자 |  |
| 5 | 채무자 | 채무자 |  |
| 6 | 내용 | 내용 |  |
| 7 | 압류일 | 압류일 |  |
| 8 | 압류해제일 | 압류해제일 |  |
| 9 | 구분 | 구분 |  |
| 10 | 발신처 | 발신처 |  |
| 11 | 금액 | 금액 |  |
| 12 | 첨부파일 | 첨부파일 |  |
| 13 | 비고 | 비고 |  |
|  | 접수일 | 접수일 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_reset`: **...** → `div_search_btn_reset_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
