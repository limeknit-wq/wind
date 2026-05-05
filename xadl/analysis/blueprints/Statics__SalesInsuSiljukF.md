# Statics\SalesInsuSiljukF.xfdl

## API Calls (1)

**1. line 204** — callback: `fn_afterSearch`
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

### `ds_saupdan` (172 cols)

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

### `innerdataset` (12 cols)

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
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (39)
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
- `sta_ynRetire02`: 조직레벨
- `stc_17`: 15
- `stc_18`: 15
- `sta_dept04`: 납입방법
- `stc_19`: 15
- `stc_20`: 15
- `stc_06`: 20
- `stc_16`: 15
- `Static00`: 보험사 항목 갯수 수정시 함수 수정필요  //보험사구분(전체,생보,손보)에 따른 그리드 칼럼 보여주기  fnc_SetGrid(gbn)
- `sta_cdJobres01`: ※ 통계관리 메뉴 "월납화보험료" 일시납 합산제외 적용

### Input Controls (11)
- **Edit** (2): edt_recruitFP_cd, edt_recruitFP_nm
- **Combo** (5): cbo_insure, Combo00, Combo01, cmbMonth, Combo02
- **Radio** (3): Radio02, Radio01, rdo_openclose
- **CheckBox** (1): CheckBox01

### Combo/Radio Options
- **cmbMonth** (Combo): - 전체 - | 월납=월납 | 3개월납=3개월납 | 6개월납=6개월납 | 년납=년납 | 일시납=일시납
- **Combo02** (Combo): 장기=장기 | 일반=일반 | 자동차=자동차
- **Radio02** (Radio): 전체 | L=생보 | N=손보
- **Radio01** (Radio): A=사업단 | B=본부 | C=지점 | D=센터 | E=팀 | F=FC
- **rdo_openclose** (Radio): Y=펼침 | N=닫힘

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 센터(팀) | 센터명 |  |
| 5 | 팀 | 팀명 |  |
| 6 | 사원코드 | 수금사원코드 |  |
| 7 | 사원명 | 수금사원명 |  |
| 8 | 생손보 장기 실적합계 | 전체_건수 |  |
| 8 | 건수 | 전체_건수 |  |
| 9 | 월납화보험료 | 전체_월납화 |  |
| 10 | 월초보험료 | 전체_월초 |  |
| 11 | 환산1 | 전체_환산 |  |
| 12 | 생보합계 | 생보_건수 |  |
| 12 | 건수 | 생보_건수 |  |
| 13 | 월납화보험료 | 생보_월납화 |  |
| 14 | 월초보험료 | 생보_월초 |  |
| 15 | 환산1 | 생보_환산 |  |
| 16 | 한화생명 | ISR107_건수 |  |
| 16 | 건수 | ISR107_건수 |  |
| 17 | 월납화보험료 | ISR107_월납화 |  |
| 18 | 월초보험료 | ISR107_월초 |  |
| 19 | 환산1 | ISR107_환산 |  |
| 20 | 미래에셋생명 | ISR106_건수 |  |
| 20 | 건수 | ISR106_건수 |  |
| 21 | 월납화보험료 | ISR106_월납화 |  |
| 22 | 월초보험료 | ISR106_월초 |  |
| 23 | 환산1 | ISR106_환산 |  |
| 24 | DB생명 | ISR102_건수 |  |
| 24 | 건수 | ISR102_건수 |  |
| 25 | 월납화보험료 | ISR102_월납화 |  |
| 26 | 월초보험료 | ISR102_월초 |  |
| 27 | 환산1 | ISR102_환산 |  |
| 28 | 동양생명 | ISR103_건수 |  |
| 28 | 건수 | ISR103_건수 |  |
| 29 | 월납화보험료 | ISR103_월납화 |  |
| 30 | 월초보험료 | ISR103_월초 |  |
| 31 | 환산1 | ISR103_환산 |  |
| 32 | (구)신한생명 | ISR111_건수 |  |
| 32 | 건수 | ISR111_건수 |  |
| 33 | 월납화보험료 | ISR111_월납화 |  |
| 34 | 월초보험료 | ISR111_월초 |  |
| 35 | 환산1 | ISR111_환산 |  |
| 36 | 삼성생명 | ISR108_건수 |  |
| 36 | 건수 | ISR108_건수 |  |
| 37 | 월납화보험료 | ISR108_월납화 |  |
| 38 | 월초보험료 | ISR108_월초 |  |
| 39 | 환산1 | ISR108_환산 |  |
| 40 | 교보생명 | ISR101_건수 |  |
| 40 | 건수 | ISR101_건수 |  |
| 41 | 월납화보험료 | ISR101_월납화 |  |
| 42 | 월초보험료 | ISR101_월초 |  |
| 43 | 환산1 | ISR101_환산 |  |
| 44 | KDB생명 | ISR105_건수 |  |
| 44 | 건수 | ISR105_건수 |  |
| 45 | 월납화보험료 | ISR105_월납화 |  |
| 46 | 월초보험료 | ISR105_월초 |  |
| 47 | 환산1 | ISR105_환산 |  |
| 48 | 메트라이프 | ISR112_건수 |  |
| 48 | 건수 | ISR112_건수 |  |
| 49 | 월납화보험료 | ISR112_월납화 |  |
| 50 | 월초보험료 | ISR112_월초 |  |
| 51 | 환산1 | ISR112_환산 |  |
| 52 | AIA생명 | ISR109_건수 |  |
| 52 | 건수 | ISR109_건수 |  |
| 53 | 월납화보험료 | ISR109_월납화 |  |
| 54 | 월초보험료 | ISR109_월초 |  |
| 55 | 환산1 | ISR109_환산 |  |
| 56 | 흥국생명 | ISR104_건수 |  |
| 56 | 건수 | ISR104_건수 |  |
| 57 | 월납화보험료 | ISR104_월납화 |  |
| 58 | 월초보험료 | ISR104_월초 |  |
| 59 | 환산1 | ISR104_환산 |  |
| 60 | 라이나생명 | ISR114_건수 |  |
| 60 | 건수 | ISR114_건수 |  |
| 61 | 월납화보험료 | ISR114_월납화 |  |
| 62 | 월초보험료 | ISR114_월초 |  |
| 63 | 환산1 | ISR114_환산 |  |
| 64 | ABL생명 | ISR110_건수 |  |
| 64 | 건수 | ISR110_건수 |  |
| 65 | 월납화보험료 | ISR110_월납화 |  |
| 66 | 월초보험료 | ISR110_월초 |  |
| 67 | 환산1 | ISR110_환산 |  |
| 68 | NH생명 | ISR116_건수 |  |
| 68 | 건수 | ISR116_건수 |  |
| 69 | 월납화보험료 | ISR116_월납화 |  |
| 70 | 월초보험료 | ISR116_월초 |  |
| 71 | 환산1 | ISR116_환산 |  |
| 72 | 하나생명 | ISR126_건수 |  |
| 72 | 건수 | ISR126_건수 |  |
| 73 | 월납화보험료 | ISR126_월납화 |  |
| 74 | 월초보험료 | ISR126_월초 |  |
| 75 | 환산1 | ISR126_환산 |  |
| 76 | iM라이프 | ISR113_건수 |  |
| 76 | 건수 | ISR113_건수 |  |
| 77 | 월납화보험료 | ISR113_월납화 |  |
| 78 | 월초보험료 | ISR113_월초 |  |
| 79 | 환산1 | ISR113_환산 |  |
| 80 | IBK연금 | ISR122_건수 |  |
| 80 | 건수 | ISR122_건수 |  |
| 81 | 월납화보험료 | ISR122_월납화 |  |
| 82 | 월초보험료 | ISR122_월초 |  |
| 83 | 환산1 | ISR122_환산 |  |
| 84 | KB생명 | ISR119_건수 |  |
| 84 | 건수 | ISR119_건수 |  |
| 85 | 월납화보험료 | ISR119_월납화 |  |
| 86 | 월초보험료 | ISR119_월초 |  |
| 87 | 환산1 | ISR119_환산 |  |
| 88 | 신한라이프 | ISR118_건수 |  |
| 88 | 건수 | ISR118_건수 |  |
| 89 | 월납화보험료 | ISR118_월납화 |  |
| 90 | 월초보험료 | ISR118_월초 |  |
| 91 | 환산1 | ISR118_환산 |  |
| 92 | 푸르덴셜생명 | ISR121_건수 |  |
| 92 | 건수 | ISR121_건수 |  |
| 93 | 월납화보험료 | ISR121_월납화 |  |
| 94 | 월초보험료 | ISR121_월초 |  |
| 95 | 환산1 | ISR121_환산 |  |
| 96 | 처브라이프생명 | ISR120_건수 |  |
| 96 | 건수 | ISR120_건수 |  |
| 97 | 월납화보험료 | ISR120_월납화 |  |
| 98 | 월초보험료 | ISR120_월초 |  |
| 99 | 환산1 | ISR120_환산 |  |
| 100 | 카디프생명 | ISR124_건수 |  |
| 100 | 건수 | ISR124_건수 |  |
| 101 | 월납화보험료 | ISR124_월납화 |  |
| 102 | 월초보험료 | ISR124_월초 |  |
| 103 | 환산1 | ISR124_환산 |  |
| 104 | 푸본현대생명 | ISR117_건수 |  |
| 104 | 건수 | ISR117_건수 |  |
| 105 | 월납화보험료 | ISR117_월납화 |  |
| 106 | 월초보험료 | ISR117_월초 |  |
| 107 | 환산1 | ISR117_환산 |  |
| 108 | 손보합계 | 손보_건수 |  |
| 108 | 건수 | 손보_건수 |  |
| 109 | 월납화보험료 | 손보_월납화 |  |
| 110 | 월초보험료 | 손보_월초 |  |
| 111 | 환산1 | 손보_환산 |  |
| 112 | 메리츠화재 | ISR205_건수 |  |
| 112 | 건수 | ISR205_건수 |  |
| 113 | 월납화보험료 | ISR205_월납화 |  |
| 114 | 월초보험료 | ISR205_월초 |  |
| 115 | 수정보험료 | ISR205_환산 |  |
| 116 | 현대해상 | ISR207_건수 |  |
| 116 | 건수 | ISR207_건수 |  |
| 117 | 월납화보험료 | ISR207_월납화 |  |
| 118 | 월초보험료 | ISR207_월초 |  |
| 119 | 수정보험료 | ISR207_환산 |  |
| 120 | KB손보 | ISR201_건수 |  |
| 120 | 건수 | ISR201_건수 |  |
| 121 | 월납화보험료 | ISR201_월납화 |  |
| 122 | 월초보험료 | ISR201_월초 |  |
| 123 | 수정보험료 | ISR201_환산 |  |
| 124 | 한화손보 | ISR206_건수 |  |
| 124 | 건수 | ISR206_건수 |  |
| 125 | 월납화보험료 | ISR206_월납화 |  |
| 126 | 월초보험료 | ISR206_월초 |  |
| 127 | 수정보험료 | ISR206_환산 |  |
| 128 | 삼성화재 | ISR210_건수 |  |
| 128 | 건수 | ISR210_건수 |  |
| 129 | 월납화보험료 | ISR210_월납화 |  |
| 130 | 월초보험료 | ISR210_월초 |  |
| 131 | 수정보험료 | ISR210_환산 |  |
| 132 | DB손보 | ISR202_건수 |  |
| 132 | 건수 | ISR202_건수 |  |
| 133 | 월납화보험료 | ISR202_월납화 |  |
| 134 | 월초보험료 | ISR202_월초 |  |
| 135 | 수정보험료 | ISR202_환산 |  |
| 136 | 흥국화재 | ISR208_건수 |  |
| 136 | 건수 | ISR208_건수 |  |
| 137 | 월납화보험료 | ISR208_월납화 |  |
| 138 | 월초보험료 | ISR208_월초 |  |
| 139 | 수정보험료 | ISR208_환산 |  |
| 140 | MG손보 | ISR203_건수 |  |
| 140 | 건수 | ISR203_건수 |  |
| 141 | 월납화보험료 | ISR203_월납화 |  |
| 142 | 월초보험료 | ISR203_월초 |  |
| 143 | 수정보험료 | ISR203_환산 |  |
| 144 | 롯데손보 | ISR209_건수 |  |
| 144 | 건수 | ISR209_건수 |  |
| 145 | 월납화보험료 | ISR209_월납화 |  |
| 146 | 월초보험료 | ISR209_월초 |  |
| 147 | 수정보험료 | ISR209_환산 |  |
| 148 | AIG손보 | ISR204_건수 |  |
| 148 | 건수 | ISR204_건수 |  |
| 149 | 월납화보험료 | ISR204_월납화 |  |
| 150 | 월초보험료 | ISR204_월초 |  |
| 151 | 수정보험료 | ISR204_환산 |  |
| 152 | 농협손보 | ISR212_건수 |  |
| 152 | 건수 | ISR212_건수 |  |
| 153 | 월납화보험료 | ISR212_월납화 |  |
| 154 | 월초보험료 | ISR212_월초 |  |
| 155 | 수정보험료 | ISR212_환산 |  |
| 156 | 라이나손보 | ISR213_건수 |  |
| 156 | 건수 | ISR213_건수 |  |
| 157 | 월납화보험료 | ISR213_월납화 |  |
| 158 | 월초보험료 | ISR213_월초 |  |
| 159 | 수정보험료 | ISR213_환산 |  |
| 160 | 하나손보 | ISR211_건수 |  |
| 160 | 건수 | ISR211_건수 |  |
| 161 | 월납화보험료 | ISR211_월납화 |  |
| 162 | 월초보험료 | ISR211_월초 |  |
| 163 | 수정보험료 | ISR211_환산 |  |
|  | 조직 | 점포명 |  |

