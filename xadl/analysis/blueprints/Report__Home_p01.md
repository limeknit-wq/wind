# Report\Home_p01.xfdl

## API Calls (1)

**1. line 108** — callback: ``
- args: `"점포코드="+fv_CD_DEPT+" 조직권한="+fv_OrgAuthCode`

## DTOs (Datasets)

### `ds_Car` (10 cols)

| Column | Type | Size |
|---|---|---|
| 보험사명 | STRING | 100 |
| 증권번호 | STRING | 20 |
| 상품명 | STRING | 100 |
| 계약일자 | STRING | 8 |
| 보험개시일자 | STRING | 8 |
| 보험종기일자 | STRING | 8 |
| 차량번호 | STRING | 30 |
| 계약자 | STRING | 80 |
| 피보험자 | STRING | 80 |
| 보험료 | BIGDECIMAL | 20 |

### `ds_sugeum` (10 cols)

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 10 |
| 보험사명 | STRING | 40 |
| 증권번호 | STRING | 20 |
| 계약일자 | STRING | 8 |
| 상품명 | STRING | 100 |
| 계약자명 | STRING | 80 |
| 원보험료 | BIGDECIMAL | 20 |
| 최종납입월도 | STRING | 8 |
| 최종납입일 | STRING | 8 |
| 수금사원코드 | STRING | 10 |

## UI Components

### Labels (57)
- `Static00`: 신계약 실적
- `Static25`: 일반화재:
- `Static29`: 03
- `Static05`: 건, 
- `Static21`: 자동차:
- `Static26`: 04
- `Static27`: 건, 
- `Static23`: 건, 
- `Static48`: 손보:
- `Static50`: 건, 
- `Static52`: 02
- `Static53`: 생보:
- `Static55`: 01
- `Static24`: 수금 연체건
- `Static32`: 원
- `Static28`: 원
- `Static49`: 원
- `Static51`: 원
- `Static02`: 자동차 만기리스트 (향후 3개월)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `Static09`: (당월기준)
- `Static00`: 신계약 실적 (당월 기준, 건수)
- `Static11`: 총 건수:
- `Static25`: 일반화재:
- `Static29`: 03
- `Static24`: 점포업적추이
- `Static05`: 건, 
- `Static32`: 원
- `Static21`: 자동차:
- `Static26`: 04
- `Static27`: 건, 
- `Static28`: 원
- `Static34`: 수금 연체건 
- `Static07`: 자동차 만기리스트
- `Static13`: 건
- `Static35`: ·
- `Static36`: 생보:
- `Static08`: 건
- `Static37`: 손보:
- _... and 17 more_

### Input Controls (21)
- **MaskEdit** (21): MaskEdit03, MaskEdit13, MaskEdit14, MaskEdit16, MaskEdit12, MaskEdit15, MaskEdit04, MaskEdit17, MaskEdit03, MaskEdit00, MaskEdit01, MaskEdit10, MaskEdit13, MaskEdit14, MaskEdit16, MaskEdit12, MaskEdit15, MaskEdit04, MaskEdit17, MaskEdit11, MaskEdit02

### UI ↔ Dataset Bindings (22)
- `Edit00.value` ↔ `ds_contractList.생보_건수`
- `Div00.Div02.MaskEdit12.value` ↔ `ds_contractList.생보_건수`
- `Div00.Div02.MaskEdit16.value` ↔ `ds_contractList.손보_건수`
- `Div00.Div02.MaskEdit13.value` ↔ `ds_contractList.일반화재_건수`
- `Div00.Div02.MaskEdit14.value` ↔ `ds_contractList.자동차_건수`
- `Div00.Div02.MaskEdit03.value` ↔ `ds_contractList.자동차_금액`
- `Div00.Div02.MaskEdit04.value` ↔ `ds_contractList.일반화재_금액`
- `Div00.Div02.MaskEdit15.value` ↔ `ds_contractList.손보_금액`
- `Div00.Div02.MaskEdit17.value` ↔ `ds_contractList.생보_금액`
- `Div00.Div01.MaskEdit12.value` ↔ `ds_contractList.생보_건수`
- `Div00.Div01.MaskEdit13.value` ↔ `ds_contractList.일반화재_건수`
- `Div00.Div01.MaskEdit17.value` ↔ `ds_contractList.생보_금액`
- `Div00.Div01.MaskEdit04.value` ↔ `ds_contractList.일반화재_금액`
- `Div00.Div01.MaskEdit16.value` ↔ `ds_contractList.손보_건수`
- `Div00.Div01.MaskEdit14.value` ↔ `ds_contractList.자동차_건수`
- `Div00.Div01.MaskEdit15.value` ↔ `ds_contractList.손보_금액`
- `Div00.Div01.MaskEdit03.value` ↔ `ds_contractList.자동차_금액`
- `Div00.Div01.MaskEdit00.value` ↔ `ds_sugeum.생보_건수`
- `Div00.Div01.MaskEdit01.value` ↔ `ds_sugeum.손보_건수`
- `Div00.Div01.MaskEdit10.value` ↔ `ds_Car.자동차_건수`
- `Div00.Div01.Div00.MaskEdit11.value` ↔ `ds_empList.당월신규`
- `Div00.Div01.Div00.MaskEdit02.value` ↔ `ds_empList.총인원`

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사 | 보험사명 |  |
| 2 | 증권번호 | 증권번호 |  |
| 3 | 계약일자 | 계약일자 |  |
| 4 | 상품명 | 상품명 |  |
| 5 | 계약자 | 계약자명 |  |
| 6 | 보험료 | 원보험료 |  |
| 7 | 최종
 납입월도 | 최종납입월도 | yyyy-MM |
| 8 | 최종
 납입일 | 최종납입일 |  |
|  | 구분 | 구분 |  |

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 증권번호 | 증권번호 |  |
| 2 | 상품명 | 상품명 |  |
| 3 | 계약일자 | 계약일자 |  |
| 4 | 보험개시일자 | 보험개시일자 |  |
| 5 | 보험종기일자 | 보험종기일자 |  |
| 6 | 차량번호 | 차량번호 |  |
| 7 | 계약자 | 계약자 |  |
| 8 | 피보험자 | 피보험자 |  |
| 9 | 보험료 | 보험료 |  |
|  | 보험사명 | 보험사명 |  |

### Buttons (1)
- `btn_27`: **출력** → `fn_print`
