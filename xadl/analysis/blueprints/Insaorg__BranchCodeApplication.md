# Insaorg\BranchCodeApplication.xfdl

## API Calls (5)

**1. line 85** — callback: ``
- args: `MOD=A`
- outDatasets: ds_insureCD=ds_output

**2. line 144** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds+"=ds_output"

**3. line 196** — callback: `fn_afterSave`
- inDatasets: ds_input_detail=ds_list2:U

**4. line 389** — callback: ``
- outDatasets: ds_insureInfo=ds_output2

**5. line 421** — callback: ``
- inDatasets: ds_input=ds_inputExcel
- outDatasets: ds_DeptList=ds_output

## DTOs (Datasets)

### `ds_DeptList` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_TF` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 내용 | STRING | 256 |

### `ds_input` (8 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 신청구분 | STRING | 10 |
| 화면구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 본사미처리건 | STRING | 256 |
| 조회시작일 | STRING | 256 |
| 조회종료일 | STRING | 256 |
| 일자구분 | STRING | 256 |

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

### `ds_list` (16 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 256 |
| 점포코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 신청구분 | STRING | 256 |
| 신청일자 | STRING | 256 |
| 채널명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 협회코드 | STRING | 256 |
| 지역코드 | STRING | 256 |
| 신청보험사건수 | STRING | 256 |
| 완료건수 | STRING | 256 |
| 반려건수 | STRING | 256 |
| 미확인건수 | STRING | 256 |
| 비고 | STRING | 256 |
| 등록유무 | STRING | 256 |

### `ds_list2` (28 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 256 |
| 신청구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 신청일자 | STRING | 256 |
| 보험사지점코드 | STRING | 256 |
| 신청여부 | STRING | 256 |
| 서류제출여부 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 채널명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 협회등록코드 | STRING | 256 |
| 전화번호 | STRING | 256 |
| 팩스번호 | STRING | 256 |
| 지역코드 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 상세주소 | STRING | 256 |
| 지점장위촉코드 | STRING | 256 |
| 지점장명 | STRING | 256 |
| 지점장핸드폰 | STRING | 256 |
| 지점장사원코드 | STRING | 256 |
| 협회개설일 | STRING | 256 |
| 협회폐쇄일 | STRING | 256 |
| 비고 | STRING | 256 |
| 본사처리상태 | STRING | 256 |
| 본사처리내용 | STRING | 256 |
| 본사처리완료예정일 | STRING | 256 |

### `ds_list2_excel` (28 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 256 |
| 신청구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 신청일자 | STRING | 256 |
| 보험사지점코드 | STRING | 256 |
| 신청여부 | STRING | 256 |
| 서류제출여부 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 채널명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 협회등록코드 | STRING | 256 |
| 전화번호 | STRING | 256 |
| 팩스번호 | STRING | 256 |
| 지역코드 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 상세주소 | STRING | 256 |
| 지점장위촉코드 | STRING | 256 |
| 지점장명 | STRING | 256 |
| 지점장핸드폰 | STRING | 256 |
| 지점장사원코드 | STRING | 256 |
| 협회개설일 | STRING | 256 |
| 협회폐쇄일 | STRING | 256 |
| 비고 | STRING | 256 |
| 본사처리상태 | STRING | 256 |
| 본사처리내용 | STRING | 256 |
| 본사처리완료예정일 | STRING | 256 |

