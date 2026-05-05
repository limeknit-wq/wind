# Insaorg\OrgCmpPgm.xfdl

## API Calls (33)

**1. line 219** — callback: `fnAfterSearch`
- args: `"CD_DEPT="+sCd_Dept`
- inDatasets: ds_input=ds_input
- outDatasets: dsTreeNm+"=ds_output"

**2. line 269** — callback: `fn_afterSearchMnu`
- args: `"NO_EMP="+sNoEmp`
- outDatasets: ds_list=ds_output

**3. line 529** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_dept_mst:U

**4. line 556** — callback: `fn_aftergetNewDeptCode`
- outDatasets: _ds_New=ds_output

**5. line 581** — callback: `fn_aftergetNewDeptCode`
- outDatasets: _ds_New=ds_output

**6. line 685** — callback: `fn_afterSaveBank`
- args: `MOD=i`
- inDatasets: ds_input=ds_bank:U

**7. line 725** — callback: `fn_afterSaveJisacode`
- args: `MOD=i`
- inDatasets: ds_input=ds_jisacode:U

**8. line 765** — callback: ``

**9. line 804** — callback: `fn_afterSaveMCareer`
- args: `MOD=i`
- inDatasets: ds_input=ds_mcareer:U

**10. line 843** — callback: `fn_afterSaveInspect`
- args: `MOD=i`
- inDatasets: ds_input=ds_inspect:U

**11. line 895** — callback: `fn_afterSaveOContract`
- args: `MOD=i`
- inDatasets: ds_input=ds_ocontract:U

**12. line 1770** — callback: `fn_afterDeptHis`
- args: `점포코드="+sCdDept
		+" 구분=s`
- outDatasets: ds_org_his=ds_output", ds_approve=ds_out_approve", ds_jisa_suhis=ds_output_suhis

**13. line 1791** — callback: `fn_afterGetJisaCode`
- args: `"점포코드="+sCdDept`
- outDatasets: ds_jisacode=ds_out_jisa

**14. line 1808** — callback: ``
- args: `점포코드="+sCdDept
		+" 구분=s`
- outDatasets: ds_org_his=ds_out_approve

**15. line 1827** — callback: ``
- args: `점포코드="+sCdDept
		+" 구분=s`
- outDatasets: ds_jisa_suhis=ds_output_suhis

**16. line 1847** — callback: `fn_afterGetOrgDept`
- args: `점포코드="+sCdDept+
		 " GBN=U`
- outDatasets: ds_dept_mst=ds_output

**17. line 1960** — callback: `fn_afterBankList`
- args: `"점포코드="+sCdDept`
- inDatasets: ds_input=ds_input
- outDatasets: ds_bank=ds_output

**18. line 1978** — callback: ``

**19. line 1993** — callback: `fn_afterLeaseList`
- args: `"점포코드="+sCdDept`
- outDatasets: ds_lease00=ds_output_Lease

**20. line 2008** — callback: `fn_afterLeaseShare`
- args: `"점포코드="+sCdDept`
- outDatasets: ds_leaseShare=ds_output_LeaseShare

**21. line 2024** — callback: `fn_afterLeaseSub`
- args: `"점포코드="+sCdDept`
- outDatasets: ds_leaseSub=ds_output_LeaseSub

**22. line 2041** — callback: `fn_afterMCareerList`
- args: `"점포코드="+sCdDept`
- outDatasets: ds_mcareer=ds_output

**23. line 2057** — callback: `fn_afterOContractList`
- args: `"점포코드="+sCdDept`
- outDatasets: ds_ocontract=ds_output

**24. line 2080** — callback: `fn_afterInspectList`
- args: `MOD=OrgCmpPgm`
- inDatasets: ds_input=ds_input2
- outDatasets: ds_inspect=ds_output

**25. line 2096** — callback: `fn_after_his001`
- args: `"점포코드="+sCdDept`
- outDatasets: ds_tab2_infohis=ds_output

**26. line 2318** — callback: `fn_afterGetUpDept`
- inDatasets: ds_input=_ds_up
- outDatasets: _ds_UpDept=ds_output

**27. line 2385** — callback: `fn_afterSave_moveOrg`
- inDatasets: ds_input=ds_dept_mst:U

**28. line 2465** — callback: `fn_afterSave_approve`
- inDatasets: ds_input=ds_approve:U

**29. line 2497** — callback: `fn_afterGetUpDept`
- inDatasets: ds_input=_ds_up
- outDatasets: _ds_UpDept=ds_output

