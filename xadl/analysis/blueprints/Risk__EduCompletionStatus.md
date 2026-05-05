# Risk\EduCompletionStatus.xfdl

## API Calls (4)

**1. line 209** — callback: `fn_afterSearch`
- inDatasets: ds_in_ecs=ds_input
- outDatasets: outDs+"=ds_out_ecs"

**2. line 277** — callback: `fn_afterSave`
- args: `"작업구분="+workGbn`
- inDatasets: ds_in_ecs="+inDs+":U

**3. line 319** — callback: `fn_afterSave_cnt`
- args: `작업구분=u`
- inDatasets: ds_in_ecs2=ds_detail:U

**4. line 927** — callback: `fn_afterDocuSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_filelist=ds_output

## DTOs (Datasets)

### `ds_detail` (18 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 256 |
| 교육번호 | BIGDECIMAL | 20 |
| 교육과정명 | STRING | 200 |
| 점포코드 | STRING | 10 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 재적인원 | INT | 11 |
| 교육수료인원 | INT | 11 |
| 교육이수율 | INT | 11 |
| 파일명 | STRING | 200 |
| 비고 | STRING | 200 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 교육완료일 | STRING | 256 |
| 재직구분명 | STRING | 256 |
| 진행상태 | STRING | 256 |
| 본사승인일자 | STRING | 256 |

### `ds_excelUP` (4 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 교육완료일 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_file` (11 cols)

| Column | Type | Size |
|---|---|---|
| 교육번호 | BIGDECIMAL | 20 |
| 교육과정명 | STRING | 200 |
| 점포코드 | STRING | 10 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 재적인원 | INT | 11 |
| 교육수료인원 | INT | 11 |
| 교육이수율 | INT | 11 |
| 파일명 | STRING | 200 |
| 비고 | STRING | 200 |

### `ds_filelist` (3 cols)

| Column | Type | Size |
|---|---|---|
| 교육번호 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 파일명 | STRING | 256 |

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시작일자 | STRING | 10 |
| 종료일자 | STRING | 10 |
| 점포코드 | STRING | 255 |
| 교육번호 | STRING | 255 |
| 작업구분 | STRING | 255 |
| 교육과정명 | STRING | 256 |
| 일자구분 | STRING | 256 |

### `ds_list` (17 cols)

