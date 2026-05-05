# Pay\PayCntrExlUploadSuipFStd.xfdl

## API Calls (5)

**1. line 93** — callback: ``
- args: `"본부코드="+bcCd`
- outDatasets: ds_pattern=ds_output

**2. line 156** — callback: `fn_callback`
- inDatasets: ds_input=ds_input
- outDatasets: ds_CntrData01=ds_output

**3. line 559** — callback: `fn_callback`
- args: `회사코드=mega`
- inDatasets: ds_input=ds_pattern:U

**4. line 663** — callback: `fn_callback`
- args: `"본부코드_CD="+gv_bonbu_code`
- inDatasets: ds_input_d=ds_input_Pay, ds_input_temp=ds_CntrData:U, ds_input_i=ds_input_Pay

**5. line 707** — callback: `fn_callback`
- inDatasets: ds_input=ds_input_Pay

## DTOs (Datasets)

### `ds_CntrData` (40 cols)

| Column | Type | Size |
|---|---|---|
| 적용월 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 센터코드 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 수금사원 | STRING | 256 |
| 수수료직급 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 상품구분 | STRING | 256 |
| 보종 | STRING | 256 |
| 보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 환산2차 | STRING | 256 |
| 환산3차 | STRING | 256 |
| OA환산 | STRING | 256 |
| 이전환산보험료 | STRING | 256 |
| 상품명 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 상태변경일자 | STRING | 256 |
| 종납회차 | STRING | 256 |
| 이전납입회차 | STRING | 256 |
| 지급구분 | STRING | 256 |
| 분급회차 | STRING | 256 |
| 계약자 | STRING | 256 |
| 환수율 | STRING | 256 |
| 수입수수료 | STRING | 256 |
| 지급수수료 | STRING | 256 |
| 환수수수료 | STRING | 256 |
| 수납구분 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 납기 | STRING | 256 |
| 조정환산 | STRING | 256 |
| 효율성적 | STRING | 256 |
| 등록자 | STRING | 256 |
| 시스템일자 | STRING | 256 |

### `ds_CntrData01` (42 cols)

| Column | Type | Size |
|---|---|---|
| 마감일자 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 수금사원 | STRING | 256 |
| 사원명 | STRING | 256 |
| 수수료직급 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 상품구분 | STRING | 256 |
| 보종 | STRING | 256 |
| 보험료 | BIGDECIMAL | 256 |
| 환산보험료 | BIGDECIMAL | 256 |
| 환산2차 | BIGDECIMAL | 256 |
| 환산3차 | BIGDECIMAL | 256 |
| OA환산 | BIGDECIMAL | 256 |
| 조정환산 | BIGDECIMAL | 256 |
| 효율성적 | BIGDECIMAL | 256 |
| 이전환산보험료 | BIGDECIMAL | 256 |
| 상품명 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 상태변경일자 | STRING | 256 |
| 종납회차 | INT | 256 |
| 이전납입회차 | INT | 256 |
| 지급구분 | STRING | 256 |
| 분급회차 | INT | 256 |
| 계약자 | STRING | 256 |
| 환수율 | STRING | 256 |
| 수입수수료 | BIGDECIMAL | 256 |
| 지급수수료 | BIGDECIMAL | 256 |
| 환수수수료 | BIGDECIMAL | 256 |
| 수납구분 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 납기 | STRING | 256 |
| 등록자 | STRING | 256 |
| 시스템일자 | STRING | 256 |
| 검증결과 | STRING | 256 |

### `ds_ExcelData` (50 cols)

| Column | Type | Size |
|---|---|---|
| Column0 | STRING | 256 |
| Column1 | STRING | 256 |
| Column2 | STRING | 256 |
| Column3 | STRING | 256 |
| Column4 | STRING | 256 |
| Column5 | STRING | 256 |
| Column6 | STRING | 256 |
| Column7 | STRING | 256 |
| Column8 | STRING | 256 |
| Column9 | STRING | 256 |
| Column10 | STRING | 256 |
| Column11 | STRING | 256 |
| Column12 | STRING | 256 |
| Column13 | STRING | 256 |
| Column14 | STRING | 256 |
| Column15 | STRING | 256 |
| Column16 | STRING | 256 |
| Column17 | STRING | 256 |
| Column18 | STRING | 256 |
| Column19 | STRING | 256 |
| Column20 | STRING | 256 |
| Column21 | STRING | 256 |
| Column22 | STRING | 256 |
| Column23 | STRING | 256 |
| Column24 | STRING | 256 |
| Column25 | STRING | 256 |
| Column26 | STRING | 256 |
| Column27 | STRING | 256 |
| Column28 | STRING | 256 |
| Column29 | STRING | 256 |
| Column30 | STRING | 256 |
| Column31 | STRING | 256 |
| Column32 | STRING | 256 |
| Column33 | STRING | 256 |
| Column34 | STRING | 256 |
| Column35 | STRING | 256 |
| Column36 | STRING | 256 |
| Column37 | STRING | 256 |
| Column38 | STRING | 256 |
| Column39 | STRING | 256 |
| Column40 | STRING | 256 |
| Column41 | STRING | 256 |
| Column42 | STRING | 256 |
| Column43 | STRING | 256 |
| Column44 | STRING | 256 |
| Column45 | STRING | 256 |
| Column46 | STRING | 256 |
| Column47 | STRING | 256 |
| Column48 | STRING | 256 |
| Column49 | STRING | 256 |

