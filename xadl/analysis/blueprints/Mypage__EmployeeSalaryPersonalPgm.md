# Mypage\EmployeeSalaryPersonalPgm.xfdl

## API Calls (1)

**1. line 74** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 지급시작년월 | STRING | 256 |
| 지급종료년월 | STRING | 256 |
| 사원코드 | STRING | 256 |

### `ds_list` (40 cols)

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 6 |
| 회차 | INT | 11 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 직책 | STRING | 100 |
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 직상점포코드 | STRING | 10 |
| 기본급 | BIGDECIMAL | 20 |
| 법정수당 | BIGDECIMAL | 20 |
| 중식대 | BIGDECIMAL | 20 |
| 교통비 | BIGDECIMAL | 20 |
| 교통비_과 | BIGDECIMAL | 20 |
| 연차휴가미사용수당 | BIGDECIMAL | 20 |
| 성과급 | BIGDECIMAL | 20 |
| 유류대 | BIGDECIMAL | 20 |
| 통신비 | BIGDECIMAL | 20 |
| 기타지급1 | BIGDECIMAL | 20 |
| 기타지급2 | BIGDECIMAL | 20 |
| 기타지급3 | BIGDECIMAL | 20 |
| 기본지급합계 | BIGDECIMAL | 20 |
| 국민연금 | BIGDECIMAL | 20 |
| 건강보험 | BIGDECIMAL | 20 |
| 고용보험 | BIGDECIMAL | 20 |
| 장기요양보험료 | BIGDECIMAL | 20 |
| 소득세 | BIGDECIMAL | 20 |
| 지방소득세 | BIGDECIMAL | 20 |
| 건강보험료정산 | BIGDECIMAL | 20 |
| 연말정산소득세 | BIGDECIMAL | 20 |
| 연말정산주민세 | BIGDECIMAL | 20 |
| 연금보험료정산 | BIGDECIMAL | 20 |
| 장기요양보험정산 | BIGDECIMAL | 20 |
| 공제합계 | BIGDECIMAL | 20 |
| 건강환급금이자 | BIGDECIMAL | 20 |
| 기타공제1 | BIGDECIMAL | 20 |
| 기타공제2 | BIGDECIMAL | 20 |
| 기타공제3 | BIGDECIMAL | 20 |
| 차인지급액 | BIGDECIMAL | 20 |
| 비고 | STRING | 100 |

## UI Components

### Labels (9)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority`: 지급년월
- `stc_40`: 10
- `st_STitle`: 내근 급여(본인) 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 기본지급합계 | 기본지급합계 |  |
| 2 | 공제합계 | 공제합계 |  |
| 3 | 차인지급액 | 차인지급액 |  |
| 4 | 상세보기 | 상세보기 |  |
|  | 지급년월 | 지급년월 | yyyy-MM |

### Buttons (9)
- `btn_thisM`: **당월** → `div_search_btn_thisM_onclick`
- `btn_prevM`: **전월** → `div_search_btn_prevM_onclick`
- `btn_prev2M`: **전전월** → `div_search_btn_prev2M_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
