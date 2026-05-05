# Risk\SpecialFPContractMgtList.xfdl

## API Calls (1)

**1. line 65** — callback: `fn_afterSearch`
- inDatasets: ds_input_SFPL=ds_input
- outDatasets: ds_list=ds_output_SFPL

## DTOs (Datasets)

### `ds_input` (8 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| FP입보계약일 | STRING | 6 |
| 장기계약일 | STRING | 6 |
| 실적기준 | STRING | 10 |
| 수수료업적월 | STRING | 6 |
| 유지율 | STRING | 6 |
| 원천세업적월 | STRING | 6 |
| 민원접수 | STRING | 6 |

### `ds_list` (34 cols)

| Column | Type | Size |
|---|---|---|
| NO | STRING | 256 |
| 점포코드 | STRING | 10 |
| 본부 | STRING | 10 |
| 본부명 | STRING | 100 |
| 지사 | STRING | 10 |
| 지사명 | STRING | 100 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 100 |
| 팀 | STRING | 10 |
| 팀명 | STRING | 100 |
| 레벨 | INT | 11 |
| 순서 | INT | 11 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 입보금액 | BIGDECIMAL | 20 |
| 입보종류 | STRING | 10 |
| 직3평균_장기월납P | BIGDECIMAL | 20 |
| 당월_장기월납P | BIGDECIMAL | 20 |
| 전월_장기월납P | BIGDECIMAL | 20 |
| 전전월_장기월납P | BIGDECIMAL | 20 |
| 직3평균_수수료 | BIGDECIMAL | 20 |
| 2_7_유지율 | BIGDECIMAL | 20 |
| 2_13_유지율 | BIGDECIMAL | 20 |
| 2_18_유지율 | BIGDECIMAL | 20 |
| 2_24_유지율 | BIGDECIMAL | 20 |
| 입사일자 | STRING | 10 |
| 특별위촉여부 | STRING | 10 |
| 예금주 | STRING | 10 |
| 예금주동일여부 | STRING | 10 |
| 원천신고여부 | STRING | 10 |
| 위촉계약서여부 | STRING | 10 |
| 위촉_건수 | INT | 11 |
| 위촉_최종접수일자 | STRING | 10 |
| 민원건수 | INT | 11 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (31)
- `stc_09`: 20
- `stc_35`: 10
- `sta_date`: FP입보계약일
- `stc_03`: 15
- `stc_06`: 10
- `stc_04`: 5
- `stc_07`: 20
- `sta_dept`: 조직
- `stc_00`: 15
- `stc_01`: 5
- `stc_02`: 20
- `sta_date00`: 수수료(업적월)
- `stc_05`: 15
- `sta_date01`: 장기계약일
- `stc_10`: 15
- `stc_11`: 15
- `sta_date02`: 실적기준
- `stc_12`: 15
- `stc_13`: 15
- `sta_date03`: 유지율
- `stc_14`: 15
- `stc_08`: 15
- `stc_15`: 15
- `sta_date04`: 원천세(업적월)
- `stc_17`: 15
- `stc_18`: 15
- `sta_date05`: 민원(접수월)
- `stc_16`: 15
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3

### Input Controls (1)
- **Combo** (1): cbo_gbn

### Combo/Radio Options
- **cbo_gbn** (Combo): %=접수 | 정산=정산 | 접수=미정산

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 소속 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 2 | 지사 | 지사명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 팀 | 팀명 |  |
| 5 | 인적사항 | 사원코드 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 입사일자 | 입사일자 |  |
| 8 | 입보내역 | 입보종류 |  |
| 8 | 종류 | 입보종류 |  |
| 9 | 금액 | 입보금액 |  |
| 10 | 장기월납 | 직3평균_장기월납P |  |
| 10 | 직3평균 | 직3평균_장기월납P |  |
| 11 | 당월 | 당월_장기월납P |  |
| 12 | 전월 | 전월_장기월납P |  |
| 13 | 전전월 | 전전월_장기월납P |  |
| 14 | 수수료 | 직3평균_수수료 |  |
| 14 | 직3평균 | 직3평균_수수료 |  |
| 15 | 본인통장
 여부 | 예금주동일여부 |  |
| 16 | 원천신고
 여부 | 원천신고여부 |  |
| 17 | 유지율 | 2_7_유지율 | 0.00 |
| 17 | 2~7 | 2_7_유지율 | 0.00 |
| 18 | 2~13 | 2_13_유지율 | 0.00 |
| 19 | 2~18 | 2_18_유지율 | 0.00 |
| 20 | 2~24 | 2_24_유지율 | 0.00 |
| 21 | 위촉계약서 | 위촉계약서여부 |  |
| 21 | 여부 | 위촉계약서여부 |  |
| 22 | 건수 | 위촉_건수 |  |
| 23 | 최종
 접수일자 | 위촉_최종접수일자 |  |
| 24 | 민원발생
 건수 | 민원건수 |  |
| 25 | 채권압류
 여부 |  |  |
| 26 | 판정 |  |  |
|  | NO | NO |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
