# Statics\NewContractSalesRating.xfdl

## API Calls (2)

**1. line 96** — callback: `fn_carSearch`
- inDatasets: ds_input=ds_input
- outDatasets: fv_outDs_long+"=ds_output_long"

**2. line 159** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: fv_outDs_car+"=ds_output_car"

## DTOs (Datasets)

### `ds_car` (14 cols)

| Column | Type | Size |
|---|---|---|
| 순위 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |
| 생보등록일자 | STRING | 256 |
| 손보등록일자 | STRING | 256 |
| 건수 | STRING | 256 |
| 보험료 | STRING | 256 |

### `ds_car00` (14 cols)

| Column | Type | Size |
|---|---|---|
| 순위 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |
| 생보등록일자 | STRING | 256 |
| 손보등록일자 | STRING | 256 |
| 건수 | STRING | 256 |
| 보험료 | STRING | 256 |

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 메뉴ID | STRING | 10 |
| 단위구분 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 조회시작일자 | STRING | 8 |
| 조회종료일자 | STRING | 8 |
| 순위구분 | STRING | 10 |
| 접수상태 | STRING | 10 |

### `ds_long` (16 cols)

| Column | Type | Size |
|---|---|---|
| 순위 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |
| 생보등록일자 | STRING | 256 |
| 손보등록일자 | STRING | 256 |
| 건수 | STRING | 256 |
| 월납P | STRING | 256 |
| 월납환산P | STRING | 256 |
| 환산성적 | STRING | 256 |

### `ds_long00` (16 cols)

| Column | Type | Size |
|---|---|---|
| 순위 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |
| 생보등록일자 | STRING | 256 |
| 손보등록일자 | STRING | 256 |
| 건수 | STRING | 256 |
| 월납P | STRING | 256 |
| 월납환산P | STRING | 256 |
| 환산성적 | STRING | 256 |

### `innerdataset` (10 cols)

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

## UI Components

### Labels (26)
- `st_STitle`: 장기보험 순위 속보
- `st_STitle00`: 자동차 순위 속보
- `st_STitle`: 장기보험 순위 속보
- `st_STitle00`: 자동차 순위 속보
- `stc_40`: 15
- `sta_unitGbn`: 단위구분
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_ynRetire`: 기준일자
- `stc_10`: 15
- `stc_18`: 20
- `stc_06`: 15
- `sta_type`: 실적기준
- `stc_14`: 15
- `stc_02`: 10
- `sta_insure`: 보험사
- `stc_01`: 15
- `stc_03`: 15
- `stc_04`: 15
- `stc_05`: 15
- `sta_rankGbn`: 장기순위
- `sta_rankGbn00`: 자동차순위
- `stc_07`: 15
- `stc_08`: 15

### Input Controls (5)
- **Combo** (2): cbo_type, cbo_insure
- **Radio** (3): rdo_unitGbn, rdo_long_rankGbn, rdo_car_rankGbn

### Combo/Radio Options
- **cbo_type** (Combo): 접수=접수 | 정산=정산
- **rdo_unitGbn** (Radio): 지사별=지사별 | 지점별=지점별
- **rdo_long_rankGbn** (Radio): 월납P=월납P | 월납환산P=월납환산P | 환산성적=환산성적 | 유실적=유실적
- **rdo_car_rankGbn** (Radio): 보험료=보험료 | 유실적=유실적

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 2 | 지사 | 지사명 |  |
| 2 | 지사 | 지사명 |  |
| 3 | 건수 | 건수 |  |
| 3 | 건수 | 건수 |  |
| 4 | 월납P | 월납P |  |
| 4 | 월납P | 월납P |  |
| 5 | 월납환산P | 월납환산P |  |
| 5 | 월납환산P | 월납환산P |  |
| 6 | 환산성적 | 환산성적 |  |
| 6 | 환산성적 | 환산성적 |  |
|  | 순위 | 순위 |  |
|  | 순위 | 순위 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 2 | 지사 | 지사명 |  |
| 2 | 지사 | 지사명 |  |
| 3 | 건수 | 건수 |  |
| 3 | 건수 | 건수 |  |
| 4 | 보험료 | 보험료 |  |
| 4 | 보험료 | 보험료 |  |
|  | 순위 | (expr) |  |
|  | 순위 | (expr) |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 2 | 지사 | 지사명 |  |
| 2 | 지사 | 지사명 |  |
| 3 | 지점 | 지점명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 건수 | 건수 |  |
| 4 | 건수 | 건수 |  |
| 5 | 월납P | 월납P |  |
| 5 | 월납P | 월납P |  |
| 6 | 월납환산P | 월납환산P |  |
| 6 | 월납환산P | 월납환산P |  |
| 7 | 환산성적 | 환산성적 |  |
| 7 | 환산성적 | 환산성적 |  |
|  | 순위 | 순위 |  |
|  | 순위 | 순위 |  |

**`exGrid03` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 2 | 지사 | 지사명 |  |
| 2 | 지사 | 지사명 |  |
| 3 | 지점 | 지점명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 건수 | 건수 |  |
| 4 | 건수 | 건수 |  |
| 5 | 보험료 | 보험료 |  |
| 5 | 보험료 | 보험료 |  |
|  | 순위 | 순위 |  |
|  | 순위 | 순위 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
