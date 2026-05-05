# Pay\FPDepositAccount.xfdl

## API Calls (3)

**1. line 70** — callback: `fn_afterSearch`
- args: `"MOD=S 점포코드="+sDeptCd`
- outDatasets: ds_list=ds_output

**2. line 124** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 240** — callback: `fn_afterClose`
- args: `MOD=C`
- outDatasets: ds_close=ds_output

## DTOs (Datasets)

### `ds_close` (1 cols)

| Column | Type | Size |
|---|---|---|
| YN_CLOSE | STRING | 1 |

### `ds_list` (12 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| NO_EMP | STRING | 10 |
| 사원명 | STRING | 30 |
| 재직여부 | STRING | 4 |
| ACCOUNTNUM | STRING | 20 |
| BANKNM | STRING | 30 |
| DEPOSITOR | STRING | 30 |
| ACCTARGETYN | STRING | 1 |
| DIVTARGETYN | STRING | 1 |
| STANDARDYN | STRING | 1 |

## UI Components

### Labels (9)
- `stc_40`: 15
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_12`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3
- `stc_12`: 10

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지사 | 지사명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 사번 | NO_EMP |  |
| 4 | 사원명 | 사원명 |  |
| 5 | 근무상태 | 재직여부 |  |
| 6 | 계좌번호 | ACCOUNTNUM |  |
| 7 | 은행 | BANKNM |  |
| 8 | 예금주 | DEPOSITOR |  |
| 9 | 정산대상 | ACCTARGETYN |  |
| 10 | 분급대상 | DIVTARGETYN |  |
| 11 | 표준활동 | STANDARDYN |  |
|  | 소속 | 본부명 |  |
|  | 본부 | 본부명 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **신청마감** → `fn_Close`
- `btn_02`: **마감취소** → `fn_Close`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[range]** `ErrorCode > -1` → 정상 처리후 재조회 합니다.