| Column | Type | Size |
|---|---|---|
| 교육번호 | BIGDECIMAL | 20 |
| 교육과정명 | STRING | 200 |
| 교육유형 | STRING | 10 |
| 교육대상 | STRING | 10 |
| 교육시작일 | STRING | 10 |
| 교육종료일 | STRING | 10 |
| 시작시간 | STRING | 4 |
| 종료시간 | STRING | 4 |
| 교육시간 | STRING | 4 |
| 교육강사 | STRING | 200 |
| 비고 | STRING | 200 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 23 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 23 |
| 교육등록일 | STRING | 256 |
| 파일명 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (20)
- `stc_40`: 15
- `st_STitle`: 교육일정 리스트
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_01`: 10
- `stc_03`: 15
- `stc_04`: 20
- `stc_11`: 15
- `stc_02`: 15
- `sta_dept01`: 교육과정
- `stc_05`: 15
- `stc_02`: 15
- `stc_23`: 5
- `st_STitle00`: 사업단/지점 정보
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `stc_01`: 3

### Input Controls (2)
- **Edit** (1): edt_eduClass
- **Combo** (1): Combo00

### Combo/Radio Options
- **Combo00** (Combo): A=교육일자 | B=교육등록일

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 교육유형 | 교육유형 |  |
| 2 | 교육대상 | 교육대상 |  |
| 3 | 교육일정 | 교육등록일 |  |
| 3 | 교육등록일 | 교육등록일 |  |
| 4 | 교육시작일 | 교육시작일 |  |
| 5 | 교육종료일 | 교육종료일 |  |
| 6 | 결과제출마감일 | 교육시간 |  |
| 7 | 교육자료 | 파일명 |  |
| 11 | 교육강사 | 교육강사 |  |
| 12 | 완료
 현황 | 완료현황 |  |
| 13 | 비고 | 비고 |  |
|  | 교육과정명 | 교육과정명 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 진행상태 | 진행상태 |  |
| 2 | 교육과정명 | 교육과정명 |  |
| 3 | 지점정보 | 사업단명 |  |
| 3 | 사업단명 | 사업단명 |  |
| 4 | 본부명 | 본부명 |  |
| 5 | 지점명 | 지점명 |  |
| 6 |  |  |  |
| 7 | 재적인원
 (명) | 재적인원 |  |
| 8 | 교육수료
 인원(명) | 교육수료인원 |  |
| 9 | 교육
 이수율(%) | 교육이수율 |  |
| 10 | 교육결과보고서 | 파일명 |  |
| 10 | 파일명 | 파일명 |  |
| 12 | 등록 | (expr) |  |
| 14 | 비고 | 비고 |  |
| 15 | 본사승인일 | 본사승인일자 |  |
|  | bind:CHK | CHK |  |

**`exGrid01` (format=`personal`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 진행상태 | 진행상태 |  |
| 2 | 교육과정명 | 교육과정명 |  |
| 3 | 지점정보 | 사업단명 |  |
| 3 | 사업단명 | 사업단명 |  |
| 4 | 본부명 | 본부명 |  |
| 5 | 지점명 | 지점명 |  |
| 6 | 사원코드 | 사원코드 |  |
| 7 | 사원명 | 사원명 |  |
| 8 | 재직구분 | 재직구분명 |  |
| 10 | 교육완료일 | 교육완료일 |  |
| 11 | 비고 | 비고 |  |
|  | bind:CHK | CHK |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 교육완료일 | 교육완료일 |  |
| 3 | 비고 | 비고 |  |
|  | 사원코드 | 사원코드 |  |

### Buttons (17)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_03`: **행추가** → `btn_03_onclick`
- `btn_04`: **행삭제** → `btn_04_onclick`
- `btn_excelDt`: **엑셀 다운로드** → `btn_excelDt_onclick`
- `btn_excelBlank`: **교육결과보고서 양식** → `btn_excelDt_onclick`
- `btn_down`: **보고서 일괄 다운로드** → `btn_making_onclick`
- `btn_Bonsa`: **본사일괄승인** → `btn_Bonsa_onclick`
- `btn_excelDtUP`: **대상자 업로드 양식** → `btn_excelDt_onclick`
- `btn_excelDtUP2`: **대상자 업로드** → `btn_excelDt_onclick`
- `btn_10`: **재적인원수정** → `Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (21)

- **[business]** `ds_list.getRowType(nRow) == Dataset.ROWTYPE_INSERT` → 정보 등록후 파일등록이 가능합니다.
- **[required]** `!Base.isEmpty(ds_list.getColumn(ds_list.rowposition,"파일명"))` → 기등록 파일 삭제 후 재첨부하세요.
- **[business]** `ds_list.getRowType(e.row) == Dataset.ROWTYPE_INSERT` → 정보 등록후 파일삭제가 가능합니다.
- **[required]** `Base.isEmpty(nFileNM)` → 내려받을 교육자료가 없습니다.
- **[business]** `!rtn` → 다운로드중 오류 발생
- **[business]** `!rtn` → 다운로드가 완료 되었습니다!
- **[range]** `ds_detail.rowcount > 0` → 사업단/지점 정보에 데이터가 있습니다. 정보 삭제 후 진행하세요.
- **[required]** `Base.isEmpty(eduNo)` → 교육일정을 선택하세요.
- **[required]** `!Base.isEmpty(ds_detail.getColumn(i,"파일명"))` → 첨부파일이 남아있는 데이터가 있습니다. 첨부파일 삭제 후 진행하세요.
- **[required]** `!Base.isEmpty(rtn[15])` → 지점까지만 선택 가능합니다.
- **[business]** `ds_detail.getRowType(e.row) == Dataset.ROWTYPE_INSERT` → 정보 등록후 파일첨부가 가능합니다.
- **[required]** `!Base.isEmpty(ds_detail.getColumn(ds_detail.rowposition,"파일명"))` → 기등록 파일 삭제 후 재첨부하세요.
- **[business]** `ds_detail.getRowType(e.row) == Dataset.ROWTYPE_INSERT` → 정보 등록후 파일삭제가 가능합니다.
- **[business]** `!comSys.showMsg("저장하시겠습니까?","Q")` → 파일명 등록을 위해 데이터 수정 후 반드시 저장해주세요.
- **[range]** `nErrorCode < 0` → 삭제 실패 :
- **[range]** `nErrorCode < 0 ) alert("삭제 실패 : " + strErrorMsg` → 파일삭제 완료!!!
- **[business]** `!rtn` → 다운로드중 오류 발생
- **[business]** `!rtn` → 파일을 성공적으로 다운로드했습니다.
- **[business]** `!rtn` → 다운로드중 오류 발생
- **[business]** `!rtn` → 다운로드중 오류 발생
- **[range]** `e.newvalue > today2` → 현재보다 이후로 교육완료일을 저장할 수 없습니다.
