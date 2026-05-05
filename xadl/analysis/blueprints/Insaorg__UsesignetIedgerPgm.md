# Insaorg\UsesignetIedgerPgm.xfdl

## API Calls (2)

**1. line 103** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: outDs+"=ds_output"

**2. line 158** — callback: `fn_afterSave`
- args: `"업무구분="+workGbn`
- inDatasets: ds_input="+inDs+":U

## DTOs (Datasets)

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 등록구분 | STRING | 10 |
| 점포코드 | STRING | 15 |
| 시작일자 | STRING | 10 |
| 종료일자 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 처리상태 | STRING | 10 |

### `ds_ok` (24 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | BIGDECIMAL | 20 |
| 등록구분 | STRING | 10 |
| 사용일자 | STRING | 10 |
| 채널명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지사명 | STRING | 80 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 제출처구분 | STRING | 10 |
| 문서번호 | STRING | 15 |
| 항목 | STRING | 10 |
| 제출처 | STRING | 50 |
| 제출처상세 | STRING | 200 |
| 처리상태 | STRING | 10 |
| 처리상세 | STRING | 200 |
| 처리사원코드 | STRING | 10 |
| 처리사원명 | STRING | 40 |
| 처리일자 | STRING | 10 |
| 비고 | STRING | 200 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 23 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 23 |
| 체크 | STRING | 1 |

### `ds_reg` (23 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | BIGDECIMAL | 20 |
| 등록구분 | STRING | 10 |
| 사용일자 | STRING | 10 |
| 채널명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지사명 | STRING | 80 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 제출처구분 | STRING | 10 |
| 문서번호 | STRING | 15 |
| 항목 | STRING | 10 |
| 제출처 | STRING | 50 |
| 제출처상세 | STRING | 200 |
| 처리상태 | STRING | 10 |
| 처리상세 | STRING | 200 |
| 처리사원코드 | STRING | 10 |
| 처리일자 | STRING | 10 |
| 비고 | STRING | 200 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 23 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 23 |
| 체크 | STRING | 1 |

### `ds_st` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 코드명 | STRING | 256 |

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

### Labels (27)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `sta_state`: 처리상태
- `stc_02`: 15
- `stc_07`: 15
- `stc_01`: 3
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_date`: 사용일자
- `stc_03`: 15
- `stc_04`: 10
- `sta_FP`: 사원
- `stc_05`: 15
- `sta_state`: 처리상태
- `stc_02`: 15
- `stc_06`: 15
- `stc_11`: 20
- `stc_01`: 15
- `stc_07`: 15
- `sta_state00`: 등록구분
- `stc_10`: 15

### Input Controls (5)
- **Edit** (2): edt_nmEmp, edt_noEmp
- **Combo** (2): cbo_state, cbo_state
- **Radio** (1): rdo_gbn

### Combo/Radio Options
- **cbo_state** (Combo): -선택- | 승인=승인 | -전체- | 신청=신청 | 승인=승인
- **rdo_gbn** (Radio): 본사=본사 | 사업단=사업단

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 등록
 구분 |  |  |
| 1 | No |  |  |
| 2 | 사용일자 | 등록구분 |  |
| 2 | 등록
 구분 | 등록구분 |  |
| 3 | 사용자 | 사용일자 |  |
| 3 | 사업단 | 사용일자 |  |
| 3 | 사용일자 | 사용일자 |  |
| 4 | 본부 | 채널명 |  |
| 4 | 사용자 | 채널명 |  |
| 4 | 사업단 | 채널명 |  |
| 5 | 지점 | 본부명 |  |
| 5 | 본부 | 본부명 |  |
| 6 | 사원코드 | 지사명 |  |
| 6 | 지사 | 지사명 |  |
| 7 | 사원명 | 사원코드 |  |
| 7 | 사원코드 | 사원코드 |  |
| 8 |  | 사원명 |  |
| 8 | 사원명 | 사원명 |  |
| 9 | 사용처 | 제출처구분 |  |
| 9 | 제출처구분 | 제출처구분 |  |
| 9 | 사용처 | 제출처구분 |  |
| 9 | 제출처구분 | 제출처구분 |  |
| 10 | 문서번호 | 문서번호 |  |
| 10 | 문서번호 | 문서번호 |  |
| 11 | 항목 | 항목 |  |
| 11 | 항목 | 항목 |  |
| 12 | 제출처 | 제출처 |  |
| 12 | 제출처 | 제출처 |  |
| 13 | 제출처상세 | 제출처상세 |  |
| 13 | 제출처상세 | 제출처상세 |  |
| 14 | 승인 | 처리상태 |  |
| 14 | 처리상태 | 처리상태 |  |
| 14 | 승인 | 처리상태 |  |
| 14 | 처리상태 | 처리상태 |  |
| 15 | 처리상세 | 처리상세 |  |
| 15 | 처리상세 | 처리상세 |  |
| 16 | 사원코드 | 처리사원코드 |  |
| 17 | 사원명 | 처리사원명 |  |
|  | No | 체크 |  |
|  |  | 체크 |  |

### Buttons (10)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_03`: **일괄적용** → `div_search_btn_03_onclick`
- `btn_empReset`: **...** → `div_search_btn_empReset_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (4)

- **[range]** `fRow > -1` → 이미 승인된 건이 존재합니다. 확인 후 처리하세요.
- **[required]** `Base.isEmpty(chkYn) \|\| chkYn == "신청"` → 적용할 처리상태를 선택하세요.
- **[range]** `fRow < 0` → 적용할 데이터를 선택하세요.
- **[business]** `tpgId.name == "tpg_ok" && !(gv_orgAuthCode == "00" \|\| gv_orgAuthCode == "01")` → 승인 권한이 없습니다.
