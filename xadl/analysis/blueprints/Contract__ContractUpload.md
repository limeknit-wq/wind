# Contract\ContractUpload.xfdl

## API Calls (31)

**1. line 392** — callback: `fn_afterSearch`
- args: `fv_schArg`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_list"

**2. line 430** — callback: `fn_afterUploadSave`
- args: `"계약구분=" + cSchGubun
				  + " 등록사원코드=" + gv_userId`
- inDatasets: ds_input="

**3. line 943** — callback: `fn_after_ds_his`
- args: `"작업구분="	+ wrkGbn
		  + " 계약구분="	+ cGubun 
		  + " 보험사코드="	+ insureCD`
- outDatasets: ds_his=ds_output_his

**4. line 1128** — callback: ``
- args: `"업로드구분="		+ uGubun
		  + " 계약구분="	+ cGubun
		  + " 상세구분="	+ dGubun
		  + " 보험사코드="	+ insureCD`
- outDatasets: ds_pattern=ds_patternList

**5. line 1156** — callback: ``
- args: `"업로드구분="	+ uGubun
		  + " 계약구분="	+ cGubun
		  + " 처리구분="	+ "제거"
		  + " 보험사코드="	+ insureCD`
- outDatasets: ds_removeOption=ds_procOptionList

**6. line 1179** — callback: ``
- args: `"업로드구분="	+ uGubun
		  + " 계약구분="	+ cGubun
		  + " 보험사코드="	+ insureCD`
- outDatasets: ds_option=ds_optionList

**7. line 1202** — callback: `fn_afterSearchOption`
- args: `"업로드구분="		+ uGubun
		  + " 계약구분="		+ cGubun
		  + " 보험사코드="	+ insureCD`
- inDatasets: ds_input=
- outDatasets: ds_longKeepCon_appOpt=ds_list

**8. line 2123** — callback: `fv_callBackfnc_del`
- args: `fv_arg`
- inDatasets: ds_input=

**9. line 2216** — callback: `fv_callBackfnc`
- args: `fv_arg`
- inDatasets: "ds_input="

**10. line 2254** — callback: `fv_callBackfnc_app`
- args: `fv_arg`
- inDatasets: "ds_input="

**11. line 2292** — callback: `fn_afterConApplySuNap`
- args: `fv_arg`
- inDatasets: "ds_input="

**12. line 2327** — callback: `fn_afterPatternSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_pattern:U

**13. line 2363** — callback: `fn_afterRemoveOptSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_removeOption:U

**14. line 2400** — callback: `fn_afterOptSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_option:U

**15. line 2806** — callback: `fn_afterSearch`
- args: `fv_schArg`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_list"

**16. line 2852** — callback: `fn_afterMatchUdate`
- args: `fv_arg`

**17. line 2882** — callback: `fn_afterMatchUdate`
- args: `fv_arg`

**18. line 2912** — callback: `fn_afterMatchUdate`
- args: `fv_arg`

**19. line 2942** — callback: `fn_afterMatchUdate`
- args: `fv_arg`

**20. line 3028** — callback: `fv_callBackfnc_del`
- args: `fv_arg`
- inDatasets: ds_input=

**21. line 3441** — callback: `fn_afterWorkControl`

**22. line 4429** — callback: ``
- args: `fv_arg`
- inDatasets: ds_input=

**23. line 4456** — callback: ``
- args: `fv_arg`
- inDatasets: ds_input=

**24. line 4486** — callback: ``
- args: `fv_arg`
- inDatasets: ds_input=

**25. line 4886** — callback: `fn_afterSearchTab4_del`
- args: `fv_arg`
- inDatasets: ds_input=

**26. line 4915** — callback: `fn_afterSearchTab4`
- args: `fv_arg`
- inDatasets: ds_input=
- outDatasets: ds_tab4_dtl=ds_output

**27. line 4948** — callback: `fn_afterSearchTab4_del2`
- args: `fv_arg`
- inDatasets: ds_input=

**28. line 4974** — callback: `fn_afterSearchTab4`
- args: `fv_arg`
- inDatasets: ds_input=
- outDatasets: ds_tab4_dtl=ds_output

**29. line 5372** — callback: ``
- args: `"업로드구분=계약수금동시반영 보험사코드="	+ insureCD`
- outDatasets: ds_GS_gbn=ds_patternList2

**30. line 5403** — callback: `fn_afterPatternSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_GS_gbn:U

**31. line 5438** — callback: `fn_afterPayApply`
- args: `fv_arg`
- inDatasets: ds_input=ds_input

## DTOs (Datasets)

