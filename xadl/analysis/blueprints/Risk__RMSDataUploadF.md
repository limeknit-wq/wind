# Risk\RMSDataUploadF.xfdl

## API Calls (6)

**1. line 261** — callback: `fn_afterSave`
- args: `"적용월="+applyMonth`
- inDatasets: ds_input="+fv_uploadInfo[index].sendDsName+":u

**2. line 283** — callback: `fn_callback_revision`
- args: `"적용월="+applyMonth`
- inDatasets: ds_input=ds_revision:A

**3. line 305** — callback: `fn_callback_com`
- args: `"적용일자="+applyMonth`

**4. line 326** — callback: `fn_afterDelete`
- args: `"적용월="+applyMonth`

**5. line 348** — callback: ``
- args: `"적용월="+applyMonth`

**6. line 366** — callback: ``
- args: `"적용일자="+applyMonth`

## DTOs (Datasets)

### `ds_basic` (21 cols)

| Column | Type | Size |
|---|---|---|
| 수금사원코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 생손보구분 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 계약자 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 보험료 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 계약상세상태 | STRING | 256 |
| 수납상태 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 최종납일 | STRING | 256 |
| 최종월도 | STRING | 256 |
| 상품명 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 조정환산액 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 보험만기 | STRING | 256 |
| 납입기간 | STRING | 256 |

### `ds_basic_result` (29 cols)

| Column | Type | Size |
|---|---|---|
| 사업단 | STRING | 256 |
| 본부 | STRING | 256 |
| 지점 | STRING | 256 |
| 팀 | STRING | 256 |
| 사원명 | STRING | 256 |
| 구분 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 상품명 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 계약상세 | STRING | 256 |
| 수납상태 | STRING | 256 |
| 최종월도 | STRING | 256 |
| 최종납일 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 계약자 | STRING | 256 |
| 월보험료 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 환산1차 | STRING | 256 |
| 환산2차 | STRING | 256 |
| 환산3차 | STRING | 256 |
| 효율성적 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 자동차번호 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 원수사수금사용인 | STRING | 256 |

### `ds_revision` (20 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 가입방식 | STRING | 256 |
| 가입금액 | STRING | 256 |
| 인정금액 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 계약시작일 | STRING | 256 |
| 계약종료일 | STRING | 256 |
| 갱신일자 | STRING | 256 |
| 보험시작일 | STRING | 256 |
| 보험종료일 | STRING | 256 |
| 보증인1 | STRING | 256 |
| 관계1 | STRING | 256 |
| 내용1 | STRING | 256 |
| 보증인2 | STRING | 256 |
| 관계2 | STRING | 256 |
| 내용2 | STRING | 256 |
| 보증인3 | STRING | 256 |
| 관계3 | STRING | 256 |
| 내용3 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_upstate` (2 cols)

| Column | Type | Size |
|---|---|---|
| 건수 | STRING | 256 |
| 메세지 | STRING | 256 |

## UI Components

### Labels (8)
- `stc_40`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_35`: 10
- `stc_01`: 10
- `sta_dept00`: RMS 산출일
- `stc_03`: 15
- `stc_04`: 20
- `stc_15`: 10

### Grid Columns

**`grd_excelTemp2` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 가입방식 |  |  |
| 2 | 가입금액 |  |  |
| 3 | 인정금액 |  |  |
| 4 | 증권번호 |  |  |
| 5 | 계약시작일 |  |  |
| 6 | 계약종료일 |  |  |
| 7 | 갱신일자 |  |  |
| 8 | 보험시작일 |  |  |
| 9 | 보험종료일 |  |  |
| 10 | 보증인1 |  |  |
| 11 | 관계1 |  |  |
| 12 | 내용1 |  |  |
| 13 | 보증인2 |  |  |
| 14 | 관계2 |  |  |
| 15 | 내용2 |  |  |
| 16 | 보증인3 |  |  |
| 17 | 관계3 |  |  |
| 18 | 내용3 |  |  |
| 19 | 비고 |  |  |
|  | 사원코드 |  |  |

