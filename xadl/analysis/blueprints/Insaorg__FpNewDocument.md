# Insaorg\FpNewDocument.xfdl

## API Calls (4)

**1. line 131** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 192** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 441** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**4. line 622** — callback: `fn_afterDocuSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list2=ds_output

## DTOs (Datasets)

### `ds_YN` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 조회시작일 | STRING | 256 |
| 조회종료일 | STRING | 256 |
| 위촉상태 | STRING | 256 |
| 제출여부 | STRING | 256 |

### `ds_input00` (4 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 조회시작일 | STRING | 256 |
| 조회종료일 | STRING | 256 |

### `ds_list` (12 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 멘토명 | STRING | 256 |
| 멘토코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 위촉서류제출여부 | STRING | 256 |
| 위촉서류명 | STRING | 256 |
| 파일경로 | STRING | 256 |
| 위촉서류체크리스트 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 위촉상태 | STRING | 256 |

### `ds_list2` (7 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 위촉서류명 | STRING | 256 |
| 파일경로 | STRING | 256 |
| 일련번호 | STRING | 256 |

### `ds_result` (8 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 위촉서류명 | STRING | 256 |
| 파일경로 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 구분 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (21)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_23`: 5
- `stc_01`: 20
- `sta_dept`: 조직
- `stc_00`: 15
- `stc_08`: 15
- `sta_FP`: 입사일자
- `stc_02`: 15
- `sta_recruitFP`: 사원
- `stc_03`: 15
- `sta_recruitFP00`: 위촉상태
- `stc_04`: 15
- `sta_recruitFP01`: 제출여부
- `stc_05`: 15
- `stc_06`: 15
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `st_STitle`: 위촉서류 접수 현황

### Input Controls (4)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm
- **Combo** (2): cbo_sgbn, cbo_docuYN

### Combo/Radio Options
- **cbo_docuYN** (Combo): - 전체 - | Y=제출 | N=미제출

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원정보 | 사업단명 |  |
| 1 | 사업단명 | 사업단명 |  |
| 2 | 본부명 | 본부명 |  |
| 3 | 지점명 | 지점명 |  |
| 4 | 센터명 | 센터명 |  |
| 5 | 팀명 | 팀명 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 사원코드 | 사원코드 |  |
| 8 | 직책 | 직책 |  |
| 9 | 입사일자 | 위촉일자 |  |
| 10 | 위촉상태 | 위촉상태 |  |
| 11 |  | 위촉서류제출여부 |  |
| 11 | 위촉서류제출여부 | 위촉서류제출여부 |  |
| 12 | 건수 | 파일건수 |  |
|  |  | CHK |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 본부명 | 본부명 |  |
| 1 | 지점명 | 지점명 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 위촉서류명 | 위촉서류명 |  |
| 5 | 파일경로 | 파일경로 |  |
| 6 | 일련번호 | 일련번호 |  |
| 7 | 구분 | 구분 |  |

### Buttons (8)
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **위촉서류 일괄 다운로드** → `btn_making_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (5)

- **[business]** `ds_list.getColumn(ds_list.rowposition,"위촉서류제출여부") == "N"` → 제출된 서류가 없습니다.
- **[required]** `Base.isEmpty(ds_list.getColumn(0,"사원코드"))` → 대상사원정보가 없는 데이터가 있습니다. 조직정보에서 대상사원을 선택해야합니다.
- **[range]** `ds_list.getColumn(i, "파일건수") < 1` → 번째는 조회 스킵
- **[business]** `!rtn` → 다운로드중 오류 발생
- **[business]** `!rtn` → 다운로드중 오류 발생