### `ds_GS_gbn` (5 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 업로드구분 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 상세구분 | STRING | 256 |
| 항목명 | STRING | 256 |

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

### `ds_basicNewCon` (16 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| FP코드 | STRING | 256 |
| 보험료 | BIGDECIMAL | 256 |
| 계약일 | STRING | 256 |
| 영수일 | STRING | 256 |
| 계약자 | STRING | 256 |
| 상품코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 배서구분 | STRING | 256 |
| 회차 | STRING | 256 |
| 보험만기일 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호중복여부 | STRING | 256 |

### `ds_conBasicList` (31 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 256 |
| SEQ | STRING | 256 |
| 작업일자 | STRING | 8 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 증권번호 | STRING | 20 |
| 보험사코드 | STRING | 15 |
| 보험사명 | STRING | 40 |
| 업로드구분 | STRING | 256 |
| 관리인사용인코드 | STRING | 50 |
| 관리인사원코드 | STRING | 50 |
| 관리인사원명 | STRING | 50 |
| 모집인사용인코드 | STRING | 50 |
| 모집인사원코드 | STRING | 50 |
| 모집인사원명 | STRING | 50 |
| 보험료 | STRING | 20 |
| 계약일자 | STRING | 10 |
| 영수일자 | STRING | 10 |
| 계약자명 | STRING | 50 |
| 상품코드 | STRING | 20 |
| 상품명 | STRING | 100 |
| 보종코드 | STRING | 256 |
| 보험종목 | STRING | 40 |
| 납입방법 | STRING | 10 |
| 배서구분 | STRING | 50 |
| 회차 | STRING | 20 |
| 보험만기일 | STRING | 256 |
| 계약반영여부 | STRING | 256 |
| 계약미반영사유 | STRING | 256 |

### `ds_conKeepLongList` (70 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 256 |
| SEQ | STRING | 256 |
| 작업일자 | STRING | 8 |
| 접수정산 | STRING | 50 |
| 사업단 | STRING | 10 |
| 사업단명 | STRING | 50 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 증권번호 | STRING | 50 |
| 보험사코드 | STRING | 50 |
| 보험사명 | STRING | 40 |
| 업로드구분 | STRING | 256 |
| 모집인사용인코드 | STRING | 50 |
| 모집인사원코드 | STRING | 50 |
| 모집사원명 | STRING | 50 |
| 수금인사용인코드 | STRING | 50 |
| 수금인사원코드 | STRING | 50 |
| 수금사원명 | STRING | 50 |
| 관리인사용인코드 | STRING | 50 |
| 관리인사원코드 | STRING | 50 |
| 관리사원명 | STRING | 50 |
| 보험가입금액 | STRING | 20 |
| 보험료 | STRING | 20 |
| 실보험료 | STRING | 20 |
| 월납환산P | STRING | 256 |
| 보험사환산P_1차년도 | STRING | 20 |
| MC_1차년도 | STRING | 20 |
| 계약일자 | STRING | 50 |
| 최종납입월도 | STRING | 8 |
| 계약상태 | STRING | 50 |
| 계약상태_원수사 | STRING | 256 |
| 계약상태명 | STRING | 256 |
| 소멸일자 | STRING | 8 |
| 계약자명 | STRING | 30 |
| 주피보험자명 | STRING | 50 |
| 상품코드 | STRING | 20 |
| 상품명 | STRING | 100 |
| 상품군 | STRING | 10 |
| 보종코드 | STRING | 10 |
| 보험종목 | STRING | 40 |
| 납입기간 | STRING | 20 |
| 납기명 | STRING | 256 |
| 만기기간 | STRING | 20 |
| 납입방법 | STRING | 10 |
| 회차 | STRING | 20 |
| 최종납입회차 | STRING | 20 |
| 계약자주민번호 | STRING | 15 |
| 계약자연락처 | STRING | 20 |
| 계약자이메일 | STRING | 50 |
| 계약자우편번호 | STRING | 6 |
| 계약자주소 | STRING | 100 |
| 계약자상세주소 | STRING | 100 |
| 계약자직업 | STRING | 50 |
| 주피보험자주민번호 | STRING | 15 |
| 주피보험자연락처 | STRING | 20 |
| 주피보험자이메일 | STRING | 50 |
| 주피보험자우편번호 | STRING | 6 |
| 주피보험자주소 | STRING | 100 |
| 주피보험자상세주소 | STRING | 100 |
| 주피보험자직업 | STRING | 50 |
| 자동이체은행명 | STRING | 30 |
| 자동이체계좌번호 | STRING | 30 |
| 자동이체예금주 | STRING | 30 |
| 이체일 | STRING | 10 |
| 모바일계약여부 | STRING | 256 |
| 계약이관구분 | STRING | 256 |
| 계약반영여부 | STRING | 256 |
| 계약미반영사유 | STRING | 256 |

