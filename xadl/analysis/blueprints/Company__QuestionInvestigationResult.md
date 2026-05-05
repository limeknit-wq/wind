# Company\QuestionInvestigationResult.xfdl

## API Calls (2)

**1. line 44** — callback: ``
- args: `MOD=M`
- inDatasets: ds_input_QIR=ds_input_QIR
- outDatasets: ds_title=ds_output_QIR

**2. line 112** — callback: `fn_afterSearch`
- args: `"MOD=L 대분류="+sTopNo`
- outDatasets: ds_answer=ds_output_QIR

## DTOs (Datasets)

### `ds_answer` (12 cols)

| Column | Type | Size |
|---|---|---|
| 대분류 | INT | 11 |
| 중분류 | INT | 11 |
| 소분류 | INT | 11 |
| 모드 | STRING | 50 |
| 제목 | STRING | 500 |
| 문항 | STRING | 500 |
| 보기 | STRING | 500 |
| 답변 | STRING | 500 |
| 점수 | INT | 11 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 소속조직명 | STRING | 1000 |

### `ds_answer_E` (12 cols)

| Column | Type | Size |
|---|---|---|
| 대분류 | INT | 11 |
| 중분류 | INT | 11 |
| 소분류 | INT | 11 |
| 모드 | STRING | 50 |
| 제목 | STRING | 500 |
| 문항 | STRING | 500 |
| 보기 | STRING | 500 |
| 답변 | STRING | 500 |
| 점수 | INT | 11 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 소속조직명 | STRING | 1000 |

### `ds_input_QIR` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 제목 | STRING | 500 |

### `ds_title` (4 cols)

| Column | Type | Size |
|---|---|---|
| 대분류 | INT | 11 |
| 제목 | STRING | 500 |
| 부제 | STRING | 500 |
| 사용여부 | INT | 1 |

## UI Components

### Labels (11)
- `stc_09`: 20
- `stc_35`: 10
- `stc_05`: 15
- `stc_02`: 15
- `stc_06`: 10
- `sta_title`: 제목
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `st_STitle`: 결과 리스트
- `stc_01`: 15

### Input Controls (1)
- **Edit** (1): edt_title

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 문항 | 문항 |  |
| 2 | 보기 | 보기 |  |
| 3 | 답변 | 답변 |  |
| 4 | 점수 | 점수 |  |
| 5 | 회신 사원 정보 | 사원코드 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 소속조직 | 소속조직명 |  |
|  | 제목 | 제목 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 부제 | 부제 |  |
| 2 | 사용
 여부 | (expr) |  |
|  | 제목 | 제목 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보기 | 보기 |  |
| 2 | 점수 | 점수 |  |
| 3 | 사원 | 답변 |  |
| 3 | 답변 | 답변 |  |
| 4 | 사원코드 | 사원코드 |  |
| 5 | 사원명 | 사원명 |  |
| 6 | 소속조직 | 소속조직명 |  |
|  | 문항 | 문항 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
