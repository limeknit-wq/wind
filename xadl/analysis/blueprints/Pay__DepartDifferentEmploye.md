# Pay\DepartDifferentEmploye.xfdl

## API Calls (1)

**1. line 52** — callback: `fn_afterSearch`
- args: `"업적년월="+sDate`
- outDatasets: ds_list=ds_output_DDE

## DTOs (Datasets)

### `ds_list` (10 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 직책 | STRING | 20 |
| 재직여부 | STRING | 10 |
| 업적년월_지사명 | STRING | 50 |
| 업적년월_지점명 | STRING | 50 |
| 업적년월_팀명 | STRING | 50 |
| 현재_지사명 | STRING | 50 |
| 현재_지점명 | STRING | 50 |
| 현재_팀명 | STRING | 50 |

## UI Components

### Labels (8)
- `stc_09`: 20
- `stc_35`: 10
- `sta_date`: 업적년월
- `stc_03`: 15
- `stc_06`: 10
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원정보 | 사원코드 |  |
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 직책 | 직책 |  |
| 4 | 재직
 여부 | 재직여부 |  |
| 5 | 업적년월 조직 | 업적년월_지사명 |  |
| 5 | 지사 | 업적년월_지사명 |  |
| 6 | 지점 | 업적년월_지점명 |  |
| 7 | 현재 조직 | 현재_지사명 |  |
| 7 | 지사 | 현재_지사명 |  |
| 8 | 지점 | 현재_지점명 |  |
|  | NO |  |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
