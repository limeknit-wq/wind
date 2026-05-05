# Pay\PayRuleReg_FF.xfdl

## API Calls (5)

**1. line 118** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_in_tree
- outDatasets: ds_tree=ds_output

**2. line 137** — callback: ``
- args: `"보험사구분="+insGbn`
- outDatasets: ds_prdKind=ds_output

**3. line 201** — callback: `fn_afterSave`
- inDatasets: ds_input="+fv_dsObj.name+":U

**4. line 259** — callback: `fn_afterDelete`
- inDatasets: ds_input="+fv_dsObj.name+":U

**5. line 398** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: fv_dsObj.name+"=ds_output"

## DTOs (Datasets)

### `ds_IS500` (3 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |
| STR_RELATION1 | STRING | 256 |

### `ds_IS501` (3 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |
| STR_RELATION1 | STRING | 256 |

### `ds_IS70` (1 cols)

| Column | Type | Size |
|---|---|---|
| 상세명칭 | STRING | 256 |

### `ds_IS70_1` (1 cols)

| Column | Type | Size |
|---|---|---|
| 상세명칭 | STRING | 256 |

### `ds_IS70_2` (1 cols)

| Column | Type | Size |
|---|---|---|
| 상세명칭 | STRING | 256 |

### `ds_MngRule` (34 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 256 |
| 사업단 | STRING | 256 |
| 본부 | STRING | 256 |
| 지점 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 수수료명 | STRING | 256 |
| 상품구분 | STRING | 256 |
| 지급구분 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 직급코드 | STRING | 256 |
| 구분 | STRING | 256 |
| 본인계약포함여부 | STRING | 256 |
| 인원시작 | STRING | 256 |
| 인원종료 | STRING | 256 |
| 입사시작 | STRING | 256 |
| 입사종료 | STRING | 256 |
| 시작구간 | STRING | 256 |
| 종료구간 | STRING | 256 |
| 수수료율 | STRING | 256 |
| 추가수수료율 | STRING | 256 |
| 종료구분 | STRING | 256 |
| 비고 | STRING | 256 |
| 등록자 | STRING | 256 |
| 시스템일자 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 직급명 | STRING | 256 |
| 등록자명 | STRING | 256 |
| 센터 | STRING | 256 |
| 센터명 | STRING | 256 |

### `ds_in_tree` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 256 |
| sGbn | STRING | 256 |

### `ds_input` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 256 |
| 사업단코드 | STRING | 10 |
| 본부코드 | STRING | 10 |
| 지점코드 | STRING | 10 |
| 센터코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 유지구분 | STRING | 256 |
| 수수료직급 | STRING | 256 |

### `ds_insureCode` (4 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |
| STR_RELATION2 | STRING | 256 |
| 구분 | STRING | 256 |

### `ds_jjRateRule` (25 cols)

| Column | Type | Size |
|---|---|---|
| 사업단 | STRING | 256 |
| 본부 | STRING | 256 |
| 지점 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 상품구분 | STRING | 256 |
| 납입시작 | STRING | 256 |
| 납입종료 | STRING | 256 |
| 납입주기 | STRING | 256 |
| 상품코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 지급기준 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| SEQ | STRING | 256 |
| 조정율 | STRING | 256 |
| 조정율2 | STRING | 256 |
| 조정율3 | STRING | 256 |
| 종료구분 | STRING | 256 |
| 등록자 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 등록자명 | STRING | 256 |

