# Insaorg\ExamBoardRequestPgm.xfdl

## API Calls (6)

**1. line 114** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 150** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 262** — callback: ``
- args: `"DB명="+gv_DB`
- outDatasets: ds_bonbuCd=ds_out_bonbu

**4. line 412** — callback: `fn_afterSearchUser`
- args: `"점포코드="		+ nDeptCD
				  + " 시험일련번호="	+ nSeq`
- outDatasets: ds_user=ds_output

**5. line 564** — callback: `fn_afterSaveState`
- args: `"변경접수상태="	+ nProcGbn
			  + " 등록사원코드="	+ fv_NO_EMP`
- inDatasets: ds_input=ds_user:U

**6. line 613** — callback: `fn_afterSaveUser`
- args: `"등록사원코드=" + fv_NO_EMP`
- inDatasets: ds_input=ds_user:U

## DTOs (Datasets)

### `ds_bonbuCd` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_confirmYN` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시험시작년월 | STRING | 256 |
| 시험종료년월 | STRING | 256 |
| 시험명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 점포코드 | STRING | 256 |

### `ds_list` (10 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 시험년월 | STRING | 256 |
| 시험명 | STRING | 256 |
| 접수보험사 | STRING | 256 |
| 시험일자 | STRING | 256 |
| 신청시작일자 | STRING | 256 |
| 신청종료일자 | STRING | 256 |
| 정원 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_passYN` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_user` (35 cols)

| Column | Type | Size |
|---|---|---|
| 접수일련번호 | STRING | 256 |
| 시험일련번호 | STRING | 256 |
| 신청일자 | STRING | 256 |
| 신청사원코드 | STRING | 256 |
| 신청자명 | STRING | 256 |
| 신청자주민번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 주소상세 | STRING | 256 |
| 소속점포코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 응시지역 | STRING | 256 |
| 응시지역명 | STRING | 256 |
| 시험종목 | STRING | 256 |
| 시험종목명 | STRING | 256 |
| 핸드폰번호 | STRING | 256 |
| 유선번호 | STRING | 256 |
| 접수상태 | STRING | 256 |
| 접수상태명 | STRING | 256 |
| 수험표파일명 | STRING | 256 |
| 수험표URL | STRING | 256 |
| 수험번호 | STRING | 256 |
| 시험일자 | STRING | 256 |
| 시험시간 | STRING | 256 |
| 시험장소 | STRING | 256 |
| 비고 | STRING | 256 |
| 시험점수_보험 | STRING | 256 |
| 시험점수_3보험 | STRING | 256 |
| 합격여부 | STRING | 256 |
| 합격여부명 | STRING | 256 |
| 전송 | STRING | 256 |
| 체크 | STRING | 256 |
| 등록사원명 | STRING | 256 |
| 수정사원명 | STRING | 256 |
| 제3합격여부 | STRING | 256 |

## UI Components

