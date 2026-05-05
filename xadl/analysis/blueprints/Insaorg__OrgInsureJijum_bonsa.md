# Insaorg\OrgInsureJijum_bonsa.xfdl

## API Calls (2)

**1. line 94** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: objDs.name+"=ds_output"

**2. line 284** — callback: `fn_afterSave`
- args: `MOD=i`
- inDatasets: ds_input="+objDs.name+":U

## DTOs (Datasets)

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업무구분 | STRING | 256 |
| 점포코드 | STRING | 20 |
| 조건 | STRING | 10 |
| 입력조건 | STRING | 100 |
| 폐쇄여부 | STRING | 1 |
| 보험사코드 | STRING | 256 |

### `ds_list` (24 cols)

| Column | Type | Size |
|---|---|---|
| 사업단 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 협회지점번호 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 등록지사코드 | STRING | 256 |
| 보험사지점명 | STRING | 256 |
| 휴대폰 | STRING | 256 |
| 관리지점명 | STRING | 256 |
| FAX | STRING | 256 |
| 관리지점장 | STRING | 256 |
| 담당총무 | STRING | 256 |
| 연락처 | STRING | 256 |
| 아이디 | STRING | 256 |
| 패스워드 | STRING | 256 |
| 인증번호 | STRING | 256 |
| 비고 | STRING | 256 |
| 사용여부 | STRING | 256 |
| 사용여부색상 | STRING | 256 |

### `ds_list_upload` (19 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 등록지사코드 | STRING | 50 |
| 관리지점명 | STRING | 100 |
| 보험사지점명 | STRING | 120 |
| 관리지점장 | STRING | 120 |
| 휴대폰 | STRING | 50 |
| 담당총무 | STRING | 50 |
| 연락처 | STRING | 50 |
| FAX | STRING | 50 |
| 아이디 | STRING | 50 |
| 패스워드 | STRING | 50 |
| 인증번호 | STRING | 50 |
| 설계매니저 | STRING | 200 |
| 비고 | STRING | 500 |
| 점포코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |

### `ds_list_upload_ex` (17 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 등록지사코드 | STRING | 50 |
| 관리지점명 | STRING | 100 |
| 보험사지점명 | STRING | 120 |
| 관리지점장 | STRING | 120 |
| 휴대폰 | STRING | 50 |
| 담당총무 | STRING | 50 |
| 연락처 | STRING | 50 |
| FAX | STRING | 50 |
| 아이디 | STRING | 50 |
| 패스워드 | STRING | 50 |
| 인증번호 | STRING | 50 |
| 설계매니저 | STRING | 200 |
| 비고 | STRING | 500 |

