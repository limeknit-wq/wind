# Insaorg\SawonAppointedRequestPgm.xfdl

## API Calls (9)

**1. line 191** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 230** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_EmpCode`
- inDatasets: ds_input=ds_list:U

**3. line 364** — callback: `fn_commonSetCallback`
- args: `"대표코드="+sDcode`

**4. line 504** — callback: `fn_afterSearchDetail`
- args: `"신청일련번호="	+ nSeq
               + " 점포코드="		+ sCd_Dept



              + " 사원코드="		+ nSawonCd


              + " 신청상태구분="	+ handlGbn
              + " 신청상태="		+ handlValue`
- inDatasets: ds_input=
- outDatasets: ds_detail=ds_output

**5. line 532** — callback: `fn_afterSearchInsuJijumCd`
- args: `"점포코드="		+ nJijumCd
		  + " 보험사코드="	+ nInsuCd`
- inDatasets: ds_input=
- outDatasets: ds_insuJijumCD=ds_output

**6. line 556** — callback: ``
- inDatasets: ds_input=ds_input2
- outDatasets: ds_insureJijumD=ds_output

**7. line 583** — callback: ``
- args: `"empCode="+empCode`
- outDatasets: ds_empInfo=ds_output

**8. line 910** — callback: ``

**9. line 1049** — callback: `fn_afterSaveDetail`
- args: `"등록사원코드=" + gv_EmpCode`
- inDatasets: ds_input=ds_detail:U

## DTOs (Datasets)

### `ds_Bonbu2` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_Jijum2` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_Jisa2` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_Team2` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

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

### `ds_detail` (48 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 256 |
| 접수일련번호 | INT | 256 |
| 신청일련번호 | INT | 256 |
| 본부코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 위촉년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 위촉차수 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 영문명 | STRING | 256 |
| 경력증명서제출여부 | STRING | 256 |
| 협회등록유무 | STRING | 256 |
| 협회등록보험사 | STRING | 256 |
| 협회등록일자 | STRING | 256 |
| 보험사지점코드 | STRING | 256 |
| 보험사지점명 | STRING | 256 |
| 지점장코드 | STRING | 256 |
| 지점장명 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 핸드폰 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 상세주소 | STRING | 256 |
| 이메일 | STRING | 256 |
| 내외국인 | STRING | 256 |
| 국적명 | STRING | 256 |
| 경력구분 | STRING | 256 |
| 자격구분 | STRING | 256 |
| 변액신청여부 | STRING | 256 |
| 변액유무 | STRING | 256 |
| 변액취득일자 | STRING | 256 |
| 변액자격번호 | STRING | 256 |
| 변액자격증종류 | STRING | 256 |
| 사업단처리상태 | STRING | 256 |
| 사업단처리내용 | STRING | 256 |
| 본사처리상태 | STRING | 256 |
| 본사처리내용 | STRING | 256 |
| 비고 | STRING | 256 |
| 협회신청유무 | STRING | 256 |
| 신청자격 | STRING | 256 |
| 협회고유번호 | STRING | 256 |

### `ds_detailCSV` (30 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 위촉년월 | STRING | 256 |
| 위촉차수 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 영문명 | STRING | 256 |
| 경력증명서제출여부 | STRING | 256 |
| 협회등록유무 | STRING | 256 |
| 협회등록보험사 | STRING | 256 |
| 협회등록일자 | STRING | 256 |
| 보험사지점코드 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 핸드폰 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 이메일 | STRING | 256 |
| 경력구분 | STRING | 256 |
| 자격구분 | STRING | 256 |
| 변액신청여부 | STRING | 256 |
| 변액유무 | STRING | 256 |
| 변액취득일자 | STRING | 256 |
| 변액자격번호 | STRING | 256 |
| 변액자격증종류 | STRING | 256 |
| 사업단처리상태 | STRING | 256 |
| 본사처리상태 | STRING | 256 |
| 본사처리내용 | STRING | 256 |

