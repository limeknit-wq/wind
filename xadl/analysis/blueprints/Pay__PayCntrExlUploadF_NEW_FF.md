# Pay\PayCntrExlUploadF_NEW_FF.xfdl

## API Calls (2)

**1. line 108** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: outDs+"=ds_output"

**2. line 283** — callback: `fn_afterSave`
- args: `"적용월i="+fv_yymm`

## DTOs (Datasets)

### `ds_AgencyCD` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_CntrData` (26 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 수수료직급 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 보험사 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 지급타입 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 환산2차 | STRING | 256 |
| 환산3차 | STRING | 256 |
| 효율성적 | STRING | 256 |
| 상품명 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 상태변경일자 | STRING | 256 |
| 종납회차 | STRING | 256 |
| 지급구분 | STRING | 256 |
| 분급회차 | STRING | 256 |
| 계약자 | STRING | 256 |
| 등록자 | STRING | 256 |
| 적용월 | STRING | 256 |
| 확인 | STRING | 256 |
| CHK | STRING | 256 |

### `ds_CntrData01` (27 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 수수료직급 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 보험사 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 지급타입 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 환산2차 | STRING | 256 |
| 환산3차 | STRING | 256 |
| 효율성적 | STRING | 256 |
| 상품명 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 상태변경일자 | STRING | 256 |
| 종납회차 | STRING | 256 |
| 지급구분 | STRING | 256 |
| 분급회차 | STRING | 256 |
| 계약자 | STRING | 256 |
| 등록자 | STRING | 256 |
| 적용월 | STRING | 256 |
| 확인 | STRING | 256 |
| CHK | STRING | 256 |
| 보험사명 | STRING | 256 |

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

### `ds_in_del` (1 cols)

| Column | Type | Size |
|---|---|---|
| 적용월 | STRING | 256 |

### `ds_input` (8 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 작업구분 | STRING | 256 |
| 구분 | STRING | 1 |
| 적용월 | STRING | 8 |
| 본부코드 | STRING | 255 |
| 사원코드 | STRING | 255 |
| 증권번호 | STRING | 255 |
| 보험사구분 | STRING | 255 |
| 보험사코드 | STRING | 255 |

### `ds_insureCode` (2 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |

### `ds_upstate` (2 cols)

| Column | Type | Size |
|---|---|---|
| 건수 | STRING | 256 |
| 메세지 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (33)
- `stc_02`: 3
- `stc_35`: 10
- `stc_18`: 20
- `stc_05`: 10
- `sta_wonsusa00`: 업적년월
- `stc_00`: 15
- `sta_wonsusa01`: 선택
- `stc_02`: 15
- `stc_03`: 15
- `Static00`: ※ 신규:  "마감월"의 기존 데이터 삭제 후 신규등록
- `Static09`: 업로드건수 :
- `st_STitle`: 수수료 계약 데이터
- `stc_35`: 10
- `stc_18`: 20
- `stc_05`: 10
- `sta_wonsusa00`: 업적년월
- `stc_00`: 15
- `sta_wonsusa01`: 사업단
- `stc_02`: 15
- `stc_06`: 15
- `stc_03`: 15
- `stc_01`: 10
- `stc_04`: 20
- `sta_wonsusa02`: 사원
- `stc_07`: 15
- `stc_08`: 15
- `sta_wonsusa03`: 증권번호
- `stc_09`: 15
- `sta_wonsusa04`: 보험사
- `stc_10`: 15
- `stc_40`: 15
- `stc_02`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (11)
- **Edit** (7): edt_drag, Edit00, Edit03, edt_deptNm, edt_empNo, edt_empNm, edt_cntrNo
- **Combo** (1): cbo_insCd
- **Radio** (2): rdo_chooice, rdo_insGbn
- **MaskEdit** (1): edt_RowCnt

### Combo/Radio Options
- **rdo_chooice** (Radio): 01=신규 | 02=추가
- **rdo_insGbn** (Radio): 전체 | L=생보 | N=손보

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