**30. line 2570** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_dept_mst:U

**31. line 3025** — callback: `fn_afterSave_ds_org_his`
- inDatasets: ds_input=ds_org_his:U

**32. line 3107** — callback: `fn_afterSave_suhis`
- inDatasets: ds_input=ds_jisa_suhis:U

**33. line 3183** — callback: `fn_afterSaveJisacode`
- args: `MOD=i`
- inDatasets: ds_input=ds_jisacode:U

## DTOs (Datasets)

### `_ds_New` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `_ds_UpDept` (3 cols)

| Column | Type | Size |
|---|---|---|
| 순서1 | FLOAT | 11 |
| 순서3 | FLOAT | 20 |
| 지역코드 | STRING | 256 |

### `_ds_up` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 레벨 | STRING | 256 |
| 점포코드 | STRING | 256 |

### `ds_OrgGbn` (3 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |
| NO_SORT | STRING | 256 |

### `ds_approve` (11 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 결재구분 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 결재라인 | STRING | 256 |
| 결재라인명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |
| 등록사원코드 | STRING | 256 |

### `ds_bank` (9 cols)

| Column | Type | Size |
|---|---|---|
| CD_COMPANY | STRING | 256 |
| ACC_ITEMCD | STRING | 256 |
| ACCOUNTNUM | STRING | 256 |
| BANKNM | STRING | 256 |
| DEPOSITOR | STRING | 256 |
| OPENDT | STRING | 256 |
| CLOSEDT | STRING | 256 |
| YN_USE | STRING | 256 |
| NO_REGIST | STRING | 256 |

### `ds_dept_mst` (98 cols)

| Column | Type | Size |
|---|---|---|
| GBN | STRING | 256 |
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 점포명_단축 | STRING | 256 |
| 점포명_풀네임 | STRING | 256 |
| 홈피게시명 | STRING | 256 |
| 점포분류 | STRING | 256 |
| 점포레벨 | STRING | 256 |
| 트리레벨 | INT | 256 |
| 직상점포코드 | STRING | 256 |
| 지역코드 | STRING | 256 |
| 레벨위치 | INT | 256 |
| 개설일자 | STRING | 256 |
| 폐쇄일자 | STRING | 256 |
| 최종개편일 | STRING | 256 |
| 최종개편사유 | STRING | 256 |
| 해외여부 | STRING | 256 |
| 그룹지점코드 | STRING | 256 |
| 섹션코드 | STRING | 256 |
| 계정구분 | STRING | 256 |
| 사용여부 | STRING | 256 |
| 화면표시여부 | STRING | 256 |
| 회사코드 | STRING | 256 |
| 채널 | STRING | 256 |
| 본부 | STRING | 256 |
| 사업단 | STRING | 256 |
| 지사 | STRING | 256 |
| 지점 | STRING | 256 |
| 팀 | STRING | 256 |
| 점포코드01 | STRING | 256 |
| 점포코드02 | STRING | 256 |
| 점포코드03 | STRING | 256 |
| 점포코드04 | STRING | 256 |
| 점포구분 | STRING | 256 |
| 폐점여부 | STRING | 256 |
| 입보확약서 | STRING | 256 |
| 주소 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 휴대폰 | STRING | 256 |
| 전화번호 | STRING | 256 |
| 팩스번호 | STRING | 256 |
| 설립승인일 | STRING | 256 |
| 협회신고일 | STRING | 256 |
| 협회폐쇄일 | STRING | 256 |
| 협회지점번호 | STRING | 256 |
| 협회등록지점장코드 | STRING | 256 |
| 협회등록지점장명 | STRING | 256 |
| 사용인감번호 | STRING | 256 |
| 협회신고명 | STRING | 256 |
| 직할점포코드 | STRING | 256 |
| 직할점포명 | STRING | 256 |
| 직할여부 | STRING | 256 |
| 지점합산여부 | STRING | 256 |
| 본지사계약 | STRING | 256 |
| 수수료대상유무 | STRING | 256 |
| 소득정산대상유무 | STRING | 256 |
| 점포영업유무 | STRING | 256 |
| 심사대상유무 | STRING | 256 |
| 지사등급 | STRING | 256 |
| 점포규정등급 | STRING | 256 |
| 평가공제율 | BIGDECIMAL | 256 |
| 도입점포코드 | STRING | 256 |
| ov개시년월 | STRING | 256 |
| 점포유형 | STRING | 256 |
| 배출이전계약적용 | STRING | 256 |
| 배출이전등급 | STRING | 256 |
| 과거조직코드 | STRING | 256 |
| 과거점포코드 | STRING | 256 |
| upOrgNm | STRING | 256 |
| 도입점포명 | STRING | 256 |
| 승감격여부 | STRING | 10 |
| 승감격일자 | STRING | 8 |
| 순서1 | STRING | 256 |
| 순서2 | STRING | 256 |
| 순서3 | STRING | 256 |
| 등록사원코드 | STRING | 256 |
| 등록일자 | STRING | 256 |
| 수정사원코드 | STRING | 256 |
| 수정일자 | STRING | 256 |
| 본지사계약제출지점장 | STRING | 256 |
| 대표자명 | STRING | 256 |
| TM영업여부 | STRING | 256 |
| 관리책임자 | STRING | 256 |
| 책임자생년월일 | STRING | 256 |
| 협회신고구분 | STRING | 256 |
| 분담금대상여부 | STRING | 10 |
| 정산방식 | STRING | 10 |
| 협회등록유무 | STRING | 1 |
| 파트마감여부 | STRING | 1 |
| 모점포코드 | STRING | 256 |
| OM | STRING | 256 |
| OM명 | STRING | 256 |
| 점포분할일자 | STRING | 256 |
| 지점장휴대폰 | STRING | 256 |
| 비고 | STRING | 256 |
| 사업단고유코드 | STRING | 256 |
| 평수 | STRING | 256 |
| 최종개편일_OLD | STRING | 256 |

