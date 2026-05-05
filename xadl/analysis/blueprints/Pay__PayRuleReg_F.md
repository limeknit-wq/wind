# Pay\PayRuleReg_F.xfdl

## API Calls (3)

**1. line 109** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: fv_dsObj.name+"=ds_output"

**2. line 153** — callback: `fn_afterSave`
- args: `"업무구분="+fv_workGbn`
- inDatasets: ds_input="+fv_dsObj.name+":U

**3. line 464** — callback: `fn_afterSearch`
- args: `"본부코드="+deptCd[0].code+" 생손보구분="+insGbn+" 구분="+fv_workGbn`
- outDatasets: ds_IS15_2=ds_out

## DTOs (Datasets)

### `ds_IS15_2` (1 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |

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

### `ds_MngRule` (22 cols)

| Column | Type | Size |
|---|---|---|
| 본부 | STRING | 256 |
| 지사 | STRING | 256 |
| 지점 | STRING | 256 |
| 수수료명 | STRING | 256 |
| 직급코드 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| SEQ | STRING | 256 |
| 생손보구분 | STRING | 256 |
| 시작구간 | STRING | 256 |
| 종료구간 | STRING | 256 |
| 지급구분 | STRING | 256 |
| 수수료율 | STRING | 256 |
| 비고 | STRING | 256 |
| 종료구분 | STRING | 256 |
| 등록자 | STRING | 256 |
| 시스템일자 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 직급명 | STRING | 256 |
| 등록자명 | STRING | 256 |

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

### `ds_jjRateRule` (25 cols)

| Column | Type | Size |
|---|---|---|
| 본부 | STRING | 256 |
| 지사 | STRING | 256 |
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
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 등록자명 | STRING | 256 |

### `ds_maintainRule` (67 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 256 |
| 구분 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 본부 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 256 |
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
| 종료구분 | STRING | 256 |
| 등록자 | STRING | 256 |
| 시스템일자 | STRING | 256 |

### `ds_returnRule` (35 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 상품구분 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 지급구분 | STRING | 256 |
| SEQ | STRING | 256 |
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
| 비고 | STRING | 256 |
| 종료구분 | STRING | 256 |
| 등록자 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 등록자명 | STRING | 256 |

### `ds_rsltRule` (17 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 256 |
| 본부 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 256 |
| 수수료명 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 시작구간 | STRING | 256 |
| 종료구간 | STRING | 256 |
| 지급구분 | STRING | 256 |
| 수수료율 | STRING | 256 |
| 비고 | STRING | 256 |
| 등록자 | STRING | 256 |
| 등록자명 | STRING | 256 |

### `innerdataset` (20 cols)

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

## UI Components

### Labels (183)
- `stc_cdProgram05`: 적용기간
- `Static01`: ~
- `stc_cdProgram01`: 상품보종
- `stc_cdProgram26`: 납입주기
- `stc_cdProgram31`: 조정기준
- `stc_cdProgram17`: 상품
- `stc_cdProgram28`: 조정환산1차
- `Static25`: ％
- `stc_cdProgram00`: 조정환산2차
- `Static00`: ％
- `stc_cdProgram02`: 조정환산3차
- `Static02`: ％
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
- `st_STitle00`: 회차별 지급율
- `Static02`: %
- `Static03`: %
- `Static04`: %
- `Static05`: %
- `Static06`: %
- `Static07`: %
- `Static08`: %
- `Static09`: %
- `Static10`: %
- _... and 143 more_

### Input Controls (105)
- **Edit** (4): Edit00, Edit00, edt_bigo, edt_payName
- **Combo** (15): cbo_goodsGbn, cbo_paymentCycle, cbo_maintainPaidGbn, cbo_goodsGbn, cbo_paymentCycle, cbo_maintainPaidGbn, cbo_payRank, cbo_paidGbn, cbo_rankCd, cbo_insGbn, cbo_payName, cbo_goodsGbn, cbo_returnGbn, cbo_payGbn, cbo_insCd
- **Radio** (2): Radio00, rdo_schGbn
- **MaskEdit** (74): msk_rate01, msk_rate02, msk_rate03, msk_01, msk_02, msk_03, msk_04, msk_05, msk_06, msk_07, msk_08, msk_09, msk_10, msk_11, msk_21, msk_22, msk_23, msk_14, msk_15, msk_16, msk_17, msk_18, msk_19, msk_12, msk_13, msk_20, msk_24, msk_25, msk_26, msk_27, msk_28, msk_29, msk_30, msk_31, msk_32, msk_33, 
- **Calendar** (10): cal_start, cal_end, cal_start, cal_end, cal_start, cal_end, cal_start, cal_end, cal_start, cal_end

