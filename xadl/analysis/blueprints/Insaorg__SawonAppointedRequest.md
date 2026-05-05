# Insaorg\SawonAppointedRequest.xfdl

## API Calls (11)

**1. line 170** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input", ds_input=ds_input
- outDatasets: ds_list=ds_output", ds_listCSV=ds_outputCSV

**2. line 223** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_EmpCode`
- inDatasets: ds_input=ds_list:U

**3. line 389** — callback: `fn_commonSetCallback`
- args: `"대표코드="+sDcode`

**4. line 475** — callback: `fn_afterSaveDetail2`
- args: `"등록사원코드=" + gv_EmpCode`
- inDatasets: ds_input=ds_list:U

**5. line 492** — callback: `fn_afterSearchSawon`
- args: `"사원코드=" + nSawonCD`
- inDatasets: ds_input=
- outDatasets: ds_sawonSimple=ds_output

**6. line 512** — callback: `fn_afterSearchDetail`
- args: `"사원코드=" + nSawonCD`
- inDatasets: ds_input=
- outDatasets: ds_detail=ds_output

**7. line 539** — callback: `fn_afterSearchInsuJijumCd`
- args: `"점포코드="		+ deptCode
		  + " 보험사코드="	+ nInsuCd`
- inDatasets: ds_input=
- outDatasets: ds_insuJijumCD=ds_output

**8. line 590** — callback: ``
- inDatasets: ds_input=ds_input2
- outDatasets: ds_insureJijumD=ds_output

**9. line 622** — callback: ``
- inDatasets: ds_input=ds_input3
- outDatasets: ds_list3=ds_output

**10. line 642** — callback: ``
- args: `"empCode="+empCode`
- outDatasets: ds_empInfo=ds_output

**11. line 953** — callback: `fn_afterSaveDetail`
- args: `"등록사원코드=" + gv_EmpCode`
- inDatasets: ds_input=ds_detail:U

## DTOs (Datasets)

### `ds_careerGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_chgPriceApply` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_chgPriceYN` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_companyProcGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_detail` (20 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 256 |
| 접수일련번호 | INT | 256 |
| 신청일련번호 | INT | 256 |
| 위촉년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 위촉차수 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 신청시작일자 | STRING | 256 |
| 신청종료일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 보험사지점코드 | STRING | 256 |
| 보험사지점명 | STRING | 256 |
| 협회신청유무 | STRING | 256 |
| 변액신청여부 | STRING | 256 |
| 경력증명서제출여부 | STRING | 256 |
| 사업단처리상태 | STRING | 256 |
| 사업단처리내용 | STRING | 256 |
| 본사처리상태 | STRING | 256 |
| 본사처리내용 | STRING | 256 |
| 신청자격 | STRING | 256 |

### `ds_empReqLv` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_entProcGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_gds_UserInfo` (14 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 100 |
| 사원명 | STRING | 100 |
| 권한코드 | STRING | 100 |
| 권한 | STRING | 100 |
| 본부코드 | STRING | 100 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 100 |
| 지사명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 100 |
| 팀코드 | STRING | 256 |
| 팀명 | STRING | 100 |
| 버전 | STRING | 100 |
| 디비 | STRING | 256 |

### `ds_input` (12 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 위촉시작년월 | STRING | 256 |
| 위촉종료년월 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 위촉접수명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 점포코드 | STRING | 256 |

### `ds_input2` (8 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 검색구분 | STRING | 256 |
| 검색명 | STRING | 256 |
| 점포코드 | STRING | 256 |

### `ds_input3` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 위촉시작년월 | STRING | 256 |
| 위촉종료년월 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 위촉접수명 | STRING | 256 |
| 조회구분 | STRING | 256 |

### `ds_insuJijumCD` (1 cols)

| Column | Type | Size |
|---|---|---|
| 보험사지점코드 | STRING | 256 |

### `ds_insure` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_insureJijumD` (17 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 관리지점코드 | STRING | 256 |
| 관리지점명 | STRING | 256 |
| 지점장코드 | STRING | 256 |
| 지점장명 | STRING | 256 |
| 비고 | STRING | 256 |
| 협회번호 | STRING | 256 |
| 등록일자 | STRING | 256 |
| 폐점일자 | STRING | 256 |
| 전화번호 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 우편주소 | STRING | 256 |
| 상세주소 | STRING | 256 |

### `ds_licenseGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_list` (27 cols)

| Column | Type | Size |
|---|---|---|
| 본부코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 협회등록유무 | STRING | 256 |
| 협회등록보험사 | STRING | 256 |
| 협회등록일자 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 핸드폰 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 상세주소 | STRING | 256 |
| 이메일 | STRING | 256 |
| 영문명 | STRING | 256 |
| 내외국인 | STRING | 256 |
| 국적명 | STRING | 256 |
| 경력구분 | STRING | 256 |
| 자격구분 | STRING | 256 |
| 변액유무 | STRING | 256 |
| 변액취득일자 | STRING | 256 |
| 변액자격번호 | STRING | 256 |
| 변액자격증종류 | STRING | 256 |

### `ds_list3` (9 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 위촉년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 위촉차수 | STRING | 256 |
| 위촉접수명 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 신청시작일자 | STRING | 256 |
| 신청종료일자 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_listCSV` (21 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 협회등록유무 | STRING | 256 |
| 협회등록보험사 | STRING | 256 |
| 협회등록일자 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 핸드폰 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 상세주소 | STRING | 256 |
| 이메일 | STRING | 256 |
| 영문명 | STRING | 256 |
| 경력구분 | STRING | 256 |
| 자격구분 | STRING | 256 |
| 변액유무 | STRING | 256 |
| 변액취득일자 | STRING | 256 |
| 변액자격번호 | STRING | 256 |
| 변액자격증종류 | STRING | 256 |

### `ds_loc` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_procGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_rightGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_sawonSimple` (24 cols)

| Column | Type | Size |
|---|---|---|
| 본부코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 협회등록유무 | STRING | 256 |
| 협회등록보험사 | STRING | 256 |
| 협회등록일자 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 핸드폰 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 상세주소 | STRING | 256 |
| 이메일 | STRING | 256 |
| 영문명 | STRING | 256 |
| 경력구분 | STRING | 256 |
| 자격구분 | STRING | 256 |
| 변액유무 | STRING | 256 |
| 변액취득일자 | STRING | 256 |
| 변액자격번호 | STRING | 256 |
| 변액자격증종류 | STRING | 256 |

### `ds_schInsure` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_trueFalseGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_umGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_ynCd` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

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

### Labels (46)
- `stc_40`: 10
- `st_STitle`: 위촉 사원 리스트
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 15
- `st_STitle00`: 위촉 신청 리스트
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `stc_01`: 15
- `stc_03`: 15
- `stc_05`: 15
- `stc_08`: 15
- `stc_04`: 15
- `stc_00`: 15
- `stc_15`: 10
- `Static02`: 조회구분
- `stc_00`: 15
- `stc_35`: 10
- `stc_01`: 10
- `sta_dept00`: 위촉년월
- `stc_03`: 15
- `stc_04`: 20
- `stc_06`: 15
- `sta_dept01`: 보험사
- `stc_02`: 15
- `stc_05`: 5
- `sta_dept02`: 위촉접수명
- `stc_07`: 15
- `stc_23`: 5
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_01`: 10
- `sta_dept00`: 위촉년월
- `stc_03`: 15
- `stc_04`: 20
- `stc_06`: 15
- `sta_dept01`: 보험사
- `stc_02`: 15
- `stc_05`: 5
- _... and 6 more_

### Input Controls (14)
- **Edit** (5): edt_schName, edt_appName, edt_appName, edt_schSawonCd, edt_schSawonNm
- **Combo** (7): cbo_procState, Combo01, Combo00, cbo_procState2, cb_schGubun, cbo_schInsure, cbo_schInsure
- **Radio** (2): rdo_schInsureGbn, rdo_schInsureGbn

### Combo/Radio Options
- **cb_schGubun** (Combo): NM=지점명 | CD=지점코드
- **rdo_schInsureGbn** (Radio): 전체 | 생보=생보 | 손보=손보 | 전체 | 생보=생보 | 손보=손보

### UI ↔ Dataset Bindings (7)
- `div_apptReq.div_search.cbo_schInsure.value` ↔ `ds_input3.보험사코드`
- `div_apptReq.div_search.rdo_schInsureGbn.value` ↔ `ds_input3.보험사구분`
- `div_search.cbo_schInsure.value` ↔ `ds_input.보험사코드`
- `div_search.rdo_schInsureGbn.value` ↔ `ds_input.보험사구분`
- `div_search.edt_appName.value` ↔ `ds_input.위촉접수명`
- `div_search.edt_schSawonCd.value` ↔ `ds_input.사원코드`
- `div_search.edt_schSawonNm.value` ↔ `ds_input.사원명`

### Grid Columns

**`grd_detail` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 지사명 |  |
| 2 | 지점명 | 지점명 |  |
| 3 | 보험사명 | 보험사명 |  |
| 4 | 지점코드 | 관리지점코드 |  |
| 5 | 관리지점명 | 관리지점명 |  |
| 6 | 보험사지점명 | 보험사지점명 |  |
| 7 | 지점장코드 | 지점장코드 |  |
| 8 | 지점장명 | 지점장명 |  |
| 9 | 비고 | 비고 |  |
| 10 | 협회번호 | 협회번호 |  |
| 11 | 등록일자 | 등록일자 |  |
| 12 | 폐점일자 | 폐점일자 |  |
| 13 | 전화번호 | 전화번호 |  |
| 14 | 우편번호 | 우편번호 |  |
| 15 | 우편주소 | 우편주소 |  |
| 16 | 상세주소 | 상세주소 |  |
|  | 사업단명 | 본부명 |  |

**`exGrid00` (format=`format`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 지사명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 사원명 | 사원명 |  |
| 6 | 재직구분 | 재직구분 |  |
| 7 | 협회등록관련 | 협회등록보험사 |  |
| 7 | 등록보험사 | 협회등록보험사 |  |
| 8 | 협회등록일 | 협회등록일자 |  |
| 9 | 사원기본정보 | 주민번호 | ######-####### |
| 9 | 주민번호 | 주민번호 | ######-####### |
| 10 | 휴대폰 | 핸드폰 | ###-####-#### |
| 11 | 우편번호 | 우편번호 |  |
| 12 | 주소 | 주소 |  |
| 13 | 상세주소 | 상세주소 |  |
| 15 | 이메일 | 이메일 |  |
| 16 | 내외국인 | 내외국인 |  |
| 17 | 국적 | 국적명 |  |
| 18 | 영문명 | 영문명 |  |
| 19 | 경력구분 | 경력구분 |  |
| 20 | 자격구분 | 자격구분 |  |
| 21 | 변액자격 | 변액유무 |  |
| 21 | 변액유무 | 변액유무 |  |
| 22 | 취득일 | 변액취득일자 |  |
| 23 | 자격번호 | 변액자격번호 |  |
| 24 | 자격증종류 | 변액자격증종류 |  |
|  | 사업단 | 본부명 |  |

**`exGrid01` (format=`format`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | NO | (expr) |  |
| 2 | 위촉신청차수 | 보험사코드 |  |
| 2 | 보험사 | 보험사코드 |  |
| 3 | 위촉년월 | 위촉년월 | yyyy-MM |
| 4 | 차수 | 위촉차수 |  |
| 5 | 위촉일 | 위촉일자 |  |
| 7 | 보험사
 지점코드 | 보험사지점코드 |  |
| 9 | 보험사지점명 | 보험사지점명 |  |
| 10 | 협회신청유무 | 협회신청유무 |  |
| 11 | 신청자격 | 신청자격 |  |
| 12 | 변액신청 | 변액신청여부 |  |
| 13 | 경력증명서
 제출여부 | 경력증명서제출여부 |  |
| 14 | 사업단 | 사업단처리상태 |  |
| 14 | 처리상태 | 사업단처리상태 |  |
| 15 | 처리내용 | 사업단처리내용 |  |
| 16 | 본사 | 본사처리상태 |  |
| 16 | 처리상태 | 본사처리상태 |  |
| 17 | 처리내용 | 본사처리내용 |  |
| 19 | 처리내용 |  |  |
|  |  | CHK |  |

**`exGrid_excel` (format=`format`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 위촉신청차수 | 지사명 |  |
| 1 | 보험사 | 지사명 |  |
| 1 | 본부 | 지사명 |  |
| 2 | 위촉년월 | 지점명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 차수 | 사원코드 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 위촉일 | 사원명 |  |
| 4 | 사원명 | 사원명 |  |
| 5 | 보험사
 지점코드 | 재직구분 |  |
| 5 | 재직구분 | 재직구분 |  |
| 6 | 보험사지점명 | 협회등록보험사 |  |
| 6 | 협회등록관련 | 협회등록보험사 |  |
| 6 | 등록보험사 | 협회등록보험사 |  |
| 7 | 협회신청유무 | 협회등록일자 |  |
| 7 | 협회등록일 | 협회등록일자 |  |
| 8 | 신청자격 | 주민번호 | ######-####### |
| 8 | 사원기본정보 | 주민번호 | ######-####### |
| 8 | 주민번호 | 주민번호 | ######-####### |
| 9 | 변액신청 | 핸드폰 | ###-####-#### |
| 9 | 휴대폰 | 핸드폰 | ###-####-#### |
| 10 | 경력증명서
 제출여부 | 우편번호 |  |
| 10 | 우편번호 | 우편번호 |  |
| 11 | 사업단 | 주소 |  |
| 11 | 처리상태 | 주소 |  |
| 11 | 주소 | 주소 |  |
| 12 | 처리내용 | 상세주소 |  |
| 12 | 상세주소 | 상세주소 |  |
| 13 | 본사 | 이메일 |  |
| 13 | 처리상태 | 이메일 |  |
| 13 | 이메일 | 이메일 |  |
| 14 | 처리내용 | 내외국인 |  |
| 14 | 내외국인 | 내외국인 |  |
| 15 | 국적 | 국적명 |  |
| 16 | 처리내용 | 영문명 |  |
| 16 | 영문명 | 영문명 |  |
| 17 | 경력구분 | 경력구분 |  |
| 18 | 자격구분 | 자격구분 |  |
| 19 | 변액자격 | 변액유무 |  |
| 19 | 변액유무 | 변액유무 |  |
| 20 | 취득일 | 변액취득일자 |  |
| 21 | 자격번호 | 변액자격번호 |  |
| 22 | 자격증종류 | 변액자격증종류 |  |
|  | NO | 본부명 |  |
|  | 사업단 | 본부명 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사 | 보험사코드 |  |
| 2 | 차수 | 위촉차수 |  |
| 3 | 위촉접수명 | 위촉접수명 |  |
| 4 | 위촉일 | 위촉일자 |  |
| 5 | 신청기간 | 신청시작일자 |  |
| 5 | 시작일자 | 신청시작일자 |  |
| 6 | 종료일자 | 신청종료일자 |  |
| 7 | 비고 | 비고 |  |
|  | 위촉년월 | 위촉년월 | yyyy-MM |

### Buttons (23)
- `btn_04`: **행삭제** → `fn_new_detail`
- `btn_03`: **행추가** → `fn_new_detail`
- `btn_exDown`: **엑셀** → `Div00_btn_exDown_onclick`
- `btn_proc`: **체크 항목 상태변경** → `Div00_btn_proc_onclick`
- `btn_proc00`: **선택처리** → `Div00_btn_proc_onclick`
- `btn_save02`: **저장** → `Div00_btn_save02_onclick`
- `btn_12`: **본사 처리상태변경** → `btn_state_onclick`
- `btn_11`: **사업단 처리상태변경** → `btn_state_onclick`
- `btn_07`: **조회** → `Div00_btn_search_onclick`
- `btn_01`: **행추가** → `fn_new_detail`
- `btn_02`: **행삭제** → `fn_new_detail`
- `btn_select`: **조회** → `btn_select_onclick`
- `btn_close`: **닫기** → `div_JijumMst_btn_close_onclick`
- `btn_close`: **닫기** → `div_apptReq_btn_close_onclick`
- `btn_search`: **조회** → `div_apptReq_div_search_btn_search_onclick`
- `btn_initSawon`: **...** → `div_search_btn_initSawon_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_csvDown`: ** CSV** → `fn_csv`

### Popups (1)
- `pdp_commonBtn`: url=``