### `ds_file` (6 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | BIGDECIMAL | 256 |
| FILE_NAME | STRING | 256 |
| FILE_URL | STRING | 256 |
| FILE_SIZE | STRING | 256 |
| BINFILE | BLOB | 256 |
| CHK | STRING | 256 |

### `ds_histlist` (27 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 20 |
| 상태 | STRING | 6 |
| 변경일자 | STRING | 8 |
| 부서코드 | STRING | 10 |
| 사업장명 | STRING | 50 |
| 점포약어명 | STRING | 256 |
| 사업자번호 | STRING | 15 |
| 법인번호 | STRING | 20 |
| 주소 | STRING | 100 |
| 우편번호 | STRING | 6 |
| 대표자명 | STRING | 30 |
| 핸드폰번호 | STRING | 20 |
| 전화번호 | STRING | 20 |
| 팩스번호 | STRING | 20 |
| 설립일_승인일 | STRING | 8 |
| 수수료정산_사용권한 | STRING | 1 |
| 신설일자_협회신고일 | STRING | 8 |
| 폐지일자_지점폐쇄일 | STRING | 8 |
| 사용유무 | STRING | 6 |
| 소득정산대상유무 | STRING | 1 |
| 점포현황표시여부 | STRING | 1 |
| 지사등급 | STRING | 5 |
| 도입지사 | STRING | 10 |
| 협회등록지점장 | STRING | 30 |
| 변경_소속 | STRING | 10 |
| 변경_사번 | STRING | 10 |
| 변경_사원명 | STRING | 40 |

### `ds_input` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 256 |
| 사용여부 | STRING | 256 |
| 점포명 | STRING | 256 |
| teamGBN | STRING | 256 |
| 협회지점번호 | STRING | 256 |
| 폐쇄조직포함 | STRING | 256 |
| 협회등록지점장명 | STRING | 256 |
| 점포코드 | STRING | 256 |
| MOD | STRING | 256 |
| 임대료일련번호 | STRING | 256 |

### `ds_input2` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 주소 | STRING | 256 |

### `ds_inspect` (14 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 일련번호 | STRING | 20 |
| 점검자 | STRING | 100 |
| 기타점검자 | STRING | 100 |
| 실사시작일 | STRING | 8 |
| 실사종료일 | STRING | 8 |
| 점검방법 | STRING | 100 |
| 점검내용 | STRING | 500 |
| 우편번호 | STRING | 6 |
| 주소 | STRING | 200 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | STRING | 8 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | STRING | 8 |

### `ds_jisa_suhis` (8 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 구분 | STRING | 3 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 시작년월 | STRING | 6 |
| 종료년월 | STRING | 6 |
| 변경사유 | STRING | 256 |