**`grd_excelTemp1` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 |  |  |
| 2 | 생손보구분 |  |  |
| 3 | 증권번호 |  |  |
| 4 | 계약자 |  |  |
| 5 | 피보험자 |  |  |
| 6 | 보험료 |  |  |
| 7 | 계약상태 |  |  |
| 8 | 계약상세상태 |  |  |
| 9 | 수납상태 |  |  |
| 10 | 계약일자 |  |  |
| 11 | 납입방법 |  |  |
| 12 | 납입회차 |  |  |
| 13 | 최종납일 |  |  |
| 14 | 최종월도 |  |  |
| 15 | 상품명 |  |  |
| 16 | 환산보험료 |  |  |
| 17 | 조정환산액 |  |  |
| 18 | 상품종류 |  |  |
| 19 | 보험만기 | 보험만기 |  |
| 20 | 납입기간 | 납입기간 |  |
|  | 수금사원코드 |  |  |

**`grd_excelTemp3` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 상세코드 | 상세코드 |  |
| 1 | 코드명 | 코드명 |  |

**`Grid03` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 가입방식 |  |
| 1 | 가입방식 | 가입방식 |  |
| 2 | 생손보구분 | 가입금액 |  |
| 2 | 가입금액 | 가입금액 |  |
| 3 | 증권번호 | 인정금액 |  |
| 3 | 인정금액 | 인정금액 |  |
| 4 | 계약자 | 증권번호 |  |
| 4 | 증권번호 | 증권번호 |  |
| 5 | 피보험자 | 계약시작일 |  |
| 5 | 계약시작일 | 계약시작일 |  |
| 6 | 보험료 | 계약종료일 |  |
| 6 | 계약종료일 | 계약종료일 |  |
| 7 | 계약상태 | 갱신일자 |  |
| 7 | 갱신일자 | 갱신일자 |  |
| 8 | 계약상세상태 | 보험시작일 |  |
| 8 | 보험시작일 | 보험시작일 |  |
| 9 | 수납상태 | 보험종료일 |  |
| 9 | 보험종료일 | 보험종료일 |  |
| 10 | 계약일자 | 보증인1 |  |
| 10 | 보증인1 | 보증인1 |  |
| 11 | 납입방법 | 관계1 |  |
| 11 | 관계1 | 관계1 |  |
| 12 | 납입회차 | 내용1 |  |
| 12 | 내용1 | 내용1 |  |
| 13 | 최종납일 | 보증인2 |  |
| 13 | 보증인2 | 보증인2 |  |
| 14 | 최종월도 | 관계2 |  |
| 14 | 관계2 | 관계2 |  |
| 15 | 상품명 | 내용2 |  |
| 15 | 내용2 | 내용2 |  |
| 16 | 환산보험료 | 보증인3 |  |
| 16 | 보증인3 | 보증인3 |  |
| 17 | 조정환산액 | 관계3 |  |
| 17 | 관계3 | 관계3 |  |
| 18 | 상품종류 | 내용3 |  |
| 18 | 내용3 | 내용3 |  |
| 19 | 보험만기 | 비고 |  |
| 19 | 비고 | 비고 |  |
| 20 | 납입기간 | 납입기간 |  |
|  | 수금사원코드 | 사원코드 |  |
|  | 사원코드 | 사원코드 |  |

### Buttons (11)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `btn_insertDB_onclick`
- `btn_matching`: **산출** → `div_search_btn_matching_onclick`
- `btn_DBsave`: **DB적용** → `fn_DBsave`
- `btn_dwnExcel00`: **기초데이터 엑셀양식 다운로드** → `btn_dwnExcel00_onclick`
- `btn_ExlUP`: **엑셀자료 업로드** → `btn_ExlUP_onclick`
- `btn_dwnExcel01`: **보증데이터 엑셀양식 다운로드** → `btn_dwnExcel01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
