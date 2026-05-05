# Contract\CollectionUpload.xfdl

## API Calls (27)

**1. line 329** — callback: `schCallBack`
- args: `fv_schArg`
- inDatasets: "ds_input="
- outDatasets: "=ds_list"

**2. line 379** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_payTmpList:U

**3. line 451** — callback: `fn_afterMasterApply`
- inDatasets: ds_input=ds_input3

**4. line 870** — callback: ``
- args: `"업로드구분="	+ "수금"
		  + " 보험사코드="	+ insureCD
		  + " 상세구분="	+ dGubun`
- outDatasets: ds_pattern=ds_patternList

**5. line 891** — callback: ``
- args: `"업로드구분="	+ "수금"
		  + " 계약구분="	+ dGubun
		  + " 처리구분="	+ "제거"
		  + " 보험사코드="	+ insureCD`
- outDatasets: ds_removeOption=ds_procOptionList

**6. line 912** — callback: ``
- args: `"업로드구분="	+ "수금"
		  + " 계약구분="	+ ""
		  + " 보험사코드="	+ insureCD`
- outDatasets: ds_option=ds_optionList

**7. line 1617** — callback: `fv_callBackfnc_del`
- args: `fv_arg`
- inDatasets: ds_input=

**8. line 1726** — callback: `fn_callback_upload`
- args: `fv_arg`
- inDatasets: "ds_input="

**9. line 1751** — callback: `fv_callBackfnc_app`
- args: `fv_arg`
- inDatasets: ds_input=

**10. line 1787** — callback: `fn_afterPatternSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_pattern:U

**11. line 1823** — callback: `fn_afterRemoveOptSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_removeOption:U

**12. line 1858** — callback: `fn_afterOptSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_option:U

**13. line 2165** — callback: `fn_afterProcOptSearch`
- args: `"보험사코드=" + afterInsureCD`
- outDatasets: ds_saveOption=ds_list

**14. line 2205** — callback: `fn_afterProcOptSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_saveOption:U

**15. line 2241** — callback: `fn_afterPayApply`
- args: `fv_arg`
- inDatasets: ds_input=ds_input

**16. line 2289** — callback: `fn_afterDelete`
- args: `"업적년월="		+ delDate
		  + " 보험사코드="	+ delInsure`
- inDatasets: ds_input=

**17. line 2331** — callback: `fn_afterSearchPayDetail`
- args: `"WORK_SDATE="		+ schDate
			+ " INSURE_CD="		+ schInsureCD
			+ " INSURE_NUM="	+ schInsureNum
			+ " PAY_TERM="		+ schNumTerm`
- inDatasets: ds_input=
- outDatasets: "=ds_list"

**18. line 2516** — callback: ``
- args: `"보험사코드="+ insureCD`
- outDatasets: ds_his=ds_output_his

**19. line 2546** — callback: ``
- args: `NumGbn=수납`
- outDatasets: ds_suNum=ds_outputSuNum

**20. line 2678** — callback: `fn_afterWorkControl`

**21. line 3618** — callback: `fn_afterSearchPay5_del`
- args: `"수금반영일자="		+ sDate
					+ " 보험사코드="		+ sInsure
					+ " 수금번호="  		+ suNum`
- inDatasets: ds_input=

**22. line 3643** — callback: `fn_afterSearchPay5`
- args: `"수금반영일자="		+ sDate
					+ " 보험사코드="		+ sInsure
					+ " 수금번호="  		+ suNum
					+ " 구분="	+ sGbn`
- inDatasets: ds_input=
- outDatasets: ds_tab4_dtl=ds_output

**23. line 3716** — callback: `schCallBack`
- inDatasets: "ds_input="
- outDatasets: "=ds_list"

**24. line 3741** — callback: `fn_afterSearchTab2_List`
- args: `"구분=s"	 
					+ " 보험사코드="		+ sInsure`
- inDatasets: ds_input=
- outDatasets: ds_tab2_misList=ds_output

**25. line 3795** — callback: `fn_afterSearchTab2_ListSave`
- args: `"구분=A 보험사코드="+stdInsureCD`
- inDatasets: ds_input=ds_tab2_misList:U

**26. line 3830** — callback: `fn_afterSearchTab2_List2`
- args: `"구분=s2"	 
					+ " 보험사코드="		+ sInsure`
- inDatasets: ds_input=
- outDatasets: ds_tab2_misList2=ds_output

**27. line 3880** — callback: `fn_afterSearchTab2_ListSave2`
- args: `"구분=B 보험사코드="+stdInsureCD`
- inDatasets: ds_input=ds_tab2_misList2:U

## DTOs (Datasets)

### `ds_RAW_data` (100 cols)