### `ds_jisacode` (15 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 등록지사코드 | STRING | 256 |
| 보험사지점명 | STRING | 256 |
| 휴대폰 | STRING | 256 |
| 관리지점명 | STRING | 256 |
| FAX | STRING | 256 |
| 관리지점장 | STRING | 256 |
| 담당총무 | STRING | 256 |
| 연락처 | STRING | 256 |
| 아이디 | STRING | 256 |
| 패스워드 | STRING | 256 |
| 인증번호 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_lease` (8 cols)

| Column | Type | Size |
|---|---|---|
| 지점명 | STRING | 256 |
| 건물명 | STRING | 256 |
| 보증금 | STRING | 256 |
| 주소 | STRING | 256 |
| 계약시작일 | STRING | 256 |
| 계약종료일 | STRING | 256 |
| 쉐어링여부 | STRING | 256 |
| 임대료일련번호 | STRING | 256 |

### `ds_lease00` (10 cols)

| Column | Type | Size |
|---|---|---|
| 지점명 | STRING | 256 |
| 건물명 | STRING | 256 |
| 보증금 | STRING | 256 |
| 주소 | STRING | 256 |
| 계약시작일 | STRING | 256 |
| 계약종료일 | STRING | 256 |
| 쉐어링여부 | STRING | 256 |
| 임대료일련번호 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 등록사원코드 | STRING | 256 |

### `ds_leaseShare` (9 cols)

| Column | Type | Size |
|---|---|---|
| 대표지점 | STRING | 256 |
| 쉐어링지점명 | STRING | 256 |
| 담당연락처 | STRING | 256 |
| 주소 | STRING | 256 |
| 건물명 | STRING | 256 |
| 쉐어계약시작일 | STRING | 256 |
| 쉐어계약종료일 | STRING | 256 |
| 종료여부 | STRING | 256 |
| 종료일자 | STRING | 256 |

### `ds_leaseSub` (30 cols)

| Column | Type | Size |
|---|---|---|
| 지점명 | STRING | 256 |
| 건물명 | STRING | 256 |
| 지급항목 | STRING | 256 |
| 비용_임차료 | STRING | 256 |
| 비용_정액관리비 | STRING | 256 |
| 비용_실비 | STRING | 256 |
| 비용_전기료 | STRING | 256 |
| 비용_청소비 | STRING | 256 |
| 납입일자_임차료 | STRING | 256 |
| 납입일자_정액관리비 | STRING | 256 |
| 납입일자_실비 | STRING | 256 |
| 납입일자_전기료 | STRING | 256 |
| 납입일자_청소비 | STRING | 256 |
| 계좌번호_임차료 | STRING | 256 |
| 계좌번호_정액관리비 | STRING | 256 |
| 계좌번호_실비 | STRING | 256 |
| 계좌번호_전기료 | STRING | 256 |
| 계좌번호_청소비 | STRING | 256 |
| 예금주_임차료 | STRING | 256 |
| 예금주_정액관리비 | STRING | 256 |
| 예금주_실비 | STRING | 256 |
| 예금주_전기료 | STRING | 256 |
| 예금주_청소비 | STRING | 256 |
| 은행코드_임차료 | STRING | 256 |
| 은행코드_정액관리비 | STRING | 256 |
| 은행코드_실비 | STRING | 256 |
| 은행코드_전기료 | STRING | 256 |
| 은행코드_청소비 | STRING | 256 |
| 소속설계사수 | STRING | 256 |
| 임대료일련번호 | STRING | 256 |

### `ds_list` (58 cols)

| Column | Type | Size |
|---|---|---|
| CD_PROGRAM | STRING | 15 |
| NM_PROGRAM | STRING | 100 |
| CD_PARENT | STRING | 15 |
| NO_LEVEL | BIGDECIMAL | 20 |
| CD_PROGRAMGBN | STRING | 50 |
| YN_USE | STRING | 1 |
| URL | STRING | 300 |
| NO_DISPLAY | BIGDECIMAL | 20 |
| BTN_SAVE | STRING | 1 |
| BTN_NEW | STRING | 1 |
| BTN_DEL | STRING | 1 |
| BTN_VIEW | STRING | 1 |
| BTN_PRT | STRING | 1 |
| BTN_EXCEL | STRING | 1 |
| BTN_NAM_01 | STRING | 50 |
| BTN_YN_01 | STRING | 1 |
| BTN_NAM_02 | STRING | 50 |
| BTN_YN_02 | STRING | 1 |
| BTN_NAM_03 | STRING | 50 |
| BTN_YN_03 | STRING | 1 |
| BTN_NAM_04 | STRING | 50 |
| BTN_YN_04 | STRING | 1 |
| BTN_NAM_05 | STRING | 50 |
| BTN_YN_05 | STRING | 1 |
| BTN_NAM_06 | STRING | 50 |
| BTN_YN_06 | STRING | 1 |
| BTN_NAM_07 | STRING | 50 |
| BTN_YN_07 | STRING | 1 |
| BTN_NAM_08 | STRING | 50 |
| BTN_YN_08 | STRING | 1 |
| BTN_NAM_09 | STRING | 50 |
| BTN_YN_09 | STRING | 1 |
| BTN_NAM_10 | STRING | 50 |
| BTN_YN_10 | STRING | 1 |
| BTN_NAM_11 | STRING | 50 |
| BTN_YN_11 | STRING | 1 |
| BTN_NAM_12 | STRING | 50 |
| BTN_YN_12 | STRING | 1 |
| BTN_NAM_13 | STRING | 50 |
| BTN_YN_13 | STRING | 1 |
| BTN_NAM_14 | STRING | 50 |
| BTN_YN_14 | STRING | 1 |
| BTN_NAM_15 | STRING | 50 |
| BTN_YN_15 | STRING | 1 |
| BTN_NAM_16 | STRING | 50 |
| BTN_YN_16 | STRING | 1 |
| BTN_NAM_17 | STRING | 50 |
| BTN_YN_17 | STRING | 1 |
| BTN_NAM_18 | STRING | 50 |
| BTN_YN_18 | STRING | 1 |
| BTN_NAM_19 | STRING | 50 |
| BTN_YN_19 | STRING | 1 |
| BTN_NAM_20 | STRING | 50 |
| BTN_YN_20 | STRING | 1 |
| REG_NOEMP | STRING | 10 |
| REG_DATE | DATETIME | 23 |
| EDT_NOEMP | STRING | 10 |
| EDT_DATE | DATETIME | 23 |

### `ds_mcareer` (10 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 일련번호 | STRING | 20 |
| 이력구분 | STRING | 10 |
| 근무시작일자 | STRING | 8 |
| 근무종료일자 | STRING | 8 |
| 이력사항 | STRING | 200 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | STRING | 23 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | STRING | 23 |

### `ds_ocontract` (11 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 일련번호 | STRING | 20 |
| 시작일자 | STRING | 8 |
| 종료일자 | STRING | 8 |
| 문서번호 | STRING | 500 |
| 메모 | STRING | 500 |
| 사용여부 | STRING | 1 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | STRING | 23 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | STRING | 23 |

### `ds_org_his` (14 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 개편일자 | STRING | 256 |
| 개편사유 | STRING | 256 |
| 시작년월 | STRING | 256 |
| 종료년월 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 작업사원코드 | STRING | 256 |
| 작업사원명 | STRING | 256 |

### `ds_susuMthod` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 데이터 | STRING | 256 |

### `ds_tab2_infohis` (18 cols)

| Column | Type | Size |
|---|---|---|
| 변경일자 | STRING | 256 |
| 변경후_점포명 | STRING | 256 |
| 변경후_우편번호 | STRING | 256 |
| 변경후_휴대폰 | STRING | 256 |
| 변경후_전화번호 | STRING | 256 |
| 변경후_FAX | STRING | 256 |
| 변경후_상세주소 | STRING | 256 |
| 변경후_세부주소 | STRING | 256 |
| 변경후_점포장 | STRING | 256 |
| 변경후_협회등록유무 | STRING | 256 |
| 변경후_협회번호 | STRING | 256 |
| 변경후_협회지점명 | STRING | 256 |
| 변경후_협회등록일 | STRING | 256 |
| 변경후_협회말소일 | STRING | 256 |
| 변경후_협회등록지점장 | STRING | 256 |
| 변경후_지역 | STRING | 256 |
| 수정사원명 | STRING | 256 |
| 변경후_주소 | STRING | 500 |

### `ds_tree` (10 cols)

| Column | Type | Size |
|---|---|---|
| lvl | INT | 11 |
| 점포코드 | STRING | 50 |
| 직상점포코드 | STRING | 50 |
| 점포명 | STRING | 256 |
| 레벨 | STRING | 256 |
| 사용여부 | STRING | 256 |
| 시작일 | STRING | 256 |
| 종료일 | STRING | 256 |
| 직상점포명 | STRING | 256 |
| 폐점색깔 | STRING | 256 |

### `ds_tree_nm` (22 cols)

| Column | Type | Size |
|---|---|---|
| lvl | INT | 11 |
| 점포코드 | STRING | 50 |
| 직상점포코드 | STRING | 50 |
| 점포명 | STRING | 256 |
| 레벨 | STRING | 256 |
| 사용여부 | STRING | 256 |
| 시작일 | STRING | 256 |
| 종료일 | STRING | 256 |
| 직상점포명 | STRING | 256 |
| 협회지점번호 | STRING | 256 |
| 사업단 | STRING | 256 |
| 본부 | STRING | 256 |
| 지점 | STRING | 256 |
| 센터 | STRING | 256 |
| 팀 | STRING | 256 |
| 협회등록지점장명 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 폐점색깔 | STRING | 256 |

### `ds_userList` (5 cols)

| Column | Type | Size |
|---|---|---|
| ID_USER | string | 32 |
| NO_EMP | string | 32 |
| NM_KORNAME | string | 32 |
| CD_JOBRES | string | 32 |
| CD_AUTHORITY | string | 32 |

### `ds_useyn` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `innerdataset` (8 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (74)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_06`: 15
- `stc_07`: 15
- `sta_Search02`: 조직명
- `stc_10`: 10
- `sta_Search03`: 협회지점번호
- `stc_02`: 15
- `stc_03`: 10
- `stc_04`: 15
- `sta_Search04`: 대표자명
- `stc_40`: 15
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `stc_01`: 3
- `stc_cdProgram`: 조직코드
- `stc_nmProgram`: 조직명
- `stc_noDisplay`: 조직구분
- `stc_noLevel`: 조직레벨
- `stc_authBtn01`: 개설일자
- `stc_authBtn02`: 폐쇄일자
- `stc_authBtn03`: 개편사유
- `stc_authBtn10`: 화면표시여부
- `stc_authBtn17`: 사용여부
- `stc_noDisplay00`: 상위조직
- `stc_cdProgram`: 프로그램ID
- `stc_nmProgram`: 프로그램명
- `stc_cdParent`: 상위메뉴코드
- `stc_noDisplay`: 순서
- `stc_noLevel`: 레벨
- `stc_url`: URL
- `stc_authBtn01`: 버튼1
- `stc_authBtn02`: 버튼2
- `stc_authBtn03`: 버튼3
- `stc_authBtn05`: 버튼5
- `stc_authBtn06`: 버튼6
- `stc_authBtn07`: 버튼7
- _... and 34 more_

