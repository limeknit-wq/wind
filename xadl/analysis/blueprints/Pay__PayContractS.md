# Pay\PayContractS.xfdl

## API Calls (1)

**1. line 96** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_code` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 10 |
| 코드명 | STRING | 50 |

### `ds_input` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 6 |
| 조회구분 | STRING | 50 |
| 점포코드 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 보험사코드 | STRING | 10 |
| 구분 | STRING | 10 |
| 상이자료조회 | STRING | 1 |
| 작업자 | STRING | 10 |
| 증권번호 | STRING | 50 |

### `ds_list` (33 cols)

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 6 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 직책코드 | STRING | 10 |
| 직책명 | STRING | 50 |
| 직급코드 | STRING | 10 |
| 직급명 | STRING | 50 |
| 위촉일자 | STRING | 10 |
| 해촉일자 | STRING | 10 |
| 위촉차월수 | INT | 10 |
| 실보험료 | BIGDECIMAL | 256 |
| 쉐어MC | BIGDECIMAL | 256 |
| MC_1차년도 | BIGDECIMAL | 256 |
| 지급액 | BIGDECIMAL | 256 |
| 지급율 | STRING | 50 |
| 수수료명 | STRING | 50 |
| 상품명 | STRING | 200 |
| 보험사코드 | STRING | 10 |
| 보험사명 | STRING | 50 |
| 증권번호 | STRING | 50 |
| 납입주기 | STRING | 50 |
| 회차 | STRING | 50 |
| 계약상태 | STRING | 50 |
| 쉐어율 | STRING | 50 |
| 본부코드 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지사코드 | STRING | 10 |
| 지사명 | STRING | 50 |
| 지점코드 | STRING | 10 |
| 지점명 | STRING | 50 |
| 팀코드 | STRING | 10 |
| 팀명 | STRING | 50 |
| 구분 | STRING | 50 |

## UI Components

### Labels (11)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_01`: 15
- `sta_sw00`: 증권번호
- `stc_40`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_05`: 15
- `sta_cdAuthority`: 지급년월
- `sta_sw`: 사원

### Input Controls (4)
- **Edit** (3): Edit00, edt_sw_cd, edt_sw_nm
- **CheckBox** (1): chk_jeGbn

### UI ↔ Dataset Bindings (3)
- `chk_jeGbn.value` ↔ `ds_input.재직여부`
- `edt_sw_cd.value` ↔ `ds_input.사원코드`
- `edt_sw_nm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 본부명 |  |
| 2 | 지점명 | 지점명 |  |
| 3 | 팀명 | 팀명 |  |
| 4 | 사원코드 | 사원코드 |  |
| 5 | 사원명 | 사원명 |  |
| 6 | 직책 | 직책명 |  |
| 7 | 보험사명 | 보험사명 |  |
| 8 | 증권번호 | 증권번호 |  |
| 9 | 납방 | 납입주기 |  |
| 10 | 회차 | 회차 |  |
| 11 | 계약상태 | 계약상태 |  |
| 12 | 상품명 | 상품명 |  |
| 13 | 수수료명 | 수수료명 |  |
| 14 | 보험료 | 실보험료 |  |
| 15 | MC | MC_1차년도 |  |
| 16 | 쉐어MC | 쉐어MC |  |
| 17 | 쉐어
 비율 | 쉐어율 |  |
| 18 | 지급율 | 지급율 |  |
| 19 | 지급액 | 지급액 |  |
|  | 지급년월 | 지급년월 |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initSw`: **..** → `div_search_btn_initSw_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
