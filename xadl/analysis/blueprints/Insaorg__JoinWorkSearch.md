# Insaorg\JoinWorkSearch.xfdl

## API Calls (4)

**1. line 93** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 142** — callback: `fn_afterDetailSearchExcel`
- args: `"점포코드="+deptCode+" 조회년월="+searchDate+" 멘토사번="+mentorCode`
- outDatasets: ds_detail_Excel=ds_output

**3. line 239** — callback: ``

**4. line 384** — callback: `fn_afterDetailSearch`
- inDatasets: ds_input=ds_detail_input
- outDatasets: ds_detail=ds_output

## DTOs (Datasets)

### `ds_detail` (28 cols)

| Column | Type | Size |
|---|---|---|
| 지점 | STRING | 10 |
| 지점명 | STRING | 50 |
| 멘토사번 | STRING | 10 |
| 멘토명 | STRING | 40 |
| 멘티사원코드 | STRING | 10 |
| 멘티사원명 | STRING | 40 |
| 위촉차월수 | INT | 256 |
| 신청월 | STRING | 6 |
| 신청년월_JW1_0 | INT | 256 |
| 신청년월_JW2_0 | INT | 256 |
| 신청년월_RP_0 | INT | 256 |
| 신청년월_SP_0 | INT | 256 |
| 신청년월_0_SUM | INT | 256 |
| 신청년월_JW1_1 | INT | 256 |
| 신청년월_JW2_1 | INT | 256 |
| 신청년월_RP_1 | INT | 256 |
| 신청년월_SP_1 | INT | 256 |
| 신청년월_1_SUM | INT | 256 |
| 신청년월_JW1_2 | INT | 256 |
| 신청년월_JW2_2 | INT | 256 |
| 신청년월_RP_2 | INT | 256 |
| 신청년월_SP_2 | INT | 256 |
| 신청년월_2_SUM | INT | 256 |
| 신청년월_JW1_3 | INT | 256 |
| 신청년월_JW2_3 | INT | 256 |
| 신청년월_RP_3 | INT | 256 |
| 신청년월_SP_3 | INT | 256 |
| 신청년월_3_SUM | INT | 256 |

### `ds_detail_Excel` (24 cols)

| Column | Type | Size |
|---|---|---|
| 지점 | STRING | 10 |
| 지점명 | STRING | 50 |
| 멘토사번 | STRING | 10 |
| 멘토명 | STRING | 40 |
| 멘티사원코드 | STRING | 10 |
| 멘티사원명 | STRING | 40 |
| 위촉차월수 | INT | 256 |
| 신청월 | STRING | 6 |
| 신청년월_JW1_0 | INT | 256 |
| 신청년월_JW2_0 | INT | 256 |
| 신청년월_RP_0 | INT | 256 |
| 신청년월_SP_0 | INT | 256 |
| 신청년월_JW1_1 | INT | 256 |
| 신청년월_JW2_1 | INT | 256 |
| 신청년월_RP_1 | INT | 256 |
| 신청년월_SP_1 | INT | 256 |
| 신청년월_JW1_2 | INT | 256 |
| 신청년월_JW2_2 | INT | 256 |
| 신청년월_RP_2 | INT | 256 |
| 신청년월_SP_2 | INT | 256 |
| 신청년월_JW1_3 | INT | 256 |
| 신청년월_JW2_3 | INT | 256 |
| 신청년월_RP_3 | INT | 256 |
| 신청년월_SP_3 | INT | 256 |

### `ds_detail_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 조회년월 | STRING | 6 |
| 멘토사번 | STRING | 10 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 조회년월첫일 | STRING | 8 |

### `ds_list` (4 cols)

| Column | Type | Size |
|---|---|---|
| 지점명 | STRING | 50 |
| 멘토명 | STRING | 50 |
| 멘티수 | INT | 256 |
| jw횟수 | INT | 256 |

## UI Components

