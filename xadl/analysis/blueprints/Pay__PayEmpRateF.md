# Pay\PayEmpRateF.xfdl

## API Calls (2)

**1. line 74** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 119** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사업단코드 | STRING | 10 |
| 본부코드 | STRING | 10 |
| 지점코드 | STRING | 10 |
| 센터코드 | STRING | 10 |
| 팀코드 | STRING | 10 |
| 재직구분 | STRING | 10 |
| 사원코드 | STRING | 256 |

### `ds_list` (33 cols)

| Column | Type | Size |
|---|---|---|
| 사원명 | STRING | 50 |
| 사원코드 | STRING | 50 |
| 직책코드 | STRING | 50 |
| 직책명 | STRING | 50 |
| 재직구분 | STRING | 10 |
| 수수료등급 | STRING | 256 |
| 수수료등급명 | STRING | 256 |
| 수수료지급율 | STRING | 256 |
| 수수료지급기준 | STRING | 256 |
| 유지등급 | STRING | 256 |
| 유지등급명 | STRING | 256 |
| 유지지급율 | STRING | 256 |
| 유지지급기준 | STRING | 256 |
| 손보등급 | STRING | 256 |
| 손보등급명 | STRING | 256 |
| 손보지급율 | STRING | 256 |
| 손보지급기준 | STRING | 256 |
| 손보유지등급 | STRING | 256 |
| 손보유지등급명 | STRING | 256 |
| 손보유지지급율 | STRING | 256 |
| 손보유지지급기준 | STRING | 256 |
| 일반등급 | STRING | 256 |
| 일반등급명 | STRING | 256 |
| 일반지급율 | STRING | 256 |
| 일반지급기준 | STRING | 256 |
| 자동차등급 | STRING | 256 |
| 자동차등급명 | STRING | 256 |
| 자동차지급율 | STRING | 256 |
| 자동차지급기준 | STRING | 256 |
| 적립등급 | STRING | 256 |
| 적립등급명 | STRING | 256 |
| 적립율 | STRING | 256 |
| 적립기준 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (36)
- `stc_09`: 20
- `stc_35`: 10
- `stc_04`: 10
- `sta_gbn`: 조직
- `stc_05`: 15
- `sta_gbnDt`: 재직구분
- `stc_00`: 15
- `stc_13`: 15
- `sta_gbnDt01`: 사원
- `stc_08`: 15
- `stc_01`: 15
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `stc_cdProgram05`: 사원
- `stc_cdProgram00`: 생보초회등급
- `stc_cdProgram03`: 생보유지등급
- `stc_cdProgram36`: 지급율
- `stc_cdProgram01`: 지급율
- `stc_cdProgram02`: 지급기준
- `stc_cdProgram04`: 지급기준
- `stc_cdProgram06`: 손보초회등급
- `stc_cdProgram07`: 손보유지등급
- `stc_cdProgram08`: 지급율
- `stc_cdProgram09`: 지급율
- `stc_cdProgram10`: 지급기준
- `stc_cdProgram11`: 지급기준
- `stc_cdProgram12`: 일반등급
- `stc_cdProgram13`: 지급율
- `stc_cdProgram14`: 지급기준
- `stc_cdProgram15`: 자동차등급
- `stc_cdProgram16`: 지급율
- `stc_cdProgram17`: 지급기준
- `stc_cdProgram18`: 수수료적립율
- `stc_cdProgram19`: 적립율
- `stc_cdProgram20`: 적립기준

### Input Controls (27)
- **Edit** (19): edt_empNo, edt_empNm, edt_payBasicLF, edt_payBasicLM, edt_LifeFirstRnk, edt_LifeMaintainRnk, edt_payBasicNF, edt_payBasicNM, edt_NonFirstRnk, edt_NonMaintainRnk, edt_payBasicNR, edt_normalRank, edt_payBasicCR, edt_carRank, edt_payBasicSR, edt_paySaveRate, edt_noEmp, edt_nmEmp, edt_rankEmp
- **Radio** (1): rdo_retireYn
- **MaskEdit** (7): msk_payRateLM, msk_payRateLF, msk_payRateNM, msk_payRateNF, msk_payRateNR, msk_payRateCR, msk_payRateSR

### Combo/Radio Options
- **rdo_retireYn** (Radio): 재직=재직 | 퇴직=퇴직 | 전체