### `ds_InCat` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_ItmKnd` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_gds_UserInfo` (13 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 100 |
| 사원명 | STRING | 100 |
| 권한 | STRING | 100 |
| 본부코드 | STRING | 100 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 100 |
| 지사명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 100 |
| 팀코드 | STRING | 256 |
| 팀명 | STRING | 100 |
| 버전 | STRING | 100 |
| 디비 | STRING | 256 |

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| gbn | STRING | 256 |
| 마감일자 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 검증결과 | STRING | 256 |

### `ds_input_Pay` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 마감일자 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 기자료삭제 | STRING | 256 |

### `ds_insureCode` (16 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 10 |
| CD_CODE | STRING | 10 |
| NM_CODE | STRING | 40 |
| NM_REMARK | STRING | 200 |
| NO_SORT | INT | 11 |
| STR_RELATION1 | STRING | 60 |
| STR_RELATION2 | STRING | 60 |
| STR_RELATION3 | STRING | 60 |
| STR_RELATION4 | STRING | 60 |
| STR_RELATION5 | STRING | 60 |
| STR_RELATION6 | STRING | 60 |
| STR_RELATION7 | STRING | 60 |
| NUM_RELATION1 | BIGDECIMAL | 20 |
| NUM_RELATION2 | BIGDECIMAL | 20 |
| NUM_RELATION3 | BIGDECIMAL | 20 |
| NUM_RELATION4 | BIGDECIMAL | 20 |

### `ds_pattern` (7 cols)

| Column | Type | Size |
|---|---|---|
| 본부코드 | STRING | 256 |
| 항목명 | STRING | 256 |
| 엑셀 | STRING | 256 |
| 수수료 | STRING | 256 |
| 엑셀항목명 | STRING | 256 |
| 작업자 | STRING | 256 |
| 최종작업일 | STRING | 256 |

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

### Labels (20)
- `Static02`: 선택
- `stat_FNm`: stat_FNm
- `Static15`: Excel File
- `Static09`: 건(엑셀)
- `strTotCnt`: 0
- `Static02`: 추출패턴
- `Static02`: 수수료 계약 데이터
- `Static00`: ↓↓↓ 엑셀 항목에서 수수료 정의에 필요한 항목 추출 ↓↓↓
- `Static06`: 건 추출
- `edt_RowCnt`: 0
- `Static04`: 마감일자
- `Static18`: 사업단
- `Static04`: 업적마감월
- `Static06`: 사원
- `Static10`: 증권번호
- `Static02`: 수수료 계약 데이터
- `st_cnt`: 조회건수 : 0 건
- `Static18`: 사업단
- `Static06`: 보험사
- `Static00`: 검증결과

### Input Controls (15)
- **Edit** (8): edt_bonbu, edt_EmpCode, edt_EmpName, certNo, edt_bonbu, edt_drag, Edit00, Edit03
- **Combo** (2): cb_insure, cb_VerifGbn
- **Radio** (2): rdo_chooice, Radio00
- **CheckBox** (1): cb_add
- **Calendar** (2): edate, edate

### Combo/Radio Options
- **cb_VerifGbn** (Combo): 00=전체 | 01=정상 | 05=오류(규정없음전체) | 10=보험사, 사원지급율 규정없음 | 20=보험사 규정없음 | 30=사원지급율 규정없음
- **rdo_chooice** (Radio): 01=신규 | 02=추가
- **Radio00** (Radio): 전체 | L=생보 | N=손보

### Grid Columns