| Column | Type | Size |
|---|---|---|
| Column0 | STRING | 256 |
| Column1 | STRING | 256 |
| Column2 | STRING | 256 |
| Column3 | STRING | 256 |
| Column4 | STRING | 256 |
| Column5 | STRING | 256 |
| Column6 | STRING | 256 |
| Column7 | STRING | 256 |
| Column8 | STRING | 256 |
| Column9 | STRING | 256 |
| Column10 | STRING | 256 |
| Column11 | STRING | 256 |
| Column12 | STRING | 256 |
| Column13 | STRING | 256 |
| Column14 | STRING | 256 |
| Column15 | STRING | 256 |
| Column16 | STRING | 256 |
| Column17 | STRING | 256 |
| Column18 | STRING | 256 |
| Column19 | STRING | 256 |
| Column20 | STRING | 256 |
| Column21 | STRING | 256 |
| Column22 | STRING | 256 |
| Column23 | STRING | 256 |
| Column24 | STRING | 256 |
| Column25 | STRING | 256 |
| Column26 | STRING | 256 |
| Column27 | STRING | 256 |
| Column28 | STRING | 256 |
| Column29 | STRING | 256 |
| Column30 | STRING | 256 |
| Column31 | STRING | 256 |
| Column32 | STRING | 256 |
| Column33 | STRING | 256 |
| Column34 | STRING | 256 |
| Column35 | STRING | 256 |
| Column36 | STRING | 256 |
| Column37 | STRING | 256 |
| Column38 | STRING | 256 |
| Column39 | STRING | 256 |
| Column40 | STRING | 256 |
| Column41 | STRING | 256 |
| Column42 | STRING | 256 |
| Column43 | STRING | 256 |
| Column44 | STRING | 256 |
| Column45 | STRING | 256 |
| Column46 | STRING | 256 |
| Column47 | STRING | 256 |
| Column48 | STRING | 256 |
| Column49 | STRING | 256 |
| Column50 | STRING | 256 |
| Column51 | STRING | 256 |
| Column52 | STRING | 256 |
| Column53 | STRING | 256 |
| Column54 | STRING | 256 |
| Column55 | STRING | 256 |
| Column56 | STRING | 256 |
| Column57 | STRING | 256 |
| Column58 | STRING | 256 |
| Column59 | STRING | 256 |
| Column60 | STRING | 256 |
| Column61 | STRING | 256 |
| Column62 | STRING | 256 |
| Column63 | STRING | 256 |
| Column64 | STRING | 256 |
| Column65 | STRING | 256 |
| Column66 | STRING | 256 |
| Column67 | STRING | 256 |
| Column68 | STRING | 256 |
| Column69 | STRING | 256 |
| Column70 | STRING | 256 |
| Column71 | STRING | 256 |
| Column72 | STRING | 256 |
| Column73 | STRING | 256 |
| Column74 | STRING | 256 |
| Column75 | STRING | 256 |
| Column76 | STRING | 256 |
| Column77 | STRING | 256 |
| Column78 | STRING | 256 |
| Column79 | STRING | 256 |
| Column80 | STRING | 256 |
| Column81 | STRING | 256 |
| Column82 | STRING | 256 |
| Column83 | STRING | 256 |
| Column84 | STRING | 256 |
| Column85 | STRING | 256 |
| Column86 | STRING | 256 |
| Column87 | STRING | 256 |
| Column88 | STRING | 256 |
| Column89 | STRING | 256 |
| Column90 | STRING | 256 |
| Column91 | STRING | 256 |
| Column92 | STRING | 256 |
| Column93 | STRING | 256 |
| Column94 | STRING | 256 |
| Column95 | STRING | 256 |
| Column96 | STRING | 256 |
| Column97 | STRING | 256 |
| Column98 | STRING | 256 |
| Column99 | STRING | 256 |

### `ds_his` (2 cols)

| Column | Type | Size |
|---|---|---|
| 작업일자 | STRING | 256 |
| 건수 | STRING | 256 |

### `ds_input` (17 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| SHOP_CD | STRING | 256 |
| CD_DEPT01 | STRING | 256 |
| CD_DEPT02 | STRING | 256 |
| CD_DEPT03 | STRING | 256 |
| CD_DEPT04 | STRING | 256 |
| WORK_SDATE | STRING | 256 |
| WORK_EDATE | STRING | 256 |
| RECSAWON_CD | STRING | 256 |
| RECSAWON_NM | STRING | 256 |
| COLSAWON_CD | STRING | 256 |
| COLSAWON_NM | STRING | 256 |
| MNGSAWON_CD | STRING | 256 |
| MNGSAWON_NM | STRING | 256 |
| INSURE_CD | STRING | 256 |
| INSURE_NUM | STRING | 256 |
| orderYN | INT | 256 |
| 누락계약여부 | STRING | 256 |

### `ds_input2` (15 cols)

| Column | Type | Size |
|---|---|---|
| SHOP_CD | STRING | 256 |
| CD_DEPT01 | STRING | 256 |
| CD_DEPT02 | STRING | 256 |
| CD_DEPT03 | STRING | 256 |
| CD_DEPT04 | STRING | 256 |
| WORK_SDATE | STRING | 256 |
| WORK_EDATE | STRING | 256 |
| RECSAWON_CD | STRING | 256 |
| RECSAWON_NM | STRING | 256 |
| COLSAWON_CD | STRING | 256 |
| COLSAWON_NM | STRING | 256 |
| MNGSAWON_CD | STRING | 256 |
| MNGSAWON_NM | STRING | 256 |
| INSURE_CD | STRING | 256 |
| INSURE_NUM | STRING | 256 |

### `ds_input3` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 수금반영일자 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 등록사원코드 | STRING | 256 |

