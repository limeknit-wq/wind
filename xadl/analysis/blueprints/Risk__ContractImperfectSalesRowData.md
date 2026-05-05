# Risk\ContractImperfectSalesRowData.xfdl

## API Calls (2)

**1. line 93** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 133** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_excel` (4 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 처리일자 | STRING | 256 |
| 불판사유코드 | STRING | 256 |

### `ds_excel_cause` (2 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |
| CD_CODE | STRING | 256 |

### `ds_excel_up` (4 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 처리일자 | STRING | 256 |
| 불판사유코드 | STRING | 256 |

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_input` (11 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 관련사원코드 | STRING | 256 |
| 보종 | STRING | 256 |
| 불판사유코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 매칭여부 | STRING | 256 |

### `ds_list` (28 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 1 |
| 접수번호 | BIGDECIMAL | 20 |
| 처리일자 | STRING | 10 |
| 불판사유코드 | STRING | 10 |
| 사업단명 | STRING | 100 |
| 본부명 | STRING | 100 |
| 지점명 | STRING | 100 |
| 관련사원코드 | STRING | 10 |
| 사원명 | STRING | 100 |
| 입사일 | STRING | 10 |
| 퇴사일 | STRING | 10 |
| 재직구분 | STRING | 10 |
| 증권번호 | STRING | 50 |
| 보험사코드 | STRING | 10 |
| 보종 | STRING | 20 |
| 보종구분 | STRING | 20 |
| 보험료 | BIGDECIMAL | 20 |
| 회차 | INT | 11 |
| 계약자 | STRING | 100 |
| 계약일자 | STRING | 10 |
| 계약상태 | STRING | 100 |
| 상품명 | STRING | 100 |
| 모집인 | STRING | 100 |
| 수금인 | STRING | 100 |
| 매칭여부 | STRING | 1 |
| 비매칭확정 | STRING | 1 |
| 비고 | STRING | 200 |
| 비매칭사유 | STRING | 12 |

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

### Labels (34)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_05`: 15
- `sta_dept`: 조직
- `stc_23`: 5
- `stc_00`: 5
- `sta_collectFP`: 관련임직원
- `stc_01`: 15
- `stc_13`: 20
- `stc_14`: 20
- `stc_03`: 15
- `sta_riceiveDT`: 처리일자
- `stc_04`: 15
- `sta_riceiveDT00`: 불완전판매사유
- `stc_06`: 15
- `sta_collectFP00`: 보험사
- `stc_07`: 15
- `stc_08`: 15
- `sta_collectFP01`: 보종
- `stc_10`: 15
- `sta_collectFP02`: 증권번호
- `stc_11`: 15
- `stc_12`: 15
- `stc_02`: 15
- `stc_16`: 15
- `sta_riceiveDT01`: 매칭여부
- `stc_17`: 15
- `stc_18`: 15
- `stc_40`: 15
- `st_STitle`: 업로드건수
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `stc_16`: 15

### Input Controls (8)
- **Edit** (3): edt_SawonCd, edt_SawonNm, Edit00
- **Combo** (4): cbo_YN02, cbo_insCd, cbo_bojong, cbo_matching
- **Radio** (1): rdo_insGbn

### Combo/Radio Options
- **cbo_bojong** (Combo): - 전체 - | 보장=보장 | 저축=저축 | 종신=종신
- **cbo_matching** (Combo): - 전체 - | Y=매칭 | N=비매칭
- **rdo_insGbn** (Radio): 전체 | L=생보 | N=손보

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 처리일자 | 처리일자 |  |
| 2 | 불완전판매사유 | 불판사유코드 |  |
| 3 | 관련임직원 | 사업단명 |  |
| 3 | 사업단명 | 사업단명 |  |
| 4 | 본부명 | 본부명 |  |
| 5 | 지점명 | 지점명 |  |
| 6 | 사원코드 | 관련사원코드 |  |
| 7 | 사원명 | 사원명 |  |
| 8 |  |  |  |
| 9 | 입사일 | 입사일자 |  |
| 10 | 퇴사일 | 퇴직일자 |  |
| 11 | 재직구분 | 재직구분 |  |
| 12 | 계약정보 | 비매칭사유 |  |
| 12 | 비매칭사유 | 비매칭사유 |  |
| 13 |  | 비매칭확정 |  |
| 14 | 보험사 | 보험사코드 |  |
| 15 | 증권번호 | 증권번호 |  |
| 16 |  |  |  |
| 17 | 보종 | 보종 |  |
| 18 | 보험료 | 보험료 |  |
| 19 | 회차 | 회차 |  |
| 20 | 계약자 | 계약자 |  |
| 21 | 계약일자 | 계약일자 |  |
| 22 | 계약상태 | 계약상태 |  |
| 23 | 상품명 | 상품명 |  |
| 24 | 모집인 | 모집인 |  |
| 25 | 수금인 | 수금인 |  |
| 26 | 비고 | 비고 |  |
|  |  | CHK |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 증권번호 | 증권번호 |  |
| 2 | 처리일자 | 처리일자 |  |
| 3 | 불완전판매사유 | 불판사유코드 |  |
|  | 보험사명 | 보험사코드 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 불완전판매사유 | NM_CODE |  |

**`exGrid03` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 불완전판매사유 | 불판사유코드 |  |
| 2 | 관련임직원 | 사업단명 |  |
| 2 | 사업단명 | 사업단명 |  |
| 3 | 본부명 | 본부명 |  |
| 4 | 지점명 | 지점명 |  |
| 5 | 사원코드 | 관련사원코드 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 입사일 | 입사일자 |  |
| 8 | 퇴사일 | 퇴직일자 |  |
| 9 | 재직구분 | 재직구분 |  |
| 10 | 계약정보 | 보험사코드 |  |
| 10 | 보험사 | 보험사코드 |  |
| 11 | 증권번호 | 증권번호 |  |
| 12 | 보종 | 보종 |  |
| 13 | 보험료 | 보험료 |  |
| 14 | 회차 | 회차 |  |
| 15 | 계약자 | 계약자 |  |
| 16 | 계약일자 | 계약일자 |  |
| 17 | 계약상태 | 계약상태 |  |
| 18 | 상품명 | 상품명 |  |
| 19 | 모집인 | 모집인 |  |
| 20 | 수금인 | 수금인 |  |
| 21 | 비고 | 비고 |  |
|  | 처리일자 | 처리일자 |  |

### Buttons (11)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_03`: **불완전판매관리 엑셀파일 업로드** → `btn_ExcelUP_onclick`
- `btn_04`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
