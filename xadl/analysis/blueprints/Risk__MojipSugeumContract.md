# Risk\MojipSugeumContract.xfdl

## API Calls (3)

**1. line 76** — callback: `fn_afterGenDate`
- inDatasets: ds_input=ds_input
- outDatasets: ds_genDate=ds_output

**2. line 119** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**3. line 326** — callback: `fn_afterSearch2`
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

### `ds_input` (8 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 사원명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 인사유의자여부 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 기준년월 | STRING | 256 |

### `ds_list` (25 cols)

| Column | Type | Size |
|---|---|---|
| 전전월해당유무 | STRING | 256 |
| 직전월해당유무 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보종 | STRING | 256 |
| 보험료 | STRING | 256 |
| 회차 | STRING | 256 |
| 계약자 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 상품명 | STRING | 256 |
| 모집인코드 | STRING | 256 |
| 모집인 | STRING | 256 |
| 수금인코드 | STRING | 256 |
| 수금인 | STRING | 256 |
| CHK | STRING | 256 |
| 직급 | STRING | 256 |
| 재직구분 | STRING | 256 |

### `ds_list_copy` (21 cols)

| Column | Type | Size |
|---|---|---|
| 전전월해당유무 | STRING | 256 |
| 직전월해당유무 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보종 | STRING | 256 |
| 보험료 | STRING | 256 |
| 회차 | STRING | 256 |
| 계약자 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 상품명 | STRING | 256 |
| 모집인코드 | STRING | 256 |
| 모집인 | STRING | 256 |
| 수금인코드 | STRING | 256 |
| 수금인 | STRING | 256 |
| CHK | STRING | 256 |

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

### Labels (27)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `stc_16`: 15
- `st_STitle`: 모집자 수금자 상이계약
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
- `sta_target`: 관련임직원
- `sta_collectFP07`: 인사유의자 등록여부
- `stc_02`: 15
- `sta_caseGbn`: 보험사
- `stc_13`: 15
- `stc_05`: 15
- `sta_caseGbn00`: 증권번호
- `stc_14`: 15
- `sta_riceiveDT`: 기준년월
- `sta_FP03`: 최종추출년월 : 
- `Static00`: ※ 매월 15일 자동추출되는 데이터로 현재의 상태와는 상이할 수 있습니다.

### Input Controls (6)
- **Edit** (3): edt_SawonCd, edt_SawonNm, Edit01
- **Combo** (2): cbo_YN06, cbo_insure
- **Radio** (1): Radio00

### Combo/Radio Options
- **cbo_YN06** (Combo): - 전체 - | 1=해당 | 2=미해당
- **cbo_insure** (Combo): - 전체 - | T=사용 | F=미사용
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
| 4 | 센터명 | 센터명 |  |
| 5 | 팀명 | 팀명 |  |
| 6 | 사원코드 | 사원코드 |  |
| 7 | 사원명 | 사원명 |  |
| 8 | 직급 | 직급 |  |
| 9 | 계약정보 | 보험사 |  |
| 9 | 보험사 | 보험사 |  |
| 10 | 증권번호 | 증권번호 |  |
| 11 | 보종 | 보종 |  |
| 12 | 보험료 | 보험료 |  |
| 13 | 회차 | 회차 |  |
| 14 | 계약자 | 계약자 |  |
| 15 | 모집인코드 | 모집인코드 |  |
| 16 | 모집인 | 모집인 |  |
| 17 | 재직구분 | 재직구분 |  |
| 18 | 수금인코드 | 수금인코드 |  |
| 19 | 수금인 | 수금인 |  |
| 20 | 계약일자 | 계약일자 |  |
| 21 | 계약상태 | 계약상태 |  |
| 22 | 상품명 | 상품명 |  |
|  |  | CHK |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 센터명 | 센터명 |  |
| 4 | 팀명 | 팀명 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 직급 | 직급 |  |
| 8 | 계약정보 | 보험사 |  |
| 8 | 보험사 | 보험사 |  |
| 9 | 증권번호 | 증권번호 |  |
| 10 | 보종 | 보종 |  |
| 11 | 보험료 | 보험료 |  |
| 12 | 회차 | 회차 |  |
| 13 | 계약자 | 계약자 |  |
| 14 | 모집인코드 | 모집인코드 |  |
| 15 | 모집인 | 모집인 |  |
| 16 | 재직구분 | 재직구분 |  |
| 17 | 수금인코드 | 수금인코드 |  |
| 18 | 수금인 | 수금인 |  |
| 19 | 계약일자 | 계약일자 |  |
| 20 | 계약상태 | 계약상태 |  |
| 21 | 상품명 | 상품명 |  |
|  | 관련사원 | 사업단명 |  |
|  | 사업단 | 사업단명 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_reset00`: **...** → `div_search_btn_reset_onclick`
- `btn_05`: **모집수금상이자 추출** → `div_search_btn_05_onclick`
- `btn_01`: **관심계약등록** → `Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
