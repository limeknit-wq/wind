# Statics\SalesmonthSiljukF.xfdl

## API Calls (1)

**1. line 168** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: grd=ds_output

## DTOs (Datasets)

### `ds_input` (11 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 본사구분 | STRING | 256 |

### `grd` (172 cols)

| Column | Type | Size |
|---|---|---|
| 사업단 | STRING | 10 |
| 본부 | STRING | 10 |
| 지점 | STRING | 10 |
| 센터 | STRING | 10 |
| 팀 | STRING | 10 |
| 점포코드 | STRING | 10 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 수금사원코드 | STRING | 10 |
| 수금사원명 | STRING | 50 |
| 레벨 | INT | 11 |
| 순서 | BIGDECIMAL | 20 |
| 전체_건수 | INT | 11 |
| 전체_월납화 | BIGDECIMAL | 20 |
| 전체_월초 | BIGDECIMAL | 20 |
| 전체_환산 | BIGDECIMAL | 20 |
| 생보_건수 | INT | 11 |
| 생보_월납화 | BIGDECIMAL | 20 |
| 생보_월초 | BIGDECIMAL | 20 |
| 생보_환산 | BIGDECIMAL | 20 |
| 손보_건수 | INT | 11 |
| 손보_월납화 | BIGDECIMAL | 20 |
| 손보_월초 | BIGDECIMAL | 20 |
| 손보_환산 | BIGDECIMAL | 20 |
| ISR101_건수 | INT | 11 |
| ISR103_건수 | INT | 11 |
| ISR114_건수 | INT | 11 |
| ISR112_건수 | INT | 11 |
| ISR106_건수 | INT | 11 |
| ISR108_건수 | INT | 11 |
| ISR111_건수 | INT | 11 |
| ISR118_건수 | INT | 11 |
| ISR120_건수 | INT | 11 |
| ISR124_건수 | INT | 11 |
| ISR121_건수 | INT | 11 |
| ISR107_건수 | INT | 11 |
| ISR117_건수 | INT | 11 |
| ISR125_건수 | INT | 11 |
| ISR104_건수 | INT | 11 |
| ISR110_건수 | INT | 11 |
| ISR109_건수 | INT | 11 |
| ISR102_건수 | INT | 11 |
| ISR113_건수 | INT | 11 |
| ISR119_건수 | INT | 11 |
| ISR122_건수 | INT | 11 |
| ISR105_건수 | INT | 11 |
| ISR116_건수 | INT | 11 |
| ISR212_건수 | INT | 11 |
| ISR209_건수 | INT | 11 |
| ISR205_건수 | INT | 11 |
| ISR210_건수 | INT | 11 |
| ISR213_건수 | INT | 11 |
| ISR206_건수 | INT | 11 |
| ISR207_건수 | INT | 11 |
| ISR208_건수 | INT | 11 |
| ISR204_건수 | INT | 11 |
| ISR202_건수 | INT | 11 |
| ISR201_건수 | INT | 11 |
| ISR203_건수 | INT | 11 |
| ISR101_월납화 | BIGDECIMAL | 20 |
| ISR103_월납화 | BIGDECIMAL | 20 |
| ISR114_월납화 | BIGDECIMAL | 20 |
| ISR112_월납화 | BIGDECIMAL | 20 |
| ISR106_월납화 | BIGDECIMAL | 20 |
| ISR108_월납화 | BIGDECIMAL | 20 |
| ISR111_월납화 | BIGDECIMAL | 20 |
| ISR118_월납화 | BIGDECIMAL | 20 |
| ISR120_월납화 | BIGDECIMAL | 20 |
| ISR124_월납화 | BIGDECIMAL | 20 |
| ISR121_월납화 | BIGDECIMAL | 20 |
| ISR107_월납화 | BIGDECIMAL | 20 |
| ISR117_월납화 | BIGDECIMAL | 20 |
| ISR125_월납화 | BIGDECIMAL | 20 |
| ISR104_월납화 | BIGDECIMAL | 20 |
| ISR110_월납화 | BIGDECIMAL | 20 |
| ISR109_월납화 | BIGDECIMAL | 20 |
| ISR102_월납화 | BIGDECIMAL | 20 |
| ISR113_월납화 | BIGDECIMAL | 20 |
| ISR119_월납화 | BIGDECIMAL | 20 |
| ISR122_월납화 | BIGDECIMAL | 20 |
| ISR105_월납화 | BIGDECIMAL | 20 |
| ISR116_월납화 | BIGDECIMAL | 20 |
| ISR212_월납화 | BIGDECIMAL | 20 |
| ISR209_월납화 | BIGDECIMAL | 20 |
| ISR205_월납화 | BIGDECIMAL | 20 |
| ISR210_월납화 | BIGDECIMAL | 20 |
| ISR213_월납화 | BIGDECIMAL | 20 |
| ISR206_월납화 | BIGDECIMAL | 20 |
| ISR207_월납화 | BIGDECIMAL | 20 |
| ISR208_월납화 | BIGDECIMAL | 20 |
| ISR204_월납화 | BIGDECIMAL | 20 |
| ISR202_월납화 | BIGDECIMAL | 20 |
| ISR201_월납화 | BIGDECIMAL | 20 |
| ISR203_월납화 | BIGDECIMAL | 20 |
| ISR101_월초 | BIGDECIMAL | 20 |
| ISR103_월초 | BIGDECIMAL | 20 |
| ISR114_월초 | BIGDECIMAL | 20 |
| ISR112_월초 | BIGDECIMAL | 20 |
| ISR106_월초 | BIGDECIMAL | 20 |
| ISR108_월초 | BIGDECIMAL | 20 |
| ISR111_월초 | BIGDECIMAL | 20 |
| ISR118_월초 | BIGDECIMAL | 20 |
| ISR120_월초 | BIGDECIMAL | 20 |
| ISR124_월초 | BIGDECIMAL | 20 |
| ISR121_월초 | BIGDECIMAL | 20 |
| ISR107_월초 | BIGDECIMAL | 20 |
| ISR117_월초 | BIGDECIMAL | 20 |
| ISR125_월초 | BIGDECIMAL | 20 |
| ISR104_월초 | BIGDECIMAL | 20 |
| ISR110_월초 | BIGDECIMAL | 20 |
| ISR109_월초 | BIGDECIMAL | 20 |
| ISR102_월초 | BIGDECIMAL | 20 |
| ISR113_월초 | BIGDECIMAL | 20 |
| ISR119_월초 | BIGDECIMAL | 20 |
| ISR122_월초 | BIGDECIMAL | 20 |
| ISR105_월초 | BIGDECIMAL | 20 |
| ISR116_월초 | BIGDECIMAL | 20 |
| ISR212_월초 | BIGDECIMAL | 20 |
| ISR209_월초 | BIGDECIMAL | 20 |
| ISR205_월초 | BIGDECIMAL | 20 |
| ISR210_월초 | BIGDECIMAL | 20 |
| ISR213_월초 | BIGDECIMAL | 20 |
| ISR206_월초 | BIGDECIMAL | 20 |
| ISR207_월초 | BIGDECIMAL | 20 |
| ISR208_월초 | BIGDECIMAL | 20 |
| ISR204_월초 | BIGDECIMAL | 20 |
| ISR202_월초 | BIGDECIMAL | 20 |
| ISR201_월초 | BIGDECIMAL | 20 |
| ISR203_월초 | BIGDECIMAL | 20 |
| ISR101_환산 | BIGDECIMAL | 20 |
| ISR103_환산 | BIGDECIMAL | 20 |
| ISR114_환산 | BIGDECIMAL | 20 |
| ISR112_환산 | BIGDECIMAL | 20 |
| ISR106_환산 | BIGDECIMAL | 20 |
| ISR108_환산 | BIGDECIMAL | 20 |
| ISR111_환산 | BIGDECIMAL | 20 |
| ISR118_환산 | BIGDECIMAL | 20 |
| ISR120_환산 | BIGDECIMAL | 20 |
| ISR124_환산 | BIGDECIMAL | 20 |
| ISR121_환산 | BIGDECIMAL | 20 |
| ISR107_환산 | BIGDECIMAL | 20 |
| ISR117_환산 | BIGDECIMAL | 20 |
| ISR125_환산 | BIGDECIMAL | 20 |
| ISR104_환산 | BIGDECIMAL | 20 |
| ISR110_환산 | BIGDECIMAL | 20 |
| ISR109_환산 | BIGDECIMAL | 20 |
| ISR102_환산 | BIGDECIMAL | 20 |
| ISR113_환산 | BIGDECIMAL | 20 |
| ISR119_환산 | BIGDECIMAL | 20 |
| ISR122_환산 | BIGDECIMAL | 20 |
| ISR105_환산 | BIGDECIMAL | 20 |
| ISR116_환산 | BIGDECIMAL | 20 |
| ISR212_환산 | BIGDECIMAL | 20 |
| ISR209_환산 | BIGDECIMAL | 20 |
| ISR205_환산 | BIGDECIMAL | 20 |
| ISR210_환산 | BIGDECIMAL | 20 |
| ISR213_환산 | BIGDECIMAL | 20 |
| ISR206_환산 | BIGDECIMAL | 20 |
| ISR207_환산 | BIGDECIMAL | 20 |
| ISR208_환산 | BIGDECIMAL | 20 |
| ISR204_환산 | BIGDECIMAL | 20 |
| ISR202_환산 | BIGDECIMAL | 20 |
| ISR201_환산 | BIGDECIMAL | 20 |
| ISR203_환산 | BIGDECIMAL | 20 |
| sup_사업단 | STRING | 1 |
| sup_본부 | STRING | 1 |
| sup_지점 | STRING | 1 |
| sup_센터 | STRING | 1 |
| sup_팀 | STRING | 1 |

