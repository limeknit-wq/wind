# Statics\InsuranceRank.xfdl

## API Calls (5)

**1. line 107** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 213** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input2
- outDatasets: ds_life00=ds_output2

**3. line 234** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input3
- outDatasets: ds_life01=ds_output2

**4. line 274** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input2
- outDatasets: ds_sonbo00=ds_output2

**5. line 295** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input3
- outDatasets: ds_sonbo01=ds_output2

## DTOs (Datasets)

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 순위구분 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 등록구분 | STRING | 256 |

### `ds_input2` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 순위구분 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 등록구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 인별조직별 | STRING | 256 |

### `ds_input3` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 순위구분 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 등록구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 인별조직별 | STRING | 256 |

### `ds_life` (7 cols)

| Column | Type | Size |
|---|---|---|
| 순위 | BIGDECIMAL | 20 |
| 보험사명 | STRING | 40 |
| 보험사구분 | STRING | 1 |
| 보험사코드 | STRING | 10 |
| 건수 | INT | 11 |
| 월초보험료 | BIGDECIMAL | 20 |
| 점유율 | BIGDECIMAL | 40 |

### `ds_life00` (7 cols)

| Column | Type | Size |
|---|---|---|
| 순위 | BIGDECIMAL | 20 |
| 점포명 | STRING | 40 |
| 조직레벨 | STRING | 10 |
| 건수 | INT | 11 |
| 월납화보험료 | BIGDECIMAL | 20 |
| 월초보험료 | BIGDECIMAL | 20 |
| 점유율 | BIGDECIMAL | 40 |

### `ds_life01` (7 cols)

| Column | Type | Size |
|---|---|---|
| 순위 | BIGDECIMAL | 20 |
| 사원명 | STRING | 40 |
| 소속조직명 | STRING | 10 |
| 건수 | INT | 11 |
| 월납화보험료 | BIGDECIMAL | 20 |
| 월초보험료 | BIGDECIMAL | 20 |
| 점유율 | BIGDECIMAL | 40 |

### `ds_list` (15 cols)

| Column | Type | Size |
|---|---|---|
| 순위 | BIGDECIMAL | 20 |
| 보험사명 | STRING | 40 |
| 보험사구분 | STRING | 1 |
| 보험사코드 | STRING | 10 |
| 당월_건수 | INT | 11 |
| 당월_월납화보험료 | BIGDECIMAL | 256 |
| 당월_월초보험료 | BIGDECIMAL | 20 |
| 당월_점유율 | BIGDECIMAL | 40 |
| 전월_건수 | INT | 11 |
| 전월_월납화보험료 | BIGDECIMAL | 256 |
| 전월_월초보험료 | BIGDECIMAL | 20 |
| 전월_점유율 | BIGDECIMAL | 40 |
| 증감_건수 | INT | 11 |
| 증감_월납화보험료 | BIGDECIMAL | 256 |
| 증감_월초보험료 | BIGDECIMAL | 20 |

### `ds_sonbo` (7 cols)

| Column | Type | Size |
|---|---|---|
| 순위 | BIGDECIMAL | 20 |
| 보험사명 | STRING | 40 |
| 보험사구분 | STRING | 1 |
| 보험사코드 | STRING | 10 |
| 건수 | INT | 11 |
| 월초보험료 | BIGDECIMAL | 20 |
| 점유율 | BIGDECIMAL | 40 |

### `ds_sonbo00` (7 cols)

| Column | Type | Size |
|---|---|---|
| 순위 | BIGDECIMAL | 20 |
| 점포명 | STRING | 80 |
| 조직레벨 | STRING | 10 |
| 건수 | INT | 11 |
| 월납화보험료 | BIGDECIMAL | 20 |
| 월초보험료 | BIGDECIMAL | 20 |
| 점유율 | BIGDECIMAL | 40 |

### `ds_sonbo01` (7 cols)

