# Insaorg\QualifiedFpReg.xfdl

## API Calls (4)

**1. line 178** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 223** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 254** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**4. line 341** — callback: ``
- args: `구분=s1 구분2=s2`
- outDatasets: ds_syAuth=ds_output", ds_orgAuth=ds_output2

## DTOs (Datasets)

### `ds_hyup` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_input` (9 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 일자구분 | STRING | 256 |
| 신청시작일 | STRING | 256 |
| 신청종료일 | STRING | 256 |
| 신청구분 | STRING | 256 |
| 신청항목 | STRING | 256 |
| 협회 | STRING | 256 |
| 우편발송여부 | STRING | 256 |

### `ds_list` (23 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 256 |
| 협회반영일 | STRING | 256 |
| 조회가능일 | STRING | 256 |
| 신청구분 | STRING | 256 |
| 신청항목 | STRING | 256 |
| 협회구분 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 사업단 | STRING | 256 |
| 본부명 | STRING | 256 |
| 본부 | STRING | 256 |
| 지점명 | STRING | 256 |
| 지점 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 변경전_협회지점명 | STRING | 256 |
| 변경전_협회지점코드 | STRING | 256 |
| 변경후_협회지점명 | STRING | 256 |
| 변경후_협회지점코드 | STRING | 256 |
| 신청보험사 | STRING | 256 |
| 비고 | STRING | 256 |
| 우편발송일 | STRING | 256 |
| 신청일자 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (25)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_03`: 15
- `stc_04`: 10
- `sta_FP`: 사원
- `stc_05`: 15
- `sta_type`: 신청구분
- `stc_01`: 15
- `sta_state`: 신청항목
- `stc_02`: 15
- `stc_07`: 15
- `sta_issue`: 협회
- `stc_06`: 15
- `stc_08`: 15
- `stc_10`: 15
- `stc_11`: 20
- `stc_12`: 20
- `stc_40`: 15
- `stc_23`: 5
- `st_STitle`: 유자격자신청관리
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (7)
- **Edit** (2): edt_FPnm, edt_FPcd
- **Combo** (4): cbo_sGbn, cbo_sOption, cbo_issue, Combo00
- **CheckBox** (1): CheckBox00

### Combo/Radio Options
- **cbo_issue** (Combo): - 전체 - | 01=생보사 | 02=손보사
- **Combo00** (Combo): 01=우편발송일 | 02=협회반영일

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | NO | (expr) |  |
| 2 | 협회반영일 | 협회반영일 |  |
| 3 | 조회가능일 | 조회가능일 |  |
| 4 | 신청구분 | 신청구분 |  |
| 5 | 신청항목 | 신청항목 |  |
| 6 | 협회구분 | 협회구분 |  |
| 7 | 사원정보 | 사업단명 |  |
| 7 | 사업단명 | 사업단명 |  |
| 8 | 본부명 | 본부명 |  |
| 9 | 지점명 | 지점명 |  |
| 10 | 사원코드 | 사원코드 |  |
| 11 | 사원명 | 사원명 |  |
| 12 |  |  |  |
| 13 | 주민번호 | 주민번호 | ######-####### |
| 14 | 변경전 | 변경전_협회지점명 |  |
| 14 | 협회지점명 | 변경전_협회지점명 |  |
| 15 | 협회지점코드 | 변경전_협회지점코드 |  |
| 16 | 변경후 | 변경후_협회지점명 |  |
| 16 | 협회지점명 | 변경후_협회지점명 |  |
| 17 | 협회지점코드 | 변경후_협회지점코드 |  |
| 19 | 신청상세 | 신청보험사 |  |
| 19 | 신청보험사 | 신청보험사 |  |
| 20 | 비고 | 비고 |  |
| 21 | 우편발송일 | 우편발송일 |  |
| 22 | 신청일자 | 신청일자 |  |
|  |  | CHK |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 협회반영일 | 협회반영일 |  |
| 2 | 조회가능일 | 조회가능일 |  |
| 3 | 신청구분 | 신청구분 |  |
| 4 | 신청항목 | 신청항목 |  |
| 5 | 협회구분 | 협회구분 |  |
| 6 | 사원정보 | 사업단명 |  |
| 6 | 사업단명 | 사업단명 |  |
| 7 | 본부명 | 본부명 |  |
| 8 | 지점명 | 지점명 |  |
| 9 | 사원코드 | 사원코드 |  |
| 10 | 사원명 | 사원명 |  |
| 11 | 주민번호 | 주민번호 | ######-####### |
| 12 | 변경전 | 변경전_협회지점명 |  |
| 12 | 협회지점명 | 변경전_협회지점명 |  |
| 13 | 협회지점코드 | 변경전_협회지점코드 |  |
| 14 | 변경후 | 변경후_협회지점명 |  |
| 14 | 협회지점명 | 변경후_협회지점명 |  |
| 15 | 협회지점코드 | 변경후_협회지점코드 |  |
| 16 | 신청상세 | 신청보험사 |  |
| 16 | 신청보험사 | 신청보험사 |  |
| 17 | 비고 | 비고 |  |
| 18 | 우편발송일 | 우편발송일 |  |
| 19 | 신청일자 | 신청일자 |  |
|  | NO | (expr) |  |

### Buttons (10)
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_03`: **체크된 우편발송일 일괄변경** → `Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
