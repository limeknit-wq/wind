# Risk\ComSaleEduTarget.xfdl

## API Calls (3)

**1. line 109** — callback: `fn_afterSearch`
- args: `"tabindex="+Tab00.tabindex`
- inDatasets: ds_input=ds_input
- outDatasets: dsNm+"=ds_output"

**2. line 159** — callback: `fn_afterSave`
- args: `"tabindex="+Tab00.tabindex`
- inDatasets: ds_input="+dsNm+":U

**3. line 195** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list2:U

## DTOs (Datasets)

### `ds_YYMM` (3 cols)

| Column | Type | Size |
|---|---|---|
| yymm1 | STRING | 6 |
| yymm2 | STRING | 6 |
| yymm3 | STRING | 6 |

### `ds_gubun` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 대상년도 | STRING | 256 |

### `ds_list` (24 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 협회고유번호 | STRING | 256 |
| 생보대상건수 | STRING | 256 |
| 손보대상건수 | STRING | 256 |
| 대상건수합계 | STRING | 256 |
| 생보불판건수 | STRING | 256 |
| 손보불판건수 | STRING | 256 |
| 불판건수합계 | STRING | 256 |
| 생보불판율 | STRING | 256 |
| 손보불판율 | STRING | 256 |
| 불판율합계 | STRING | 256 |
| 교육이수기간 | STRING | 256 |
| 교육이수일자 | STRING | 256 |
| 대상년도 | STRING | 256 |
| CHK | STRING | 256 |
| 고유번호 | STRING | 256 |
| 교육이수시작일 | STRING | 256 |
| 교육이수종료일 | STRING | 256 |

### `ds_list2` (23 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 협회고유번호 | STRING | 256 |
| 생보대상건수 | STRING | 256 |
| 손보대상건수 | STRING | 256 |
| 대상건수합계 | STRING | 256 |
| 생보불판건수 | STRING | 256 |
| 손보불판건수 | STRING | 256 |
| 불판건수합계 | STRING | 256 |
| 생보불판율 | STRING | 256 |
| 손보불판율 | STRING | 256 |
| 불판율합계 | STRING | 256 |
| 교육이수시작일 | STRING | 256 |
| 교육이수종료일 | STRING | 256 |
| 교육이수일자 | STRING | 256 |
| 대상년도 | STRING | 256 |
| CHK | STRING | 256 |
| 최초협회고유번호 | STRING | 256 |

### `ds_list3` (9 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 대상인원 | STRING | 256 |
| 이수인원 | STRING | 256 |
| 이수율 | STRING | 256 |
| 대상년도 | STRING | 256 |
| CHK | STRING | 256 |
| 인원총계 | STRING | 256 |

### `ds_list_excel` (24 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 협회고유번호 | STRING | 256 |
| 생보대상건수 | STRING | 256 |
| 손보대상건수 | STRING | 256 |
| 대상건수합계 | STRING | 256 |
| 생보불판건수 | STRING | 256 |
| 손보불판건수 | STRING | 256 |
| 불판건수합계 | STRING | 256 |
| 생보불판율 | STRING | 256 |
| 손보불판율 | STRING | 256 |
| 불판율합계 | STRING | 256 |
| 교육이수기간 | STRING | 256 |
| 교육이수일자 | STRING | 256 |
| 대상년도 | STRING | 256 |
| CHK | STRING | 256 |
| 고유번호 | STRING | 256 |
| 교육이수시작일 | STRING | 256 |
| 교육이수종료일 | STRING | 256 |

### `ds_list_up` (13 cols)

| Column | Type | Size |
|---|---|---|
| 대상년도 | STRING | 256 |
| 협회고유번호 | STRING | 256 |
| 생보대상건수 | STRING | 256 |
| 손보대상건수 | STRING | 256 |
| 대상건수합계 | STRING | 256 |
| 생보불판건수 | STRING | 256 |
| 손보불판건수 | STRING | 256 |
| 불판건수합계 | STRING | 256 |
| 생보불판율 | STRING | 256 |
| 손보불판율 | STRING | 256 |
| 불판율합계 | STRING | 256 |
| 교육이수기간 | STRING | 256 |
| 교육이수일자 | STRING | 256 |

## UI Components

