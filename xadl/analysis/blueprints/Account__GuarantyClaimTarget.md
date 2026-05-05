# Account\GuarantyClaimTarget.xfdl

## API Calls (3)

**1. line 72** — callback: `fn_afterSearch`
- args: `"종료일자="	+ sDate		
		  + " 점포코드="	+ sCd_Dept`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 115** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_listDetail:U

**3. line 228** — callback: `fn_afterSearchDetail`
- args: `"사원코드=" + sawonCode`
- inDatasets: ds_input=
- outDatasets: ds_listDetail=ds_output

## DTOs (Datasets)

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_list` (14 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 접수일자 | STRING | 256 |
| 사원명 | STRING | 256 |
| 사건번호 | STRING | 256 |
| 청구금액 | BIGDECIMAL | 256 |
| 압류상태 | BIGDECIMAL | 256 |
| 압류구분 | BIGDECIMAL | 256 |
| 월정액대상액 | STRING | 256 |
| 당월차인지급액 | STRING | 256 |
| 압류누계 | STRING | 256 |
| 압류잔액 | STRING | 256 |
| 해제일자 | STRING | 256 |

### `ds_test` (10 cols)

| Column | Type | Size |
|---|---|---|
| 사번 | STRING | 256 |
| 성명 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 지점 | STRING | 256 |
| 위촉일 | STRING | 256 |
| 해촉일 | STRING | 256 |
| 최초발생년월 | STRING | 256 |
| 발생종료월 | STRING | 256 |
| 미환수금액 | STRING | 256 |
| 이행보증보험가입금액 | STRING | 256 |

## UI Components

### Labels (15)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 기준일자
- `stc_01`: 15
- `sta_dept`: 조직
- `sta_sawon`: 사원
- `stc_03`: 15
- `stc_02`: 15
- `stc_40`: 10
- `st_STitle`: 채권압류 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10

### Input Controls (2)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm

### UI ↔ Dataset Bindings (2)
- `div_search.edt_sawon_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_sawon_nm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 성명 | 성명 |  |
| 2 | 주민번호 | 주민번호 |  |
| 3 | 지점 | 지점 |  |
| 4 | 위촉일 | 위촉일 |  |
| 5 | 해촉일 | 해촉일 |  |
| 6 | 최초발생년월 | 최초발생년월 |  |
| 7 | 발생종료월 | 발생종료월 |  |
| 8 | 미환수금액 | 미환수금액 |  |
| 9 | 이행보증
 보험가입금액 | 이행보증보험가입금액 |  |
|  | 사번 | 사번 |  |

### Buttons (7)
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
