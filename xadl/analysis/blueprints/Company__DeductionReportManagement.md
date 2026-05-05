# Company\DeductionReportManagement.xfdl

## API Calls (2)

**1. line 103** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: dsGbn+"=ds_output"

**2. line 270** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_WSSCD=ds_output

## DTOs (Datasets)

### `ds_WSSCD` (3 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 256 |
| ISRCORPNM | STRING | 256 |
| NO_SORT | STRING | 256 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 20 |
| ACCYYYY | STRING | 8 |
| ACCYYMM_S | STRING | 12 |
| ACCYYMM_E | STRING | 12 |
| TABINDEX | STRING | 4 |

### `ds_tab00` (25 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| GR_COMPANY | STRING | 5 |
| GB_COMPANY | STRING | 40 |
| NM_CHIEF | STRING | 50 |
| SALES_YYMM | STRING | 6 |
| SALES_MON | BIGDECIMAL | 11 |
| RT_F01 | STRING | 40 |
| RT_F17 | STRING | 40 |
| RT_F02 | STRING | 40 |
| RT_F03 | STRING | 40 |
| RT_F04 | STRING | 40 |
| RT_F16 | STRING | 40 |
| RT_F05 | STRING | 40 |
| RT_F06 | STRING | 40 |
| RT_F07 | STRING | 40 |
| RT_F08 | STRING | 40 |
| RT_F09 | STRING | 40 |
| RT_F10 | STRING | 40 |
| RT_F11 | STRING | 40 |
| RT_F12 | STRING | 40 |
| RT_F13 | STRING | 40 |
| RT_F14 | STRING | 40 |
| RT_F15 | STRING | 40 |

### `ds_tab01` (21 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| GR_COMPANY | STRING | 5 |
| GB_COMPANY | STRING | 40 |
| NM_CHIEF | STRING | 50 |
| SALES_YYMM | STRING | 6 |
| SALES_MON | BIGDECIMAL | 11 |
| MON00_AMT | STRING | 40 |
| MON01_AMT | STRING | 40 |
| MON02_AMT | STRING | 40 |
| MON03_AMT | STRING | 40 |
| MON04_AMT | STRING | 40 |
| MON05_AMT | STRING | 40 |
| MON06_AMT | STRING | 40 |
| MON07_AMT | STRING | 40 |
| MON08_AMT | STRING | 40 |
| MON09_AMT | STRING | 40 |
| MON10_AMT | STRING | 40 |
| MON11_AMT | STRING | 40 |
| MON12_AMT | STRING | 40 |

### `ds_tab02` (17 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPNM | STRING | 40 |
| RT_F01 | STRING | 256 |
| RT_F02 | STRING | 256 |
| RT_F03 | STRING | 256 |
| RT_F04 | STRING | 256 |
| RT_F16 | STRING | 256 |
| RT_F05 | STRING | 256 |
| RT_F06 | STRING | 256 |
| RT_F07 | STRING | 256 |
| RT_F08 | STRING | 256 |
| RT_F09 | STRING | 256 |
| RT_F10 | STRING | 256 |
| RT_F11 | STRING | 256 |
| RT_F12 | STRING | 256 |
| RT_F13 | STRING | 256 |
| RT_F14 | STRING | 256 |
| RT_F15 | STRING | 256 |

### `ds_tab03` (16 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| MON00_AMT | STRING | 40 |
| MON01_AMT | STRING | 40 |
| MON02_AMT | STRING | 40 |
| MON03_AMT | STRING | 40 |
| MON04_AMT | STRING | 40 |
| MON05_AMT | STRING | 40 |
| MON06_AMT | STRING | 40 |
| MON07_AMT | STRING | 40 |
| MON08_AMT | STRING | 40 |
| MON09_AMT | STRING | 40 |
| MON10_AMT | STRING | 40 |
| MON11_AMT | STRING | 40 |
| MON12_AMT | STRING | 40 |

### `ds_tab04` (16 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| MON00_AMT | STRING | 40 |
| MON01_AMT | STRING | 40 |
| MON02_AMT | STRING | 40 |
| MON03_AMT | STRING | 40 |
| MON04_AMT | STRING | 40 |
| MON05_AMT | STRING | 40 |
| MON06_AMT | STRING | 40 |
| MON07_AMT | STRING | 40 |
| MON08_AMT | STRING | 40 |
| MON09_AMT | STRING | 40 |
| MON10_AMT | STRING | 40 |
| MON11_AMT | STRING | 40 |
| MON12_AMT | STRING | 40 |

