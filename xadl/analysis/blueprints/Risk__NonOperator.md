# Risk\NonOperator.xfdl

## API Calls (5)

**1. line 120** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 160** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 189** — callback: `fn_afterSave2`
- args: `"승인구분="+gbn`
- inDatasets: ds_input=ds_list_copy:A

**4. line 320** — callback: `fn_afterGenDate`
- inDatasets: ds_input=ds_input
- outDatasets: ds_genDate=ds_output

**5. line 372** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_genDate` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종추출년월 | STRING | 256 |

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_input` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 기준년월 | STRING | 256 |
| 진행상태 | STRING | 256 |
| 관련사원코드 | STRING | 256 |
| 사유등록 | STRING | 256 |
| 인사유의자여부 | STRING | 256 |
| 비가동_3개월결정 | STRING | 256 |
| 비가동_6개월결정 | STRING | 256 |
| 비가동_6개월의견 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_list` (23 cols)

| Column | Type | Size |
|---|---|---|
| 진행상태 | STRING | 256 |
| 인사유의자여부 | STRING | 256 |
| 비가동_3개월 | STRING | 256 |
| 비가동_3개월대상 | STRING | 256 |
| 비가동_3개월결정 | STRING | 256 |
| 비가동_3개월사유 | STRING | 256 |
| 비가동_6개월 | STRING | 256 |
| 비가동_6개월대상 | STRING | 256 |
| 비가동_6개월결정 | STRING | 256 |
| 비가동_6개월의견 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 입사일자 | STRING | 256 |
| 퇴사일자 | STRING | 256 |
| 가동건수_당월 | STRING | 256 |
| 가동건수_M1 | STRING | 256 |
| 가동건수_M2 | STRING | 256 |
| 가동건수_M3 | STRING | 256 |
| 가동건수_M4 | STRING | 256 |
| 가동건수_M5 | STRING | 256 |
| 재직구분명 | STRING | 256 |

### `ds_list_copy` (24 cols)

| Column | Type | Size |
|---|---|---|
| 기준년월 | STRING | 256 |
| 진행상태 | STRING | 256 |
| 인사유의자여부 | STRING | 256 |
| 비가동_3개월 | STRING | 256 |
| 비가동_3개월결정 | STRING | 256 |
| 비가동_3개월대상 | STRING | 256 |
| 비가동_3개월사유 | STRING | 256 |
| 비가동_6개월 | STRING | 256 |
| 비가동_6개월결정 | STRING | 256 |
| 비가동_6개월대상 | STRING | 256 |
| 비가동_6개월의견 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 입사일자 | STRING | 256 |
| 퇴사일자 | STRING | 256 |
| 가동건수_당월 | STRING | 256 |
| 가동건수_M1 | STRING | 256 |
| 가동건수_M2 | STRING | 256 |
| 가동건수_M3 | STRING | 256 |
| 가동건수_M4 | STRING | 256 |
| 가동건수_M5 | STRING | 256 |
| 재직구분명 | STRING | 256 |

### `ds_yn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `innerdataset` (10 cols)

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

## UI Components

### Labels (38)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `stc_09`: 20
- `stc_35`: 10
- `stc_04`: 5
- `stc_07`: 20
- `sta_dept`: 조직
- `stc_00`: 15
- `stc_10`: 15
- `sta_riceiveDT`: 기준년월
- `sta_FP03`: 최종추출년월 : 
- `stc_11`: 5
- `stc_12`: 20
- `stc_01`: 15
- `sta_collectFP00`: 진행상태
- `stc_02`: 15
- `sta_collectFP`: 관련임직원
- `stc_03`: 15
- `stc_08`: 15
- `sta_collectFP07`: 보류사유(사업단)
- `stc_24`: 15
- `sta_collectFP02`: 인사유의자 등록여부
- `stc_15`: 15
- `stc_16`: 15
- `stc_13`: 5
- `stc_14`: 20
- `stc_06`: 10
- `stc_22`: 15
- `stc_05`: 15
- `sta_collectFP01`: 보류사유
- `sta_collectFP03`: 3개월비가동결정
- `stc_17`: 15
- `stc_18`: 15
- `sta_collectFP04`: 6개월비가동결정
- `stc_19`: 15
- `stc_16`: 15
- `st_STitle`: 비가동자

