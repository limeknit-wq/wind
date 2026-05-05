# Risk\VOCHistoryPgm_NEW.xfdl

## API Calls (3)

**1. line 173** — callback: `fn_afterSearch`
- args: `"tabindex="+sTabIndex`
- inDatasets: ds_input=ds_input
- outDatasets: dsNm+"=ds_output"

**2. line 230** — callback: `fn_afterSave`
- inDatasets: ds_input="+dsNm+":U

**3. line 298** — callback: `fn_afterSave`
- args: `"매칭구분="+matchGbn`
- inDatasets: ds_input="+dsNm+":U

## DTOs (Datasets)

### `ds_excel` (11 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 접수일 | STRING | 256 |
| 민원구분 | STRING | 256 |
| 민원유형_대분류 | STRING | 256 |
| 민원유형_소분류 | STRING | 256 |
| 민원유형_상세사유 | STRING | 256 |
| 민원인 | STRING | 256 |
| 요청내용 | STRING | 256 |
| 처리결과 | STRING | 256 |
| 종결일자 | STRING | 256 |

### `ds_excel_up` (11 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 접수일 | STRING | 256 |
| 민원구분 | STRING | 256 |
| 민원유형_대분류 | STRING | 256 |
| 민원유형_소분류 | STRING | 256 |
| 민원유형_상세사유 | STRING | 256 |
| 민원인 | STRING | 256 |
| 요청내용 | STRING | 256 |
| 처리결과 | STRING | 256 |
| 종결일자 | STRING | 256 |

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_input` (13 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 민원인 | STRING | 256 |
| 사원명 | STRING | 256 |
| 관련사원코드 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 접수처 | STRING | 256 |
| 처리결과 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 민원구분 | STRING | 256 |
| 민원유형_대분류 | STRING | 256 |
| 민원유형_소분류 | STRING | 256 |
| 요청내용 | STRING | 256 |

### `ds_list` (26 cols)

| Column | Type | Size |
|---|---|---|
| 접수번호 | STRING | 256 |
| 접수일 | STRING | 256 |
| 민원구분 | STRING | 256 |
| 민원유형_대분류 | STRING | 256 |
| 민원유형_소분류 | STRING | 256 |
| 민원유형_상세사유 | STRING | 256 |
| 민원인 | STRING | 256 |
| 요청내용 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 관련사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 처리결과 | STRING | 256 |
| 종결일자 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보종 | STRING | 256 |
| 보험료 | STRING | 256 |
| 회차 | STRING | 256 |
| 계약자 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 상품명 | STRING | 256 |
| 모집인 | STRING | 256 |
| 수금인 | STRING | 256 |

### `ds_list2` (26 cols)

| Column | Type | Size |
|---|---|---|
| 접수번호 | STRING | 256 |
| 접수일 | STRING | 256 |
| 민원구분 | STRING | 256 |
| 민원유형_대분류 | STRING | 256 |
| 민원유형_소분류 | STRING | 256 |
| 민원유형_상세사유 | STRING | 256 |
| 민원인 | STRING | 256 |
| 요청내용 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 관련사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 처리결과 | STRING | 256 |
| 종결일자 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보종 | STRING | 256 |
| 보험료 | STRING | 256 |
| 회차 | STRING | 256 |
| 계약자 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 상품명 | STRING | 256 |
| 모집인 | STRING | 256 |
| 수금인 | STRING | 256 |

### `ds_list2_match` (26 cols)

| Column | Type | Size |
|---|---|---|
| 접수번호 | STRING | 256 |
| 접수일 | STRING | 256 |
| 민원구분 | STRING | 256 |
| 민원유형_대분류 | STRING | 256 |
| 민원유형_소분류 | STRING | 256 |
| 민원유형_상세사유 | STRING | 256 |
| 민원인 | STRING | 256 |
| 요청내용 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 관련사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 처리결과 | STRING | 256 |
| 종결일자 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보종 | STRING | 256 |
| 보험료 | STRING | 256 |
| 회차 | STRING | 256 |
| 계약자 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 상품명 | STRING | 256 |
| 모집인 | STRING | 256 |
| 수금인 | STRING | 256 |

### `ds_reason` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `innerdataset` (12 cols)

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

## UI Components

### Labels (41)
- `stc_23`: 5
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 민원현황
- `stc_40`: 15
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_FP`: 관련임직원
- `stc_05`: 15
- `stc_08`: 15
- `stc_10`: 15
- `sta_riceiveDT`: 접수일자
- `stc_01`: 15
- `stc_03`: 20
- `stc_06`: 10
- `stc_07`: 20
- `stc_11`: 5
- `sta_dept00`: 민원인
- `stc_04`: 15
- `sta_state00`: 접수처
- `sta_state01`: 처리결과
- `sta_state02`: 증권번호
- `stc_02`: 15
- `sta_state03`: 민원구분
- `stc_12`: 15
- `stc_13`: 15
- `stc_14`: 15
- `sta_state04`: 민원유형
- `stc_15`: 15
- `stc_16`: 20
- `sta_state05`: 요청내용
- `stc_17`: 15
- `stc_18`: 5
- `stc_15`: 10
- `stc_00`: 15
- `stc_01`: 15
- `stc_02`: 15
- `stc_03`: 15
- _... and 1 more_

