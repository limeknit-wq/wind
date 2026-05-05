# Risk\ManyContract.xfdl

## API Calls (4)

**1. line 97** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 135** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 172** — callback: `fn_afterGenDate`
- inDatasets: ds_input=ds_input
- outDatasets: ds_genDate=ds_output

**4. line 324** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_genDate` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종추출년월 | STRING | 256 |

### `ds_input` (11 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 조회구분 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 기준년월 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보종코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사유서구분 | STRING | 256 |
| 인사유의자등록여부 | STRING | 256 |
| 3개월연속여부 | STRING | 256 |
| 진행상태 | STRING | 256 |

### `ds_list` (27 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 1 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 사원명 | STRING | 40 |
| 기준년월 | STRING | 6 |
| 사원코드 | STRING | 10 |
| 전전월_건수 | STRING | 256 |
| 전전월_보험료 | STRING | 256 |
| 직전월_건수 | STRING | 256 |
| 직전월_보험료 | STRING | 256 |
| 당월_건수 | STRING | 256 |
| 당월_보험료 | STRING | 256 |
| 보장_건수 | STRING | 256 |
| 보장_보험료 | STRING | 256 |
| 저축_건수 | STRING | 256 |
| 저축_보험료 | STRING | 256 |
| 종신_건수 | STRING | 256 |
| 종신_보험료 | STRING | 256 |
| 종신_건수비율 | STRING | 256 |
| 종신_보험료비율 | STRING | 256 |
| 보증보험가입합 | STRING | 256 |
| RMS등급 | STRING | 256 |
| 인사유의자여부 | STRING | 256 |
| 재직구분 | STRING | 256 |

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

### Labels (25)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `sta_FP03`: 최종추출년월 : 
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_01`: 20
- `stc_03`: 15
- `stc_11`: 20
- `stc_13`: 5
- `stc_12`: 15
- `sta_target`: 사원
- `stc_02`: 15
- `sta_state02`: 인사유의자
- `stc_07`: 15
- `sta_riceiveDT`: 기준년월
- `sta_caseGbn`: 보험사
- `stc_10`: 15
- `stc_20`: 10
- `stc_17`: 15
- `stc_05`: 15
- `Static00`: ※ 매월 15일 자동추출되는 데이터로 현재의 상태와는 상이할 수 있습니다.

### Input Controls (5)
- **Edit** (2): edt_SawonCd, edt_SawonNm
- **Combo** (2): cbo_insure, cbo_YN06
- **Radio** (1): Radio00

### Combo/Radio Options
- **cbo_insure** (Combo): - 전체 - | T=사용 | F=미사용
- **cbo_YN06** (Combo): - 전체 - | 1=해당 | 2=미해당
- **Radio00** (Radio): 전체 | L=생보 | N=손보

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 관련사원 | 사업단명 |  |
| 1 | 사업단 | 사업단명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 사원명 | 사원명 |  |
| 5 | 재직구분 | 재직구분 |  |
| 6 | 인사유의자
 여부 | 인사유의자여부 |  |
| 7 | 전전월합계 | 전전월_건수 |  |
| 7 | 전체건수 | 전전월_건수 |  |
| 8 | 전체보험료 | 전전월_보험료 |  |
| 9 | 직전월합계 | 직전월_건수 |  |
| 9 | 전체건수 | 직전월_건수 |  |
| 10 | 전체보험료 | 직전월_보험료 |  |
| 11 | 당월합계 | 당월_건수 |  |
| 11 | 건수 | 당월_건수 |  |
| 12 | 보험료 | 당월_보험료 |  |
| 13 | 보장 | 보장_건수 |  |
| 13 | 건수 | 보장_건수 |  |
| 14 | 보험료 | 보장_보험료 |  |
| 15 | 저축 | 저축_건수 |  |
| 15 | 건수 | 저축_건수 |  |
| 16 | 보험료 | 저축_보험료 |  |
| 17 | 종신 | 종신_건수 |  |
| 17 | 건수 | 종신_건수 |  |
| 18 | 보험료 | 종신_보험료 |  |
| 19 | 종신비율 | 종신_건수비율 |  |
| 19 | 건수비율 | 종신_건수비율 |  |
| 20 | 보험료비율 | 종신_보험료비율 |  |
| 21 | 재정보증
 합계(천) | 보증보험가입합 |  |
| 22 | RMS등급 | RMS등급 |  |
|  |  | CHK |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점 | 지점명 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 재직구분 | 재직구분 |  |
| 5 | 전전월합계 | 전전월_건수 |  |
| 5 | 전체건수 | 전전월_건수 |  |
| 6 | 전체보험료 | 전전월_보험료 |  |
| 7 | 직전월합계 | 직전월_건수 |  |
| 7 | 전체건수 | 직전월_건수 |  |
| 8 | 전체보험료 | 직전월_보험료 |  |
| 9 | 당월합계 | 당월_건수 |  |
| 9 | 건수 | 당월_건수 |  |
| 10 | 보험료 | 당월_보험료 |  |
| 11 | 보장 | 보장_건수 |  |
| 11 | 건수 | 보장_건수 |  |
| 12 | 보험료 | 보장_보험료 |  |
| 13 | 저축 | 저축_건수 |  |
| 13 | 건수 | 저축_건수 |  |
| 14 | 보험료 | 저축_보험료 |  |
| 15 | 종신 | 종신_건수 |  |
| 15 | 건수 | 종신_건수 |  |
| 16 | 보험료 | 종신_보험료 |  |
| 17 | 종신비율 | 종신_건수비율 |  |
| 17 | 건수비율 | 종신_건수비율 |  |
| 18 | 보험료비율 | 종신_보험료비율 |  |
| 19 | 재정보증
 합계(천) | 보증보험가입합 |  |
| 20 | RMS등급 | RMS등급 |  |
|  | 관련사원 | 사업단명 |  |
|  | 사업단 | 사업단명 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **인사유의자 등록** → `btn_01_onclick`
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_01`: **계약다건자료 추출** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