### Labels (17)
- `sta_collectSw`: 사원
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_01`: 20
- `stc_02`: 10
- `sta_dept00`: 조직
- `stc_04`: 15
- `stc_06`: 10
- `sta_dept01`: 대상년도
- `stc_07`: 15
- `stc_10`: 15
- `stc_03`: 15
- `Static02`: 완전판매교육대상자
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `Static00`: *직전년도 불판건수 3건 이상 & 불판율 1% 이상인 자는 당해년도에 완전판매교육을 이수하여야 함

### Input Controls (2)
- **Edit** (2): edt_sawonCD, edt_sawonNM

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 대상년도 | 대상년도 |  |
| 1 | 대상년도 | 대상년도 |  |
| 1 | 대상년도 | 대상년도 |  |
| 2 | 완전판매교육 | 사업단명 |  |
| 2 | 이수기간 | 사업단명 |  |
| 2 | 사원정보 | 사업단명 |  |
| 2 | 사원코드 | 사업단명 |  |
| 2 | 지점정보 | 사업단명 |  |
| 2 | 사업단명 | 사업단명 |  |
| 3 | 이수일자 | 본부명 |  |
| 3 | 사원명 | 본부명 |  |
| 3 | 본부명 | 본부명 |  |
| 4 | 사원정보 | 지점명 |  |
| 4 | 사업단명 | 지점명 |  |
| 4 | 재직
 구분 | 지점명 |  |
| 4 | 지점명 | 지점명 |  |
| 5 | 본부명 | 대상인원 |  |
| 5 | 협회고유번호 | 대상인원 |  |
| 5 | 완전판매교육 | 대상인원 |  |
| 5 | 대상인원 | 대상인원 |  |
| 6 | 지점명 | 이수인원 |  |
| 6 | 매칭 | 이수인원 |  |
| 6 | 이수인원 | 이수인원 |  |
| 7 | 센터명 | 이수율 |  |
| 7 | 대상건수 | 이수율 |  |
| 7 | 생보 | 이수율 |  |
| 7 | 이수율 | 이수율 |  |
| 8 | 팀명 | 손보대상건수 |  |
| 8 | 손보 | 손보대상건수 |  |
| 9 | 사원코드 | 대상건수합계 |  |
| 9 | 합계 | 대상건수합계 |  |
| 10 | 사원명 | 생보불판건수 |  |
| 10 | 불판건수 | 생보불판건수 |  |
| 10 | 생보 | 생보불판건수 |  |
| 11 | 손보 | 손보불판건수 |  |
| 12 | 재직
 구분 | 불판건수합계 |  |
| 12 | 합계 | 불판건수합계 |  |
| 13 | 협회고유번호 | 생보불판율 |  |
| 13 | 불판율 | 생보불판율 |  |
| 13 | 생보 | 생보불판율 |  |
| 14 | 대상건수 | 손보불판율 |  |
| 14 | 생보 | 손보불판율 |  |
| 14 | 손보 | 손보불판율 |  |
| 15 | 손보 | 불판율합계 |  |
| 15 | 합계 | 불판율합계 |  |
| 16 | 합계 | 교육이수기간 |  |
| 16 | 완전판매교육 | 교육이수기간 |  |
| 16 | 이수기간 | 교육이수기간 |  |
| 17 | 불판건수 | 교육이수일자 |  |
| 17 | 생보 | 교육이수일자 |  |
| 17 | 이수일자 | 교육이수일자 |  |
| 18 | 손보 | 손보불판건수 |  |
| 19 | 합계 | 불판건수합계 |  |
| 20 | 불판율 | 생보불판율 |  |
| 20 | 생보 | 생보불판율 |  |
| 21 | 손보 | 손보불판율 |  |
| 22 | 합계 | 불판율합계 |  |
|  |  | CHK |  |
|  | bind:CHK | CHK |  |
|  |  | CHK |  |

**`grd_list_blank` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 협회고유번호 | 고유번호 |  |
| 2 | 대상건수 | 생보대상건수 |  |
| 2 | 생보 | 생보대상건수 |  |
| 3 | 손보 | 손보대상건수 |  |
| 4 | 합계 | 대상건수합계 |  |
| 5 | 불판건수 | 생보불판건수 |  |
| 5 | 생보 | 생보불판건수 |  |
| 6 | 손보 | 손보불판건수 |  |
| 7 | 합계 | 불판건수합계 |  |
| 8 | 불판율 | 생보불판율 |  |
| 8 | 생보 | 생보불판율 |  |
| 9 | 손보 | 손보불판율 |  |
| 10 | 합계 | 불판율합계 |  |
| 11 | 완전판매교육 | 교육이수기간 |  |
| 11 | 이수기간 | 교육이수기간 |  |
| 12 | 이수일자 | 교육이수일자 |  |
|  | 대상년도 | 대상년도 |  |

### Buttons (12)
- `btn_Match`: **매칭처리** → `fn_Match`
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **엑셀파일 업로드** → `btn_ExcelUP_onclick`
- `btn_excel`: **양식 다운로드** → `fn_excel_blank`
- `btn_02`: **행추가** → `btn_02_onclick`
- `btn_03`: **행삭제** → `btn_03_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[business]** `gv_orgAuthCode <> '00'` → 조회 불가 화면입니다.
- **[business]** `gv_orgAuthCode <> '00'` → 조회 불가 화면입니다.
