# Pay\SusuYugiRateF.xfdl

## API Calls (1)

**1. line 84** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 8 |
| 사업단코드 | STRING | 10 |
| 본부코드 | STRING | 10 |
| 지점코드 | STRING | 10 |
| 센터코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 사원코드 | STRING | 15 |

### `ds_list` (32 cols)

| Column | Type | Size |
|---|---|---|
| 자신 | INT | 11 |
| 상위 | INT | 11 |
| 코드 | STRING | 20 |
| 명칭 | STRING | 50 |
| 사업단코드 | STRING | 20 |
| 사업단명 | STRING | 50 |
| 본부코드 | STRING | 20 |
| 본부명 | STRING | 50 |
| 지점코드 | STRING | 20 |
| 지점명 | STRING | 50 |
| 센터코드 | STRING | 20 |
| 센터명 | STRING | 50 |
| 사원명 | STRING | 50 |
| 사원코드 | STRING | 15 |
| 재직구분 | STRING | 50 |
| 레벨 | INT | 11 |
| 모집액 | BIGDECIMAL | 20 |
| 유지액 | BIGDECIMAL | 20 |
| 유지율 | STRING | 4 |
| 보험사코드 | STRING | 20 |
| 보험사명 | STRING | 20 |
| 증권번호 | STRING | 50 |
| 사용인코드 | STRING | 20 |
| 원장_지점코드 | STRING | 50 |
| 원장_지점명 | STRING | 100 |
| 수기_사업단 | STRING | 100 |
| 수기_본부 | STRING | 100 |
| 수기_지점 | STRING | 100 |
| 사업단_검증 | STRING | 20 |
| 지점_검증 | STRING | 20 |
| 계약일자 | STRING | 8 |
| 보험료 | BIGDECIMAL | 20 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (22)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 업적년월
- `sta_sw`: 보험사
- `stc_04`: 15
- `stc_05`: 15
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_02`: 15
- `stc_03`: 15
- `sta_sw00`: 사원
- `stc_06`: 15
- `Static00`: * 1.지점단위 보험사(회차) : 삼성(18), 교보(25), ABL(25), 푸본현대L(13)
- `Static10`: * 2.사용인단위 보험사(회차) : 동부(18), 동양(13), 라이나(25), 메트L(18), 미래에셋(25), 신한(25), 처브L(7),
- `Static09`:                                      한화(18), 흥국(13), 오렌지L(13), KB(13), KDB(18), NH(25)
- `stc_07`: 10
- `stc_01`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10

### Input Controls (4)
- **Edit** (2): edt_SawonCd, edt_SawonNm
- **Combo** (1): cbo_insCd
- **Radio** (1): Radio00

### Combo/Radio Options
- **Radio00** (Radio): 0=접기 | 1=열기

### UI ↔ Dataset Bindings (2)
- `div_search.edt_SawonCd.value` ↔ `ds_input.사원코드`
- `div_search.edt_SawonNm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 팀 | 센터명 |  |
| 4 | 사원 | 사원명 |  |
| 5 | 보험사 | 보험사명 |  |
| 6 | 모집고 | 모집액 |  |
| 7 | 유지고 | 유지액 |  |
| 8 | 유지율 | 유지율 |  |
| 9 | 원장_지점코드 | 원장_지점코드 |  |
| 10 | 원장_지점명 | 원장_지점명 |  |
| 11 | 증권번호 | 증권번호 |  |
| 12 | 계약일자 | 계약일자 |  |
| 13 | 보험료 | 보험료 |  |
| 14 | 사용인코드 | 사용인코드 |  |
| 15 | 수기_사업단 | 수기_사업단 |  |
| 16 | 사업단_검증 | 사업단_검증 |  |
|  | 사업단 | 사업단명 |  |

### Buttons (7)
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[required]** `Base.isEmpty(insCd)` → 보험사를 선택하세요.
