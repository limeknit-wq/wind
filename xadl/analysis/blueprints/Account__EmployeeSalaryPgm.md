# Account\EmployeeSalaryPgm.xfdl

## API Calls (2)

**1. line 76** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list_copy=ds_output

**2. line 113** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list_copy:U

## DTOs (Datasets)

### `ds_excel` (15 cols)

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

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 조회구분 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 지급년월 | STRING | 256 |
| 회차 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_list_copy` (46 cols)

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 6 |
| 회차 | INT | 11 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 직급 | STRING | 50 |
| 입사일 | STRING | 8 |
| 퇴사일 | STRING | 8 |
| 부서 | STRING | 10 |
| 기본급 | BIGDECIMAL | 20 |
| 법정수당 | BIGDECIMAL | 20 |
| 중식대 | BIGDECIMAL | 20 |
| 교통비 | BIGDECIMAL | 20 |
| 교통비_과 | BIGDECIMAL | 20 |
| 연차휴가미사용수당 | BIGDECIMAL | 20 |
| 성과급 | BIGDECIMAL | 20 |
| 유류대_비 | BIGDECIMAL | 20 |
| 통신비 | BIGDECIMAL | 20 |
| 소급액 | BIGDECIMAL | 20 |
| 기타지급1 | BIGDECIMAL | 20 |
| 기타지급2 | BIGDECIMAL | 20 |
| 기타지급3 | BIGDECIMAL | 20 |
| 기타지급4 | BIGDECIMAL | 20 |
| 기본지급합계 | BIGDECIMAL | 20 |
| 국민연금 | BIGDECIMAL | 20 |
| 건강보험 | BIGDECIMAL | 20 |
| 고용보험 | BIGDECIMAL | 20 |
| 장기요양보험료 | BIGDECIMAL | 20 |
| 소득세 | BIGDECIMAL | 20 |
| 지방소득세 | BIGDECIMAL | 20 |
| 건강보험료정산 | BIGDECIMAL | 20 |
| 연말정산소득세 | BIGDECIMAL | 20 |
| 연말정산주민세 | BIGDECIMAL | 20 |
| 연금보험료정산 | BIGDECIMAL | 20 |
| 장기요양보험정산 | BIGDECIMAL | 20 |
| 공제합계 | BIGDECIMAL | 20 |
| 건강환급금이자 | BIGDECIMAL | 20 |
| 기타공제1 | BIGDECIMAL | 20 |
| 기타공제2 | BIGDECIMAL | 20 |
| 기타공제3 | BIGDECIMAL | 20 |
| 기타공제4 | BIGDECIMAL | 20 |
| 차인지급액 | BIGDECIMAL | 20 |
| 비고 | STRING | 100 |
| 상세보기 | STRING | 1 |
| 계좌번호 | STRING | 30 |
| 은행코드 | STRING | 10 |
| 예금주 | STRING | 50 |

### `ds_sample` (15 cols)

| Column | Type | Size |
|---|---|---|
| Column0 | STRING | 10 |
| Column1 | STRING | 40 |
| Column2 | STRING | 50 |
| Column3 | STRING | 8 |
| Column4 | STRING | 8 |
| Column5 | STRING | 10 |
| Column6 | STRING | 20 |
| Column7 | STRING | 20 |
| Column8 | STRING | 20 |
| Column9 | STRING | 20 |
| Column10 | STRING | 20 |
| Column11 | STRING | 20 |
| Column12 | STRING | 20 |
| Column13 | STRING | 20 |
| Column14 | STRING | 20 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (24)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority`: 지급년월
- `sta_cdAuthority00`: 회차
- `stc_01`: 15
- `stc_02`: 15
- `stc_23`: 5
- `sta_cdAuthority01`: 조직
- `stc_03`: 15
- `stc_04`: 20
- `sta_FP00`: 사번
- `stc_05`: 15
- `stc_06`: 15
- `stc_40`: 10
- `st_STitle`: 내근 급여 UPLOAD 내역
- `stc_00`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `Static00`: ※ 업로드 하기전 "지급년월"과 "회차"를 선택해주세요.
- `stc_02`: 15
- `st_STitle00`: 비고(일괄입력)
- `stc_05`: 15
- `stc_01`: 15

### Input Controls (4)
- **Edit** (3): edt_FPcd, edt_FPnm, Edit00
- **Radio** (1): Radio00

### Combo/Radio Options
- **Radio00** (Radio): 전체 | 1=1 | 2=2 | 3=3