### Input Controls (67)
- **Edit** (35): edt_search01, edt_search03, edt_search02, edt_cdProgram, edt_nmProgram, edt_cdProgram, edt_nmProgram, edt_noLevel, edt_btn01Nm, edt_btn02Nm, edt_btn05Nm, edt_btn06Nm, edt_btn09Nm, edt_btn10Nm, edt_btn13Nm, edt_boardId, upOrg, edt_CdDivision, edt_btn09Nm00, Edit00, Edit01, Edit02, edt_boardId01, edt_
- **Combo** (9): cbo_cdParent, Combo00, Combo01, Combo05, Combo02, Combo12, Combo03, cbo_hiden1, cbo_hiden2
- **Radio** (1): Radio00
- **CheckBox** (16): CheckBox00, chk_ynUse, chk_btnYn01, chk_btnYn02, chk_btnYn05, chk_btnYn06, chk_btnYn09, chk_btnYn10, chk_btnYn15, chk_btnYn19, chk_btnSave, chk_btnNew, chk_btnDelete, chk_btnView, chk_btnPrint, chk_btnExcel
- **MaskEdit** (2): mae_noDisplay, MaskEdit00
- **Calendar** (4): Calendar00, Calendar01, Calendar00, Calendar01

### Combo/Radio Options
- **Combo05** (Combo): T=예 | F=아니오
- **Combo02** (Combo): T=예 | F=아니오
- **Combo12** (Combo): T=등록 | N=미등록 | F=폐점
- **Radio00** (Radio): 0=접기 | 1=열기

