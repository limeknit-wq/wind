# Insaorg\SawonDeskDutyListF.xfdl

## API Calls (13)

**1. line 210** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 247** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_list:U

**3. line 295** — callback: `fn_afterGetComboData`
- args: `구분=s1 구분2=s2`
- outDatasets: ds_syAuth=ds_output", ds_orgAuth=ds_output2

**4. line 321** — callback: `fn_afterDetailSearch`
- args: `사원코드=" + nSawonCd
		  + " 연차기준년=" + nDayOffYear
		  + " saCode=" + nSawonCd
		  + " gbnCode=BONSA`
- outDatasets: ds_holidayHis=ds_holidayHis

**5. line 353** — callback: `fn_afterDetailSearch`
- args: `사원코드=" + nSawonCd
		  + " 연차기준년=" + nDayOffYear
		  + " saCode=" + nSawonCd
		  + " gbnCode=BONSA`
- outDatasets: ds_changeOrg=ds_changeOrg

**6. line 385** — callback: `fn_afterDetailSearch`
- args: `사원코드=" + nSawonCd
		  + " 연차기준년=" + nDayOffYear
		  + " saCode=" + nSawonCd
		  + " gbnCode=BONSA`
- outDatasets: ds_pay=ds_pay

**7. line 417** — callback: `fn_afterDetailSearch`
- args: `사원코드=" + nSawonCd
		  + " 연차기준년=" + nDayOffYear
		  + " saCode=" + nSawonCd
		  + " gbnCode=BONSA`
- outDatasets: ds_innerDT=ds_innerDT

**8. line 451** — callback: `fn_afterDetailSearch`
- args: `사원코드=" + nSawonCd
		  + " 연차기준년=" + nDayOffYear
		  + " saCode=" + nSawonCd
		  + " gbnCode=BONSA`
- outDatasets: ds_hyujig=ds_hyujig

**9. line 485** — callback: `fn_afterDetailSearch`
- args: `사원코드=" + nSawonCd
		  + " 연차기준년=" + nDayOffYear
		  + " saCode=" + nSawonCd
		  + " gbnCode=BONSA`
- outDatasets: ds_file=ds_output

**10. line 1066** — callback: `fn_afterCreateSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**11. line 1109** — callback: `fn_afterSave`
- args: `"연차기준년도="+nDayOffYear+" 등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_list:U

**12. line 1187** — callback: ``

**13. line 1426** — callback: `callback`
- args: `args`

## DTOs (Datasets)

### `ds_FP` (14 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| FP코드 | STRING | 20 |
| 보험사코드 | STRING | 10 |
| 위촉일자 | STRING | 8 |
| 해촉일자 | STRING | 8 |
| 비고 | STRING | 255 |
| 모집기관 | STRING | 50 |
| 정산점포코드 | STRING | 10 |
| 등록사원코드 | STRING | 256 |
| 등록일자 | STRING | 256 |
| 수정사원코드 | STRING | 256 |
| 수정일자 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 대표코드여부 | STRING | 256 |

### `ds_account` (10 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 사원코드 | STRING | 10 |
| 계좌구분 | STRING | 10 |
| 시작일자 | STRING | 8 |
| 종료일자 | STRING | 8 |
| 은행코드 | STRING | 10 |
| 계좌번호 | STRING | 20 |
| 예금주 | STRING | 50 |
| 비고 | STRING | 500 |
| 등록사원코드 | STRING | 10 |

### `ds_changeOrg` (15 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 입사일자 | STRING | 8 |
| 직책코드 | STRING | 10 |
| 직책명 | STRING | 100 |
| 인사발령일자 | STRING | 8 |
| 내용 | STRING | 100 |
| 발령전 | STRING | 50 |
| 발령전_지점명 | STRING | 50 |
| 발령후 | STRING | 50 |
| 발령후_지점명 | STRING | 50 |
| 비고 | STRING | 300 |

### `ds_file` (7 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | BIGDECIMAL | 256 |
| FILE_NAME | STRING | 256 |
| FILE_URL | STRING | 256 |
| FILE_SIZE | STRING | 256 |
| BINFILE | BLOB | 256 |
| CHK | STRING | 256 |
| GBN | STRING | 256 |