### `ds_optCalGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| gbnCD | STRING | 256 |
| gbnNM | STRING | 256 |

### `ds_optColumn` (2 cols)

| Column | Type | Size |
|---|---|---|
| COL_CD | STRING | 256 |
| COL_NM | STRING | 256 |

### `ds_optGbn1` (2 cols)

| Column | Type | Size |
|---|---|---|
| gbnCD | STRING | 256 |
| gbnNM | STRING | 256 |

### `ds_optGbn2` (2 cols)

| Column | Type | Size |
|---|---|---|
| gbnCD | STRING | 256 |
| gbnNM | STRING | 256 |

### `ds_option` (19 cols)

| Column | Type | Size |
|---|---|---|
| 업로드구분 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 컬럼명 | STRING | 256 |
| 문자제거사용여부1 | STRING | 256 |
| 문자제거1 | STRING | 256 |
| 문자제거사용여부2 | STRING | 256 |
| 문자제거2 | STRING | 256 |
| 문자제거사용여부3 | STRING | 256 |
| 문자제거3 | STRING | 256 |
| 수식사용여부 | STRING | 256 |
| 수식연산자구분 | STRING | 256 |
| 수식계산값 | STRING | 256 |
| 자릿수사용여부 | STRING | 256 |
| 자릿수구분 | STRING | 256 |
| 자릿수앞뒤구분 | STRING | 256 |
| 자릿수 | STRING | 256 |
| 자릿수2 | STRING | 256 |
| 자릿수문자 | STRING | 256 |

### `ds_pattern` (10 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 업로드구분 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 상세구분 | STRING | 256 |
| 항목명 | STRING | 256 |
| 위치 | STRING | 256 |
| 엑셀위치 | STRING | 256 |
| 엑셀항목명 | STRING | 256 |
| 수정일자 | STRING | 256 |
| 수정사원명 | STRING | 256 |

### `ds_pay` (20 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 수금인코드 | STRING | 256 |
| 보험료 | BIGDECIMAL | 256 |
| 입금보험료 | BIGDECIMAL | 256 |
| 월납환산P | BIGDECIMAL | 256 |
| 계약일자 | STRING | 256 |
| 소멸일자 | STRING | 256 |
| 상품명 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 주피보험자명 | STRING | 256 |
| 최종월도 | STRING | 256 |
| 최종입금일 | STRING | 256 |
| 이체일 | STRING | 256 |
| 수금방법 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 원수사계약상태 | STRING | 256 |
| 증권번호중복여부 | STRING | 256 |
| 모집인코드 | STRING | 256 |

### `ds_payList` (36 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 256 |
| 업적년월 | STRING | 8 |
| 수금반영일자 | STRING | 10 |
| 보험사코드 | STRING | 15 |
| 보험사명 | STRING | 40 |
| 증권번호 | STRING | 20 |
| 보유증번여부 | STRING | 256 |
| 계약자명 | STRING | 30 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 수금인사용인코드 | STRING | 50 |
| 수금인사원코드 | STRING | 50 |
| 수금인사원명 | STRING | 50 |
| 관리인사용인코드 | STRING | 256 |
| 관리인사원코드 | STRING | 256 |
| 관리인사원명 | STRING | 256 |
| 보험료 | BIGDECIMAL | 20 |
| 입금보험료 | BIGDECIMAL | 20 |
| 계약일자 | STRING | 10 |
| 최종월도 | STRING | 8 |
| 도래회차 | STRING | 20 |
| 납입회차 | STRING | 20 |
| 원수사계약상태 | STRING | 20 |
| 계약상태 | STRING | 50 |
| 계약상태명 | STRING | 50 |
| 수금상태 | STRING | 50 |
| 수금상태명 | STRING | 50 |
| 최종입금일 | STRING | 8 |
| 수금방법 | STRING | 50 |
| 납입방법 | STRING | 200 |
| 이체일자 | STRING | 10 |
| 계약자연락처 | STRING | 15 |
| 최종반영처리구분 | STRING | 200 |
| 최종반영처리내용 | STRING | 200 |

### `ds_payListDetail` (31 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 업적년월 | STRING | 8 |
| 보험사코드 | STRING | 15 |
| 보험사명 | STRING | 40 |
| 증권번호 | STRING | 20 |
| 납입회차 | BIGDECIMAL | 11 |
| 수금반영일자 | STRING | 10 |
| 수금인사용인코드 | STRING | 50 |
| 수금인사원코드 | STRING | 50 |
| 수금인사원명 | STRING | 50 |
| 모집인사용인코드 | STRING | 50 |
| 모집인사원코드 | STRING | 50 |
| 모집인사원명 | STRING | 50 |
| 계약자명 | STRING | 30 |
| 주피보험자명 | STRING | 30 |
| 보험료 | STRING | 20 |
| 입금보험료 | STRING | 20 |
| 월납환산P | STRING | 20 |
| 최종월도 | STRING | 8 |
| 최종입금일 | STRING | 8 |
| 납입방법 | STRING | 200 |
| 수금방법 | STRING | 50 |
| 이체일자 | STRING | 10 |
| 원수사계약상태 | STRING | 20 |
| 계약상태 | STRING | 20 |
| 계약상태명 | STRING | 20 |
| 계약일자 | STRING | 10 |
| 소멸일자 | STRING | 10 |
| 상품명 | STRING | 256 |
| 계약반영여부 | STRING | 256 |
| 계약미반영사유 | STRING | 256 |