### UI ↔ Dataset Bindings (34)
- `div_detail01.exTelNoMask01.value` ↔ `ds_dept_mst.팩스번호`
- `div_detail01.edt_boardId00.value` ↔ `ds_dept_mst.OM`
- `div_detail01.Edit04.value` ↔ `ds_dept_mst.OM명`
- `div_search.edt_search01.value` ↔ `ds_input.점포명`
- `div_detail00.edt_cdProgram.value` ↔ `ds_dept_mst.점포코드`
- `div_detail00.edt_nmProgram.value` ↔ `ds_dept_mst.점포명`
- `div_detail00.Combo00.value` ↔ `ds_dept_mst.점포분류`
- `div_detail00.Combo01.value` ↔ `ds_dept_mst.점포레벨`
- `div_detail00.upOrg.value` ↔ `ds_dept_mst.upOrgNm`
- `div_detail00.edt_CdDivision.value` ↔ `ds_dept_mst.최종개편사유`
- `div_detail00.Combo05.value` ↔ `ds_dept_mst.화면표시여부`
- `div_detail01.edt_boardId01.value` ↔ `ds_dept_mst.협회신고명`
- `div_detail01.edt_boardId03.value` ↔ `ds_dept_mst.협회등록지점장코드`
- `div_detail01.edt_boardId04.value` ↔ `ds_dept_mst.협회지점번호`
- `div_detail01.Calendar00.value` ↔ `ds_dept_mst.협회신고일`
- `div_detail01.Calendar01.value` ↔ `ds_dept_mst.협회폐쇄일`
- `div_detail01.Edit00.value` ↔ `ds_dept_mst.우편번호`
- `div_detail01.Edit02.value` ↔ `ds_dept_mst.주소`
- `div_detail00.Calendar00.value` ↔ `ds_dept_mst.개설일자`
- `div_detail00.Calendar01.value` ↔ `ds_dept_mst.폐쇄일자`
- `div_detail01.Combo12.value` ↔ `ds_dept_mst.협회등록유무`
- `div_search.edt_search03.value` ↔ `ds_input.협회등록지점장명`
- `div_search.edt_search02.value` ↔ `ds_input.협회지점번호`
- `div_detail01.Edit05.value` ↔ `ds_dept_mst.협회등록지점장명`
- `div_detail00.Combo02.value` ↔ `ds_dept_mst.사용여부`
- `div_detail01.exTelNoMask00.value` ↔ `ds_dept_mst.전화번호`
- `div_detail00.MaskEdit00.value` ↔ `ds_dept_mst.최종개편일`
- `div_detail01.Combo03.value` ↔ `ds_dept_mst.지역코드`
- `div_detail00.edt_btn09Nm00.value` ↔ `ds_dept_mst.순서3`
- `div_detail01.Edit07.value` ↔ `ds_dept_mst.지점장휴대폰`
- _... and 4 more_

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 개편사유 |  |
| 1 | 개편사유 | 개편사유 |  |
| 2 | 지점 | 시작년월 | yyyy-MM |
| 2 | 시작년월 | 시작년월 | yyyy-MM |
| 3 | 센터(팀) | 종료년월 | yyyy-MM |
| 3 | 종료년월 | 종료년월 | yyyy-MM |
| 4 | 팀 | 사업단명 |  |
| 4 | 조직명 (변경이력) | 사업단명 |  |
| 9 | 최종 작업사원 | 작업사원코드 |  |
|  | 사업단 | 개편일자 |  |
|  | 개편일 | 개편일자 |  |

