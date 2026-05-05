# Pay\PayExistAmtExlUploadF_STD.xfdl

## API Calls (3)

**1. line 58** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 342** — callback: `fn_afterDelete`
- args: `[
            "sdate="+sdate
            ,"empCode="+fv_NO_EMP
        ].join(" ")`

**3. line 388** — callback: `fn_afterSave`
- args: `"sdate="+sdate`
- inDatasets: ds_input="+fv_uploadInfo[index].sendDsName+":u

## DTOs (Datasets)

### `ds_AgencyCD` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_ExcelUpload` (30 cols)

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
| 계약자명 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 사업단장코드 | STRING | 256 |
| 사업단장명 | STRING | 256 |
| 사업단장수수료 | STRING | 256 |
| 본부장코드 | STRING | 256 |
| 본부장명 | STRING | 256 |
| 본부장수수료 | STRING | 256 |
| 지점장코드 | STRING | 256 |
| 지점장명 | STRING | 256 |
| 지점장수수료 | STRING | 256 |
| 센터장코드 | STRING | 256 |
| 센터장명 | STRING | 256 |
| 센터장수수료 | STRING | 256 |
| 팀장코드 | STRING | 256 |
| 팀장명 | STRING | 256 |
| 팀장수수료 | STRING | 256 |
| 유치자코드 | STRING | 256 |
| 유치자명 | STRING | 256 |
| 유치자수수료 | STRING | 256 |

### `ds_in_delete` (2 cols)

| Column | Type | Size |
|---|---|---|
| sdate | STRING | 256 |
| empCode | STRING | 256 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 등록자 | STRING | 256 |

### `ds_list` (33 cols)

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
| 계약자명 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 사업단장코드 | STRING | 256 |
| 사업단장명 | STRING | 256 |
| 사업단장수수료 | STRING | 256 |
| 지사장코드 | STRING | 256 |
| 지사장명 | STRING | 256 |
| 지사장수수료 | STRING | 256 |
| 지점장코드 | STRING | 256 |
| 지점장명 | STRING | 256 |
| 지점장수수료 | STRING | 256 |
| 센터장코드 | STRING | 256 |
| 센터장명 | STRING | 256 |
| 센터장수수료 | STRING | 256 |
| 팀장코드 | STRING | 256 |
| 팀장명 | STRING | 256 |
| 팀장수수료 | STRING | 256 |
| 유치자코드 | STRING | 256 |
| 유치자명 | STRING | 256 |
| 유치자수수료 | STRING | 256 |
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
- `Static10`: ※ 엑셀 업로드 후, 화면에서 수정이 가능하며 저장버튼을 눌러야 업로드한 데이터가 저장됩니다. 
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
- `stc_02`: 10
- `st_STitle`: 리스트
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (1)
- **Radio** (1): rdo_chooice

### Combo/Radio Options
- **rdo_chooice** (Radio): 신규=신규 | 추가=추가

### Grid Columns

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
| 11 | 계약자명 | 계약자명 |  |
| 12 | 상품종류 | 상품종류 |  |
| 13 | 사업단장코드 | 사업단장코드 |  |
| 14 | 사업단장명 | 사업단장명 |  |
| 15 | 사업단장수수료 | 사업단장수수료 |  |
| 16 | 본부장코드 | 지사장코드 |  |
| 17 | 본부장명 | 지사장명 |  |
| 18 | 본부장수수료 | 지사장수수료 |  |
| 19 | 지점장코드 | 지점장코드 |  |
| 20 | 지점장명 | 지점장명 |  |
| 21 | 지점장수수료 | 지점장수수료 |  |
| 22 | 센터장코드 | 센터장코드 |  |
| 23 | 센터장명 | 센터장명 |  |
| 24 | 센터장수수료 | 센터장수수료 |  |
| 25 | 팀장코드 | 팀장코드 |  |
| 26 | 팀장명 | 팀장명 |  |
| 27 | 팀장수수료 | 팀장수수료 |  |
| 28 | 유치자코드 | 유치자코드 |  |
| 29 | 유치자명 | 유치자명 |  |
| 30 | 유치자수수료 | 유치자수수료 |  |
|  | 확인 | 확인 |  |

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
| 10 | 계약자명 |  |  |
| 11 | 상품종류 |  |  |
| 12 | 사업단장코드 | 사업단장코드 |  |
| 13 | 사업단장명 | 사업단장명 |  |
| 14 | 사업단장수수료 |  |  |
| 15 | 본부장코드 |  |  |
| 16 | 본부장명 |  |  |
| 17 | 본부장수수료 |  |  |
| 18 | 지점장코드 | 지점장코드 |  |
| 19 | 지점장명 | 지점장명 |  |
| 20 | 지점장수수료 |  |  |
| 21 | 센터장코드 | 센터장코드 |  |
| 22 | 센터장명 | 센터장명 |  |
| 23 | 센터장수수료 | 센터장수수료 |  |
| 24 | 팀장코드 | 팀장코드 |  |
| 25 | 팀장명 | 팀장명 |  |
| 26 | 팀장수수료 | 팀장수수료 |  |
| 27 | 유치자코드 | 유치자코드 |  |
| 28 | 유치자명 | 유치자명 |  |
| 29 | 유치자수수료 | 유치자수수료 |  |
|  | 사원코드 | 사원코드 |  |

### Buttons (9)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_ExcelFormDown`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_ExcelUP`: **엑셀 업로드** → `btn_ExcelUP_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[required]** `comSys.transNullToEmpty(obj.getColumn(0,"사원코드")) == ""` → 업로드 된 Excel 데이터가 존재 하지 않습니다.!
- **[range]** `nChk > 0` → 업로드 된 Excel 데이터에 오류가 있습니다. 확인 하시기 바랍니다.!
- **[business]** `!fn_uploadExcel(ds_ExcelUpload)` → Excel File의 데이터건이 존재 하지 않습니다.!