### `ds_maintainRule` (97 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 256 |
| 구분 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 사업단 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터 | STRING | 256 |
| 센터명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 상품구분 | STRING | 256 |
| 납입시작 | STRING | 256 |
| 납입종료 | STRING | 256 |
| 납입주기 | STRING | 256 |
| 상품명 | STRING | 256 |
| 지급기준 | STRING | 256 |
| 총지급회차 | STRING | 256 |
| 총지급율 | STRING | 256 |
| 선지급월 | STRING | 256 |
| 연체 | STRING | 256 |
| 수금이관 | STRING | 256 |
| 보험보증 | STRING | 256 |
| 초회수수료율 | STRING | 256 |
| 초회지급기준 | STRING | 256 |
| 수수료직급 | STRING | 256 |
| 지급율01 | STRING | 256 |
| 지급율02 | STRING | 256 |
| 지급율03 | STRING | 256 |
| 지급율04 | STRING | 256 |
| 지급율05 | STRING | 256 |
| 지급율06 | STRING | 256 |
| 지급율07 | STRING | 256 |
| 지급율08 | STRING | 256 |
| 지급율09 | STRING | 256 |
| 지급율10 | STRING | 256 |
| 지급율11 | STRING | 256 |
| 지급율12 | STRING | 256 |
| 지급율13 | STRING | 256 |
| 지급율14 | STRING | 256 |
| 지급율15 | STRING | 256 |
| 지급율16 | STRING | 256 |
| 지급율17 | STRING | 256 |
| 지급율18 | STRING | 256 |
| 지급율19 | STRING | 256 |
| 지급율20 | STRING | 256 |
| 지급율21 | STRING | 256 |
| 지급율22 | STRING | 256 |
| 지급율23 | STRING | 256 |
| 지급율24 | STRING | 256 |
| 지급율25 | STRING | 256 |
| 지급율26 | STRING | 256 |
| 지급율27 | STRING | 256 |
| 지급율28 | STRING | 256 |
| 지급율29 | STRING | 256 |
| 지급율30 | STRING | 256 |
| 지급율31 | STRING | 256 |
| 지급율32 | STRING | 256 |
| 지급율33 | STRING | 256 |
| 지급율34 | STRING | 256 |
| 지급율35 | STRING | 256 |
| 지급율36 | STRING | 256 |
| 지급율37 | STRING | 256 |
| 지급율38 | STRING | 256 |
| 지급율39 | STRING | 256 |
| 지급율40 | STRING | 256 |
| 지급율41 | STRING | 256 |
| 지급율42 | STRING | 256 |
| 지급율43 | STRING | 256 |
| 지급율44 | STRING | 256 |
| 지급율45 | STRING | 256 |
| 지급율46 | STRING | 256 |
| 지급율47 | STRING | 256 |
| 지급율48 | STRING | 256 |
| 지급율49 | STRING | 256 |
| 지급율50 | STRING | 256 |
| 지급율51 | STRING | 256 |
| 지급율52 | STRING | 256 |
| 지급율53 | STRING | 256 |
| 지급율54 | STRING | 256 |
| 지급율55 | STRING | 256 |
| 지급율56 | STRING | 256 |
| 지급율57 | STRING | 256 |
| 지급율58 | STRING | 256 |
| 지급율59 | STRING | 256 |
| 지급율60 | STRING | 256 |
| 종료구분 | STRING | 256 |
| 규정타입적용 | STRING | 256 |
| 규정타입 | STRING | 256 |
| 등록자 | STRING | 256 |
| 시스템일자 | STRING | 256 |

### `ds_returnRule` (48 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 상품구분 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 지급구분 | STRING | 256 |
| SEQ | STRING | 256 |
| 환수율1 | STRING | 256 |
| 환수율2 | STRING | 256 |
| 환수율3 | STRING | 256 |
| 환수율4 | STRING | 256 |
| 환수율5 | STRING | 256 |
| 환수율6 | STRING | 256 |
| 환수율7 | STRING | 256 |
| 환수율8 | STRING | 256 |
| 환수율9 | STRING | 256 |
| 환수율10 | STRING | 256 |
| 환수율11 | STRING | 256 |
| 환수율12 | STRING | 256 |
| 환수율13 | STRING | 256 |
| 환수율14 | STRING | 256 |
| 환수율15 | STRING | 256 |
| 환수율16 | STRING | 256 |
| 환수율17 | STRING | 256 |
| 환수율18 | STRING | 256 |
| 환수율19 | STRING | 256 |
| 환수율20 | STRING | 256 |
| 환수율21 | STRING | 256 |
| 환수율22 | STRING | 256 |
| 환수율23 | STRING | 256 |
| 환수율24 | STRING | 256 |
| 환수율25 | STRING | 256 |
| 승환율 | STRING | 256 |
| 비고 | STRING | 256 |
| 종료구분 | STRING | 256 |
| 등록자 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 등록자명 | STRING | 256 |
| 사업단 | STRING | 256 |
| 본부 | STRING | 256 |
| 지점 | STRING | 256 |
| 센터 | STRING | 256 |
| 규정타입적용 | STRING | 256 |
| 규정타입 | STRING | 256 |

