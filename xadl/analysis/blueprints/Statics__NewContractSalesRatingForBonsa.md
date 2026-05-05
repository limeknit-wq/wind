# Statics\NewContractSalesRatingForBonsa.xfdl

## API Calls (1)

**1. line 99** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_list"

## DTOs (Datasets)

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 단위구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 조회시작일자 | STRING | 256 |
| 조회종료일자 | STRING | 256 |
| 순위구분 | STRING | 256 |
| 접수상태 | STRING | 256 |

### `ds_tab00` (16 cols)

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

### `ds_tab01` (14 cols)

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

### Labels (20)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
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
- `sta_rankGbn`: 순위구분

### Input Controls (5)
- **Combo** (2): cbo_type, cbo_insure
- **Radio** (3): rdo_unitGbn, rdo_long_rankGbn, rdo_car_rankGbn

### Combo/Radio Options
- **cbo_type** (Combo): 접수=접수 | 정산=정산
- **rdo_unitGbn** (Radio): 지사별=지사별 | 지점별=지점별 | FP별=FP별
- **rdo_long_rankGbn** (Radio): 월납P=월납P | 월납환산P=월납환산P | 환산성적=환산성적 | 유실적=유실적
- **rdo_car_rankGbn** (Radio): 보험료=보험료 | 유실적=유실적

### UI ↔ Dataset Bindings (3)
- `div_search.cbo_insure.value` ↔ `ds_input.보험사코드`
- `div_search.cbo_type.value` ↔ `ds_input.접수상태`
- `div_search.rdo_unitGbn.value` ↔ `ds_input.단위구분`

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
| 4 | 월납P | 보험료 |  |
| 4 | 보험료 | 보험료 |  |
| 5 | 월납환산P | 월납환산P |  |
| 6 | 환산성적 | 환산성적 |  |
|  | 순위 |  |  |
|  | 순위 |  |  |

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
| 5 | 월납P | 보험료 |  |
| 5 | 보험료 | 보험료 |  |
| 6 | 월납환산P | 월납환산P |  |
| 7 | 환산성적 | 환산성적 |  |
|  | 순위 |  |  |
|  | 순위 |  |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 설계사 | 사원코드 |  |
| 1 | 사원코드 | 사원코드 |  |
| 1 | 설계사 | 사원코드 |  |
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 직책 | 직책 |  |
| 3 | 직책 | 직책 |  |
| 4 | 건수 | 건수 |  |
| 4 | 건수 | 건수 |  |
| 5 | 월납P | 보험료 |  |
| 5 | 보험료 | 보험료 |  |
| 6 | 월납환산P | 본부명 |  |
| 6 | 본부명 | 본부명 |  |
| 7 | 환산성적 | 지사명 |  |
| 7 | 지사명 | 지사명 |  |
| 8 | 본부명 | 지점명 |  |
| 8 | 지점명 | 지점명 |  |
| 9 | 지사명 | 생보등록일자 |  |
| 9 | 생보협회
 등록일 | 생보등록일자 |  |
| 10 | 지점명 | 손보등록일자 |  |
| 10 | 손보협회
 등록일 | 손보등록일자 |  |
| 11 | 생보협회
 등록일 | 생보등록일자 |  |
| 12 | 손보협회
 등록일 | 손보등록일자 |  |
|  | 순위 |  |  |
|  | 순위 |  |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
