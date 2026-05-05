# Pay\PayJisaTotalDetailF.xfdl

## API Calls (1)

**1. line 48** — callback: `fn_afterSearch`
- args: `"업적년월="+div_search.cp_monthCal_btn00.getData()`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시작일자 | STRING | 10 |
| 종료일자 | STRING | 10 |
| 사업단코드 | STRING | 50 |
| 본부코드 | STRING | 50 |
| 지점코드 | STRING | 50 |
| 센터코드 | STRING | 50 |
| 사원코드 | STRING | 10 |

### `ds_list` (36 cols)

| Column | Type | Size |
|---|---|---|
| 사업단코드 | STRING | 10 |
| 사업단 | STRING | 80 |
| 교보생명 | BIGDECIMAL | 40 |
| 한화생명 | BIGDECIMAL | 40 |
| 동양생명 | BIGDECIMAL | 40 |
| 동부생명 | BIGDECIMAL | 40 |
| 미래에셋 | BIGDECIMAL | 40 |
| 삼성생명 | BIGDECIMAL | 40 |
| 메트라이프 | BIGDECIMAL | 40 |
| 신한생명 | BIGDECIMAL | 40 |
| KDB생명 | BIGDECIMAL | 40 |
| 라이나생명 | BIGDECIMAL | 40 |
| 흥국생명 | BIGDECIMAL | 40 |
| ABL생명 | BIGDECIMAL | 40 |
| NH생명 | BIGDECIMAL | 40 |
| 현대라이프 | BIGDECIMAL | 40 |
| PCA생명 | BIGDECIMAL | 40 |
| AIA생명 | BIGDECIMAL | 40 |
| 우리아비바 | BIGDECIMAL | 40 |
| KB생명 | BIGDECIMAL | 40 |
| ING생명 | BIGDECIMAL | 40 |
| IBK연금 | BIGDECIMAL | 40 |
| 생보계 | BIGDECIMAL | 40 |
| 메리츠화재 | BIGDECIMAL | 40 |
| LIG손보 | BIGDECIMAL | 40 |
| 삼성화재 | BIGDECIMAL | 40 |
| 흥국화재 | BIGDECIMAL | 40 |
| 동부화재 | BIGDECIMAL | 40 |
| 한화손보 | BIGDECIMAL | 40 |
| 현대해상 | BIGDECIMAL | 40 |
| 롯데손보 | BIGDECIMAL | 40 |
| MG손보 | BIGDECIMAL | 40 |
| AIG손보 | BIGDECIMAL | 40 |
| 농협손보 | BIGDECIMAL | 40 |
| 손보계 | BIGDECIMAL | 40 |
| 수수료계 | BIGDECIMAL | 40 |

## UI Components

### Labels (9)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority`: 업적년월
- `Static00`: << 사업단, 보험사별 수수료 총괄표
- `stc_01`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단 | 사업단 |  |
| 2 | 교보생명 | 교보생명 |  |
| 3 | 한화생명 | 한화생명 |  |
| 4 | 동양생명 | 동양생명 |  |
| 5 | 동부생명 | 동부생명 |  |
| 6 | 미래에셋 | 미래에셋 |  |
| 7 | 삼성생명 | 삼성생명 |  |
| 8 | 메트라이프 | 메트라이프 |  |
| 9 | 신한생명 | 신한생명 |  |
| 10 | KDB생명 | KDB생명 |  |
| 11 | 라이나생명 | 라이나생명 |  |
| 12 | 흥국생명 | 흥국생명 |  |
| 13 | ABL생명 | ABL생명 |  |
| 14 | NH생명 | NH생명 |  |
| 15 | 현대라이프 | 현대라이프 |  |
| 16 | PCA생명 | PCA생명 |  |
| 17 | AIA생명 | AIA생명 |  |
| 18 | 우리아비바 | 우리아비바 |  |
| 19 | KB생명 | KB생명 |  |
| 20 | ING생명 | ING생명 |  |
| 21 | IBK연금 | IBK연금 |  |
| 22 | 생보계 | 생보계 |  |
| 23 | 메리츠화재 | 메리츠화재 |  |
| 24 | LIG손보 | LIG손보 |  |
| 25 | 삼성화재 | 삼성화재 |  |
| 26 | 흥국화재 | 흥국화재 |  |
| 27 | 동부화재 | 동부화재 |  |
| 28 | 한화손보 | 한화손보 |  |
| 29 | 현대해상 | 현대해상 |  |
| 30 | 롯데손보 | 롯데손보 |  |
| 31 | MG손보 | MG손보 |  |
| 32 | AIG손보 | AIG손보 |  |
| 33 | 농협손보 | 농협손보 |  |
| 34 | 손보계 | 손보계 |  |
| 35 | 수수료계 | 수수료계 |  |
|  | 사업단코드 | 사업단코드 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