### `ds_tree` (7 cols)

| Column | Type | Size |
|---|---|---|
| lvl | INT | 11 |
| 점포코드 | STRING | 50 |
| 점포명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| NM_CODE | STRING | 40 |
| 퇴직색상 | STRING | 30 |

### `innerdataset` (34 cols)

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
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (137)
- `stc_cdProgram05`: 적용기간
- `Static01`: ~
- `stc_cdProgram01`: 보험사
- `stc_cdProgram00`: 납입기간
- `Static07`: ~
- `stc_cdProgram02`: 상품보종
- `stc_cdProgram28`: 조정환산율
- `Static25`: ％
- `stc_cdProgram26`: 납입주기
- `stc_cdProgram31`: 조정기준
- `stc_cdProgram03`: 영업조직
- `sta_gbnDt`: 보험사 LIST
- `st_STitle01`: 보험사
- `stc_cdProgram05`: 적용기간
- `Static01`: ~
- `stc_cdProgram31`: 지급기준
- `stc_cdProgram17`: 보험사
- `stc_cdProgram28`: 규정타입적용
- `stc_cdProgram21`: 사원
- `stc_cdProgram01`: 영업조직
- `stc_cdProgram26`: 납입주기
- `stc_cdProgram14`: 상품보종
- `stc_cdProgram02`: 1회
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
- `stc_cdProgram34`: 1차년
- `stc_cdProgram36`: 2차년
- `stc_cdProgram37`: 3차년
- `stc_cdProgram38`: 4차년
- `stc_cdProgram39`: 5차년
- `st_STitle00`: 지급율 일괄적용
- _... and 97 more_

### Input Controls (173)
- **Edit** (33): Edit00, edt_bigo01, edt_bigo00, edt_bigo02, Edit00, Edit01, Edit00, Edit01, Edit02, Edit03, Edit04, Edit05, edt_bigo01, edt_bigo00, edt_bigo02, edt_bigo03, Edit00, Edit01, edt_bigo00, edt_bigo01, edt_bigo02, edt_bigo03, edt_bigo04, Edit00, Edit01, edt_bigo00, edt_bigo01, edt_bigo02, edt_bigo03, edt_
- **Combo** (16): cbo_prdKind, cbo_paymentCycle, cbo_maintainPaidGbn, Combo00, cbo_maintainPaidGbn, cbo_paymentCycle, cbo_maintainPaidGbn00, cbo_returnGbn, Combo00, cbo_payName, cbo_paidGbn, cbo_goodsGbn, Combo00, cbo_goodsGbn, cbo_returnGbn, Combo00
- **Radio** (5): Radio00, Radio00, Radio00, Radio00, Radio00
- **CheckBox** (4): chk_rTypeKeep, CheckBox00, chk_rTypeReturn, chk_closeYn
- **MaskEdit** (107): edt_start, edt_end, msk_fcFirstRate, msk_01, msk_02, msk_03, msk_04, msk_05, msk_06, msk_07, msk_08, msk_09, msk_10, msk_11, msk_21, msk_22, msk_23, msk_14, msk_15, msk_16, msk_17, msk_18, msk_19, msk_12, msk_13, msk_20, msk_24, msk_25, msk_26, msk_27, msk_28, msk_29, msk_30, msk_31, msk_32, msk_33,
- **Calendar** (8): cal_start, cal_end, cal_start, cal_end, cal_start, cal_end, cal_start, cal_end

