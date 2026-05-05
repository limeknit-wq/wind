# Pay\PremiumSaupList.xfdl

## API Calls (6)

**1. line 82** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 124** — callback: `fn_afterSearchCHK`
- inDatasets: ds_input=ds_input
- outDatasets: ds_chk=ds_output

**3. line 158** — callback: `fn_afterDelete`
- args: `"시작년월="+sDateS+
				" 종료년월="+sDateE`

**4. line 203** — callback: `fn_afterSave`
- args: `"시작년월="+sDateS+
				" 종료년월="+sDateE`
- inDatasets: ds_input=ds_list:U

**5. line 406** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**6. line 432** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `Dataset00` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| name | STRING | 256 |

### `ds_chk` (1 cols)

| Column | Type | Size |
|---|---|---|
| 건수 | STRING | 256 |

### `ds_excel` (10 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 귀속년월 | STRING | 256 |
| 지급년월일 | STRING | 256 |
| 주민등록번호 | STRING | 256 |
| 지급총액 | STRING | 256 |
| 소득세 | STRING | 256 |
| 지방소득세 | STRING | 256 |
| 세액계 | STRING | 256 |
| 외국인구분 | STRING | 256 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 시작년월 | STRING | 256 |
| 종료년월 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_list` (15 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 귀속년월 | STRING | 256 |
| 지급년월일 | STRING | 256 |
| 주민등록번호 | STRING | 256 |
| 지급총액 | STRING | 256 |
| 소득세 | STRING | 256 |
| 지방소득세 | STRING | 256 |
| 세액계 | STRING | 256 |
| 외국인구분 | STRING | 256 |

### `ds_list_exec` (10 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 귀속년월 | STRING | 256 |
| 지급년월일 | STRING | 256 |
| 주민등록번호 | STRING | 256 |
| 지급총액 | STRING | 256 |
| 소득세 | STRING | 256 |
| 지방소득세 | STRING | 256 |
| 세액계 | STRING | 256 |
| 외국인구분 | STRING | 256 |

## UI Components

### Labels (18)
- `stc_40`: 15
- `st_STitle`: 사업소득신고
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 5
- `stc_35`: 10
- `stc_00`: 15
- `stc_01`: 10
- `sta_dept00`: 귀속년월
- `stc_02`: 15
- `stc_08`: 15
- `sta_sw`: 사원
- `stc_07`: 15
- `stc_03`: 20
- `stc_00`: 15
- `stc_08`: 15

### Input Controls (2)
- **Edit** (2): edt_SawonNm, edt_SawonCd

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 귀속년월 | 귀속년월 | ####-## |
| 3 | 지급년월일 | 지급년월일 |  |
| 4 | 주민등록번호 | 주민등록번호 |  |
| 5 | 지급총액 | 지급총액 |  |
| 6 | 소득세 | 소득세 |  |
| 7 | 지방소득세 | 지방소득세 |  |
| 8 | 세액계 | 세액계 |  |
| 9 | 외국인구분 | 외국인구분 |  |
|  | 사원코드 | 사원코드 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 귀속년월 | 귀속년월 |  |
| 3 | 지급년월일 | 지급년월일 |  |
| 4 | 주민등록번호 | 주민등록번호 |  |
| 5 | 지급총액 | 지급총액 |  |
| 6 | 소득세 | 소득세 |  |
| 7 | 지방소득세 | 지방소득세 |  |
| 8 | 세액계 | 세액계 |  |
| 9 | 외국인구분 | 외국인구분 |  |
|  | 사원코드 | 사원코드 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 귀속년월 | 귀속년월 |  |
| 3 | 지급년월일 | 지급년월일 |  |
| 4 | 주민등록번호 | 주민등록번호 |  |
| 5 | 지급총액 | 지급총액 |  |
| 6 | 소득세 | 소득세 |  |
| 7 | 지방소득세 | 지방소득세 |  |
| 8 | 세액계 | 세액계 |  |
| 9 | 외국인구분 | 외국인구분 |  |
|  | 사원코드 | 사원코드 |  |

### Buttons (15)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_03`: **사원코드 미매칭 조회** → `div_search_btn_03_onclick`
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_Nmatch`: **주민번호 미매칭 조회** → `div_search_btn_Nmatch_onclick`
- `btn_uploadExcel`: **엑셀자료 업로드** → `btn_uploadExcel_onclick`
- `btn_downExcel`: **엑셀양식 다운로드** → `btn_downExcel_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_04`: **DB삭제** → `btn_04_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[range]** `ds_chk.getColumn(0,"건수") > 0 && fv_excelUploadCk == 1` → 해당 귀속년월(