### `ds_file2` (7 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | BIGDECIMAL | 256 |
| FILE_NAME | STRING | 256 |
| FILE_URL | STRING | 256 |
| FILE_SIZE | STRING | 256 |
| BINFILE | BLOB | 256 |
| CHK | STRING | 256 |
| GBN | STRING | 256 |

### `ds_file2_item00` (5 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 위촉서류코드 | STRING | 3 |
| 위촉서류명 | STRING | 80 |
| 제출여부 | STRING | 1 |
| 서류구분 | STRING | 1 |

### `ds_file2_item01` (5 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 위촉서류코드 | STRING | 3 |
| 위촉서류명 | STRING | 80 |
| 제출여부 | STRING | 1 |
| 서류구분 | STRING | 1 |

### `ds_gubun` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_holidayHis` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 휴가일련번호 | INT | 11 |
| 휴가년도 | STRING | 8 |
| 휴가구분 | STRING | 1 |
| 휴가시작일자 | STRING | 8 |
| 휴가종료일자 | STRING | 8 |
| 휴가기간 | INT | 11 |
| 승인상태 | STRING | 3 |

### `ds_hyujig` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 휴직시작일자 | STRING | 10 |
| 휴직종료일자 | STRING | 10 |
| 휴직사유 | STRING | 300 |

### `ds_innerDT` (65 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사원명 | STRING | 40 |
| 직상점포코드 | STRING | 10 |
| 본부 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지사 | STRING | 10 |
| 지사명 | STRING | 50 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 50 |
| 팀 | STRING | 10 |
| 팀명 | STRING | 50 |
| 휴대폰 | STRING | 20 |
| 휴대폰1 | STRING | 256 |
| 휴대폰2 | STRING | 256 |
| 휴대폰3 | STRING | 256 |
| 주민등록지우편번호 | STRING | 6 |
| 주민등록지주소1 | STRING | 200 |
| 주민등록지주소2 | STRING | 60 |
| 주민번호 | STRING | 20 |
| 입사일자 | STRING | 8 |
| 퇴직일자 | STRING | 8 |
| 입사구분 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 휴직기간_시작일 | STRING | 8 |
| 휴직기간_종료일 | STRING | 8 |
| 휴직사유 | STRING | 100 |
| 형태 | STRING | 2 |
| 직군코드 | STRING | 2 |
| 승진직급코드 | STRING | 2 |
| 승진일자 | STRING | 8 |
| 계약기간1_시작일 | STRING | 8 |
| 계약기간1_종료일 | STRING | 8 |
| 계약기간1_재계약일 | STRING | 8 |
| 계약기간2_시작일 | STRING | 8 |
| 계약기간2_종료일 | STRING | 8 |
| 계약기간2_재계약일 | STRING | 8 |
| 계약기간3_시작일 | STRING | 8 |
| 계약기간3_종료일 | STRING | 8 |
| 계약기간3_재계약일 | STRING | 8 |
| 정규직전환일 | STRING | 8 |
| 급여 | BIGDECIMAL | 15 |
| 구비서류_윤리준법서약서 | STRING | 1 |
| 구비서류_보안서약서 | STRING | 1 |
| 구비서류_메가넷권한생성신청서 | STRING | 1 |
| 구비서류_주민등록등본 | STRING | 1 |
| 구비서류_자격증사본 | STRING | 1 |
| 구비서류_최종학력증명서 | STRING | 1 |
| 구비서류_회사정보서약서 | STRING | 1 |
| 구비서류_원천징수영수증 | STRING | 1 |
| 구비서류_개인정보처리동의서 | STRING | 1 |
| 최종학교 | STRING | 50 |
| 전공 | STRING | 50 |
| 결재사원코드 | STRING | 256 |
| 승진예정일 | STRING | 256 |
| 최종경력회사 | STRING | 50 |
| 경력기간_시작일 | STRING | 8 |
| 경력기간_종료일 | STRING | 8 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | STRING | 8 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | STRING | 8 |
| 이메일 | STRING | 256 |
| 현주소우편번호 | STRING | 256 |
| 현주소1 | STRING | 256 |
| 현주소2 | STRING | 256 |
| 법인급여코드 | STRING | 256 |

