# Risk\Report_01.xfdl

## API Calls (3)

**1. line 80** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 135** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_genDate=ds_output

**3. line 167** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_genDate` (2 cols)

| Column | Type | Size |
|---|---|---|
| 최종년도 | STRING | 256 |
| 최종분기 | STRING | 256 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 기준년도 | STRING | 256 |
| 기준분기 | STRING | 256 |

### `ds_list` (15 cols)

| Column | Type | Size |
|---|---|---|
| 순번 | STRING | 256 |
| 지점명 | STRING | 256 |
| 지역 | STRING | 256 |
| 지역코드 | STRING | 256 |
| 주소 | STRING | 256 |
| 연락처 | STRING | 256 |
| 관리책임자 | STRING | 256 |
| 책임자생년월일 | STRING | 256 |
| 소속설계사수 | STRING | 256 |
| 유자격자수 | STRING | 256 |
| 협회등록구분 | STRING | 256 |
| 협회신고일 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 대표자 | STRING | 256 |
| TM영업여부 | STRING | 256 |

## UI Components

### Labels (11)
- `stc_40`: 15
- `stc_09`: 20
- `stc_35`: 10
- `stc_27`: 10
- `sta_FP03`: 최종추출년월 : 
- `sta_riceiveDT00`: 기준분기
- `stc_00`: 15
- `stc_01`: 15
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `st_STitle`: 법인보험대리점 현황

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단명 | 사업단명 |  |
| 2 | 지점명 | 지점명 |  |
| 3 | 지역 | 지역 |  |
| 4 | 지역코드 | 지역코드 |  |
| 5 | 주소 | 주소 |  |
| 6 | 연락처 | 연락처 |  |
| 7 | 관리책임자 | 관리책임자 |  |
| 7 | 성명 | 관리책임자 |  |
| 8 | 생년월일 | 책임자생년월일 |  |
| 9 | 소속
 설계사수 | 소속설계사수 |  |
| 10 | 유자격자수 | 유자격자수 |  |
| 11 | 협회 신고사항 | 협회등록구분 |  |
| 11 | 구분 | 협회등록구분 |  |
| 12 | 신고일 | 협회신고일 |  |
| 13 | 지점코드 | 지점코드 |  |
| 14 | 대표자 | 대표자 |  |
| 15 | TM영업여부 | TM영업여부 |  |
|  | 순번 |  |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **법인보험대리점 현황 추출** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
