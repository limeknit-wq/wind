# Company\BeforePayCalculationList.xfdl

## API Calls (1)

**1. line 40** — callback: `fn_afterSearch`
- args: `"ACCYYMM_S="+sYYMM_s+" ACCYYMM_E="+sYYMM_e`
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_list` (47 cols)

| Column | Type | Size |
|---|---|---|
| 본부 | STRING | 10 |
| 본부명 | STRING | 100 |
| 지사 | STRING | 10 |
| 지사명 | STRING | 100 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 100 |
| 레벨 | INT | 11 |
| YN_LEASEDISPLAY | STRING | 1 |
| NO_SOCIETY | STRING | 10 |
| 순서 | STRING | 20 |
| TOTAL_PAY    | BIGDECIMAL | 20 |
| LIFE_TOT_PAY | BIGDECIMAL | 20 |
| FIRE_TOT_PAY | BIGDECIMAL | 20 |
| CARE_TOT_PAY | BIGDECIMAL | 20 |
| ISR101_PAY | BIGDECIMAL | 20 |
| ISR102_PAY | BIGDECIMAL | 20 |
| ISR103_PAY | BIGDECIMAL | 20 |
| ISR104_PAY | BIGDECIMAL | 20 |
| ISR105_PAY | BIGDECIMAL | 20 |
| ISR106_PAY | BIGDECIMAL | 20 |
| ISR107_PAY | BIGDECIMAL | 20 |
| ISR108_PAY | BIGDECIMAL | 20 |
| ISR109_PAY | BIGDECIMAL | 20 |
| ISR110_PAY | BIGDECIMAL | 20 |
| ISR111_PAY | BIGDECIMAL | 20 |
| ISR112_PAY | BIGDECIMAL | 20 |
| ISR113_PAY | BIGDECIMAL | 20 |
| ISR114_PAY | BIGDECIMAL | 20 |
| ISR115_PAY | BIGDECIMAL | 20 |
| ISR116_PAY | BIGDECIMAL | 20 |
| ISR117_PAY | BIGDECIMAL | 20 |
| ISR118_PAY | BIGDECIMAL | 20 |
| ISR119_PAY | BIGDECIMAL | 20 |
| ISR120_PAY | BIGDECIMAL | 20 |
| ISR201_PAY | BIGDECIMAL | 20 |
| ISR202_PAY | BIGDECIMAL | 20 |
| ISR203_PAY | BIGDECIMAL | 20 |
| ISR204_PAY | BIGDECIMAL | 20 |
| ISR205_PAY | BIGDECIMAL | 20 |
| ISR206_PAY | BIGDECIMAL | 20 |
| ISR207_PAY | BIGDECIMAL | 20 |
| ISR208_PAY | BIGDECIMAL | 20 |
| ISR209_PAY | BIGDECIMAL | 20 |
| ISR210_PAY | BIGDECIMAL | 20 |
| ISR211_PAY | BIGDECIMAL | 20 |
| ISR212_PAY | BIGDECIMAL | 20 |
| ACC104_PAY | BIGDECIMAL | 20 |

## UI Components

### Labels (8)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_01`: 15
- `sta_cdAuthority00`: 업적년월
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지사 | 지사명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 총계 | TOTAL_PAY    |  |
| 3 | 총지급액 | TOTAL_PAY    |  |
| 4 | 생보 | LIFE_TOT_PAY |  |
| 5 | 손보 | FIRE_TOT_PAY |  |
| 6 | 자동차 | CARE_TOT_PAY |  |
| 7 | 협회번호 | NO_SOCIETY |  |
| 8 | 교보생명 | ISR101_PAY |  |
| 9 | 동부생명 | ISR102_PAY |  |
| 10 | 동양생명 | ISR103_PAY |  |
| 11 | 흥국생명 | ISR104_PAY |  |
| 12 | KDB생명 | ISR105_PAY |  |
| 13 | 미래에셋 | ISR106_PAY |  |
| 14 | 한화생명 | ISR107_PAY |  |
| 15 | 삼성생명 | ISR108_PAY |  |
| 16 | AIA생명 | ISR109_PAY |  |
| 17 | 알리안츠생명 | ISR110_PAY |  |
| 18 | 신한생명 | ISR111_PAY |  |
| 19 | 메트라이프생명 | ISR112_PAY |  |
| 20 | DGB생명 | ISR113_PAY |  |
| 21 | 라이나생명 | ISR114_PAY |  |
| 22 | PCA생명 | ISR115_PAY |  |
| 23 | 농협생명 | ISR116_PAY |  |
| 24 | 현대라이프 | ISR117_PAY |  |
| 25 | ING생명 | ISR118_PAY |  |
| 26 | KB생명 | ISR119_PAY |  |
| 27 | 처브라이프 | ISR120_PAY |  |
| 28 | KB손보 | ISR201_PAY |  |
| 29 | 동부화재 | ISR202_PAY |  |
| 30 | MG손보 | ISR203_PAY |  |
| 31 | AIG손보 | ISR204_PAY |  |
| 32 | 메리츠화재 | ISR205_PAY |  |
| 33 | 한화손보 | ISR206_PAY |  |
| 34 | 현대해상 | ISR207_PAY |  |
| 35 | 흥국화재 | ISR208_PAY |  |
| 36 | 롯데손보 | ISR209_PAY |  |
| 37 | 삼성화재 | ISR210_PAY |  |
| 38 | 제일화재 | ISR211_PAY |  |
| 39 | 농협손보 | ISR212_PAY |  |
| 40 | 정산수수료 | ACC104_PAY |  |
|  | 소속 | 본부명 |  |
|  | 본부 | 본부명 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