### `ds_detailExcel` (46 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 256 |
| 접수일련번호 | INT | 256 |
| 신청일련번호 | INT | 256 |
| 본부코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 위촉년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 위촉차수 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 영문명 | STRING | 256 |
| 경력증명서제출여부 | STRING | 256 |
| 협회등록유무 | STRING | 256 |
| 협회등록보험사 | STRING | 256 |
| 협회등록일자 | STRING | 256 |
| 보험사지점코드 | STRING | 256 |
| 보험사지점명 | STRING | 256 |
| 지점장코드 | STRING | 256 |
| 지점장명 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 핸드폰 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 상세주소 | STRING | 256 |
| 이메일 | STRING | 256 |
| 내외국인 | STRING | 256 |
| 국적명 | STRING | 256 |
| 경력구분 | STRING | 256 |
| 자격구분 | STRING | 256 |
| 변액신청여부 | STRING | 256 |
| 변액유무 | STRING | 256 |
| 변액취득일자 | STRING | 256 |
| 변액자격번호 | STRING | 256 |
| 변액자격증종류 | STRING | 256 |
| 사업단처리상태 | STRING | 256 |
| 사업단처리내용 | STRING | 256 |
| 본사처리상태 | STRING | 256 |
| 본사처리내용 | STRING | 256 |
| 비고 | STRING | 256 |
| 협회신청유무 | STRING | 256 |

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

### `ds_excel` (8 cols)

