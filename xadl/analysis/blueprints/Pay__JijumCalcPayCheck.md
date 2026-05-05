# Pay\JijumCalcPayCheck.xfdl

## API Calls (1)

**1. line 71** — callback: `fn_afterSearch`
- args: `"점포코드="+sDeptCd+" 업적년월="+sDate`
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_list` (17 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 총수수료 | BIGDECIMAL | 20 |
| FP총액 | BIGDECIMAL | 20 |
| FP부치보류제외 | BIGDECIMAL | 20 |
| 송금요청총액 | BIGDECIMAL | 20 |
| FP차감잔액 | BIGDECIMAL | 20 |
| 송금요청차감잔액 | BIGDECIMAL | 20 |
| FP송금일 | STRING | 8 |
| 지사송금일 | STRING | 8 |
| 계좌번호 | STRING | 20 |
| 예금주 | STRING | 30 |
| 은행명 | STRING | 30 |
| 비고 | STRING | 50 |
| 마감상태 | STRING | 1 |

## UI Components

### Labels (12)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority00`: 기준년월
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
| 1 | 소속 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 2 | 지사 | 지사명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 업적년월 | 업적년월 | ####-## |
| 5 | 정산수수료 | 총수수료 |  |
| 5 | 총수수료 | 총수수료 |  |
| 6 | FP수수료총액 | FP총액 |  |
| 7 | FP수수료차감잔액 | FP차감잔액 |  |
| 8 |     FP수수료    (부치보류제외) | FP부치보류제외 |  |
| 9 | 송금요청총액 | 송금요청총액 |  |
| 10 | 송금요청차감잔액 | 송금요청차감잔액 |  |
| 11 | FP송금일 | FP송금일 |  |
| 12 | 지사송금일 | 지사송금일 |  |
| 13 | 지사 수수료 계좌 | 계좌번호 |  |
| 13 | 계좌번호 | 계좌번호 |  |
| 14 | 예금주 | 예금주 |  |
| 15 | 은행명 | 은행명 |  |
| 16 | 비고 | 비고 |  |
|  | 마감상태 | 마감상태 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
