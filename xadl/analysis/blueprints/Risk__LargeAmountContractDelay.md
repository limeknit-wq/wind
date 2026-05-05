# Risk\LargeAmountContractDelay.xfdl

## API Calls (5)

**1. line 94** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 132** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 162** — callback: `fn_afterSave2`
- args: `"승인구분="+gbn`
- inDatasets: ds_input=ds_list_copy:A

**4. line 293** — callback: `fn_afterGenDate`
- inDatasets: ds_input=ds_input
- outDatasets: ds_genDate=ds_output

**5. line 345** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `Dataset00` (2 cols)

| Column | Type | Size |
|---|---|---|
| Column1 | STRING | 256 |
| Column0 | STRING | 256 |

### `ds_genDate` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종추출년월 | STRING | 256 |

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 기준년월 | STRING | 256 |
| 진행상태 | STRING | 256 |
| 사원명 | STRING | 256 |
| 관련사원코드 | STRING | 256 |
| 사유등록 | STRING | 256 |
| 인사유의자여부 | STRING | 256 |

### `ds_list` (23 cols)

| Column | Type | Size |
|---|---|---|
| 진행상태 | STRING | 256 |
| 인사유의자여부 | STRING | 256 |
| 사유등록 | STRING | 256 |
| 사업단 | STRING | 256 |
| 지점 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 전전월건수 | STRING | 256 |
| 전전월보험료 | STRING | 256 |
| 전월건수 | STRING | 256 |
| 전월보험료 | STRING | 256 |
| 종신건수 | STRING | 256 |
| 종신보험료 | STRING | 256 |
| 신계약건수 | STRING | 256 |
| 신계약보험료 | STRING | 256 |
| 종신건수비율 | STRING | 256 |
| 종신보험료비율 | STRING | 256 |
| 유지율_13회차 | STRING | 256 |
| 유지율_18회차 | STRING | 256 |
| 유지율_25회차 | STRING | 256 |
| 보증보험합계 | STRING | 256 |
| RMS등급 | STRING | 256 |
| 기준년월 | STRING | 256 |

### `ds_list_copy` (23 cols)

| Column | Type | Size |
|---|---|---|
| 진행상태 | STRING | 256 |
| 인사유의자여부 | STRING | 256 |
| 사유등록 | STRING | 256 |
| 사업단 | STRING | 256 |
| 지점 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 전전월건수 | STRING | 256 |
| 전전월보험료 | STRING | 256 |
| 전월건수 | STRING | 256 |
| 전월보험료 | STRING | 256 |
| 종신건수 | STRING | 256 |
| 종신보험료 | STRING | 256 |
| 신계약건수 | STRING | 256 |
| 신계약보험료 | STRING | 256 |
| 종신건수비율 | STRING | 256 |
| 종신보험료비율 | STRING | 256 |
| 유지율_13회차 | STRING | 256 |
| 유지율_18회차 | STRING | 256 |
| 유지율_25회차 | STRING | 256 |
| 보증보험합계 | STRING | 256 |
| RMS등급 | STRING | 256 |
| 기준년월 | STRING | 256 |

### `innerdataset` (6 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (28)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `stc_09`: 20
- `stc_35`: 10
- `stc_06`: 10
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
- `sta_collectFP01`: 사유서
- `stc_05`: 15
- `stc_22`: 15
- `sta_collectFP07`: 인사유의자 등록여부
- `stc_24`: 15
- `stc_16`: 15
- `st_STitle`: 종신 계약

### Input Controls (5)
- **Edit** (2): edt_SawonCd, edt_SawonNm
- **Combo** (3): cbo_YN01, cbo_YN03, cbo_YN06

### Combo/Radio Options
- **cbo_YN03** (Combo): - 전체 - | 1=제출 | 2=미제출
- **cbo_YN06** (Combo): - 전체 - | 1=등록 | 2=미등록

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
| 3 | 관리자 검토 의견 등록 | 사유등록 |  |
| 4 | 관련사원 | 사업단 |  |
| 4 | 사업단 | 사업단 |  |
| 5 | 지점명 | 지점 |  |
| 6 | 사원코드 | 사원코드 |  |
| 7 | 사원명 | 사원명 |  |
| 8 | 전전월종신 | 전전월건수 |  |
| 8 | 건수 | 전전월건수 |  |
| 9 | 보험료 | 전전월보험료 |  |
| 10 | 직전월종신 | 전월건수 |  |
| 10 | 건수 | 전월건수 |  |
| 11 | 보험료 | 전월보험료 |  |
| 12 | 종신 | 종신건수 |  |
| 12 | 건수 | 종신건수 |  |
| 13 | 보험료 | 종신보험료 |  |
| 14 | 신계약 | 신계약건수 |  |
| 14 | 건수 | 신계약건수 |  |
| 15 | 보험료 | 신계약보험료 |  |
| 16 | 종신비율 | 종신건수비율 |  |
| 16 | 건수비율 | 종신건수비율 |  |
| 17 | 보험료비율 | 종신보험료비율 |  |
| 18 | 13회통산
 유지율 | 유지율_13회차 |  |
| 19 | 19회통산
 유지율 | 유지율_18회차 |  |
| 20 | 25회통산
 유지율 | 유지율_25회차 |  |
| 21 | 재정보증
 합계(천) | 보증보험합계 |  |
| 22 | RMS등급 | RMS등급 |  |
|  |  | CHK |  |

### Buttons (10)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_05`: **종신다건 추출** → `div_search_Button00_onclick`
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_03`: **본사승인 처리** → `Button00_onclick`
- `btn_02`: **사업단승인 처리** → `Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