### `ds_conNewLongList` (71 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 256 |
| SEQ | STRING | 256 |
| 작업일자 | STRING | 8 |
| 접수정산 | STRING | 50 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 센터 | STRING | 50 |
| 팀명 | STRING | 50 |
| 증권번호 | STRING | 50 |
| 보험사코드 | STRING | 50 |
| 보험사명 | STRING | 40 |
| 업로드구분 | STRING | 256 |
| 모집인사용인코드 | STRING | 50 |
| 모집인사원코드 | STRING | 50 |
| 모집사원명 | STRING | 50 |
| 수금인사용인코드 | STRING | 50 |
| 수금인사원코드 | STRING | 50 |
| 수금사원명 | STRING | 50 |
| 보험가입금액 | STRING | 20 |
| 보험료 | STRING | 20 |
| 실보험료 | STRING | 20 |
| 월납P | STRING | 20 |
| 월납환산P | STRING | 20 |
| 보험사환산P_1차년도 | STRING | 20 |
| 보험사환산P_2차년도 | STRING | 20 |
| 보험사환산P_3차년도 | STRING | 20 |
| 환산P_1차년도 | STRING | 20 |
| 환산P_2차년도 | STRING | 20 |
| 환산P_3차년도 | STRING | 20 |
| MC_1차년도 | STRING | 20 |
| MC_2차년도 | STRING | 20 |
| MC_3차년도 | STRING | 20 |
| 계약일자 | STRING | 50 |
| 상품명 | STRING | 100 |
| 보종코드 | STRING | 10 |
| 보험종목 | STRING | 40 |
| 납입방법 | STRING | 10 |
| 납입기간 | STRING | 20 |
| 보험기간 | STRING | 20 |
| 모바일계약여부 | STRING | 10 |
| 계약자명 | STRING | 30 |
| 주피보험자명 | STRING | 50 |
| 이체일 | STRING | 10 |
| 계약자주민번호 | STRING | 15 |
| 계약자연락처 | STRING | 20 |
| 계약자연락처2 | STRING | 20 |
| 계약자연락처3 | STRING | 20 |
| 계약자이메일 | STRING | 50 |
| 계약자우편번호 | STRING | 6 |
| 계약자주소 | STRING | 100 |
| 계약자상세주소 | STRING | 100 |
| 계약자직업 | STRING | 50 |
| 주피보험자주민번호 | STRING | 15 |
| 주피보험자연락처 | STRING | 20 |
| 주피보험자연락처2 | STRING | 20 |
| 주피보험자연락처3  | STRING | 20 |
| 주피보험자이메일 | STRING | 50 |
| 주피보험자우편번호 | STRING | 6 |
| 주피보험자주소 | STRING | 100 |
| 주피보험자상세주소 | STRING | 100 |
| 주피보험자직업 | STRING | 50 |
| 자동이체은행명 | STRING | 30 |
| 자동이체계좌번호 | STRING | 30 |
| 자동이체예금주 | STRING | 30 |
| 계약상태_원수사 | STRING | 50 |
| 계약상태 | STRING | 50 |
| 계약상태명 | STRING | 256 |
| 계약상세상태 | STRING | 50 |
| 계약반영여부 | STRING | 256 |
| 계약미반영사유 | STRING | 256 |

### `ds_conState` (16 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 계약상태변경일 | STRING | 256 |
| 계약자 | STRING | 256 |
| 계약일 | STRING | 256 |
| 상품코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 최종납입월도 | STRING | 256 |
| 관리사용인코드 | STRING | 256 |
| 모집사용인코드 | STRING | 256 |
| 수금사용인코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호중복여부 | STRING | 256 |
| 계약일자조건일치여부 | STRING | 256 |

### `ds_conStateList` (13 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 256 |
| SEQ | STRING | 256 |
| 작업일자 | STRING | 8 |
| 보험사코드 | STRING | 15 |
| 보험사명 | STRING | 40 |
| 증권번호 | STRING | 20 |
| 계약상태 | STRING | 50 |
| 계약자명 | STRING | 30 |
| 계약일자 | STRING | 10 |
| 계약반영여부 | STRING | 256 |
| 계약미반영사유 | STRING | 256 |
| 업로드_계약상태 | STRING | 256 |
| 보유계약_계약상태 | STRING | 256 |

### `ds_his` (2 cols)

| Column | Type | Size |
|---|---|---|
| 작업일자 | STRING | 256 |
| 건수 | STRING | 256 |