### `ds_tab05` (16 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| MON00_AMT | STRING | 40 |
| MON01_AMT | STRING | 40 |
| MON02_AMT | STRING | 40 |
| MON03_AMT | STRING | 40 |
| MON04_AMT | STRING | 40 |
| MON05_AMT | STRING | 40 |
| MON06_AMT | STRING | 40 |
| MON07_AMT | STRING | 40 |
| MON08_AMT | STRING | 40 |
| MON09_AMT | STRING | 40 |
| MON10_AMT | STRING | 40 |
| MON11_AMT | STRING | 40 |
| MON12_AMT | STRING | 40 |

### `ds_tab06` (16 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| MON00_AMT | STRING | 40 |
| MON01_AMT | STRING | 40 |
| MON02_AMT | STRING | 40 |
| MON03_AMT | STRING | 40 |
| MON04_AMT | STRING | 40 |
| MON05_AMT | STRING | 40 |
| MON06_AMT | STRING | 40 |
| MON07_AMT | STRING | 40 |
| MON08_AMT | STRING | 40 |
| MON09_AMT | STRING | 40 |
| MON10_AMT | STRING | 40 |
| MON11_AMT | STRING | 40 |
| MON12_AMT | STRING | 40 |

### `ds_tab07` (16 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| MON00_AMT | STRING | 40 |
| MON01_AMT | STRING | 40 |
| MON02_AMT | STRING | 40 |
| MON03_AMT | STRING | 40 |
| MON04_AMT | STRING | 40 |
| MON05_AMT | STRING | 40 |
| MON06_AMT | STRING | 40 |
| MON07_AMT | STRING | 40 |
| MON08_AMT | STRING | 40 |
| MON09_AMT | STRING | 40 |
| MON10_AMT | STRING | 40 |
| MON11_AMT | STRING | 40 |
| MON12_AMT | STRING | 40 |

### `ds_tab08` (16 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| MON00_AMT | STRING | 40 |
| MON01_AMT | STRING | 40 |
| MON02_AMT | STRING | 40 |
| MON03_AMT | STRING | 40 |
| MON04_AMT | STRING | 40 |
| MON05_AMT | STRING | 40 |
| MON06_AMT | STRING | 40 |
| MON07_AMT | STRING | 40 |
| MON08_AMT | STRING | 40 |
| MON09_AMT | STRING | 40 |
| MON10_AMT | STRING | 40 |
| MON11_AMT | STRING | 40 |
| MON12_AMT | STRING | 40 |

### `ds_tab09` (16 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| MON00_AMT | STRING | 40 |
| MON01_AMT | STRING | 40 |
| MON02_AMT | STRING | 40 |
| MON03_AMT | STRING | 40 |
| MON04_AMT | STRING | 40 |
| MON05_AMT | STRING | 40 |
| MON06_AMT | STRING | 40 |
| MON07_AMT | STRING | 40 |
| MON08_AMT | STRING | 40 |
| MON09_AMT | STRING | 40 |
| MON10_AMT | STRING | 40 |
| MON11_AMT | STRING | 40 |
| MON12_AMT | STRING | 40 |

### `ds_tab10` (16 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| MON00_AMT | STRING | 40 |
| MON01_AMT | STRING | 40 |
| MON02_AMT | STRING | 40 |
| MON03_AMT | STRING | 40 |
| MON04_AMT | STRING | 40 |
| MON05_AMT | STRING | 40 |
| MON06_AMT | STRING | 40 |
| MON07_AMT | STRING | 40 |
| MON08_AMT | STRING | 40 |
| MON09_AMT | STRING | 40 |
| MON10_AMT | STRING | 40 |
| MON11_AMT | STRING | 40 |
| MON12_AMT | STRING | 40 |

