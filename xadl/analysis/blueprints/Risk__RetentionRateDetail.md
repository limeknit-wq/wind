# Risk\RetentionRateDetail.xfdl

## API Calls (4)

**1. line 106** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 144** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 361** — callback: `fn_afterSearch_det`
- outDatasets: ds_detail=ds_output

**4. line 493** — callback: `fn_afterSearch_det`
- inDatasets: ds_input=ds_in_detail
- outDatasets: ds_detail=ds_output

## DTOs (Datasets)

### `ds_detail` (20 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 재직구분명 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보종코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 최종납입월도 | STRING | 256 |
| 경과회차 | STRING | 256 |
| 최종납입회차 | STRING | 256 |
| 모집고 | STRING | 256 |
| 유지고 | STRING | 256 |

### `ds_in_detail` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 산출년도 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 구분 | STRING | 256 |
| 시작회차 | INT | 256 |
| 종료회차 | INT | 256 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 산출년월 | STRING | 6 |
| 점포코드 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |

### `ds_list` (78 cols)

| Column | Type | Size |
|---|---|---|
| 사업단 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 모집고07 | STRING | 256 |
| 유지율07 | STRING | 256 |
| 모집고06 | STRING | 256 |
| 유지율06 | STRING | 256 |
| 모집고05 | STRING | 256 |
| 유지율05 | STRING | 256 |
| 모집고04 | STRING | 256 |
| 유지율04 | STRING | 256 |
| 모집고03 | STRING | 256 |
| 유지율03 | STRING | 256 |
| 모집고02 | STRING | 256 |
| 유지율02 | STRING | 256 |
| 모집고13 | STRING | 256 |
| 유지율13 | STRING | 256 |
| 모집고12 | STRING | 256 |
| 유지율12 | STRING | 256 |
| 모집고11 | STRING | 256 |
| 유지율11 | STRING | 256 |
| 모집고10 | STRING | 256 |
| 유지율10 | STRING | 256 |
| 모집고09 | STRING | 256 |
| 유지율09 | STRING | 256 |
| 모집고08 | STRING | 256 |
| 유지율08 | STRING | 256 |
| 모집고19 | STRING | 256 |
| 유지율19 | STRING | 256 |
| 모집고18 | STRING | 256 |
| 유지율18 | STRING | 256 |
| 모집고17 | STRING | 256 |
| 유지율17 | STRING | 256 |
| 모집고16 | STRING | 256 |
| 유지율16 | STRING | 256 |
| 모집고15 | STRING | 256 |
| 유지율15 | STRING | 256 |
| 모집고14 | STRING | 256 |
| 유지율14 | STRING | 256 |
| 모집고25 | STRING | 256 |
| 유지율25 | STRING | 256 |
| 모집고24 | STRING | 256 |
| 유지율24 | STRING | 256 |
| 모집고23 | STRING | 256 |
| 유지율23 | STRING | 256 |
| 모집고22 | STRING | 256 |
| 유지율22 | STRING | 256 |
| 모집고21 | STRING | 256 |
| 유지율21 | STRING | 256 |
| 모집고20 | STRING | 256 |
| 유지율20 | STRING | 256 |
| 모집고36 | STRING | 256 |
| 유지율36 | STRING | 256 |
| 모집고35 | STRING | 256 |
| 유지율35 | STRING | 256 |
| 모집고34 | STRING | 256 |
| 유지율34 | STRING | 256 |
| 모집고33 | STRING | 256 |
| 유지율33 | STRING | 256 |
| 모집고32 | STRING | 256 |
| 유지율32 | STRING | 256 |
| 모집고31 | STRING | 256 |
| 유지율31 | STRING | 256 |
| sup_사업단 | STRING | 1 |
| sup_본부 | STRING | 1 |
| sup_지점 | STRING | 1 |
| sup_센터 | STRING | 1 |
| sup_팀 | STRING | 1 |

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