### `ds_payTmpList` (55 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 256 |
| 체크 | STRING | 256 |
| 수금반영일자 | STRING | 8 |
| 보험사코드 | STRING | 15 |
| 보험사명 | STRING | 40 |
| 증권번호 | STRING | 20 |
| 납입회차 | BIGDECIMAL | 11 |
| 반영후_납입회차 | BIGDECIMAL | 256 |
| 일련번호 | STRING | 256 |
| 증번다건 | STRING | 256 |
| 보유증번여부 | STRING | 256 |
| 계약일자 | STRING | 10 |
| 소멸일자 | STRING | 10 |
| 계약자명 | STRING | 80 |
| 주피보험자명 | STRING | 80 |
| 수금인본부명 | STRING | 256 |
| 수금인지점명 | STRING | 256 |
| 수금인팀명 | STRING | 256 |
| 수금인사용인코드 | STRING | 50 |
| 수금인사원코드 | STRING | 50 |
| 수금인사원명 | STRING | 50 |
| 현_수금인본부명 | STRING | 256 |
| 현_수금인지점명 | STRING | 256 |
| 현_수금인팀명 | STRING | 256 |
| 현_수금인사용인코드 | STRING | 50 |
| 현_수금인사원코드 | STRING | 50 |
| 현_수금인사원명 | STRING | 50 |
| 현_모집인사용인코드 | STRING | 50 |
| 현_모집인사원코드 | STRING | 50 |
| 현_모집인사원명 | STRING | 50 |
| 보험료 | BIGDECIMAL | 20 |
| 입금보험료 | BIGDECIMAL | 20 |
| 반영후_입금보험료 | STRING | BIGDECIMAL |
| 선수보험료 | BIGDECIMAL | 20 |
| 월납환산P | BIGDECIMAL | 20 |
| MC_1차년도 | BIGDECIMAL | 20 |
| 조정율 | STRING | 20 |
| 최종월도 | STRING | 8 |
| 최종입금일 | STRING | 8 |
| 납입방법 | STRING | 200 |
| 반영후_납입방법 | STRING | 256 |
| 수금방법 | STRING | 50 |
| 이체일자 | STRING | 10 |
| 보종코드 | STRING | 10 |
| 상품명 | STRING | 256 |
| 원수사계약상태 | STRING | 256 |
| 반영후_계약상태 | STRING | 20 |
| 반영후_계약상태명 | STRING | 20 |
| 반영후_계약상세상태 | STRING | 20 |
| 반영후_계약상세상태명 | STRING | 20 |
| 이전최종월도 | STRING | 256 |
| 월차 | STRING | 256 |
| 실데이터 | STRING | 256 |
| 중복데이터여부 | STRING | 256 |
| 계약이관구분 | STRING | 256 |

### `ds_payTmpListDetail` (31 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 수금반영일자 | STRING | 8 |
| 보험사코드 | STRING | 15 |
| 보험사명 | STRING | 40 |
| 증권번호 | STRING | 20 |
| 납입회차 | BIGDECIMAL | 11 |
| 수금인사용인코드 | STRING | 50 |
| 수금인사원코드 | STRING | 50 |
| 수금인사원명 | STRING | 50 |
| 모집인사용인코드 | STRING | 50 |
| 모집인사원코드 | STRING | 50 |
| 모집인사원명 | STRING | 50 |
| 계약자명 | STRING | 30 |
| 주피보험자명 | STRING | 30 |
| 보험료 | STRING | 20 |
| 입금보험료 | STRING | 20 |
| 선수보험료 | STRING | 20 |
| 월납환산P | STRING | 20 |
| 최종월도 | STRING | 8 |
| 최종입금일 | STRING | 8 |
| 납입방법 | STRING | 200 |
| 수금방법 | STRING | 50 |
| 이체일자 | STRING | 10 |
| 원수사계약상태 | STRING | 20 |
| 계약상태 | STRING | 20 |
| 계약상태명 | STRING | 20 |
| 계약일자 | STRING | 10 |
| 소멸일자 | STRING | 10 |
| 상품명 | STRING | 256 |
| 계약반영여부 | STRING | 256 |
| 계약미반영사유 | STRING | 256 |

### `ds_rOptGbn1` (2 cols)

| Column | Type | Size |
|---|---|---|
| gbnCD | STRING | 256 |
| gbnNM | STRING | 256 |

### `ds_rOptGbn2` (2 cols)

| Column | Type | Size |
|---|---|---|
| gbnCD | STRING | 256 |
| gbnNM | STRING | 256 |

### `ds_removeOption` (14 cols)

| Column | Type | Size |
|---|---|---|
| 업로드구분 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 처리구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 컬럼명 | STRING | 256 |
| 일련번호 | BIGDECIMAL | 256 |
| 사용여부 | STRING | 256 |
| 제거유형 | STRING | 256 |
| 제거공식 | STRING | 256 |
| 제거값 | STRING | 256 |
| 자릿수구분 | STRING | 256 |
| 자릿수앞뒤구분 | STRING | 256 |
| 자릿수 | STRING | 256 |
| 자릿수문자 | STRING | 256 |