### `innerdataset` (6 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (14)
- `stc_40`: 15
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_04`: 10
- `stc_23`: 5
- `sta_FP`: 지점구분
- `stc_05`: 15
- `sta_FP00`: 폐쇄여부
- `sta_FP01`: 보험사
- `st_STitle`: 신청현황
- `sta_gridListCnt_search`: [총 <b v='true'>0</b> 건]
- `sta_gridListCnt_upload`: [총 <b v='true'>0</b> 건]

### Input Controls (4)
- **Edit** (1): edt_gbn
- **Combo** (3): Combo00, Combo01, cbo_insure

### Combo/Radio Options
- **Combo00** (Combo): EMM=지점명 | CD=관리지점코드
- **Combo01** (Combo): -전체- | T=유지지점 | F=폐쇄지점
- **cbo_insure** (Combo): -전체- | T=유지지점 | F=폐쇄지점

### Grid Columns

**`exgrid_search` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 협회지점코드 | 협회지점번호 |  |
| 4 | 보험사 | 보험사코드 |  |
| 5 | 지점코드 | 등록지사코드 |  |
| 6 | 관리지점명 | 관리지점명 |  |
| 7 | 보험사지점명 | 보험사지점명 |  |
| 8 | 지점장명 | 관리지점장 |  |
| 9 | 지점장연락처 | 휴대폰 |  |
| 10 | 지점상태 | 사용여부 |  |
| 11 | 총무 | 담당총무 |  |
| 12 | 지점전화 | 연락처 |  |
| 13 | FAX | FAX |  |
| 14 | 아이디 | 아이디 |  |
| 15 | 패스워드 | 패스워드 |  |
| 16 | 인증번호 | 인증번호 |  |
| 17 | 비고 | 비고 |  |
|  | 사업단 | 사업단명 |  |

**`exgrid_search_excel` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부코드 | 본부 |  |
| 3 | 본부 | 본부명 |  |
| 4 | 지점코드 | 지점 |  |
| 5 | 지점 | 지점명 |  |
| 6 | 협회지점코드 | 협회지점번호 |  |
| 7 | 보험사 | 보험사명 |  |
| 8 | 지점코드 | 등록지사코드 |  |
| 9 | 관리지점명 | 관리지점명 |  |
| 10 | 보험사지점명 | 보험사지점명 |  |
| 11 | 지점장명 | 관리지점장 |  |
| 12 | 지점장연락처 | 휴대폰 |  |
| 13 | 지점상태 | 사용여부 |  |
| 14 | 총무 | 담당총무 |  |
| 15 | 지점전화 | 연락처 |  |
| 16 | FAX | FAX |  |
| 17 | 아이디 | 아이디 |  |
| 18 | 패스워드 | 패스워드 |  |
| 19 | 인증번호 | 인증번호 |  |
| 20 | 비고 | 비고 |  |
|  | 사업단코드 | 사업단 |  |

**`exgrid_upload` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 보험사 | 보험사명 |  |
| 4 | 지점코드 | 등록지사코드 |  |
| 5 | 관리지점명 | 관리지점명 |  |
| 6 | 보험사지점명 | 보험사지점명 |  |
| 7 | 지점장명 | 관리지점장 |  |
| 8 | 지점장연락처 | 휴대폰 |  |
| 9 | 총무 | 담당총무 |  |
| 10 | 지점전화 | 연락처 |  |
| 11 | FAX | FAX |  |
| 12 | 아이디 | 아이디 |  |
| 13 | 패스워드 | 패스워드 |  |
| 14 | 인증번호 | 인증번호 |  |
| 15 | 설계매니저 | 설계매니저 |  |
| 16 | 비고 | 비고 |  |
| 17 | 점포코드 | 점포코드 |  |
| 18 | 보험사코드 | 보험사코드 |  |
|  | 사업단 | 사업단명 |  |

**`exgrid_upload_ex` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 보험사 | 보험사명 |  |
| 4 | 지점코드 | 등록지사코드 |  |
| 5 | 관리지점명 | 관리지점명 |  |
| 6 | 보험사지점명 | 보험사지점명 |  |
| 7 | 지점장명 | 관리지점장 |  |
| 8 | 지점장연락처 | 휴대폰 |  |
| 9 | 총무 | 담당총무 |  |
| 10 | 지점전화 | 연락처 |  |
| 11 | FAX | FAX |  |
| 12 | 아이디 | 아이디 |  |
| 13 | 패스워드 | 패스워드 |  |
| 14 | 인증번호 | 인증번호 |  |
| 15 | 설계매니저 | 설계매니저 |  |
| 16 | 비고 | 비고 |  |
|  | 사업단 | 사업단명 |  |

### Buttons (10)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_ExcelUP`: **보험사지점코드관리(본사) 엑셀파일 업로드** → `btn_ExcelUP_onclick`
- `btn_ExcelFormDown`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_tab_upload_save`: **저장** → `Tab00_tabpage2_btn_tab5_save_onclick`
- `btn_del`: **행삭제** → `Tab00_tab_upload_btn_del_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[business]** `sDeptLevel != '4'` → 지점에서만 지점코드 관리가 가능합니다.!!
