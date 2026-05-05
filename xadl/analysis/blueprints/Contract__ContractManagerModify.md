# Contract\ContractManagerModify.xfdl

## API Calls (4)

**1. line 114** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 170** — callback: `fn_afterSave`
- args: `"기준마감년월="+sDate`
- inDatasets: ds_input=ds_list:U

**3. line 286** — callback: `fn_afterSearch`
- args: `MOD=2`
- outDatasets: ds_Insure=ds_output

**4. line 380** — callback: `fn_afterExcel`
- args: `"증권번호="+sNo_cont+" 보험사명="+sInsureCD`
- outDatasets: ds_excel=ds_output_excel

## DTOs (Datasets)

### `ds_FPinfo` (19 cols)

| Column | Type | Size |
|---|---|---|
| 증권번호 | STRING | 20 |
| 보험사코드 | STRING | 10 |
| 모집_지점명 | STRING | 50 |
| 모집사용인코드 | STRING | 20 |
| 모집사원코드 | STRING | 10 |
| 모집_사원명 | STRING | 50 |
| 수금_지점명 | STRING | 50 |
| 수금사용인코드 | STRING | 20 |
| 수금사원코드 | STRING | 10 |
| 수금_사원명 | STRING | 50 |
| 관리_지점명 | STRING | 50 |
| 관리인사용인코드 | STRING | 20 |
| 관리사원코드 | STRING | 10 |
| 관리_사원명 | STRING | 50 |
| 실보험료 | BIGDECIMAL | 20 |
| 총환산P | BIGDECIMAL | 20 |
| 계약일자 | STRING | 8 |
| 계약자명 | STRING | 80 |
| 상품명 | STRING | 100 |

### `ds_Insure` (3 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 10 |
| ISRCORPNM | STRING | 50 |
| NO_SORT | INT | 11 |

### `ds_info` (6 cols)

| Column | Type | Size |
|---|---|---|
| 모집사원코드 | STRING | 10 |
| 모집_사원명 | STRING | 50 |
| 수금사원코드 | STRING | 10 |
| 수금_사원명 | STRING | 50 |
| 관리사원코드 | STRING | 10 |
| 관리_사원명 | STRING | 50 |

### `ds_input` (14 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 20 |
| 관리구분 | STRING | 2 |
| 보험사코드 | STRING | 20 |
| 증권번호 | STRING | 40 |
| 시작일자 | STRING | 16 |
| 종료일자 | STRING | 16 |
| 모집사원코드 | STRING | 20 |
| 수금사원코드 | STRING | 20 |
| 관리사원코드 | STRING | 20 |
| 계약자명 | STRING | 160 |
| 주피보험자명 | STRING | 160 |
| 납입주기 | STRING | 20 |
| 구증권번호 | STRING | 40 |
| 조직소속기준 | STRING | 256 |

### `ds_input_excel` (2 cols)

| Column | Type | Size |
|---|---|---|
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |

### `ds_list` (28 cols)

