# Insaorg\UsesignetPgm.xfdl

## API Calls (3)

**1. line 95** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 170** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 480** — callback: `fn_callback_db`
- inDatasets: ds_input=ds_reg:U

## DTOs (Datasets)

### `ds_delFile` (3 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 1 |
| 관리번호 | STRING | 10 |
| 인감파일명 | STRING | 200 |

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 등록구분 | STRING | 10 |
| 점포코드 | STRING | 15 |
| 시작일자 | STRING | 10 |
| 종료일자 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 처리상태 | STRING | 10 |

### `ds_list` (22 cols)

| Column | Type | Size |
|---|---|---|
| 관리번호 | STRING | 10 |
| 사업단고유코드 | STRING | 10 |
| 채널명 | STRING | 80 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 동의서제출 | STRING | 1 |
| 인감등록일자 | STRING | 10 |
| 폐기일자 | STRING | 10 |
| 폐기사유 | STRING | 200 |
| 인감파일명 | STRING | 100 |
| 용도_은행 | STRING | 1 |
| 용도_인사 | STRING | 1 |
| 용도_계약 | STRING | 1 |
| 용도_대내 | STRING | 1 |
| 용도_지배인 | STRING | 1 |
| 인감종류 | STRING | 10 |
| 신고처 | STRING | 10 |
| 비고 | STRING | 200 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 23 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 23 |

### `ds_reg` (22 cols)

| Column | Type | Size |
|---|---|---|
| 관리번호 | STRING | 10 |
| 사업단고유코드 | STRING | 10 |
| 채널명 | STRING | 80 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 동의서제출 | STRING | 1 |
| 인감등록일자 | STRING | 10 |
| 폐기일자 | STRING | 10 |
| 폐기사유 | STRING | 200 |
| 인감파일명 | STRING | 100 |
| 용도_은행 | STRING | 1 |
| 용도_인사 | STRING | 1 |
| 용도_계약 | STRING | 1 |
| 용도_대내 | STRING | 1 |
| 용도_지배인 | STRING | 1 |
| 인감종류 | STRING | 10 |
| 신고처 | STRING | 10 |
| 비고 | STRING | 200 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 23 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 23 |

### `ds_yn` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

## UI Components

### Labels (31)
- `stc_40`: 15
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_04`: 10
- `sta_FP`: 사원
- `stc_05`: 15
- `stc_06`: 15
- `stc_11`: 20
- `stc_04`: 10
- `stc_label01`: 관리담당자
- `stc_label02`: 동의서제출
- `stc_06`: 15
- `stc_02`: 15
- `stc_03`: 15
- `stc_04`: 15
- `stc_label07`: 인감종류
- `stc_label08`: 신고처
- `stc_label03`: 관리번호
- `stc_label09`: 용도
- `stc_label06`: 폐기사유
- `stc_label04`: 등록일자
- `stc_label05`: 폐기일자
- `stc_label10`: 비고
- `stc_label11`: 파일등록
- `stc_23`: 5
- `Static00`: ※ 이미지 크기 100*100 초과시 엑셀 이미지가 겹칠수있습니다. 이미지 크기 수정 후 업로드 하세요.
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_label00`: 등록

### Input Controls (17)
- **Edit** (6): edt_nmEmp, edt_noEmp, edt_noEmp, edt_nmEmp, edt_mngNo, edt_endRsn
- **Combo** (3): cbo_Yn, cbo_type, cbo_singo
- **CheckBox** (5): chk_insa, chk_cntr, chk_in, chk_ingam, chk_bank
- **Calendar** (2): cal_regDate, cal_endDate
- **TextArea** (1): txt_bigo

### UI ↔ Dataset Bindings (15)
- `div_reg.edt_noEmp.value` ↔ `ds_reg.사원코드`
- `div_reg.edt_nmEmp.value` ↔ `ds_reg.사원명`
- `div_reg.cal_regDate.value` ↔ `ds_reg.인감등록일자`
- `div_reg.txt_bigo.value` ↔ `ds_reg.비고`
- `div_reg.chk_ingam.value` ↔ `ds_reg.용도_지배인`
- `div_reg.chk_in.value` ↔ `ds_reg.용도_대내`
- `div_reg.chk_cntr.value` ↔ `ds_reg.용도_계약`
- `div_reg.chk_insa.value` ↔ `ds_reg.용도_인사`
- `div_reg.chk_bank.value` ↔ `ds_reg.용도_은행`
- `div_reg.cbo_singo.value` ↔ `ds_reg.신고처`
- `div_reg.cbo_type.value` ↔ `ds_reg.인감종류`
- `div_reg.edt_endRsn.value` ↔ `ds_reg.폐기사유`
- `div_reg.cal_endDate.value` ↔ `ds_reg.폐기일자`
- `div_reg.edt_mngNo.value` ↔ `ds_reg.관리번호`
- `div_reg.cbo_Yn.value` ↔ `ds_reg.동의서제출`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 관리담당자 | 채널명 |  |
| 1 | 사업단 | 채널명 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 동의서
 제출 | 동의서제출 |  |
| 5 | 등록일자 | 인감등록일자 |  |
| 6 | 폐기 정보 | 폐기일자 |  |
| 6 | 폐기일자 | 폐기일자 |  |
| 7 | 사유 | 폐기사유 |  |
| 8 |  | 관리번호 |  |
| 8 | 관리번호 | 관리번호 |  |
| 9 | 인영 | (expr) |  |
| 10 | 용도 | 용도_은행 |  |
| 10 | 은행 | 용도_은행 |  |
| 11 | 인사 | 용도_인사 |  |
| 12 | 계약 | 용도_계약 |  |
| 13 | 대내 | 용도_대내 |  |
| 14 | 지배인 | 용도_지배인 |  |
| 15 | 인감종류 | 인감종류 |  |
| 16 | 신고처 | 신고처 |  |
| 17 | 비고 | 비고 |  |
|  | No |  |  |

### Buttons (11)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_empReset`: **...** → `fn_empReset`
- `btn_empReset`: **...**
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_03`: **선택 파일삭제** → `btn_03_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (11)

- **[required]** `Base.isEmpty(ds_reg.getColumn(0,"사원코드"))` → 사원코드를 입력하세요.
- **[business]** `!comValid.isValid(div_reg)) return; if(ds_reg.getColumn(0,"용도_은행") == 0 && ds_re` → 용도 1개이상 선택하세요.
- **[required]** `ds_reg.getColumn(0,"폐기일자") == "Y" && comSys.transNullToEmpty(ds_reg.getColumn(0,` → 폐기의 경우 폐기사유는 필수 값입니다.
- **[business]** `div_reg.FileUpload001.getValue(0) == "미등록"` → 파일을 추가하세요.
- **[range]** `ErrorCode < 0` → 업로드 실패
- **[range]** `nErrorCode < 0` → 삭제 실패 :
- **[range]** `nErrorCode < 0 ) alert("삭제 실패 : " + strErrorMsg` → 파일삭제 완료!!!
- **[business]** `ds_reg.rowcount == 0` → 행추가버튼 클릭 후 진행 하세요.
- **[business]** `ds_reg.rowcount == 0` → 행추가버튼 클릭 후 파일 추가 하세요.
- **[business]** `e.datasets == null` → 업로드 실패
- **[business]** `e.datasets == null` → 업로드 성공
