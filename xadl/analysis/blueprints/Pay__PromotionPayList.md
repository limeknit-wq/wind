# Pay\PromotionPayList.xfdl

## API Calls (1)

**1. line 52** — callback: `fn_afterSearch`
- args: `"업적년월="+sYYMM+" 점포코드="+sDeptCd`
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_list` (75 cols)

| Column | Type | Size |
|---|---|---|
| 지역코드 | STRING | 10 |
| 지역명 | STRING | 50 |
| 관리지사코드 | STRING | 10 |
| 관리지사명 | STRING | 50 |
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 50 |
| NO_SORT1 | INT | 11 |
| NO_SORT2 | INT | 11 |
| 순서3 | STRING | 20 |
| 생손보전체_월납P | BIGDECIMAL | 20 |
| 생손보전체_프로모션 | BIGDECIMAL | 20 |
| 생보전체_월납P | BIGDECIMAL | 20 |
| 생보전체_프로모션 | BIGDECIMAL | 20 |
| 손보전체_월납P | BIGDECIMAL | 20 |
| 손보전체_프로모션 | BIGDECIMAL | 20 |
| 교보생명_월납P | BIGDECIMAL | 20 |
| 교보생명_프로모션 | BIGDECIMAL | 20 |
| 삼성생명_월납P | BIGDECIMAL | 20 |
| 삼성생명_프로모션 | BIGDECIMAL | 20 |
| 한화생명_월납P | BIGDECIMAL | 20 |
| 한화생명_프로모션 | BIGDECIMAL | 20 |
| KDB생명_월납P | BIGDECIMAL | 20 |
| KDB생명_프로모션 | BIGDECIMAL | 20 |
| 동양생명_월납P | BIGDECIMAL | 20 |
| 동양생명_프로모션 | BIGDECIMAL | 20 |
| 동부생명_월납P | BIGDECIMAL | 20 |
| 동부생명_프로모션 | BIGDECIMAL | 20 |
| 메트라이프생명_월납P | BIGDECIMAL | 20 |
| 메트라이프생명_프로모션 | BIGDECIMAL | 20 |
| 농협생명_월납P | BIGDECIMAL | 20 |
| 농협생명_프로모션 | BIGDECIMAL | 20 |
| 라이나생명_월납P | BIGDECIMAL | 20 |
| 라이나생명_프로모션 | BIGDECIMAL | 20 |
| 흥국생명_월납P | BIGDECIMAL | 20 |
| 흥국생명_프로모션 | BIGDECIMAL | 20 |
| 미래에셋_월납P | BIGDECIMAL | 20 |
| 미래에셋_프로모션 | BIGDECIMAL | 20 |
| 신한생명_월납P | BIGDECIMAL | 20 |
| 신한생명_프로모션 | BIGDECIMAL | 20 |
| AIA생명_월납P | BIGDECIMAL | 20 |
| AIA생명_프로모션 | BIGDECIMAL | 20 |
| 알리안츠생명_월납P | BIGDECIMAL | 20 |
| 알리안츠생명_프로모션 | BIGDECIMAL | 20 |
| DGB생명_월납P | BIGDECIMAL | 20 |
| DGB생명_프로모션 | BIGDECIMAL | 20 |
| PCA생명_월납P | BIGDECIMAL | 20 |
| PCA생명_프로모션 | BIGDECIMAL | 20 |
| 현대라이프_월납P | BIGDECIMAL | 20 |
| 현대라이프_프로모션 | BIGDECIMAL | 20 |
| ING생명_월납P | BIGDECIMAL | 20 |
| ING생명_프로모션 | BIGDECIMAL | 20 |
| KB생명_월납P | BIGDECIMAL | 20 |
| KB생명_프로모션 | BIGDECIMAL | 20 |
| KB손보_월납P | BIGDECIMAL | 20 |
| KB손보_프로모션 | BIGDECIMAL | 20 |
| 동부화재_월납P | BIGDECIMAL | 20 |
| 동부화재_프로모션 | BIGDECIMAL | 20 |
| 현대해상_월납P | BIGDECIMAL | 20 |
| 현대해상_프로모션 | BIGDECIMAL | 20 |
| 메리츠화재_월납P | BIGDECIMAL | 20 |
| 메리츠화재_프로모션 | BIGDECIMAL | 20 |
| 흥국화재_월납P | BIGDECIMAL | 20 |
| 흥국화재_프로모션 | BIGDECIMAL | 20 |
| 삼성화재_월납P | BIGDECIMAL | 20 |
| 삼성화재_프로모션 | BIGDECIMAL | 20 |
| MG손보_월납P | BIGDECIMAL | 20 |
| MG손보_프로모션 | BIGDECIMAL | 20 |
| 롯데손보_월납P | BIGDECIMAL | 20 |
| 롯데손보_프로모션 | BIGDECIMAL | 20 |
| 한화손보_월납P | BIGDECIMAL | 20 |
| 한화손보_프로모션 | BIGDECIMAL | 20 |
| AIG손보_월납P | BIGDECIMAL | 20 |
| AIG손보_프로모션 | BIGDECIMAL | 20 |
| 농협손보_월납P | BIGDECIMAL | 20 |
| 농협손보_프로모션 | BIGDECIMAL | 20 |

## UI Components

### Labels (12)
- `stc_40`: 15
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority00`: 업적년월
- `stc_03`: 15
- `stc_01`: 20
- `stc_12`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_01`: 3

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지역 | 지역명 |  |
| 2 | 관리지사 | 관리지사명 |  |
| 3 | 지점 | 점포명 |  |
| 4 | 총계 | 생손보전체_월납P |  |
| 4 | 월납P | 생손보전체_월납P |  |
| 5 | 프로모션 | 생손보전체_프로모션 |  |
| 6 | 생보계 | 생보전체_월납P |  |
| 6 | 월납P | 생보전체_월납P |  |
| 7 | 프로모션 | 생보전체_프로모션 |  |
| 8 | 손보계 | 손보전체_월납P |  |
| 8 | 월납P | 손보전체_월납P |  |
| 9 | 프로모션 | 손보전체_프로모션 |  |
| 10 | 교보생명 | 교보생명_월납P |  |
| 10 | 월납P | 교보생명_월납P |  |
| 11 | 프로모션 | 교보생명_프로모션 |  |
| 12 | 삼성생명 | 삼성생명_월납P |  |
| 12 | 월납P | 삼성생명_월납P |  |
| 13 | 프로모션 | 삼성생명_프로모션 |  |
| 14 | 한화생명 | 한화생명_월납P |  |
| 14 | 월납P | 한화생명_월납P |  |
| 15 | 프로모션 | 한화생명_프로모션 |  |
| 16 | KDB생명 | KDB생명_월납P |  |
| 16 | 월납P | KDB생명_월납P |  |
| 17 | 프로모션 | KDB생명_프로모션 |  |
| 18 | 동양생명 | 동양생명_월납P |  |
| 18 | 월납P | 동양생명_월납P |  |
| 19 | 프로모션 | 동양생명_프로모션 |  |
| 20 | 동부생명 | 동부생명_월납P |  |
| 20 | 월납P | 동부생명_월납P |  |
| 21 | 프로모션 | 동부생명_프로모션 |  |
| 22 | 미래에셋 | 미래에셋_월납P |  |
| 22 | 월납P | 미래에셋_월납P |  |
| 23 | 프로모션 | 미래에셋_프로모션 |  |
| 24 | 메트라이프생명 | 메트라이프생명_월납P |  |
| 24 | 월납P | 메트라이프생명_월납P |  |
| 25 | 프로모션 | 메트라이프생명_프로모션 |  |
| 26 | 농협생명 | 농협생명_월납P |  |
| 26 | 월납P | 농협생명_월납P |  |
| 27 | 프로모션 | 농협생명_프로모션 |  |
| 28 | 라이나생명 | 라이나생명_월납P |  |
| 28 | 월납P | 라이나생명_월납P |  |
| 29 | 프로모션 | 라이나생명_프로모션 |  |
| 30 | 흥국생명 | 흥국생명_월납P |  |
| 30 | 월납P | 흥국생명_월납P |  |
| 31 | 프로모션 | 흥국생명_프로모션 |  |
| 32 | 신한생명 | 신한생명_월납P |  |
| 32 | 월납P | 신한생명_월납P |  |
| 33 | 프로모션 | 신한생명_프로모션 |  |
| 34 | AIA생명 | AIA생명_월납P |  |
| 34 | 월납P | AIA생명_월납P |  |
| 35 | 프로모션 | AIA생명_프로모션 |  |
| 36 | 알리안츠생명 | 알리안츠생명_월납P |  |
| 36 | 월납P | 알리안츠생명_월납P |  |
| 37 | 프로모션 | 알리안츠생명_프로모션 |  |
| 38 | DGB생명 | DGB생명_월납P |  |
| 38 | 월납P | DGB생명_월납P |  |
| 39 | 프로모션 | DGB생명_프로모션 |  |
| 40 | PCA생명 | PCA생명_월납P |  |
| 40 | 월납P | PCA생명_월납P |  |
| 41 | 프로모션 | PCA생명_프로모션 |  |
| 42 | 현대라이프 | 현대라이프_월납P |  |
| 42 | 월납P | 현대라이프_월납P |  |
| 43 | 프로모션 | 현대라이프_프로모션 |  |
| 44 | ING생명 | ING생명_월납P |  |
| 44 | 월납P | ING생명_월납P |  |
| 45 | 프로모션 | ING생명_프로모션 |  |
| 46 | KB생명 | KB생명_월납P |  |
| 46 | 월납P | KB생명_월납P |  |
| 47 | 프로모션 | KB생명_프로모션 |  |
| 48 | KB손보 | KB손보_월납P |  |
| 48 | 월납P | KB손보_월납P |  |
| 49 | 프로모션 | KB손보_프로모션 |  |
| 50 | 동부화재 | 동부화재_월납P |  |
| 50 | 월납P | 동부화재_월납P |  |
| 51 | 프로모션 | 동부화재_프로모션 |  |
| 52 | 현대해상 | 현대해상_월납P |  |
| 52 | 월납P | 현대해상_월납P |  |
| 53 | 프로모션 | 현대해상_프로모션 |  |
| 54 | 메리츠화재 | 메리츠화재_월납P |  |
| 54 | 월납P | 메리츠화재_월납P |  |
| 55 | 프로모션 | 메리츠화재_프로모션 |  |
| 56 | 흥국화재 | 흥국화재_월납P |  |
| 56 | 월납P | 흥국화재_월납P |  |
| 57 | 프로모션 | 흥국화재_프로모션 |  |
| 58 | 삼성화재 | 삼성화재_월납P |  |
| 58 | 월납P | 삼성화재_월납P |  |
| 59 | 프로모션 | 삼성화재_프로모션 |  |
| 60 | MG손보 | MG손보_월납P |  |
| 60 | 월납P | MG손보_월납P |  |
| 61 | 프로모션 | MG손보_프로모션 |  |
| 62 | 롯데손보 | 롯데손보_월납P |  |
| 62 | 월납P | 롯데손보_월납P |  |
| 63 | 프로모션 | 롯데손보_프로모션 |  |
| 64 | 한화손보 | 한화손보_월납P |  |
| 64 | 월납P | 한화손보_월납P |  |
| 65 | 프로모션 | 한화손보_프로모션 |  |
| 66 | AIG손보 | AIG손보_월납P |  |
| 66 | 월납P | AIG손보_월납P |  |
| 67 | 프로모션 | AIG손보_프로모션 |  |
| 68 | 농협손보 | 농협손보_월납P |  |
| 68 | 월납P | 농협손보_월납P |  |
| 69 | 프로모션 | 농협손보_프로모션 |  |
|  | No |  |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