### UI ↔ Dataset Bindings (24)
- `div_input.msk_payRateLM.value` ↔ `ds_list.유지지급율`
- `div_input.msk_payRateLF.value` ↔ `ds_list.수수료지급율`
- `div_input.msk_payRateNM.value` ↔ `ds_list.손보유지지급율`
- `div_input.msk_payRateNF.value` ↔ `ds_list.손보지급율`
- `div_input.msk_payRateNR.value` ↔ `ds_list.일반지급율`
- `div_input.msk_payRateCR.value` ↔ `ds_list.자동차지급율`
- `div_input.msk_payRateSR.value` ↔ `ds_list.적립율`
- `div_input.edt_noEmp.value` ↔ `ds_list.사원코드`
- `div_input.edt_nmEmp.value` ↔ `ds_list.사원명`
- `div_input.edt_rankEmp.value` ↔ `ds_list.직책명`
- `div_input.edt_LifeFirstRnk.value` ↔ `ds_list.수수료등급명`
- `div_input.edt_LifeMaintainRnk.value` ↔ `ds_list.유지등급명`
- `div_input.edt_NonFirstRnk.value` ↔ `ds_list.손보등급명`
- `div_input.edt_NonMaintainRnk.value` ↔ `ds_list.손보유지등급명`
- `div_input.edt_normalRank.value` ↔ `ds_list.일반등급명`
- `div_input.edt_carRank.value` ↔ `ds_list.자동차등급명`
- `div_input.edt_paySaveRate.value` ↔ `ds_list.적립등급명`
- `div_input.edt_payBasicLF.value` ↔ `ds_list.수수료지급기준`
- `div_input.edt_payBasicLM.value` ↔ `ds_list.유지지급기준`
- `div_input.edt_payBasicNF.value` ↔ `ds_list.손보지급기준`
- `div_input.edt_payBasicNM.value` ↔ `ds_list.손보유지지급기준`
- `div_input.edt_payBasicNR.value` ↔ `ds_list.일반지급기준`
- `div_input.edt_payBasicCR.value` ↔ `ds_list.자동차지급기준`
- `div_input.edt_payBasicSR.value` ↔ `ds_list.적립기준`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 직책명 | 직책명 |  |
| 3 | 재직구분 | 재직구분 |  |
| 4 | 생보초회등급명 | 수수료등급명 |  |
| 5 | 생보초회지급율 | 수수료지급율 |  |
| 6 | 수수료지급기준 | 수수료지급기준 |  |
| 7 | 생보유지등급명 | 유지등급명 |  |
| 8 | 생보유지지급율 | 유지지급율 |  |
| 9 | 유지지급기준 | 유지지급기준 |  |
| 10 | 손보초회등급명 | 손보등급명 |  |
| 11 | 손보초회지급율 | 손보지급율 |  |
| 12 | 손보지급기준 | 손보지급기준 |  |
| 13 | 손보유지등급명 | 손보유지등급명 |  |
| 14 | 손보유지지급율 | 손보유지지급율 |  |
| 15 | 손보유지지급기준 | 손보유지지급기준 |  |
| 16 | 일반등급명 | 일반등급명 |  |
| 17 | 일반지급율 | 일반지급율 |  |
| 18 | 일반지급기준 | 일반지급기준 |  |
| 19 | 자동차등급명 | 자동차등급명 |  |
| 20 | 자동차지급율 | 자동차지급율 |  |
| 21 | 자동차지급기준 | 자동차지급기준 |  |
| 22 | 적립등급명 | 적립등급명 |  |
| 23 | 적립율 | 적립율 |  |
| 24 | 적립기준 | 적립기준 |  |
|  | 사원명 | 사원명 |  |

### Buttons (14)
- `btn_initCollectSw`: **..** → `div_search_btn_initCollectSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initLF`: **..** → `fn_initRnkBtn`
- `btn_initLM`: **..** → `fn_initRnkBtn`
- `btn_initNF`: **..** → `fn_initRnkBtn`
- `btn_initNM`: **..** → `fn_initRnkBtn`
- `btn_initNR`: **..** → `fn_initRnkBtn`
- `btn_initCR`: **..** → `fn_initRnkBtn`
- `btn_initSR`: **..** → `fn_initRnkBtn`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[required]** `Base.isEmpty(sDeptCd[0].code)` → 조직을 선택하세요.
- **[required]** `Base.isEmpty(empNo)` → 사원을 선택하세요.