### `ds_tab11` (80 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| MON00_PROMO_TOT | STRING | 40 |
| MON00_DV_PROMOTION1 | STRING | 40 |
| MON00_DV_PROMOTION2 | STRING | 40 |
| MON00_BR_PROMOTION1 | STRING | 40 |
| MON00_FP_PROMOTION1 | STRING | 40 |
| NEWREC_MNP_TOT | STRING | 40 |
| MON01_PROMO_TOT | STRING | 40 |
| MON01_DV_PROMOTION1 | STRING | 40 |
| MON01_DV_PROMOTION2 | STRING | 40 |
| MON01_BR_PROMOTION1 | STRING | 40 |
| MON01_FP_PROMOTION1 | STRING | 40 |
| MON01_NEWREC_MNP_TOT | STRING | 40 |
| MON02_PROMO_TOT | STRING | 40 |
| MON02_DV_PROMOTION1 | STRING | 40 |
| MON02_DV_PROMOTION2 | STRING | 40 |
| MON02_BR_PROMOTION1 | STRING | 40 |
| MON02_FP_PROMOTION1 | STRING | 40 |
| MON02_NEWREC_MNP_TOT | STRING | 40 |
| MON03_PROMO_TOT | STRING | 40 |
| MON03_DV_PROMOTION1 | STRING | 40 |
| MON03_DV_PROMOTION2 | STRING | 40 |
| MON03_BR_PROMOTION1 | STRING | 40 |
| MON03_FP_PROMOTION1 | STRING | 40 |
| MON03_NEWREC_MNP_TOT | STRING | 40 |
| MON04_PROMO_TOT | STRING | 40 |
| MON04_DV_PROMOTION1 | STRING | 40 |
| MON04_DV_PROMOTION2 | STRING | 40 |
| MON04_BR_PROMOTION1 | STRING | 40 |
| MON04_FP_PROMOTION1 | STRING | 40 |
| MON04_NEWREC_MNP_TOT | STRING | 40 |
| MON05_PROMO_TOT | STRING | 40 |
| MON05_DV_PROMOTION1 | STRING | 40 |
| MON05_DV_PROMOTION2 | STRING | 40 |
| MON05_BR_PROMOTION1 | STRING | 40 |
| MON05_FP_PROMOTION1 | STRING | 40 |
| MON05_NEWREC_MNP_TOT | STRING | 40 |
| MON06_PROMO_TOT | STRING | 40 |
| MON06_DV_PROMOTION1 | STRING | 40 |
| MON06_DV_PROMOTION2 | STRING | 40 |
| MON06_BR_PROMOTION1 | STRING | 40 |
| MON06_FP_PROMOTION1 | STRING | 40 |
| MON06_NEWREC_MNP_TOT | STRING | 40 |
| MON07_PROMO_TOT | STRING | 40 |
| MON07_DV_PROMOTION1 | STRING | 40 |
| MON07_DV_PROMOTION2 | STRING | 40 |
| MON07_BR_PROMOTION1 | STRING | 40 |
| MON07_FP_PROMOTION1 | STRING | 40 |
| MON07_NEWREC_MNP_TOT | STRING | 40 |
| MON08_PROMO_TOT | STRING | 40 |
| MON08_DV_PROMOTION1 | STRING | 40 |
| MON08_DV_PROMOTION2 | STRING | 40 |
| MON08_BR_PROMOTION1 | STRING | 40 |
| MON08_FP_PROMOTION1 | STRING | 40 |
| MON08_NEWREC_MNP_TOT | STRING | 40 |
| MON09_PROMO_TOT | STRING | 40 |
| MON09_DV_PROMOTION1 | STRING | 40 |
| MON09_DV_PROMOTION2 | STRING | 40 |
| MON09_BR_PROMOTION1 | STRING | 40 |
| MON09_FP_PROMOTION1 | STRING | 40 |
| MON09_NEWREC_MNP_TOT | STRING | 40 |
| MON10_PROMO_TOT | STRING | 40 |
| MON10_DV_PROMOTION1 | STRING | 40 |
| MON10_DV_PROMOTION2 | STRING | 40 |
| MON10_BR_PROMOTION1 | STRING | 40 |
| MON10_FP_PROMOTION1 | STRING | 40 |
| MON10_NEWREC_MNP_TOT | STRING | 40 |
| MON11_PROMO_TOT | STRING | 40 |
| MON11_DV_PROMOTION1 | STRING | 40 |
| MON11_DV_PROMOTION2 | STRING | 40 |
| MON11_BR_PROMOTION1 | STRING | 40 |
| MON11_FP_PROMOTION1 | STRING | 40 |
| MON11_NEWREC_MNP_TOT | STRING | 40 |
| MON12_PROMO_TOT | STRING | 40 |
| MON12_DV_PROMOTION1 | STRING | 40 |
| MON12_DV_PROMOTION2 | STRING | 40 |
| MON12_BR_PROMOTION1 | STRING | 40 |
| MON12_FP_PROMOTION1 | STRING | 40 |
| MON12_NEWREC_MNP_TOT | STRING | 40 |