### `ds_input` (15 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책코드 | STRING | 256 |
| 위해촉구분 | STRING | 256 |
| 내근여부 | STRING | 256 |
| 사대보험가입여부 | STRING | 256 |
| 장애인여부 | STRING | 256 |
| 고용촉진대상자여부 | STRING | 256 |
| 연차기준년도 | STRING | 256 |
| 조회구분 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 형태 | STRING | 256 |
| 직군 | STRING | 256 |

### `ds_list` (44 cols)

| Column | Type | Size |
|---|---|---|
| 사업단 | STRING | 10 |
| 본부 | STRING | 10 |
| 지점 | STRING | 10 |
| 센터 | STRING | 10 |
| 팀 | STRING | 10 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 주민번호 | STRING | 30 |
| 직책코드 | STRING | 10 |
| 직책명 | STRING | 100 |
| 재직구분명 | STRING | 100 |
| 내근여부 | STRING | 1 |
| 사대보험가입여부 | STRING | 1 |
| 사대보험가입일자 | STRING | 8 |
| 장애인여부 | STRING | 1 |
| 고용촉진대상자여부 | STRING | 1 |
| 입사년차 | INT | 11 |
| 연차 | BIGDECIMAL | 22 |
| 사용연차 | BIGDECIMAL | 5 |
| 남은연차 | BIGDECIMAL | 22 |
| 복리 | INT | 11 |
| 사용복리 | BIGDECIMAL | 5 |
| 남은복리 | BIGDECIMAL | 14 |
| 입사일자 | STRING | 8 |
| 현주소우편번호 | STRING | 10 |
| 현주소1 | STRING | 200 |
| 현주소2 | STRING | 200 |
| 휴대폰 | STRING | 90 |
| 퇴직일자 | STRING | 8 |
| 형태 | STRING | 2 |
| 직군코드 | STRING | 2 |
| 입사구분 | STRING | 10 |
| 영문이름 | STRING | 60 |
| 이메일 | STRING | 100 |
| 정규직전환일 | STRING | 8 |
| 최초급여 | BIGDECIMAL | 20 |
| 현급여 | BIGDECIMAL | 20 |
| 권한코드 | STRING | 10 |
| 장애인구분 | STRING | 10 |

### `ds_list00` (44 cols)

| Column | Type | Size |
|---|---|---|
| 본부 | STRING | 10 |
| 지사 | STRING | 10 |
| 지점 | STRING | 10 |
| 팀 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 주민번호 | STRING | 20 |
| 직책코드 | STRING | 10 |
| 직책명 | STRING | 100 |
| 재직구분명 | STRING | 256 |
| 내근여부 | STRING | 1 |
| 사대보험가입여부 | STRING | 1 |
| 장애인여부 | STRING | 1 |
| 고용촉진대상자여부 | STRING | 1 |
| 연차 | STRING | 256 |
| 입사년차 | STRING | 256 |
| 사용연차 | STRING | 256 |
| 남은연차 | STRING | 256 |
| 주민등록지우편번호 | STRING | 256 |
| 주민등록지주소1 | STRING | 256 |
| 주민등록지주소2 | STRING | 256 |
| 휴대폰 | STRING | 256 |
| 입사일자 | STRING | 256 |
| 퇴직일자 | STRING | 256 |
| 직군코드 | STRING | 10 |
| 형태 | STRING | 2 |
| 입사구분 | STRING | 256 |
| 승진예상년월 | STRING | 256 |
| 영문이름 | STRING | 256 |
| 이메일 | STRING | 256 |
| 정규직전환일 | STRING | 256 |
| 최초급여 | STRING | 256 |
| 현급여 | STRING | 256 |
| 사용인코드 | STRING | 256 |
| 복리 | INT | 11 |
| 사용복리 | INT | 11 |
| 남은복리 | INT | 11 |
| 현주소우편번호 | STRING | 256 |
| 현주소1 | STRING | 256 |
| 현주소2 | STRING | 256 |

### `ds_orgAuth` (3 cols)

| Column | Type | Size |
|---|---|---|
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |

### `ds_pay` (16 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 직책코드 | STRING | 10 |
| 직책명 | STRING | 100 |
| 재직구분 | STRING | 10 |
| 입사일자 | STRING | 8 |
| 근속년수 | INT | 11 |
| 근로계약시작일자 | STRING | 8 |
| 근로계약종료일자 | STRING | 8 |
| 급여 | BIGDECIMAL | 20 |
| 갱신일자 | STRING | 8 |
| 비고 | STRING | 300 |
| 급여일련번호 | STRING | 256 |