### `ds_result_txt` (1 cols)

| Column | Type | Size |
|---|---|---|
| 결과 | STRING | 256 |

### `ds_saveOption` (8 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 납입회차계산여부 | STRING | 256 |
| 입금보험료계산여부 | STRING | 256 |
| 최종월도계산여부 | STRING | 256 |
| 수금마감계산여부 | STRING | 256 |
| 수금마감일자 | STRING | 256 |
| 당월수금마감계산여부 | STRING | 256 |
| 당월수금마감일자 | STRING | 256 |

### `ds_suNum` (1 cols)

| Column | Type | Size |
|---|---|---|
| suNum | STRING | 256 |

### `ds_tab2_misList` (9 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 1 |
| 보험사코드 | STRING | 10 |
| 증권번호 | STRING | 50 |
| 수금_납입월도 | STRING | 10 |
| 수금_납입일자 | STRING | 10 |
| 수금_납입회차 | STRING | 5 |
| 계약_납입월도 | STRING | 10 |
| 계약_납입일자 | STRING | 10 |
| 계약_납입회차 | STRING | 5 |

### `ds_tab2_misList2` (10 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 1 |
| 보험사코드 | STRING | 10 |
| 증권번호 | STRING | 50 |
| 수금_납입월도 | STRING | 10 |
| 수금_납입일자 | STRING | 10 |
| 수금_납입회차 | STRING | 5 |
| 계약_납입월도 | STRING | 10 |
| 계약_납입일자 | STRING | 10 |
| 계약_납입회차 | STRING | 5 |
| 계약상태 | STRING | 256 |

### `ds_tab4` (9 cols)

| Column | Type | Size |
|---|---|---|
| 수금반영일자 | STRING | 256 |
| 수금번호 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 업로드건수 | STRING | 256 |
| 계약반영 | STRING | 256 |
| 계약미반영 | STRING | 256 |
| 처리작업 | STRING | 256 |

### `ds_tab4_dtl` (16 cols)

| Column | Type | Size |
|---|---|---|
| 증권번호 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 최종월도 | STRING | 256 |
| 최종입금일 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 원수사계약상태 | STRING | 256 |
| 수금인사번 | STRING | 256 |
| 수금인사용인 | STRING | 256 |
| 보험료 | STRING | 256 |
| 입금보험료 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 상품명 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 주피보험자명 | STRING | 256 |
| 계약반영여부 | STRING | 256 |
| 계약미반영사유 | STRING | 256 |

### `ds_upload` (21 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 모집_사용인 | STRING | 256 |
| 수금_사용인 | STRING | 256 |
| 최종회차 | STRING | 256 |
| 최종월도 | STRING | 256 |
| 최종납입일 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약자 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 상품명 | STRING | 256 |
| 납입보험료 | BIGDECIMAL | 256 |
| 입금보험료 | BIGDECIMAL | 256 |
| 납입방법 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 수금방법 | STRING | 256 |
| 이체일자 | STRING | 256 |
| 소멸일자 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 증권번호중복여부 | STRING | 256 |

### `innerdataset` (16 cols)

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
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (76)
- `stc_40`: 15
- `stc_09`: 20
- `stc_00`: 5
- `stc_01`: 5
- `st_STitle01`: 추출 옵션
- `stc_02`: 5
- `stc_05`: 10
- `st_STitle00`: 추출 패턴
- `stc_05`: 10
- `stc_02`: 5
- `stc_00`: 10
- `st_STitle01`: 필터 옵션
- `stc_02`: 5
- `stc_05`: 10
- `stc_02`: 5
- `sta_upGridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_43`: 15
- `stc_01`: 15
- `sta_ynRetire01`: 수금반영일
- `sta_conGubun01`: 보험사
- `stc_05`: 15
- `sta_ptGubun`: 패턴구분
- `stc_03`: 15
- `stc_payNumYN01`: 사용여부
- `stc_payPrice01`: 전월 수금마감 계산 처리
- `stc_payNumYN02`: 마감일자
- `stc_15`: 10
- `st_STitle00`: 보험사
- `sta_exGridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_04`: 10
- `stc_01`: 10
- `stc_03`: 15
- `stc_05`: 15
- `stc_cdProgram01`: 컬럼 삭제 옵션
- `st_STitle`: 추출 리스트
- _... and 36 more_

### Input Controls (15)
- **Edit** (5): edt_optOpenClose, edt_ptOpenClose, edt_ftOpenClose, edt_zoom, edt_insureNum
- **Combo** (4): exSheet, Combo00, cbo_insure, cbo_insure
- **Radio** (4): Radio00, rdo_ptGubun, Radio00, Radio00
- **CheckBox** (2): delChk, chk_payNum02

### Combo/Radio Options
- **exSheet** (Combo): 0=1번째시트 | 1=2번째시트 | 2=3번째시트 | 3=4번째시트 | 4=5번째시트 | 5=6번째시트 | 6=7번째시트 | 7=8번째시트 | 8=9번째시트 | 9=10번째시트
- **Radio00** (Radio): L=생보 | N=손보 | L=생보 | N=손보 | 전체 | L=생보 | N=손보
- **rdo_ptGubun** (Radio): 대상=대상 | 결과=결과 | 기타=기타

