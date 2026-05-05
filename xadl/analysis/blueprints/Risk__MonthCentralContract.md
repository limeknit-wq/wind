# Risk\MonthCentralContract.xfdl

## API Calls (4)

**1. line 95** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 133** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 255** — callback: `fn_afterGenDate`
- inDatasets: ds_input=ds_input
- outDatasets: ds_genDate=ds_output

**4. line 325** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_genDate` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종추출년월 | STRING | 256 |

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 기준년월 | STRING | 256 |
| 사원명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 인사유의자여부 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보종코드 | STRING | 256 |

### `ds_list` (23 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직상점포코드 | STRING | 256 |
| 전전월건수비율 | STRING | 256 |
| 전전월보험료비율 | STRING | 256 |
| 전월건수비율 | STRING | 256 |
| 전월보험료비율 | STRING | 256 |
| 건수비율 | STRING | 256 |
| 보험료비율 | STRING | 256 |
| 신계약건수 | STRING | 256 |
| 신계약보험료 | STRING | 256 |
| 생보건수 | STRING | 256 |
| 생보보험료 | STRING | 256 |
| 손보건수 | STRING | 256 |
| 손보보험료 | STRING | 256 |
| 총건수 | STRING | 256 |
| 총보험료 | STRING | 256 |
| CHK | STRING | 256 |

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

### Labels (31)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `stc_16`: 15
- `st_STitle`: 집중계약
- `stc_09`: 20
- `stc_35`: 10
- `stc_06`: 10
- `stc_04`: 5
- `stc_07`: 20
- `sta_dept`: 조직
- `stc_00`: 15
- `stc_10`: 15
- `stc_11`: 5
- `stc_12`: 20
- `stc_01`: 15
- `sta_target`: 사원
- `stc_24`: 15
- `sta_collectFP07`: 인사유의자 등록여부
- `stc_22`: 15
- `sta_caseGbn`: 보험사
- `stc_13`: 15
- `stc_05`: 15
- `sta_caseGbn00`: 보종
- `stc_08`: 15
- `stc_14`: 15
- `sta_riceiveDT`: 기준년월
- `stc_15`: 15
- `sta_FP03`: 최종추출년월 : 
- `stc_03`: 5
- `Static00`: ※ 매월 15일 자동추출되는 데이터로 현재의 상태와는 상이할 수 있습니다.

### Input Controls (6)
- **Edit** (2): edt_SawonCd, edt_SawonNm
- **Combo** (3): cbo_YN06, cbo_insure, cbo_YN00
- **Radio** (1): Radio00

### Combo/Radio Options
- **cbo_YN06** (Combo): - 전체 - | 1=해당 | 2=미해당
- **cbo_insure** (Combo): - 전체 - | T=사용 | F=미사용
- **cbo_YN00** (Combo): - 전체 - | 보장=보장 | 저축=저축 | 종신=종신
- **Radio00** (Radio): 전체 | L=생보 | N=손보

### UI ↔ Dataset Bindings (2)
- `div_search.edt_SawonCd.value` ↔ `ds_input.사원코드`
- `div_search.edt_SawonNm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 관련사원 | 사업단명 |  |
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 센터 | 센터명 |  |
| 5 | 팀 | 팀명 |  |
| 6 | 사원코드 | 사원코드 |  |
| 7 | 사원명 | 사원명 |  |
| 8 | 전전월비율 | 전전월건수비율 |  |
| 8 | 건수비율 | 전전월건수비율 |  |
| 9 | 보험료비율 | 전전월보험료비율 |  |
| 10 | 직전월비율 | 전월건수비율 |  |
| 10 | 건수비율 | 전월건수비율 |  |
| 11 | 보험료비율 | 전월보험료비율 |  |
| 12 | 당월비율 | 건수비율 |  |
| 12 | 건수비율 | 건수비율 |  |
| 13 | 보험료비율 | 보험료비율 |  |
| 14 | 당월신계약 | 신계약건수 |  |
| 14 | 건수 | 신계약건수 |  |
| 15 | 월보험료 | 신계약보험료 |  |
| 16 | 월말월초집중계약 | 생보건수 |  |
| 16 | 생보건수 | 생보건수 |  |
| 17 | 생보보험료 | 생보보험료 |  |
| 18 | 손보건수 | 손보건수 |  |
| 19 | 손보보험료 | 손보보험료 |  |
| 20 | 총건수 | 총건수 |  |
| 21 | 총보험료 | 총보험료 |  |
|  |  | CHK |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 사원명 | 사원명 |  |
| 5 | 전전월비율 | 전전월건수비율 |  |
| 5 | 건수비율 | 전전월건수비율 |  |
| 6 | 보험료비율 | 전전월보험료비율 |  |
| 7 | 직전월비율 | 전월건수비율 |  |
| 7 | 건수비율 | 전월건수비율 |  |
| 8 | 보험료비율 | 전월보험료비율 |  |
| 9 | 당월비율 | 건수비율 |  |
| 9 | 건수비율 | 건수비율 |  |
| 10 | 보험료비율 | 보험료비율 |  |
| 11 | 당월신계약 | 신계약건수 |  |
| 11 | 건수 | 신계약건수 |  |
| 12 | 월보험료 | 신계약보험료 |  |
| 13 | 월말월초집중계약 | 생보건수 |  |
| 13 | 생보건수 | 생보건수 |  |
| 14 | 생보보험료 | 생보보험료 |  |
| 15 | 손보건수 | 손보건수 |  |
| 16 | 손보보험료 | 손보보험료 |  |
| 17 | 총건수 | 총건수 |  |
| 18 | 총보험료 | 총보험료 |  |
|  | 관련사원 | 사업단명 |  |
|  | 사업단 | 사업단명 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_03`: **인사유의자 등록** → `Button00_onclick`
- `btn_reset00`: **...** → `div_search_btn_reset_onclick`
- `btn_05`: **월말월초집중계약건 추출** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
