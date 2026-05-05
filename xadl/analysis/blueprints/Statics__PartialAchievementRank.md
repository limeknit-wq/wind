# Statics\PartialAchievementRank.xfdl

## API Calls (1)

**1. line 173** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (11 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 순위구분 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 상품구분 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 조회구분 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 본사구분 | STRING | 256 |

### `ds_list` (33 cols)

| Column | Type | Size |
|---|---|---|
| 순위 | BIGDECIMAL | 20 |
| 사원코드 | STRING | 20 |
| 사원명 | STRING | 50 |
| 직급명 | STRING | 30 |
| 사업단 | STRING | 256 |
| 사업단명 | STRING | 80 |
| 본부 | STRING | 256 |
| 본부명 | STRING | 80 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 총건수 | INT | 11 |
| 총월납화보험료 | BIGDECIMAL | 20 |
| 총초회보험료 | BIGDECIMAL | 20 |
| 총보험료 | BIGDECIMAL | 20 |
| 총환산 | BIGDECIMAL | 20 |
| 생보_건수 | INT | 11 |
| 생보_월납화보험료 | BIGDECIMAL | 20 |
| 생보_초회보험료 | BIGDECIMAL | 20 |
| 생보_월납보험료 | BIGDECIMAL | 20 |
| 생보_환산 | BIGDECIMAL | 20 |
| 손보_건수 | INT | 11 |
| 손보_월납화보험료 | BIGDECIMAL | 20 |
| 손보_초회보험료 | BIGDECIMAL | 20 |
| 손보_월납보험료 | BIGDECIMAL | 20 |
| 손보_환산 | BIGDECIMAL | 20 |
| 자동차_건수 | INT | 11 |
| 자동차_월납화보험료 | BIGDECIMAL | 20 |
| 자동차_초회보험료 | BIGDECIMAL | 20 |
| 일반_건수 | INT | 11 |
| 일반_월납화보험료 | BIGDECIMAL | 20 |
| 일반_초회보험료 | BIGDECIMAL | 20 |

### `ds_list00` (72 cols)

| Column | Type | Size |
|---|---|---|
| 자신 | BIGDECIMAL | 20 |
| 레벨 | STRING | 256 |
| 코드 | STRING | 15 |
| 명칭 | STRING | 80 |
| 상위 | INT | 11 |
| 사업단코드 | STRING | 15 |
| 사업단명 | STRING | 80 |
| 본부코드 | STRING | 15 |
| 본부명 | STRING | 80 |
| 지점코드 | STRING | 15 |
| 지점명 | STRING | 80 |
| 센터코드 | STRING | 15 |
| 센터명 | STRING | 80 |
| 팀코드 | STRING | 15 |
| 팀명 | STRING | 80 |
| 사원명 | STRING | 50 |
| 사원코드 | STRING | 15 |
| 재직구분 | STRING | 50 |
| 당월재적 | BIGDECIMAL | 15 |
| 전월재적 | BIGDECIMAL | 15 |
| 재적_전월비 | BIGDECIMAL | 15 |
| 당월가동 | BIGDECIMAL | 15 |
| 전월가동 | BIGDECIMAL | 15 |
| 가동_전월비 | BIGDECIMAL | 15 |
| 가동율 | BIGDECIMAL | 15 |
| 인당생산성 | BIGDECIMAL | 15 |
| 생보_건수 | BIGDECIMAL | 15 |
| 생보_월납화보험료 | BIGDECIMAL | 15 |
| 생보_초회보험료 | BIGDECIMAL | 15 |
| 생보_월납보험료 | BIGDECIMAL | 15 |
| 생보_전월건수 | BIGDECIMAL | 15 |
| 생보_전월초회보험료 | BIGDECIMAL | 15 |
| 생보_전월비 | BIGDECIMAL | 15 |
| 생보_연금 | BIGDECIMAL | 15 |
| 생보_연금보험료 | BIGDECIMAL | 15 |
| 생보_저축 | BIGDECIMAL | 15 |
| 생보_저축보험료 | BIGDECIMAL | 15 |
| 생보_보장 | BIGDECIMAL | 15 |
| 생보_보장보험료 | BIGDECIMAL | 15 |
| 생보_종신 | BIGDECIMAL | 15 |
| 생보_종신보험료 | BIGDECIMAL | 15 |
| 생보_변액 | BIGDECIMAL | 15 |
| 생보_변액보험료 | BIGDECIMAL | 15 |
| 생보_기타 | BIGDECIMAL | 15 |
| 생보_기타보험료 | BIGDECIMAL | 15 |
| 손보_건수 | BIGDECIMAL | 15 |
| 손보_월납화보험료 | BIGDECIMAL | 15 |
| 손보_초회보험료 | BIGDECIMAL | 15 |
| 손보_월납보험료 | BIGDECIMAL | 15 |
| 손보_전월건수 | BIGDECIMAL | 15 |
| 손보_전월초회보험료 | BIGDECIMAL | 15 |
| 손보_전월비 | BIGDECIMAL | 15 |
| 손보_연금 | BIGDECIMAL | 15 |
| 손보_연금보험료 | BIGDECIMAL | 15 |
| 손보_저축 | BIGDECIMAL | 15 |
| 손보_저축보험료 | BIGDECIMAL | 15 |
| 손보_보장 | BIGDECIMAL | 15 |
| 손보_보장보험료 | BIGDECIMAL | 15 |
| 손보_재물 | BIGDECIMAL | 15 |
| 손보_재물보험료 | BIGDECIMAL | 15 |
| 손보_기타 | BIGDECIMAL | 15 |
| 손보_기타보험료 | BIGDECIMAL | 15 |
| 자동차_건수 | BIGDECIMAL | 15 |
| 자동차_원수보험료 | BIGDECIMAL | 15 |
| 자동차_전월건수 | BIGDECIMAL | 15 |
| 자동차_전월원수보험료 | BIGDECIMAL | 15 |
| 자동차_전월비 | BIGDECIMAL | 15 |
| 일반_건수 | BIGDECIMAL | 15 |
| 일반_원수보험료 | BIGDECIMAL | 15 |
| 일반_전월건수 | BIGDECIMAL | 15 |
| 일반_전월원수보험료 | BIGDECIMAL | 15 |
| 일반_전월비 | BIGDECIMAL | 15 |

### `innerdataset` (14 cols)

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
- `sta_dept00`: 조회기간
- `sta_monthCal00`: 보험사
- `stc_05`: 15
- `stc_04`: 20
- `stc_06`: 5
- `stc_12`: 15
- `sta_dept01`: 계약상태
- `stc_13`: 15
- `sta_dept03`: 상품구분
- `stc_14`: 15
- `stc_16`: 15
- `sta_ynRetire02`: 조회구분
- `stc_18`: 15
- `sta_dept02`: 순위구분
- `stc_10`: 15
- `stc_19`: 15
- `stc_20`: 15
- `sta_FP01`: 납입방법
- `stc_02`: 15
- `stc_11`: 15
- `stc_03`: 20
- `stc_21`: 15
- `stc_16`: 15
- `sta_cdJobres01`: ※ 통계관리 메뉴 "월납화보험료" 일시납 합산제외 적용

### Input Controls (9)
- **Combo** (6): cbo_insure, Combo00, Combo02, Combo01, Combo03, Combo04
- **Radio** (2): Radio02, Radio01
- **CheckBox** (1): CheckBox01

### Combo/Radio Options
- **Combo02** (Combo): 장기=장기 | 일반=일반 | 자동차=자동차
- **Combo01** (Combo): 총건수=총건수 | 생보건수=생보건수 | 손보건수=손보건수 | 총보험료=총보험료 | 생보보험료=생보보험료 | 손보보험료=손보보험료 | 총월납화보험료=총월납화보험료 | 생보월납화보험료=생보월납화보험료 | 손보월납화보험료=손보월납화보험료
- **Combo03** (Combo): - 전체 - | 월납=월납 | 3개월납=3개월납 | 6개월납=6개월납 | 년납=년납 | 일시납=일시납
- **Combo04** (Combo): 사업단=사업단 | 본부=본부 | 지점=지점 | 센터=센터(팀) | 팀=팀 | 사원=사원
- **Radio02** (Radio): 전체 | L=생보 | N=손보
- **Radio01** (Radio): 사업단=사업단 | 본부=본부 | 지점=지점 | 센터=센터(팀) | 팀=팀 | 사원=사원

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 센터(팀) | 센터명 |  |
| 5 | 팀 | 팀명 |  |
| 6 | 사원코드 | 사원코드 |  |
| 7 | 사원명 | 사원명 |  |
| 8 | 생손보 장기업적 | 총건수 |  |
| 8 | 건수 | 총건수 |  |
| 9 | 월납화보험료 | 총월납화보험료 |  |
| 10 | 초회보험료 | 총초회보험료 |  |
| 11 | 보험료 | 총보험료 |  |
| 12 | 환산 | 총환산 |  |
| 13 | 생보업적 | 생보_건수 |  |
| 13 | 건수 | 생보_건수 |  |
| 14 | 월납화보험료 | 생보_월납화보험료 |  |
| 15 | 초회보험료 | 생보_초회보험료 |  |
| 16 | 월납보험료 | 생보_월납보험료 |  |
| 17 | 환산 | 생보_환산 |  |
| 18 | 손보(장기)업적 | 손보_건수 |  |
| 18 | 건수 | 손보_건수 |  |
| 19 | 월납화보험료 | 손보_월납화보험료 |  |
| 20 | 초회보험료 | 손보_초회보험료 |  |
| 21 | 월납보험료 | 손보_월납보험료 |  |
| 22 | 환산 | 손보_환산 |  |
| 23 | 자동차 | 자동차_건수 |  |
| 23 | 건수 | 자동차_건수 |  |
| 24 | 월납화보험료 | 자동차_월납화보험료 |  |
| 25 | 초회보험료 | 자동차_초회보험료 |  |
| 26 | 일반 | 일반_건수 |  |
| 26 | 건수 | 일반_건수 |  |
| 27 | 월납화보험료 | 일반_월납화보험료 |  |
| 28 | 초회보험료 | 일반_초회보험료 |  |
|  | 순위 | 순위 |  |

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
| 9 | 사원코드 | 사원코드 |  |
| 10 | 사원명 | 사원명 |  |
| 11 | 생손보 장기업적 | 총건수 |  |
| 11 | 건수 | 총건수 |  |
| 12 | 월납화보험료 | 총월납화보험료 |  |
| 13 | 초회보험료 | 총초회보험료 |  |
| 14 | 보험료 | 총보험료 |  |
| 15 | 환산 | 총환산 |  |
| 16 | 생보업적 | 생보_건수 |  |
| 16 | 건수 | 생보_건수 |  |
| 17 | 월납화보험료 | 생보_월납화보험료 |  |
| 18 | 초회보험료 | 생보_초회보험료 |  |
| 19 | 월납보험료 | 생보_월납보험료 |  |
| 20 | 환산 | 생보_환산 |  |
| 21 | 손보(장기)업적 | 손보_건수 |  |
| 21 | 건수 | 손보_건수 |  |
| 22 | 월납화보험료 | 손보_월납화보험료 |  |
| 23 | 초회보험료 | 손보_초회보험료 |  |
| 24 | 월납보험료 | 손보_월납보험료 |  |
| 25 | 환산 | 손보_환산 |  |
| 26 | 자동차 | 자동차_건수 |  |
| 26 | 건수 | 자동차_건수 |  |
| 27 | 월납화보험료 | 자동차_월납화보험료 |  |
| 28 | 초회보험료 | 자동차_초회보험료 |  |
| 29 | 일반 | 일반_건수 |  |
| 29 | 건수 | 일반_건수 |  |
| 30 | 월납화보험료 | 일반_월납화보험료 |  |
| 31 | 초회보험료 | 일반_초회보험료 |  |
|  | 순위 | 순위 |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_CSV`: **CSV** → `fn_csv`

### Popups (1)
- `pdp_commonBtn`: url=``
