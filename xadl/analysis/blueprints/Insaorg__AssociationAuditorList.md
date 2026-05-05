# Insaorg\AssociationAuditorList.xfdl

## API Calls (1)

**1. line 96** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_YN` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 코드명 | STRING | 256 |

### `ds_gbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 기준년월 | STRING | 256 |
| 전체여부 | STRING | 1 |
| 재직구분 | STRING | 2 |

### `ds_list` (10 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 협회고유번호 | STRING | 20 |
| 보증보험가입여부 | STRING | 1 |
| 수당환수여부 | STRING | 1 |
| 보증보험청구대상 | STRING | 1 |
| 위촉일자 | STRING | 256 |
| 해촉일자 | STRING | 256 |

## UI Components

### Labels (14)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_23`: 5
- `stc_01`: 20
- `sta_dept`: 조직
- `stc_00`: 15
- `stc_08`: 15
- `sta_FP`: 마감년월
- `stc_02`: 15
- `sta_FP00`: 조회구분
- `stc_40`: 15
- `stc_15`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (2)
- **Combo** (1): Combo00
- **CheckBox** (1): CheckBox00

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점명 | 지점명 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 협회
 고유번호 | 협회고유번호 |  |
| 5 | 수당환수
 여부 | 수당환수여부 |  |
| 6 | 보증보험
 가입여부 | 보증보험가입여부 |  |
| 7 | 보증보험
 청구대상 | 보증보험청구대상 |  |
| 8 | 위촉일자 | 위촉일자 |  |
| 9 | 해촉일자 | 해촉일자 |  |
|  | 본부명 | 본부명 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
