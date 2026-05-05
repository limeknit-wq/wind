# Mypage\CustomerRegPgm.xfdl

## API Calls (4)

**1. line 110** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 192** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 430** — callback: `fn_afterSearch2`
- args: `"TABINDEX="+TabGbn+" 관리사원코드="+sNo_emp+" 고객번호="+sData+" 고객명="+sGogekNm`
- outDatasets: ds_tab00=ds_output_ct0, ds_tab01=ds_output_ct1

**4. line 469** — callback: ``
- args: `"고객번호="+sNO_CUSTOMER+" 보험사코드="+sInsure+" 증권번호="+sConNO`

## DTOs (Datasets)

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | string | 10 |
| 관리사원코드 | STRING | 10 |
| 고객명 | STRING | 30 |

### `ds_list` (34 cols)

| Column | Type | Size |
|---|---|---|
| 고객번호 | STRING | 20 |
| 관리사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 고객생년월일 | STRING | 6 |
| 고객명 | STRING | 25 |
| 보험사코드 | STRING | 10 |
| 증권번호 | STRING | 30 |
| 전화 | STRING | 15 |
| 휴대폰 | STRING | 15 |
| 주소 | STRING | 200 |
| Column0 | STRING | 256 |
| 주민등록지우편번호 | STRING | 6 |
| 직장명 | STRING | 50 |
| 직함업종 | STRING | 50 |
| 직장전화 | STRING | 15 |
| 직장팩스 | STRING | 15 |
| 직장주소 | STRING | 200 |
| 직장주소우편번호 | STRING | 6 |
| 이메일 | STRING | 50 |
| 사진 | STRING | 100 |
| 피보험자1 | STRING | 30 |
| 피보험자2 | STRING | 30 |
| 피보험자3 | STRING | 30 |
| 소개자 | STRING | 30 |
| 소개자연락처 | STRING | 15 |
| 자동이체은행 | STRING | 20 |
| 계좌번호 | STRING | 30 |
| 예금주 | STRING | 15 |
| 비고 | STRING | 4000 |
| 고객그룹 | INT | 11 |
| 주소1 | STRING | 200 |
| 주소2 | STRING | 100 |
| 직장주소1 | STRING | 200 |
| 직장주소2 | STRING | 100 |

### `ds_tab00` (13 cols)

| Column | Type | Size |
|---|---|---|
| 접수상태 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 증권번호 | STRING | 20 |
| 계약일자 | STRING | 8 |
| 계약자명 | STRING | 80 |
| 보험가입금액 | BIGDECIMAL | 20 |
| 원보험료 | BIGDECIMAL | 20 |
| 월납P | BIGDECIMAL | 20 |
| 총환산P | BIGDECIMAL | 20 |
| 최종납입월도 | STRING | 8 |
| 최종납입일 | STRING | 8 |
| 납입주기 | STRING | 10 |
| 최종납입회차 | STRING | 20 |

### `ds_tab01` (15 cols)

| Column | Type | Size |
|---|---|---|
| 접수상태 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 증권번호 | STRING | 20 |
| 계약일자 | STRING | 8 |
| 고객번호 | STRING | 20 |
| 계약자명 | STRING | 80 |
| 보험가입금액 | BIGDECIMAL | 20 |
| 원보험료 | BIGDECIMAL | 20 |
| 월납P | BIGDECIMAL | 20 |
| 총환산P | BIGDECIMAL | 20 |
| 최종납입월도 | STRING | 8 |
| 최종납입일 | STRING | 8 |
| 납입주기 | STRING | 10 |
| 최종납입회차 | STRING | 20 |
| 선택 | STRING | 1 |

## UI Components

### Labels (36)
- `sta_dept`: 조직
- `sta_nmCUSTOMER`: 고객명
- `stc_09`: 20
- `stc_01`: 15
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_07`: 15
- `stc_06`: 15
- `sta_recruitFP`: 설계사
- `stc_40`: 15
- `st_STitle`: 고객리스트
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 15
- `st_STitle00`: 기본항목
- `stc_cdProgram`: 설계사
- `stc_noDisplay00`: 직장명
- `stc_boardId`: 직함/업종
- `stc_authBtn08`: 주소
- `stc_authBtn13`: 비고
- `stc_authBtn00`: 직장주소
- `stc_authBtn25`: 휴대폰
- `stc_noDisplay01`: 직장명
- `stc_noDisplay02`: 고객명
- `stc_authBtn01`: 전화번호
- `stc_authBtn02`: 직장전화번호
- `stc_authBtn03`: 직장팩스번호
- `stc_authBtn04`: 피보험자2
- `stc_authBtn05`: 피보험자3
- `st_STitle`: 계약정보
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_authBtn24`: 이메일
- `stc_authBtn18`: 피보험자1
- `stc_authBtn06`: 생년월일
- `stc_authBtn26`: 전화번호

