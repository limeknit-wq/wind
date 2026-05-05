# Insaorg\EquipmentAdministrationPgm.xfdl

## API Calls (2)

**1. line 120** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 176** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_gbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 10 |
| 구분상세 | STRING | 10 |
| 항목 | STRING | 10 |
| 시작년월 | STRING | 4 |
| 종료년월 | STRING | 256 |
| 상태 | STRING | 10 |

### `ds_list` (18 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | BIGDECIMAL | 20 |
| 구분 | STRING | 10 |
| 구분상세 | STRING | 10 |
| 구분상세2 | STRING | 256 |
| 항목 | STRING | 10 |
| 자산번호 | STRING | 20 |
| 구입년월 | STRING | 10 |
| 사용부서 | STRING | 20 |
| 사용사원코드 | STRING | 10 |
| 사용사원명 | STRING | 40 |
| 상태 | STRING | 10 |
| 담당사원코드 | STRING | 10 |
| 담당사원명 | STRING | 40 |
| 비고 | STRING | 200 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 23 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 23 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (27)
- `stc_09`: 20
- `stc_35`: 10
- `stc_23`: 5
- `stc_03`: 15
- `stc_04`: 10
- `sta_gbn`: 구분
- `stc_05`: 15
- `sta_buyYY`: 구입년월
- `stc_10`: 15
- `stc_11`: 20
- `sta_gbnDt`: 구분상세
- `stc_00`: 15
- `stc_13`: 15
- `stc_14`: 15
- `sta_item`: 항목
- `stc_15`: 15
- `sta_state`: 상태
- `stc_01`: 15
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `sta_gbnDt`: 구분상세(필터)
- `stc_01`: 15
- `stc_13`: 15
- `stc_14`: 15
- `sta_item`: 항목(필터)
- `stc_15`: 15

### Input Controls (6)
- **Combo** (5): cbo_gbnDt, cbo_item, cbo_state, cbo_gbnDt, cbo_item
- **Radio** (1): rdo_gbn

### Combo/Radio Options
- **rdo_gbn** (Radio): 전체 | 본사=본사 | 보험사=보험사

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 구분 | 구분 |  |
| 2 | 구분상세 | 구분상세 |  |
| 3 | 구분상세2 | 구분상세2 |  |
| 4 | 항목 | 항목 |  |
| 5 | 자산번호 | 자산번호 |  |
| 6 | 구입년월 | 구입년월 | ####-## |
| 7 | 사용자 | 사용부서 |  |
| 7 | 부서 | 사용부서 |  |
| 8 | 사원코드 | 사용사원코드 |  |
| 9 | 사원명 | 사용사원명 |  |
| 10 |  |  |  |
| 11 | 상태 | 상태 |  |
| 12 | 비고 | 비고 |  |
| 13 | 비품담당자 | 담당사원코드 |  |
| 13 | 사원코드 | 담당사원코드 |  |
| 14 | 사원명 | 담당사원명 |  |
| 15 |  |  |  |
| 16 | 등록일자 | 등록일자 |  |
| 17 | 수정일자 | 수정일자 |  |
| 18 |  |  |  |
| 18 |  |  |  |
|  | NO |  |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 구분 | 구분 |  |
| 2 | 구분상세 | 구분상세 |  |
| 3 | 구분상세2 | 구분상세2 |  |
| 4 | 항목 | 항목 |  |
| 5 | 자산번호 | 자산번호 |  |
| 6 | 구입년월 | 구입년월 | ####-## |
| 7 | 사용자 | 사용부서 |  |
| 7 | 부서 | 사용부서 |  |
| 8 | 사원코드 | 사용사원코드 |  |
| 9 | 사원명 | 사용사원명 |  |
| 10 | 상태 | 상태 |  |
| 11 | 비고 | 비고 |  |
| 12 | 비품담당자 | 담당사원코드 |  |
| 12 | 사원코드 | 담당사원코드 |  |
| 13 | 사원명 | 담당사원명 |  |
| 14 | 등록일자 | 등록일자 |  |
| 15 | 수정일자 | 수정일자 |  |
|  | NO |  |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[range]** `ds_list.findRowExpr(" comSys.transNullToEmpty(자산번호) == '' ") > -1` → 구분값이 보험사인 경우 자산번호는 필수 값 입니다.