| Column | Type | Size |
|---|---|---|
| 순위 | BIGDECIMAL | 20 |
| 사원명 | STRING | 40 |
| 사원코드 | STRING | 10 |
| 건수 | INT | 11 |
| 월납화보험료 | BIGDECIMAL | 20 |
| 월초보험료 | BIGDECIMAL | 20 |
| 점유율 | BIGDECIMAL | 40 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (26)
- `stc_40`: 15
- `stc_15`: 10
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_23`: 5
- `stc_01`: 20
- `sta_dept`: 조직
- `stc_00`: 15
- `stc_08`: 15
- `sta_dept02`: 조회년월
- `stc_11`: 15
- `stc_10`: 15
- `sta_dept00`: 순위조건
- `st_STitle01`: 생보순위
- `stc_06`: 15
- `stc_00`: 10
- `sta_gridListCnt2`: [총 <b v='true'>0</b> 건]
- `st_STitle00`: 손보순위
- `stc_01`: 15
- `st_STitle02`: 조직별순위
- `st_STitle03`: 인별순위
- `st_STitle04`: 인별순위
- `st_STitle05`: 조직별순위
- `sta_cdJobres01`: ※ 통계관리 메뉴 "월납화보험료" 일시납 합산제외 적용

### Input Controls (1)
- **Radio** (1): Radio00

### Combo/Radio Options
- **Radio00** (Radio): A=건수 | B=월초보험료

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 보험사명 |  |
| 2 | 당월 | 당월_건수 |  |
| 2 | 건수 | 당월_건수 |  |
| 3 | 월납화보험료 | 당월_월납화보험료 |  |
| 4 | 월초보험료 | 당월_월초보험료 |  |
| 5 | 점유율 |  |  |
| 6 | 전월 | 전월_건수 |  |
| 6 | 건수 | 전월_건수 |  |
| 7 | 월납화보험료 | 전월_월납화보험료 |  |
| 8 | 월초보험료 | 전월_월초보험료 |  |
| 9 | 증감 | 증감_건수 |  |
| 9 | 건수 | 증감_건수 |  |
| 10 | 월납화보험료 | 증감_월납화보험료 |  |
| 11 | 월초보험료 | 증감_월초보험료 |  |
|  | 순위 | 순위 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 보험사명 |  |
| 2 | 당월 | 당월_건수 |  |
| 2 | 건수 | 당월_건수 |  |
| 3 | 월납화보험료 | 당월_월납화보험료 |  |
| 4 | 월초보험료 | 당월_월초보험료 |  |
| 5 | 점유율 |  |  |
| 6 | 전월 | 전월_건수 |  |
| 6 | 건수 | 전월_건수 |  |
| 7 | 월납화보험료 | 전월_월납화보험료 |  |
| 8 | 월초보험료 | 전월_월초보험료 |  |
| 9 | 증감 | 증감_건수 |  |
| 9 | 건수 | 증감_건수 |  |
| 10 | 월납화보험료 | 증감_월납화보험료 |  |
| 11 | 월초보험료 | 증감_월초보험료 |  |
|  | 순위 | 순위 |  |

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 조직명 | 점포명 |  |
| 2 | 건수 | 건수 |  |
| 3 | 월납화보험료 | 월납화보험료 |  |
| 4 | 월초보험료 | 월초보험료 |  |
| 5 | 점유율 | 점유율 |  |
|  | 순위 | 순위 |  |

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 건수 | 건수 |  |
| 3 | 월납화보험료 | 월납화보험료 |  |
| 4 | 월초보험료 | 월초보험료 |  |
| 5 | 점유율 | 점유율 |  |
|  | 순위 | 순위 |  |

**`Grid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 조직명 | 점포명 |  |
| 2 | 건수 | 건수 |  |
| 3 | 월납화보험료 | 월납화보험료 |  |
| 4 | 월초보험료 | 월초보험료 |  |
| 5 | 점유율 | 점유율 |  |
|  | 순위 | 순위 |  |

**`Grid03` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 건수 | 건수 |  |
| 3 | 월납화보험료 | 월납화보험료 |  |
| 4 | 월초보험료 | 월초보험료 |  |
| 5 | 점유율 | 점유율 |  |
|  | 순위 | 순위 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_lifeExcel`: **엑셀** → `fn_excel`
- `btn_nonlifeExcel`: **엑셀** → `fn_excel`

### Popups (1)
- `pdp_commonBtn`: url=``