| Column | Type | Size |
|---|---|---|
| 증권번호 | STRING | 20 |
| 보험사코드 | STRING | 10 |
| 모집_지점명 | STRING | 50 |
| 모집사용인코드 | STRING | 20 |
| 모집사원코드 | STRING | 10 |
| 모집_사원명 | STRING | 50 |
| 수금_지점명 | STRING | 50 |
| 수금사용인코드 | STRING | 20 |
| 수금사원코드 | STRING | 10 |
| 수금_사원명 | STRING | 50 |
| 관리_지점명 | STRING | 50 |
| 관리인사용인코드 | STRING | 20 |
| 관리사원코드 | STRING | 10 |
| 관리_사원명 | STRING | 50 |
| 원보험료 | BIGDECIMAL | 20 |
| 총환산P | BIGDECIMAL | 20 |
| 계약일자 | STRING | 8 |
| 계약자명 | STRING | 80 |
| 상품명 | STRING | 100 |
| 등록사원코드 | STRING | 10 |
| 최종등록사원명 | STRING | 50 |
| 등록일자 | STRING | 23 |
| 수정사원코드 | STRING | 10 |
| 최종수정사원명 | STRING | 50 |
| 수정일자 | STRING | 23 |
| 매칭여부 | STRING | 1 |
| 체크 | STRING | 1 |
| 변경가능여부 | STRING | 1 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (51)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `st_STitle`: 계약관리자 변경 대상 리스트
- `stc_02`: 10
- `stc_15`: 10
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority00`: 보험사
- `stc_03`: 15
- `stc_01`: 20
- `stc_12`: 10
- `stc_14`: 15
- `sta_cdAuthority01`: 모집인(FP)
- `stc_02`: 15
- `stc_04`: 20
- `stc_05`: 5
- `sta_cdAuthority02`: 계약자
- `stc_06`: 15
- `stc_07`: 20
- `stc_08`: 5
- `stc_10`: 15
- `sta_cdAuthority03`: 증권번호
- `stc_11`: 15
- `stc_13`: 15
- `sta_cdAuthority04`: 계약일자
- `stc_15`: 15
- `stc_17`: 15
- `sta_cdAuthority05`: 관리인(FP)
- `stc_18`: 15
- `stc_19`: 15
- `sta_cdAuthority07`: 수금인(FP)
- `stc_20`: 15
- `stc_21`: 15
- `sta_cdAuthority08`: 피보험자
- `stc_22`: 15
- `stc_16`: 5
- `stc_24`: 15
- _... and 11 more_

### Input Controls (13)
- **Edit** (10): edt_contNO, edt_FPnm00, edt_FPcdM, edt_FPnm01, edt_FPcdO, edt_FPnm02, edt_FPcdS, edt_contNM, edt_InsuNM, edt_contNO_old
- **Combo** (2): cbo_Insure, cbo_type
- **Radio** (1): rdo_gbn

### Combo/Radio Options
- **rdo_gbn** (Radio): S=수금인 | M=모집인 | O=관리인

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 보험사명 |  |
|  | 증권번호 | 증권번호 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 |  | 체크 |  |
| 2 | 증권번호 | 증권번호 |  |
| 3 | 보험사 | 보험사코드 |  |
| 4 | 모집인(FP) | 모집_지점명 |  |
| 4 | 소속 | 모집_지점명 |  |
| 5 | 코드 | 모집사용인코드 |  |
| 6 | 사번 | 모집사원코드 |  |
| 7 | 성명 | 모집_사원명 |  |
| 8 | 수금인(FP) | 수금_지점명 |  |
| 8 | 소속 | 수금_지점명 |  |
| 9 | 코드 | 수금사용인코드 |  |
| 10 | 사번 | 수금사원코드 |  |
| 11 | 성명 | 수금_사원명 |  |
| 12 | 관리인(FP) | 관리_지점명 |  |
| 12 | 소속 | 관리_지점명 |  |
| 13 | 코드 | 관리인사용인코드 |  |
| 14 | 사번 | 관리사원코드 |  |
| 15 | 성명 | 관리_사원명 |  |
| 16 | 보험료 | 원보험료 |  |
| 17 | 환산보험료(수정P) | 총환산P |  |
| 18 | 계약일자 | 계약일자 |  |
| 19 | 계약자 | 계약자명 |  |
| 20 | 상품명 | 상품명 |  |
| 21 | 최초등록 | 등록사원코드 |  |
| 21 | 사번 | 등록사원코드 |  |
| 22 | 성명 | 최종등록사원명 |  |
| 23 | 최초등록일 | 등록일자 |  |
| 24 | 최종변경 | 수정사원코드 |  |
| 24 | 사번 | 수정사원코드 |  |
| 25 | 성명 | 최종수정사원명 |  |
| 26 | 최종변경일 | 수정일자 |  |
|  | NO | (expr) |  |

### Buttons (10)
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **전체 일치** → `btn_01_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_ExcelFormDown`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_ExcelUP`: **엑셀파일 업로드** → `btn_ExcelUP_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (4)

- **[business]** `fv_Count !=0` → 건의 잘못된 계약정보가 있습니다.\n\n증권번호와 보험사코드 또는 계약관리변경 엑셀파일이 맞는지 확인하세요.
- **[required]** `Base.isEmpty(sInsureCD)` → 업로드할 보험사를 선택하세요.
- **[business]** `ds_list.rowcount == 0` → 일치 시킬 건이 없습니다.
- **[required]** `Base.isEmpty(sInsure) \|\| sInsure == 'ISR100' \|\| sInsure == 'ISR200'` → 보험사를 선택하세요.