### UI ↔ Dataset Bindings (7)
- `Tab00.tabpage2.div_search.edt_insureNum.value` ↔ `ds_input.INSURE_NUM`
- `Tab00.tabpage2.div_search.cbo_insure.value` ↔ `ds_input.INSURE_CD`
- `Tab00.tabpage3.div_search.edt_collectFP_cd.value` ↔ `ds_input2.COLSAWON_CD`
- `Tab00.tabpage3.div_search.edt_collectFP_nm.value` ↔ `ds_input2.COLSAWON_NM`
- `Tab00.tabpage3.div_search.cbo_insure.value` ↔ `ds_input2.INSURE_CD`
- `Tab00.tabpage3.div_search.edt_insureNum.value` ↔ `ds_input2.INSURE_NUM`
- `Tab00.tabpage1.div_search.Div00.chk_payNum02.value` ↔ `ds_saveOption.수금마감계산여부`

### Grid Columns

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 문자제거1 | 제거유형 |  |
| 1 | 사용 | 제거유형 |  |
| 1 | 유형 | 제거유형 |  |
| 2 | 문자 | 컬럼명 |  |
| 2 | 컬럼명 | 컬럼명 |  |
| 3 | 문자제거2 | 자릿수구분 |  |
| 3 | 사용 | 자릿수구분 |  |
| 3 | 자릿수 | 자릿수구분 |  |
| 3 | 구분 | 자릿수구분 |  |
| 4 | 문자 | 자릿수앞뒤구분 |  |
| 4 | 앞/뒤 | 자릿수앞뒤구분 |  |
| 5 | 문자제거3 | 자릿수 |  |
| 5 | 사용 | 자릿수 |  |
| 5 | 숫자 | 자릿수 |  |
| 6 | 문자 | 제거공식 |  |
| 6 | 필터공식/값 | 제거공식 |  |
| 6 | 공식 | 제거공식 |  |
| 7 | 수식 | 제거값 |  |
| 7 | 사용 | 제거값 |  |
| 7 | 필터값 | 제거값 |  |
| 8 | 연산자 | 수식연산자구분 |  |
| 9 | 계산값 | 수식계산값 |  |
| 10 | 자릿수 | 자릿수사용여부 |  |
| 10 | 사용 | 자릿수사용여부 |  |
| 11 | 구분 | 자릿수구분 |  |
| 12 | 앞/뒤 | 자릿수앞뒤구분 |  |
| 13 | 숫자 | 자릿수 |  |
| 14 | 숫자2 | 자릿수2 |  |
| 15 | 문자 | 자릿수문자 |  |
|  | 컬럼명 | 사용여부 |  |
|  | 사용 | 사용여부 |  |

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 추출위치 | 위치 |  |
| 2 | 엑셀위치 | 엑셀위치 |  |
| 3 | 엑셀항목명 | 엑셀항목명 |  |
| 4 | 수정일자 | 수정일자 |  |
| 5 | 수정사원 | 수정사원명 |  |
|  | 추출항목명 | 결과 |  |
|  | 업로드 처리 결과 | 결과 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 건수 | 수금번호 |  |
| 1 | 수금반영일자 | 수금번호 |  |
| 1 | 작업번호 | 수금번호 |  |
| 2 | 보험사 | 보험사명 |  |
| 2 | 보험사명 | 보험사명 |  |
| 3 | 증권번호 | 사원명 |  |
| 3 | 작업자 | 사원명 |  |
| 4 | 보유계약
 존재여부 | 업로드건수 |  |
| 4 | 업로드건수 | 업로드건수 |  |
| 5 | 계약자 | 계약반영 |  |
| 5 | 계약반영 | 계약반영 |  |
| 6 | 피보험자 | 계약미반영 |  |
| 6 | 계약미반영 | 계약미반영 |  |
| 7 | 수금인
 본부명 | 처리작업 |  |
| 7 | 처리작업 | 처리작업 |  |
| 8 | 수금인
 지점명 | 수금인지점명 |  |
| 9 | 수금인
 센터(팀)명 | 수금인팀명 |  |
| 10 | 수금인
 FP코드 | 수금인사용인코드 |  |
| 11 | 수금인
 사원코드 | 수금인사원코드 |  |
| 12 | 수금인
 사원명 | 수금인사원명 |  |