### `ds_syAuth` (5 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 256 |
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (82)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_40`: 10
- `st_STitle`: 직원현황
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 사원명
- `stc_01`: 15
- `stc_06`: 15
- `sta_cdJobres`: 사원코드
- `stc_07`: 15
- `stc_08`: 15
- `stc_10`: 15
- `stc_12`: 5
- `stc_18`: 20
- `sta_cdAuthority00`: 직급
- `sta_recruitFP00`: 재직구분
- `stc_03`: 15
- `stc_13`: 15
- `stc_02`: 20
- `stc_04`: 15
- `stc_05`: 15
- `sta_cdAuthority01`: 연차기준
- `stc_11`: 15
- `stc_14`: 20
- `stc_16`: 10
- `stc_15`: 5
- `sta_cdAuthority02`: 입사기간
- `stc_17`: 15
- `stc_19`: 15
- `sta_cdAuthority03`: 형태
- `stc_20`: 15
- `stc_21`: 15
- `sta_cdAuthority04`: 직군
- `stc_22`: 15
- `stc_00`: 10
- `stc_authBtn00`: 사원명
- `stc_authBtn01`: 휴대폰
- _... and 42 more_

### Input Controls (34)
- **Edit** (11): edt_nmKorname01, edt_nmKorname02, edt_sawonNM, edt_regPost, edt_sawonID, edt_finalEducation, edt_major, edt_careerCompany, edt_btnRegAddress2, edt_btnRegAddress1, Edit00
- **Combo** (6): cbo_cdJobres, Combo01, Combo00, Combo02, cbo_servedStatus, cbo_joinGbn
- **CheckBox** (9): chk_insureYN, chk_hireYN, chk_deskDutyYN, CheckBox04, CheckBox05, CheckBox00, CheckBox01, CheckBox02, CheckBox03
- **MaskEdit** (4): mac_pay, makEdt_phone1, makEdt_phone2, makEdt_phone3
- **Calendar** (4): cal_enteringDate, cal_leavingDate, cal_careerStart, cal_careerEnd

### Combo/Radio Options
- **cbo_joinGbn** (Combo): 1=신입 | 2=경력

### UI ↔ Dataset Bindings (25)
- `Tab00.tpg_innerDT.edt_sawonNM.value` ↔ `ds_innerDT.사원명`
- `Tab00.tpg_innerDT.edt_regPost.value` ↔ `ds_innerDT.현주소우편번호`
- `Tab00.tpg_innerDT.edt_sawonID.value` ↔ `ds_innerDT.주민번호`
- `Tab00.tpg_innerDT.cal_enteringDate.value` ↔ `ds_innerDT.입사일자`
- `Tab00.tpg_innerDT.cal_leavingDate.value` ↔ `ds_innerDT.퇴사일자`
- `Tab00.tpg_innerDT.edt_finalEducation.value` ↔ `ds_innerDT.최종학교`
- `Tab00.tpg_innerDT.edt_major.value` ↔ `ds_innerDT.전공`
- `Tab00.tpg_innerDT.edt_careerCompany.value` ↔ `ds_innerDT.최종경력회사`
- `Tab00.tpg_innerDT.edt_btnRegAddress1.value` ↔ `ds_innerDT.현주소1`
- `Tab00.tpg_innerDT.edt_btnRegAddress2.value` ↔ `ds_innerDT.현주소2`
- `Tab00.tpg_innerDT.cbo_servedStatus.value` ↔ `ds_innerDT.형태`
- `Tab00.tpg_innerDT.cbo_joinGbn.value` ↔ `ds_innerDT.입사구분`
- `Tab00.tpg_innerDT.cal_careerStart.value` ↔ `ds_innerDT.경력기간_시작일`
- `Tab00.tpg_innerDT.cal_careerEnd.value` ↔ `ds_innerDT.경력기간_종료일`
- `Tab00.tpg_innerDT.CheckBox00.value` ↔ `ds_innerDT.구비서류_윤리준법서약서`
- `Tab00.tpg_innerDT.CheckBox01.value` ↔ `ds_innerDT.구비서류_보안서약서`
- `Tab00.tpg_innerDT.CheckBox02.value` ↔ `ds_innerDT.구비서류_메가넷권한생성신청서`
- `Tab00.tpg_innerDT.CheckBox03.value` ↔ `ds_innerDT.구비서류_주민등록등본`
- `Tab00.tpg_innerDT.CheckBox04.value` ↔ `ds_innerDT.구비서류_자격증사본`
- `Tab00.tpg_innerDT.CheckBox05.value` ↔ `ds_innerDT.구비서류_최종학력증명서`
- `Tab00.tpg_innerDT.mac_pay.value` ↔ `ds_innerDT.급여`
- `Tab00.tpg_innerDT.Edit00.value` ↔ `ds_innerDT.이메일`
- `Tab00.tpg_innerDT.makEdt_phone1.value` ↔ `ds_innerDT.휴대폰1`
- `Tab00.tpg_innerDT.makEdt_phone2.value` ↔ `ds_innerDT.휴대폰2`
- `Tab00.tpg_innerDT.makEdt_phone3.value` ↔ `ds_innerDT.휴대폰3`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 사원명 |  |
| 1 | 휴가구분 | 사원명 |  |
| 1 | 지점 | 사원명 |  |
| 1 | 지점 | 사원명 |  |
| 1 | 사원명 | 사원명 |  |
| 2 | 지점 | 휴직시작일자 |  |
| 2 | 휴가기간 | 휴직시작일자 |  |
| 2 | 사원코드 | 휴직시작일자 |  |
| 2 | 사원코드 | 휴직시작일자 |  |
| 2 | 휴직
 시작일자 | 휴직시작일자 |  |
| 3 | 센터(팀) | 휴직종료일자 |  |
| 3 | 사원명 | 휴직종료일자 |  |
| 3 | 사원명 | 휴직종료일자 |  |
| 3 | 휴직
 종료일자 | 휴직종료일자 |  |
| 4 | 팀 | 휴직사유 |  |
| 4 | 직급 | 휴직사유 |  |
| 4 | 직급 | 휴직사유 |  |
| 4 | 휴직사유 | 휴직사유 |  |
| 5 | 사원코드 | 입사일자 |  |
| 5 | 휴가기간일수 | 입사일자 |  |
| 5 | 입사일자 | 입사일자 |  |
| 5 | 입사일자 | 입사일자 |  |
| 6 | 사원명 | 근속년수 |  |
| 6 | 승인상태 | 근속년수 |  |
| 6 | 인사발령일자 | 근속년수 |  |
| 6 | 근속년수 | 근속년수 |  |
| 7 | 직급 | 근로계약시작일자 |  |
| 7 | 내용 | 근로계약시작일자 |  |
| 7 | 근로계약기간 | 근로계약시작일자 |  |
| 8 | 입사일 | 근로계약종료일자 |  |
| 8 | 발령전 | 근로계약종료일자 |  |
| 9 | 재직
 구분 | 급여 |  |
| 9 | 발령후 | 급여 |  |
| 9 | 급여 | 급여 |  |
| 10 | 형태 | 갱신일자 |  |
| 10 | 비고 | 갱신일자 |  |
| 10 | 갱신일자 | 갱신일자 |  |
| 11 | 현급여 | 비고 |  |
| 11 | 비고 | 비고 |  |
| 12 | 주민번호 | 주민번호 |  |
| 13 | 이메일 | 이메일 |  |
| 14 | 장애인 | 장애인구분 |  |
| 15 | 내근 | 내근여부 |  |
| 16 | 4대
 보험가입 | 사대보험가입여부 |  |
| 17 | 4대보험
 가입일자 | 사대보험가입일자 |  |
| 18 | 고용촉진
 대상자 | 고용촉진대상자여부 |  |
| 19 | 입사
 년차 | 입사년차 |  |
| 20 | 연차 | 연차 |  |
| 20 | 총
 연차 | 연차 |  |
| 21 | 사용
 일수 | 사용연차 |  |
| 22 | 남은
 일수 | 남은연차 |  |
| 23 | 정기 | 복리 |  |
| 23 | 총
 정기 | 복리 |  |
| 24 | 사용
 일수 | 사용복리 |  |
| 25 | 남은
 일수 | 남은복리 |  |
|  | 사업단 | 사원코드 |  |
|  | 휴가년도 | 사원코드 |  |
|  | 본부 | 사원코드 |  |
|  | 본부 | 사원코드 |  |
|  | 사원코드 | 사원코드 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 센터(팀) | 센터명 |  |
| 4 | 팀 | 팀명 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 직급 | 직책코드 |  |
| 8 | 입사일 | 입사일자 |  |
| 9 | 재직
 구분 | 재직구분명 |  |
| 10 | 형태 | 형태 |  |
| 11 | 현급여 | 현급여 | #,### |
| 12 | 주민번호 | 주민번호 |  |
| 13 | 이메일 | 이메일 |  |
| 14 | 장애인 | 장애인구분 |  |
| 15 | 내근 | 내근여부 |  |
| 16 | 4대
 보험가입 | 사대보험가입여부 |  |
| 17 | 4대보험
 가입일자 | 사대보험가입일자 |  |
| 18 | 고용촉진
 대상자 | 고용촉진대상자여부 |  |
| 19 | 입사
 년차 | 입사년차 |  |
| 20 | 연차 | 연차 |  |
| 20 | 총
 연차 | 연차 |  |
| 21 | 사용
 일수 | 사용연차 |  |
| 22 | 남은
 일수 | 남은연차 |  |
| 23 | 복리 | 복리 |  |
| 23 | 총
 복리 | 복리 |  |
| 24 | 사용
 일수 | 사용복리 |  |
| 25 | 남은
 일수 | 남은복리 |  |
|  | 사업단 | 사업단명 |  |

### Buttons (25)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_calcHoliday`: **연차자동계산** → `div_search_btn_calcHoliday_onclick`
- `btn_createHoliday`: **자동계산저장** → `div_search_btn_createHoliday_onclick`
- `btn_save`: **저장** → `fn_btn_saveTabData_onclick`
- `btn_document`: ** 입사서류 조회** → `tpg__tpg_innerDT_btn_document_onclick`
- `btn_addRow`: **행추가** → `Tab00_tabpage1_btn_addRow_onclick`
- `btn_delRow`: **행삭제** → `Tab00_tabpage1_btn_delRow_onclick`
- `btn_save`: **저장** → `Tab00_tabpage1_btn_save_onclick`
- `btn_save`: **저장** → `fn_btn_saveTabData_onclick`
- `btn_delRow`: **행삭제** → `fn_btn_deleteTabRow_onclick`
- `btn_addRow`: **행추가** → `fn_btn_addTabRow_onclick`
- `btn_addRow`: **행추가** → `fn_btn_addTabRow_onclick`
- `btn_delRow`: **행삭제** → `fn_btn_deleteTabRow_onclick`
- `btn_save`: **저장** → `fn_btn_saveTabData_onclick`
- `btn_save`: **저장** → `fn_btn_saveTabData_onclick`
- `btn_addRow`: **행추가** → `fn_btn_addTabRow_onclick`
- `btn_delRow`: **행삭제** → `fn_btn_deleteTabRow_onclick`
- `btn_addFile2`: **파일첨부** → `Tab00_tabpage11_btn_addFile_onclick`
- `btn_delFile`: **파일삭제** → `Tab00_tabpage11_btn_delFile_onclick`
- `btn_save`: **저장** → `Tab00_tpg_upload_btn_save_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (10)

- **[business]** `ds_file.rowcount ==0` → 저장할 파일이 없습니다.
- **[range]** `ds_file.rowcount > 0 && ds_file.getCaseCount("CHK==true")<1` → 파일 선택이 되지 않았습니다.
- **[range]** `cnt > 50` → 최대 업로드 갯수는 50개 입니다.!
- **[business]** `e.errorcode == 0` → 저장 되었습니다.
- **[business]** `e.errorcode == 500` → 파일 업로드를 완료하지 못했습니다.!
- **[business]** `e.errormsg == "Success_dwn"` → download success
- **[range]** `nCD < 0` → 실패
- **[business]** `svcID == "Del_All"` → 삭제 되었습니다.
- **[business]** `!fn_isMaster()` → 사원을 선택해주세요.
- **[business]** `!fn_isMaster()` → 사원을 선택해주세요.
