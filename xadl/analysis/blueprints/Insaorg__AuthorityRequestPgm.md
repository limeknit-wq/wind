# Insaorg\AuthorityRequestPgm.xfdl

## API Calls (4)

**1. line 68** — callback: `fn_afterGetCombo`
- args: `구분=s1`
- outDatasets: ds_syAuth=ds_output

**2. line 119** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**3. line 173** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**4. line 336** — callback: `fn_afterSave`
- args: `"승인상태i="+st`
- inDatasets: ds_input=ds_in_ok

## DTOs (Datasets)

### `ds_in_ok` (24 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 체크 | INT | 11 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 대상사원코드 | STRING | 20 |
| 대상사원명 | STRING | 40 |
| 직책 | STRING | 100 |
| 조직권한코드 | STRING | 40 |
| 조직권한명 | STRING | 40 |
| 권한코드 | STRING | 40 |
| 권한명 | STRING | 50 |
| 신청일자 | STRING | 10 |
| 신청사원코드 | STRING | 20 |
| 신청사원명 | STRING | 40 |
| 변경조직권한코드 | STRING | 10 |
| 변경권한코드 | STRING | 10 |
| 등록사원코드 | STRING | 20 |
| 등록사원명 | STRING | 40 |
| 비고 | STRING | 200 |
| 승인사원코드 | STRING | 10 |
| 승인사원명 | STRING | 40 |
| 승인비고 | STRING | 200 |

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 시작일자 | STRING | 10 |
| 종료일자 | STRING | 10 |
| 조회사원구분 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 승인상태 | STRING | 10 |

### `ds_list` (28 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | INT | 11 |
| 신청번호 | BIGDECIMAL | 20 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 대상사원코드 | STRING | 20 |
| 대상사원명 | STRING | 40 |
| 대상사원직책 | STRING | 100 |
| 조직권한코드 | STRING | 10 |
| 조직권한명 | STRING | 40 |
| 권한코드 | STRING | 10 |
| 권한명 | STRING | 50 |
| 신청일자 | STRING | 10 |
| 요청사원코드 | STRING | 20 |
| 요청사원명 | STRING | 40 |
| 요청사원직책 | STRING | 100 |
| 변경조직권한코드 | STRING | 10 |
| 변경권한코드 | STRING | 10 |
| 등록사원코드 | STRING | 20 |
| 등록사원명 | STRING | 40 |
| 비고 | STRING | 200 |
| 승인상태 | STRING | 10 |
| 승인일자 | STRING | 10 |
| 승인사원코드 | STRING | 10 |
| 승인사원명 | STRING | 40 |
| 승인비고 | STRING | 200 |

### `ds_syAuth` (5 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 256 |
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |

## UI Components

### Labels (19)
- `stc_40`: 15
- `stc_15`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_23`: 5
- `stc_01`: 20
- `sta_dept`: 조직
- `stc_00`: 15
- `stc_08`: 15
- `sta_dept00`: 신청일자
- `stc_11`: 15
- `sta_FP`: 사원
- `stc_12`: 15
- `stc_02`: 15
- `sta_FP00`: 승인상태
- `stc_03`: 15
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]

### Input Controls (4)
- **Edit** (2): edt_SawonCd, edt_SawonNm
- **Combo** (2): cbo_state, cbo_stateSave

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 요청사원 | 요청사원코드 |  |
| 1 | 사원코드 | 요청사원코드 |  |
| 2 | 사원명 | 요청사원명 |  |
| 3 |  |  |  |
| 4 | 직급 | 요청사원직책 |  |
| 5 | 사업단 권한신청 | 신청일자 |  |
| 5 | 신청일자 | 신청일자 |  |
| 6 | 사업단 | 사업단명 |  |
| 7 | 본부 | 본부명 |  |
| 8 | 지점 | 지점명 |  |
| 9 | 센터(팀) | 센터명 |  |
| 10 | 팀 | 팀명 |  |
| 11 | 신청사원코드 | 대상사원코드 |  |
| 12 | 신청사원명 | 대상사원명 |  |
| 13 |  |  |  |
| 14 | 신청사원직급 | 대상사원직책 |  |
| 15 | 신청사원 기존권한 |  |  |
| 16 | 신청권한레벨 | 변경조직권한코드 |  |
| 17 | 신청권한명 | 변경권한코드 |  |
| 18 | 사업단신청 사번 | 등록사원코드 |  |
| 19 | 사업단신청 사원명 | 등록사원명 |  |
| 20 | 비고 | 비고 |  |
| 21 | 본사 권한 승인 | 승인상태 |  |
| 21 | 승인상태 | 승인상태 |  |
| 22 | 승인일자 | 승인일자 |  |
| 23 | 승인사원코드 | 승인사원코드 |  |
| 24 | 승인사원명 | 승인사원명 |  |
| 25 | 비고 | 승인비고 |  |
|  |  | 체크 |  |

### Buttons (10)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_02`: **행삭제** → `btn_delete_onclick`
- `btn_01`: **행추가** → `btn_add_onclick`
- `btn_03`: **본사 권한 승인** → `btn_state_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (5)

- **[range]** `ds_list.findRow("체크",1) > -1` → 선택된 건이 있습니다. 체크해제 후 저장 하세요.
- **[range]** `!comValid.isValid(exGrid00)) return; var fRow = ds_list.findRowExpr("조직권한코드 == 변` → 기존 권한과 동일한 사원이 있습니다.
- **[range]** `fRow < 0` → 선택된 건이 없습니다.
- **[range]** `fRow > -1` → 이미 승인이 완료된 건이 존재합니다.
- **[business]** `!(st == '승인' \|\| st == '반려')` → 승인상태를 선택하세요.
