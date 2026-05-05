# Insaorg\SocietyHYList.xfdl

## API Calls (2)

**1. line 85** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 228** — callback: `fn_afterCdDept`
- args: `구분=AL`
- outDatasets: ds_cdDept=ds_output

## DTOs (Datasets)

### `ds_cdDept` (4 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 50 |
| 점포분류 | STRING | 10 |
| 직상점포코드 | STRING | 10 |

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 255 |
| 협회등록유무 | STRING | 255 |
| 점포명 | STRING | 256 |

### `ds_list` (23 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지사명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 지역명 | STRING | 100 |
| 지역코드 | STRING | 10 |
| 평수 | STRING | 20 |
| 우편번호 | STRING | 6 |
| 주소 | STRING | 450 |
| 휴대폰 | STRING | 20 |
| 전화번호 | STRING | 20 |
| 팩스번호 | STRING | 20 |
| 관리책임자 | STRING | 50 |
| 책임자생년월일 | STRING | 10 |
| 소속설계사수 | INT | 11 |
| 유자격자수 | INT | 11 |
| 협회신고구분 | STRING | 10 |
| 협회신고일 | STRING | 8 |
| 협회폐쇄일 | STRING | 8 |
| 협회지점번호 | STRING | 10 |
| 협회등록지점장명 | STRING | 40 |
| 협회등록지점장휴대폰 | STRING | 30 |
| TM영업여부 | STRING | 1 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (17)
- `stc_40`: 15
- `st_STitle`: 협회등록점포현황
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 5
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority00`: 협회등록여부
- `stc_01`: 10
- `stc_03`: 15
- `stc_04`: 15
- `stc_05`: 15
- `stc_17`: 15
- `sta_Search02`: 지점명
- `stc_18`: 15

### Input Controls (2)
- **Edit** (1): edt_JumpoNm
- **Combo** (1): cbo_cdType

### Combo/Radio Options
- **cbo_cdType** (Combo): - 전체 - | T=등록 | F=폐점

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 지역 | 지역명 |  |
| 5 | 지역
 코드 | 지역코드 |  |
| 6 | 면적 | 평수 |  |
| 7 | 우편번호 | 우편번호 |  |
| 8 | 주소 | 주소 |  |
| 9 | 연락처 | 전화번호 |  |
| 10 | 관리 책임자 | 관리책임자 |  |
| 10 | 성명 | 관리책임자 |  |
| 11 | 생년월일 | 책임자생년월일 |  |
| 12 | 소속
 설계사수 | 소속설계사수 |  |
| 13 | 유자격자수 | 유자격자수 |  |
| 14 |  | 협회신고구분 |  |
| 14 | 구분 | 협회신고구분 |  |
| 15 | 신고일 | 협회신고일 |  |
| 16 | 폐점일 | 협회폐쇄일 |  |
| 17 | 지점코드 | 협회지점번호 |  |
| 18 | 지점장 | 협회등록지점장명 |  |
| 19 | 휴대폰 | 협회등록지점장휴대폰 |  |
| 20 | TM영업여부 | TM영업여부 |  |
|  | No |  |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 지역 | 지역명 |  |
| 5 | 지역
 코드 | 지역코드 |  |
| 6 | 면적 | 평수 |  |
| 7 | 우편번호 | 우편번호 |  |
| 8 | 주소 | 주소 |  |
| 9 | 연락처 | 전화번호 |  |
| 10 | 관리 책임자 | 관리책임자 |  |
| 10 | 성명 | 관리책임자 |  |
| 11 | 생년월일 | 책임자생년월일 |  |
| 12 | 소속
 설계사수 | 소속설계사수 |  |
| 13 | 유자격자수 | 유자격자수 |  |
| 14 |  | 협회신고구분 |  |
| 14 | 구분 | 협회신고구분 |  |
| 15 | 신고일 | 협회신고일 |  |
| 16 | 폐점일 | 협회폐쇄일 |  |
| 17 | 지점코드 | 협회지점번호 |  |
| 18 | 지점장 | 협회등록지점장명 |  |
| 19 | 휴대폰 | 협회등록지점장휴대폰 |  |
| 20 | TM영업여부 | TM영업여부 |  |
|  | No |  |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_excelDown`: **엑셀다운로드 (조직명 모두표시)** → `btn_ExcelFormDown_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
