# Pay\PremiumAccountTransferRequest.xfdl

## API Calls (6)

**1. line 106** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 150** — callback: `fn_afterDelete`
- args: `"업적년월=" + sYYMM + " 점포코드=" + sCd_Dept`

**3. line 211** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**4. line 260** — callback: `fn_afterBatch`
- args: `"업적년월=" + fv_sDate+" 점포코드="+sCd_Dept`

**5. line 290** — callback: `fn_afterSend`
- inDatasets: ds_input_send=ds_input
- outDatasets: ds_list_excel=ds_output_send

**6. line 498** — callback: `fn_afterSearchDept`
- args: `구분=''`
- outDatasets: ds_dept_1=ds_output_1, ds_dept_2=ds_output_2, ds_dept_3=ds_output_3

## DTOs (Datasets)

### `ds_close` (1 cols)

| Column | Type | Size |
|---|---|---|
| YN_CLOSE | STRING | 256 |

### `ds_dept_1` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_dept_2` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_dept_3` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 255 |
| 점포코드 | STRING | 255 |
| 조회구분 | STRING | 256 |
| 직책코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_list` (15 cols)

| Column | Type | Size |
|---|---|---|
| SEQNO | STRING | 256 |
| 지급년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 해촉일자 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 은행코드 | STRING | 256 |
| 계좌번호 | STRING | 256 |
| 예금주 | STRING | 256 |
| 실지급액 | STRING | 256 |
| 본사보류 | STRING | 1 |

### `ds_list_excel` (9 cols)

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 은행코드 | STRING | 256 |
| 계좌번호 | STRING | 256 |
| 실지급액 | STRING | 256 |

### `ds_list_tran` (7 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 입금은행 | STRING | 30 |
| 입금계좌번호 | STRING | 20 |
| 입금액 | BIGDECIMAL | 20 |
| 내통장 | STRING | 42 |
| 받는통장 | STRING | 15 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (25)
- `stc_40`: 15
- `st_STitle`: 계좌이체 신청 내역
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 5
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority00`: 지급년월
- `stc_01`: 10
- `stc_06`: 15
- `stc_02`: 15
- `stc_03`: 15
- `stc_04`: 15
- `sta_cdAuthority01`: 직책
- `stc_05`: 15
- `sta_cdAuthority02`: 보류여부
- `stc_07`: 15
- `sta_cdAuthority03`: 사원명검색
- `stc_08`: 15
- `stc_10`: 5
- `stc_11`: 15
- `stc_12`: 15
- `stc_13`: 15

### Input Controls (3)
- **Edit** (1): Edit00
- **Combo** (2): cbo_type01, cbo_type02

### Combo/Radio Options
- **cbo_type02** (Combo): -전체- | 1=보류 | 2=정상

### UI ↔ Dataset Bindings (2)
- `div_search.Edit00.value` ↔ `ds_input.사원명`
- `div_search.cbo_type01.value` ↔ `ds_input.직책코드`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지급년월 | 지급년월 |  |
| 2 | 소속 | 본부명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 사번 | 사원코드 |  |
| 5 | 성명 | 사원명 |  |
| 6 | 직책 | 직책 |  |
| 7 | 위촉일자 |  |  |
| 8 | 해촉일자 |  |  |
| 9 | 주민번호 | 주민번호 |  |
| 10 | 입금은행 | 은행코드 |  |
| 11 | 입금계좌 | 계좌번호 |  |
| 12 | 예금주 | 예금주 |  |
| 13 | 입금액 | 실지급액 |  |
| 14 | 본사보류 | 본사보류 |  |
|  | No |  |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 입금계좌 | 계좌번호 |  |
| 2 | 고객관리성명 | 사원명 |  |
| 3 | 입금액 | 실지급액 |  |
| 4 | 출금통장표시내용 | (expr) |  |
| 5 | 입금통장표시내용 | 메트라이프 금융서비스 |  |
| 6 | 입금인코드 |  |  |
| 7 | 비고 |  |  |
| 8 | 업체사용key |  |  |
|  | 입금은행 | 은행코드 |  |

### Buttons (11)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_02`: **송금파일(Excel)** → `fn_transfer`
- `btn_03`: **기본 자료생성** → `fn_btnClose`
- `btn_del`: **전체삭제** → `fn_delete`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
