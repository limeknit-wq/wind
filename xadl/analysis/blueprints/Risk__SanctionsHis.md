# Risk\SanctionsHis.xfdl

## API Calls (3)

**1. line 92** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 132** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 300** — callback: `fn_afterReception`
- outDatasets: ds_receGbn=ds_output

## DTOs (Datasets)

### `ds_excel` (7 cols)

| Column | Type | Size |
|---|---|---|
| 접수일자 | STRING | 256 |
| 접수처 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사유분류 | STRING | 256 |
| 상세사유 | STRING | 256 |
| 제재구분 | STRING | 256 |
| 제재상세구분 | STRING | 256 |

### `ds_excel_cause` (2 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |
| CD_CODE | STRING | 256 |

### `ds_excel_cause00` (2 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |
| CD_CODE | STRING | 256 |

### `ds_excel_cause01` (2 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |
| CD_CODE | STRING | 256 |

### `ds_excel_up` (7 cols)

| Column | Type | Size |
|---|---|---|
| 접수일자 | STRING | 256 |
| 접수처 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사유분류 | STRING | 256 |
| 상세사유 | STRING | 256 |
| 제재구분 | STRING | 256 |
| 제재상세구분 | STRING | 256 |

### `ds_input` (9 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 관련사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 재직여부 | STRING | 256 |
| 접수처 | STRING | 256 |
| 제재구분 | STRING | 256 |
| 사유분류 | STRING | 256 |

### `ds_list` (16 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 1 |
| 접수일자 | STRING | 256 |
| 접수처 | STRING | 256 |
| 사유분류 | STRING | 256 |
| 상세사유 | STRING | 256 |
| 제재구분 | STRING | 256 |
| 제재상세구분 | STRING | 256 |
| 사업단 | STRING | 256 |
| 본부 | STRING | 256 |
| 지점 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 위촉일 | STRING | 256 |
| 해촉일 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_receGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_receGbn01` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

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
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_05`: 15
- `sta_dept`: 조직
- `stc_23`: 5
- `stc_00`: 5
- `sta_collectFP`: 관련임직원
- `stc_01`: 15
- `stc_13`: 20
- `stc_14`: 20
- `stc_03`: 15
- `sta_riceiveDT`: 접수일자
- `stc_04`: 15
- `sta_riceiveDT00`: 사유분류
- `stc_06`: 15
- `sta_collectFP00`: 접수처
- `stc_07`: 15
- `stc_08`: 15
- `sta_riceiveDT02`: 재직여부
- `stc_10`: 15
- `stc_11`: 15
- `stc_12`: 5
- `stc_16`: 20
- `stc_19`: 15
- `stc_40`: 15
- `st_STitle`: 제재심의 대상 리스트
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `stc_16`: 15
- `sta_riceiveDT00`: 제재구분
- `Static00`: 체크박스 동적생성

### Input Controls (5)
- **Edit** (2): edt_SawonCd, edt_SawonNm
- **Combo** (3): cbo_YN02, cbo_insCd, cbo_matching00

### Combo/Radio Options
- **cbo_matching00** (Combo): - 전체 - | 위촉=위촉 | 해촉=해촉 | 재직=재직 | 퇴직=퇴직

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 접수일자 | 접수일자 |  |
| 2 | 접수처 | 접수처 |  |
| 3 | 사유분류 | 사유분류 |  |
| 4 | 상세사유 | 상세사유 |  |
| 5 | 제재구분 | 제재구분 |  |
| 6 | 제재상세구분 | 제재상세구분 |  |
| 7 | 사업단 | 사업단 |  |
| 8 | 본부 | 본부 |  |
| 9 | 지점 | 지점 |  |
| 10 | 사원코드 | 사원코드 |  |
| 11 | 사원명 | 사원명 |  |
| 13 | 위촉일 | 위촉일 |  |
| 14 | 해촉일 | 해촉일 |  |
| 15 | 재직구분 | 재직구분 |  |
| 16 | 비고 | 비고 |  |
|  | CHK | CHK |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 접수일자 | 접수일자 |  |
| 1 | 접수처 | 접수처 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사유분류 | 사유분류 |  |
| 4 | 상세사유 | 상세사유 |  |
| 5 | 제재구분 | 제재구분 |  |
| 6 | 제재상세구분 | 제재상세구분 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 접수처 | NM_CODE |  |

**`exGrid05` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 사유분류 | NM_CODE |  |

**`exGrid04` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 제재구분 | NM_CODE |  |

**`exGrid03` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 접수처 | 접수처 |  |
| 2 | 사유분류 | 사유분류 |  |
| 3 | 상세사유 | 상세사유 |  |
| 4 | 제재구분 | 제재구분 |  |
| 5 | 제재상세구분 | 제재상세구분 |  |
| 6 | 사업단 | 사업단 |  |
| 7 | 본부 | 본부 |  |
| 8 | 지점 | 지점 |  |
| 9 | 사원코드 | 사원코드 |  |
| 10 | 사원명 | 사원명 |  |
| 11 | 위촉일 | 위촉일 |  |
| 12 | 해촉일 | 해촉일 |  |
| 13 | 재직구분 | 재직구분 |  |
| 14 | 비고 | 비고 |  |
|  | 접수일자 | 접수일자 |  |

### Buttons (13)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_03`: **엑셀파일 업로드** → `btn_ExcelUP_onclick`
- `btn_04`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_06`: **인사유의자등록** → `Button00_onclick`
- `btn_05`: **제재심의등록** → `Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
