# Pay\PayDetailF.xfdl

## API Calls (1)

**1. line 96** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (13 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 수수료명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |

### `ds_list` (33 cols)

| Column | Type | Size |
|---|---|---|
| 업적일자 | STRING | 8 |
| 지급일자 | STRING | 10 |
| 사원코드 | STRING | 15 |
| 사원명 | STRING | 40 |
| 본부코드 | STRING | 15 |
| 본부명 | STRING | 80 |
| 지사코드 | STRING | 15 |
| 지사명 | STRING | 80 |
| 지점코드 | STRING | 15 |
| 지점명 | STRING | 80 |
| 센터코드 | STRING | 15 |
| 센터명 | STRING | 80 |
| 팀코드 | STRING | 15 |
| 팀명 | STRING | 80 |
| 보험사명 | STRING | 40 |
| 수수료명 | STRING | 50 |
| 증권번호 | STRING | 50 |
| 상품명 | STRING | 200 |
| 회차 | INT | 11 |
| 수수료구분 | STRING | 20 |
| 지급구분 | STRING | 20 |
| 납입보험료 | BIGDECIMAL | 20 |
| 환산보험료 | BIGDECIMAL | 20 |
| 지급액 | BIGDECIMAL | 20 |
| 기지급일 | STRING | 10 |
| 상품종류 | STRING | 30 |
| 마감구분 | STRING | 20 |
| 등록자 | STRING | 15 |
| 비고 | STRING | 200 |
| 계약일자 | STRING | 10 |
| 계약자 | STRING | 100 |
| 수수료직급 | STRING | 1 |
| 비고2 | STRING | 1 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (24)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 기간
- `sta_sw`: 사원
- `stc_04`: 15
- `stc_05`: 15
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_02`: 15
- `sta_sw00`: 수수료명
- `stc_03`: 15
- `stc_06`: 15
- `stc_07`: 15
- `sta_state02`: 증권번호
- `sta_ynRetire`: 보험사
- `stc_14`: 15
- `stc_08`: 15
- `stc_10`: 15
- `stc_01`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10

### Input Controls (7)
- **Edit** (3): edt_SawonCd, edt_SawonNm, Edit01
- **Combo** (2): cbo_YN02, cbo_insure
- **Radio** (1): rdo_insGbn
- **CheckBox** (1): chk_jeGbn

### Combo/Radio Options
- **rdo_insGbn** (Radio): 전체 | L=생보 | N=손보

### UI ↔ Dataset Bindings (3)
- `chk_jeGbn.value` ↔ `ds_input.재직여부`
- `div_search.edt_SawonCd.value` ↔ `ds_input.사원코드`
- `div_search.edt_SawonNm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지급일자 | 지급일자 | ####-## |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 본부코드 | 본부코드 |  |
| 5 | 본부명 | 본부명 |  |
| 6 | 지사코드 | 지사코드 |  |
| 7 | 지사명 | 지사명 |  |
| 8 | 지점코드 | 지점코드 |  |
| 9 | 지점명 | 지점명 |  |
| 10 | 센터(팀)코드 | 센터코드 |  |
| 11 | 센터(팀)명 | 센터명 |  |
| 12 | 팀코드 | 팀코드 |  |
| 13 | 팀명 | 팀명 |  |
| 14 | 보험사명 | 보험사명 |  |
| 15 | 수수료명 | 수수료명 |  |
| 16 | 증권번호 | 증권번호 |  |
| 17 | 상품명 | 상품명 |  |
| 18 | 회차 | 회차 |  |
| 19 | 수금사원코드 | 수금사원코드 |  |
| 20 | 수금사원명 | 수금사원명 |  |
| 21 | 수수료구분 | 수수료구분 |  |
| 22 | 지급구분 | 지급구분 |  |
| 23 | 납입보험료 | 납입보험료 |  |
| 24 | 환산보험료 | 환산보험료 |  |
| 25 | 지급액 | 지급액 |  |
| 26 | 기지급일 | 기지급일 |  |
| 27 | 상품종류 | 상품종류 |  |
| 28 | 마감구분 | 마감구분 |  |
| 29 | 등록자 | 등록자 |  |
| 30 | 비고 | 비고 |  |
| 31 | 계약일자 | 계약일자 |  |
| 32 | 계약자 | 계약자 |  |
| 33 | 수수료직급 | 수수료직급 |  |
|  | 업적일자 | 업적일자 |  |

### Buttons (8)
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_CSV`: **CSV** → `fn_csv`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