### `ds_input` (16 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| SHOP_CD | STRING | 256 |
| CD_DEPT01 | STRING | 256 |
| CD_DEPT02 | STRING | 256 |
| CD_DEPT03 | STRING | 256 |
| CD_DEPT04 | STRING | 256 |
| WORK_SDATE | STRING | 256 |
| WORK_EDATE | STRING | 256 |
| CONT_SDATE | STRING | 256 |
| CONT_EDATE | STRING | 256 |
| RECSAWON_CD | STRING | 256 |
| RECSAWON_NM | STRING | 256 |
| COLSAWON_CD | STRING | 256 |
| COLSAWON_NM | STRING | 256 |
| MNGSAWON_CD | STRING | 256 |
| MNGSAWON_NM | STRING | 256 |
| INSURE_NUM | STRING | 256 |

### `ds_longKeepCon` (24 cols)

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
| 보험사상품코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 납입보험료 | BIGDECIMAL | 256 |
| 환산보험료 | BIGDECIMAL | 256 |
| 납입방법 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 수금방법 | STRING | 256 |
| 이체일자 | STRING | 256 |
| 소멸일자 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호중복여부 | STRING | 256 |
| 계약일자조건일치여부 | STRING | 256 |

### `ds_longKeepCon_appOpt` (4 cols)

| Column | Type | Size |
|---|---|---|
| 업로드구분 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 컬럼명 | STRING | 256 |
| 반영여부 | STRING | 256 |

### `ds_longNewCon` (25 cols)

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
| 보험사상품코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 납입보험료 | BIGDECIMAL | 256 |
| 환산보험료 | BIGDECIMAL | 256 |
| 납입방법 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 수금방법 | STRING | 256 |
| 이체일자 | STRING | 256 |
| 소멸일자 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 환산2차보험료 | STRING | 256 |
| 환산3차보험료 | STRING | 256 |
| 증권번호중복여부 | STRING | 256 |
| 계약일자조건일치여부 | STRING | 256 |

### `ds_longSelKeepCon` (19 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 소멸일자 | STRING | 256 |
| 유지회차 | STRING | 256 |
| 익월환수금액 | BIGDECIMAL | 256 |
| 당월환수금액 | BIGDECIMAL | 256 |
| 부활금액 | BIGDECIMAL | 256 |
| 계약일 | STRING | 256 |
| 모집인코드 | STRING | 256 |
| 수금인코드 | STRING | 256 |
| 계약자 | STRING | 256 |
| 주피보험자 | STRING | 256 |
| 상품명 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 보험가입금액 | BIGDECIMAL | 256 |
| 모바일계약 | STRING | 256 |
| 보험사코드 | STRING | 256 |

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

### `ds_tab4_dtl` (21 cols)

| Column | Type | Size |
|---|---|---|
| 작업일자 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 업로드구분 | STRING | 256 |
| 신계약여부 | STRING | 256 |
| 계약반영여부 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 상품명 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 보험료 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 주피보험자명 | STRING | 256 |
| 수금사용인코드 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 수금_사원명 | STRING | 256 |
| 수금_사업단명 | STRING | 256 |
| 수금_본부명 | STRING | 256 |
| 수금_지점명 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 납입월도 | STRING | 256 |
| 납입일자 | STRING | 256 |
| 납입회차 | STRING | 256 |

### `ds_uploadGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| UP_CD | STRING | 256 |
| UP_NM | STRING | 256 |

### `ds_uploadGbn00` (2 cols)

| Column | Type | Size |
|---|---|---|
| UP_CD | STRING | 256 |
| UP_NM | STRING | 256 |

### `ds_uploadLog` (9 cols)

| Column | Type | Size |
|---|---|---|
| 기준일자 | STRING | 256 |
| 업로드구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 계약반영여부 | STRING | 256 |
| 수금반영여부 | STRING | 256 |
| 처리건수 | STRING | 256 |
| 신계약여부 | STRING | 256 |
| 원수사미매칭건 | STRING | 256 |

### `innerdataset` (26 cols)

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

