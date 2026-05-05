# Contract\WorkRealListF.xfdl

## API Calls (2)

**1. line 107** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 143** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 작업일자 | STRING | 256 |
| 작업완료여부 | STRING | 256 |

### `ds_list` (12 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 10 |
| 프로시져명 | STRING | 256 |
| 작업명칭 | STRING | 256 |
| 작업완료여부 | STRING | 256 |
| 시작일시 | DATETIME | 256 |
| 종료일시 | TIME | 256 |
| 사원명 | STRING | 256 |
| 작업사원코드 | STRING | 256 |
| 소속조직명 | STRING | 256 |
| 업무부문 | STRING | 256 |
| 완료색상 | STRING | 256 |
| 소요시간 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (14)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_40`: 10
- `st_STitle`:  진행중인 작업현황
- `sta_dept`: 작업일자
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 완료여부
- `stc_01`: 15
- `stc_08`: 15
- `stc_10`: 15
- `stc_00`: 10

### Input Controls (2)
- **Combo** (1): cbo_hiden7
- **Radio** (1): Radio00

### Combo/Radio Options
- **Radio00** (Radio): 전체 | N=작업중 | Y=완료

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 프로시져명 | 프로시져명 |  |
| 2 | 구분 | 업무부문 |  |
| 3 | 작업명(내용) | 작업명칭 |  |
| 4 | 완료
 여부 | 작업완료여부 |  |
| 5 | 소요
 시간(분) | 소요시간 |  |
| 6 | 시작일시 | 시작일시 |  |
| 7 | 종료일시 | 종료일시 |  |
| 8 | 사원명 | 사원명 |  |
| 9 | 사원코드 | 작업사원코드 |  |
| 10 | 소속조직명 | 소속조직명 |  |
|  | 작업번호 | 일련번호 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[range]** `nLy < 1841 \|\| nLy > 2043` → 범위를 벗어났습니다