### Combo/Radio Options
- **cbo_paymentCycle** (Combo):  | 월납=월납 | 일시납=일시납 | 전체 | 월납=월납 | 일시납=일시납
- **cbo_maintainPaidGbn** (Combo): 원수환산=원수환산 | 초년도환산=초년도환산 | 원수환산=원수환산 | 조정환산=조정환산 | 보험료=보험료 | 수입수수료=수입수수료 | 초년도환산=초년도환산
- **Combo00** (Combo): L=생보 | N=손보 | L=생보 | N=손보 | L=생보 | N=손보 | L=생보 | N=손보
- **cbo_payName** (Combo): 오버라이드=오버라이드
- **cbo_paidGbn** (Combo): 원수환산=원수환산 | 조정환산=조정환산 | 보험료=보험료 | 수입수수료=수입수수료 | 초년도환산=초년도환산
- **cbo_returnGbn** (Combo): -- 선택 -- | 원수환산=원수환산 | 보험료=보험료 | 정산환산=정산환산 | 조정환산=조정환산 | 기지급액=기지급액 | 정산월초=정산월초
- **Radio00** (Radio): 전체 | L=생보 | N=손보 | 전체 | L=생보 | N=손보 | Y=현재규정 | N=전체 | 전체 | L=생보 | N=손보 | 전체 | L=생보 | N=손보

### UI ↔ Dataset Bindings (173)
- `Tab00.tpg_MngRule.div_input.msk_fcFirstRate.value` ↔ `ds_MngRule.수수료율`
- `Tab00.tpg_maintainRule.div_input.cal_start.value` ↔ `ds_maintainRule.시작일자`
- `Tab00.tpg_maintainRule.div_input.cal_end.value` ↔ `ds_maintainRule.종료일자`
- `Tab00.tpg_maintainRule.div_input.Edit00.value` ↔ `ds_maintainRule.보험사명`
- `Tab00.tpg_maintainRule.div_input.cbo_paymentCycle.value` ↔ `ds_maintainRule.납입주기`
- `Tab00.tpg_maintainRule.div_input.cbo_maintainPaidGbn.value` ↔ `ds_maintainRule.지급기준`
- `Tab00.tpg_returnRule.div_input.cal_start.value` ↔ `ds_returnRule.시작일자`
- `Tab00.tpg_returnRule.div_input.cal_end.value` ↔ `ds_returnRule.종료일자`
- `Tab00.tpg_returnRule.div_input.cbo_goodsGbn.value` ↔ `ds_returnRule.상품구분`
- `Tab00.tpg_returnRule.div_input.msk_02.value` ↔ `ds_returnRule.환수율2`
- `Tab00.tpg_returnRule.div_input.msk_03.value` ↔ `ds_returnRule.환수율3`
- `Tab00.tpg_returnRule.div_input.msk_04.value` ↔ `ds_returnRule.환수율4`
- `Tab00.tpg_returnRule.div_input.msk_05.value` ↔ `ds_returnRule.환수율5`
- `Tab00.tpg_returnRule.div_input.msk_06.value` ↔ `ds_returnRule.환수율6`
- `Tab00.tpg_returnRule.div_input.msk_07.value` ↔ `ds_returnRule.환수율7`
- `Tab00.tpg_returnRule.div_input.msk_08.value` ↔ `ds_returnRule.환수율8`
- `Tab00.tpg_returnRule.div_input.msk_09.value` ↔ `ds_returnRule.환수율9`
- `Tab00.tpg_returnRule.div_input.msk_10.value` ↔ `ds_returnRule.환수율10`
- `Tab00.tpg_returnRule.div_input.msk_11.value` ↔ `ds_returnRule.환수율11`
- `Tab00.tpg_returnRule.div_input.msk_14.value` ↔ `ds_returnRule.환수율14`
- `Tab00.tpg_returnRule.div_input.msk_15.value` ↔ `ds_returnRule.환수율15`
- `Tab00.tpg_returnRule.div_input.msk_16.value` ↔ `ds_returnRule.환수율16`
- `Tab00.tpg_returnRule.div_input.msk_17.value` ↔ `ds_returnRule.환수율17`
- `Tab00.tpg_returnRule.div_input.msk_12.value` ↔ `ds_returnRule.환수율12`
- `Tab00.tpg_returnRule.div_input.msk_13.value` ↔ `ds_returnRule.환수율13`
- `Tab00.tpg_returnRule.div_input.msk_21.value` ↔ `ds_returnRule.환수율21`
- `Tab00.tpg_returnRule.div_input.msk_22.value` ↔ `ds_returnRule.환수율22`
- `Tab00.tpg_returnRule.div_input.msk_23.value` ↔ `ds_returnRule.환수율23`
- `Tab00.tpg_returnRule.div_input.msk_18.value` ↔ `ds_returnRule.환수율18`
- `Tab00.tpg_returnRule.div_input.msk_19.value` ↔ `ds_returnRule.환수율19`
- _... and 143 more_

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 종료일 | NM_CODE |  |
| 1 | 보험사명 | NM_CODE |  |
| 1 | 보험사명 | NM_CODE |  |
| 1 | 종료일자 | NM_CODE |  |
| 1 | 종료일자 | NM_CODE |  |
| 1 | 보험사명 | NM_CODE |  |
| 1 | 종료일자 | NM_CODE |  |
| 1 | 보험사명 | NM_CODE |  |
| 2 | 보험사 | 보험사구분 |  |
| 2 | 보험사 | 보험사구분 |  |
| 2 | 보험사 | 보험사구분 |  |
| 2 | 보험사구분 | 보험사구분 |  |
| 3 | 조정기준 | 보험사명 |  |
| 3 | 상품보종 | 보험사명 |  |
| 3 | 상품보종 | 보험사명 |  |
| 3 | 보험사 | 보험사명 |  |
| 4 | 상품보종 | 상품구분 |  |
| 4 | 납입주기 | 상품구분 |  |
| 4 | 수수료명 | 상품구분 |  |
| 4 | 상품보종 | 상품구분 |  |
| 5 | 납입주기 | 규정타입적용 |  |
| 5 | 지급기준 | 규정타입적용 |  |
| 5 | 지급구분 | 규정타입적용 |  |
| 5 | 규정타입
 적용 | 규정타입적용 |  |
