# Pay\PayRulePgmStandard.xfdl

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

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 조회구분 | STRING | 10 |
| 본부코드 | STRING | 10 |
| 지사코드 | STRING | 10 |
| 지점코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |

### `ds_list` (96 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | INT | 11 |
| 본부코드 | STRING | 10 |
| 본부명 | STRING | 80 |
| 지사코드 | STRING | 10 |
| 지사명 | STRING | 80 |
| 지점코드 | STRING | 10 |
| 지점명 | STRING | 80 |
| 보험사코드 | STRING | 20 |
| 보험사명 | STRING | 40 |
| 보험사구분 | STRING | 6 |
| 상품구분 | STRING | 20 |
| 납입시작 | INT | 11 |
| 납입종료 | INT | 11 |
| 납입주기 | STRING | 20 |
| 상품코드 | STRING | 20 |
| 상품명 | STRING | 100 |
| 지급기준 | STRING | 20 |
| 수수료직급 | STRING | 10 |
| 시작일자 | STRING | 8 |
| 종료일자 | STRING | 8 |
| 총지급회차 | INT | 11 |
| 총지급율 | BIGDECIMAL | 20 |
| 선지급월 | INT | 11 |
| 총선지급율 | BIGDECIMAL | 20 |
| 연체 | BIGDECIMAL | 20 |
| 수금이관 | BIGDECIMAL | 20 |
| 보험보증 | STRING | 1 |
| 사업단조정율 | BIGDECIMAL | 20 |
| 관리자조정율 | BIGDECIMAL | 20 |
| 초회수수료율 | BIGDECIMAL | 20 |
| 초회지급기준 | STRING | 20 |
| 지급율01 | BIGDECIMAL | 20 |
| 지급율02 | BIGDECIMAL | 20 |
| 지급율03 | BIGDECIMAL | 20 |
| 지급율04 | BIGDECIMAL | 20 |
| 지급율05 | BIGDECIMAL | 20 |
| 지급율06 | BIGDECIMAL | 20 |
| 지급율07 | BIGDECIMAL | 20 |
| 지급율08 | BIGDECIMAL | 20 |
| 지급율09 | BIGDECIMAL | 20 |
| 지급율10 | BIGDECIMAL | 20 |
| 지급율11 | BIGDECIMAL | 20 |
| 지급율12 | BIGDECIMAL | 20 |
| 지급율13 | BIGDECIMAL | 20 |
| 지급율14 | BIGDECIMAL | 20 |
| 지급율15 | BIGDECIMAL | 20 |
| 지급율16 | BIGDECIMAL | 20 |
| 지급율17 | BIGDECIMAL | 20 |
| 지급율18 | BIGDECIMAL | 20 |
| 지급율19 | BIGDECIMAL | 20 |
| 지급율20 | BIGDECIMAL | 20 |
| 지급율21 | BIGDECIMAL | 20 |
| 지급율22 | BIGDECIMAL | 20 |
| 지급율23 | BIGDECIMAL | 20 |
| 지급율24 | BIGDECIMAL | 20 |
| 지급율25 | BIGDECIMAL | 20 |
| 지급율26 | BIGDECIMAL | 20 |
| 지급율27 | BIGDECIMAL | 20 |
| 지급율28 | BIGDECIMAL | 20 |
| 지급율29 | BIGDECIMAL | 20 |
| 지급율30 | BIGDECIMAL | 20 |
| 지급율31 | BIGDECIMAL | 20 |
| 지급율32 | BIGDECIMAL | 20 |
| 지급율33 | BIGDECIMAL | 20 |
| 지급율34 | BIGDECIMAL | 20 |
| 지급율35 | BIGDECIMAL | 20 |
| 지급율36 | BIGDECIMAL | 20 |
| 지급율37 | BIGDECIMAL | 20 |
| 지급율38 | BIGDECIMAL | 20 |
| 지급율39 | BIGDECIMAL | 20 |
| 지급율40 | BIGDECIMAL | 20 |
| 지급율41 | BIGDECIMAL | 20 |
| 지급율42 | BIGDECIMAL | 20 |
| 지급율43 | BIGDECIMAL | 20 |
| 지급율44 | BIGDECIMAL | 20 |
| 지급율45 | BIGDECIMAL | 20 |
| 지급율46 | BIGDECIMAL | 20 |
| 지급율47 | BIGDECIMAL | 20 |
| 지급율48 | BIGDECIMAL | 20 |
| 지급율49 | BIGDECIMAL | 20 |
| 지급율50 | BIGDECIMAL | 20 |
| 지급율51 | BIGDECIMAL | 20 |
| 지급율52 | BIGDECIMAL | 20 |
| 지급율53 | BIGDECIMAL | 20 |
| 지급율54 | BIGDECIMAL | 20 |
| 지급율55 | BIGDECIMAL | 20 |
| 지급율56 | BIGDECIMAL | 20 |
| 지급율57 | BIGDECIMAL | 20 |
| 지급율58 | BIGDECIMAL | 20 |
| 지급율59 | BIGDECIMAL | 20 |
| 지급율60 | BIGDECIMAL | 20 |
| 구분 | STRING | 50 |
| 종료구분 | STRING | 1 |
| 비고 | STRING | 200 |
| 등록자 | STRING | 15 |
| 시스템일자 | DATETIME | 23 |