**`grd_CntrExlData` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 수수료직급 | 수수료직급 |  |
| 3 | 수수료직급 | 수수료직급 |  |
| 4 | 계약일자 | 계약일자 |  |
| 4 | 계약일자 | 계약일자 |  |
| 5 | 보험사 | 보험사 |  |
| 5 | 보험사 | 보험사 |  |
| 6 | 증권번호 | 보험사명 |  |
| 6 | 보험사 | 보험사명 |  |
| 7 | 지급타입 | 증권번호 |  |
| 7 | 증권번호 | 증권번호 |  |
| 8 | 상품종류 | 지급타입 |  |
| 8 | 지급타입 | 지급타입 |  |
| 9 | 보험료 | 상품종류 |  |
| 9 | 상품종류 | 상품종류 |  |
| 10 | 환산보험료 | 보험료 |  |
| 10 | 보험료 | 보험료 |  |
| 11 | 환산2차 | 환산보험료 |  |
| 11 | 환산보험료 | 환산보험료 |  |
| 12 | 환산3차 | 환산2차 |  |
| 12 | 환산2차 | 환산2차 |  |
| 13 | 효율성적 | 환산3차 |  |
| 13 | 환산3차 | 환산3차 |  |
| 14 | 상품명 | 효율성적 |  |
| 14 | 효율성적 | 효율성적 |  |
| 15 | 납입방법 | 상품명 |  |
| 15 | 상품명 | 상품명 |  |
| 16 | 납입기간 | 납입방법 |  |
| 16 | 납입방법 | 납입방법 |  |
| 17 | 계약상태 | 납입기간 |  |
| 17 | 납입기간 | 납입기간 |  |
| 18 | 상태변경일자 | 계약상태 |  |
| 18 | 계약상태 | 계약상태 |  |
| 19 | 종납회차 | 상태변경일자 |  |
| 19 | 상태변경일자 | 상태변경일자 |  |
| 20 | 지급구분 | 종납회차 |  |
| 20 | 종납회차 | 종납회차 |  |
| 21 | 분급회차 | 지급구분 |  |
| 21 | 지급구분 | 지급구분 |  |
| 22 | 계약자 | 분급회차 |  |
| 22 | 분급회차 | 분급회차 |  |
| 23 | 계약자 | 계약자 |  |
|  | 확인 | 적용월 |  |
|  | 적용월 | 적용월 |  |

**`grd_ItmKnd` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 명칭 | 명칭 |  |
|  | 코드 | 코드 |  |

**`grd_InCat` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 명칭 | 명칭 |  |
|  | 코드 | 코드 |  |

**`grd_AgencyCD` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 명칭 | 명칭 |  |
|  | 코드 | 코드 |  |

**`grd_ExlStyle` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 수수료직급 | 수수료직급 |  |
| 3 | 계약일자 | 계약일자 |  |
| 4 | 보험사 | 보험사 |  |
| 5 | 증권번호 | 증권번호 |  |
| 6 | 지급타입 | 지급타입 |  |
| 7 | 상품종류 | 상품종류 |  |
| 8 | 보험료 | 보험료 |  |
| 9 | 환산보험료 | 환산보험료 |  |
| 10 | 환산2차 | 환산2차 |  |
| 11 | 환산3차 | 환산3차 |  |
| 12 | 효율성적 | 효율성적 |  |
| 13 | 상품명 | 상품명 |  |
| 14 | 납입방법 | 납입방법 |  |
| 15 | 납입기간 | 납입기간 |  |
| 16 | 계약상태 | 계약상태 |  |
| 17 | 상태변경일자 | 상태변경일자 |  |
| 18 | 종납회차 | 종납회차 |  |
| 19 | 지급구분 | 지급구분 |  |
| 20 | 분급회차 | 분급회차 |  |
| 21 | 계약자 | 계약자 |  |
| 22 | 등록자 | 등록자 |  |
| 23 | 적용월 | 적용월 |  |
| 24 | 확인 | 확인 |  |
| 25 | CHK | CHK |  |
|  | 사원코드 | 사원코드 |  |

### Buttons (9)
- `btn_ExcelUP`: **엑셀자료 업로드** → `btn_ExcelUP_onclick`
- `btn_ExcelFormDown`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_initSw`: **..** → `fn_initSwBtn`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[range]** `ds_payContract.findRowExpr("comSys.transNullToEmpty(보험사코드) == ''") > -1` → 보험사코드는 필수값 입니다.
- **[range]** `fRow > -1` → 선택한 업적년월만 저장이 가능합니다.
- **[business]** `e.cell == 0` → [확인] 항목에는 데이터를 Drag&Drop을 할 수 없습니다.!