## UI Components

### Labels (14)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_10`: 15
- `sta_cdAuthority00`: 정산년도
- `sta_cdAuthority01`: 원수사
- `stc_02`: 15
- `stc_03`: 15
- `stc_00`: 15
- `sta_cdAuthority02`: 정산기간
- `stc_04`: 15
- `stc_40`: 15
- `stc_03`: 3
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]

### Input Controls (1)
- **Combo** (1): cbo_Insure

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 소속 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 1 | 소속 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 1 | 원수사 | 본부명 |  |
| 1 | 소속 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 1 | 소속 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 1 | 소속 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 1 | 소속 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 1 | 소속 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 1 | 소속 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 1 | 소속 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 1 | 소속 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 1 | 소속 | 본부명 |  |
| 1 | 본부명 | 본부명 |  |
| 2 | 지사 | 지사명 |  |
| 2 | 지사 | 지사명 |  |
| 2 | 총수수료 | 지사명 |  |
| 2 | 지사 | 지사명 |  |
| 2 | 지사 | 지사명 |  |
| 2 | 지사 | 지사명 |  |
| 2 | 지사 | 지사명 |  |
| 2 | 지사 | 지사명 |  |
| 2 | 지사 | 지사명 |  |
| 2 | 지사 | 지사명 |  |
| 2 | 지사 | 지사명 |  |
| 2 | 지사명 | 지사명 |  |
| 3 | 지점 | NEWREC_MNP_TOT |  |
| 3 | 지점 | NEWREC_MNP_TOT |  |
| 3 | 환수수수료 | NEWREC_MNP_TOT |  |
| 3 | 지점 | NEWREC_MNP_TOT |  |
| 3 | 지점 | NEWREC_MNP_TOT |  |
| 3 | 지점 | NEWREC_MNP_TOT |  |
| 3 | 지점 | NEWREC_MNP_TOT |  |
| 3 | 지점 | NEWREC_MNP_TOT |  |
| 3 | 지점 | NEWREC_MNP_TOT |  |
| 3 | 지점 | NEWREC_MNP_TOT |  |
| 3 | 지점 | NEWREC_MNP_TOT |  |
| 3 | 총계 | NEWREC_MNP_TOT |  |
| 3 | 신계약월P 합계 | NEWREC_MNP_TOT |  |
| 4 | 등급 | MON00_PROMO_TOT |  |
| 4 | 등급 | MON00_PROMO_TOT |  |
| 4 | 기본경비 | MON00_PROMO_TOT |  |
| 4 | 총액 | MON00_PROMO_TOT |  |
| 4 | 총액 | MON00_PROMO_TOT |  |
| 4 | 총액 | MON00_PROMO_TOT |  |
| 4 | 총액 | MON00_PROMO_TOT |  |
| 4 | 총액 | MON00_PROMO_TOT |  |
| 4 | 총액 | MON00_PROMO_TOT |  |
| 4 | 총액 | MON00_PROMO_TOT |  |
| 4 | 총액 | MON00_PROMO_TOT |  |
| 4 | 총액 | MON00_PROMO_TOT |  |
| 5 | 구분 | MON00_DV_PROMOTION1 |  |
| 5 | 구분 | MON00_DV_PROMOTION1 |  |
| 5 | 비례경비 | MON00_DV_PROMOTION1 |  |
| 5 | 1월 | MON00_DV_PROMOTION1 |  |
| 5 | 1월 | MON00_DV_PROMOTION1 |  |
| 5 | 1월 | MON00_DV_PROMOTION1 |  |
| 5 | 1월 | MON00_DV_PROMOTION1 |  |
| 5 | 1월 | MON00_DV_PROMOTION1 |  |
| 5 | 1월 | MON00_DV_PROMOTION1 |  |
| 5 | 1월 | MON00_DV_PROMOTION1 |  |
| 5 | 1월 | MON00_DV_PROMOTION1 |  |
| 5 | 시상1 | MON00_DV_PROMOTION1 |  |
| 6 | 대표자 (협회등록) | MON00_DV_PROMOTION2 |  |
| 6 |    대표자   (협회등록) | MON00_DV_PROMOTION2 |  |
| 6 | 평가공제 | MON00_DV_PROMOTION2 |  |
| 6 | 2월 | MON00_DV_PROMOTION2 |  |
| 6 | 2월 | MON00_DV_PROMOTION2 |  |
| 6 | 2월 | MON00_DV_PROMOTION2 |  |
| 6 | 2월 | MON00_DV_PROMOTION2 |  |
| 6 | 2월 | MON00_DV_PROMOTION2 |  |
| 6 | 2월 | MON00_DV_PROMOTION2 |  |
| 6 | 2월 | MON00_DV_PROMOTION2 |  |
| 6 | 2월 | MON00_DV_PROMOTION2 |  |
| 6 | 시상2 | MON00_DV_PROMOTION2 |  |
| 7 | 시작월 | MON00_BR_PROMOTION1 |  |
| 7 | 시작월 | MON00_BR_PROMOTION1 |  |
| 7 | 위험충당금 | MON00_BR_PROMOTION1 |  |
| 7 | 3월 | MON00_BR_PROMOTION1 |  |
| 7 | 3월 | MON00_BR_PROMOTION1 |  |
| 7 | 3월 | MON00_BR_PROMOTION1 |  |
| 7 | 3월 | MON00_BR_PROMOTION1 |  |
| 7 | 3월 | MON00_BR_PROMOTION1 |  |
| 7 | 3월 | MON00_BR_PROMOTION1 |  |
| 7 | 3월 | MON00_BR_PROMOTION1 |  |
| 7 | 3월 | MON00_BR_PROMOTION1 |  |
| 7 | 지역시상 | MON00_BR_PROMOTION1 |  |
| 8 | 차월 | MON00_FP_PROMOTION1 |  |
| 8 | 차월 | MON00_FP_PROMOTION1 |  |
| 8 | 비례경비II | MON00_FP_PROMOTION1 |  |
| 8 | 4월 | MON00_FP_PROMOTION1 |  |
| 8 | 4월 | MON00_FP_PROMOTION1 |  |
| 8 | 4월 | MON00_FP_PROMOTION1 |  |
| 8 | 4월 | MON00_FP_PROMOTION1 |  |
| 8 | 4월 | MON00_FP_PROMOTION1 |  |
| 8 | 4월 | MON00_FP_PROMOTION1 |  |
| 8 | 4월 | MON00_FP_PROMOTION1 |  |
| 8 | 4월 | MON00_FP_PROMOTION1 |  |
| 8 | FP시상 | MON00_FP_PROMOTION1 |  |
| 9 | 총수수료 | MON01_NEWREC_MNP_TOT |  |
| 9 | 총액 | MON01_NEWREC_MNP_TOT |  |
| 9 | 리쿠르팅 | MON01_NEWREC_MNP_TOT |  |
| 9 | 5월 | MON01_NEWREC_MNP_TOT |  |
| 9 | 5월 | MON01_NEWREC_MNP_TOT |  |
| 9 | 5월 | MON01_NEWREC_MNP_TOT |  |
| 9 | 5월 | MON01_NEWREC_MNP_TOT |  |
| 9 | 5월 | MON01_NEWREC_MNP_TOT |  |
| 9 | 5월 | MON01_NEWREC_MNP_TOT |  |
| 9 | 5월 | MON01_NEWREC_MNP_TOT |  |
| 9 | 5월 | MON01_NEWREC_MNP_TOT |  |
| 9 | 1월 | MON01_NEWREC_MNP_TOT |  |
| 9 | 신계약월P 합계 | MON01_NEWREC_MNP_TOT |  |
| 10 | 분할차감
 및지급액 | MON01_PROMO_TOT |  |
