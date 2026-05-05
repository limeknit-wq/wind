# Pay\PayExistAmtExlUploadF_MCB.xfdl

## API Calls (3)

**1. line 61** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 337** — callback: `fn_afterDelete`
- args: `[
            "sdate="+sdate
            ,"empCode="+fv_NO_EMP
        ].join(" ")`

**3. line 384** — callback: `fn_afterSave`
- args: `"sdate="+sdate`
- inDatasets: ds_input="+fv_uploadInfo[index].sendDsName+":u

## DTOs (Datasets)

### `ds_AgencyCD` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_ExcelUpload` (27 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 상품명 | STRING | 256 |
| 보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 지급회차 | STRING | 256 |
| 지급수수료 | STRING | 256 |
| 사업단장코드 | STRING | 256 |
| 사업단장명 | STRING | 256 |
| 지사장코드 | STRING | 256 |
| 지사장명 | STRING | 256 |
| 지점장코드 | STRING | 256 |
| 지점장명 | STRING | 256 |
| 팀장코드 | STRING | 256 |
| 팀장명 | STRING | 256 |
| 사업단장수수료 | STRING | 256 |
| 지사장수수료 | STRING | 256 |
| 지점장수수료 | STRING | 256 |
| 팀장수수료 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 구분 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 등록자 | STRING | 256 |

### `ds_list` (30 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 상품명 | STRING | 256 |
| 보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 지급회차 | STRING | 256 |
| 지급수수료 | STRING | 256 |
| 사업단장코드 | STRING | 256 |
| 사업단장명 | STRING | 256 |
| 지사장코드 | STRING | 256 |
| 지사장명 | STRING | 256 |
| 지점장코드 | STRING | 256 |
| 지점장명 | STRING | 256 |
| 팀장코드 | STRING | 256 |
| 팀장명 | STRING | 256 |
| 사업단장수수료 | STRING | 256 |
| 지사장수수료 | STRING | 256 |
| 지점장수수료 | STRING | 256 |
| 팀장수수료 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 구분 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 비고 | STRING | 256 |
| CHK | STRING | 256 |
| 확인 | STRING | 256 |
| SEQ | STRING | 256 |

### `ds_upstate` (2 cols)

| Column | Type | Size |
|---|---|---|
| 건수 | STRING | 256 |
| 메세지 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (19)
- `sta_dept`: 업적년월
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_06`: 15
- `sta_ynRetire02`: 선택
- `stc_07`: 15
- `stc_11`: 20
- `stc_02`: 10
- `Static08`: ■ 선택 
- `Static01`: ① 신규 : 신규 데이터 등록 및 "마감월"의 기존 데이터 삭제 후 신규등록
- `Static02`: ② 추가 : 마감월 기존 데이터에 추가 등록.
- `Static06`: ◆ 증권번호 미입력시 임의의 번호로 자동부여됩니다.
- `stc_40`: 15
- `st_STitle`: 리스트
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_02`: 10

### Input Controls (1)
- **Radio** (1): rdo_chooice

### Combo/Radio Options
- **rdo_chooice** (Radio): 신규=신규 | 추가=추가

### Grid Columns

**`grd_AgencyCD` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 명칭 | NM_CODE |  |
|  | 코드 | CD_CODE |  |

**`grd_ExcelStyle` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 보험사 | 보험사코드 |  |
| 3 | 증권번호 | 증권번호 |  |
| 4 | 계약일자 | 초회수수료 |  |
| 5 | 상품명 | 유지수수료 |  |
| 6 | 보험료 |  |  |
| 7 | 환산보험료 |  |  |
| 8 | 지급회차 | 기타수수료 |  |
| 9 | 지급수수료 | 환수수수료 |  |
| 10 | 사업단장코드 | 사업단장코드 |  |
| 11 | 사업단장명 | 사업단장명 |  |
| 12 | 지사장코드 | 지사장코드 |  |
| 13 | 지사장명 | 지사장명 |  |
| 14 | 지점장코드 | 지점장코드 |  |
| 15 | 지점장명 | 지점장명 |  |
| 16 | 팀장코드 | 팀장코드 |  |
| 17 | 팀장명 | 팀장명 |  |
| 18 | 사업단장수수료 |  |  |
| 19 | 지사장수수료 |  |  |
| 20 | 지점장수수료 |  |  |
| 21 | 팀장수수료 | 사업단장OV |  |
| 22 | 계약자명 |  |  |
| 23 | 상품종류 |  |  |
| 24 | 구분 |  |  |
| 25 | 계약상태 |  |  |
| 26 | 비고 |  |  |
|  | 사원코드 | 사원코드 |  |

**`grd_ExlData` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 보험사 | 보험사코드 |  |
| 4 | 증권번호 | 증권번호 |  |
| 5 | 계약일자 | 계약일자 | ####-##-## |
| 6 | 상품명 | 상품명 |  |
| 7 | 보험료 | 보험료 |  |
| 8 | 환산보험료 | 환산보험료 |  |
| 9 | 지급회차 | 지급회차 |  |
| 10 | 지급수수료 | 지급수수료 |  |
| 11 | 사업단장코드 | 사업단장코드 |  |
| 12 | 사업단장명 | 사업단장명 |  |
| 13 | 지사장코드 | 지사장코드 |  |
| 14 | 지사장명 | 지사장명 |  |
| 15 | 지점장코드 | 지점장코드 |  |
| 16 | 지점장명 | 지점장명 |  |
| 17 | 팀장코드 | 팀장코드 |  |
| 18 | 팀장명 | 팀장명 |  |
| 19 | 사업단장수수료 | 사업단장수수료 |  |
| 20 | 지사장수수료 | 지사장수수료 |  |
| 21 | 지점장수수료 | 지점장수수료 |  |
| 22 | 팀장수수료 | 팀장수수료 |  |
| 23 | 계약자명 | 계약자명 |  |
| 24 | 상품종류 | 상품종류 |  |
| 25 | 구분 | 구분 |  |
| 26 | 계약상태 | 계약상태 |  |
| 27 | 비고 | 비고 |  |
|  | 확인 | 확인 |  |

### Buttons (11)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_ExcelUP`: **엑셀 업로드** → `btn_ExcelUP_onclick`
- `btn_ExcelFormDown`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_01`: **행추가** → `fn_new_detail`
- `btn_02`: **행삭제** → `fn_new_detail`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[required]** `comSys.transNullToEmpty(obj.getColumn(0,"사원코드")) == ""` → 업로드 된 Excel 데이터가 존재 하지 않습니다.!
- **[range]** `nChk > 0` → 업로드 된 Excel 데이터에 오류가 있습니다. 확인 하시기 바랍니다.!
- **[business]** `!fn_uploadExcel(ds_ExcelUpload)` → Excel File의 데이터건이 존재 하지 않습니다.!
