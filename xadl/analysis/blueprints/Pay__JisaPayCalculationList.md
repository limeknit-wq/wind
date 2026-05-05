# Pay\JisaPayCalculationList.xfdl

## API Calls (1)

**1. line 51** — callback: `fn_afterSearch`
- args: `"점포코드="+sDeptCd+" ACCYYMM="+sYYMM`
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_list` (49 cols)

| Column | Type | Size |
|---|---|---|
| 본부 | STRING | 10 |
| 본부명 | STRING | 100 |
| 지사 | STRING | 10 |
| 지사명 | STRING | 100 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 100 |
| 팀 | STRING | 10 |
| 팀명 | STRING | 100 |
| 레벨 | INT | 11 |
| YN_LEASEDISPLAY | STRING | 1 |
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
| ISR121_PAY | BIGDECIMAL | 20 |
| ISR122_PAY | BIGDECIMAL | 20 |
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

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (14)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_01`: 15
- `stc_10`: 15
- `sta_cdAuthority00`: 업적년월
- `sta_cdAuthority01`: 조회기준
- `stc_02`: 15
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3

### Input Controls (1)
- **Radio** (1): Radio00

### Combo/Radio Options
- **Radio00** (Radio): 1=본부별 | 2=지점별 | 3=팀별

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 소속 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 팀 | 팀명 |  |
| 4 | 총계 | TOTAL_PAY    |  |
| 4 | 총지급액 | TOTAL_PAY    |  |
| 5 | 생보 | LIFE_TOT_PAY |  |
| 6 | 손보 | FIRE_TOT_PAY |  |
| 7 | 교보생명 | ISR101_PAY |  |
| 8 | 삼성생명 | ISR108_PAY |  |
| 9 | 한화생명 | ISR107_PAY |  |
| 10 | 동양생명 | ISR103_PAY |  |
| 11 | 메트라이프생명 | ISR112_PAY |  |
| 12 | 미래에셋 | ISR106_PAY |  |
| 13 | 푸르덴셜생명 | ISR121_PAY |  |
| 14 | KB손보 | ISR201_PAY |  |
| 15 | DB손보 | ISR202_PAY |  |
| 16 | 현대해상 | ISR207_PAY |  |
| 17 | 메리츠화재 | ISR205_PAY |  |
| 18 | 삼성화재 | ISR210_PAY |  |
| 19 | 한화손보 | ISR206_PAY |  |
|  | No |  |  |

### Buttons (7)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
