# Risk\RiskContractCheckListRank.xfdl

## API Calls (2)

**1. line 118** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 175** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_input` (9 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 시작일자 | STRING | 8 |
| 종료일자 | STRING | 8 |
| 관련사원코드 | STRING | 10 |
| 검사종류 | STRING | 10 |
| 검사기관 | STRING | 10 |
| 진행상태_검사중 | STRING | 10 |
| 진행상태_검사완료 | STRING | 256 |
| 진행상태_개선요구 | STRING | 256 |

### `ds_list` (28 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 10 |
| 이력등록일 | STRING | 8 |
| 진행상태 | STRING | 2 |
| 검사시작일 | STRING | 8 |
| 검사종료일 | STRING | 8 |
| 검사종류 | STRING | 2 |
| 검사기관 | STRING | 2 |
| 검사원 | STRING | 100 |
| 점검중점사항 | STRING | 200 |
| 점검대상_시작일자 | STRING | 8 |
| 점검대상_종료일자 | STRING | 8 |
| 대상단위 | STRING | 2 |
| 지점 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 결과통보일 | STRING | 8 |
| 개선계획제출일 | STRING | 8 |
| 서류첨부명 | STRING | 50 |
| 서류첨부경로 | STRING | 100 |
| 대상_사업단 | STRING | 10 |
| 대상_사업단명 | STRING | 80 |
| 대상_본부 | STRING | 10 |
| 대상_본부명 | STRING | 80 |
| 대상_지점 | STRING | 10 |
| 대상_지점명 | STRING | 80 |
| 사원명 | STRING | 40 |
| 위촉일자 | STRING | 8 |
| 해촉일자 | STRING | 8 |
| 재직구분명 | STRING | 100 |

## UI Components

### Labels (30)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_03`: 5
- `sta_mngGubun`: 관련임직원
- `stc_08`: 15
- `sta_date01`: 등록년월
- `stc_10`: 15
- `sta_insureNum`: 검사기관
- `stc_12`: 15
- `stc_18`: 5
- `stc_20`: 5
- `stc_37`: 10
- `stc_05`: 20
- `stc_17`: 20
- `stc_19`: 20
- `stc_22`: 20
- `sta_insure00`: 검사종류
- `stc_28`: 15
- `sta_insureNum00`: 진행상태
- `stc_38`: 15
- `stc_39`: 5
- `stc_44`: 20
- `stc_02`: 15
- `stc_04`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_40`: 15
- `stc_00`: 3

### Input Controls (7)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm
- **Combo** (2): cbo_TestType, cbo_TestAgency
- **CheckBox** (3): CheckBox00, CheckBox02, CheckBox01

### UI ↔ Dataset Bindings (2)
- `div_search.edt_sawon_cd.value` ↔ `ds_input.관련사원코드`
- `div_search.edt_sawon_nm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 등록일 | 이력등록일 |  |
| 1 |  | 이력등록일 |  |
| 1 |  | 이력등록일 |  |
| 2 | 진행상태 | 진행상태 |  |
| 3 | 검사시작일 | 검사시작일 |  |
| 4 | 검사종료일 | 검사종료일 |  |
| 5 | 검사종류 | 검사종류 |  |
| 6 | 검사기관 | 검사기관 |  |
| 7 | 검사원 | 검사원 |  |
| 8 | 점검중점사항 | 점검중점사항 |  |
| 9 | 점검대상기간 | 점검대상_시작일자 |  |
| 11 | 점검대상 | 대상단위 |  |
| 11 | 대상단위 | 대상단위 |  |
| 12 | 사업단 | 대상_사업단명 |  |
| 13 | 본부 | 대상_본부명 |  |
| 14 |  | 대상_지점명 |  |
| 16 |  | 사원코드 |  |
| 18 | 사원명 | 사원명 |  |
| 19 | 위촉일 | 위촉일자 |  |
| 20 | 해촉일 | 해촉일자 |  |
| 21 | 재직구분 | 재직구분명 |  |
| 22 | 결과통보일 | 결과통보일 |  |
| 23 | 개선계획제출일 | 개선계획제출일 |  |
| 24 | 서류첨부 | 다운 |  |
|  | 일련번호 | 일련번호 |  |
|  | 지점 | 일련번호 |  |
|  | 사원코드 | 일련번호 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (10)

- **[business]** `!comSys.showMsg(" 엑셀 다운로드 작업을 진행하시겠습니까?","Q"))return; comSys.exportExcel2(exGrid` → 선택한 col==>
- **[business]** `!comSys.showMsg(" 엑셀 다운로드 작업을 진행하시겠습니까?","Q"))return; comSys.exportExcel2(exGrid` → 지점이 바인딩된 col==>
- **[business]** `e.cell == colIdx+1` → 실행됏다
- **[business]** `e.cell == colIdx+1` → 실행됏다
- **[business]** `ds_list.getRowType(e.row) == Dataset.ROWTYPE_INSERT` → 정보 등록후 파일등록이 가능합니다.
- **[required]** `!Base.isEmpty(ds_list.getColumn(ds_list.rowposition,"서류첨부명"))` → 기등록 파일 삭제 후 재첨부하세요.
- **[business]** `ds_list.getRowType(e.row) == Dataset.ROWTYPE_INSERT` → 정보 등록후 파일삭제가 가능합니다.
- **[required]** `Base.isEmpty(nFileNM)` → 내려받을 자료가 없습니다.
- **[business]** `!rtn` → 다운로드중 오류 발생
- **[business]** `!rtn` → 파일을 성공적으로 다운로드했습니다.