| 6 | 조정환산율 | 규정타입 |  |
| 6 | 1회차
 지급율 | 규정타입 |  |
| 6 | 본인계약
 포함여부 | 규정타입 |  |
| 6 | 규정타입 | 규정타입 |  |
| 7 | 조직 | 사업단명 |  |
| 7 | 사업부명 | 사업단명 |  |
| 7 | 규정타입
 적용 | 사업단명 |  |
| 7 | 시작구간 | 사업단명 |  |
| 7 | 조직 | 사업단명 |  |
| 7 | 사업부명 | 사업단명 |  |
| 8 | 본부명 | 본부명 |  |
| 8 | 규정타입 | 본부명 |  |
| 8 | 종료구간 | 본부명 |  |
| 8 | 본부명 | 본부명 |  |
| 9 | 지점명 | 지점명 |  |
| 9 | 조직 | 지점명 |  |
| 9 | 사업부명 | 지점명 |  |
| 9 | 수수료율 | 지점명 |  |
| 9 | 지점명 | 지점명 |  |
| 10 | 등록자 | 센터명 |  |
| 10 | 본부명 | 센터명 |  |
| 10 | 추가
 수수료율 | 센터명 |  |
| 10 | 센터명 | 센터명 |  |
| 11 | 지점명 | 종료구분 |  |
| 11 | 조직 | 종료구분 |  |
| 11 | 사업부명 | 종료구분 |  |
| 11 | 종료구분 | 종료구분 |  |
| 12 | 센터명 | 등록자명 |  |
| 12 | 본부명 | 등록자명 |  |
| 12 | 등록자 | 등록자명 |  |
| 13 | 등록자 | 지점명 |  |
| 13 | 지점명 | 지점명 |  |
| 14 | 센터명 | 센터명 |  |
| 15 | 등록자 | 비고 |  |
| 15 |  | 비고 |  |
|  | 시작일 | CD_CODE |  |
|  | 보험사코드 | CD_CODE |  |
|  | 보험사코드 | CD_CODE |  |
|  | 시작일자 | CD_CODE |  |
|  | 시작일자 | CD_CODE |  |
|  | 보험사코드 | CD_CODE |  |
|  | 시작일자 | CD_CODE |  |
|  | 보험사코드 | CD_CODE |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 종료일자 | 종료일자 | ####-## |
| 2 | 보험사 | 보험사명 |  |
| 3 | 상품보종 | 상품구분 |  |
| 4 | 납입
 주기 | 납입주기 |  |
| 5 | 지급기준 | 지급기준 |  |
| 6 | 1회차
 지급율 | 지급율01 |  |
| 7 | 사원명 | 사원명 |  |
| 8 | 규정타입
 적용 | 규정타입적용 |  |
