# Insaorg\OrgInsureJijumF.xfdl

## API Calls (1)

**1. line 77** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 20 |
| 조건 | STRING | 10 |
| 입력조건 | STRING | 100 |
| 폐쇄여부 | STRING | 1 |
| 보험사코드 | STRING | 256 |

### `ds_list` (21 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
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
- `st_STitle`: 신청현황
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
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

### Input Controls (4)
- **Edit** (1): edt_gbn
- **Combo** (3): Combo00, Combo01, cbo_insure

### Combo/Radio Options
- **Combo00** (Combo): EMM=지점명 | CD=관리지점코드
- **Combo01** (Combo): -전체- | T=유지지점 | F=폐쇄지점
- **cbo_insure** (Combo): -전체- | T=유지지점 | F=폐쇄지점

### Grid Columns

**`exGrid00` (format=`default`)**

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

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_del`: **행삭제** → `fn_delete`
- `btn_add`: **행추가** → `fn_new`

### Popups (1)
- `pdp_commonBtn`: url=``
