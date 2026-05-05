# Insaorg\ScreenDivisionEvaluation.xfdl

## API Calls (2)

**1. line 94** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 147** — callback: `fn_afterGradeUpdate`
- inDatasets: ds_input=ds_input:U

## DTOs (Datasets)

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| EVAL_MONTH | STRING | 255 |
| NO_REGIST | STRING | 256 |

### `ds_list` (19 cols)

| Column | Type | Size |
|---|---|---|
| EVAL_YYYY | STRING | 4 |
| EVAL_MONTH | STRING | 6 |
| CD_REGION | STRING | 10 |
| NM_REGION | STRING | 4000 |
| CD_DIVISION | STRING | 10 |
| NM_DIVISION | STRING | 50 |
| CD_BRANCH | STRING | 10 |
| NM_BRANCH | STRING | 50 |
| B_MON1 | BIGDECIMAL | 20 |
| U_MON1 | BIGDECIMAL | 20 |
| M_MON1 | BIGDECIMAL | 20 |
| S_MON1 | BIGDECIMAL | 20 |
| EVAL_UGRADE | STRING | 10 |
| EVAL_MGRADE | STRING | 10 |
| EVAL_SGRADE | STRING | 10 |
| FINAL_GRADE | STRING | 10 |
| DT_BIRTH | STRING | 8 |
| SALES_MON | INT | 11 |
| EVAL_MON | INT | 11 |

## UI Components

### Labels (9)
- `stc_40`: 15
- `st_STitle`: 점포등급사정(심사지사)
- `stc_00`: 3
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority00`: 평가년월
- `stc_01`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | NM_REGION |  |
| 2 | 지사 | NM_DIVISION |  |
| 3 | 지점 | NM_BRANCH |  |
| 4 | 개설월 | DT_BIRTH | yyyy-MM |
| 5 | 개설
 차월 | SALES_MON |  |
| 6 | 평가
 차월 | EVAL_MON |  |
| 7 | 조직
 (재적) | B_MON1 |  |
| 8 | 평가항목(업적년월, 정산기준) | U_MON1 |  |
| 8 | 유실적 | U_MON1 |  |
| 9 | 월납P | M_MON1 |  |
| 10 | 총수수료 | S_MON1 |  |
| 11 | 평가결과 | EVAL_UGRADE |  |
| 11 | 유실적 | EVAL_UGRADE |  |
| 12 | 월납P | EVAL_MGRADE |  |
| 13 | 총수수료 | EVAL_SGRADE |  |
| 14 | 확정
 등급 | FINAL_GRADE |  |
|  | 업적년월 | EVAL_MONTH |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: ** 평가생성** → `fn_GradeUpdate`

### Popups (1)
- `pdp_commonBtn`: url=``