**`grd_tree` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 조직명 | 점포명 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점코드 | .. |  |
| 1 | 변경전 기본정보 | .. |  |
| 1 | 점포명 | .. |  |
| 1 | 기타점검자 | .. |  |
| 1 | 시작일자 | .. |  |
| 2 | 관리지점명 | 구분 |  |
| 2 | 전화번호 | 구분 |  |
| 2 | 실사일자 | 구분 |  |
| 2 | 시작일 | 구분 |  |
| 2 | 종료일자 | 구분 |  |
| 2 | 구분 | 구분 |  |
| 3 | 보험사지점명 | 시작년월 | ####-## |
| 3 | 우편번호 | 시작년월 | ####-## |
| 3 | 종료일 | 시작년월 | ####-## |
| 3 | 비고 | 시작년월 | ####-## |
| 3 | 시작년월 | 시작년월 | ####-## |
| 4 | 지점장명 | 종료년월 | ####-## |
| 4 | 상세주소 | 종료년월 | ####-## |
| 4 | 점검방법 | 종료년월 | ####-## |
| 4 | 종료년월 | 종료년월 | ####-## |
| 5 | 지점장연락처 | 변경사유 |  |
| 5 | 변경후 기본정보 | 변경사유 |  |
| 5 | 점포명 | 변경사유 |  |
| 5 | 점검내용 | 변경사유 |  |
| 5 | 변경사유 | 변경사유 |  |
| 6 | 총무 | 우편번호 |  |
| 6 | 전화번호 | 우편번호 |  |
| 6 | 우편
 번호 | 우편번호 |  |