| Column | Type | Size |
|---|---|---|
| 위촉년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 위촉차수 | STRING | 256 |
| 위촉접수명 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 신청시작일자 | STRING | 256 |
| 신청종료일자 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_excel_insure` (2 cols)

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
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 위촉시작년월 | STRING | 256 |
| 위촉종료년월 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 위촉접수명 | STRING | 256 |
| 점포코드 | STRING | 256 |

### `ds_input2` (8 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 검색구분 | STRING | 256 |
| 검색명 | STRING | 256 |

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

### `ds_list` (15 cols)

| Column | Type | Size |
|---|---|---|
| 위촉년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 위촉차수 | STRING | 256 |
| 위촉접수명 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 신청시작일자 | STRING | 256 |
| 신청종료일자 | STRING | 256 |
| 비고 | STRING | 256 |
| 신청수 | BIGDECIMAL | 256 |
| 사업단_승인수 | BIGDECIMAL | 256 |
| 사업단_반려수 | BIGDECIMAL | 256 |
| 총접수건 | BIGDECIMAL | 256 |
| 일련번호 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 보험사구분 | STRING | 256 |

### `ds_loc` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_procGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 상세코드 | STRING | 256 |
| 상세명칭 | STRING | 256 |

### `ds_procGbn2` (2 cols)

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

### `ds_schInsure` (16 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 255 |
| CD_CODE | STRING | 255 |
| NM_CODE | STRING | 255 |
| NM_REMARK | STRING | 255 |
| NO_SORT | INT | 255 |
| STR_RELATION1 | STRING | 255 |
| STR_RELATION2 | STRING | 255 |
| STR_RELATION3 | STRING | 255 |
| STR_RELATION4 | STRING | 255 |
| STR_RELATION5 | STRING | 255 |
| STR_RELATION6 | STRING | 255 |
| STR_RELATION7 | STRING | 255 |
| NUM_RELATION1 | STRING | 255 |
| NUM_RELATION2 | STRING | 255 |
| NUM_RELATION3 | STRING | 255 |
| NUM_RELATION4 | STRING | 255 |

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

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (35)
- `stc_40`: 10
- `st_STitle`: 위촉 관리 리스트
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 15
- `st_STitle00`: 위촉 신청 리스트
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `stc_16`: 15
- `stc_05`: 15
- `stc_08`: 15
- `stc_00`: 15
- `stc_01`: 15
- `stc_02`: 15
- `stc_15`: 3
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
- `sta_dept02`: 위촉접수명
- `stc_07`: 15
- `stc_08`: 15
- `sta_dept03`: 사원
- `stc_10`: 15
- `Static02`: 조회구분
- `stc_00`: 15
- `stc_00`: 15

### Input Controls (16)
- **Edit** (4): edt_appName, edt_schSawonCd, edt_schSawonNm, edt_schName
- **Combo** (11): cbo_procState, cbo_procState200, Combo00, Combo01, cbo_procState2, cbo_schInsure, cb_schGubun, cb_Bonbu, cb_Jisa, cb_Jijum, cb_Team
- **Radio** (1): rdo_schInsureGbn

### Combo/Radio Options
- **cb_schGubun** (Combo): NM=지점명 | CD=지점코드
- **rdo_schInsureGbn** (Radio): 전체 | 생보=생보 | 손보=손보

### UI ↔ Dataset Bindings (7)
- `div_search.rdo_schInsureGbn.value` ↔ `ds_input.보험사구분`
- `div_JijumMst.cb_schGubun.value` ↔ `ds_input2.검색구분`
- `div_JijumMst.edt_schName.value` ↔ `ds_input2.검색명`
- `div_JijumMst.cb_Bonbu.value` ↔ `ds_input2.본부코드`
- `div_JijumMst.cb_Jisa.value` ↔ `ds_input2.지사코드`
- `div_JijumMst.cb_Jijum.value` ↔ `ds_input2.지점코드`
- `div_JijumMst.cb_Team.value` ↔ `ds_input2.지점코드`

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

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사 | 보험사코드 |  |
| 2 | 차수 | 위촉차수 |  |
| 3 | 위촉접수명 | 위촉접수명 |  |
| 4 | 위촉일 | 위촉일자 |  |
| 5 | 시작일자 | 신청시작일자 |  |
| 6 | 종료일자 | 신청종료일자 |  |
| 7 | 비고 | 비고 |  |
|  | 위촉년월 | 위촉년월 | yyyy-MM |

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 보험사명 | 명칭 |  |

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
| 8 | 신청 | 신청수 |  |
| 9 | 사업단승인 | 사업단_승인수 |  |
| 10 | 사업단반려 | 사업단_반려수 |  |
| 11 | 총접수건 | 총접수건 |  |
|  | 위촉년월 | 위촉년월 | yyyy-MM |

**`exGrid01` (format=`format`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | NO | (expr) |  |
| 2 | 소속정보 | 본부명 |  |
| 2 | 사업단 | 본부명 |  |
| 3 | 본부 | 지사명 |  |
| 4 | 지점 | 지점명 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원명 | 사원명 |  |
| 8 | 재직구분 | 재직구분 |  |
| 9 | 위촉신청차수 | 보험사코드 |  |
| 9 | 보험사 | 보험사코드 |  |
| 10 | 위촉년월 | 위촉년월 | yyyy-MM |
| 11 | 차수 | 위촉차수 |  |
| 12 | 위촉일 | 위촉일자 |  |
| 13 | 영문명 | 영문명 |  |
| 14 | 경력증명서
 제출여부 | 경력증명서제출여부 |  |
| 15 | 협회등록정보 | 협회신청유무 |  |
| 15 | 협회신청
 유무 | 협회신청유무 |  |
| 16 | 등록보험사 | 협회등록보험사 |  |
| 17 | 협회등록일 | 협회등록일자 |  |
| 18 | 지점코드 | 보험사지점코드 |  |
| 20 | 지점명 | 보험사지점명 |  |
| 21 | 사원기본정보 | 주민번호 | ######-####### |
| 21 | 주민번호 | 주민번호 | ######-####### |
| 22 | 휴대폰 | 핸드폰 | ###-####-#### |
| 23 | 우편번호 | 우편번호 |  |
| 24 | 주소 | 주소 |  |
| 25 | 상세주소 | 상세주소 |  |
| 27 | 이메일 | 이메일 |  |
| 28 | 고유번호 | 협회고유번호 |  |
| 29 | 내외국인 | 내외국인 |  |
| 30 | 국적명 | 국적명 |  |
| 31 | 경력구분 | 경력구분 |  |
| 32 | 자격구분 | 자격구분 |  |
| 33 | 신청자격 | 신청자격 |  |
| 34 | 변액자격 | 변액신청여부 |  |
| 34 | 변액신청 | 변액신청여부 |  |
| 35 | 변액유무 | 변액유무 |  |
| 36 | 취득일 | 변액취득일자 |  |
| 37 | 자격번호 | 변액자격번호 |  |
| 38 | 자격증종류 | 변액자격증종류 |  |
| 39 | 고유번호 | 협회고유번호 |  |
| 39 | 고유번호 | 협회고유번호 |  |
| 40 | 사업단 | 사업단처리상태 |  |
| 40 | 처리상태 | 사업단처리상태 |  |
| 41 | 처리내용 | 사업단처리내용 |  |
| 42 | 본사 | 본사처리상태 |  |
| 42 | 처리상태 | 본사처리상태 |  |
| 43 | 처리내용 | 본사처리내용 |  |
|  |  | CHK |  |

**`exGrid_excel` (format=`format`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 소속정보 | 본부명 |  |
| 1 | 사업단 | 본부명 |  |
| 2 | 본부 | 지사명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 사원코드 | 사원코드 |  |
| 5 | 사원명 | 사원명 |  |
| 6 | 재직구분 | 재직구분 |  |
| 7 | 위촉신청차수 | 보험사코드 |  |
| 7 | 보험사 | 보험사코드 |  |
| 8 | 위촉년월 | 위촉년월 | yyyy-MM |
| 9 | 차수 | 위촉차수 |  |
| 10 | 위촉일 | 위촉일자 |  |
| 11 | 영문명 | 영문명 |  |
| 12 | 경력증명서
 제출여부 | 경력증명서제출여부 |  |
| 13 | 협회등록정보 | 협회신청유무 |  |
| 13 | 협회신청
 유무 | 협회신청유무 |  |
| 14 | 등록보험사 | 협회등록보험사 |  |
| 15 | 협회등록일 | 협회등록일자 |  |
| 16 | 지점코드 | 보험사지점코드 |  |
| 17 | 지점명 | 보험사지점명 |  |
| 18 | 사원기본정보 | 주민번호 | ######-####### |
| 18 | 주민번호 | 주민번호 | ######-####### |
| 19 | 휴대폰 | 핸드폰 | ###-####-#### |
| 20 | 우편번호 | 우편번호 |  |
| 21 | 주소 | 주소 |  |
| 22 | 상세주소 | 상세주소 |  |
| 23 | 이메일 | 이메일 |  |
| 24 | 내외국인 | 내외국인 |  |
| 25 | 국적명 | 국적명 |  |
| 26 | 경력구분 | 경력구분 |  |
| 27 | 자격구분 | 자격구분 |  |
| 28 | 신청자격 | 신청자격 |  |
| 29 | 변액자격 | 변액신청여부 |  |
| 29 | 변액신청 | 변액신청여부 |  |
| 30 | 변액유무 | 변액유무 |  |
| 31 | 취득일 | 변액취득일자 |  |
| 32 | 자격번호 | 변액자격번호 |  |
| 33 | 자격증종류 | 변액자격증종류 |  |
| 34 | 고유번호 | 협회고유번호 |  |
| 34 | 고유번호 | 협회고유번호 |  |
| 35 | 사업단 | 사업단처리상태 |  |
| 35 | 처리상태 | 사업단처리상태 |  |
| 36 | 처리내용 | 사업단처리내용 |  |
| 37 | 본사 | 본사처리상태 |  |
| 37 | 처리상태 | 본사처리상태 |  |
| 38 | 처리내용 | 본사처리내용 |  |
|  | NO | (expr) |  |

**`exGrid_excel` (format=`default`)**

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
| 8 | 신청 | 위촉차수 |  |
| 9 | 사업단승인 | 사업단_승인수 |  |
| 10 | 사업단반려 | 사업단_반려수 |  |
| 11 | 총접수건 | 총접수건 |  |
|  | 위촉년월 | 위촉년월 | yyyy-MM |

### Buttons (23)
- `btn_04`: **행삭제** → `fn_new_detail`
- `btn_03`: **행추가** → `fn_new_detail`
- `btn_05`: **저장** → `Div00_btn_save_onclick`
- `btn_exDown`: **엑셀** → `Div00_btn_exDown_onclick`
- `btn_proc`: **체크 항목 상태변경** → `Div00_btn_proc_onclick`
- `btn_search`: **조회** → `Div00_btn_search_onclick`
- `btn_11`: **사업단 처리상태변경** → `btn_state_onclick`
- `btn_12`: **본사 처리상태변경** → `btn_state_onclick`
- `btn_07`: **조회** → `Div00_btn_search_onclick`
- `btn_csvDown`: ** CSV** → `Div00_btn_csvDown_onclick`
- `btn_01`: **행추가** → `fn_new_detail`
- `btn_02`: **행삭제** → `fn_new_detail`
- `btn_initSawon`: **...** → `div_search_btn_initSawon_onclick`
- `btn_select`: **조회** → `btn_select_onclick`
- `btn_close`: **닫기** → `div_JijumMst_btn_close_onclick`
- `btn_ExcelUP`: **엑셀 업로드** → `btn_ExcelUP_onclick`
- `btn_ExcelFormDown`: **엑셀 양식다운로드** → `btn_ExcelFormDown_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
