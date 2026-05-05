# Insaorg\SawonFPUpload.xfdl

## API Calls (5)

**1. line 103** — callback: `fn_afterSearch`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_output"

**2. line 147** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input="

**3. line 389** — callback: `fn_afterSearchSawonOrg`
- inDatasets: "ds_input="
- outDatasets: ds_sawonList=ds_output

**4. line 415** — callback: `fn_afterUploadSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: "ds_input="

**5. line 629** — callback: ``

## DTOs (Datasets)

### `ds_FPA_sample` (3 cols)

| Column | Type | Size |
|---|---|---|
| 사원번호 | STRING | 256 |
| 사원명 | STRING | 256 |
| 접수일자 | STRING | 256 |

### `ds_FPAppointContract` (8 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 256 |
| 접수일자 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드중복여부 | STRING | 256 |

### `ds_FPL_sample` (5 cols)

| Column | Type | Size |
|---|---|---|
| 사원번호 | STRING | 256 |
| 사원명 | STRING | 256 |
| 자격증종류 | STRING | 256 |
| 자격증번호 | STRING | 256 |
| 취득일 | STRING | 256 |

### `ds_FPLicense` (11 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 자격구분명 | STRING | 256 |
| 자격증번호 | STRING | 256 |
| 취득일자 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 자격구분 | STRING | 256 |
| 사원코드중복여부 | STRING | 256 |

### `ds_input` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 등록시작일자 | STRING | 256 |
| 등록종료일자 | STRING | 256 |
| 점포코드 | string | 32 |
| CD_DEPT01 | STRING | 256 |
| CD_DEPT02 | STRING | 256 |
| CD_DEPT03 | STRING | 256 |
| CD_DEPT04 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_licenseGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_list1` (10 cols)

| Column | Type | Size |
|---|---|---|
| 순번 | STRING | 256 |
| 협회지점번호 | STRING | 256 |
| 협회신고명 | STRING | 256 |
| 사원명 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 직급 | STRING | 256 |
| 업종 | STRING | 256 |
| 등록일자 | STRING | 256 |
| 말소일자 | STRING | 256 |
| 협회고유번호 | STRING | 256 |

### `ds_list1_excelUp` (10 cols)

| Column | Type | Size |
|---|---|---|
| 순번 | STRING | 256 |
| 협회지점번호 | STRING | 256 |
| 협회신고명 | STRING | 256 |
| 사원명 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 직급 | STRING | 256 |
| 업종 | STRING | 256 |
| 협회등록일자 | STRING | 256 |
| 협회말소일자 | STRING | 256 |
| 협회고유번호 | STRING | 256 |

### `ds_list2` (3 cols)

| Column | Type | Size |
|---|---|---|
| 사원명 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 고유번호 | STRING | 256 |

### `ds_sa_sample` (5 cols)

| Column | Type | Size |
|---|---|---|
| 사원번호 | STRING | 256 |
| 사원명 | STRING | 256 |
| 입사일 | STRING | 256 |
| 채무액 | STRING | 256 |
| 기타 | STRING | 256 |

### `ds_sawonList` (6 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 재직여부 | STRING | 256 |

### `ds_se_sample` (6 cols)

| Column | Type | Size |
|---|---|---|
| 사원번호 | STRING | 256 |
| 사원명 | STRING | 256 |
| 생보등록일 | STRING | 256 |
| 생보말소일 | STRING | 256 |
| 손보등록일 | STRING | 256 |
| 손보말소일 | STRING | 256 |

### `ds_societyEntryErase` (11 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 생보등록일자 | STRING | 256 |
| 생보말소일자 | STRING | 256 |
| 손보등록일자 | STRING | 256 |
| 손보말소일자 | STRING | 256 |
| 본부명 | STRING | 10 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드중복여부 | STRING | 256 |