| 10 | 1월 | MON01_PROMO_TOT |  |
| 10 | 위험충당금II | MON01_PROMO_TOT |  |
| 10 | 6월 | MON01_PROMO_TOT |  |
| 10 | 6월 | MON01_PROMO_TOT |  |
| 10 | 6월 | MON01_PROMO_TOT |  |
| 10 | 6월 | MON01_PROMO_TOT |  |
| 10 | 6월 | MON01_PROMO_TOT |  |
| 10 | 6월 | MON01_PROMO_TOT |  |
| 10 | 6월 | MON01_PROMO_TOT |  |
| 10 | 6월 | MON01_PROMO_TOT |  |
| 10 | 계 | MON01_PROMO_TOT |  |
| 11 | 환수수수료 | MON01_DV_PROMOTION1 |  |
| 11 | 2월 | MON01_DV_PROMOTION1 |  |
| 11 | 지사경비이체 | MON01_DV_PROMOTION1 |  |
| 11 | 7월 | MON01_DV_PROMOTION1 |  |
| 11 | 7월 | MON01_DV_PROMOTION1 |  |
| 11 | 7월 | MON01_DV_PROMOTION1 |  |
| 11 | 7월 | MON01_DV_PROMOTION1 |  |
| 11 | 7월 | MON01_DV_PROMOTION1 |  |
| 11 | 7월 | MON01_DV_PROMOTION1 |  |
| 11 | 7월 | MON01_DV_PROMOTION1 |  |
| 11 | 7월 | MON01_DV_PROMOTION1 |  |
| 11 | 시상1 | MON01_DV_PROMOTION1 |  |
| 12 | 기본경비 | MON01_DV_PROMOTION2 |  |
| 12 | 3월 | MON01_DV_PROMOTION2 |  |
| 12 | 기타공제1 | MON01_DV_PROMOTION2 |  |
| 12 | 8월 | MON01_DV_PROMOTION2 |  |
| 12 | 8월 | MON01_DV_PROMOTION2 |  |
| 12 | 8월 | MON01_DV_PROMOTION2 |  |
| 12 | 8월 | MON01_DV_PROMOTION2 |  |
| 12 | 8월 | MON01_DV_PROMOTION2 |  |
| 12 | 8월 | MON01_DV_PROMOTION2 |  |
| 12 | 8월 | MON01_DV_PROMOTION2 |  |
| 12 | 8월 | MON01_DV_PROMOTION2 |  |
| 12 | 시상2 | MON01_DV_PROMOTION2 |  |
| 13 | 비례경비 | MON01_BR_PROMOTION1 |  |
| 13 | 4월 | MON01_BR_PROMOTION1 |  |
| 13 | 원천징수 | MON01_BR_PROMOTION1 |  |
| 13 | 9월 | MON01_BR_PROMOTION1 |  |
| 13 | 9월 | MON01_BR_PROMOTION1 |  |
| 13 | 9월 | MON01_BR_PROMOTION1 |  |
| 13 | 9월 | MON01_BR_PROMOTION1 |  |
| 13 | 9월 | MON01_BR_PROMOTION1 |  |
| 13 | 9월 | MON01_BR_PROMOTION1 |  |
| 13 | 9월 | MON01_BR_PROMOTION1 |  |
| 13 | 9월 | MON01_BR_PROMOTION1 |  |
| 13 | 지역시상 | MON01_BR_PROMOTION1 |  |
| 14 | 평가공제 | MON01_FP_PROMOTION1 |  |
| 14 | 5월 | MON01_FP_PROMOTION1 |  |
| 14 | 기타공제2 | MON01_FP_PROMOTION1 |  |
| 14 | 10월 | MON01_FP_PROMOTION1 |  |
| 14 | 10월 | MON01_FP_PROMOTION1 |  |
| 14 | 10월 | MON01_FP_PROMOTION1 |  |
| 14 | 10월 | MON01_FP_PROMOTION1 |  |
| 14 | 10월 | MON01_FP_PROMOTION1 |  |
| 14 | 10월 | MON01_FP_PROMOTION1 |  |
| 14 | 10월 | MON01_FP_PROMOTION1 |  |
| 14 | 10월 | MON01_FP_PROMOTION1 |  |
| 14 | FP시상 | MON01_FP_PROMOTION1 |  |
| 15 | 위험충당금 | MON02_NEWREC_MNP_TOT |  |
| 15 | 6월 | MON02_NEWREC_MNP_TOT |  |
| 15 | 도입 | MON02_NEWREC_MNP_TOT |  |
| 15 | 11월 | MON02_NEWREC_MNP_TOT |  |
| 15 | 11월 | MON02_NEWREC_MNP_TOT |  |
| 15 | 11월 | MON02_NEWREC_MNP_TOT |  |
| 15 | 11월 | MON02_NEWREC_MNP_TOT |  |
| 15 | 11월 | MON02_NEWREC_MNP_TOT |  |
| 15 | 11월 | MON02_NEWREC_MNP_TOT |  |
| 15 | 11월 | MON02_NEWREC_MNP_TOT |  |
| 15 | 11월 | MON02_NEWREC_MNP_TOT |  |
| 15 | 2월 | MON02_NEWREC_MNP_TOT |  |
| 15 | 신계약월P 합계 | MON02_NEWREC_MNP_TOT |  |
| 16 | 비례경비II | MON02_PROMO_TOT |  |
| 16 | 7월 | MON02_PROMO_TOT |  |
| 16 | 배출 | MON02_PROMO_TOT |  |
| 16 | 12월 | MON02_PROMO_TOT |  |
| 16 | 12월 | MON02_PROMO_TOT |  |
| 16 | 12월 | MON02_PROMO_TOT |  |
| 16 | 12월 | MON02_PROMO_TOT |  |
| 16 | 12월 | MON02_PROMO_TOT |  |
| 16 | 12월 | MON02_PROMO_TOT |  |
| 16 | 12월 | MON02_PROMO_TOT |  |
| 16 | 12월 | MON02_PROMO_TOT |  |
| 16 | 계 | MON02_PROMO_TOT |  |
| 17 | 리쿠르팅 | MON02_DV_PROMOTION1 |  |
| 17 | 8월 | MON02_DV_PROMOTION1 |  |
| 17 | 실지급액 | MON02_DV_PROMOTION1 |  |
| 17 | 시상1 | MON02_DV_PROMOTION1 |  |
| 18 | 위험충당금II | MON02_DV_PROMOTION2 |  |
| 18 | 9월 | MON02_DV_PROMOTION2 |  |
| 18 | 시상2 | MON02_DV_PROMOTION2 |  |
| 19 | 지사경비이체 | MON02_BR_PROMOTION1 |  |
| 19 | 10월 | MON02_BR_PROMOTION1 |  |
| 19 | 지역시상 | MON02_BR_PROMOTION1 |  |
| 20 | 기타공제1 | MON02_FP_PROMOTION1 |  |
| 20 | 11월 | MON02_FP_PROMOTION1 |  |
| 20 | FP시상 | MON02_FP_PROMOTION1 |  |
| 21 | 원천징수 | MON03_NEWREC_MNP_TOT |  |
| 21 | 12월 | MON03_NEWREC_MNP_TOT |  |
| 21 | 3월 | MON03_NEWREC_MNP_TOT |  |
| 21 | 신계약월P 합계 | MON03_NEWREC_MNP_TOT |  |
| 22 | 기타공제2 | MON03_PROMO_TOT |  |
| 22 | 계 | MON03_PROMO_TOT |  |
| 23 | 도입 | MON03_DV_PROMOTION1 |  |
| 23 | 시상1 | MON03_DV_PROMOTION1 |  |
| 24 | 배출 | MON03_DV_PROMOTION2 |  |
| 24 | 시상2 | MON03_DV_PROMOTION2 |  |
| 25 | 실지급액 | MON03_BR_PROMOTION1 |  |
| 25 | 지역시상 | MON03_BR_PROMOTION1 |  |
| 26 | FP시상 | MON03_FP_PROMOTION1 |  |
| 27 | 4월 | MON04_NEWREC_MNP_TOT |  |
| 27 | 신계약월P 합계 | MON04_NEWREC_MNP_TOT |  |
| 28 | 계 | MON04_PROMO_TOT |  |
| 29 | 시상1 | MON04_DV_PROMOTION1 |  |
| 30 | 시상2 | MON04_DV_PROMOTION2 |  |
| 31 | 지역시상 | MON04_BR_PROMOTION1 |  |
| 32 | FP시상 | MON04_FP_PROMOTION1 |  |
| 33 | 5월 | MON05_NEWREC_MNP_TOT |  |
| 33 | 신계약월P 합계 | MON05_NEWREC_MNP_TOT |  |
| 34 | 계 | MON05_PROMO_TOT |  |
| 35 | 시상1 | MON05_DV_PROMOTION1 |  |
| 36 | 시상2 | MON05_DV_PROMOTION2 |  |
| 37 | 지역시상 | MON05_BR_PROMOTION1 |  |
| 38 | FP시상 | MON05_FP_PROMOTION1 |  |
| 39 | 6월 | MON06_NEWREC_MNP_TOT |  |
| 39 | 신계약월P 합계 | MON06_NEWREC_MNP_TOT |  |
| 40 | 계 | MON06_PROMO_TOT |  |
| 41 | 시상1 | MON06_DV_PROMOTION1 |  |
| 42 | 시상2 | MON06_DV_PROMOTION2 |  |
| 43 | 지역시상 | MON06_BR_PROMOTION1 |  |
| 44 | FP시상 | MON06_FP_PROMOTION1 |  |
| 45 | 7월 | MON07_NEWREC_MNP_TOT |  |
| 45 | 신계약월P 합계 | MON07_NEWREC_MNP_TOT |  |
| 46 | 계 | MON07_PROMO_TOT |  |
| 47 | 시상1 | MON07_DV_PROMOTION1 |  |
| 48 | 시상2 | MON07_DV_PROMOTION2 |  |
| 49 | 지역시상 | MON07_BR_PROMOTION1 |  |
| 50 | FP시상 | MON07_FP_PROMOTION1 |  |
| 51 | 8월 | MON08_NEWREC_MNP_TOT |  |
| 51 | 신계약월P 합계 | MON08_NEWREC_MNP_TOT |  |
| 52 | 계 | MON08_PROMO_TOT |  |
| 53 | 시상1 | MON08_DV_PROMOTION1 |  |
| 54 | 시상2 | MON08_DV_PROMOTION2 |  |
| 55 | 지역시상 | MON08_BR_PROMOTION1 |  |
| 56 | FP시상 | MON08_FP_PROMOTION1 |  |
| 57 | 9월 | MON09_NEWREC_MNP_TOT |  |
| 57 | 신계약월P 합계 | MON09_NEWREC_MNP_TOT |  |
| 58 | 계 | MON09_PROMO_TOT |  |
| 59 | 시상1 | MON09_DV_PROMOTION1 |  |
| 60 | 시상2 | MON09_DV_PROMOTION2 |  |
| 61 | 지역시상 | MON09_BR_PROMOTION1 |  |
| 62 | FP시상 | MON09_FP_PROMOTION1 |  |
| 63 | 10월 | MON10_NEWREC_MNP_TOT |  |
| 63 | 신계약월P 합계 | MON10_NEWREC_MNP_TOT |  |
| 64 | 계 | MON10_PROMO_TOT |  |
| 65 | 시상1 | MON10_DV_PROMOTION1 |  |
| 66 | 시상2 | MON10_DV_PROMOTION2 |  |
| 67 | 지역시상 | MON10_BR_PROMOTION1 |  |
| 68 | FP시상 | MON10_FP_PROMOTION1 |  |
| 69 | 11월 | MON11_NEWREC_MNP_TOT |  |
| 69 | 신계약월P 합계 | MON11_NEWREC_MNP_TOT |  |
| 70 | 계 | MON11_PROMO_TOT |  |
| 71 | 시상1 | MON11_DV_PROMOTION1 |  |
| 72 | 시상2 | MON11_DV_PROMOTION2 |  |
| 73 | 지역시상 | MON11_BR_PROMOTION1 |  |
| 74 | FP시상 | MON11_FP_PROMOTION1 |  |
| 75 | 12월 | MON12_NEWREC_MNP_TOT |  |
| 75 | 신계약월P 합계 | MON12_NEWREC_MNP_TOT |  |
| 76 | 계 | MON12_PROMO_TOT |  |
| 77 | 시상1 | MON12_DV_PROMOTION1 |  |
| 78 | 시상2 | MON12_DV_PROMOTION2 |  |
| 79 | 지역시상 | MON12_BR_PROMOTION1 |  |
| 80 | FP시상 | MON12_FP_PROMOTION1 |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