### `innerdataset` (8 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (158)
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
- `stc_cdProgram02`: 1회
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
- `st_STitle00`: 계약관리수수료
- `Static02`: %
- `Static03`: %
- `Static04`: %
- `Static05`: %
- `Static06`: %
- `Static07`: %
- `Static08`: %
- `Static09`: %
- `Static10`: %
- _... and 118 more_

### Input Controls (78)
- **Edit** (1): edt_bigo
- **Combo** (5): cbo_insCd, cbo_goodsGbn, cbo_paymentCycle, cbo_fcFirstPaidGbn, cbo_maintainPaidGbn
- **Radio** (2): Radio00, rdo_schGbn
- **MaskEdit** (68): msk_01, msk_02, msk_03, msk_04, msk_05, msk_06, msk_07, msk_08, msk_09, msk_10, msk_11, msk_21, msk_22, msk_23, msk_fcFirstRate, msk_prepaid, msk_prepaidRate, msk_mngFirstRate, msk_sudRate, msk_14, msk_15, msk_16, msk_17, msk_18, msk_19, msk_12, msk_13, msk_20, msk_24, msk_25, msk_26, msk_27, msk_28
- **Calendar** (2): cal_start, cal_end

### Combo/Radio Options
- **cbo_fcFirstPaidGbn** (Combo): 원수환산=원수환산 | 보험료=보험료 | 수입수수료=수입수수료 | 조정환산=조정환산
- **cbo_maintainPaidGbn** (Combo): 원수환산=원수환산 | 보험료=보험료 | 수입수수료=수입수수료 | 조정환산=조정환산
- **Radio00** (Radio): 전체 | L=생보 | N=손보
- **rdo_schGbn** (Radio): 전체=전체 | 현재규정=현재규정

### UI ↔ Dataset Bindings (72)
- `div_input.cal_start.value` ↔ `ds_list.시작일자`
- `div_input.cal_end.value` ↔ `ds_list.종료일자`
- `div_input.cbo_goodsGbn.value` ↔ `ds_list.상품구분`
- `div_input.cbo_paymentCycle.value` ↔ `ds_list.납입주기`
- `div_input.msk_fcFirstRate.value` ↔ `ds_list.초회수수료율`
- `div_input.cbo_fcFirstPaidGbn.value` ↔ `ds_list.초회지급기준`
- `div_input.msk_prepaid.value` ↔ `ds_list.선지급월`
- `div_input.msk_prepaidRate.value` ↔ `ds_list.총선지급율`
- `div_input.msk_mngFirstRate.value` ↔ `ds_list.관리자조정율`
- `div_input.cbo_maintainPaidGbn.value` ↔ `ds_list.지급기준`
- `div_input.msk_sudRate.value` ↔ `ds_list.사업단조정율`
- `div_input.edt_bigo.value` ↔ `ds_list.비고`
- `div_input.msk_01.value` ↔ `ds_list.지급율01`
- `div_input.msk_02.value` ↔ `ds_list.지급율02`
- `div_input.msk_03.value` ↔ `ds_list.지급율03`
- `div_input.msk_04.value` ↔ `ds_list.지급율04`
- `div_input.msk_05.value` ↔ `ds_list.지급율05`
- `div_input.msk_06.value` ↔ `ds_list.지급율06`
- `div_input.msk_07.value` ↔ `ds_list.지급율07`
- `div_input.msk_08.value` ↔ `ds_list.지급율08`
- `div_input.msk_09.value` ↔ `ds_list.지급율09`
- `div_input.msk_10.value` ↔ `ds_list.지급율10`
- `div_input.msk_11.value` ↔ `ds_list.지급율11`
- `div_input.msk_14.value` ↔ `ds_list.지급율14`
- `div_input.msk_15.value` ↔ `ds_list.지급율15`
- `div_input.msk_16.value` ↔ `ds_list.지급율16`
- `div_input.msk_17.value` ↔ `ds_list.지급율17`
- `div_input.msk_18.value` ↔ `ds_list.지급율18`
- `div_input.msk_19.value` ↔ `ds_list.지급율19`
- `div_input.msk_12.value` ↔ `ds_list.지급율12`
- _... and 42 more_

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사 | 보험사명 |  |
| 2 | 상품구분 | 상품구분 |  |
| 3 | 납입주기 | 납입주기 |  |
| 4 | 모집수수료율 | 초회수수료율 |  |
| 5 | 모집지급기준 | 초회지급기준 |  |
| 6 | 계약관리지급기준 | 지급기준 |  |
| 7 | 선지급월 | 선지급월 |  |
| 8 | 선지급율 | 총선지급율 |  |
| 9 | 비고 | 비고 |  |
| 10 | 등록자 | 등록자 |  |
|  | 시작년월 | 시작일자 | ####-## |

### Buttons (12)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_fcFirstSet`: **설정** → `div_input_btn_fcFirstSet_onclick`
- `btn_mngFirstSet`: **설정** → `div_input_btn_mngFirstSet_onclick`
- `btn_batchReg`: **일괄입력** → `div_input_btn_batchReg_onclick`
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