### Labels (117)
- `stc_40`: 15
- `stc_09`: 20
- `stc_00`: 5
- `stc_01`: 5
- `st_STitle01`: 추출 옵션
- `stc_02`: 5
- `stc_05`: 10
- `stc_05`: 10
- `st_STitle00`: 추출 패턴
- `stc_02`: 5
- `stc_00`: 10
- `st_STitle01`: 필터 옵션
- `stc_02`: 5
- `stc_05`: 10
- `stc_05`: 15
- `st_STitle`: 추출 리스트
- `sta_upGridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_conGubun`: 업로드구분
- `stc_01`: 15
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_acceptGubun`: 접수정산
- `stc_43`: 15
- `stc_02`: 15
- `stc_04`: 15
- `stc_06`: 15
- `sta_ynRetire01`: 작업일자
- `stc_03`: 15
- `sta_conGubun01`: 보험사
- `stc_08`: 15
- `stc_05`: 15
- `stc_15`: 10
- `st_STitle00`: 보험사
- `sta_exGridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_04`: 10
- `stc_01`: 10
- _... and 77 more_

### Input Controls (44)
- **Edit** (10): edt_optOpenClose, edt_ptOpenClose, edt_ftOpenClose, edt_setVal, edt_zoom, edt_insureNum, edt_recruitFP_cd, edt_recruitFP_nm, edt_collectFP_nm, edt_collectFP_cd
- **Combo** (9): exSheet, cbo_conGubun, Combo00, cbo_appOpt, cbo_insure, cbo_conGubun, cbo_match, cbo_insure, cbo_conGubun
- **Radio** (7): rdo_acceptGubun, Radio00, rdo_conGubun2, Radio00, rdo_match, Radio00, rdo_conGubun2
- **CheckBox** (18): chk_recruitFP, chk_collectFP, chk_conDate, chk_contractor, chk_insured, chk_prdName, chk_payKind, chk_insureFee, chk_optAll, chk_Term, chk_nmRtnFee, chk_tmRtnFee, chk_conState, chk_risenFee, chk_endDate, chk_mobileYN, delChk, chk_AutoApp

### Combo/Radio Options
- **exSheet** (Combo): 0=1번째시트 | 1=2번째시트 | 2=3번째시트 | 3=4번째시트 | 4=5번째시트 | 5=6번째시트 | 6=7번째시트 | 7=8번째시트 | 8=9번째시트 | 9=10번째시트
- **cbo_appOpt** (Combo): 기존방식=기존방식 | 그대로=그대로
- **cbo_match** (Combo): - 선택 - | BJ=보종 | HU=사원미매칭 | NB=납입방법 | CT=계약상태
- **rdo_acceptGubun** (Radio): 접수=접수 | 정산=정산
- **Radio00** (Radio): L=생보 | N=손보 | 전체 | L=생보 | N=손보 | 전체 | L=생보 | N=손보
- **rdo_conGubun2** (Radio): 0=접수 | 1=정산 | 0=접수 | 1=정산
- **rdo_match** (Radio): 전체 | N=매칭 | Y=비매칭

### UI ↔ Dataset Bindings (5)
- `Tab00.tabpage3.div_search.edt_insureNum.value` ↔ `ds_input.INSURE_NUM`
- `Tab00.tabpage3.div_search.edt_recruitFP_cd.value` ↔ `ds_input.RECSAWON_CD`
- `Tab00.tabpage3.div_search.edt_recruitFP_nm.value` ↔ `ds_input.RECSAWON_NM`
- `Tab00.tabpage3.div_search.edt_collectFP_cd.value` ↔ `ds_input.COLSAWON_CD`
- `Tab00.tabpage3.div_search.edt_collectFP_nm.value` ↔ `ds_input.COLSAWON_NM`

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
| 1 | 처리건수 | 보험사명 |  |
| 1 | 보험사명 | 보험사명 |  |
| 2 | 업로드구분 | 업로드구분 |  |
| 3 | 신계약여부 | 신계약여부 |  |
| 4 | 계약반영여부 | 계약반영여부 |  |
| 5 | 계약정보 | 증권번호 |  |
| 5 | 증권번호 | 증권번호 |  |
| 6 | 상품명 | 상품명 |  |
| 7 | 계약일자 | 계약일자 |  |
| 8 | 보험료 | 보험료 |  |
| 9 | 계약상태 | 계약상태 |  |
| 10 | 납입월도 | 납입월도 |  |
| 11 | 납입일자 | 납입일자 |  |
| 12 | 납입회차 | 납입회차 |  |
| 13 | 계약자명 | 계약자명 |  |
| 14 | 주피보험자명 | 주피보험자명 |  |
| 15 | 수금사원정보 | 수금사용인코드 |  |
| 15 | 수금사용인코드 | 수금사용인코드 |  |
| 16 | 수금사원코드 | 수금사원코드 |  |
| 17 | 수금사원명 | 수금_사원명 |  |
| 18 | 사업단 | 수금_사업단명 |  |
| 19 | 본부 | 수금_본부명 |  |
| 20 | 지점 | 수금_지점명 |  |
|  | 작업일자 | 작업일자 | ####-##-## |
|  | 업로드 작업 | 작업일자 | ####-##-## |
|  | 작업일자 | 작업일자 | ####-##-## |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | Column0 | Column0 |  |
| 2 | Column1 | Column1 |  |
| 3 | Column2 | Column2 |  |
| 4 | Column3 | Column3 |  |
| 5 | Column4 | Column4 |  |
| 6 | Column5 | Column5 |  |
| 7 | Column6 | Column6 |  |
| 8 | Column7 | Column7 |  |
| 9 | Column8 | Column8 |  |
| 10 | Column9 | Column9 |  |
| 11 | Column10 | Column10 |  |
| 12 | Column11 | Column11 |  |
| 13 | Column12 | Column12 |  |
| 14 | Column13 | Column13 |  |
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
|  |  | Column99 |  |

**`exGrid_longNewCon` (format=`default`)**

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
| 11 | 보험사상품코드 | 보험사상품코드 |  |
| 12 | 상품명 | 상품명 |  |
| 13 | 납입보험료 | 납입보험료 |  |
| 14 | 환산보험료 | 환산보험료 |  |
| 15 | 납입방법 | 납입방법 |  |
| 16 | 납입기간 | 납입기간 |  |
| 17 | 수금방법 | 수금방법 |  |
| 18 | 이체일자 | 이체일자 |  |
| 19 | 소멸일자 | 소멸일자 |  |
| 20 | 생년월일 | 생년월일 |  |
| 21 | 환산2차보험료 | 환산2차보험료 |  |
| 22 | 환산3차보험료 | 환산3차보험료 |  |
|  |  | 체크 |  |

**`exGrid_longKeepCon` (format=`default`)**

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
| 11 | 보험사상품코드 | 보험사상품코드 |  |
| 12 | 상품명 | 상품명 |  |
| 13 | 납입보험료 | 납입보험료 |  |
| 14 | 환산보험료 | 환산보험료 |  |
| 15 | 납입방법 | 납입방법 |  |
| 16 | 납입기간 | 납입기간 |  |
| 17 | 수금방법 | 수금방법 |  |
| 18 | 이체일자 | 이체일자 |  |
| 19 | 소멸일자 | 소멸일자 |  |
| 20 | 생년월일 | 생년월일 |  |
|  |  | 체크 |  |

**`exGrid_longSelKeepCon` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 보험사명 |  |
| 2 | 증권번호 | 증권번호 |  |
| 3 | 계약상태 | 계약상태 |  |
| 4 | 소멸일자 | 소멸일자 | yyyyMMdd |
| 5 | 유지회차 | 유지회차 |  |
| 6 | 익월환수금액 | 익월환수금액 |  |
| 7 | 당월환수금액 | 당월환수금액 |  |
| 8 | 부활금액 | 부활금액 |  |
| 9 | 계약일자 | 계약일 | yyyyMMdd |
| 10 | 모집인코드 | 모집인코드 |  |
| 11 | 수금인코드 | 수금인코드 |  |
| 12 | 계약자 | 계약자 |  |
| 13 | 주피보험자 | 주피보험자 |  |
| 14 | 상품명 | 상품명 |  |
| 15 | 납입방법 | 납입방법 |  |
| 16 | 보험가입금액 | 보험가입금액 |  |
| 17 | 모바일계약 | 모바일계약 |  |
|  |  | 체크 |  |

**`exGrid_basicNewCon` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 보험사명 |  |
| 2 | 증권번호 | 증권번호 |  |
| 3 | FP코드 | FP코드 |  |
| 4 | 보험료 | 보험료 |  |
| 5 | 계약일 | 계약일 | yyyyMMdd |
| 6 | 영수일 | 영수일 | yyyyMMdd |
| 7 | 계약자 | 계약자 |  |
| 8 | 상품코드 | 상품코드 |  |
| 9 | 상품명 | 상품명 |  |
| 10 | 납입방법 | 납입방법 |  |
| 11 | 배서구분 | 배서구분 |  |
| 12 | 회차 | 회차 |  |
| 13 | 보험만기일 | 보험만기일 | yyyyMMdd |
|  |  | 체크 |  |

**`exGrid_conState` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 보험사명 |  |
| 2 | 증권번호 | 증권번호 |  |
| 3 | 계약상태 | 계약상태 |  |
| 4 | 계약상태변경일 | 계약상태변경일 | yyyyMMdd |
| 5 | 계약자 | 계약자 |  |
| 6 | 계약일 | 계약일 | yyyyMMdd |
| 7 | 상품코드 | 상품코드 |  |
| 8 | 상품명 | 상품명 |  |
| 9 | 최종납입월도 | 최종납입월도 | yyyyMM |
| 10 | 관리사용인코드 | 관리사용인코드 |  |
| 11 | 모집사용인코드 | 모집사용인코드 |  |
| 12 | 수금사용인코드 | 수금사용인코드 |  |
|  |  | 체크 |  |

**`grd_conNewLongList` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | NO |  |  |
| 2 | 접수정산 | 접수정산 |  |
| 3 | 보험사 | 보험사명 |  |
| 4 | 증권번호 | 증권번호 |  |
| 5 | 사업단 | 사업단명 |  |
| 6 | 본부 | 본부명 |  |
| 7 | 지점 | 지점명 |  |
| 8 | 모집인
 FP코드 | 모집인사용인코드 |  |
| 9 | 모집인
 사원코드 | 모집인사원코드 |  |
| 10 | 모집인
 사원명 | 모집사원명 |  |
| 11 | 보험료 | 보험료 |  |
| 12 | 실보험료 | 실보험료 |  |
| 13 | 월납환산P | 월납환산P |  |
| 14 | 보험사
 1차년환산 | 보험사환산P_1차년도 |  |
| 15 | 계약일자 | 계약일자 |  |
| 16 | 상품명 | 상품명 |  |
| 17 | 보종코드 | 보종코드 |  |
| 18 | 계약상태 | 계약상태명 |  |
| 19 | 원수사
 계약상태 | 계약상태_원수사 |  |
| 20 | 납입방법 | 납입방법 |  |
| 21 | 납입기간 | 납입기간 |  |
| 22 | 보험기간 | 보험기간 |  |
| 23 | 계약자 | 계약자명 |  |
| 24 | 주피보험자 | 주피보험자명 |  |
| 25 | 이체일 | 이체일 |  |
| 26 | 계약반영 | 계약반영여부 |  |
| 27 | 계약미반영사유 | 계약미반영사유 |  |
|  |  | 체크 |  |

**`grd_conBasicList` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | NO |  |  |
| 2 | 보험사 | 보험사명 |  |
| 3 | 증권번호 | 증권번호 |  |
| 4 | 영수일자 | 영수일자 |  |
| 5 | 본부명 | 본부명 |  |
| 6 | 지점명 | 지점명 |  |
| 7 | 팀명 | 팀명 |  |
| 8 | 모집인
 FP코드 | 모집인사용인코드 |  |
| 9 | 모집인
 사원코드 | 모집인사원코드 |  |
| 10 | 모집인
 사원명 | 모집인사원명 |  |
| 11 | 보험료 | 보험료 |  |
| 12 | 계약일자 | 계약일자 |  |
| 13 | 계약자명 | 계약자명 |  |
| 14 | 상품코드 | 상품코드 |  |
| 15 | 상품명 | 상품명 |  |
| 16 | 보종코드 | 보종코드 |  |
| 17 | 보험종목 | 보험종목 |  |
| 18 | 납입방법 | 납입방법 |  |
| 19 | 회차 | 회차 |  |
| 20 | 보험만기일 | 보험만기일 |  |
| 21 | 보유계약존재 | 계약반영여부 |  |
| 22 | 계약미반영사유 | 계약미반영사유 |  |
|  |  | 체크 |  |

**`grd_conStateList` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | NO |  |  |
| 2 | 보험사 | 보험사명 |  |
| 3 | 증권번호 | 증권번호 |  |
| 4 | 업로드_계약상태 | 업로드_계약상태 |  |
| 5 | 보유계약_계약상태 | 보유계약_계약상태 |  |
| 6 | 계약반영여부 | 계약반영여부 |  |
|  |  |  |  |

**`grd_conKeepLongList` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | NO |  |  |
| 2 | 보험사 | 보험사명 |  |
| 3 | 증권번호 | 증권번호 |  |
| 4 | 사업단 | 사업단명 |  |
| 5 | 본부 | 본부명 |  |
| 6 | 지점 | 지점명 |  |
| 7 | 모집인
 FP코드 | 모집인사용인코드 |  |
| 8 | 모집인
 사원코드 | 모집인사원코드 |  |
| 9 | 모집인
 사원명 | 모집사원명 |  |
| 10 | 수금인
 FP코드 | 수금인사용인코드 |  |
| 11 | 수금인
 사원코드 | 수금인사원코드 |  |
| 12 | 수금인
 사원명 | 수금사원명 |  |
| 13 | 보험가입금액 | 보험가입금액 |  |
| 14 | 보험료 | 보험료 |  |
| 15 | 월납환산P | 월납환산P |  |
| 16 | 보험사
 1차년환산 | 보험사환산P_1차년도 |  |
| 17 | 계약일자 | 계약일자 |  |
| 18 | 최종납입월도 | 최종납입월도 | yyyy-MM |
| 19 | 최종납입회차 | 최종납입회차 |  |
| 20 | 계약상태
 원수사 | 계약상태_원수사 |  |
| 21 | 계약상태 | 계약상태명 |  |
| 22 | 소멸일자 | 소멸일자 |  |
| 23 | 계약자명 | 계약자명 |  |
| 24 | 상품명 | 상품명 |  |
| 25 | 보종코드 | 보종코드 |  |
| 26 | 보험종목 | 보험종목 |  |
| 27 | 납입기간 | 납기명 |  |
| 28 | 만기기간 | 만기기간 |  |
| 29 | 납입방법 | 납입방법 |  |
| 30 | 이관구분 | 계약이관구분 |  |
| 31 | 보유계약존재 | 계약반영여부 |  |
| 32 | 계약미반영사유 | 계약미반영사유 |  |
|  |  | 체크 |  |

**`grd_conLongList` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 보험사명 |  |
| 2 | 업로드 처리 작업 | 업로드구분 |  |
| 2 | 업로드구분 | 업로드구분 |  |
| 3 | 계약반영 | 계약반영여부 |  |
| 4 | 수금자동
 반영 | 수금반영여부 |  |
| 5 | 처리건수 | 처리건수 |  |
| 6 | 초기화 | 삭제->초기화 |  |
| 7 | 보유계약 <-> 원수사 미매칭건 | 원수사미매칭건 |  |
| 7 | 미매칭건 | 원수사미매칭건 |  |
| 8 | 미매칭건
 [ 삭제 ] | 미매칭<삭제> |  |
|  | 작업일자 | 기준일자 |  |

### Buttons (54)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_loadFile`: ** 파일 불러오기** → `Tab00_tabpage1_div_search00_btn_loadFile_onclick`
- `btn_exprt_pattern1`: **패턴 추출(건별)** → `Tab00_tabpage1_div_search00_btn_13_onclick`
- `btn_exprt_pattern2`: **패턴 추출(일괄)** → `Tab00_tabpage1_div_search00_btn_00_onclick`
- `btn_saveOption`: **옵션 저장** → `Tab00_tabpage1_div_search00_btn_saveOption_onclick`
- `btn_addOpt`: **행추가** → `Tab00_tabpage1_div_search00_btn_addOpt_onclick`
- `btn_delOpt`: **행삭제** → `Tab00_tabpage1_div_search00_btn_delOpt_onclick`
- `btn_optOpenClose`: **넓게보기** → `Tab00_tabpage1_div_search00_Div00_btn_optOpenClose_onclick`
- `btn_delPatternList`: **행삭제** → `Tab00_tabpage1_div_search00_btn_delPatternList_onclick`
- `btn_ptOpenClose`: **넓게** → `Tab00_tabpage1_div_search00_Div01_btn_ptOpenClose_onclick`
- `btn_savePattern`: ** 저장** → `Tab00_tabpage1_div_search00_btn_savePattern_onclick`
- `btn_addRemoveOpt`: **행추가** → `Tab00_tabpage1_div_search00_Div02_btn_addRemoveOpt_onclick`
- `btn_delRemoveOpt`: **행삭제** → `Tab00_tabpage1_div_search00_Div02_btn_delRemoveOpt_onclick`
- `btn_ftOpenClose`: **넓게** → `Tab00_tabpage1_div_search00_Div02_btn_ftOpenClose_onclick`
- `btn_saveRemoveOption`: ** 저장** → `Tab00_tabpage1_div_search00_Div02_btn_saveRemoveOption_onclick`
- `btn_minus`: **-** → `Tab00_tabpage1_div_search_btn_minus_onclick`
- `btn_plus`: **+** → `Tab00_tabpage1_div_search_btn_plus_onclick`
- `Button00`: **저장** → `Tab00_tabpage1_div_search_Button00_onclick`
- `btn_resetClick`: **추출클릭 초기화** → `Tab00_tabpage1_btn_resetClick_onclick`
- `btn_delExcelList`: **체크삭제** → `Tab00_tabpage1_btn_delExcelList_onclick`
- _... and 29 more_

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (4)

- **[business]** `` → 출력
- **[business]** `NWgbn == "정산"` → --nowMM:
- **[range]** `chkMM >= nowMM.substring(0,6)` → 신계약[정산] 작업은 신계약기준년월 이후 부터 가능합니다. !!
- **[business]** `fv_schDs.rowcount == 0` → 리스트가 없습니다