### Input Controls (8)
- **Edit** (2): edt_SawonCd, edt_SawonNm
- **Combo** (6): cbo_YN01, cbo_YN06, cbo_YN00, cbo_YN03, cbo_YN02, cbo_YN04

### Combo/Radio Options
- **cbo_YN06** (Combo): - 전체 - | 1=등록 | 2=미등록
- **cbo_YN00** (Combo): - 전체 - | 1=등록 | 2=미등록
- **cbo_YN03** (Combo): - 전체 - | 1=제출 | 2=미제출
- **cbo_YN04** (Combo): - 전체 - | 1=등록 | 2=미등록

### UI ↔ Dataset Bindings (2)
- `div_search.edt_SawonCd.value` ↔ `ds_input.관련사원코드`
- `div_search.edt_SawonNm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 진행상태 | 진행상태 |  |
| 2 | 인사유의자
 선정여부 | 인사유의자여부 |  |
| 3 | 3개월연속비가동 | 비가동_3개월 |  |
| 3 | 대상 | 비가동_3개월 |  |
| 4 | 결정 | 비가동_3개월결정 |  |
| 5 | 보류사유 | 비가동_3개월사유 |  |
| 6 | 6개월연속비가동 | 비가동_6개월 |  |
| 6 | 대상 | 비가동_6개월 |  |
| 7 | 결정 | 비가동_6개월결정 |  |
| 8 | 보류사유(사업단) | 비가동_6개월의견 |  |
| 9 | 관련사원 | 사업단명 |  |
| 9 | 사업단 | 사업단명 |  |
| 10 | 지점명 | 지점명 |  |
| 11 | 사원코드 | 사원코드 |  |
| 12 | 사원명 | 사원명 |  |
| 13 | 재직 | 재직구분명 |  |
| 14 | 입사일 | 입사일자 |  |
| 15 | 퇴사일 | 퇴사일자 |  |
| 16 | 가동건수 | 가동건수_당월 |  |
| 16 | 당월 | 가동건수_당월 |  |
| 17 | M-1 | 가동건수_M1 |  |
| 18 | M-2 | 가동건수_M2 |  |
| 19 | M-3 | 가동건수_M3 |  |
| 20 | M-4 | 가동건수_M4 |  |
| 21 | M-5 | 가동건수_M5 |  |
|  |  | CHK |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 인사유의자
 선정여부 | 인사유의자여부 |  |
| 2 | 3개월연속비가동 | 비가동_3개월 |  |
| 2 | 대상 | 비가동_3개월 |  |
| 3 | 결정 | 비가동_3개월결정 |  |
| 4 | 사유등록 | 비가동_3개월사유 |  |
| 5 | 6개월연속비가동 | 비가동_6개월 |  |
| 5 | 대상 | 비가동_6개월 |  |
| 6 | 결정 | 비가동_6개월결정 |  |
| 7 | 해촉사업단의견 | 비가동_6개월의견 |  |
| 8 | 관련사원 | 사업단명 |  |
| 8 | 사업단 | 사업단명 |  |
| 9 | 지점명 | 지점명 |  |
| 10 | 사원코드 | 사원코드 |  |
| 11 | 사원명 | 사원명 |  |
| 12 | 재직 | 재직구분명 |  |
| 13 | 입사일 | 입사일자 |  |
| 14 | 퇴사일 | 퇴사일자 |  |
| 15 | 가동건수 | 가동건수_당월 |  |
| 15 | 당월 | 가동건수_당월 |  |
| 16 | M-1 | 가동건수_M1 |  |
| 17 | M-2 | 가동건수_M2 |  |
| 18 | M-3 | 가동건수_M3 |  |
| 19 | M-4 | 가동건수_M4 |  |
| 20 | M-5 | 가동건수_M5 |  |
|  | 진행상태 | 진행상태 |  |

### Buttons (10)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_05`: **비가동자 추출** → `div_search_Button00_onclick`
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_03`: **본사승인 처리** → `Button00_onclick`
- `btn_02`: **사업단승인 처리** → `Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