| 13 | 보험료 | 보험료 |  |
| 14 | 입금보험료 | 입금보험료 |  |
| 15 | 계약일자 | 계약일자 |  |
| 16 | 소멸일자 | 소멸일자 |  |
| 17 | 납입월분 | 최종월도 | yyyy-MM |
| 18 | 납입회차 | 납입회차 |  |
| 19 | 입금일자 | 최종입금일 |  |
| 20 | 수금방법 | 수금방법 |  |
| 21 | 납입방법 | 납입방법 |  |
| 22 | 이체일 | 이체일자 |  |
| 23 | 보종코드 | 보종코드 |  |
| 24 | 상품명 | 상품명 |  |
|  | 작업일자 | 수금반영일자 | ####-##-## |
|  | NO | 수금반영일자 | ####-##-## |
|  | 수금반영일자 | 수금반영일자 | ####-##-## |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | Column0 | 계약미반영사유 |  |
| 1 | 증권번호 | 계약미반영사유 |  |
| 1 | 미반영사유 | 계약미반영사유 |  |
| 2 | Column1 | 증권번호 |  |
| 2 | 수금반영자료 | 증권번호 |  |
| 2 | 납입월도 | 증권번호 |  |
| 2 | 증권번호 | 증권번호 |  |
| 3 | Column2 | 납입회차 |  |
| 3 | 납입일자 | 납입회차 |  |
| 3 | 납입회차 | 납입회차 |  |
| 4 | Column3 | 최종월도 |  |
| 4 | 납입회차 | 최종월도 |  |
| 4 | 최종월도 | 최종월도 |  |
| 5 | Column4 | 최종입금일 |  |
| 5 | 보유계약 자료 | 최종입금일 |  |
| 5 | 납입월도 | 최종입금일 |  |
| 5 | 최종입금일 | 최종입금일 |  |
| 6 | Column5 | 납입방법 |  |
| 6 | 납입일자 | 납입방법 |  |
| 6 | 납입방법 | 납입방법 |  |
| 7 | Column6 | 원수사계약상태 |  |
| 7 | 납입회차 | 원수사계약상태 |  |
| 7 | 원수사계약상태 | 원수사계약상태 |  |
| 8 | Column7 | 수금인사번 |  |
| 8 | 수금인사번 | 수금인사번 |  |
| 9 | Column8 | 수금인사용인 |  |
| 9 | 수금인사용인 | 수금인사용인 |  |
| 10 | Column9 | 보험료 |  |
| 10 | 보험료 | 보험료 |  |
| 11 | Column10 | 계약일자 |  |
| 11 | 계약일자 | 계약일자 |  |
| 12 | Column11 | 상품명 |  |
| 12 | 상품명 | 상품명 |  |
| 13 | Column12 | 계약자명 |  |
| 13 | 계약자명 | 계약자명 |  |
| 14 | Column13 | 주피보험자명 |  |
| 14 | 주피보험자명 | 주피보험자명 |  |
| 15 | Column14 | Column14 |  |
| 16 | Column15 | Column15 |  |
| 17 | Column16 | Column16 |  |
| 18 | Column17 | Column17 |  |
| 19 | Column18 | Column18 |  |
| 20 | Column19 | Column19 |  |
| 21 | Column20 | Column20 |  |
| 22 | Column21 | Column21 |  |
| 23 | Column22 | Column22 |  |
| 24 | Column23 | Column23 |  |
| 25 | Column24 | Column24 |  |
| 26 | Column25 | Column25 |  |
| 27 | Column26 | Column26 |  |
| 28 | Column27 | Column27 |  |
| 29 | Column28 | Column28 |  |
| 30 | Column29 | Column29 |  |
| 31 | Column30 | Column30 |  |
| 32 | Column31 | Column31 |  |
| 33 | Column32 | Column32 |  |
| 34 | Column33 | Column33 |  |
| 35 | Column34 | Column34 |  |
| 36 | Column35 | Column35 |  |
| 37 | Column36 | Column36 |  |
| 38 | Column37 | Column37 |  |
| 39 | Column38 | Column38 |  |
| 40 | Column39 | Column39 |  |
| 41 | Column40 | Column40 |  |
| 42 | Column41 | Column41 |  |
| 43 | Column42 | Column42 |  |
| 44 | Column43 | Column43 |  |
| 45 | Column44 | Column44 |  |
| 46 | Column45 | Column45 |  |
| 47 | Column46 | Column46 |  |
| 48 | Column47 | Column47 |  |
| 49 | Column48 | Column48 |  |
| 50 | Column49 | Column49 |  |
| 51 | Column50 | Column50 |  |
| 52 | Column51 | Column51 |  |
| 53 | Column52 | Column52 |  |
| 54 | Column53 | Column53 |  |
| 55 | Column54 | Column54 |  |
| 56 | Column55 | Column55 |  |
| 57 | Column56 | Column56 |  |
| 58 | Column57 | Column57 |  |
| 59 | Column58 | Column58 |  |
| 60 | Column59 | Column59 |  |
| 61 | Column60 | Column60 |  |
| 62 | Column61 | Column61 |  |
| 63 | Column62 | Column62 |  |
| 64 | Column63 | Column63 |  |
| 65 | Column64 | Column64 |  |
| 66 | Column65 | Column65 |  |
| 67 | Column66 | Column66 |  |
| 68 | Column67 | Column67 |  |
| 69 | Column68 | Column68 |  |
| 70 | Column69 | Column69 |  |
| 71 | Column70 | Column70 |  |
| 72 | Column71 | Column71 |  |
| 73 | Column72 | Column72 |  |
| 74 | Column73 | Column73 |  |
| 75 | Column74 | Column74 |  |
| 76 | Column75 | Column75 |  |
| 77 | Column76 | Column76 |  |
| 78 | Column77 | Column77 |  |
| 79 | Column78 | Column78 |  |
| 80 | Column79 | Column79 |  |
| 81 | Column80 | Column80 |  |
| 82 | Column81 | Column81 |  |
| 83 | Column82 | Column82 |  |
| 84 | Column83 | Column83 |  |
| 85 | Column84 | Column84 |  |
| 86 | Column85 | Column85 |  |
| 87 | Column86 | Column86 |  |
| 88 | Column87 | Column87 |  |
| 89 | Column88 | Column88 |  |
| 90 | Column89 | Column89 |  |
| 91 | Column90 | Column90 |  |
| 92 | Column91 | Column91 |  |
| 93 | Column92 | Column92 |  |
| 94 | Column93 | Column93 |  |
| 95 | Column94 | Column94 |  |
| 96 | Column95 | Column95 |  |
| 97 | Column96 | Column96 |  |
| 98 | Column97 | Column97 |  |
| 99 | Column98 | Column98 |  |
|  |  | 계약반영여부 |  |
|  |  | 계약반영여부 |  |
|  | 계약반영 | 계약반영여부 |  |

