# Pay\PayRedemptionRuleReg_STD.xfdl

## API Calls (2)

**1. line 99** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 144** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_gbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 10 |
| 사업단코드 | STRING | 10 |
| 본부코드 | STRING | 10 |
| 지점코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 유지구분 | STRING | 10 |
| 수수료직급 | STRING | 10 |

### `ds_list` (42 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | INT | 11 |
| 본부 | STRING | 10 |
| 본부명 | STRING | 80 |
| 지사 | STRING | 10 |
| 지사명 | STRING | 80 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 80 |
| 보험사코드 | STRING | 20 |
| 보험사명 | STRING | 40 |
| 보험사구분 | STRING | 4 |
| 상품구분 | STRING | 20 |
| 직급 | STRING | 10 |
| 직급명 | STRING | 40 |
| 시작일자 | STRING | 8 |
| 종료일자 | STRING | 8 |
| 지급구분 | STRING | 10 |
| 환수율2 | BIGDECIMAL | 20 |
| 환수율3 | BIGDECIMAL | 20 |
| 환수율4 | BIGDECIMAL | 20 |
| 환수율5 | BIGDECIMAL | 20 |
| 환수율6 | BIGDECIMAL | 20 |
| 환수율7 | BIGDECIMAL | 20 |
| 환수율8 | BIGDECIMAL | 20 |
| 환수율9 | BIGDECIMAL | 20 |
| 환수율10 | BIGDECIMAL | 20 |
| 환수율11 | BIGDECIMAL | 20 |
| 환수율12 | BIGDECIMAL | 20 |
| 환수율13 | BIGDECIMAL | 20 |
| 환수율14 | BIGDECIMAL | 20 |
| 환수율15 | BIGDECIMAL | 20 |
| 환수율16 | BIGDECIMAL | 20 |
| 환수율17 | BIGDECIMAL | 20 |
| 환수율18 | BIGDECIMAL | 20 |
| 환수율19 | BIGDECIMAL | 20 |
| 환수율20 | BIGDECIMAL | 20 |
| 환수율21 | BIGDECIMAL | 20 |
| 환수율22 | BIGDECIMAL | 20 |
| 환수율23 | BIGDECIMAL | 20 |
| 환수율24 | BIGDECIMAL | 20 |
| 비고 | STRING | 100 |
| 종료구분 | STRING | 1 |
| 등록자 | STRING | 15 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (63)
- `stc_09`: 20
- `stc_35`: 10
- `stc_04`: 10
- `sta_gbn`: 조직
- `stc_05`: 15
- `sta_gbnDt`: 보험사
- `stc_00`: 15
- `stc_13`: 15
- `stc_14`: 15
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `stc_cdProgram05`: 적용기간
- `Static01`: ~
- `stc_cdProgram00`: 2회
- `stc_cdProgram03`: 3회
- `stc_cdProgram04`: 4회
- `stc_cdProgram06`: 5회
- `stc_cdProgram07`: 6회
- `stc_cdProgram08`: 7회
- `stc_cdProgram09`: 8회
- `stc_cdProgram10`: 9회
- `stc_cdProgram11`: 10회
- `stc_cdProgram12`: 11회
- `stc_cdProgram13`: 12회
- `stc_cdProgram22`: 21회
- `stc_cdProgram23`: 22회
- `stc_cdProgram24`: 23회
- `stc_cdProgram25`: 24회
- `Static03`: %
- `Static04`: %
- `Static05`: %
- `Static06`: %
- `Static07`: %
- `Static08`: %
- `Static09`: %
- `Static10`: %
- `Static11`: %
- `Static12`: %
- `Static22`: %
- _... and 23 more_

### Input Controls (29)
- **Combo** (3): cbo_insCd, cbo_goodsGbn, cbo_maintainPaidGbn
- **Radio** (1): Radio00
- **MaskEdit** (23): msk_02, msk_03, msk_04, msk_05, msk_06, msk_07, msk_08, msk_09, msk_10, msk_11, msk_21, msk_22, msk_23, msk_14, msk_15, msk_16, msk_17, msk_18, msk_19, msk_12, msk_13, msk_20, msk_24
- **Calendar** (2): cal_start, cal_end

### Combo/Radio Options
- **cbo_maintainPaidGbn** (Combo): 원수환산=원수환산
- **Radio00** (Radio): 전체 | L=생보 | N=손보

