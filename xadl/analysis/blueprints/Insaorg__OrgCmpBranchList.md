# Insaorg\OrgCmpBranchList.xfdl

## API Calls (4)

**1. line 76** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 94** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list_tab=ds_output

**3. line 144** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**4. line 183** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list_tab:U

## DTOs (Datasets)

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 구분 | STRING | 256 |
| 구분내용 | STRING | 256 |
| 지점명 | STRING | 256 |

### `ds_list` (21 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터팀 | STRING | 256 |
| 직상점포코드 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 직책담당업무 | STRING | 256 |
| 성명 | STRING | 256 |
| 휴대폰 | STRING | 256 |
| 전화번호 | STRING | 256 |
| 팩스 | STRING | 256 |
| 이메일 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 상세주소 | STRING | 256 |
| 비고 | STRING | 256 |
| 등록사원코드 | STRING | 256 |
| 등록일자 | STRING | 256 |
| 수정사원코드 | STRING | 256 |
| 수정일자 | STRING | 256 |

### `ds_list_tab` (24 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터팀 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 담당사원코드 | STRING | 256 |
| 성명 | STRING | 256 |
| 휴대폰 | STRING | 256 |
| 전화번호 | STRING | 256 |
| 팩스 | STRING | 256 |
| 이메일 | STRING | 256 |
| 비고 | STRING | 256 |
| 등록사원코드 | STRING | 256 |
| 등록일자 | STRING | 256 |
| 수정사원코드 | STRING | 256 |
| 수정일자 | STRING | 256 |
| 회계 | STRING | 256 |
| 인사 | STRING | 256 |
| 수수료 | STRING | 256 |
| 계약 | STRING | 256 |
| 민원 | STRING | 256 |
| 준법 | STRING | 256 |
| 보증 | STRING | 256 |
| 재직구분 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (23)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 5
- `stc_35`: 10
- `stc_00`: 15
- `stc_01`: 10
- `sta_cdAuthority01`: 구분
- `stc_04`: 15
- `stc_02`: 15
- `sta_cdAuthority00`: 지점명
- `stc_03`: 15
- `stc_01`: 10
- `stc_00`: 10
- `stc_03`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 연락망
- `st_STitle`: 연락망
- `stc_01`: 10
- `stc_00`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_03`: 15
- `Static00`: ※ 본인 소속 사업단 스탭 연락망이 조회됩니다
- `stc_01`: 15

### Input Controls (3)
- **Edit** (2): edt_JumpoNm, edt_JumpoNm00
- **Combo** (1): cbo_cdZone

### Combo/Radio Options
- **cbo_cdZone** (Combo): 성명=성명 | 전화번호=직통전화 | 이메일=네이트온 | 팩스=FAX

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 사원코드 | 담당사원코드 |  |
| 4 | 직책/담당업무 | 성명 |  |
| 4 | 성명 | 성명 |  |
| 5 | 성명 |  |  |
| 6 | 직통TEL | 재직구분 |  |
| 6 | 재직구분 | 재직구분 |  |
| 7 | FAX | 휴대폰 |  |
| 7 | H.P | 휴대폰 |  |
| 8 | 이메일(네이트온 메신저) | 전화번호 |  |
| 8 | 직통TEL | 전화번호 |  |
| 9 | FAX | 팩스 |  |
| 10 | 비고 | 이메일 |  |
| 10 | 이메일(네이트온메신저) | 이메일 |  |
| 11 | 최종수정일 | 회계 |  |
| 11 | 직무선택 (중복가능) | 회계 |  |
| 25 | 비고 | 비고 |  |
| 26 | 최종수정일 | 수정일자 |  |
|  | 사업단 | 사업단명 |  |
|  | 사업단 | 사업단명 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 직책/담당업무 | 담당사원코드 |  |
| 3 | 사원코드 | 담당사원코드 |  |
| 4 | 성명 | 성명 |  |
| 4 | 성명 | 성명 |  |
| 5 | 직통TEL | 재직구분 |  |
| 5 | 재직구분 | 재직구분 |  |
| 6 | FAX | 휴대폰 |  |
| 6 | H.P | 휴대폰 |  |
| 7 | 이메일(네이트온 메신저) | 전화번호 |  |
| 7 | 직통TEL | 전화번호 |  |
| 8 | 비고 | 팩스 |  |
| 8 | FAX | 팩스 |  |
| 9 | 최종수정일 | 이메일 |  |
| 9 | 이메일(네이트온메신저) | 이메일 |  |
| 10 | 직무선택 (중복가능) | 회계 |  |
| 24 | 비고 | 비고 |  |
| 25 | 최종수정일 | 수정일자 |  |
|  | 사업단 | 사업단명 |  |
|  | 사업단 | 사업단명 |  |

### Buttons (10)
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

### Popups (1)
- `pdp_commonBtn`: url=``