**`exGrid_longPay` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 증권번호 | 증권번호 |  |
| 2 | 모집_사용인 | 모집_사용인 |  |
| 3 | 수금_사용인 | 수금_사용인 |  |
| 4 | 최종회차 | 최종회차 |  |
| 5 | 최종월도 | 최종월도 |  |
| 6 | 최종납입일 | 최종납입일 |  |
| 7 | 계약상태 | 계약상태 |  |
| 8 | 계약일자 | 계약일자 |  |
| 9 | 계약자 | 계약자 |  |
| 10 | 피보험자 | 피보험자 |  |
| 11 | 상품명 | 상품명 |  |
| 12 | 납입보험료 | 납입보험료 |  |
| 13 | 입금보험료 | 입금보험료 |  |
| 14 | 납입방법 | 납입방법 |  |
| 15 | 납입기간 | 납입기간 |  |
| 16 | 수금방법 | 수금방법 |  |
| 17 | 이체일자 | 이체일자 |  |
| 18 | 소멸일자 | 소멸일자 |  |
| 19 | 생년월일 | 생년월일 |  |
|  |  | 체크 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 증권번호 | 증권번호 |  |
| 2 | 계약상태 | 계약상태 |  |
| 3 | 수금반영자료 | 수금_납입월도 |  |
| 3 | 납입월도 | 수금_납입월도 |  |
| 4 | 납입일자 | 수금_납입일자 |  |
| 5 | 납입회차 | 수금_납입회차 |  |
| 6 | 보유계약 자료 | 계약_납입월도 |  |
| 6 | 납입월도 | 계약_납입월도 |  |
| 7 | 납입일자 | 계약_납입일자 |  |
| 8 | 납입회차 | 계약_납입회차 |  |
|  |  | CHK |  |

### Buttons (42)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_loadFile`: ** 파일 불러오기** → `Tab00_tabpage1_div_search00_btn_loadFile_onclick`
- `btn_saveDB`: **업로드 저장** → `Tab00_tabpage1_div_search00_btn_saveDB_onclick`
- `btn_exprt_pattern1`: **패턴 추출(건별)** → `Tab00_tabpage1_div_search00_btn_13_onclick`
- `btn_exprt_pattern2`: **패턴 추출(일괄)** → `Tab00_tabpage1_div_search00_btn_00_onclick`
- `btn_saveOption`: **옵션 저장** → `Tab00_tabpage1_div_search00_btn_saveOption_onclick`
- `btn_addOpt`: **행추가** → `Tab00_tabpage1_div_search00_btn_addOpt_onclick`
- `btn_delOpt`: **행삭제** → `Tab00_tabpage1_div_search00_btn_delOpt_onclick`
- `btn_optOpenClose`: **넓게보기** → `Tab00_tabpage1_div_search00_Div00_btn_optOpenClose_onclick`
- `btn_delPatternList`: **행삭제** → `Tab00_tabpage1_div_search00_btn_delPatternList_onclick`
- `btn_ptOpenClose`: **넓게보기** → `Tab00_tabpage1_div_search00_Div01_btn_ptOpenClose_onclick`
- `btn_savePattern`: ** 패턴 저장** → `Tab00_tabpage1_div_search00_btn_savePattern_onclick`
- `btn_addRemoveOpt`: **행추가** → `Tab00_tabpage1_div_search00_Div02_btn_addRemoveOpt_onclick`
- `btn_delRemoveOpt`: **행삭제** → `Tab00_tabpage1_div_search00_Div02_btn_delRemoveOpt_onclick`
- `btn_ftOpenClose`: **넓게보기** → `Tab00_tabpage1_div_search00_Div02_btn_ftOpenClose_onclick`
- `btn_saveRemoveOption`: **필터옵션 저장** → `Tab00_tabpage1_div_search00_Div02_btn_saveRemoveOption_onclick`
- `btn_saveProcOption`: **옵션 저장** → `Tab00_tabpage2_Div00_btn_saveProcOption_onclick`
- `btn_delExcelList`: **체크삭제** → `Tab00_tabpage1_btn_delExcelList_onclick`
- `btn_resetClick`: **추출클릭 초기화** → `Tab00_tabpage1_btn_resetClick_onclick`
- `btn_proc`: **필터옵션 적용** → `Tab00_tabpage1_btn_delConDate03_onclick`
- _... and 17 more_

### Popups (1)
- `pdp_commonBtn`: url=``
