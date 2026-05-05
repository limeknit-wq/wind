# Pay\PayDividList.xfdl

## API Calls (2)

**1. line 71** — callback: `fn_afterSearch`
- args: `"구분=m 점포코드="+sDeptCd+" 업적년월="+sDate`
- outDatasets: ds_list=ds_output

**2. line 91** — callback: ``
- args: `"구분=s 사원코드="+sNoEmp`
- outDatasets: ds_list_dtl=ds_output

## DTOs (Datasets)

### `ds_list` (11 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 재직여부 | STRING | 256 |
| 직책 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 구분 | STRING | 256 |
| 시작년월 | STRING | 256 |
| 종료년월 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_list_dtl` (11 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 재직여부 | STRING | 256 |
| 직책 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 구분 | STRING | 256 |
| 시작년월 | STRING | 256 |
| 종료년월 | STRING | 256 |
| 비고 | STRING | 256 |

## UI Components

### Labels (12)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority00`: 업적년월
- `stc_03`: 15
- `stc_01`: 20
- `stc_12`: 10
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 재직여부 | 재직여부 |  |
| 3 | 직책 | 직책 |  |
| 4 | 본부명 | 본부명 |  |
| 5 | 지사명 | 지사명 |  |
| 6 | 지점명 | 지점명 |  |
| 7 | 구분 | 구분 |  |
| 8 | 시작년월 | 시작년월 |  |
| 9 | 종료년월 | 종료년월 |  |
| 10 | 비고 | 비고 |  |
|  | 사원코드 | 사원코드 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 구분 | 구분 |  |
| 2 | 시작년월 | 시작년월 |  |
| 3 | 종료년월 | 종료년월 |  |
| 4 | 비고 | 비고 |  |
|  | 사원명 | 사원명 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