### Combo/Radio Options
- **cbo_maintainPaidGbn** (Combo): 원수환산=원수환산 | 보험료=보험료 | 조정환산=조정환산 | 원수환산=원수환산 | 보험료=보험료 | 조정환산=조정환산
- **cbo_payRank** (Combo): 원수환산=원수환산 | 보험료=보험료 | 조정환산=조정환산
- **cbo_paidGbn** (Combo): 정산환산=정산환산 | 수입수수료=수입수수료
- **cbo_insGbn** (Combo): 전체=전체 | 생보=생보 | 손보=손보
- **cbo_payName** (Combo): SM수수료=SM수수료 | BM수수료=BM수수료 | 1차리크루팅=1차리크루팅 | 2차리크루팅=2차리크루팅 | 3차리크루팅=3차리크루팅
- **cbo_returnGbn** (Combo): -- 선택 -- | 원수환산=원수환산 | 보험료=보험료 | 정산환산=정산환산 | 조정환산=조정환산 | 기지급액=기지급액 | 정산월초=정산월초
- **cbo_payGbn** (Combo): -선택- | 설계사지급액=설계사지급액 | 정산환산=정산환산 | 조정환산=조정환산 | 정산월초=정산월초
- **Radio00** (Radio): 전체 | L=생보 | N=손보
- **rdo_schGbn** (Radio): 전체=전체 | 현재규정=현재규정