### Labels (15)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_23`: 5
- `stc_01`: 20
- `sta_dept`: 조직
- `stc_00`: 15
- `stc_08`: 15
- `sta_FP`: 조회년월
- `stc_02`: 15
- `stc_40`: 15
- `stc_15`: 10
- `stc_00`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_gridDetailListCnt`: [총 <b v='true'>0</b> 건]

### Grid Columns

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | Mentor | 멘토명 |  |
| 2 | Mentee | 멘티사원명 |  |
| 3 | 차월 | 위촉차월수 |  |
| 4 |  | 신청년월_JW1_0 |  |
| 4 | J/W1 | 신청년월_JW1_0 |  |
| 5 | J/W2 | 신청년월_JW2_0 |  |
| 6 | R/P | 신청년월_RP_0 |  |
| 7 | S/P | 신청년월_SP_0 |  |
| 8 | 합계 | 신청년월_0_SUM |  |
| 9 |  | 신청년월_JW1_1 |  |
| 9 | J/W1 | 신청년월_JW1_1 |  |
| 10 | J/W2 | 신청년월_JW2_1 |  |
| 11 | R/P | 신청년월_RP_1 |  |
| 12 | S/P | 신청년월_SP_1 |  |
| 13 | 합계 | 신청년월_1_SUM |  |
| 14 |  | 신청년월_JW1_2 |  |
| 14 | J/W1 | 신청년월_JW1_2 |  |
| 15 | J/W2 | 신청년월_JW2_2 |  |
| 16 | R/P | 신청년월_RP_2 |  |
| 17 | S/P | 신청년월_SP_2 |  |
| 18 | 합계 | 신청년월_2_SUM |  |
| 19 |  | 신청년월_JW1_3 |  |
| 19 | J/W1 | 신청년월_JW1_3 |  |
| 20 | J/W2 | 신청년월_JW2_3 |  |
| 21 | R/P | 신청년월_RP_3 |  |
| 22 | S/P | 신청년월_SP_3 |  |
| 23 | 합계 | 신청년월_3_SUM |  |
|  | 지점 | 지점명 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | Mentor | 멘토명 |  |
| 2 | Mentee
 (명) | 멘티수 |  |
| 3 | J/W
 (횟수) | jw횟수 |  |
|  | 지점 | 지점명 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | Mentor | 멘토명 |  |
| 2 | Mentee | 멘티사원명 |  |
| 3 | 차월 | 위촉차월수 |  |
| 4 |  | 신청년월_JW1_0 |  |
| 4 | J/W1 | 신청년월_JW1_0 |  |
| 5 | J/W2 | 신청년월_JW2_0 |  |
| 6 | R/P | 신청년월_RP_0 |  |
| 7 | S/P | 신청년월_SP_0 |  |
| 8 | 합계 | 신청년월_0_SUM |  |
| 9 |  | 신청년월_JW1_1 |  |
| 9 | J/W1 | 신청년월_JW1_1 |  |
| 10 | J/W2 | 신청년월_JW2_1 |  |
| 11 | R/P | 신청년월_RP_1 |  |
| 12 | S/P | 신청년월_SP_1 |  |
| 13 | 합계 | 신청년월_1_SUM |  |
| 14 |  | 신청년월_JW1_2 |  |
| 14 | J/W1 | 신청년월_JW1_2 |  |
| 15 | J/W2 | 신청년월_JW2_2 |  |
| 16 | R/P | 신청년월_RP_2 |  |
| 17 | S/P | 신청년월_SP_2 |  |
| 18 | 합계 | 신청년월_2_SUM |  |
| 19 |  | 신청년월_JW1_3 |  |
| 19 | J/W1 | 신청년월_JW1_3 |  |
| 20 | J/W2 | 신청년월_JW2_3 |  |
| 21 | R/P | 신청년월_RP_3 |  |
| 22 | S/P | 신청년월_SP_3 |  |
| 23 | 합계 | 신청년월_3_SUM |  |
|  | 지점 | 지점명 |  |

### Buttons (7)
- `Button01`: **엑셀(전체)** → `fn_excelALL`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