**`exGrid_excel` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단코드 | 사업단 |  |
| 2 | 사업단 | 사업단명 |  |
| 3 | 본부코드 | 본부 |  |
| 4 | 본부 | 본부명 |  |
| 5 | 지점코드 | 지점 |  |
| 6 | 지점 | 지점명 |  |
| 7 | 센터(팀) | 센터명 |  |
| 8 | 팀 | 팀명 |  |
| 9 | 사원코드 | 수금사원코드 |  |
| 10 | 사원명 | 수금사원명 |  |
| 11 | 생손보 장기 실적합계 | 전체_건수 |  |
| 11 | 건수 | 전체_건수 |  |
| 12 | 월납화보험료 | 전체_월납화 |  |
| 13 | 월초보험료 | 전체_월초 |  |
| 14 | 환산1 | 전체_환산 |  |
| 15 | 생보합계 | 생보_건수 |  |
| 15 | 건수 | 생보_건수 |  |
| 16 | 월납화보험료 | 생보_월납화 |  |
| 17 | 월초보험료 | 생보_월초 |  |
| 18 | 환산1 | 생보_환산 |  |
| 19 | 한화생명 | ISR107_건수 |  |
| 19 | 건수 | ISR107_건수 |  |
| 20 | 월납화보험료 | ISR107_월납화 |  |
| 21 | 월초보험료 | ISR107_월초 |  |
| 22 | 환산1 | ISR107_환산 |  |
| 23 | 미래에셋생명 | ISR106_건수 |  |
| 23 | 건수 | ISR106_건수 |  |
| 24 | 월납화보험료 | ISR106_월납화 |  |
| 25 | 월초보험료 | ISR106_월초 |  |
| 26 | 환산1 | ISR106_환산 |  |
| 27 | DB생명 | ISR102_건수 |  |
| 27 | 건수 | ISR102_건수 |  |
| 28 | 월납화보험료 | ISR102_월납화 |  |
| 29 | 월초보험료 | ISR102_월초 |  |
| 30 | 환산1 | ISR102_환산 |  |
| 31 | 동양생명 | ISR103_건수 |  |
| 31 | 건수 | ISR103_건수 |  |
| 32 | 월납화보험료 | ISR103_월납화 |  |
| 33 | 월초보험료 | ISR103_월초 |  |
| 34 | 환산1 | ISR103_환산 |  |
| 35 | (구)신한생명 | ISR111_건수 |  |
| 35 | 건수 | ISR111_건수 |  |
| 36 | 월납화보험료 | ISR111_월납화 |  |
| 37 | 월초보험료 | ISR111_월초 |  |
| 38 | 환산1 | ISR111_환산 |  |
| 39 | 삼성생명 | ISR108_건수 |  |
| 39 | 건수 | ISR108_건수 |  |
| 40 | 월납화보험료 | ISR108_월납화 |  |
| 41 | 월초보험료 | ISR108_월초 |  |
| 42 | 환산1 | ISR108_환산 |  |
| 43 | 교보생명 | ISR101_건수 |  |
| 43 | 건수 | ISR101_건수 |  |
| 44 | 월납화보험료 | ISR101_월납화 |  |
| 45 | 월초보험료 | ISR101_월초 |  |
| 46 | 환산1 | ISR101_환산 |  |
| 47 | KDB생명 | ISR105_건수 |  |
| 47 | 건수 | ISR105_건수 |  |
| 48 | 월납화보험료 | ISR105_월납화 |  |
| 49 | 월초보험료 | ISR105_월초 |  |
| 50 | 환산1 | ISR105_환산 |  |
| 51 | 메트라이프 | ISR112_건수 |  |
| 51 | 건수 | ISR112_건수 |  |
| 52 | 월납화보험료 | ISR112_월납화 |  |
| 53 | 월초보험료 | ISR112_월초 |  |
| 54 | 환산1 | ISR112_환산 |  |
| 55 | AIA생명 | ISR109_건수 |  |
| 55 | 건수 | ISR109_건수 |  |
| 56 | 월납화보험료 | ISR109_월납화 |  |
| 57 | 월초보험료 | ISR109_월초 |  |
| 58 | 환산1 | ISR109_환산 |  |
| 59 | 흥국생명 | ISR104_건수 |  |
| 59 | 건수 | ISR104_건수 |  |
| 60 | 월납화보험료 | ISR104_월납화 |  |
| 61 | 월초보험료 | ISR104_월초 |  |
| 62 | 환산1 | ISR104_환산 |  |
| 63 | 라이나생명 | ISR114_건수 |  |
| 63 | 건수 | ISR114_건수 |  |
| 64 | 월납화보험료 | ISR114_월납화 |  |
| 65 | 월초보험료 | ISR114_월초 |  |
| 66 | 환산1 | ISR114_환산 |  |
| 67 | ABL생명 | ISR110_건수 |  |
| 67 | 건수 | ISR110_건수 |  |
| 68 | 월납화보험료 | ISR110_월납화 |  |
| 69 | 월초보험료 | ISR110_월초 |  |
| 70 | 환산1 | ISR110_환산 |  |
| 71 | NH생명 | ISR116_건수 |  |
| 71 | 건수 | ISR116_건수 |  |
| 72 | 월납화보험료 | ISR116_월납화 |  |
| 73 | 월초보험료 | ISR116_월초 |  |
| 74 | 환산1 | ISR116_환산 |  |
| 75 | 하나생명 | ISR126_건수 |  |
| 75 | 건수 | ISR126_건수 |  |
| 76 | 월납화보험료 | ISR126_월납화 |  |
| 77 | 월초보험료 | ISR126_월초 |  |
| 78 | 환산1 | ISR126_환산 |  |
| 79 | iM라이프 | ISR113_건수 |  |
| 79 | 건수 | ISR113_건수 |  |
| 80 | 월납화보험료 | ISR113_월납화 |  |
| 81 | 월초보험료 | ISR113_월초 |  |
| 82 | 환산1 | ISR113_환산 |  |
| 83 | IBK연금 | ISR122_건수 |  |
| 83 | 건수 | ISR122_건수 |  |
| 84 | 월납화보험료 | ISR122_월납화 |  |
| 85 | 월초보험료 | ISR122_월초 |  |
| 86 | 환산1 | ISR122_환산 |  |
| 87 | KB생명 | ISR119_건수 |  |
| 87 | 건수 | ISR119_건수 |  |
| 88 | 월납화보험료 | ISR119_월납화 |  |
| 89 | 월초보험료 | ISR119_월초 |  |
| 90 | 환산1 | ISR119_환산 |  |
| 91 | 신한라이프 | ISR118_건수 |  |
| 91 | 건수 | ISR118_건수 |  |
| 92 | 월납화보험료 | ISR118_월납화 |  |
| 93 | 월초보험료 | ISR118_월초 |  |
| 94 | 환산1 | ISR118_환산 |  |
| 95 | 푸르덴셜생명 | ISR121_건수 |  |
| 95 | 건수 | ISR121_건수 |  |
| 96 | 월납화보험료 | ISR121_월납화 |  |
| 97 | 월초보험료 | ISR121_월초 |  |
| 98 | 환산1 | ISR121_환산 |  |
| 99 | 처브라이프생명 | ISR120_건수 |  |
| 99 | 건수 | ISR120_건수 |  |
| 100 | 월납화보험료 | ISR120_월납화 |  |
| 101 | 월초보험료 | ISR120_월초 |  |
| 102 | 환산1 | ISR120_환산 |  |
| 103 | 카디프생명 | ISR124_건수 |  |
| 103 | 건수 | ISR124_건수 |  |
| 104 | 월납화보험료 | ISR124_월납화 |  |
| 105 | 월초보험료 | ISR124_월초 |  |
| 106 | 환산1 | ISR124_환산 |  |
| 107 | 푸본현대생명 | ISR117_건수 |  |
| 107 | 건수 | ISR117_건수 |  |
| 108 | 월납화보험료 | ISR117_월납화 |  |
| 109 | 월초보험료 | ISR117_월초 |  |
| 110 | 환산1 | ISR117_환산 |  |
| 111 | 손보합계 | 손보_건수 |  |
| 111 | 건수 | 손보_건수 |  |
| 112 | 월납화보험료 | 손보_월납화 |  |
| 113 | 월초보험료 | 손보_월초 |  |
| 114 | 환산1 | 손보_환산 |  |
| 115 | 메리츠화재 | ISR205_건수 |  |
| 115 | 건수 | ISR205_건수 |  |
| 116 | 월납화보험료 | ISR205_월납화 |  |
| 117 | 월초보험료 | ISR205_월초 |  |
| 118 | 수정보험료 | ISR205_환산 |  |
| 119 | 현대해상 | ISR207_건수 |  |
| 119 | 건수 | ISR207_건수 |  |
| 120 | 월납화보험료 | ISR207_월납화 |  |
| 121 | 월초보험료 | ISR207_월초 |  |
| 122 | 수정보험료 | ISR207_환산 |  |
| 123 | KB손보 | ISR201_건수 |  |
| 123 | 건수 | ISR201_건수 |  |
| 124 | 월납화보험료 | ISR201_월납화 |  |
| 125 | 월초보험료 | ISR201_월초 |  |
| 126 | 수정보험료 | ISR201_환산 |  |
| 127 | 한화손보 | ISR206_건수 |  |
| 127 | 건수 | ISR206_건수 |  |
| 128 | 월납화보험료 | ISR206_월납화 |  |
| 129 | 월초보험료 | ISR206_월초 |  |
| 130 | 수정보험료 | ISR206_환산 |  |
| 131 | 삼성화재 | ISR210_건수 |  |
| 131 | 건수 | ISR210_건수 |  |
| 132 | 월납화보험료 | ISR210_월납화 |  |
| 133 | 월초보험료 | ISR210_월초 |  |
| 134 | 수정보험료 | ISR210_환산 |  |
| 135 | DB손보 | ISR202_건수 |  |
| 135 | 건수 | ISR202_건수 |  |
| 136 | 월납화보험료 | ISR202_월납화 |  |
| 137 | 월초보험료 | ISR202_월초 |  |
| 138 | 수정보험료 | ISR202_환산 |  |
| 139 | 흥국화재 | ISR208_건수 |  |
| 139 | 건수 | ISR208_건수 |  |
| 140 | 월납화보험료 | ISR208_월납화 |  |
| 141 | 월초보험료 | ISR208_월초 |  |
| 142 | 수정보험료 | ISR208_환산 |  |
| 143 | MG손보 | ISR203_건수 |  |
| 143 | 건수 | ISR203_건수 |  |
| 144 | 월납화보험료 | ISR203_월납화 |  |
| 145 | 월초보험료 | ISR203_월초 |  |
| 146 | 수정보험료 | ISR203_환산 |  |
| 147 | 롯데손보 | ISR209_건수 |  |
| 147 | 건수 | ISR209_건수 |  |
| 148 | 월납화보험료 | ISR209_월납화 |  |
| 149 | 월초보험료 | ISR209_월초 |  |
| 150 | 수정보험료 | ISR209_환산 |  |
| 151 | AIG손보 | ISR204_건수 |  |
| 151 | 건수 | ISR204_건수 |  |
| 152 | 월납화보험료 | ISR204_월납화 |  |
| 153 | 월초보험료 | ISR204_월초 |  |
| 154 | 수정보험료 | ISR204_환산 |  |
| 155 | 농협손보 | ISR212_건수 |  |
| 155 | 건수 | ISR212_건수 |  |
| 156 | 월납화보험료 | ISR212_월납화 |  |
| 157 | 월초보험료 | ISR212_월초 |  |
| 158 | 수정보험료 | ISR212_환산 |  |
| 159 | 라이나손보 | ISR213_건수 |  |
| 159 | 건수 | ISR213_건수 |  |
| 160 | 월납화보험료 | ISR213_월납화 |  |
| 161 | 월초보험료 | ISR213_월초 |  |
| 162 | 수정보험료 | ISR213_환산 |  |
| 163 | 하나손보 | ISR211_건수 |  |
| 163 | 건수 | ISR211_건수 |  |
| 164 | 월납화보험료 | ISR211_월납화 |  |
| 165 | 월초보험료 | ISR211_월초 |  |
| 166 | 수정보험료 | ISR211_환산 |  |
|  | 조직 | 점포명 |  |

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