### UI ↔ Dataset Bindings (27)
- `div_input.cal_start.value` ↔ `ds_list.시작일자`
- `div_input.cal_end.value` ↔ `ds_list.종료일자`
- `div_input.cbo_goodsGbn.value` ↔ `ds_list.상품구분`
- `div_input.cbo_maintainPaidGbn.value` ↔ `ds_list.지급구분`
- `div_input.msk_02.value` ↔ `ds_list.환수율2`
- `div_input.msk_03.value` ↔ `ds_list.환수율3`
- `div_input.msk_04.value` ↔ `ds_list.환수율4`
- `div_input.msk_05.value` ↔ `ds_list.환수율5`
- `div_input.msk_06.value` ↔ `ds_list.환수율6`
- `div_input.msk_07.value` ↔ `ds_list.환수율7`
- `div_input.msk_08.value` ↔ `ds_list.환수율8`
- `div_input.msk_09.value` ↔ `ds_list.환수율9`
- `div_input.msk_10.value` ↔ `ds_list.환수율10`
- `div_input.msk_11.value` ↔ `ds_list.환수율11`
- `div_input.msk_14.value` ↔ `ds_list.환수율14`
- `div_input.msk_15.value` ↔ `ds_list.환수율15`
- `div_input.msk_16.value` ↔ `ds_list.환수율16`
- `div_input.msk_17.value` ↔ `ds_list.환수율17`
- `div_input.msk_18.value` ↔ `ds_list.환수율18`
- `div_input.msk_19.value` ↔ `ds_list.환수율19`
- `div_input.msk_12.value` ↔ `ds_list.환수율12`
- `div_input.msk_13.value` ↔ `ds_list.환수율13`
- `div_input.msk_20.value` ↔ `ds_list.환수율20`
- `div_input.msk_21.value` ↔ `ds_list.환수율21`
- `div_input.msk_22.value` ↔ `ds_list.환수율22`
- `div_input.msk_23.value` ↔ `ds_list.환수율23`
- `div_input.msk_24.value` ↔ `ds_list.환수율24`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사 | 보험사명 |  |
| 2 | 상품구분 | 상품구분 |  |
| 3 | 시작일자 | 시작일자 | @@@@-@@ |
| 4 | 종료일자 | 종료일자 | @@@@-@@ |
| 5 | 지급구분 | 지급구분 |  |
| 6 | 환수율2 | 환수율2 |  |
| 7 | 환수율3 | 환수율3 |  |
| 8 | 환수율4 | 환수율4 |  |
| 9 | 환수율5 | 환수율5 |  |
| 10 | 환수율6 | 환수율6 |  |
| 11 | 환수율7 | 환수율7 |  |
| 12 | 환수율8 | 환수율8 |  |
| 13 | 환수율9 | 환수율9 |  |
| 14 | 환수율10 | 환수율10 |  |
| 15 | 환수율11 | 환수율11 |  |
| 16 | 환수율12 | 환수율12 |  |
| 17 | 환수율13 | 환수율13 |  |
| 18 | 환수율14 | 환수율14 |  |
| 19 | 환수율15 | 환수율15 |  |
| 20 | 환수율16 | 환수율16 |  |
| 21 | 환수율17 | 환수율17 |  |
| 22 | 환수율18 | 환수율18 |  |
| 23 | 환수율19 | 환수율19 |  |
| 24 | 환수율20 | 환수율20 |  |
| 25 | 환수율21 | 환수율21 |  |
| 26 | 환수율22 | 환수율22 |  |
| 27 | 환수율23 | 환수율23 |  |
| 28 | 환수율24 | 환수율24 |  |
| 29 | 상태 | (expr) |  |
| 30 | 등록자 | 등록자명 |  |
|  | 보험사구분 | 보험사구분 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_copy`: **행복사** → `btn_03_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (8)

- **[required]** `Base.isEmpty(sDeptCd[0].code)` → 조직을 선택하세요.
- **[required]** `Base.isEmpty(insCd)` → 보험사를 선택하세요.
- **[required]** `Base.isEmpty(sDeptCd[0].code)` → 조직을 선택하세요.
- **[required]** `Base.isEmpty(insCd)` → 보험사를 선택하세요.
- **[business]** `ds_list.rowcount == 0` → 복사할 행이 없습니다.
- **[range]** `startNo < 1 \|\| endNo > 60` → 회차적용은 1~60 회차까지입니다.
- **[required]** `Base.isEmpty(rateReg)` → 적용율을 입력하세요 !
- **[business]** `seq == 0` → 규정등록 후 초회설정이 가능합니다.