### Labels (24)
- `stc_40`: 10
- `st_STitle`: 시험일정 리스트
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_01`: 10
- `sta_dept00`: 시험년월
- `stc_03`: 15
- `stc_04`: 20
- `stc_06`: 15
- `sta_dept01`: 시험명
- `stc_02`: 15
- `sta_dept02`: 보험사
- `stc_05`: 15
- `stc_02`: 15
- `st_STitle00`: 신청자 정보
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `stc_02`: 10
- `stc_23`: 5
- `stc_15`: 10
- `stc_fileInfo`: * 첨부파일은 <b v='true'><fc v='red'>10M</fc></b> 까지 업로드 할수 있습니다.

### Input Controls (3)
- **Edit** (1): edt_NM
- **Combo** (2): Combo00, cbo_state

### UI ↔ Dataset Bindings (1)
- `div_search.edt_NM.value` ↔ `ds_input.시험명`

### Grid Columns

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | NO | (expr) |  |
| 2 | 신청일 | 신청일자 |  |
| 3 | 지사 입력사항 | 본부명 |  |
| 3 | 사업단 | 본부명 |  |
| 4 | 본부 | 지사명 |  |
| 5 | 지점 | 지점명 |  |
| 7 | 이름 | 신청자명 |  |
| 8 | 주민등록번호 | 신청자주민번호 | ######-####### |
| 9 | 주소 | 주소 |  |
| 11 | 핸드폰번호 | 핸드폰번호 | ###-####-#### |
| 12 | 응시지역 | 응시지역 |  |
| 13 | 사진 | 사진파일명 |  |
| 16 | 시험종목 | 시험종목 |  |
| 17 | 본사 진행사항 | 접수상태 |  |
| 17 | 접수 | 접수상태 |  |
| 18 | 수험표 | 수험표파일명 |  |
| 21 | 수험번호 | 수험번호 |  |
| 22 | 시험일자 | 시험일자 |  |
| 23 | 시험시간 | 시험시간 | ##:## |
| 24 | 시험장소 | 시험장소 |  |
| 25 | 비고 | 비고 |  |
| 26 | 결과확인 | 시험점수_보험 |  |
| 26 | 시험점수 | 시험점수_보험 |  |
| 27 | 3보험
 시험점수 | 시험점수_3보험 |  |
| 28 | 합격여부 | 합격여부 |  |
| 29 | 지사확인 | 전송 |  |
| 30 | 등록자 | 등록사원명 |  |
| 31 | 수정자 | 수정사원명 |  |
|  |  | 체크 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 신청일 | 시험년월 | yyyy-MM |
| 1 | 시험년월 | 시험년월 | yyyy-MM |
| 2 | 지사 입력사항 | 시험명 |  |
| 2 | 사업단 | 시험명 |  |
| 2 | 시험명 | 시험명 |  |
| 3 | 본부 | 접수보험사 |  |
| 3 | 접수보험사 | 접수보험사 |  |
| 4 | 지점 | 시험일자 |  |
| 4 | 시험일자 | 시험일자 |  |
| 5 | 이름 | 신청시작일자 |  |
| 5 | 신청기간 | 신청시작일자 |  |
| 5 | 시작일자 | 신청시작일자 |  |
| 6 | 주민등록번호 | 신청종료일자 |  |
| 6 | 종료일자 | 신청종료일자 |  |
| 7 | 주소 | 정원 |  |
| 7 | 정원 | 정원 |  |
| 8 | 핸드폰번호 | 비고 |  |
| 8 | 비고 | 비고 |  |
| 9 | 응시지역 | 응시지역 |  |
| 10 | 사진 | 사진URL |  |
| 11 | 사진유무 | (expr) |  |
| 12 | 시험종목 | 시험종목명 |  |
| 13 | 본사 진행사항 | 접수상태명 |  |
| 13 | 접수 | 접수상태명 |  |
| 14 | 수험번호 | 수험번호 |  |
| 15 | 시험일자 | 시험일자 |  |
| 16 | 시험시간 | 시험시간 | ##:## |
| 17 | 시험장소 | 시험장소 |  |
| 18 | 비고 | 비고 |  |
| 19 | 결과확인 | 시험점수_보험 |  |
| 19 | 시험점수 | 시험점수_보험 |  |
| 20 | 3보험
 시험점수 | 시험점수_3보험 |  |
| 21 | 합격여부 | 합격여부명 |  |
| 22 | 지사확인 | 전송 |  |
| 23 | 등록자 | 등록사원명 |  |
| 24 | 수정자 | 수정사원명 |  |
|  | NO | 점포코드 |  |
|  | 사업단 | 점포코드 |  |

### Buttons (18)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_05`: **일괄처리** → `Div00_btn_05_onclick`
- `btn_06`: **저장** → `Div00_btn_06_onclick`
- `btn_07`: **엑셀** → `Div00_btn_07_onclick`
- `btn_04`: **행삭제** → `fn_new_detail`
- `btn_03`: **행추가** → `fn_new_detail`
- `btn_01`: **행추가** → `fn_new_detail`
- `btn_02`: **행삭제** → `fn_new_detail`
- `btn_addFile`: **파일첨부** → `btn_addFile_onclick`
- `btn_delFile`: **파일삭제** → `btn_delFile_onclick`
- `btn_downFile`: **다운로드** → `btn_downFile_onclick`
- `btn_close`: **닫기** → `Div01_btn_close_onclick`
- `btn_close`: **닫기** → `Div02_btn_close_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
