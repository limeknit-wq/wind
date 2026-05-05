# Pay\PayPersonDetailF.xfdl

## API Calls (1)

**1. line 58** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 수수료명 | STRING | 256 |
| 증권번호 | STRING | 256 |

### `ds_list` (33 cols)

| Column | Type | Size |
|---|---|---|
| 업적일자 | STRING | 256 |
| 지급일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터코드 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 팀명 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 수수료명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 상품명 | STRING | 256 |
| 회차 | STRING | 256 |
| 수수료구분 | STRING | 256 |
| 지급구분 | STRING | 256 |
| 납입보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 지급액 | STRING | 256 |
| 기지급일 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 마감구분 | STRING | 256 |
| 등록자 | STRING | 256 |
| 비고 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약자 | STRING | 256 |
| 수수료직급 | STRING | 256 |
| 비고2 | STRING | 256 |

## UI Components

### Labels (11)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority`: 기간
- `stc_05`: 15
- `stc_07`: 15
- `sta_state02`: 증권번호
- `stc_01`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10

### Input Controls (1)
- **Edit** (1): Edit01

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
| 19 | 수수료구분 | 수수료구분 |  |
| 20 | 지급구분 | 지급구분 |  |
| 21 | 납입보험료 | 납입보험료 |  |
| 22 | 환산보험료 | 환산보험료 |  |
| 23 | 지급액 | 지급액 |  |
| 24 | 기지급일 | 기지급일 |  |
| 25 | 상품종류 | 상품종류 |  |
| 26 | 마감구분 | 마감구분 |  |
| 27 | 등록자 | 등록자 |  |
| 28 | 비고 | 비고 |  |
| 29 | 계약일자 | 계약일자 |  |
| 30 | 계약자 | 계약자 |  |
| 31 | 수수료직급 | 수수료직급 |  |
|  | 업적일자 | 업적일자 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