**`grid_Excel` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 |  | Column1 |  |
| 2 |  | Column2 |  |
| 3 |  | Column3 |  |
| 4 |  | Column4 |  |
| 5 |  | Column5 |  |
| 6 |  | Column6 |  |
| 7 |  | Column7 |  |
| 8 |  | Column8 |  |
| 9 |  | Column9 |  |
| 10 |  | Column10 |  |
| 11 |  | Column11 |  |
| 12 |  | Column12 |  |
| 13 |  | Column13 |  |
| 14 |  | Column14 |  |
| 15 |  | Column15 |  |
| 16 |  | Column16 |  |
| 17 |  | Column17 |  |
| 18 |  | Column18 |  |
| 19 |  | Column19 |  |
| 20 |  | Column20 |  |
| 21 |  | Column21 |  |
| 22 |  | Column22 |  |
| 23 |  | Column23 |  |
| 24 |  | Column24 |  |
| 25 |  | Column25 |  |
| 26 |  | Column26 |  |
| 27 |  | Column27 |  |
| 28 |  | Column28 |  |
| 29 |  | Column29 |  |
| 30 |  | Column30 |  |
| 31 |  | Column31 |  |
| 32 |  | Column32 |  |
| 33 |  | Column33 |  |
| 34 |  | Column34 |  |
| 35 |  | Column35 |  |
| 36 |  | Column36 |  |
| 37 |  | Column37 |  |
| 38 |  | Column38 |  |
| 39 |  | Column39 |  |
| 40 |  | Column40 |  |
| 41 |  | Column41 |  |
| 42 |  | Column42 |  |
| 43 |  | Column43 |  |
| 44 |  | Column44 |  |
| 45 |  | Column45 |  |
| 46 |  | Column46 |  |
| 47 |  | Column47 |  |
| 48 |  | Column48 |  |
| 49 |  | Column49 |  |
| 50 |  | Column50 |  |
|  |  | Column0 |  |

**`Grid03` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 엑셀항목명 | 엑셀항목명 |  |
| 2 | 엑셀 | 엑셀 |  |
| 3 | 수수료 | 수수료 |  |
| 4 | 작업자 | 작업자 |  |
| 5 | 최종작업일 | 최종작업일 |  |
|  | 항목명 | 항목명 |  |

**`grd_CntrExlData` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단명 | 마감일자 |  |
| 1 | 마감일자 | 마감일자 |  |
| 2 | 본부명 | 본부명 |  |
| 2 | 사업부명 | 본부명 |  |
| 3 | 지점명 | 지사명 |  |
| 3 | 본부명 | 지사명 |  |
| 4 | 센터명 | 지점명 |  |
| 4 | 지점명 | 지점명 |  |
| 5 | 팀명 | 센터명 |  |
| 5 | 센터(팀)명 | 센터명 |  |
| 6 | 수금사원코드 | 팀명 |  |
| 6 | 팀명 | 팀명 |  |
| 7 | 수수료직급 | 수금사원 |  |
| 7 | 수금사원코드 | 수금사원 |  |
| 8 | 계약일자 | 사원명 |  |
| 8 | 수금사원명 | 사원명 |  |
| 9 | 보험사명 | 수수료직급 |  |
| 9 | 수수료직급 | 수수료직급 |  |
| 10 | 증권번호 | 계약일자 |  |
| 10 | 계약일자 | 계약일자 |  |
| 11 | 상품구분 | 보험사명 |  |
| 11 | 보험사명 | 보험사명 |  |
| 12 | 보종 | 증권번호 |  |
| 12 | 증권번호 | 증권번호 |  |
| 13 | 보험료 | 상품구분 |  |
| 13 | 상품구분 | 상품구분 |  |
| 14 | 환산보험료 | 보종 |  |
| 14 | 보종 | 보종 |  |
| 15 | 환산2차 | 보험료 |  |
| 15 | 보험료 | 보험료 |  |
| 16 | 환산3차 | 환산보험료 |  |
| 16 | 환산보험료 | 환산보험료 |  |
| 17 | OA환산 | 환산2차 |  |
| 17 | 환산2차 | 환산2차 |  |
| 18 | 이전환산보험료 | 환산3차 |  |
| 18 | 환산3차 | 환산3차 |  |
| 19 | 상품명 | OA환산 |  |
| 19 | OA환산 | OA환산 |  |
| 20 | 납입방법 | 조정환산 |  |
| 20 | 조정환산 | 조정환산 |  |
| 21 | 납입기간 | 이전환산보험료 |  |
| 21 | 이전환산보험료 | 이전환산보험료 |  |
| 22 | 계약상태 | 상품명 |  |
| 22 | 상품명 | 상품명 |  |
| 23 | 상태변경일자 | 납입방법 |  |
| 23 | 납입방법 | 납입방법 |  |
| 24 | 종납회차 | 납입기간 |  |
| 24 | 납입기간 | 납입기간 |  |
| 25 | 이전납입회차 | 계약상태 |  |
| 25 | 계약상태 | 계약상태 |  |
| 26 | 지급구분 | 상태변경일자 |  |
| 26 | 상태변경일자 | 상태변경일자 |  |
| 27 | 분급회차 | 종납회차 |  |
| 27 | 종납회차 | 종납회차 |  |
| 28 | 계약자 | 이전납입회차 |  |
| 28 | 이전납입회차 | 이전납입회차 |  |
| 29 | 환수율 | 지급구분 |  |
| 29 | 지급구분 | 지급구분 |  |
| 30 | 수입수수료 | 분급회차 |  |
| 30 | 분급회차 | 분급회차 |  |
| 31 | 지급수수료 | 계약자 |  |
| 31 | 계약자 | 계약자 |  |
| 32 | 환수수수료 | 환수율 |  |
| 32 | 환수율 | 환수율 |  |
| 33 | 수납구분 | 수입수수료 |  |
| 33 | 수입수수료 | 수입수수료 |  |
| 34 | 계약구분 | 지급수수료 |  |
| 34 | 지급수수료 | 지급수수료 |  |
| 35 | 납기 | 환수수수료 |  |
| 35 | 환수수수료 | 환수수수료 |  |
| 36 | 조정환산 | 수납구분 |  |
| 36 | 수납구분 | 수납구분 |  |
| 37 | 등록자 | 계약구분 |  |
| 37 | 계약구분 | 계약구분 |  |
| 38 | 시스템일자 | 납기 |  |
| 38 | 납기 | 납기 |  |
|  | 마감일자 | 검증결과 |  |
|  | 검증결과 | 검증결과 |  |