### UI ↔ Dataset Bindings (102)
- `Tab00.tpg_maintainRule.div_input.msk_firstRate.value` ↔ `ds_maintainRule.초회수수료율`
- `Tab00.tpg_maintainRule.div_input.msk_totalRate.value` ↔ `ds_maintainRule.총지급율`
- `Tab00.tpg_maintainRule.div_input.cal_start.value` ↔ `ds_maintainRule.시작일자`
- `Tab00.tpg_maintainRule.div_input.cal_end.value` ↔ `ds_maintainRule.종료일자`
- `Tab00.tpg_maintainRule.div_input.cbo_goodsGbn.value` ↔ `ds_maintainRule.상품구분`
- `Tab00.tpg_maintainRule.div_input.Edit00.value` ↔ `ds_maintainRule.상품명`
- `Tab00.tpg_maintainRule.div_input.cbo_paymentCycle.value` ↔ `ds_maintainRule.납입주기`
- `Tab00.tpg_maintainRule.div_input.cbo_maintainPaidGbn.value` ↔ `ds_maintainRule.지급기준`
- `Tab00.tpg_maintainRule.div_input.msk_01.value` ↔ `ds_maintainRule.지급율01`
- `Tab00.tpg_maintainRule.div_input.msk_02.value` ↔ `ds_maintainRule.지급율02`
- `Tab00.tpg_maintainRule.div_input.msk_03.value` ↔ `ds_maintainRule.지급율03`
- `Tab00.tpg_maintainRule.div_input.msk_04.value` ↔ `ds_maintainRule.지급율04`
- `Tab00.tpg_maintainRule.div_input.msk_05.value` ↔ `ds_maintainRule.지급율05`
- `Tab00.tpg_maintainRule.div_input.msk_06.value` ↔ `ds_maintainRule.지급율06`
- `Tab00.tpg_maintainRule.div_input.msk_07.value` ↔ `ds_maintainRule.지급율07`
- `Tab00.tpg_maintainRule.div_input.msk_08.value` ↔ `ds_maintainRule.지급율08`
- `Tab00.tpg_maintainRule.div_input.msk_09.value` ↔ `ds_maintainRule.지급율09`
- `Tab00.tpg_maintainRule.div_input.msk_10.value` ↔ `ds_maintainRule.지급율10`
- `Tab00.tpg_maintainRule.div_input.msk_11.value` ↔ `ds_maintainRule.지급율11`
- `Tab00.tpg_maintainRule.div_input.msk_12.value` ↔ `ds_maintainRule.지급율12`
- `Tab00.tpg_maintainRule.div_input.msk_21.value` ↔ `ds_maintainRule.지급율21`
- `Tab00.tpg_maintainRule.div_input.msk_22.value` ↔ `ds_maintainRule.지급율22`
- `Tab00.tpg_maintainRule.div_input.msk_23.value` ↔ `ds_maintainRule.지급율23`
- `Tab00.tpg_maintainRule.div_input.msk_14.value` ↔ `ds_maintainRule.지급율14`
- `Tab00.tpg_maintainRule.div_input.msk_15.value` ↔ `ds_maintainRule.지급율15`
- `Tab00.tpg_maintainRule.div_input.msk_16.value` ↔ `ds_maintainRule.지급율16`
- `Tab00.tpg_maintainRule.div_input.msk_17.value` ↔ `ds_maintainRule.지급율17`
- `Tab00.tpg_maintainRule.div_input.msk_18.value` ↔ `ds_maintainRule.지급율18`
- `Tab00.tpg_maintainRule.div_input.msk_19.value` ↔ `ds_maintainRule.지급율19`
- `Tab00.tpg_maintainRule.div_input.msk_13.value` ↔ `ds_maintainRule.지급율13`
- _... and 72 more_

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 상품구분 | 종료일자 |  |
| 1 | 영업조직 | 종료일자 |  |
| 1 | 시작일자 | 종료일자 |  |
| 1 | 영업조직 | 종료일자 |  |
| 1 | 직급 | 종료일자 |  |
| 1 | 영업조직 | 종료일자 |  |
| 1 | 보험사 | 종료일자 |  |
| 1 | 종료일자 | 종료일자 |  |
| 1 | 영업조직 | 종료일자 |  |
| 2 | 지급기준 | 본부명 |  |
| 2 |  | 본부명 |  |
| 2 | 종료일자 | 본부명 |  |
| 2 |  | 본부명 |  |
| 2 | 시작일자 | 본부명 |  |
| 2 |  | 본부명 |  |
| 2 | 상품구분 | 본부명 |  |
| 2 |  | 본부명 |  |
| 2 |  | 본부명 |  |
| 3 | 시작일자 | 지사명 |  |
| 3 | 수수료직급 | 지사명 |  |
| 3 | 종료일자 | 지사명 |  |
| 3 | 시작일자 | 지사명 |  |
| 4 | 종료일자 | 지점명 |  |
| 4 | 상품구분 | 지점명 |  |
| 4 | 시작구간 | 지점명 |  |
| 4 | 종료일자 | 지점명 |  |
| 5 | 1차년도 | 수수료명 |  |
| 5 | 상품명 | 수수료명 |  |
| 5 | 종료구간 | 수수료명 |  |
| 5 | 지급구분 | 수수료명 |  |
| 5 | 수수료명 | 수수료명 |  |
| 6 | 2차년도 | 시작구간 |  |
| 6 | 납입기간 | 시작구간 |  |
| 6 | 지급율 | 시작구간 |  |
| 6 | 환수율2 | 시작구간 |  |
| 6 | 시작구간 | 시작구간 |  |
| 7 | 3차년도 | 종료구간 |  |
| 7 | 지급기준 | 종료구간 |  |
| 7 |  | 종료구간 |  |
| 7 | 환수율3 | 종료구간 |  |
| 7 | 종료구간 | 종료구간 |  |
| 8 | 상품명 | 수수료율 |  |
| 8 |  | 수수료율 |  |
| 8 | 환수율4 | 수수료율 |  |
| 8 | 수수료율 | 수수료율 |  |
| 9 |  | 지급구분 |  |
| 9 | 환수율5 | 지급구분 |  |
| 9 | 지급구분 | 지급구분 |  |
| 10 | 등록자 | 비고 |  |
| 10 | 환수율6 | 비고 |  |
| 10 | 비고 | 비고 |  |
| 11 | 등록자 | 등록자명 |  |
| 11 | 환수율7 | 등록자명 |  |
| 11 | 등록자 | 등록자명 |  |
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
|  | 보험사 | 시작일자 |  |
|  |  | 시작일자 |  |
|  | 보험사 | 시작일자 |  |
|  |  | 시작일자 |  |
|  | 수수료명 | 시작일자 |  |
|  |  | 시작일자 |  |
|  | 보험사구분 | 시작일자 |  |
|  | 시작일자 | 시작일자 |  |
|  |  | 시작일자 |  |

### Buttons (8)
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

## Validations (4)

- **[required]** `Base.isEmpty(sDeptCd[0].code)` → 조직을 선택하세요.
- **[required]** `Base.isEmpty(insCd) && !(fv_workGbn == '관리자' \|\| fv_workGbn == "성과")` → 보험사를 선택하세요.
- **[required]** `Base.isEmpty(sDeptCd[0].code)` → 조직을 선택하세요.
- **[required]** `Base.isEmpty(insCd) && !(fv_workGbn == '관리자' \|\| fv_workGbn == "성과")` → 보험사를 선택하세요.
