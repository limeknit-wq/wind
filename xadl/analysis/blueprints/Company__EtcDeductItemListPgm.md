# Company\EtcDeductItemListPgm.xfdl

## API Calls (3)

**1. line 62** — callback: `fn_afterSearch`
- args: `MOD=M`
- outDatasets: ds_main=ds_output

**2. line 146** — callback: `fn_afterSave`
- args: `"GBN="+sGbn`

**3. line 415** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input2
- outDatasets: sDsGbn+"=ds_output"

## DTOs (Datasets)

### `ds_detail` (15 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 20 |
| 공제_대분류코드 | STRING | 10 |
| 공제_항목코드 | STRING | 10 |
| 공제_상세코드 | STRING | 10 |
| 공제구분 | STRING | 50 |
| 공제항목명 | STRING | 50 |
| 사용여부 | STRING | 1 |
| 단가 | BIGDECIMAL | 20 |
| 배송비 | BIGDECIMAL | 20 |
| 최소수량 | BIGDECIMAL | 20 |
| 최소금액 | BIGDECIMAL | 20 |
| 내용 | STRING | 100 |
| 비고 | STRING | 100 |
| 업체직접신청 | STRING | 50 |
| 순서 | INT | 11 |

### `ds_input2` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| MOD | STRING | 2 |
| 대분류코드 | STRING | 10 |
| 항목코드 | STRING | 10 |

### `ds_main` (15 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 20 |
| 공제_대분류코드 | STRING | 10 |
| 공제_항목코드 | STRING | 10 |
| 공제_상세코드 | STRING | 10 |
| 공제구분 | STRING | 50 |
| 공제항목명 | STRING | 50 |
| 사용여부 | STRING | 1 |
| 단가 | BIGDECIMAL | 20 |
| 배송비 | BIGDECIMAL | 20 |
| 최소수량 | BIGDECIMAL | 20 |
| 최소금액 | BIGDECIMAL | 20 |
| 내용 | STRING | 100 |
| 비고 | STRING | 100 |
| 업체직접신청 | STRING | 50 |
| 순서 | INT | 11 |

### `ds_middle` (15 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 20 |
| 공제_대분류코드 | STRING | 10 |
| 공제_항목코드 | STRING | 10 |
| 공제_상세코드 | STRING | 10 |
| 공제구분 | STRING | 50 |
| 공제항목명 | STRING | 50 |
| 사용여부 | STRING | 1 |
| 단가 | BIGDECIMAL | 20 |
| 배송비 | BIGDECIMAL | 20 |
| 최소수량 | BIGDECIMAL | 20 |
| 최소금액 | BIGDECIMAL | 20 |
| 내용 | STRING | 100 |
| 비고 | STRING | 100 |
| 업체직접신청 | STRING | 50 |
| 순서 | INT | 11 |

## UI Components

### Labels (15)
- `stc_09`: 20
- `stc_35`: 10
- `stc_05`: 15
- `stc_01`: 15
- `stc_02`: 15
- `stc_06`: 10
- `stc_40`: 15
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 공제 대분류
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `st_STitle00`: 공제 항목
- `st_STitle01`: 상세 항목
- `stc_06`: 10
- `sta_gridListCnt01`: [총 <b v='true'>0</b> 건]

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 공제구분 | 공제구분 |  |
| 2 | 공제항목명 | 공제항목명 |  |
| 3 | 사용여부 | 사용여부 |  |
| 4 | 순서 | 순서 |  |
|  | 대분류코드 | 공제_대분류코드 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 공제항목명 | 공제항목명 |  |
| 2 | 사용여부 | 사용여부 |  |
| 3 | 업체직접신청 | 업체직접신청 |  |
| 4 | 순서 | 순서 |  |
| 5 | 내용 | 내용 |  |
| 6 | 비고 | 비고 |  |
|  | 항목코드 | 공제_항목코드 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 공제항목명 | 공제항목명 |  |
| 2 | 사용여부 | 사용여부 |  |
| 3 | 업체직접신청 | 업체직접신청 |  |
| 4 | 순서 | 순서 |  |
| 5 | 단가 | 단가 |  |
| 6 | 배송비 | 배송비 |  |
| 7 | 최소수량 | 최소수량 |  |
| 8 | 최소금액 | 최소금액 |  |
| 9 | 내용 | 내용 |  |
| 10 | 비고 | 비고 |  |
|  | 상세코드 | 공제_상세코드 |  |

### Buttons (12)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **행삭제** → `btn_del`
- `btn_01`: **행추가** → `btn_add`
- `btn_04`: **행삭제** → `btn_del`
- `btn_03`: **행추가** → `btn_add`
- `btn_06`: **행삭제** → `btn_del`
- `btn_05`: **행추가** → `btn_add`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (9)

- **[business]** `(comSys.isDsUpdateChk(ds_middle)&&ds_middle.rowcount != 0)\|\|(comSys.isDsUpdateCh` → 공제항목 또는 상세항목이 수정되었습니다. 저장 먼저 하세요.
- **[business]** `ds_main.rowcount == 0) return; if((comSys.isDsUpdateChk(ds_main) &&ds_main.rowco` → 대분류 또는 상세항목이가 수정되었습니다. 저장 먼저 하세요.
- **[business]** `ds_middle.rowcount == 0) return; if((comSys.isDsUpdateChk(ds_main) &&ds_main.row` → 대분류 또는 공제항목이 수정되었습니다. 저장 먼저 하세요.
- **[business]** `comSys.isDsUpdateChk(ds_middle)\|\|comSys.isDsUpdateChk(ds_detail)` → 공제항목 또는 상세항목이 수정되었습니다. 저장 먼저 하세요.
- **[business]** `ds_middle.rowcount == 0) return; if(comSys.isDsUpdateChk(ds_main)\|\|comSys.isDsUp` → 대분류 또는 상세항목이가 수정되었습니다. 저장 먼저 하세요.
- **[business]** `ds_middle.rowcount == 0) return; if(comSys.isDsUpdateChk(ds_main)\|\|comSys.isDsUp` → 대분류 또는 공제항목이 수정되었습니다. 저장 먼저 하세요.
- **[business]** `comSys.isDsUpdateChk(ds_middle)` → 공제항목이 수정되었습니다. 저장 먼저 하세요.
- **[business]** `comSys.isDsUpdateChk(ds_detail)` → 상세항목이 수정되었습니다. 저장먼저하세요.
- **[business]** `comSys.isDsUpdateChk(ds_detail)` → 상세항목이 수정되었습니다. 저장먼저하세요.