**`grd_ExlStyle` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 |  |  |
| 2 | 수수료직급 |  |  |
| 3 | 계약일자 |  |  |
| 4 | 보험사 |  |  |
| 5 | 증권번호 |  |  |
| 6 | 보종 |  |  |
| 7 | 보험료 |  |  |
| 8 | 환산보험료 |  |  |
| 9 | 환산2차 |  |  |
| 10 | 환산3차 |  |  |
| 11 | 효율성적 |  |  |
| 12 | 상품명 |  |  |
| 13 | 납입방법 |  |  |
| 14 | 납입기간 |  |  |
| 15 | 계약상태 |  |  |
| 16 | 상태변경일자 |  |  |
| 17 | 종납회차 |  |  |
| 18 | 지급구분 |  |  |
| 19 | 분급회차 |  |  |
| 20 | 수입수수료 |  |  |
|  | 사원코드 |  |  |

**`grd_InCat` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 명칭 | 명칭 |  |
| 1 | 명칭 | 명칭 |  |
|  | 코드 | 코드 |  |
|  | 코드 | 코드 |  |

**`grd_ItmKnd` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 명칭 | 명칭 |  |
| 1 | 명칭 | 명칭 |  |
|  | 코드 | 코드 |  |
|  | 코드 | 코드 |  |

### Buttons (11)
- `btn_dwnExcel00`: **표준양식다운로드** → `btn_dwnExcel_onclick`
- `btn_new`: **..** → `btn_new_onclick`
- `btn_ExlUp`: **  엑셀 파일** → `btn_ExlUp_onclick`
- `btn_extract`: ** 패턴 추출** → `fnc_getPattern`
- `btn_extractAll`: **일괄패턴추출** → `Div01_btn_extractAll_onclick`
- `Button01`: **불필요 라인 제거** → `Div01_Button01_onclick`
- `pattern_save`: ** 추출 패턴 저장** → `pattern_save_onclick`
- `btn_delPatRow`: **행삭제** → `Div00_btn_delPatRow_onclick`
- `btn_save`: **추출 수수료 데이터 저장** → `btn_save_onclick`
- `btn_clearEmp`: **..** → `tab_ruleKnd_tpg_tpg1_btn_clearEmp_onclick`
- `btn_ContVerif`: ** [계약검증]** → `Tab00_tabpage2_Div03_btn_ContVerif_onclick`

## Validations (11)

- **[business]** `ds_ExcelData.rowcount == 0` → 엑셀파일을 먼저 불러오세요.
- **[business]** `ds_pattern.rowcount == 0` → 등록된 추출 패턴이 없습니다!
- **[business]** `e.cell == 0` → [확인] 항목에는 데이터를 Drag&Drop을 할 수 없습니다.!
- **[business]** `ds_CntrData.rowcount == 0` → 저장할 데이터가 없습니다!
- **[business]** `result == false` → 추출 후 저장하세요!
- **[range]** `nErrorCode < 0` → 데이터 처리에 오류가 발생 하였습니다.![
- **[range]** `nErrorCode < 0` → 수수료 데이터 저장이 완료 되었습니다!
- **[range]** `ds_CntrData01.rowcount > 0` → 데이터 조회가 완료 되었습니다.!
- **[range]** `ds_CntrData01.rowcount > 0` → 데이터가 존재 하지 않습니다.!
- **[range]** `ds_CntrData01.rowcount > 0` → 수입추출 패턴 저장 완료!!!
- **[range]** `ds_CntrData01.rowcount > 0` → [계약검증]이 완료 되었습니다!