### `ds_list_excel` (15 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 256 |
| 점포코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 신청구분 | STRING | 256 |
| 신청일자 | STRING | 256 |
| 채널명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 협회코드 | STRING | 256 |
| 지역코드 | STRING | 256 |
| 신청보험사건수 | STRING | 256 |
| 완료건수 | STRING | 256 |
| 반려건수 | STRING | 256 |
| 미확인건수 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_sGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (18)
- `stc_40`: 15
- `st_STitle`: 보험사(생보) 지점코드 신청관리
- `stc_00`: 3
- `sta_dept00`: 신청구분
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_04`: 10
- `stc_23`: 5
- `stc_05`: 15
- `sta_dept01`: 보험사
- `stc_01`: 15
- `stc_02`: 15
- `stc_03`: 15
- `stc_06`: 15
- `stc_23`: 5
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (6)
- **Combo** (4): cbo_sGbn, cbo_insure, cbo_dateGbn, Combo00
- **CheckBox** (1): cbo_check
- **Calendar** (1): Calendar00

### Combo/Radio Options
- **cbo_dateGbn** (Combo): 완료예정일=완료예정일 | 신청일자=신청일자

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | NO | 신청구분 |  |
| 1 | 신청
 구분 | 신청구분 |  |
| 2 | 소속 | 채널명 |  |
| 2 | 사업단 | 채널명 |  |
| 2 | 소속 | 채널명 |  |
| 2 | 사업단 | 채널명 |  |
| 3 | 본부 | 본부명 |  |
| 3 | 본부 | 본부명 |  |
| 4 | 지점 | 지사명 |  |
| 4 | 지점 | 지사명 |  |
| 5 | 협회코드 | 보험사코드 |  |
| 5 | 보험사 | 보험사코드 |  |
| 6 | 지점전화번호 | 보험사지점코드 |  |
| 6 | 보험사지점코드 | 보험사지점코드 |  |
| 7 | 등록
 유무 | 서류제출여부 |  |
| 7 | 서류
 제출여부 | 서류제출여부 |  |
| 8 | 개설 처리상태 | 신청일자 |  |
| 8 | 신청건수 | 신청일자 |  |
| 8 | 신청일자 | 신청일자 |  |
| 9 | 완료건수 | 협회등록코드 |  |
| 9 | 협회코드 | 협회등록코드 |  |
| 10 | 반려건수 | 전화번호 |  |
| 10 | 전화번호 | 전화번호 |  |
| 11 | 미확인건수 | 팩스번호 |  |
| 11 | 팩스번호 | 팩스번호 |  |
| 12 | 폐쇄 처리상태 | 우편번호 |  |
| 12 | 신청건수 | 우편번호 |  |
| 12 | 주소 | 우편번호 |  |
| 12 | 우편번호 | 우편번호 |  |
| 13 | 완료건수 | 주소 |  |
| 13 | 주소 | 주소 |  |
| 14 | 반려건수 | 지점장위촉코드 |  |
| 14 | 지점장 정보 | 지점장위촉코드 |  |
| 14 | 위촉코드 | 지점장위촉코드 |  |
| 15 | 미확인건수 | 지점장명 |  |
| 15 | 성명 | 지점장명 |  |
| 16 | 핸드폰 | 지점장핸드폰 |  |
| 17 | 주민번호 | 지점장주민번호 | ######-####### |
| 18 | 협회개설일 | 협회개설일 |  |
| 19 | 협회폐쇄일 | 협회폐쇄일 |  |
| 19 | 핸드폰 | 협회폐쇄일 |  |
| 20 | 비고 | 비고 |  |
| 21 | 본사승인 | 본사처리상태 |  |
| 21 | 처리상태 | 본사처리상태 |  |
| 22 | 처리내용 | 본사처리내용 |  |
| 23 | 완료예정일 | 본사처리완료예정일 |  |
|  |  | CHK |  |
|  |  | CHK |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 보험사코드 |  |
| 1 | 보험사 | 보험사코드 |  |
| 2 | 지점 | 보험사지점코드 |  |
| 2 | 보험사지점코드 | 보험사지점코드 |  |
| 3 | 협회코드 | 신청일자 |  |
| 3 | 신청일자 | 신청일자 |  |
| 4 | 지점전화번호 | 신청여부 |  |
| 4 | 신청여부 | 신청여부 |  |
| 5 | 개설 처리상태 | 서류제출여부 |  |
| 5 | 신청건수 | 서류제출여부 |  |
| 5 | 서류
 제출여부 | 서류제출여부 |  |
| 6 | 완료건수 | 채널명 |  |
| 6 | 소속 | 채널명 |  |
| 6 | 사업단 | 채널명 |  |
| 7 | 반려건수 | 본부명 |  |
| 7 | 본부 | 본부명 |  |
| 8 | 미확인건수 | 지사명 |  |
| 8 | 지점 | 지사명 |  |
| 9 | 폐쇄 처리상태 | 협회등록코드 |  |
| 9 | 신청건수 | 협회등록코드 |  |
| 9 | 협회코드 | 협회등록코드 |  |
| 10 | 완료건수 | 전화번호 |  |
| 10 | 전화번호 | 전화번호 |  |
| 11 | 반려건수 | 팩스번호 |  |
| 11 | 팩스번호 | 팩스번호 |  |
| 12 | 미확인건수 | 지역코드 |  |
| 12 | 지역 | 지역코드 |  |
| 13 | 주소 | 우편번호 |  |
| 13 | 우편번호 | 우편번호 |  |
| 14 | 주소 | 주소 |  |
| 15 | 지점장 정보 | 지점장위촉코드 |  |
| 15 | 위촉코드 | 지점장위촉코드 |  |
| 16 | 성명 | 지점장명 |  |
| 17 | 핸드폰 | 지점장핸드폰 |  |
| 18 | 주민번호 | 지점장주민번호 | ######-####### |
| 19 | 협회개설일 | 협회개설일 |  |
| 20 | 협회폐쇄일 | 협회폐쇄일 |  |
| 21 | 비고 | 비고 |  |
| 22 | 본사승인 | 본사처리상태 |  |
| 22 | 처리상태 | 본사처리상태 |  |
| 23 | 처리내용 | 본사처리내용 |  |
| 24 | 완료예정일 | 본사처리완료예정일 |  |
|  | 소속 | 신청구분 |  |
|  | 사업단 | 신청구분 |  |
|  | 신청구분 | 신청구분 |  |

### Buttons (10)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **신규등록** → `btn_01_onclick`
- `btn_check`: **체크항목 일괄변경** → `Button00_onclick`
- `btn_date`: **완료예정일 반영** → `btn_state_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[business]** `Tab00.tabindex == 0` → 소속별조회 탭에서는 저장이 불가합니다.
