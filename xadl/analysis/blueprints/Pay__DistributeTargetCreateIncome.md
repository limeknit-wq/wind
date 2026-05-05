# Pay\DistributeTargetCreateIncome.xfdl

## API Calls (3)

**1. line 70** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 182** — callback: `fn_afterCreateData`
- args: `"등록사원코드="	+ gv_userId`
- inDatasets: ds_input=ds_input

**3. line 206** — callback: `fn_afterCloseProc`
- args: `"등록사원코드="	+ gv_userId`
- inDatasets: ds_input=ds_input

## DTOs (Datasets)

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포코드01 | STRING | 256 |
| 점포코드02 | STRING | 256 |
| 점포코드03 | STRING | 256 |
| 지급년월 | STRING | 256 |

### `ds_list` (11 cols)

| Column | Type | Size |
|---|---|---|
| 분급지급년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 차감분할지급액 | STRING | 256 |
| 환수발생잔액지급액 | STRING | 256 |
| 제외대상잔액지급액 | STRING | 256 |
| 분할지급총액 | STRING | 256 |
| 마감여부 | STRING | 256 |

## UI Components

### Labels (15)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_workYearMonth`: 지급년월
- `stc_10`: 15
- `stc_18`: 20
- `stc_01`: 15
- `stc_05`: 20
- `stc_15`: 10
- `Static02`: 분급대상 수수료 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_03`: 10

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 분급
 지급월 | 분급지급년월 | yyyy-MM |
| 2 | 소속 | 본부명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지사 | 지사명 |  |
| 4 | 지점 | 지점명 |  |
| 5 | FP | 사원코드 |  |
| 5 | 사번 | 사원코드 |  |
| 6 | 성명 | 사원명 |  |
| 7 | 차감/분할
 지급액 | 차감분할지급액 |  |
| 8 | 환수발생
 잔액지급액 | 환수발생잔액지급액 |  |
| 9 | 제외대상
 잔액지급액 | 제외대상잔액지급액 |  |
| 10 | 분할지급총액 | 분할지급총액 |  |
|  | No |  |  |

### Buttons (8)
- `btn_magam`: **월마감** → `div_search_btn_magam_onclick`
- `btn_createData`: **자료생성** → `div_search_btn_createData_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
