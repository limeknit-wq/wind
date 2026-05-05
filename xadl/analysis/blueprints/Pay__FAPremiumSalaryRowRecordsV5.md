# Pay\FAPremiumSalaryRowRecordsV5.xfdl

## API Calls (1)

**1. line 115** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_output=ds_output

## DTOs (Datasets)

### `ds_input` (9 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 255 |
| 사원코드 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 회차s | INT | 256 |
| 회차e | INT | 256 |
| 조회구분 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_output` (24 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| NM_BRANCH | STRING | 50 |
| NO_EMP | STRING | 10 |
| NM_KORNAME | STRING | 30 |
| ACCITEMCODE | STRING | 10 |
| ACCITEMNAME | STRING | 40 |
| ISRCORPNM | STRING | 40 |
| CONTACTNO | STRING | 200 |
| PAIDTIMES | INT | 11 |
| NEXT_TIMES | INT | 11 |
| CONTRACT_ST | STRING | 40 |
| CONTACTORNM | STRING | 80 |
| MON_PREMIUM | STRING | 40 |
| PAY_CHARGE | STRING | 40 |
| OR_PREMIUM | STRING | 40 |
| REC_COUNT | INT | 11 |
| ADT_PREMIUM | STRING | 40 |
| K_RATE | STRING | 16 |
| A_RATE | STRING | 16 |
| K_PREMIUM | STRING | 40 |
| BIGO | STRING | 100 |
| NO_SORT1 | STRING | 20 |
| NO_SORT2 | INT | 11 |
| NO_SORT3 | INT | 11 |
| ROW_TYPE | STRING | 10 |

## UI Components

### Labels (20)
- `stc_40`: 15
- `st_STitle`: FP정산결과 건별리스트
- `sta_dept`: 업적년월
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_01`: 10
- `stc_03`: 15
- `sta_dept00`: 조직
- `stc_04`: 5
- `stc_05`: 20
- `stc_06`: 15
- `sta_FP00`: 사원번호
- `stc_07`: 15
- `stc_08`: 15
- `sta_Search02`: 점포명
- `stc_02`: 15
- `stc_10`: 15
- `sta_cdAuthority02`: 2nd
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (3)
- **Edit** (3): edt_btn18Nm, edt_btn18Nm02, edt_nmJumpo

### UI ↔ Dataset Bindings (1)
- `div_search.edt_btn18Nm.value` ↔ `ds_person_mst.도입자사원코드`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점 | NM_BRANCH |  |
| 2 | 사번 | NO_EMP |  |
| 3 | 성명 | NM_KORNAME |  |
| 4 | 수수료종류 | ACCITEMNAME |  |
| 5 | 보험사 | ISRCORPNM |  |
| 6 | 증권번호 | CONTACTNO |  |
| 7 | 도래
 회차 | NEXT_TIMES |  |
| 8 | 납입
 회차 | PAIDTIMES |  |
| 9 | 상태 | CONTRACT_ST |  |
| 10 | 계약자 | CONTACTORNM |  |
| 11 | 보험료 | MON_PREMIUM |  |
| 12 | 지급
 수수료 | PAY_CHARGE |  |
| 13 | 성과
 수수료 | OR_PREMIUM |  |
| 14 | 건수 | REC_COUNT |  |
| 15 | 환산
 (수정)P | ADT_PREMIUM |  |
| 16 | K율 | K_RATE | 0.00 |
| 17 | 가산율 | A_RATE | 0.00 |
| 18 | K성적 | K_PREMIUM |  |
| 19 | 비고 | BIGO |  |
|  | No |  |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
