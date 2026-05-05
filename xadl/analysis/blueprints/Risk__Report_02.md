# Risk\Report_02.xfdl

## API Calls (3)

**1. line 80** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 135** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_genDate=ds_output

**3. line 167** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_genDate` (2 cols)

| Column | Type | Size |
|---|---|---|
| 최종년도 | STRING | 256 |
| 최종분기 | STRING | 256 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 기준년도 | STRING | 256 |
| 기준분기 | STRING | 256 |

### `ds_list` (40 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 80 |
| 지점명 | STRING | 100 |
| 지점코드 | STRING | 20 |
| 교보생명 | BIGDECIMAL | 40 |
| DB생명 | BIGDECIMAL | 40 |
| 동양생명 | BIGDECIMAL | 40 |
| 흥국생명 | BIGDECIMAL | 40 |
| KDB생명 | BIGDECIMAL | 40 |
| 미래에셋생명 | BIGDECIMAL | 40 |
| 한화생명 | BIGDECIMAL | 40 |
| 삼성생명 | BIGDECIMAL | 40 |
| AIA생명 | BIGDECIMAL | 40 |
| ABL생명 | BIGDECIMAL | 40 |
| (구)신한생명 | BIGDECIMAL | 40 |
| 메트라이프 | BIGDECIMAL | 40 |
| DGB생명 | BIGDECIMAL | 40 |
| 라이나생명 | BIGDECIMAL | 40 |
| NH생명 | BIGDECIMAL | 40 |
| 신한라이프 | BIGDECIMAL | 40 |
| KB라이프 | BIGDECIMAL | 40 |
| 처브라이프생명 | BIGDECIMAL | 40 |
| 푸르덴셜생명 | BIGDECIMAL | 40 |
| IBK연금 | BIGDECIMAL | 40 |
| 카디프생명 | BIGDECIMAL | 40 |
| 생보소계 | BIGDECIMAL | 40 |
| KB손보 | BIGDECIMAL | 40 |
| DB손보 | BIGDECIMAL | 40 |
| MG손보 | BIGDECIMAL | 40 |
| AIG손보 | BIGDECIMAL | 40 |
| 메리츠화재 | BIGDECIMAL | 40 |
| 한화손보 | BIGDECIMAL | 40 |
| 현대해상 | BIGDECIMAL | 40 |
| 흥국화재 | BIGDECIMAL | 40 |
| 롯데손보 | BIGDECIMAL | 40 |
| 삼성화재 | BIGDECIMAL | 40 |
| 하나손보 | BIGDECIMAL | 40 |
| 농협손보 | BIGDECIMAL | 40 |
| 처브손보 | BIGDECIMAL | 40 |
| 손보소계 | BIGDECIMAL | 40 |
| 합계 | BIGDECIMAL | 40 |

## UI Components

### Labels (11)
- `stc_40`: 15
- `stc_09`: 20
- `stc_35`: 10
- `stc_27`: 10
- `sta_FP03`: 최종추출년월 : 
- `sta_riceiveDT00`: 기준분기
- `stc_00`: 15
- `stc_01`: 15
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `st_STitle`: 지점.보험사별 수수료 현황

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단명 | 사업단명 |  |
| 2 | 지점명 | 지점명 |  |
| 3 | 지점코드 | 지점코드 |  |
| 4 | 생명보험 수수료 당분기 (누계) | 한화생명 |  |
| 4 | 1 | 한화생명 |  |
| 4 | 한화생명 | 한화생명 |  |
| 5 | 2 | 삼성생명 |  |
| 5 | 삼성생명 | 삼성생명 |  |
| 6 | 3 | 교보생명 |  |
| 6 | 교보생명 | 교보생명 |  |
| 7 | 4 | 흥국생명 |  |
| 7 | 흥국생명 | 흥국생명 |  |
| 8 | 5 | 현대라이프 |  |
| 8 | 현대라이프 | 현대라이프 |  |
| 9 | 6 | (구)신한생명 |  |
| 9 | (구)신한생명 | (구)신한생명 |  |
| 10 | 7 | iM라이프 |  |
| 10 | iM라이프 | iM라이프 |  |
| 11 | 8 | KDB생명 |  |
| 11 | KDB생명 | KDB생명 |  |
| 12 | 9 | KB생명 |  |
| 12 | KB생명
 (~202303) | KB생명 |  |
| 13 | 10 | KB라이프 |  |
| 13 | KB라이프 | KB라이프 |  |
| 14 | 11 | 미래에셋생명 |  |
| 14 | 미래에셋생명 | 미래에셋생명 |  |
| 15 | 12 | DB생명 |  |
| 15 | DB생명 | DB생명 |  |
| 16 | 13 | 동양생명 |  |
| 16 | 동양생명 | 동양생명 |  |
| 17 | 14 | 하나생명 |  |
| 17 | 하나생명 | 하나생명 |  |
| 18 | 15 | NH생명 |  |
| 18 | NH생명 | NH생명 |  |
| 19 | 16 | ABL생명 |  |
| 19 | ABL생명 | ABL생명 |  |
| 20 | 17 | PCA생명 |  |
| 20 | PCA생명 | PCA생명 |  |
| 21 | 18 | 처브라이프생명 |  |
| 21 | 처브라이프생명 | 처브라이프생명 |  |
| 22 | 19 | 신한라이프 |  |
| 22 | 신한라이프 | 신한라이프 |  |
| 23 | 20 | AIA생명 |  |
| 23 | AIA생명 | AIA생명 |  |
| 24 | 21 | 카디프생명 |  |
| 24 | BNP카디프생명 | 카디프생명 |  |
| 25 | 22 | 푸르덴셜생명 |  |
| 25 | 푸르덴셜생명 | 푸르덴셜생명 |  |
| 26 | 23 | 라이나생명 |  |
| 26 | 라이나생명 | 라이나생명 |  |
| 27 | 24 | 메트라이프 |  |
| 27 | 메트라이프 | 메트라이프 |  |
| 28 | 25 | IBK연금 |  |
| 28 | IBK연금 | IBK연금 |  |
| 29 | 26 | 교보라이프플래닛 |  |
| 29 | 교보
 라이프플래닛 | 교보라이프플래닛 |  |
| 30 | 27 | 생보소계 |  |
| 30 | 생보소계 | 생보소계 |  |
| 31 | 손해보험 수수료 당분기 (누계) | 메리츠화재 |  |
| 31 | 28 | 메리츠화재 |  |
| 31 | 메리츠화재 | 메리츠화재 |  |
| 32 | 29 | 한화손보 |  |
| 32 | 한화손보 | 한화손보 |  |
| 33 | 30 | 롯데손보 |  |
| 33 | 롯데손보 | 롯데손보 |  |
| 34 | 31 | MG손보 |  |
| 34 | MG손보 | MG손보 |  |
| 35 | 32 | 흥국화재 |  |
| 35 | 흥국화재 | 흥국화재 |  |
| 36 | 33 | 삼성화재 |  |
| 36 | 삼성화재 | 삼성화재 |  |
| 37 | 34 | 현대해상 |  |
| 37 | 현대해상 | 현대해상 |  |
| 38 | 35 | KB손보 |  |
| 38 | KB손보 | KB손보 |  |
| 39 | 36 | DB손보 |  |
| 39 | DB손보 | DB손보 |  |
| 40 | 37 | 농협손보 |  |
| 40 | 농협손보 | 농협손보 |  |
| 41 | 38 | AIG손보 |  |
| 41 | AIG손보 | AIG손보 |  |
| 42 | 39 | 라이나손보 |  |
| 42 | 라이나손보 | 라이나손보 |  |
| 43 | 40 | 하나손보 |  |
| 43 | 하나손보 | 하나손보 |  |
| 44 | 41 | 미쓰이스미모토해 |  |
| 44 | 미쓰이스
 미모토해 | 미쓰이스미모토해 |  |
| 45 | 42 | DaS법률비용 |  |
| 45 | DAS법률비용 | DaS법률비용 |  |
| 46 | 43 | 더케이손보 |  |
| 46 | 더케이손보 | 더케이손보 |  |
| 47 | 44 | AXA손보 |  |
| 47 | AXA손보 | AXA손보 |  |
| 48 | 45 | 서울보증보험 |  |
| 48 | 서울보증보험 | 서울보증보험 |  |
| 49 | 46 | 손보소계 |  |
| 49 | 손보소계 | 손보소계 |  |
| 50 | 전체 (누계) | 합계 |  |
| 50 | 47 | 합계 |  |
| 50 | 합계 | 합계 |  |
|  | 번호 | (expr) |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **지점보험사별 수수료 추출** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