### Labels (30)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `stc_03`: 10
- `stc_01`: 10
- `sta_gridListCnt2`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 유지율 상세
- `Static00`: ※ 매월 15일 자동추출되는 데이터로 현재의 상태와는 상이할 수 있습니다.
- `st_STitle00`: 계약리스트
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_08`: 5
- `stc_00`: 15
- `sta_dept`: 조직
- `sta_01`: 기준년월
- `stc_02`: 15
- `sta_05`: 보험사
- `stc_04`: 20
- `stc_07`: 5
- `stc_10`: 20
- `stc_11`: 5
- `sta_06`: 사원
- `sta_00`: 고액여부
- `stc_19`: 15
- `stc_22`: 15
- `sta_caseGbn00`: 조회기준
- `stc_01`: 15
- `stc_05`: 15
- `stc_14`: 15

### Input Controls (7)
- **Edit** (2): edt_SawonCd, edt_recruitFP_nm
- **Combo** (2): cbo_insure, cbo_reason00
- **Radio** (2): Radio02, rdo_caseGbn
- **CheckBox** (1): CheckBox00

### Combo/Radio Options
- **cbo_reason00** (Combo): - 전체 - | A=보장성50만 | B=저축성150만
- **Radio02** (Radio): 전체 | L=생보 | N=손보
- **rdo_caseGbn** (Radio): A=사업단 | B=본부 | C=지점 | D=센터 | E=팀 | F=FP

### UI ↔ Dataset Bindings (2)
- `div_search.edt_SawonCd.value` ↔ `ds_input.사원코드`
- `div_search.edt_recruitFP_nm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 센터 | 센터명 |  |
| 4 | 팀 | 팀명 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 재직구분 | 재직구분 |  |
| 8 | 7회차 | 모집고07 |  |
| 8 | 당월(M) | 모집고07 |  |
| 8 | 모집고 | 모집고07 |  |
| 9 | 유지율 | 유지율07 |  |
| 10 | M-1 | 모집고06 |  |
| 10 | 모집고 | 모집고06 |  |
| 11 | 유지율 | 유지율06 |  |
| 12 | M-2 | 모집고05 |  |
| 12 | 모집고 | 모집고05 |  |
| 13 | 유지율 | 유지율05 |  |
| 14 | M-3 | 모집고04 |  |
| 14 | 모집고 | 모집고04 |  |
| 15 | 유지율 | 유지율04 |  |
| 16 | M-4 | 유지율03 |  |
| 16 | 모집고 | 유지율03 |  |
| 17 | 유지율 | 유지율03 |  |
| 18 | M-5 | 모집고02 |  |
| 18 | 모집고 | 모집고02 |  |
| 19 | 유지율 | 유지율02 |  |
| 20 | 13회차 | 모집고13 |  |
| 20 | 당월(M) | 모집고13 |  |
| 20 | 모집고 | 모집고13 |  |
| 21 | 유지율 | 유지율12 |  |
| 22 | M-1 | 유지율12 |  |
| 22 | 모집고 | 유지율12 |  |
| 23 | 유지율 | 유지율12 |  |
| 24 | M-2 | 모집고11 |  |
| 24 | 모집고 | 모집고11 |  |
| 25 | 유지율 | 유지율11 |  |
| 26 | M-3 | 모집고10 |  |
| 26 | 모집고 | 모집고10 |  |
| 27 | 유지율 | 모집고09 |  |
| 28 | M-4 | 모집고09 |  |
| 28 | 모집고 | 모집고09 |  |
| 29 | 유지율 | 유지율09 |  |
| 30 | M-5 | 모집고08 |  |
| 30 | 모집고 | 모집고08 |  |
| 31 | 유지율 | 모집고19 |  |
| 32 | 19회차 | 모집고19 |  |
| 32 | 당월(M) | 모집고19 |  |
| 32 | 모집고 | 모집고19 |  |
| 33 | 유지율 | 유지율19 |  |
| 34 | M-1 | 모집고18 |  |
| 34 | 모집고 | 모집고18 |  |
| 35 | 유지율 | 모집고17 |  |
| 36 | M-2 | 모집고17 |  |
| 36 | 모집고 | 모집고17 |  |
| 37 | 유지율 | 유지율17 |  |
| 38 | M-3 | 모집고16 |  |
| 38 | 모집고 | 모집고16 |  |
| 39 | 유지율 | 유지율16 |  |
| 40 | M-4 | 유지율15 |  |
| 40 | 모집고 | 유지율15 |  |
| 41 | 유지율 | 유지율15 |  |
| 42 | M-5 | 모집고14 |  |
| 42 | 모집고 | 모집고14 |  |
| 43 | 유지율 | 유지율14 |  |
| 44 | 25회차 | 모집고25 |  |
| 44 | 당월(M) | 모집고25 |  |
| 44 | 모집고 | 모집고25 |  |
| 45 | 유지율 | 유지율25 |  |
| 46 | M-1 | 모집고24 |  |
| 46 | 모집고 | 모집고24 |  |
| 47 | 유지율 | 유지율24 |  |
| 48 | M-2 | 모집고23 |  |
| 48 | 모집고 | 모집고23 |  |
| 49 | 유지율 | 유지율23 |  |
| 50 | M-3 | 모집고22 |  |
| 50 | 모집고 | 모집고22 |  |
| 51 | 유지율 | 유지율22 |  |
| 52 | M-4 | 모집고21 |  |
| 52 | 모집고 | 모집고21 |  |
| 53 | 유지율 | 유지율21 |  |
| 54 | M-5 | 모집고20 |  |
| 54 | 모집고 | 모집고20 |  |
| 55 | 유지율 | 유지율20 |  |
| 56 | 36회차 | 모집고36 |  |
| 56 | 당월(M) | 모집고36 |  |
| 56 | 모집고 | 모집고36 |  |
| 57 | 유지율 | 유지율36 |  |
| 58 | M-1 | 모집고35 |  |
| 58 | 모집고 | 모집고35 |  |
| 59 | 유지율 | 유지율35 |  |
| 60 | M-2 | 모집고34 |  |
| 60 | 모집고 | 모집고34 |  |
| 61 | 유지율 | 유지율34 |  |
| 62 | M-3 | 모집고33 |  |
| 62 | 모집고 | 모집고33 |  |
| 63 | 유지율 | 유지율33 |  |
| 64 | M-4 | 모집고32 |  |
| 64 | 모집고 | 모집고32 |  |
| 65 | 유지율 | 유지율32 |  |
| 66 | M-5 | 모집고31 |  |
| 66 | 모집고 | 모집고31 |  |
| 67 | 유지율 | 유지율31 |  |
|  | 사업단 | 사업단명 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 센터 | 센터명 |  |
| 4 | 팀 | 팀명 |  |
| 5 | 사원코드 | 모집사원코드 |  |
| 6 | 사원명 | 모집사원명 |  |
| 7 | 재직구분 | 재직구분명 |  |
| 8 | 보험사 | 보험사명 |  |
| 9 | 증권번호 | 증권번호 |  |
| 10 | 보종 | 보종코드 |  |
| 11 | 상품명 | 상품명 |  |
| 12 | 계약자 | 계약자명 |  |
| 13 | 계약일자 | 계약일자 |  |
| 14 | 계약상태 | 계약상태명 |  |
| 15 | 최종납입월 | 최종납입월도 |  |
| 16 | 경과회차 | 경과회차 |  |
| 17 | 최종회차 | 최종납입회차 |  |
| 18 | 모집고 | 모집고 |  |
| 19 | 유지고 | 유지고 |  |
|  | 사업단 | 사업단명 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btnExcel`: **엑셀** → `fn_excel`
- `btn_initRecruitFP`: **..** → `div_search_btn_reset_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
