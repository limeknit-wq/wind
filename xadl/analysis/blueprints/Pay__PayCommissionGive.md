# Pay\PayCommissionGive.xfdl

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
| 상이자료조회 | STRING | 1 |
| 작업자 | STRING | 10 |
| 증권번호 | STRING | 50 |
| 지급구분 | STRING | 10 |

### `ds_list` (42 cols)

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 6 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 보험사코드 | STRING | 10 |
| 보험사명 | STRING | 50 |
| 증권번호 | STRING | 50 |
| 계약상태 | STRING | 50 |
| 회차 | INT | 10 |
| 수수료코드 | STRING | 10 |
| 수수료명 | STRING | 50 |
| 직책코드 | STRING | 10 |
| 직책명 | STRING | 50 |
| 직급코드 | STRING | 10 |
| 직급명 | STRING | 50 |
| 신계약보험료 | BIGDECIMAL | 256 |
| 신계약MC | BIGDECIMAL | 256 |
| 유지MC | BIGDECIMAL | 256 |
| 지급액 | BIGDECIMAL | 256 |
| 쉐어율 | STRING | 10 |
| 지급율 | STRING | 10 |
| 납입주기 | STRING | 10 |
| 납기코드 | STRING | 10 |
| 위촉일자 | STRING | 10 |
| 해촉일자 | STRING | 10 |
| 위촉차월수 | INT | 10 |
| 해촉차월수 | INT | 10 |
| 본인고액구분 | STRING | 50 |
| 보종코드 | STRING | 50 |
| 보종명 | STRING | 50 |
| 상품명 | STRING | 250 |
| 본부코드 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지사코드 | STRING | 10 |
| 지사명 | STRING | 50 |
| 지점코드 | STRING | 10 |
| 지점명 | STRING | 50 |
| 팀코드 | STRING | 10 |
| 팀명 | STRING | 50 |
| 지급구분 | STRING | 50 |
| MLK지급커미션 | BIGDECIMAL | 256 |
| MLK커미션지급율 | STRING | 50 |
| MLK당월납입횟수 | INT | 10 |

## UI Components

### Labels (22)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 지급년월
- `sta_sw`: 사원
- `stc_04`: 15
- `stc_05`: 15
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_02`: 15
- `stc_03`: 15
- `sta_sw00`: 증권번호
- `stc_06`: 15
- `stc_07`: 15
- `sta_cdAuthority01`: 지급구분
- `stc_08`: 15
- `stc_40`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_05`: 15

### Input Controls (6)
- **Edit** (3): edt_sw_cd, edt_sw_nm, Edit00
- **Combo** (1): cbo_JigubGbn
- **CheckBox** (2): chk_diffGbn, chk_jeGbn

### UI ↔ Dataset Bindings (3)
- `div_search.edt_sw_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_sw_nm.value` ↔ `ds_input.사원명`
- `chk_jeGbn.value` ↔ `ds_input.재직여부`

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
| 10 | 납기 | 납기코드 |  |
| 11 | 회차 | 회차 |  |
| 12 | 계약상태 | 계약상태 |  |
| 13 | 상품구분 | 보종명 |  |
| 14 | 상품명 | 상품명 |  |
| 15 | 본인/고액
 구분 | 본인고액구분 |  |
| 16 | 신계약
 보험료 | 신계약보험료 |  |
| 17 | 신게약MC | 신계약MC |  |
| 18 | 유지MC | 유지MC |  |
| 19 | 쉐어
 비율 | 쉐어율 |  |
| 20 | 지급율 | 지급율 |  |
| 21 | 지급액 | 지급액 |  |
| 22 | 지급
 구분 | 지급구분 |  |
| 23 | MLK
 지급액 | MLK지급커미션 |  |
| 24 | MLK
 지급율 | MLK커미션지급율 |  |
| 25 | MLK
 납입횟수 | MLK당월납입횟수 |  |
|  | 지급년월 | 지급년월 |  |

### Buttons (7)
- `btn_initSw`: **..** → `div_search_btn_initSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
