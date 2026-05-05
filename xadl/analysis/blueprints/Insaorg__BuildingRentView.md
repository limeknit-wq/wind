# Insaorg\BuildingRentView.xfdl

## API Calls (1)

**1. line 86** — callback: `fn_afterSearch`
- args: `"점포코드="+sDeptCd+" 보험사코드="+sInsure`
- inDatasets: ds_input=ds_input
- outDatasets: ds_leaseview=ds_output

## DTOs (Datasets)

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 업적년월 | STRING | 256 |

### `ds_leaseview` (31 cols)

| Column | Type | Size |
|---|---|---|
| NM_ISRCORP | STRING | 256 |
| NM_LV2 | STRING | 256 |
| NM_LV4 | STRING | 256 |
| NM_LV5 | STRING | 256 |
| NO_SORT1 | STRING | 256 |
| NO_SORT2 | STRING | 256 |
| NO_SORT3 | STRING | 256 |
| ROW_LEVEL | STRING | 256 |
| DT_RENTSTART | STRING | 256 |
| DT_RENTEND | STRING | 256 |
| RENTAL_AREA | STRING | 256 |
| EXCLUSIVE_AREA | STRING | 256 |
| DEPOSIT_AMT | STRING | 256 |
| RENTAL_AMT | STRING | 256 |
| MAINTN_AMT | STRING | 256 |
| FURNITURE_AMT | STRING | 256 |
| INTERIOR_AMT | STRING | 256 |
| CVTMON_AMT | STRING | 256 |
| GOAL_TOTAL | STRING | 256 |
| NEXTMON_AMT | STRING | 256 |
| MEMO | STRING | 256 |
| M0_MONP | STRING | 256 |
| M0_CVTP | STRING | 256 |
| AVR_3MON | STRING | 256 |
| PCT_EXPECT | STRING | 256 |
| M1_MONP | STRING | 256 |
| M1_CVTP | STRING | 256 |
| M2_MONP | STRING | 256 |
| M2_ACCP | STRING | 256 |
| M3_MONP | STRING | 256 |
| M3_ACCP | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (17)
- `stc_40`: 15
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_03`: 15
- `stc_04`: 15
- `stc_08`: 15
- `sta_FP`: 윈수사
- `stc_11`: 20
- `stc_02`: 15
- `sta_ynRetire04`: 업적년월
- `st_STitle`: 지사임차현황

### Input Controls (2)
- **Combo** (1): cbo_Insure
- **Radio** (1): Radio00

### Combo/Radio Options
- **Radio00** (Radio): A=전체 | B=원수사별 | C=본부별 | D=지사별 | E=지점별

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 임차지원 | NM_LV2 |  |
| 1 | 지역본부 | NM_LV2 |  |
| 2 | 지사 | NM_LV4 |  |
| 3 | 지점 | NM_LV5 |  |
| 4 | 협회
 신고번호 |  |  |
| 5 | 임차
 개시월 | DT_RENTSTART |  |
| 6 | 임차
 종료월 | DT_RENTEND |  |
| 7 | 임차
 면적 | RENTAL_AREA |  |
| 8 | 전용
 면적 | EXCLUSIVE_AREA |  |
| 9 | 임차지원 | DEPOSIT_AMT |  |
| 9 | 보증금 | DEPOSIT_AMT |  |
| 10 | 월임차료 | RENTAL_AMT |  |
| 11 | 관리비 | MAINTN_AMT |  |
| 12 | 집기(인테리어)지원 | FURNITURE_AMT |  |
| 12 | 집기 | FURNITURE_AMT |  |
| 13 | 인테리어 | INTERIOR_AMT |  |
| 14 | 환산월
 임차료 | CVTMON_AMT |  |
| 15 | 목표계 | GOAL_TOTAL |  |
| 16 | 차월적용
 목표 | NEXTMON_AMT |  |
| 17 | 당월업적 | M0_MONP |  |
| 17 | 월납P | M0_MONP |  |
| 18 | 환산P | M0_CVTP |  |
| 19 | 3개월평균 | AVR_3MON |  |
| 20 | 예상
 달성율
 (%) | PCT_EXPECT |  |
| 21 | 최근업적 | M1_MONP |  |
| 21 | M-1 | M1_MONP |  |
| 21 | 월납P | M1_MONP |  |
| 22 | 환산P | M1_CVTP |  |
| 23 | M-2 | M2_MONP |  |
| 23 | 월납P | M2_MONP |  |
| 24 | 환산/정산P | M2_ACCP |  |
| 25 | M-3 | M3_MONP |  |
| 25 | 월납P | M3_MONP |  |
| 26 | 환산/정산P | M3_ACCP |  |
| 27 | 비고 | MEMO |  |
|  | 원수사 | NM_ISRCORP |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