### `innerdataset` (8 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (36)
- `stc_40`: 15
- `stc_15`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_23`: 5
- `stc_01`: 20
- `sta_dept`: 조직
- `stc_00`: 15
- `stc_08`: 15
- `stc_07`: 5
- `sta_FP00`: 사번
- `stc_03`: 15
- `stc_02`: 15
- `sta_dept00`: 조회기간
- `sta_monthCal00`: 보험사
- `stc_05`: 15
- `stc_04`: 20
- `stc_06`: 5
- `stc_12`: 15
- `sta_dept01`: 계약상태
- `stc_13`: 15
- `sta_dept02`: 재직구분
- `stc_10`: 15
- `stc_11`: 15
- `sta_dept03`: 상품구분
- `stc_14`: 15
- `stc_16`: 15
- `stc_17`: 15
- `sta_dept04`: 납입방법
- `stc_19`: 15
- `stc_20`: 15
- `stc_06`: 20
- `stc_16`: 15
- `sta_cdJobres01`: ※ 통계관리 메뉴 "월납화보험료" 일시납 합산제외 적용

### Input Controls (8)
- **Edit** (2): edt_recruitFP_cd, edt_recruitFP_nm
- **Combo** (5): cbo_insure, Combo00, Combo01, cmbMonth, Combo02
- **Radio** (1): Radio02

### Combo/Radio Options
- **cmbMonth** (Combo): - 전체 - | 월납=월납 | 3개월납=3개월납 | 6개월납=6개월납 | 년납=년납 | 일시납=일시납
- **Combo02** (Combo): 장기=장기 | 일반=일반 | 자동차=자동차
- **Radio02** (Radio): 전체 | L=생보 | N=손보

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 생손보 장기 실적합계 | 전체_건수 |  |
| 1 | 건수 | 전체_건수 |  |
| 2 | 월납화보험료 | 전체_월납화 |  |
| 3 | 월초보험료 | 전체_월초 |  |
| 4 | 환산1 | 전체_환산 |  |
| 5 | 생보합계 | 생보_건수 |  |
| 5 | 건수 | 생보_건수 |  |
| 6 | 월납화보험료 | 생보_월납화 |  |
| 7 | 월초보험료 | 생보_월초 |  |
| 8 | 환산1 | 생보_환산 |  |
| 9 | 한화생명 | ISR107_건수 |  |
| 9 | 건수 | ISR107_건수 |  |
| 10 | 월납화보험료 | ISR107_월납화 |  |
| 11 | 월초보험료 | ISR107_월초 |  |
| 12 | 환산1 | ISR107_환산 |  |
| 13 | 미래에셋생명 | ISR106_건수 |  |
| 13 | 건수 | ISR106_건수 |  |
| 14 | 월납화보험료 | ISR106_월납화 |  |
| 15 | 월초보험료 | ISR106_월초 |  |
| 16 | 환산1 | ISR106_환산 |  |
| 17 | DB생명 | ISR102_건수 |  |
| 17 | 건수 | ISR102_건수 |  |
| 18 | 월납화보험료 | ISR102_월납화 |  |
| 19 | 월초보험료 | ISR102_월초 |  |
| 20 | 환산1 | ISR102_환산 |  |
| 21 | 동양생명 | ISR103_건수 |  |
| 21 | 건수 | ISR103_건수 |  |
| 22 | 월납화보험료 | ISR103_월납화 |  |
| 23 | 월초보험료 | ISR103_월초 |  |
| 24 | 환산1 | ISR103_환산 |  |
| 25 | (구)신한생명 | ISR111_건수 |  |
| 25 | 건수 | ISR111_건수 |  |
| 26 | 월납화보험료 | ISR111_월납화 |  |
| 27 | 월초보험료 | ISR111_월초 |  |
| 28 | 환산1 | ISR111_환산 |  |
| 29 | 삼성생명 | ISR108_건수 |  |
| 29 | 건수 | ISR108_건수 |  |
| 30 | 월납화보험료 | ISR108_월납화 |  |
| 31 | 월초보험료 | ISR108_월초 |  |
| 32 | 환산1 | ISR108_환산 |  |
| 33 | 교보생명 | ISR101_건수 |  |
| 33 | 건수 | ISR101_건수 |  |
| 34 | 월납화보험료 | ISR101_월납화 |  |
| 35 | 월초보험료 | ISR101_월초 |  |
| 36 | 환산1 | ISR101_환산 |  |
| 37 | KDB생명 | ISR105_건수 |  |
| 37 | 건수 | ISR105_건수 |  |
| 38 | 월납화보험료 | ISR105_월납화 |  |
| 39 | 월초보험료 | ISR105_월초 |  |
| 40 | 환산1 | ISR105_환산 |  |
| 41 | 메트라이프 | ISR112_건수 |  |
| 41 | 건수 | ISR112_건수 |  |
| 42 | 월납화보험료 | ISR112_월납화 |  |
| 43 | 월초보험료 | ISR112_월초 |  |
| 44 | 환산1 | ISR112_환산 |  |
| 45 | AIA생명 | ISR109_건수 |  |
| 45 | 건수 | ISR109_건수 |  |
| 46 | 월납화보험료 | ISR109_월납화 |  |
| 47 | 월초보험료 | ISR109_월초 |  |
| 48 | 환산1 | ISR109_환산 |  |
| 49 | 흥국생명 | ISR104_건수 |  |
| 49 | 건수 | ISR104_건수 |  |
| 50 | 월납화보험료 | ISR104_월납화 |  |
| 51 | 월초보험료 | ISR104_월초 |  |
| 52 | 환산1 | ISR104_환산 |  |
| 53 | 라이나생명 | ISR114_건수 |  |
| 53 | 건수 | ISR114_건수 |  |
| 54 | 월납화보험료 | ISR114_월납화 |  |
| 55 | 월초보험료 | ISR114_월초 |  |
| 56 | 환산1 | ISR114_환산 |  |
| 57 | ABL생명 | ISR110_건수 |  |
| 57 | 건수 | ISR110_건수 |  |
| 58 | 월납화보험료 | ISR110_월납화 |  |
| 59 | 월초보험료 | ISR110_월초 |  |
| 60 | 환산1 | ISR110_환산 |  |
| 61 | NH생명 | ISR116_건수 |  |
| 61 | 건수 | ISR116_건수 |  |
| 62 | 월납화보험료 | ISR116_월납화 |  |
| 63 | 월초보험료 | ISR116_월초 |  |
| 64 | 환산1 | ISR116_환산 |  |
| 65 | iM라이프 | ISR113_건수 |  |
| 65 | 건수 | ISR113_건수 |  |
| 66 | 월납화보험료 | ISR113_월납화 |  |
| 67 | 월초보험료 | ISR113_월초 |  |
| 68 | 환산1 | ISR113_환산 |  |
| 69 | IBK연금 | ISR122_건수 |  |
| 69 | 건수 | ISR122_건수 |  |
| 70 | 월납화보험료 | ISR122_월납화 |  |
| 71 | 월초보험료 | ISR122_월초 |  |
| 72 | 환산1 | ISR122_환산 |  |
| 73 | KB생명 | ISR119_건수 |  |
| 73 | 건수 | ISR119_건수 |  |
| 74 | 월납화보험료 | ISR119_월납화 |  |
| 75 | 월초보험료 | ISR119_월초 |  |
| 76 | 환산1 | ISR119_환산 |  |
| 77 | 신한라이프 | ISR118_건수 |  |
| 77 | 건수 | ISR118_건수 |  |
| 78 | 월납화보험료 | ISR118_월납화 |  |
| 79 | 월초보험료 | ISR118_월초 |  |
| 80 | 환산1 | ISR118_환산 |  |
| 81 | 푸르덴셜생명 | ISR121_건수 |  |
| 81 | 건수 | ISR121_건수 |  |
| 82 | 월납화보험료 | ISR121_월납화 |  |
| 83 | 월초보험료 | ISR121_월초 |  |
| 84 | 환산1 | ISR121_환산 |  |
| 85 | 처브라이프생명 | ISR120_건수 |  |
| 85 | 건수 | ISR120_건수 |  |
| 86 | 월납화보험료 | ISR120_월납화 |  |
| 87 | 월초보험료 | ISR120_월초 |  |
| 88 | 환산1 | ISR120_환산 |  |
| 89 | 카디프생명 | ISR124_건수 |  |
| 89 | 건수 | ISR124_건수 |  |
| 90 | 월납화보험료 | ISR124_월납화 |  |
| 91 | 월초보험료 | ISR124_월초 |  |
| 92 | 환산1 | ISR124_환산 |  |
| 93 | 푸본현대생명 | ISR117_건수 |  |
| 93 | 건수 | ISR117_건수 |  |
| 94 | 월납화보험료 | ISR117_월납화 |  |
| 95 | 월초보험료 | ISR117_월초 |  |
| 96 | 환산1 | ISR117_환산 |  |
| 97 | 손보합계 | 손보_건수 |  |
| 97 | 건수 | 손보_건수 |  |
| 98 | 월납화보험료 | 손보_월납화 |  |
| 99 | 월초보험료 | 손보_월초 |  |
| 100 | 환산1 | 손보_환산 |  |
| 101 | 메리츠화재 | ISR205_건수 |  |
| 101 | 건수 | ISR205_건수 |  |
| 102 | 월납화보험료 | ISR205_월납화 |  |
| 103 | 월초보험료 | ISR205_월초 |  |
| 104 | 수정보험료 | ISR205_환산 |  |
| 105 | 현대해상 | ISR207_건수 |  |
| 105 | 건수 | ISR207_건수 |  |
| 106 | 월납화보험료 | ISR207_월납화 |  |
| 107 | 월초보험료 | ISR207_월초 |  |
| 108 | 수정보험료 | ISR207_환산 |  |
| 109 | KB손보 | ISR201_건수 |  |
| 109 | 건수 | ISR201_건수 |  |
| 110 | 월납화보험료 | ISR201_월납화 |  |
| 111 | 월초보험료 | ISR201_월초 |  |
| 112 | 수정보험료 | ISR201_환산 |  |
| 113 | 한화손보 | ISR206_건수 |  |
| 113 | 건수 | ISR206_건수 |  |
| 114 | 월납화보험료 | ISR206_월납화 |  |
| 115 | 월초보험료 | ISR206_월초 |  |
| 116 | 수정보험료 | ISR206_환산 |  |
| 117 | 삼성화재 | ISR210_건수 |  |
| 117 | 건수 | ISR210_건수 |  |
| 118 | 월납화보험료 | ISR210_월납화 |  |
| 119 | 월초보험료 | ISR210_월초 |  |
| 120 | 수정보험료 | ISR210_환산 |  |
| 121 | DB손보 | ISR202_건수 |  |
| 121 | 건수 | ISR202_건수 |  |
| 122 | 월납화보험료 | ISR202_월납화 |  |
| 123 | 월초보험료 | ISR202_월초 |  |
| 124 | 수정보험료 | ISR202_환산 |  |
| 125 | 흥국화재 | ISR208_건수 |  |
| 125 | 건수 | ISR208_건수 |  |
| 126 | 월납화보험료 | ISR208_월납화 |  |
| 127 | 월초보험료 | ISR208_월초 |  |
| 128 | 수정보험료 | ISR208_환산 |  |
| 129 | MG손보 | ISR203_건수 |  |
| 129 | 건수 | ISR203_건수 |  |
| 130 | 월납화보험료 | ISR203_월납화 |  |
| 131 | 월초보험료 | ISR203_월초 |  |
| 132 | 수정보험료 | ISR203_환산 |  |
| 133 | 롯데손보 | ISR209_건수 |  |
| 133 | 건수 | ISR209_건수 |  |
| 134 | 월납화보험료 | ISR209_월납화 |  |
| 135 | 월초보험료 | ISR209_월초 |  |
| 136 | 수정보험료 | ISR209_환산 |  |
| 137 | AIG손보 | ISR204_건수 |  |
| 137 | 건수 | ISR204_건수 |  |
| 138 | 월납화보험료 | ISR204_월납화 |  |
| 139 | 월초보험료 | ISR204_월초 |  |
| 140 | 수정보험료 | ISR204_환산 |  |
| 141 | 농협손보 | ISR212_건수 |  |
| 141 | 건수 | ISR212_건수 |  |
| 142 | 월납화보험료 | ISR212_월납화 |  |
| 143 | 월초보험료 | ISR212_월초 |  |
| 144 | 수정보험료 | ISR212_환산 |  |
| 145 | 라이나손보 | ISR213_건수 |  |
| 145 | 건수 | ISR213_건수 |  |
| 146 | 월납화보험료 | ISR213_월납화 |  |
| 147 | 월초보험료 | ISR213_월초 |  |
| 148 | 수정보험료 | ISR213_환산 |  |
| 149 | 하나손보 | ISR211_건수 |  |
| 149 | 건수 | ISR211_건수 |  |
| 150 | 월납화보험료 | ISR211_월납화 |  |
| 151 | 월초보험료 | ISR211_월초 |  |
| 152 | 수정보험료 | ISR211_환산 |  |
|  | 구분 | 업적년월 | ####-## |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initRecruitFP`: **..** → `div_search_btn_initRecruitFP_onclick`
- `btn_CSV`: **CSV** → `fn_csv`

### Popups (1)
- `pdp_commonBtn`: url=``