| 9 | 규정타입 | 규정타입 |  |
| 10 | 조직 | 사업단명 |  |
| 10 | 사업단명 | 사업단명 |  |
| 11 | 본부명 | 본부명 |  |
| 12 | 지점명 | 지점명 |  |
| 13 | 센터명 | 센터명 |  |
| 14 | 등록자 | 등록자명 |  |
| 15 | 지급율01 | 지급율01 |  |
| 16 | 지급율02 | 지급율02 |  |
| 17 | 지급율03 | 지급율03 |  |
| 18 | 지급율04 | 지급율04 |  |
| 19 | 지급율05 | 지급율05 |  |
| 20 | 지급율06 | 지급율06 |  |
| 21 | 지급율07 | 지급율07 |  |
| 22 | 지급율08 | 지급율08 |  |
| 23 | 지급율09 | 지급율09 |  |
| 24 | 지급율10 | 지급율10 |  |
| 25 | 지급율11 | 지급율11 |  |
| 26 | 지급율12 | 지급율12 |  |
| 27 | 지급율13 | 지급율13 |  |
| 28 | 지급율14 | 지급율14 |  |
| 29 | 지급율15 | 지급율15 |  |
| 30 | 지급율16 | 지급율16 |  |
| 31 | 지급율17 | 지급율17 |  |
| 32 | 지급율18 | 지급율18 |  |
| 33 | 지급율19 | 지급율19 |  |
| 34 | 지급율20 | 지급율20 |  |
| 35 | 지급율21 | 지급율21 |  |
| 36 | 지급율22 | 지급율22 |  |
| 37 | 지급율23 | 지급율23 |  |
| 38 | 지급율24 | 지급율24 |  |
| 39 | 지급율25 | 지급율25 |  |
| 40 | 지급율26 | 지급율26 |  |
| 41 | 지급율27 | 지급율27 |  |
| 42 | 지급율28 | 지급율28 |  |
| 43 | 지급율29 | 지급율29 |  |
| 44 | 지급율30 | 지급율30 |  |
| 45 | 지급율31 | 지급율31 |  |
| 46 | 지급율32 | 지급율32 |  |
| 47 | 지급율33 | 지급율33 |  |
| 48 | 지급율34 | 지급율34 |  |
| 49 | 지급율35 | 지급율35 |  |
| 50 | 지급율36 | 지급율36 |  |
| 51 | 지급율37 | 지급율37 |  |
| 52 | 지급율38 | 지급율38 |  |
| 53 | 지급율39 | 지급율39 |  |
| 54 | 지급율40 | 지급율40 |  |
| 55 | 지급율41 | 지급율41 |  |
| 56 | 지급율42 | 지급율42 |  |
| 57 | 지급율43 | 지급율43 |  |
| 58 | 지급율44 | 지급율44 |  |
| 59 | 지급율45 | 지급율45 |  |
| 60 | 지급율46 | 지급율46 |  |
| 61 | 지급율47 | 지급율47 |  |
| 62 | 지급율48 | 지급율48 |  |
| 63 | 지급율49 | 지급율49 |  |
| 64 | 지급율50 | 지급율50 |  |
| 65 | 지급율51 | 지급율51 |  |
| 66 | 지급율52 | 지급율52 |  |
| 67 | 지급율53 | 지급율53 |  |
| 68 | 지급율54 | 지급율54 |  |
| 69 | 지급율55 | 지급율55 |  |
| 70 | 지급율56 | 지급율56 |  |
| 71 | 지급율57 | 지급율57 |  |
| 72 | 지급율58 | 지급율58 |  |
| 73 | 지급율59 | 지급율59 |  |
| 74 | 지급율60 | 지급율60 |  |
|  | 시작일자 | 시작일자 | ####-## |

### Buttons (11)
- `btn_goodsPop`: **일괄적용** → `Tab00_tpg_maintainRule_div_input_btn_goodsPop_onclick`
- `btn_exDown2`: **엑셀 다운로드[지급율]** → `Tab00_tpg_maintainRule_div_input_btn_exDown2_onclick`
- `btn_goodsPop`: **규정복사** → `Tab00_tpg_maintainRule_btn_goodsPop_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_del`: **행삭제** → `btn_02_onclick`
- `btn_add`: **행추가** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