### UI ↔ Dataset Bindings (3)
- `div_search.edt_FPcd.value` ↔ `ds_input.사원코드`
- `div_search.edt_FPnm.value` ↔ `ds_input.사원명`
- `Edit00.value` ↔ `ds_list_copy.비고`

### Grid Columns

**`grd_list00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | Column1 |  |
| 1 | 직급 | Column1 |  |
| 1 | 부서 | Column1 |  |
| 2 | 기본급여및수당 | Column2 |  |
| 2 | 기본급 | Column2 |  |
| 2 | 유류대(비) | Column2 |  |
| 2 |  | Column2 |  |
| 3 | 법정수당 | Column3 |  |
| 3 | 통신비 | Column3 |  |
| 3 |  | Column3 |  |
| 4 | 중식대 | Column4 |  |
| 4 | 소급액 | Column4 |  |
| 4 |  | Column4 |  |
| 5 | 교통비 | Column5 |  |
| 5 | 기타지급1 | Column5 |  |
| 5 |  | Column5 |  |
| 6 | 교통비(과) | Column6 |  |
| 6 | 기타지급2 | Column6 |  |
| 6 |  | Column6 |  |
| 7 | 연차휴가미사용수당 | Column7 |  |
| 7 | 기타지급3 | Column7 |  |
| 7 |  | Column7 |  |
| 8 | 성과급 | Column8 |  |
| 8 | 기타지급4 | Column8 |  |
| 8 | 지급합계 | Column8 |  |
| 9 | 공제및차인지급액 | Column9 |  |
| 9 | 국민연금 | Column9 |  |
| 9 | 건강보험료정산 | Column9 |  |
| 9 | 건강환급금이자 | Column9 |  |
| 10 | 건강보험 | Column10 |  |
| 10 | 연말정산소득세 | Column10 |  |
| 10 | 기타공제1 | Column10 |  |
| 11 | 고용보험 | Column11 |  |
| 11 | 연말정산주민세 | Column11 |  |
| 11 | 기타공제2 | Column11 |  |
| 12 | 장기요양보험료 | Column12 |  |
| 12 | 연금보험료정산 | Column12 |  |
| 12 | 기타공제3 | Column12 |  |
| 13 | 소득세 | Column13 |  |
| 13 | 장기요양보험정산 | Column13 |  |
| 13 | 기타공제4 | Column13 |  |
| 14 | 지방소득세 | Column14 |  |
| 14 | 공제합계 | Column14 |  |
| 14 | 차인지급액 | Column14 |  |
|  | 인적사항 | Column0 |  |
|  | 사원코드 | Column0 |  |
|  | 입사일 | Column0 |  |
|  | 퇴사일 | Column0 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 회차 | 회차 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 직급 | 직급 |  |
| 5 | 입사일 | 입사일 |  |
| 6 | 퇴사일 | 퇴사일 |  |
| 7 | 부서 | 부서 |  |
| 8 | 계좌번호 | 계좌번호 |  |
| 9 | 은행명 | 은행코드 |  |
| 10 | 예금주 | 예금주 |  |
| 11 | 기본급 | 기본급 |  |
| 12 | 법정수당 | 법정수당 |  |
| 13 | 중식대 | 중식대 |  |
| 14 | 교통비 | 교통비 |  |
| 15 | 교통비_과 | 교통비_과 |  |
| 16 | 연차휴가
 미사용수당 | 연차휴가미사용수당 |  |
| 17 | 성과급 | 성과급 |  |
| 18 | 유류대(비) | 유류대_비 |  |
| 19 | 통신비 | 통신비 |  |
| 20 | 소급액 | 소급액 |  |
| 21 | 기타지급1 | 기타지급1 |  |
| 22 | 기타지급2 | 기타지급2 |  |
| 23 | 기타지급3 | 기타지급3 |  |
| 24 | 기타지급4 | 기타지급4 |  |
| 25 | 기본
 지급합계 | 기본지급합계 |  |
| 26 | 국민연금 | 국민연금 |  |
| 27 | 건강보험 | 건강보험 |  |
| 28 | 고용보험 | 고용보험 |  |
| 29 | 장기요양
 보험료 | 장기요양보험료 |  |
| 30 | 소득세 | 소득세 |  |
| 31 | 지방소득세 | 지방소득세 |  |
| 32 | 건강
 보험료정산 | 건강보험료정산 |  |
| 33 | 연말정산
 소득세 | 연말정산소득세 |  |
| 34 | 연말정산
 주민세 | 연말정산주민세 |  |
| 35 | 연금
 보험료정산 | 연금보험료정산 |  |
| 36 | 장기요양
 보험정산 | 장기요양보험정산 |  |
| 37 | 공제합계 | 공제합계 |  |
| 38 | 건강
 환급금이자 | 건강환급금이자 |  |
| 39 | 기타공제1 | 기타공제1 |  |
| 40 | 기타공제2 | 기타공제2 |  |
| 41 | 기타공제3 | 기타공제3 |  |
| 42 | 기타공제4 | 기타공제4 |  |
| 43 | 차인지급액 | 차인지급액 |  |
| 44 | 비고 | 비고 |  |
| 45 | 상세보기 | 상세보기 |  |
|  | 지급년월 | 지급년월 | yyyy-MM |

**`exGrid03` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | Column0 | Column0 |  |
| 1 | Column1 | Column1 |  |
| 2 | Column2 | Column2 |  |
| 3 | Column3 | Column3 |  |
| 4 | Column4 | Column4 |  |
| 5 | Column5 | Column5 |  |
| 6 | Column6 | Column6 |  |
| 7 | Column7 | Column7 |  |
| 8 | Column8 | Column8 |  |
| 9 | Column9 | Column9 |  |
| 10 | Column10 | Column10 |  |
| 11 | Column11 | Column11 |  |
| 12 | Column12 | Column12 |  |
| 13 | Column13 | Column13 |  |
| 14 | Column14 | Column14 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 회차 | 회차 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 직급 | 직급 |  |
| 5 | 입사일 | 입사일 |  |
| 6 | 퇴사일 | 퇴사일 |  |
| 7 | 부서 | 부서 |  |
| 8 | 계좌번호 | 계좌번호 |  |
| 9 | 은행명 | 은행코드 |  |
| 10 | 예금주 | 예금주 |  |
| 11 | 기본급 | 기본급 |  |
| 12 | 법정수당 | 법정수당 |  |
| 13 | 중식대 | 중식대 |  |
| 14 | 교통비 | 교통비 |  |
| 15 | 교통비_과 | 교통비_과 |  |
| 16 | 연차휴가
 미사용수당 | 연차휴가미사용수당 |  |
| 17 | 성과급 | 성과급 |  |
| 18 | 유류대(비) | 유류대_비 |  |
| 19 | 통신비 | 통신비 |  |
| 20 | 소급액 | 소급액 |  |
| 21 | 기타지급1 | 기타지급1 |  |
| 22 | 기타지급2 | 기타지급2 |  |
| 23 | 기타지급3 | 기타지급3 |  |
| 24 | 기타지급4 | 기타지급4 |  |
| 25 | 기본
 지급합계 | 기본지급합계 |  |
| 26 | 국민연금 | 국민연금 |  |
| 27 | 건강보험 | 건강보험 |  |
| 28 | 고용보험 | 고용보험 |  |
| 29 | 장기요양
 보험료 | 장기요양보험료 |  |
| 30 | 소득세 | 소득세 |  |
| 31 | 지방소득세 | 지방소득세 |  |
| 32 | 건강
 보험료정산 | 건강보험료정산 |  |
| 33 | 연말정산
 소득세 | 연말정산소득세 |  |
| 34 | 연말정산
 주민세 | 연말정산주민세 |  |
| 35 | 연금
 보험료정산 | 연금보험료정산 |  |
| 36 | 장기요양
 보험정산 | 장기요양보험정산 |  |
| 37 | 공제합계 | 공제합계 |  |
| 38 | 건강
 환급금이자 | 건강환급금이자 |  |
| 39 | 기타공제1 | 기타공제1 |  |
| 40 | 기타공제2 | 기타공제2 |  |
| 41 | 기타공제3 | 기타공제3 |  |
| 42 | 기타공제4 | 기타공제4 |  |
| 43 | 차인지급액 | 차인지급액 |  |
| 44 | 비고 | 비고 |  |
|  | 지급년월 | 지급년월 | yyyy-MM |

### Buttons (13)
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_uploadExcel`: **내근급여 엑셀자료 업로드** → `btn_uploadExcel_onclick`
- `btn_downExcel`: **엑셀양식 다운로드** → `btn_downExcel_onclick`
- `btn_add`: **행추가** → `btn_add_onclick`
- `btn_del`: **행삭제** → `btn_del_onclick`
- `btn_allDel`: **일괄삭제** → `btn_allDel_onclick`
- `btn_01`: **적용** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
