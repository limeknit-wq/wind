# Account\RiskAllowancesReturnPay.xfdl

## API Calls (3)

**1. line 62** — callback: `fn_afterSearch`
- args: `"MOD="+sGbn+" 지급년월="+sDate+" 점포코드="+sCD_DEPT`

**2. line 129** — callback: `fn_afterSave`
- args: `"TABINDEX="+sTabGbn`

**3. line 254** — callback: `fn_afterSave`
- args: `"지급년월="+sDate`

## DTOs (Datasets)

### `ds_RiskAllowRP` (15 cols)

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 6 |
| 점포명 | STRING | 50 |
| 점포코드 | STRING | 10 |
| 지급일자 | STRING | 8 |
| 위험충당금I_적립월 | STRING | 6 |
| 위험충당금I_적립액 | BIGDECIMAL | 20 |
| 위험충당금II_적립월 | STRING | 6 |
| 위험충당금II_적립액 | BIGDECIMAL | 20 |
| 반환액 | BIGDECIMAL | 20 |
| 원천세액 | BIGDECIMAL | 20 |
| 실송금액 | BIGDECIMAL | 20 |
| 추가지급이자액 | BIGDECIMAL | 20 |
| 계좌번호 | STRING | 20 |
| 은행명 | STRING | 30 |
| 예금주 | STRING | 30 |

### `ds_RiskAllowRP2` (8 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 50 |
| 위험충당금I_적립액 | BIGDECIMAL | 20 |
| 위험충당금II_적립액 | BIGDECIMAL | 20 |
| 추가지급이자액 | BIGDECIMAL | 20 |
| 반환액 | BIGDECIMAL | 20 |
| 위험충당선지급액 | BIGDECIMAL | 20 |
| 비고 | STRING | 50 |

### `ds_RiskAllowRP_C` (1 cols)

| Column | Type | Size |
|---|---|---|
| 차수 | STRING | 256 |

### `ds_RiskAllowRP_DT` (3 cols)

| Column | Type | Size |
|---|---|---|
| 적립월 | STRING | 6 |
| 배출지사 | STRING | 50 |
| 위험충당금II | BIGDECIMAL | 20 |

### `ds_RiskAllowRP_bank` (6 cols)

| Column | Type | Size |
|---|---|---|
| 은행명 | STRING | 100 |
| 계좌번호 | STRING | 256 |
| 송금 | STRING | 256 |
| 송금계좌표시 | STRING | 256 |
| 입금계좌표시 | STRING | 256 |
| 지사 | STRING | 256 |

### `ds_input` (2 cols)

| Column | Type | Size |
|---|---|---|
| 기준년월 | STRING | 256 |
| 업적년월 | STRING | 256 |

## UI Components

### Labels (19)
- `stc_40`: 15
- `stc_15`: 10
- `stc_35`: 10
- `sta_payYMonth`: 지급년월
- `stc_10`: 15
- `stc_18`: 20
- `stc_02`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 위험충당금 환급내역
- `stc_15`: 10
- `stc_40`: 15
- `stc_43`: 15
- `Static00`: 차
- `stc_00`: 15
- `st_STitle00`: 배출지사 위험충당금II
- `st_STitle`: 위험충당금 누적합계내역
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10

### Input Controls (1)
- **Edit** (1): Edit00

### UI ↔ Dataset Bindings (1)
- `Tab00.tabpage1.Edit00.value` ↔ `ds_RiskAllowRP_C.차수`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지급년월 | 위험충당금I_적립액 |  |
| 1 | 위험충당금I | 위험충당금I_적립액 |  |
| 2 | 지사 | 위험충당금II_적립액 |  |
| 2 | 위험충당금II | 위험충당금II_적립액 |  |
| 3 | 지급일자 | 추가지급이자액 |  |
| 3 | 추가지급이자액 | 추가지급이자액 |  |
| 4 | 위험충당금I | 반환액 |  |
| 4 | 적립월 | 반환액 |  |
| 4 | 반환액 | 반환액 |  |
| 5 | 적립액 | 위험충당선지급액 |  |
| 5 | 위험충당선지급액 | 위험충당선지급액 |  |
| 6 | 위험충당금II | 비고 |  |
| 6 | 적립월 | 비고 |  |
| 6 | 비고 | 비고 |  |
| 7 | 적립액 | 위험충당금II_적립액 |  |
| 8 | 반환액 | 반환액 |  |
| 9 | 원천세액
 (3.3%) | 원천세액 |  |
| 10 | 실송금액 | 실송금액 |  |
| 11 | 계좌번호 | 계좌번호 |  |
| 12 | 은행명 | 은행명 |  |
| 13 | 예금주 | 예금주 |  |
|  | 번호 | 점포명 |  |
|  | 지사 | 점포명 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 배출지사 | 배출지사 |  |
| 2 | 위험충당금II | 위험충당금II |  |
|  | 적립월 | 적립월 | yyyy-MM |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 계좌번호 | 계좌번호 |  |
| 2 | 송금 | 송금 |  |
| 3 | 송금계좌표시 | 송금계좌표시 |  |
| 4 | 입금계좌표시 | 입금계좌표시 |  |
| 5 | 지사 | 지사 |  |
|  | 은행명 | 은행명 |  |

### Buttons (9)
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_createData`: **일괄생성** → `Tab00_tabpage1_btn_createData_onclick`
- `btn_createData00`: **송금파일** → `Tab00_tabpage1_btn_createData00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
