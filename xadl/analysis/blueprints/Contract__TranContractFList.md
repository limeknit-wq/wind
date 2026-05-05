# Contract\TranContractFList.xfdl

## API Calls (1)

**1. line 93** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (8 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 조직기준 | STRING | 256 |
| 이관일자시작 | STRING | 256 |
| 이관일자종료 | STRING | 256 |
| 이관보낸수금사원코드 | STRING | 256 |
| 이관받은수금사원코드 | STRING | 256 |
| 이관구분 | STRING | 256 |
| 이관사유 | STRING | 256 |

### `ds_list` (34 cols)

| Column | Type | Size |
|---|---|---|
| 증권번호 | STRING | 20 |
| 수금_본부명 | STRING | 50 |
| 수금_지점명 | STRING | 50 |
| 수금_사원명 | STRING | 40 |
| 수금_사용인코드 | STRING | 256 |
| 이전_본부명 | STRING | 50 |
| 이전_지점명 | STRING | 50 |
| 이전사원코드 | STRING | 10 |
| 이전_사원명 | STRING | 40 |
| 이전_사용인코드 | STRING | 256 |
| 보험사명 | STRING | 40 |
| 상품명 | STRING | 200 |
| 납입보험료 | BIGDECIMAL | 18 |
| 환산보험료 | BIGDECIMAL | 18 |
| 납입주기 | STRING | 10 |
| 계약일자 | STRING | 8 |
| 만기일자 | STRING | 8 |
| 계약상태명 | STRING | 100 |
| 수납상태 | STRING | 100 |
| 계약자명 | STRING | 80 |
| 주피보험자명 | STRING | 80 |
| 계약사원코드 | STRING | 10 |
| 조직명 | STRING | 50 |
| 수금사원코드 | STRING | 10 |
| 모집사원코드 | STRING | 10 |
| 모집_사원명 | STRING | 40 |
| 최종납입일 | STRING | 8 |
| 최종납입월도 | STRING | 8 |
| 계약구분 | STRING | 10 |
| 수정일자 | STRING | 8 |
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 보험사코드 | STRING | 10 |
| 보종코드 | STRING | 10 |

### `innerdataset` (6 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (30)
- `st_STitle00`: 이관 수금사원 조회
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_18`: 20
- `stc_02`: 10
- `stc_12`: 5
- `stc_13`: 20
- `sta_dept00`: 이관일자
- `stc_06`: 15
- `stc_10`: 15
- `sta_dept02`: 이관사유
- `stc_11`: 15
- `stc_01`: 15
- `sta_ynRetire02`: 조직기준
- `stc_14`: 15
- `stc_15`: 20
- `stc_16`: 5
- `sta_dept03`: 이관구분
- `stc_17`: 15
- `stc_04`: 15
- `stc_03`: 15
- `sta_recruitFP`: 이관받은사원
- `sta_recruitFP00`: 이관보낸사원
- `stc_05`: 15
- `stc_40`: 15
- `stc_00`: 3

### Input Controls (7)
- **Edit** (4): edt_sawon_cd, edt_sawon_nm, edt_sawon_cd00, edt_sawon_nm00
- **Combo** (1): Combo03
- **Radio** (2): Radio00, Radio01

### Combo/Radio Options
- **Radio00** (Radio): 01=이관받은사원조직(현) | 02=이관보낸사원조직(이전)
- **Radio01** (Radio): A=본사Data | B=사업단Data

### Grid Columns

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | (현) 수금자 | 수금_본부명 |  |
| 1 | 본부 | 수금_본부명 |  |
| 2 | 지점 | 수금_지점명 |  |
| 3 | 사번 | 수금사원코드 |  |
| 4 | 이름 | 수금_사원명 |  |
| 5 | 사용인코드 | 수금_사용인코드 |  |
| 6 | (이전) 수금자 | 이전_본부명 |  |
| 6 | 본부 | 이전_본부명 |  |
| 7 | 지점 | 이전_지점명 |  |
| 8 | 사번 | 이전사원코드 |  |
| 9 | 이름 | 이전_사원명 |  |
| 10 | 사용인코드 | 이전_사용인코드 |  |
| 11 | 증권번호 | 증권번호 |  |
| 12 | 모집사원명 | 모집_사원명 |  |
| 13 | 수금사원명 | 수금_사원명 |  |
| 14 | 보험사명 | 보험사명 |  |
| 15 | 상품명 | 상품명 |  |
| 16 | 종류 | 보종코드 |  |
| 17 | 납입보험료 | 납입보험료 |  |
| 18 | 환산보험료 | 환산보험료 |  |
| 19 | 납입방법 | 납입주기 |  |
| 20 | 계약일자 | 계약일자 |  |
| 21 | 만기일자 | 만기일자 |  |
| 22 | 계약상태 | 계약상태명 |  |
| 23 | 수납상태 | 수납상태 |  |
| 24 | 계약자 | 계약자명 |  |
| 25 | 피보험자 | 주피보험자명 |  |
| 26 | 최종납입일자 | 최종납입일 |  |
| 27 | 최종납입월도 | 최종납입월도 | yyyy-MM |
|  | No |  |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점 | 수금_지점명 |  |
| 2 | 사번 | 수금사원코드 |  |
| 3 | 이름 | 수금_사원명 |  |
| 4 | 사용인코드 | 수금_사용인코드 |  |
| 5 | (이전) 수금자 | 이전_본부명 |  |
| 5 | 본부 | 이전_본부명 |  |
| 6 | 지점 | 이전_지점명 |  |
| 7 | 사번 | 이전사원코드 |  |
| 8 | 이름 | 이전_사원명 |  |
| 9 | 사용인코드 | 이전_사용인코드 |  |
| 10 | 증권번호 | 증권번호 |  |
| 11 | 모집사원명 | 모집_사원명 |  |
| 12 | 수금사원명 | 수금_사원명 |  |
| 13 | 보험사명 | 보험사명 |  |
| 14 | 상품명 | 상품명 |  |
| 15 | 종류 | 보종코드 |  |
| 16 | 납입보험료 | 납입보험료 |  |
| 17 | 환산보험료 | 환산보험료 |  |
| 18 | 납입방법 | 납입주기 |  |
| 19 | 계약일자 | 계약일자 |  |
| 20 | 만기일자 | 만기일자 |  |
| 21 | 계약상태 | 계약상태명 |  |
| 22 | 수납상태 | 수납상태 |  |
| 23 | 계약자 | 계약자명 |  |
| 24 | 피보험자 | 주피보험자명 |  |
| 25 | 최종납입일자 | 최종납입일 |  |
| 26 | 최종납입월도 | 최종납입월도 | yyyy-MM |
|  | (현) 수금자 | 수금_본부명 |  |
|  | 본부 | 수금_본부명 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_initSawon00`: **..** → `div_search_btn_initSawon00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
