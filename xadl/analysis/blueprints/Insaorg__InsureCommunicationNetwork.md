# Insaorg\InsureCommunicationNetwork.xfdl

## API Calls (5)

**1. line 78** — callback: ``
- args: `MOD=A`
- outDatasets: ds_insureCD=ds_output

**2. line 109** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**3. line 160** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**4. line 314** — callback: ``
- outDatasets: ds_insureInfo=ds_output2

**5. line 346** — callback: ``
- inDatasets: ds_input=ds_inputExcel
- outDatasets: ds_DeptList=ds_output

## DTOs (Datasets)

### `ds_DeptList` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |

### `ds_inputExcel` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 직할여부 | STRING | 1 |
| 지역 | STRING | 3 |
| 주소 | STRING | 100 |
| 기준년월 | STRING | 6 |
| 점포명 | STRING | 256 |

### `ds_insureCD` (4 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |
| NO_SORT | STRING | 256 |
| YN_USE | STRING | 256 |

### `ds_list` (22 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 50 |
| 보험사등록대리점코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 보험사관리부점명 | STRING | 50 |
| 보험사등록대리점명 | STRING | 50 |
| 보험사지점장명 | STRING | 30 |
| 보험사지점장연락처 | STRING | 15 |
| 보험사업무지원담당1 | STRING | 30 |
| 보험사업무지원담당2 | STRING | 30 |
| 보험사업무지원담당3 | STRING | 30 |
| 보험사연락처 | STRING | 50 |
| 보험사팩스번호 | STRING | 50 |
| 보험사우편번호 | STRING | 6 |
| 보험사주소 | STRING | 110 |
| 비고 | STRING | 50 |
| 개설일자 | STRING | 8 |
| 폐쇄일자 | STRING | 8 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 수정일자 | STRING | 22 |

## UI Components

### Labels (13)
- `stc_40`: 15
- `st_STitle`: 점포별 보험사 연락망
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_04`: 10
- `stc_23`: 5
- `sta_FP`: 보험사
- `stc_05`: 15
- `stc_23`: 5

### Input Controls (1)
- **Combo** (1): cbo_insure

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점명(KOINSNET) | 점포명 |  |
| 2 | 보험사등록대리점코드 |  |  |
| 3 | 보험사명 |  |  |
| 4 | 지원부서1
 (사업팀,지원단) |  |  |
| 5 | 지원부서2
 (사업팀,지점) |  |  |
| 6 | 사업팀장(지점장) |  |  |
| 7 | 사업팀장(지점장)연락처 |  |  |
| 8 | 보험사업무지원담당1 |  |  |
| 9 | 보험사업무지원담당2 |  |  |
| 10 | 보험사업무지원담당3 |  |  |
| 11 | 보험사연락처 |  |  |
| 12 | 보험사팩스번호 |  |  |
| 13 | 보험사우편번호 |  |  |
| 14 | 보험사주소 |  |  |
| 15 | 비고 |  |  |
| 16 | 개설일자 |  |  |
| 17 | 폐쇄일자 |  |  |
|  |  점포코드       (KOINSNET) | 점포코드 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 소속 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 2 | 지사 | 지사명 |  |
| 3 | 지점 | 점포명 |  |
| 4 | 보험사별 | 보험사등록대리점코드 |  |
| 4 | 점포코드 | 보험사등록대리점코드 |  |
| 5 | 보험사명 | 보험사코드 |  |
| 6 |     지원부서1    (사업팀,지원단) | 보험사관리부점명 |  |
| 7 |    지원부서2   (사업팀,지점) | 보험사등록대리점명 |  |
| 8 | 사업팀장(지점장) | 보험사지점장명 |  |
| 9 | 사업팀장(지점장)
 휴대폰 | 보험사지점장연락처 |  |
| 10 | 업무지원 | 보험사업무지원담당1 |  |
| 10 | 담당자1 | 보험사업무지원담당1 |  |
| 11 | 담당자2 | 보험사업무지원담당2 |  |
| 12 | 담당자3 | 보험사업무지원담당3 |  |
| 13 | 보험사 | 보험사연락처 |  |
| 13 | 연락처 | 보험사연락처 |  |
| 14 | 팩스번호 | 보험사팩스번호 |  |
| 15 | 우편
 번호 | 보험사우편번호 | expr:보험사우편번호==''?'':'###-###' |
| 16 | 보험사주소 | 보험사주소 |  |
| 17 | 최근업데이트 | 수정일자 |  |
| 18 | 비고 | 비고 |  |
|  | No |  |  |

### Buttons (9)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **보험사 담당자 엑셀파일 업로드** → `btn_ExcelUP_onclick`
- `btn_02`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