| 7 | 지점전화 | 주소 |  |
| 7 | 우편번호 | 주소 |  |
| 7 | 주소 | 주소 |  |
| 8 | FAX |  |  |
| 8 | 상세주소 |  |  |
| 8 | 첨부 |  |  |
| 9 | 아이디 | 변경후_점포장 |  |
| 9 | 지점장 | 변경후_점포장 |  |
| 10 | 패스워드 | 변경후_휴대폰 |  |
| 10 | 휴대폰 | 변경후_휴대폰 |  |
| 11 | 인증번호 | 변경후_협회등록유무 |  |
| 11 | 협회등록정보 | 변경후_협회등록유무 |  |
| 11 | 등록유무 | 변경후_협회등록유무 |  |
| 12 | 비고 | 변경후_협회번호 |  |
| 12 | 협회번호 | 변경후_협회번호 |  |
| 13 | 협회지점명 | 변경후_협회지점명 |  |
| 14 | 협회등록일 | 변경후_협회등록일 |  |
| 15 | 협회말소일 | 변경후_협회말소일 |  |
| 16 | 협회등록지점장 | 변경후_협회등록지점장 |  |
| 17 | 수정사원명 | 수정사원명 |  |
|  | 보험사 | 사원명 |  |
|  | 변경일자 | 사원명 |  |
|  | 점검자 | 사원명 |  |
|  | 차수 | 사원명 |  |
|  | 조직장(지점) | 사원명 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 비고 | 메모 |  |

### Buttons (23)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_10`: **조직이동 [저장]** → `div_detail00_btn_10_onclick`
- `Button00`: **폐쇄적용** → `div_detail00_Button00_onclick`
- `Button00`: **..** → `div_detail01_Button00_onclick`
- `btn_add_2`: **행추가** → `fn_new_detail`
- `btn_del_2`: **행삭제** → `fn_new_detail`
- `btn_tab5_save`: **저장** → `Tab00_tabpage2_btn_tab5_save_onclick`
- `btn_tab1_excel`: **엑셀** → `Tab00_tabpage2_btn_tab1_excel_onclick`
- `btn_add_4`: **행추가** → `fn_new_detail`
- `btn_del_4`: **행삭제** → `fn_new_detail`
- `btn_add_7`: **행추가** → `fn_new_detail`
- `btn_del_7`: **행삭제** → `fn_new_detail`
- `btn_15`: **저장** → `Tab00_tabpage8_btn_15_onclick`
- `btn_16`: **행삭제** → `Tab00_tabpage8_btn_16_onclick`
- `Button01`: ** 저장** → `Tab00_tabpage10_Button01_onclick`
- `btn_04`: **행추가** → `Tab00_tabpage10_btn_02_onclick`
- `btn_05`: **행삭제** → `Tab00_tabpage10_btn_03_onclick`
- `btn_02`: **신규조직등록** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (13)

- **[business]** `` → 삭제
- **[business]** `sChkDeptName == ''` → 조직명을 등록하세요 !!
- **[business]** `sChkDept == ''` → 조직분류를 선택하세요 !!
- **[business]** `sChkSave == ''` → 상위 조직을 선택하세요 !!
- **[business]** `rtnUpDeptLevel == '2' && thelv == '4'` → 상위조직의 레벨이 신규조직레벨보다 높아야 합니다. !! 상위조직을 다시 선택하세요 !!
- **[business]** `dsMST == true` → dsMST
- **[business]** `reloadAfterSave == true` → 출력
- **[business]** `reloadAfterSave == true` → 엑셀
- **[business]** `rtnUpDeptLevel == '2' && thelv == '4'` → 상위조직의 레벨이 신규조직레벨보다 높아야 합니다. !! 상위조직을 다시 선택하세요 !!
- **[business]** `ErrorCode <> 0` → 지점을 이동하셨으면, 이동한지점의 본점(직할)을 수정하셔야 합니다(수수료에 영향)!!
- **[required]** `Base.isEmpty(rtn)` → 신청한 '조직구분(레벨)'의 직전 상위 조직까지만 선택 가능합니다. 상위조직을 다시 선택하세요 !!
- **[business]** `OrgGbn != "04"` → 지점조직 레벨에서만 지점코드 등록이 가능합니다. !
- **[business]** `sDeptLevel != '4'` → 지점에서만 지점코드 관리가 가능합니다.!!
