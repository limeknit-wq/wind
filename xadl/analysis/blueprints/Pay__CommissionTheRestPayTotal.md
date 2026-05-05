# Pay\CommissionTheRestPayTotal.xfdl

## API Calls (1)

**1. line 100** — callback: `fn_afterSearch`
- args: `"점포코드="+sDeptCd+" 시작년월="+sDateS+" 종료년월="+sDateE`
- inDatasets: ds_input=ds_input

## DTOs (Datasets)

### `ds_DeptList` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_input` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 10 |

### `ds_tab00` (39 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 10 |
| CD_REGION | STRING | 10 |
| CD_DIVISION | STRING | 10 |
| CD_BRANCH | STRING | 10 |
| NO_SORT1 | INT | 11 |
| ROW_LEVEL | INT | 11 |
| TOTAL_PAY | BIGDECIMAL | 20 |
| LIFE_TOT_PAY | BIGDECIMAL | 20 |
| FIRE_TOT_PAY | BIGDECIMAL | 20 |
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
| ISR212_PAY | BIGDECIMAL | 20 |

### `ds_tab01` (19 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 10 |
| CD_REGION | STRING | 10 |
| CD_DIVISION | STRING | 10 |
| CD_BRANCH | STRING | 10 |
| ISRCORPCD | STRING | 10 |
| NO_SORT1 | INT | 11 |
| ROW_LEVEL | INT | 11 |
| PAYAMOUNT_M01 | BIGDECIMAL | 20 |
| PAYAMOUNT_M02 | BIGDECIMAL | 20 |
| PAYAMOUNT_M03 | BIGDECIMAL | 20 |
| PAYAMOUNT_M04 | BIGDECIMAL | 20 |
| PAYAMOUNT_M05 | BIGDECIMAL | 20 |
| PAYAMOUNT_M06 | BIGDECIMAL | 20 |
| PAYAMOUNT_M07 | BIGDECIMAL | 20 |
| PAYAMOUNT_M08 | BIGDECIMAL | 20 |
| PAYAMOUNT_M09 | BIGDECIMAL | 20 |
| PAYAMOUNT_M10 | BIGDECIMAL | 20 |
| PAYAMOUNT_M11 | BIGDECIMAL | 20 |
| PAYAMOUNT_M12 | BIGDECIMAL | 20 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (17)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_01`: 15
- `stc_10`: 15
- `sta_cdAuthority00`: 보험사
- `sta_cdAuthority01`: 업적년월
- `stc_02`: 15
- `stc_03`: 15
- `stc_04`: 15
- `sta_cdAuthority02`: 조회기준
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3

### Input Controls (2)
- **Combo** (1): cbo_insure
- **Radio** (1): rdo_gbn

### Combo/Radio Options
- **rdo_gbn** (Radio): 1=본부별 | 2=지사별 | 3=지점별 | 4=원수사별

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 소속 | NM_REGION |  |
| 1 | 본부 | NM_REGION |  |
| 1 | 소속 | NM_REGION |  |
| 1 | 본부 | NM_REGION |  |
| 2 | 지사 | NM_DIVISION |  |
| 2 | 지사 | NM_DIVISION |  |
| 3 | 지점 | NM_BRANCH |  |
| 3 | 지점 | NM_BRANCH |  |
| 4 | 총계 | ISRCORPCD |  |
| 4 | 총지급액 | ISRCORPCD |  |
| 4 | 보험사 | ISRCORPCD |  |
| 5 | 생보 | PAYAMOUNT_M01 |  |
| 5 | 1월 | PAYAMOUNT_M01 |  |
| 6 | 손보 | PAYAMOUNT_M02 |  |
| 6 | 2월 | PAYAMOUNT_M02 |  |
| 7 | 교보생명 | PAYAMOUNT_M03 |  |
| 7 | 3월 | PAYAMOUNT_M03 |  |
| 8 | 동부생명 | PAYAMOUNT_M04 |  |
| 8 | 4월 | PAYAMOUNT_M04 |  |
| 9 | 동양생명 | PAYAMOUNT_M05 |  |
| 9 | 5월 | PAYAMOUNT_M05 |  |
| 10 | 흥국생명 | PAYAMOUNT_M06 |  |
| 10 | 6월 | PAYAMOUNT_M06 |  |
| 11 | KDB생명 | PAYAMOUNT_M07 |  |
| 11 | 7월 | PAYAMOUNT_M07 |  |
| 12 | 미래에셋 | PAYAMOUNT_M08 |  |
| 12 | 8월 | PAYAMOUNT_M08 |  |
| 13 | 한화생명 | PAYAMOUNT_M09 |  |
| 13 | 9월 | PAYAMOUNT_M09 |  |
| 14 | 삼성생명 | PAYAMOUNT_M10 |  |
| 14 | 10월 | PAYAMOUNT_M10 |  |
| 15 | AIA생명 | PAYAMOUNT_M11 |  |
| 15 | 11월 | PAYAMOUNT_M11 |  |
| 16 | 알리안츠생명 | PAYAMOUNT_M12 |  |
| 16 | 12월 | PAYAMOUNT_M12 |  |
| 17 | 신한생명 | ISR111_PAY |  |
| 18 | 메트라이프생명 | ISR112_PAY |  |
| 19 | DGB생명 | ISR113_PAY |  |
| 20 | 라이나생명 | ISR114_PAY |  |
| 21 | PCA생명 | ISR115_PAY |  |
| 22 | 농협생명 | ISR116_PAY |  |
| 23 | 현대라이프 | ISR117_PAY |  |
| 24 | ING생명 | ISR118_PAY |  |
| 25 | KB생명 | ISR119_PAY |  |
| 26 | KB손보 | ISR201_PAY |  |
| 27 | 동부화재 | ISR202_PAY |  |
| 28 | MG손보 | ISR203_PAY |  |
| 29 | AIG손보 | ISR204_PAY |  |
| 30 | 메리츠화재 | ISR205_PAY |  |
| 31 | 한화손보 | ISR206_PAY |  |
| 32 | 현대해상 | ISR207_PAY |  |
| 33 | 흥국화재 | ISR208_PAY |  |
| 34 | 롯데손보 | ISR209_PAY |  |
| 35 | 삼성화재 | ISR210_PAY |  |
| 36 | 농협손보 | ISR212_PAY |  |
|  | No |  |  |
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