### Input Controls (23)
- **Edit** (19): edt_pNM, edt_FPemp, edt_FPnm, edt_FPcd, edt_FPnm, edt_btn18Nm, Edit01, Edit05, Edit08, Edit10, Edit12, edt_btn18Nm01, edt_btn18Nm02, Edit03, Edit04, edtAddr2, edtCompanyAddr2, edtBirthdate, edt_pNM
- **Combo** (1): cboYangUm
- **CheckBox** (1): chkYundal
- **Calendar** (1): Calendar00
- **TextArea** (1): TextArea00

### UI ↔ Dataset Bindings (24)
- `div_detail00.edt_pNM.value` ↔ `ds_list.고객명`
- `div_detail00.exTelNoMask04.value` ↔ `ds_list.휴대폰`
- `div_detail00.edt_FPcd.value` ↔ `ds_list.관리사원코드`
- `div_detail00.edt_FPnm.value` ↔ `ds_list.사원명`
- `div_detail00.Edit04.value` ↔ `ds_list.이메일`
- `div_detail00.Edit01.value` ↔ `ds_list.주민등록지우편번호`
- `div_detail00.Edit05.value` ↔ `ds_list.직장명`
- `div_detail00.Edit08.value` ↔ `ds_list.직함업종`
- `div_detail00.Edit10.value` ↔ `ds_list.직장주소우편번호`
- `div_detail00.Edit12.value` ↔ `ds_list.직장주소1`
- `div_detail00.edt_btn18Nm.value` ↔ `ds_list.피보험자1`
- `div_detail00.TextArea00.value` ↔ `ds_list.비고`
- `div_detail00.edt_btn18Nm01.value` ↔ `ds_list.피보험자2`
- `div_detail00.edt_btn18Nm02.value` ↔ `ds_list.피보험자3`
- `div_detail00.Edit03.value` ↔ `ds_list.주소1`
- `div_detail00.exTelNoMask00.value` ↔ `ds_list.전화`
- `div_detail00.exTelNoMask01.value` ↔ `ds_list.직장전화`
- `div_detail00.exTelNoMask03.value` ↔ `ds_list.직장팩스`
- `div_detail00.Calendar00.value` ↔ `ds_list.고객생년월일`
- `div_detail00.cboYangUm.value` ↔ `ds_person_detail1.음양력구분`
- `div_detail00.chkYundal.value` ↔ `_ds_lstKLNIAEdu.생보보수교육이수여부`
- `div_detail00.edtAddr2.value` ↔ `ds_list.주소2`
- `div_detail00.edtCompanyAddr2.value` ↔ `ds_list.직장주소2`
- `div_detail00.edtBirthdate.value` ↔ `ds_list.고객생년월일`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사 | 접수상태 |  |
| 1 | 접수상태 | 접수상태 |  |
| 2 | 증권번호 | 보험사코드 |  |
| 2 | 보험사 | 보험사코드 |  |
| 3 | 계약일자 | 증권번호 |  |
| 3 | 증권번호 | 증권번호 |  |
| 4 | 계약자 | 계약일자 |  |
| 4 | 계약일자 | 계약일자 |  |
| 5 | 보험가입금액 | 계약자명 |  |
| 5 | 계약자 | 계약자명 |  |
| 6 | 보험료 | 보험가입금액 |  |
| 6 | 보험가입금액 | 보험가입금액 |  |
| 7 | 월납P | 원보험료 |  |
| 7 | 보험료 | 원보험료 |  |
| 8 | 총환산P | 월납P |  |
| 8 | 월납P | 월납P |  |
| 9 | 최종월도 | 총환산P |  |
| 9 | 총환산P | 총환산P |  |
| 10 | 최종납입일 | 최종납입월도 | expr:최종납입월도 == '' ? '' : '####-##' |
| 10 | 최종월도 | 최종납입월도 | expr:최종납입월도 == '' ? '' : '####-##' |
| 11 | 납입주기 | 최종납입일 |  |
| 11 | 최종납입일 | 최종납입일 |  |
| 12 | 납입회차 | 납입주기 |  |
| 12 | 납입주기 | 납입주기 |  |
| 13 | 납입회차 | 최종납입회차 |  |
|  | 접수상태 | 선택 |  |
|  |  | 선택 |  |

**`exGrid_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 고객명 | 고객명 |  |
| 2 | 생년월일 | 고객생년월일 | expr:고객생년월일 =='' ? '' : '##년##월##' |
| 3 | 취급자명 | 사원명 |  |
| 4 | 취급자코드 | 관리사원코드 |  |
| 5 | 휴대폰 | 휴대폰 |  |
|  | 고객번호 | 고객번호 |  |

### Buttons (10)
- `btn_recruitFP00`: **...** → `div_search_btn_recruitFP00_onclick`
- `btn_save`: **저장** → `fn_save`
- `btn_05`: **매칭** → `div_detail00_btn_05_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fnc_grd_btn_click`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_04`: **행삭제** → `fn_delete`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[required]** `Base.isEmpty(aData[0].code)&&Base.isEmpty(FPemp)` → 조직을 선택하세요
- **[required]** `FPemp == "" && sDeptCd == "0000000001" && pNM == ""` → 조직 또는 설계사를 선택하십시오. 데이터가 너무 많습니다.