### Input Controls (10)
- **Edit** (4): Edit00, edt_SawonCd, edt_SawonNm, Edit01
- **Combo** (6): cbo_YN02, cbo_YN03, cbo_YN04, cbo_YN00, cbo_YN01, cbo_YN05

### UI ↔ Dataset Bindings (2)
- `div_search.edt_SawonCd.value` ↔ `ds_input.관련사원코드`
- `div_search.edt_SawonNm.value` ↔ `ds_input.사원명`

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 증권번호 | 증권번호 |  |
| 2 | 접수일 | 접수일 |  |
| 3 | 민원구분 | 민원구분 |  |
| 4 | 민원유형_대분류 | 민원유형_대분류 |  |
| 5 | 민원유형_소분류 | 민원유형_소분류 |  |
| 6 | 민원유형_상세사유 | 민원유형_상세사유 |  |
| 7 | 민원인 | 민원인 |  |
| 8 | 요청내용 | 요청내용 |  |
| 9 | 처리결과 | 처리결과 |  |
| 10 | 종결일자 | 종결일자 |  |
|  | 보험사코드 | 보험사코드 |  |

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 코드명 | NM_CODE |  |
|  | 코드 | CD_CODE |  |

**`Grid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 코드명 | NM_CODE |  |
|  | 코드 | CD_CODE |  |

**`Grid03` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 코드명 | NM_CODE |  |
|  | 코드 | CD_CODE |  |

**`Grid04` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 코드명 | NM_CODE |  |
|  | 코드 | CD_CODE |  |

**`Grid05` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 코드명 | NM_CODE |  |
|  | 코드 | CD_CODE |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 접수일 | 민원구분 |  |
| 1 | 비매칭 사유 | 민원구분 |  |
| 1 | 민원구분 | 민원구분 |  |
| 2 | 민원구분 | 민원유형_대분류 |  |
| 2 | 접수일 | 민원유형_대분류 |  |
| 2 | 민원유형 | 민원유형_대분류 |  |
| 2 | 대분류 | 민원유형_대분류 |  |
| 3 | 민원유형 | 민원유형_소분류 |  |
| 3 | 대분류 | 민원유형_소분류 |  |
| 3 | 민원구분 | 민원유형_소분류 |  |
| 3 | 소분류 | 민원유형_소분류 |  |
| 4 | 소분류 | 민원유형_상세사유 |  |
| 4 | 민원유형 | 민원유형_상세사유 |  |
| 4 | 대분류 | 민원유형_상세사유 |  |
| 4 | 상세사유 | 민원유형_상세사유 |  |
| 5 | 상세사유 | 민원인 |  |
| 5 | 소분류 | 민원인 |  |
| 5 | 민원인 | 민원인 |  |
| 6 | 민원인 | 요청내용 |  |
| 6 | 상세사유 | 요청내용 |  |
| 6 | 요청내용 | 요청내용 |  |
| 7 | 요청내용 | 사업단명 |  |
| 7 | 민원인 | 사업단명 |  |
| 7 | 관련임직원 | 사업단명 |  |
| 7 | 사업단명 | 사업단명 |  |
| 8 | 관련임직원 | 본부명 |  |
| 8 | 사업단명 | 본부명 |  |
| 8 | 요청내용 | 본부명 |  |
| 8 | 본부명 | 본부명 |  |
| 9 | 본부명 | 지점명 |  |
| 9 | 관련임직원 | 지점명 |  |
| 9 | 사업단명 | 지점명 |  |
| 9 | 지점명 | 지점명 |  |
| 10 | 지점명 | 관련사원코드 |  |
| 10 | 본부명 | 관련사원코드 |  |
| 10 | 사원코드 | 관련사원코드 |  |
| 11 | 사원코드 | 사원명 |  |
| 11 | 지점명 | 사원명 |  |
| 11 | 사원명 | 사원명 |  |
| 12 | 사원명 | 처리결과 |  |
| 12 | 사원코드 | 처리결과 |  |
| 12 | 처리결과 | 처리결과 |  |
| 13 | 사원명 | 종결일자 |  |
| 13 | 종결일자 | 종결일자 |  |
| 14 | 처리결과 | 보험사명 |  |
| 14 | 계약정보 | 보험사명 |  |
| 14 | 보험사 | 보험사명 |  |
| 15 | 종결일자 | 증권번호 |  |
| 15 | 처리결과 | 증권번호 |  |
| 15 | 증권번호 | 증권번호 |  |
| 16 | 계약정보 | 보종 |  |
| 16 | 보험사 | 보종 |  |
| 16 | 종결일자 | 보종 |  |
| 16 | 보종 | 보종 |  |
| 17 | 증권번호 | 보험료 |  |
| 17 | 계약정보 | 보험료 |  |
| 17 | 보험사 | 보험료 |  |
| 17 | 보험료 | 보험료 |  |
| 18 | 보종 | 회차 |  |
| 18 | 증권번호 | 회차 |  |
| 18 | 회차 | 회차 |  |
| 19 | 보험료 | 계약자 |  |
| 19 |  | 계약자 |  |
| 19 | 계약자 | 계약자 |  |
| 20 | 회차 | 계약일자 |  |
| 20 | 보종 | 계약일자 |  |
| 20 | 계약일자 | 계약일자 |  |
| 21 | 계약자 | 계약상태 |  |
| 21 | 보험료 | 계약상태 |  |
| 21 | 계약상태 | 계약상태 |  |
| 22 | 계약일자 | 상품명 |  |
| 22 | 회차 | 상품명 |  |
| 22 | 상품명 | 상품명 |  |
| 23 | 계약상태 | 모집인 |  |
| 23 | 계약자 | 모집인 |  |
| 23 | 모집인 | 모집인 |  |
| 24 | 상품명 | 수금인 |  |
| 24 | 계약일자 | 수금인 |  |
| 24 | 수금인 | 수금인 |  |
| 25 | 모집인 | 계약상태 |  |
| 25 | 계약상태 | 계약상태 |  |
| 26 | 수금인 | 상품명 |  |
| 26 | 상품명 | 상품명 |  |
| 27 | 모집인 | 모집인 |  |
| 28 | 수금인 | 수금인 |  |
|  |  | 접수일 |  |
|  |  | 접수일 |  |
|  | 접수일 | 접수일 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 민원구분 | 민원구분 |  |
| 2 | 민원유형 | 민원유형_대분류 |  |
| 2 | 대분류 | 민원유형_대분류 |  |
| 3 | 소분류 | 민원유형_소분류 |  |
| 4 | 상세사유 | 민원유형_상세사유 |  |
| 5 | 민원인 | 민원인 |  |
| 6 | 요청내용 | 요청내용 |  |
| 7 | 관련임직원 | 사업단명 |  |
| 7 | 사업단명 | 사업단명 |  |
| 8 | 본부명 | 본부명 |  |
| 9 | 지점명 | 지점명 |  |
| 10 | 사원코드 | 관련사원코드 |  |
| 11 | 사원명 | 사원명 |  |
| 12 | 처리결과 | 처리결과 |  |
| 13 | 종결일자 | 종결일자 |  |
| 14 | 계약정보 | 보험사명 |  |
| 14 | 보험사 | 보험사명 |  |
| 15 | 증권번호 | 증권번호 |  |
| 16 | 보종 | 보종 |  |
| 17 | 보험료 | 보험료 |  |
| 18 | 회차 | 회차 |  |
| 19 | 계약자 | 계약자 |  |
| 20 | 계약일자 | 계약일자 |  |
| 21 | 계약상태 | 계약상태 |  |
| 22 | 상품명 | 상품명 |  |
| 23 | 모집인 | 모집인 |  |
| 24 | 수금인 | 수금인 |  |
|  | 접수일 | 접수일 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 민원구분 | 민원구분 |  |
| 2 | 민원유형 | 민원유형_대분류 |  |
| 2 | 대분류 | 민원유형_대분류 |  |
| 3 | 소분류 | 민원유형_소분류 |  |
| 4 | 상세사유 | 민원유형_상세사유 |  |
| 5 | 민원인 | 민원인 |  |
| 6 | 요청내용 | 요청내용 |  |
| 7 | 관련임직원 | 사업단명 |  |
| 7 | 사업단명 | 사업단명 |  |
| 8 | 본부명 | 본부명 |  |
| 9 | 지점명 | 지점명 |  |
| 10 | 사원코드 | 관련사원코드 |  |
| 11 | 사원명 | 사원명 |  |
| 12 | 처리결과 | 처리결과 |  |
| 13 | 종결일자 | 종결일자 |  |
| 14 | 계약정보 | 보험사명 |  |
| 14 | 보험사 | 보험사명 |  |
| 15 | 증권번호 | 증권번호 |  |
| 16 | 보종 | 보종 |  |
| 17 | 보험료 | 보험료 |  |
| 18 | 회차 | 회차 |  |
| 19 | 계약자 | 계약자 |  |
| 20 | 계약일자 | 계약일자 |  |
| 21 | 계약상태 | 계약상태 |  |
| 22 | 상품명 | 상품명 |  |
| 23 | 모집인 | 모집인 |  |
| 24 | 수금인 | 수금인 |  |
|  | 접수일 | 접수일 |  |

### Buttons (16)
- `btn_05`: **매칭** → `Tab00_tabpage2_btn_05_onclick`
- `btn_06`: **비매칭 확정** → `Tab00_tabpage2_btn_05_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_03`: **VOC민원관리 엑셀파일 업로드** → `btn_ExcelUP_onclick`
- `btn_04`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_ExcelFormDown`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_ExcelSave`: **보험사민원 엑셀자료 저장** → `btn_ExcelSave_onclick`
- `btn_ExcelUP`: **보험사민원 엑셀자료 업로드** → `btn_ExcelUP_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[business]** `choice_count == 0` → 처리할 데이터가 선택되지 않았습니다.
- **[business]** `Tab00.tabindex == 0` → 민원현황 탭에서 엑셀 업로드가 가능합니다.
