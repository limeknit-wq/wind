# Insaorg\InsaCalManage.xfdl

## API Calls (2)

**1. line 115** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 151** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:A

## DTOs (Datasets)

### `ds_excel` (13 cols)

| Column | Type | Size |
|---|---|---|
| 일정구분 | STRING | 256 |
| 일정년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 차수 | STRING | 0 |
| 접수명 | STRING | 256 |
| 비고 | STRING | 256 |
| 처리일자 | STRING | 0 |
| 신청시작일자 | STRING | 0 |
| 신청종료일자 | STRING | 0 |
| 본사서류도착일 | STRING | 256 |
| 이사회승인일 | STRING | 256 |
| 달력표기일자 | STRING | 0 |
| 달력표기 | STRING | 0 |

### `ds_excel_down` (13 cols)

| Column | Type | Size |
|---|---|---|
| 일정구분 | STRING | 256 |
| 일정년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 차수 | STRING | 0 |
| 접수명 | STRING | 256 |
| 비고 | STRING | 256 |
| 처리일자 | STRING | 0 |
| 신청시작일자 | STRING | 0 |
| 신청종료일자 | STRING | 0 |
| 본사서류도착일 | STRING | 256 |
| 이사회승인일 | STRING | 256 |
| 달력표기일자 | STRING | 0 |
| 달력표기 | STRING | 0 |

### `ds_excel_insure` (2 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |
| CD_CODE | STRING | 256 |

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시작년월 | STRING | 20 |
| 종료년월 | STRING | 50 |
| 차수 | STRING | 256 |
| 인사일정 | STRING | 10 |
| 접수명 | STRING | 256 |
| 보험사코드 | STRING | 256 |

### `ds_list` (14 cols)

| Column | Type | Size |
|---|---|---|
| 일정구분 | STRING | 10 |
| 일정년월 | STRING | 6 |
| 보험사코드 | STRING | 10 |
| 차수 | INT | 11 |
| 처리일자 | STRING | 8 |
| 신청시작일자 | STRING | 8 |
| 신청종료일자 | STRING | 8 |
| 접수명 | STRING | 100 |
| 비고 | STRING | 256 |
| 본사서류도착일 | STRING | 256 |
| 이사회승인일 | STRING | 256 |
| 달력표기일자 | STRING | 8 |
| 달력표기 | STRING | 10 |
| 일련번호 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (19)
- `st_STitle`: 인사일정관리
- `stc_00`: 3
- `stc_40`: 15
- `sta_recruitFP01`: 인사일정
- `stc_00`: 15
- `sta_recruitFP00`: 기준년월
- `sta_dept`: 접수명
- `stc_09`: 20
- `stc_35`: 10
- `stc_23`: 5
- `stc_04`: 10
- `stc_02`: 15
- `sta_state`: 차수
- `stc_01`: 15
- `stc_05`: 15
- `stc_06`: 15
- `sta_recruitFP02`: 보험사
- `stc_08`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (4)
- **Edit** (1): Edit00
- **Combo** (3): Combo01, Combo00, cbo_insure

### Combo/Radio Options
- **cbo_insure** (Combo): -전체-

### Grid Columns

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 보험사명 | NM_CODE |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 기준년월 | 일정년월 | ####-## |
| 2 | 보험사 | 보험사코드 |  |
| 3 | 차수 | 차수 |  |
| 4 | 접수명 | 접수명 |  |
| 5 | 비고 | 비고 |  |
| 6 | 처리일자 | 처리일자 |  |
| 7 | 신청기간 | 신청시작일자 |  |
| 7 | 시작일자 | 신청시작일자 |  |
| 8 | 종료일자 | 신청종료일자 |  |
| 9 | 본사서류
 도착일 | 본사서류도착일 |  |
| 10 | 이사회
 승인일 | 이사회승인일 |  |
| 11 | 달력
 표기일자 | 달력표기일자 |  |
| 12 | 달력표기내용 | 달력표기 |  |
|  | 연결 메뉴 | 일정구분 |  |
|  | 일정구분 | 일정구분 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 기준년월 | 일정년월 | ####-## |
| 2 | 보험사 | 보험사코드 |  |
| 3 | 차수 | 차수 |  |
| 4 | 접수명 | 접수명 |  |
| 5 | 비고 | 비고 |  |
| 6 | 처리일자 | 처리일자 |  |
| 7 | 신청기간 | 신청시작일자 |  |
| 7 | 시작일자 | 신청시작일자 |  |
| 8 | 종료일자 | 신청종료일자 |  |
| 9 | 본사서류
 도착일 | 본사서류도착일 |  |
| 10 | 이사회
 승인일 | 이사회승인일 |  |
| 11 | 달력
 표기일자 | 달력표기일자 |  |
| 12 | 달력표기내용 | 달력표기 |  |
|  | 연결 메뉴 | 일정구분 |  |
|  | 일정구분 | 일정구분 |  |

### Buttons (11)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_04`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_03`: **인사일정관리 엑셀파일 업로드** → `btn_ExcelUP_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