### `ds_specialAppoint` (13 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 입사일자 | STRING | 256 |
| 채무액 | BIGDECIMAL | 256 |
| 기타 | STRING | 256 |
| 본부명 | STRING | 10 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 재직여부 | STRING | 256 |
| 특별위촉대상유무 | STRING | 256 |
| 수수료현황 | STRING | 256 |
| 사원코드중복여부 | STRING | 256 |

## UI Components

### Labels (32)
- `stc_40`: 15
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_sawonCode`: 사번
- `stc_10`: 15
- `stc_18`: 20
- `stc_02`: 15
- `sta_sawonName`: 사원명
- `stc_01`: 15
- `stc_03`: 15
- `sta_workDate`: 등록일자
- `stc_04`: 15
- `stc_05`: 15
- `sta_monthCal`: 업적년월
- `stc_06`: 15
- `Static02`: 협회등록말소 현황
- `stc_40`: 15
- `stc_15`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_43`: 15
- `stc_00`: 15
- `stc_01`: 15
- `stc_40`: 15
- `Static02`: 고유번호 일괄 업로드
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `stc_43`: 15
- `stc_00`: 15

### Input Controls (2)
- **Edit** (2): edt_sawonCode, edt_sawonName

### UI ↔ Dataset Bindings (2)
- `div_search.edt_sawonCode.value` ↔ `ds_input.사원코드`
- `div_search.edt_sawonName.value` ↔ `ds_input.사원명`

### Grid Columns

**`grd_list00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 협회지점번호 | 협회지점번호 |  |
| 1 | 협회지점번호 | 협회지점번호 |  |
| 2 | 협회신고명 | 협회신고명 |  |
| 2 | 협회신고명 | 협회신고명 |  |
| 3 | 사원명 | 사원명 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 주민번호 | 주민번호 |  |
| 4 | 주민번호 | 주민번호 |  |
| 5 | 직급 | 직급 |  |
| 5 | 직급 | 직급 |  |
| 6 | 업종 | 업종 |  |
| 6 | 업종 | 업종 |  |
| 7 | 협회등록일자 | 협회등록일자 |  |
| 7 | 협회등록일자 | 협회등록일자 |  |
| 8 | 협회말소일자 | 협회말소일자 |  |
| 8 | 협회말소일자 | 협회말소일자 |  |
| 9 | 협회고유번호 | 협회고유번호 |  |
| 9 | 협회고유번호 | 협회고유번호 |  |
|  | 순번 | 순번 |  |
|  | 순번 | 순번 |  |

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 생년월일 |  |
| 1 | 생년월일 | 생년월일 |  |
| 2 | 지점명 | 고유번호 |  |
| 2 | 고유번호 | 고유번호 |  |
| 3 | 센터명 | 센터명 |  |
| 4 | 팀명 | 팀명 |  |
| 5 | 사원정보 | 사원코드 |  |
| 5 | 사번 | 사원코드 |  |
| 7 | 사원명 | 사원명 |  |
| 8 | 직급 | 직급 |  |
| 9 | 업종 | 업종 |  |
| 10 | 협회
 지점코드 | 협회지점번호 |  |
| 11 | 협회
 신고명 | 협회신고명 |  |
| 12 | 생보등록일자 | 생보등록일자 | yyyyMMdd |
| 13 | 생보말소일자 | 생보말소일자 | yyyyMMdd |
| 14 | 손보등록일자 | 손보등록일자 | yyyyMMdd |
| 15 | 손보말소일자 | 손보말소일자 | yyyyMMdd |
|  | 소속 | 사원명 |  |
|  | 사업단명 | 사원명 |  |
|  | 사원명 | 사원명 |  |

### Buttons (16)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_saveDB`: **업로드 저장** → `btn_saveDB_onclick`
- `btn_03`: **엑셀파일 업로드** → `btn_ExcelUP_onclick`
- `btn_04`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_saveDB`: **업로드 저장** → `btn_saveDB_onclick`
- `btn_03`: ** 엑셀 업로드** → `btn_loadFile_onclick`
- `btn_04`: ** 엑셀 양식받기** → `btn_exSample_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
