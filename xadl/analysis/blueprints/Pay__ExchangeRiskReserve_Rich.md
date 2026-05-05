# Pay\ExchangeRiskReserve_Rich.xfdl

## API Calls (2)

**1. line 96** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: outDs+"=ds_output"

**2. line 186** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_detail=ds_output

## DTOs (Datasets)

### `ds_all` (24 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 재직구분명 | STRING | 100 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 회차 | INT | 6 |
| 지급구분 | STRING | 10 |
| 세전지급총액 | BIGDECIMAL | 20 |
| 적립율 | BIGDECIMAL | 9 |
| 당월적립액 | BIGDECIMAL | 20 |
| 누적적립액 | BIGDECIMAL | 20 |
| 이자액 | BIGDECIMAL | 20 |
| 누적이자액 | BIGDECIMAL | 20 |
| 이자과세 | BIGDECIMAL | 20 |
| 예상세후수령액 | BIGDECIMAL | 20 |
| 지급액 | BIGDECIMAL | 20 |
| 지급율 | BIGDECIMAL | 9 |
| 비고 | STRING | 200 |
| 등록일자 | STRING | 10 |
| 업적년월 | STRING | 6 |
| 본부코드 | STRING | 10 |

### `ds_detail` (13 cols)

| Column | Type | Size |
|---|---|---|
| 회차 | INT | 6 |
| 지급구분 | STRING | 10 |
| 세전지급총액 | BIGDECIMAL | 20 |
| 적립율 | BIGDECIMAL | 9 |
| 당월적립액 | BIGDECIMAL | 20 |
| 누적적립액 | BIGDECIMAL | 20 |
| 이자액 | BIGDECIMAL | 20 |
| 누적이자액 | BIGDECIMAL | 20 |
| 이자과세 | BIGDECIMAL | 20 |
| 예상세후수령액 | BIGDECIMAL | 20 |
| 지급율 | BIGDECIMAL | 9 |
| 지급액 | BIGDECIMAL | 20 |
| 등록일자 | STRING | 10 |

### `ds_input` (9 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 조회구분 | STRING | 10 |
| 사업단코드 | STRING | 10 |
| 본부코드 | STRING | 10 |
| 지점코드 | STRING | 10 |
| 센터코드 | STRING | 10 |
| 팀코드 | STRING | 10 |
| 시작년월 | STRING | 10 |
| 종료년월 | STRING | 10 |
| 사원코드 | STRING | 10 |

### `ds_list` (10 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 재직구분명 | STRING | 100 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 누적적립액 | BIGDECIMAL | 20 |
| 누적이자액 | BIGDECIMAL | 20 |

## UI Components

### Labels (20)
- `st_STitle`: 사원별 적립내역
- `st_STitle00`: 상세내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 위험예치준비금
- `stc_40`: 10
- `sta_gbnDt01`: 사원
- `sta_gbnDt00`: 기준년월
- `stc_05`: 15
- `stc_23`: 5
- `stc_00`: 15
- `stc_02`: 15
- `stc_35`: 10
- `stc_09`: 20
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_04`: 10
- `stc_21`: ※ 사원별 위험예치준비금 TAB은 한달치만 조회가 가능하며, 전체 위험예치준비금 TAB은 기간조회가 가능합니다.
- `stc_19`: 10

### Input Controls (2)
- **Edit** (2): edt_empNm, edt_empNo

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원코드 |  |
| 1 | 사원코드 | 사원코드 |  |
| 2 | 재직
 구분 | 사원명 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 본부 | 재직구분명 |  |
| 3 | 재직
 구분 | 재직구분명 |  |
| 4 | 지점 | 본부명 |  |
| 4 | 본부 | 본부명 |  |
| 5 | 센터 | 지점명 |  |
| 5 | 지점 | 지점명 |  |
| 6 | 팀 | 센터명 |  |
| 6 | 센터 | 센터명 |  |
| 7 | 누적적립액 | 팀명 |  |
| 7 | 팀 | 팀명 |  |
| 8 | 누적이자액 | 회차 |  |
| 8 | 회차 | 회차 |  |
| 9 | 지급
 구분 | 지급구분 |  |
| 10 | 세전지급총액 | 세전지급총액 |  |
| 11 | 적립율 | 적립율 |  |
| 12 | 당월적립액 | 당월적립액 |  |
| 13 | 누적적립액 | 누적적립액 |  |
| 14 | 이자액 | 이자액 |  |
| 15 | 누적 이자액 | 누적이자액 |  |
| 16 | 이자과세 | 이자과세 |  |
| 17 | 예상 세후수령액 | 예상세후수령액 |  |
| 18 | 지급율 | 지급율 | 0.000 |
| 19 | 지급액 | 지급액 |  |
| 20 | 등록일자 | 등록일자 |  |
|  | 사원코드 | 업적년월 | @@@@-@@ |
|  | 업적년월 | 업적년월 | @@@@-@@ |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 회차 | 회차 |  |
| 2 | 지급
 구분 | 지급구분 |  |
| 3 | 세전지급총액 | 세전지급총액 |  |
| 4 | 적립율 | 적립율 |  |
| 5 | 당월적립액 | 당월적립액 |  |
| 6 | 누적적립액 | 누적적립액 |  |
| 7 | 이자액 | 이자액 |  |
| 8 | 누적이자액 | 누적이자액 |  |
| 9 | 이자과세 | 이자과세 |  |
| 10 | 예상 세후수령액 | 예상세후수령액 |  |
| 11 | 지급율 | 지급율 | 0.000 |
| 12 | 지급액 | 지급액 |  |
| 13 | 등록일자 | 등록일자 |  |
|  | 업적년월 | 업적년월 | @@@@-@@ |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initSawon`: **..** → `btn_initSawon_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
