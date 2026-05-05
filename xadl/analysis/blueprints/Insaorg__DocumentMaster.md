# Insaorg\DocumentMaster.xfdl

## API Calls (3)

**1. line 102** — callback: `fn_afterSearch`
- args: `업적년월=202006`
- inDatasets: ds_input=ds_input
- outDatasets: outDs+"=ds_output"

**2. line 120** — callback: `fn_afterSearchGbn`
- outDatasets: ds_channelGbn=ds_output

**3. line 193** — callback: `fn_afterSave`
- args: `"업무구분="+workGbn`
- inDatasets: ds_input="+inDs+":U

## DTOs (Datasets)

### `ds_docChkList` (29 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 1 |
| 일련번호 | BIGDECIMAL | 20 |
| 행랑발송일 | STRING | 10 |
| 수령예정일 | STRING | 10 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 발송사원코드 | STRING | 10 |
| 발송사원명 | STRING | 40 |
| 발송형태 | STRING | 10 |
| 발송건수 | INT | 11 |
| 발송상세사항 | STRING | 200 |
| 수령구분 | STRING | 10 |
| 수령사업단 | STRING | 160 |
| 수령본부 | STRING | 256 |
| 수령지점 | STRING | 256 |
| 수령점포코드 | STRING | 256 |
| 수령상세 | STRING | 200 |
| 수령인 | STRING | 100 |
| 수령비고 | STRING | 200 |
| 수령여부 | STRING | 10 |
| 수령일자 | STRING | 10 |
| 확인비고 | STRING | 200 |
| 확인사원코드 | STRING | 10 |
| 확인사원명 | STRING | 40 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 23 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 23 |

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 일자구분 | STRING | 20 |
| 시작일자 | STRING | 10 |
| 종료일자 | STRING | 10 |
| 수령여부 | STRING | 10 |
| 점포코드 | STRING | 20 |
| 업무구분 | STRING | 256 |

### `ds_regList` (28 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | BIGDECIMAL | 20 |
| 행랑발송일 | STRING | 10 |
| 수령예정일 | STRING | 10 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 발송사원코드 | STRING | 10 |
| 발송사원명 | STRING | 40 |
| 발송형태 | STRING | 10 |
| 발송건수 | INT | 11 |
| 발송상세사항 | STRING | 200 |
| 수령구분 | STRING | 10 |
| 수령점포코드 | STRING | 256 |
| 수령상세 | STRING | 200 |
| 수령인 | STRING | 100 |
| 수령비고 | STRING | 200 |
| 수령여부 | STRING | 10 |
| 수령일자 | STRING | 10 |
| 확인비고 | STRING | 200 |
| 확인사원코드 | STRING | 10 |
| 확인사원명 | STRING | 40 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 23 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 23 |
| 수령사업단 | STRING | 256 |
| 수령본부 | STRING | 256 |
| 수령지점 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (19)
- `stc_35`: 10
- `stc_10`: 15
- `stc_18`: 20
- `stc_04`: 10
- `stc_00`: 15
- `sta_chkYn`: 수령여부
- `stc_01`: 15
- `stc_02`: 15
- `sta_dept`: 조직
- `stc_03`: 15
- `stc_23`: 5
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3
- `sta_chkYn`: 수령여부
- `stc_01`: 15
- `stc_00`: 15

### Input Controls (3)
- **Combo** (3): cbo_dateGbn, cbo_chkYn, cbo_chkYn

### Combo/Radio Options
- **cbo_dateGbn** (Combo): 행랑발송일=행랑발송일 | 수령예정일=수령예정일 | 수령일자=수령일자

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 행랑발송일 |  |  |
| 1 | NO |  |  |
| 2 | 수령예정일 | 행랑발송일 |  |
| 2 | 행랑발송일 | 행랑발송일 |  |
| 3 | 발송정보 | 수령예정일 |  |
| 3 | 사업단 | 수령예정일 |  |
| 3 | 수령예정일 | 수령예정일 |  |
| 4 | 본부 | 사업단명 |  |
| 4 | 발송정보 | 사업단명 |  |
| 4 | 사업단 | 사업단명 |  |
| 5 | 지점 | 본부명 |  |
| 5 | 본부 | 본부명 |  |
| 6 | 사원코드 | 지점명 |  |
| 6 | 지점 | 지점명 |  |
| 7 | 사원명 | 발송사원코드 |  |
| 7 | 사원코드 | 발송사원코드 |  |
| 8 |  | 발송사원명 |  |
| 8 | 사원명 | 발송사원명 |  |
| 9 | 형태 | 발송형태 |  |
| 9 | 형태 | 발송형태 |  |
| 10 | 건수 | 발송건수 |  |
| 10 | 건수 | 발송건수 |  |
| 11 | 발송상세사항 | 발송상세사항 |  |
| 11 | 발송상세사항 | 발송상세사항 |  |
| 12 | 수령정보 | 수령구분 |  |
| 12 | 구분 | 수령구분 |  |
| 12 | 수령정보 | 수령구분 |  |
| 12 | 구분 | 수령구분 |  |
| 13 | 사업단 | 수령사업단 |  |
| 13 | 수령사업단 | 수령사업단 |  |
| 14 | 본부 | 수령본부 |  |
| 14 | 수령본부 | 수령본부 |  |
| 15 | 지점 | 수령지점 |  |
| 15 | 수령지점 | 수령지점 |  |
| 16 |  | 수령상세 |  |
| 16 | 수령상세 | 수령상세 |  |
| 17 | 수령상세 | 수령인 |  |
| 17 | 수령인 | 수령인 |  |
| 18 | 수령인 | 수령비고 |  |
| 18 | 비고 | 수령비고 |  |
| 19 | 비고 | 수령여부 |  |
| 19 | 수령확인 | 수령여부 |  |
| 19 | 수령여부 | 수령여부 |  |
| 20 | 수령확인 | 수령일자 |  |
| 20 | 수령여부 | 수령일자 |  |
| 20 | 수령일자 | 수령일자 |  |
| 21 | 수령일자 | 확인비고 |  |
| 21 | 비고 | 확인비고 |  |
| 22 | 비고 | 확인사원코드 |  |
| 22 | 확인자 | 확인사원코드 |  |
| 23 | 확인자 | 확인사원명 |  |
| 24 |  |  |  |
|  | NO | 체크 |  |
|  |  | 체크 |  |

### Buttons (9)
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_03`: **일괄적용** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (4)

- **[range]** `fRow > -1` → 이미 수령완료된 문서가 존재합니다. 수령여부 재조회 후 처리하세요.
- **[required]** `Base.isEmpty(chkYn) \|\| chkYn == "신청"` → 적용할 수령상태를 선택하세요.
- **[range]** `fRow < 0` → 적용할 문서를 선택하세요.
- **[business]** `tpgId.name == "tpg_docChkList" && !(gv_AuthCode == '00001' \|\| gv_AuthCode == '00` → 본사/사업단/지점 권한입니다.
