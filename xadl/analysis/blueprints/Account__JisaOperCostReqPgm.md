# Account\JisaOperCostReqPgm.xfdl

## API Calls (7)

**1. line 100** — callback: ``
- args: `GBN=EX`
- outDatasets: ds_matching=ds_output

**2. line 131** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**3. line 214** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**4. line 387** — callback: `fn_afterCheck`
- inDatasets: ds_input=ds_input
- outDatasets: ds_close=ds_output

**5. line 445** — callback: `fn_afterSave`
- args: `"ACCYYMM="+sYYMM+" YN_CLOSE="+sYN`

**6. line 472** — callback: `fn_afterSave`
- args: `"ACCYYMM="+sYYMM+" YN_CLOSE="+sYN`
- inDatasets: ds_input=ds_close

**7. line 585** — callback: `fn_afterSend`
- inDatasets: ds_input_send=ds_input
- outDatasets: ds_send=ds_output_send

## DTOs (Datasets)

### `ds_close` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 256 |
| YN_CLOSE | STRING | 256 |

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| GBN | STRING | 256 |
| CD_DEPT | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| APP_STATUS | STRING | 256 |
| ACCYYMM | STRING | 256 |

### `ds_list` (16 cols)

| Column | Type | Size |
|---|---|---|
| SEQNO | STRING | 20 |
| APP_DATE | STRING | 8 |
| CD_COMPANY | STRING | 10 |
| PAYCHASU | INT | 6 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| APP_NO_EMP | STRING | 10 |
| APP_NM_KORNAME | STRING | 30 |
| APP_AMOUNT | BIGDECIMAL | 20 |
| ACCOUNTNUM | STRING | 20 |
| DEPOSITOR | STRING | 30 |
| BANKNM | STRING | 30 |
| APP_STATUS | STRING | 10 |
| APP_BIGO | STRING | 100 |
| YN_CLOSE | STRING | 4 |

### `ds_matching` (4 cols)

| Column | Type | Size |
|---|---|---|
| CD_COMPANY | STRING | 10 |
| BANKNM | STRING | 30 |
| ACCOUNTNUM | STRING | 20 |
| DEPOSITOR | STRING | 30 |

### `ds_send` (7 cols)

| Column | Type | Size |
|---|---|---|
| 지급차수 | INT | 6 |
| 은행명 | STRING | 30 |
| 계좌번호 | STRING | 20 |
| 송금 | BIGDECIMAL | 20 |
| 송금계좌표시 | STRING | 4000 |
| 입금계좌표시 | STRING | 11 |
| 지사 | STRING | 50 |

## UI Components

### Labels (19)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 신청상태
- `stc_01`: 15
- `stc_06`: 15
- `sta_cdAuthority00`: 마감월
- `sta_cdAuthority01`: 신청기간
- `stc_02`: 15
- `stc_03`: 15
- `stc_40`: 15
- `st_STitle`: 경비 신청 내역
- `stc_00`: 3
- `stc_15`: 10
- `stc_02`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (1)
- **Combo** (1): cbo_status

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 은행명 | 은행명 |  |
| 2 | 계좌번호 | 계좌번호 |  |
| 3 | 송금 | 송금 |  |
| 4 | 송금계좌표시 | 송금계좌표시 |  |
| 5 | 입금계좌표시 | 입금계좌표시 |  |
| 6 | 지사 | 지사 |  |
|  | 지급차수 | 지급차수 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 신청일자 | APP_DATE |  |
| 2 | 소속 | 본부명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지사명 | 지사명 |  |
| 4 | 지점명 | 지점명 |  |
| 6 | 신청자 | APP_NO_EMP |  |
| 6 | 사번 | APP_NO_EMP |  |
| 7 | 성명 | APP_NM_KORNAME |  |
| 8 | 신청금액 | APP_AMOUNT |  |
| 9 | 은행명 | BANKNM |  |
| 10 | 계좌번호 | ACCOUNTNUM |  |
| 11 | 예금주 | DEPOSITOR |  |
| 12 | 비고 | APP_BIGO |  |
| 13 |  | PAYCHASU |  |
| 14 |  | APP_STATUS |  |
| 15 |  | YN_CLOSE |  |
|  | NO | SEQNO |  |
|  | 지급 | SEQNO |  |
|  | 차수 | SEQNO |  |
|  | 신청 | SEQNO |  |
|  | 상태 | SEQNO |  |
|  | 마감 | SEQNO |  |
|  | 상태 | SEQNO |  |

### Buttons (12)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_05`: **신청마감** → `btn_CLOSE_onclick`
- `btn_06`: **마감취소** → `btn_OPEN_onclick`
- `btn_03`: **송금파일** → `btn_03_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_04`: **일괄지급** → `btn_04_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[range]** `ErrorCode > -1` → 정상 처리후 재조회 합니다.
- **[required]** `Base.isEmpty(rtn[4])` → 지점까지 선택하세요.
