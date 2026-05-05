# Pay\FPInComeCalcDataPgm.xfdl

## API Calls (18)

**1. line 519** — callback: `fv_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_output"

**2. line 593** — callback: `fn_afterSave`
- args: `"등록사원="+gv_userId`

**3. line 641** — callback: `fn_afterSave_DEXEL`
- args: `"업적년월="+cACCYYMM+" 점포코드="+cDept+ " 등록사원코드=" + gv_userId`

**4. line 695** — callback: `fn_afterSave`
- args: `"등록사원코드="+gv_userId`

**5. line 730** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_Einput

**6. line 826** — callback: `fn_afterSave_getPattern`
- args: `"등록사원="+gv_userId`
- inDatasets: ds_input=ds_pattern:U

**7. line 863** — callback: `fn_afterSave_high`
- args: `"점포코드="+sDeptCd+" 등록사원="+gv_userId`
- inDatasets: ds_input=ds_susuBasic_mst00:U

**8. line 880** — callback: `fn_afterSearch1`
- args: `사용여부=Y 점포레벨=`
- outDatasets: ds_dept=ds_output1

**9. line 904** — callback: `fn_afterSearch`
- args: `"점포코드="+sDeptCd+" 테이블명="+tableGbn`
- outDatasets: ds_pattern=ds_output

**10. line 927** — callback: `fn_afterSearch`
- args: `"업적년월="+sDate`
- outDatasets: ds_susuBasic_mst11=ds_output

**11. line 1299** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_Binput

**12. line 1570** — callback: `fn_afterSave`
- args: `"업적년월="+sACCYYMM+" 작업자="+gv_userId`

**13. line 1613** — callback: `fn_afterSave`
- args: `"업적년월="+sACCYYMM+" 점포코드="+sDeptCd+" 보험사코드="+sInsure+" 작업자="+gv_userId`

**14. line 1645** — callback: `fn_afterFPaccountBatchAll`
- args: `"업적년월="+sDate+" 점포코드="+sDeptCd+" 사원코드="+gv_userId`

**15. line 1685** — callback: `fn_afterSave`
- args: `"업적년월="+sACCYYMM+" 점포코드="+sDeptCd+" 보험사코드="+sInsure+" 갱신="+renewal+" 작업자="+gv_userId`

**16. line 1721** — callback: `fn_afterSave`
- args: `"업적년월="+sACCYYMM+" 점포코드="+sDeptCd+" 보험사코드="+sInsure+" 작업자="+gv_userId`

**17. line 1770** — callback: `fn_afterSave`
- args: `"구분=" + sMsg + " 업적년월="+sACCYYMM+" 점포코드="+sDeptCd+" 사원코드="+gv_userId`

**18. line 2074** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input_ch=ds_input

## DTOs (Datasets)

### `ds_Binput` (9 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 10 |
| 점포코드 | STRING | 10 |
| 시작회차 | INT | 2 |
| 종료회차 | INT | 2 |
| 계약시작일자 | STRING | 6 |
| 계약종료일자 | STRING | 6 |
| 작업구분 | STRING | 10 |
| 보험사 | STRING | 256 |
| 작업자 | STRING | 256 |

### `ds_Einput` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 등록사원코드 | STRING | 256 |

### `ds_ExcelData` (50 cols)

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

### `ds_TF` (2 cols)

| Column | Type | Size |
|---|---|---|
| CODE | STRING | 256 |
| NAME | STRING | 256 |

### `ds_calc` (2 cols)

| Column | Type | Size |
|---|---|---|
| CLOSED | STRING | 1 |
| YN_ROWDATA | STRING | 1 |

### `ds_dept` (3 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 사용여부 | STRING | 256 |

### `ds_div` (2 cols)

| Column | Type | Size |
|---|---|---|
| CODE | STRING | 256 |
| NAME | STRING | 256 |

### `ds_div1` (2 cols)

| Column | Type | Size |
|---|---|---|
| CODE | STRING | 256 |
| NAME | STRING | 256 |

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| NO_EMP | STRING | 20 |
| NM_EMP | STRING | 50 |

### `ds_input` (15 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 10 |
| 점포코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 계약시작일자 | STRING | 6 |
| 계약종료일자 | STRING | 6 |
| 증권번호 | STRING | 20 |
| 사원코드 | STRING | 256 |
| 보종코드 | STRING | 20 |
| 조회시작년월 | STRING | 10 |
| 조회종료년월 | STRING | 10 |
| 시작회차 | STRING | 10 |
| 종료회차 | STRING | 10 |
| 보험사구분 | STRING | 50 |
| 구분 | STRING | 10 |
| 조회구분 | STRING | 256 |

### `ds_input1` (3 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 등록사원코드 | STRING | 256 |

### `ds_pattern` (8 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 항목명 | STRING | 256 |
| 엑셀 | STRING | 256 |
| 추출 | STRING | 256 |
| 엑셀항목명 | STRING | 256 |
| 작업자 | STRING | 256 |
| 최종작업일 | STRING | 256 |
| 테이블명 | STRING | 256 |

### `ds_sample1` (7 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 사원번호 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 환산수정P | STRING | 256 |
| 보험사지급액 | STRING | 256 |

### `ds_sample5` (7 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 사원번호 | STRING | 256 |
| 사원명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 유지수수료 | STRING | 256 |

### `ds_susuBasic_mst` (74 cols)

| Column | Type | Size |
|---|---|---|
| NO | STRING | 256 |
| 업적년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 정산대상여부 | STRING | 256 |
| 납입회차 | INT | 256 |
| 계약상태 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 자동차상세구분 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 보유계약상태 | STRING | 256 |
| 보험사계약상태 | STRING | 256 |
| 보험사계약상세상태 | STRING | 256 |
| 보험사납입방법 | STRING | 256 |
| 도래회차 | INT | 256 |
| 원도래회차 | INT | 256 |
| 연체회차 | INT | 256 |
| 미유지회차 | INT | 256 |
| 종납회차 | INT | 256 |
| 종납월 | STRING | 256 |
| 환수월도 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 원계약일자 | STRING | 256 |
| 원계약청약일자 | STRING | 256 |
| 상품구분 | STRING | 256 |
| 상품명 | STRING | 256 |
| 보험료 | BIGDECIMAL | 256 |
| 수입수수료계 | BIGDECIMAL | 256 |
| 환산보험료 | BIGDECIMAL | 256 |
| 초년도환산보험료 | BIGDECIMAL | 256 |
| 보종코드 | STRING | 256 |
| 지급타입 | STRING | 256 |
| K율 | STRING | 256 |
| K성적 | BIGDECIMAL | 256 |
| 정산성적 | BIGDECIMAL | 256 |
| 지급율 | STRING | 256 |
| 지급수수료계 | BIGDECIMAL | 20 |
| 성과율 | STRING | 256 |
| 성과수수료 | BIGDECIMAL | 256 |
| 마감여부 | STRING | 256 |
| 계약자 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 최종납입일 | STRING | 256 |
| 연체여부 | STRING | 256 |
| 환수율 | STRING | 256 |
| 초회유지수수료 | STRING | 256 |
| 부활수수료 | BIGDECIMAL | 256 |
| 환수수수료 | BIGDECIMAL | 256 |
| 선지급수수료 | BIGDECIMAL | 256 |
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 모집사원 | STRING | 256 |
| 수금사원 | STRING | 256 |
| 자료구분 | STRING | 256 |
| 용도구분 | STRING | 256 |
| 수정자 | STRING | 256 |
| 수정일자 | STRING | 256 |
| 등록자 | STRING | 256 |
| SEQ | BIGDECIMAL | 256 |
| 직상점포코드 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 계약상태명 | STRING | 256 |
| 팀장코드 | STRING | 256 |
| 팀장명 | STRING | 256 |
| 팀장OR율 | STRING | 256 |
| 팀장수수료 | BIGDECIMAL | 256 |

### `ds_susuBasic_mst00` (5 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 정산성적 | BIGDECIMAL | 256 |
| 고능률수수료 | BIGDECIMAL | 256 |

### `ds_susuBasic_mst02` (32 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 신계약건 | STRING | 256 |
| 보험료 | STRING | 256 |
| 생보원수사환산 | STRING | 256 |
| 손보원수사수정보험 | STRING | 256 |
| 생보K환산 | STRING | 256 |
| 손보K환산 | STRING | 256 |
| 생보환수환산 | STRING | 256 |
| 손보환수환산 | STRING | 256 |
| 생보부활환산 | STRING | 256 |
| 손보부활환산 | STRING | 256 |
| 생보감액환산 | STRING | 256 |
| 손보감액환산 | STRING | 256 |
| 생보승환환산 | STRING | 256 |
| 손보승환환산 | STRING | 256 |
| 생보정산환산 | STRING | 256 |
| 생보성과율 | STRING | 256 |
| 생보성과수수료 | STRING | 256 |
| 생보유지선지급 | STRING | 256 |
| 손보성과율 | STRING | 256 |
| 손보성과수수료 | STRING | 256 |
| 익월수수료총계 | STRING | 256 |

### `ds_susuBasic_mst03` (30 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 신계약건 | STRING | 256 |
| 보험료 | STRING | 256 |
| 생보원수사환산 | STRING | 256 |
| 손보원수사수정보험 | STRING | 256 |
| 생보K환산 | STRING | 256 |
| 손보K환산 | STRING | 256 |
| 생보환수환산 | STRING | 256 |
| 손보환수환산 | STRING | 256 |
| 생보부활환산 | STRING | 256 |
| 손보부활환산 | STRING | 256 |
| 생보감액환산 | STRING | 256 |
| 손보감액환산 | STRING | 256 |
| 생보승환환산 | STRING | 256 |
| 손보승환환산 | STRING | 256 |
| 생보정산환산 | STRING | 256 |
| 지급율 | STRING | 256 |
| 생보유지수수료 | STRING | 256 |
| 손보유지수수료 | STRING | 256 |
| 익월수수료총계 | STRING | 256 |

### `ds_susuBasic_mst04` (30 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 신계약건 | STRING | 256 |
| 보험료 | STRING | 256 |
| 생보원수사환산 | STRING | 256 |
| 손보원수사수정보험 | STRING | 256 |
| 생보K환산 | STRING | 256 |
| 손보K환산 | STRING | 256 |
| 생보환수환산 | STRING | 256 |
| 손보환수환산 | STRING | 256 |
| 생보부활환산 | STRING | 256 |
| 손보부활환산 | STRING | 256 |
| 생보감액환산 | STRING | 256 |
| 손보감액환산 | STRING | 256 |
| 생보승환환산 | STRING | 256 |
| 손보승환환산 | STRING | 256 |
| 생보정산환산 | STRING | 256 |
| 지급율 | STRING | 256 |
| 생보유지수수료 | STRING | 256 |
| 손보유지수수료 | STRING | 256 |
| 익월수수료총계 | STRING | 256 |

### `ds_susuBasic_mst05` (30 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 신계약건 | STRING | 256 |
| 보험료 | STRING | 256 |
| 생보원수사환산 | STRING | 256 |
| 손보원수사수정보험 | STRING | 256 |
| 생보K환산 | STRING | 256 |
| 손보K환산 | STRING | 256 |
| 생보환수환산 | STRING | 256 |
| 손보환수환산 | STRING | 256 |
| 생보부활환산 | STRING | 256 |
| 손보부활환산 | STRING | 256 |
| 생보감액환산 | STRING | 256 |
| 손보감액환산 | STRING | 256 |
| 생보승환환산 | STRING | 256 |
| 손보승환환산 | STRING | 256 |
| 생보정산환산 | STRING | 256 |
| 지급율 | STRING | 256 |
| 생보유지수수료 | STRING | 256 |
| 손보유지수수료 | STRING | 256 |
| 익월수수료총계 | STRING | 256 |

### `ds_susuBasic_mst06` (30 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 신계약건 | STRING | 256 |
| 보험료 | STRING | 256 |
| 생보원수사환산 | STRING | 256 |
| 손보원수사수정보험 | STRING | 256 |
| 생보K환산 | STRING | 256 |
| 손보K환산 | STRING | 256 |
| 생보환수환산 | STRING | 256 |
| 손보환수환산 | STRING | 256 |
| 생보부활환산 | STRING | 256 |
| 손보부활환산 | STRING | 256 |
| 생보감액환산 | STRING | 256 |
| 손보감액환산 | STRING | 256 |
| 생보승환환산 | STRING | 256 |
| 손보승환환산 | STRING | 256 |
| 생보정산환산 | STRING | 256 |
| 지급율 | STRING | 256 |
| 생보유지수수료 | STRING | 256 |
| 손보유지수수료 | STRING | 256 |
| 익월수수료총계 | STRING | 256 |

### `ds_susuBasic_mst07` (30 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 신계약건 | STRING | 256 |
| 보험료 | STRING | 256 |
| 생보원수사환산 | STRING | 256 |
| 손보원수사수정보험 | STRING | 256 |
| 생보K환산 | STRING | 256 |
| 손보K환산 | STRING | 256 |
| 생보환수환산 | STRING | 256 |
| 손보환수환산 | STRING | 256 |
| 생보부활환산 | STRING | 256 |
| 손보부활환산 | STRING | 256 |
| 생보감액환산 | STRING | 256 |
| 손보감액환산 | STRING | 256 |
| 생보승환환산 | STRING | 256 |
| 손보승환환산 | STRING | 256 |
| 생보정산환산 | STRING | 256 |
| 지급율 | STRING | 256 |
| 생보유지수수료 | STRING | 256 |
| 손보유지수수료 | STRING | 256 |
| 익월수수료총계 | STRING | 256 |

### `ds_susuBasic_mst08` (9 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 정산성적 | BIGDECIMAL | 256 |
| 고능률수수료 | BIGDECIMAL | 256 |

### `ds_susuBasic_mst09` (23 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보험료 | STRING | 256 |
| 생보원수사환산 | STRING | 256 |
| 손보원수사수정보험 | STRING | 256 |
| 생보K환산 | STRING | 256 |
| 손보K환산 | STRING | 256 |
| 손보감액환산 | STRING | 256 |
| 생보승환환산 | STRING | 256 |
| 손보승환환산 | STRING | 256 |
| 생보정산환산 | STRING | 256 |
| 지급율 | STRING | 256 |
| 생보유지수수료 | STRING | 256 |
| 손보유지수수료 | STRING | 256 |
| 익월수수료총계 | STRING | 256 |

### `ds_susuBasic_mst10` (74 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 정산대상여부 | STRING | 256 |
| 납입회차 | INT | 256 |
| 계약상태 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 자동차상세구분 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 보유계약상태 | STRING | 256 |
| 보험사계약상태 | STRING | 256 |
| 보험사계약상세상태 | STRING | 256 |
| 보험사납입방법 | STRING | 256 |
| 도래회차 | INT | 256 |
| 원도래회차 | INT | 256 |
| 연체회차 | INT | 256 |
| 미유지회차 | INT | 256 |
| 종납회차 | INT | 256 |
| 종납월 | STRING | 256 |
| 환수월도 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 원계약일자 | STRING | 256 |
| 원계약청약일자 | STRING | 256 |
| 상품구분 | STRING | 256 |
| 상품명 | STRING | 256 |
| 보험료 | BIGDECIMAL | 256 |
| 수입수수료계 | BIGDECIMAL | 256 |
| 환산보험료 | BIGDECIMAL | 256 |
| 초년도환산보험료 | BIGDECIMAL | 256 |
| 보종코드 | STRING | 256 |
| 지급타입 | STRING | 256 |
| K율 | STRING | 256 |
| K성적 | BIGDECIMAL | 256 |
| 정산성적 | BIGDECIMAL | 256 |
| 지급율 | STRING | 256 |
| 지급수수료계 | BIGDECIMAL | 20 |
| 성과율 | STRING | 256 |
| 성과수수료 | BIGDECIMAL | 256 |
| 팀장명 | STRING | 256 |
| 팀장OR율 | STRING | 256 |
| 팀장수수료 | BIGDECIMAL | 256 |
| 마감여부 | STRING | 256 |
| 계약자 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 최종납입일 | STRING | 256 |
| 연체여부 | STRING | 256 |
| 환수율 | STRING | 256 |
| 초회유지수수료 | STRING | 256 |
| 부활수수료 | BIGDECIMAL | 256 |
| 환수수수료 | BIGDECIMAL | 256 |
| 선지급수수료 | BIGDECIMAL | 256 |
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 모집사원 | STRING | 256 |
| 수금사원 | STRING | 256 |
| 자료구분 | STRING | 256 |
| 용도구분 | STRING | 256 |
| 수정자 | STRING | 256 |
| 수정일자 | STRING | 256 |
| 등록자 | STRING | 256 |
| SEQ | BIGDECIMAL | 256 |
| 직상점포코드 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 계약상태명 | STRING | 256 |
| 팀장코드 | STRING | 256 |
| 고능률수수료 | STRING | 256 |

### `ds_susuBasic_mst11` (74 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 정산대상여부 | STRING | 256 |
| 납입회차 | INT | 256 |
| 계약상태 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 자동차상세구분 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 보유계약상태 | STRING | 256 |
| 보험사계약상태 | STRING | 256 |
| 보험사계약상세상태 | STRING | 256 |
| 보험사납입방법 | STRING | 256 |
| 도래회차 | INT | 256 |
| 원도래회차 | INT | 256 |
| 연체회차 | INT | 256 |
| 미유지회차 | INT | 256 |
| 종납회차 | INT | 256 |
| 종납월 | STRING | 256 |
| 환수월도 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 원계약일자 | STRING | 256 |
| 원계약청약일자 | STRING | 256 |
| 상품구분 | STRING | 256 |
| 상품명 | STRING | 256 |
| 보험료 | BIGDECIMAL | 256 |
| 수입수수료계 | BIGDECIMAL | 256 |
| 환산보험료 | BIGDECIMAL | 256 |
| 초년도환산보험료 | BIGDECIMAL | 256 |
| 보종코드 | STRING | 256 |
| 지급타입 | STRING | 256 |
| K율 | STRING | 256 |
| K성적 | BIGDECIMAL | 256 |
| 정산성적 | BIGDECIMAL | 256 |
| 지급율 | STRING | 256 |
| 지급수수료계 | BIGDECIMAL | 20 |
| 성과율 | STRING | 256 |
| 성과수수료 | BIGDECIMAL | 256 |
| 팀장명 | STRING | 256 |
| 팀장OR율 | STRING | 256 |
| 팀장수수료 | BIGDECIMAL | 256 |
| 마감여부 | STRING | 256 |
| 계약자 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 최종납입일 | STRING | 256 |
| 연체여부 | STRING | 256 |
| 환수율 | STRING | 256 |
| 초회유지수수료 | STRING | 256 |
| 부활수수료 | BIGDECIMAL | 256 |
| 환수수수료 | BIGDECIMAL | 256 |
| 선지급수수료 | BIGDECIMAL | 256 |
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 모집사원 | STRING | 256 |
| 수금사원 | STRING | 256 |
| 자료구분 | STRING | 256 |
| 용도구분 | STRING | 256 |
| 수정자 | STRING | 256 |
| 수정일자 | STRING | 256 |
| 등록자 | STRING | 256 |
| SEQ | BIGDECIMAL | 256 |
| 직상점포코드 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 계약상태명 | STRING | 256 |
| 팀장코드 | STRING | 256 |
| 고능률수수료 | STRING | 256 |

### `ds_tab_excel` (16 cols)

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 256 |
| CD_REGION | STRING | 256 |
| CD_DIVISION | STRING | 256 |
| CD_BRANCH | STRING | 256 |
| NM_KORNAME | STRING | 256 |
| ISRCORPCD | STRING | 256 |
| CONTACTDT | STRING | 256 |
| CONTACTORNM | STRING | 256 |
| PAIDMETHOD | STRING | 256 |
| INSURANCENM | STRING | 256 |
| BOJONG_CODE | STRING | 256 |
| INSURANCEFEE | STRING | 256 |
| CONVERTFEE | STRING | 256 |
| LONGSHORT_GB | STRING | 256 |
| CD_PAYTYPE | STRING | 256 |
| K_RATE | STRING | 256 |

### `innerdataset` (22 cols)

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

## UI Components

### Labels (62)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_10`: 15
- `sta_cdAuthority00`: 업적년월
- `Static00`: * 지점단위까지 선택하신후 정산작업 진행하세요!
- `sta_cdAuthority01`: 보험사
- `stc_02`: 15
- `stc_03`: 15
- `stc_01`: 20
- `sta_cdAuthority02`: 계약일자
- `stc_04`: 15
- `stc_05`: 15
- `stc_06`: 15
- `sta_cdAuthority03`: 회차
- `stc_07`: 15
- `Static00`: ~
- `stc_08`: 15
- `sta_cdAuthority04`: 증권번호
- `stc_11`: 20
- `stc_12`: 10
- `sta_cdAuthority05`: 보종
- `stc_13`: 15
- `sta_cdAuthority06`: 대상FP
- `stc_14`: 15
- `stc_16`: 15
- `stc_17`: 15
- `stc_15`: 5
- `stc_18`: 15
- `stc_19`: 15
- `sta_cdAuthority07`: 조회조건
- `stc_40`: 10
- `st_STitle`: FP수수료 정산자료(본사)
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- _... and 22 more_

### Input Controls (20)
- **Edit** (5): edt_Time_s, edt_Time_e, edt_contactNO, edt_FPnm, edt_FPcd
- **Combo** (3): cbo_Insure, cbo_bojong, cbo_search
- **Radio** (9): Radio01, Radio01, Radio01, Radio01, Radio01, Radio01, Radio01, Radio00, Radio00
- **CheckBox** (3): CheckBox00, CheckBox01, cb_test

### Combo/Radio Options
- **cbo_search** (Combo): 전체=전체 | 오류전체=오류전체 | 지급타입없음=오류:지급타입없음 | 보유계약없음=오류:보유계약없음 | 상품보종없음=오류:상품보종없음 | 계약일자없음=오류:계약일자없음 | 상품명없음=오류:상품명없음
- **Radio01** (Radio): 전체=전체 | 보험사구분=보험사구분 | 보험사=보험사 | 증권번호=증권번호 | 전체=전체 | 보험사구분=보험사구분 | 보험사=보험사 | 증권번호=증권번호 | 전체=전체 | 보험사구분=보험사구분 | 보험사=보험사 | 증권번호=증권번호 | 전체=전체 | 보험사구분=보험사구분 | 보험사=보험사 | 증권번호=증권번호 | 전체=전체 | 보험사구분=보험사구분 | 보험사=보험사 | 증권번호=증권번호 | 전체=전체 | 보험사구분=보험사구분 | 보험사=보험사 | 증권번호=증권번호 | 전체=전체 | 보험사구분=보험사구분 | 보험사=보험사 | 증권번호
- **Radio00** (Radio): 건별=건별 | 고능률=고능률(CS라이프) | 건별=건별 | 고능률=고능률(CS라이프)

### UI ↔ Dataset Bindings (2)
- `div_searchf1.edt_FPnm.value` ↔ `ds_info.NM_EMP`
- `div_searchf1.edt_FPcd.value` ↔ `ds_info.NO_EMP`

### Grid Columns

**`grd_list00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 보험사명 |  |
| 2 | 사원번호 | 사원번호 |  |
| 3 | 증권번호 | 증권번호 |  |
| 4 | 납입회차 | 납입회차 |  |
| 5 | 환산(수정)P | 환산수정P |  |
| 6 | 보험사지급액 | 보험사지급액 |  |
|  | 업적년월 | 업적년월 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 |  | Column1 |  |
| 2 |  | Column2 |  |
| 3 |  | Column3 |  |
| 4 |  | Column4 |  |
| 5 |  | Column5 |  |
| 6 |  | Column6 |  |
| 7 |  | Column7 |  |
| 8 |  | Column8 |  |
| 9 |  | Column9 |  |
| 10 |  | Column10 |  |
| 11 |  | Column11 |  |
| 12 |  | Column12 |  |
| 13 |  | Column13 |  |
| 14 |  | Column14 |  |
| 15 |  | Column15 |  |
| 16 |  | Column16 |  |
| 17 |  | Column17 |  |
| 18 |  | Column18 |  |
| 19 |  | Column19 |  |
| 20 |  | Column20 |  |
| 21 |  | Column21 |  |
| 22 |  | Column22 |  |
| 23 |  | Column23 |  |
| 24 |  | Column24 |  |
| 25 |  | Column25 |  |
| 26 |  | Column26 |  |
| 27 |  | Column27 |  |
| 28 |  | Column28 |  |
| 29 |  | Column29 |  |
| 30 |  | Column30 |  |
| 31 |  | Column31 |  |
| 32 |  | Column32 |  |
| 33 |  | Column33 |  |
| 34 |  | Column34 |  |
| 35 |  | Column35 |  |
| 36 |  | Column36 |  |
| 37 |  | Column37 |  |
| 38 |  | Column38 |  |
| 39 |  | Column39 |  |
| 40 |  | Column40 |  |
| 41 |  | Column41 |  |
| 42 |  | Column42 |  |
| 43 |  | Column43 |  |
| 44 |  | Column44 |  |
| 45 |  | Column45 |  |
| 46 |  | Column46 |  |
| 47 |  | Column47 |  |
| 48 |  | Column48 |  |
| 49 |  | Column49 |  |
| 50 |  | Column50 |  |
| 51 |  | Column51 |  |
| 52 |  | Column52 |  |
| 53 |  | Column53 |  |
| 54 |  | Column54 |  |
| 55 |  | Column55 |  |
| 56 |  | Column56 |  |
| 57 |  | Column57 |  |
| 58 |  | Column58 |  |
| 59 |  | Column59 |  |
| 60 |  | Column60 |  |
|  |  | Column0 |  |

**`exGrd_detail00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | 본부명 |  |
| 1 | 업적년월 | 본부명 |  |
| 1 | 본부명 | 본부명 |  |
| 2 | 본부명 | 지사명 |  |
| 2 | 본부명 | 지사명 |  |
| 2 | 지사명 | 지사명 |  |
| 3 | 지사명 | 지점명 |  |
| 3 | 지사명 | 지점명 |  |
| 3 | 지점명 | 지점명 |  |
| 4 | 지점명 | 팀명 |  |
| 4 | 지점명 | 팀명 |  |
| 4 | 팀명 | 팀명 |  |
| 5 | 팀명 | 사원코드 |  |
| 5 | 팀명 | 사원코드 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원코드 | 사원명 |  |
| 6 | 사원코드 | 사원명 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 사원명 | 정산성적 |  |
| 7 | 사원명 | 정산성적 |  |
| 7 | 정산성적 | 정산성적 |  |
| 8 | 보험사명 | 고능률수수료 |  |
| 8 | 보험사명 | 고능률수수료 |  |
| 8 | 고능률수수료 | 고능률수수료 |  |
| 9 | 증권번호 | 증권번호 |  |
| 9 | 증권번호 | 증권번호 |  |
| 10 | 정산
 대상 | 정산대상여부 |  |
| 10 | 정산
 대상 | 정산대상여부 |  |
| 11 | 납입
 회차 | 납입회차 |  |
| 11 | 납입
 회차 | 납입회차 |  |
| 12 | 계약
 상태 | 계약상태 |  |
| 12 | 계약
 상태 | 계약상태 |  |
| 13 | 상품
 종류 | 상품종류 |  |
| 13 | 상품
 종류 | 상품종류 |  |
| 14 | 자동차
 상세구분 | 자동차상세구분 |  |
| 14 | 자동차
 상세구분 | 자동차상세구분 |  |
| 15 | 납입
 방법 | 납입방법 |  |
| 15 | 납입
 방법 | 납입방법 |  |
| 16 | 보험사
 계약상태 | 보유계약상태 |  |
| 16 | 보유
 계약상태 | 보유계약상태 |  |
| 17 | 보험사계약
 상세상태 | 보험사계약상태 |  |
| 17 | 보험사
 계약상태 | 보험사계약상태 |  |
| 18 | 보험사
 납입방법 | 보험사계약상세상태 |  |
| 18 | 보험사계약
 상세상태 | 보험사계약상세상태 |  |
| 19 | 도래
 회차 | 보험사납입방법 |  |
| 19 | 보험사
 납입방법 | 보험사납입방법 |  |
| 20 | 연체
 회차 | 도래회차 |  |
| 20 | 도래
 회차 | 도래회차 |  |
| 21 | 미유지
 회차 | 원도래회차 |  |
| 21 | 원도래
 회차 | 원도래회차 |  |
| 22 | 종납
 회차 | 연체회차 |  |
| 22 | 연체
 회차 | 연체회차 |  |
| 23 | 종납월 | 미유지회차 |  |
| 23 | 미유지
 회차 | 미유지회차 |  |
| 24 | 환수월 | 종납회차 |  |
| 24 | 종납
 회차 | 종납회차 |  |
| 25 | 계약일자 | 종납월 | yyyy-MM |
| 25 | 종납월 | 종납월 | yyyy-MM |
| 26 | 원계약
 청약일자 | 환수월도 | yyyy-MM |
| 26 | 환수월 | 환수월도 | yyyy-MM |
| 27 | 상품
 구분 | 계약일자 |  |
| 27 | 계약일자 | 계약일자 |  |
| 28 | 상품명 | 원계약일자 |  |
| 28 | 원계약일자 | 원계약일자 |  |
| 29 | 보험료 | 원계약청약일자 | expr:Base.isEmpty(원계약청약일자) ? "" : 원계약청약일자 == "" ? "" : "####-##-##" |
| 29 | 원계약
 청약일자 | 원계약청약일자 | expr:Base.isEmpty(원계약청약일자) ? "" : 원계약청약일자 == "" ? "" : "####-##-##" |
| 30 | 수입수수료계 | 상품구분 |  |
| 30 | 상품
 구분 | 상품구분 |  |
| 31 | 환산보험료 | 상품명 |  |
| 31 | 상품명 | 상품명 |  |
| 32 | 초년도
 환산보험료 | 보험료 |  |
| 32 | 보험료 | 보험료 |  |
| 33 | 보종 | 수입수수료계 |  |
| 33 | 수입수수료계 | 수입수수료계 |  |
| 34 | 지급타입 | 환산보험료 |  |
| 34 | 환산보험료 | 환산보험료 |  |
| 35 | K율 | 초년도환산보험료 |  |
| 35 | 초년도
 환산보험료 | 초년도환산보험료 |  |
| 36 | 코인스환산 | 보종코드 |  |
| 36 | 보종 | 보종코드 |  |
| 37 | 정산(환산)
 성적 | 지급타입 |  |
| 37 | 지급타입 | 지급타입 |  |
| 38 | 지급율 | K율 | 0.000 |
| 38 | 조정율 | K율 | 0.000 |
| 39 | 지급(환수)수수료 | K성적 |  |
| 39 | 조정환산 | K성적 |  |
| 40 | 성과율 | 정산성적 |  |
| 40 | 정산(환산)
 성적 | 정산성적 |  |
| 41 | 성과수수료 | 지급율 | 0.000 |
| 41 | 지급율 | 지급율 | 0.000 |
| 42 | 마감
 여부 | 지급수수료계 |  |
| 42 | 지급(환수)수수료 | 지급수수료계 |  |
| 43 | 성과율 | 성과율 | 0.000 |
| 44 | 성과수수료 | 성과수수료 |  |
| 45 | 마감
 여부 | 마감여부 |  |
|  | NO | 업적년월 | yyyy-MM |
|  | NO | 업적년월 | yyyy-MM |
|  | 업적년월 | 업적년월 | yyyy-MM |

**`exGrd_detail` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | 본부명 |  |
| 1 | 본부명 | 본부명 |  |
| 1 | 본부명 | 본부명 |  |
| 1 | 본부명 | 본부명 |  |
| 1 | 본부명 | 본부명 |  |
| 1 | 본부명 | 본부명 |  |
| 1 | 본부명 | 본부명 |  |
| 1 | 본부명 | 본부명 |  |
| 2 | 본부명 | 지사명 |  |
| 2 | 지사명 | 지사명 |  |
| 2 | 지사명 | 지사명 |  |
| 2 | 지사명 | 지사명 |  |
| 2 | 지사명 | 지사명 |  |
| 2 | 지사명 | 지사명 |  |
| 2 | 지사명 | 지사명 |  |
| 2 | 지사명 | 지사명 |  |
| 3 | 지사명 | 지점명 |  |
| 3 | 지점명 | 지점명 |  |
| 3 | 지점명 | 지점명 |  |
| 3 | 지점명 | 지점명 |  |
| 3 | 지점명 | 지점명 |  |
| 3 | 지점명 | 지점명 |  |
| 3 | 지점명 | 지점명 |  |
| 3 | 지점명 | 지점명 |  |
| 4 | 지점명 | 팀명 |  |
| 4 | 팀명 | 팀명 |  |
| 4 | 팀명 | 팀명 |  |
| 4 | 팀명 | 팀명 |  |
| 4 | 팀명 | 팀명 |  |
| 4 | 팀명 | 팀명 |  |
| 4 | 팀명 | 팀명 |  |
| 4 | 팀명 | 팀명 |  |
| 5 | 팀명 | 사원코드 |  |
| 5 | 사원코드 | 사원코드 |  |
| 5 | 사원코드 | 사원코드 |  |
| 5 | 사원코드 | 사원코드 |  |
| 5 | 사원코드 | 사원코드 |  |
| 5 | 사원코드 | 사원코드 |  |
| 5 | 사원코드 | 사원코드 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원코드 | 사원명 |  |
| 6 | 사원명 | 사원명 |  |
| 6 | 사원명 | 사원명 |  |
| 6 | 사원명 | 사원명 |  |
| 6 | 사원명 | 사원명 |  |
| 6 | 사원명 | 사원명 |  |
| 6 | 사원명 | 사원명 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 사원명 | 보험사구분 |  |
| 7 | 보험사
 구분 | 보험사구분 |  |
| 7 | 보험사
 구분 | 보험사구분 |  |
| 7 | 보험사
 구분 | 보험사구분 |  |
| 7 | 보험사
 구분 | 보험사구분 |  |
| 7 | 보험사
 구분 | 보험사구분 |  |
| 7 | 보험사
 구분 | 보험사구분 |  |
| 7 | 보험사
 구분 | 보험사구분 |  |
| 8 |  | 보험사명 |  |
| 8 | 보험사 | 보험사명 |  |
| 8 | 보험사 | 보험사명 |  |
| 8 | 보험사 | 보험사명 |  |
| 8 | 보험사 | 보험사명 |  |
| 8 | 보험사 | 보험사명 |  |
| 8 | 보험사 | 보험사명 |  |
| 8 | 보험사 | 보험사명 |  |
| 9 | 보험사명 | 증권번호 |  |
| 9 | 증권번호 | 증권번호 |  |
| 9 | 증권번호 | 증권번호 |  |
| 9 | 증권번호 | 증권번호 |  |
| 9 | 증권번호 | 증권번호 |  |
| 9 | 증권번호 | 증권번호 |  |
| 9 | 증권번호 | 증권번호 |  |
| 9 | 증권번호 | 증권번호 |  |
| 10 | 증권번호 | 보험료 |  |
| 10 | 신계약
 건수 | 보험료 |  |
| 10 | 보험료 | 보험료 |  |
| 10 | 보험료 | 보험료 |  |
| 10 | 보험료 | 보험료 |  |
| 10 | 보험료 | 보험료 |  |
| 10 | 보험료 | 보험료 |  |
| 10 | 보험료 | 보험료 |  |
| 11 | 정산
 대상 | 생보원수사환산 |  |
| 11 | 보험료 | 생보원수사환산 |  |
| 11 | 생보원수사환산 | 생보원수사환산 |  |
| 11 | 생보원수사환산 | 생보원수사환산 |  |
| 11 | 생보원수사환산 | 생보원수사환산 |  |
| 11 | 생보원수사환산 | 생보원수사환산 |  |
| 11 | 생보원수사환산 | 생보원수사환산 |  |
| 11 | 생보원수사환산 | 생보원수사환산 |  |
| 12 | 납입
 회차 | 손보원수사수정보험 |  |
| 12 | 생보원수사환산 | 손보원수사수정보험 |  |
| 12 | 손보원수사
 수정보험료 | 손보원수사수정보험 |  |
| 12 | 손보원수사
 수정보험료 | 손보원수사수정보험 |  |
| 12 | 손보원수사
 수정보험료 | 손보원수사수정보험 |  |
| 12 | 손보원수사
 수정보험료 | 손보원수사수정보험 |  |
| 12 | 손보원수사
 수정보험료 | 손보원수사수정보험 |  |
| 12 | 손보원수사
 수정보험료 | 손보원수사수정보험 |  |
| 13 | 계약
 상태 | 생보K환산 |  |
| 13 | 손보원수사
 수정보험료 | 생보K환산 |  |
| 13 | 생보조정환산 | 생보K환산 |  |
| 13 | 생보조정환산 | 생보K환산 |  |
| 13 | 생보조정환산 | 생보K환산 |  |
| 13 | 생보조정환산 | 생보K환산 |  |
| 13 | 생보조정환산 | 생보K환산 |  |
| 13 | 생보조정환산 | 생보K환산 |  |
| 14 | 상품
 종류 | 손보K환산 |  |
| 14 | 생보조정환산 | 손보K환산 |  |
| 14 | 손보조정환산 | 손보K환산 |  |
| 14 | 손보조정환산 | 손보K환산 |  |
| 14 | 손보조정환산 | 손보K환산 |  |
| 14 | 손보조정환산 | 손보K환산 |  |
| 14 | 손보조정환산 | 손보K환산 |  |
| 14 | 손보조정환산 | 손보K환산 |  |
| 15 | 자동차
 상세구분 | 손보감액환산 |  |
| 15 | 손보조정환산 | 손보감액환산 |  |
| 15 | 생보정산환산 | 손보감액환산 |  |
| 15 | 생보환수환산 | 손보감액환산 |  |
| 15 | 생보부활환산 | 손보감액환산 |  |
| 15 | 생보감액환산 | 손보감액환산 |  |
| 15 | 손보감액환산 | 손보감액환산 |  |
| 15 | 손보감액환산 | 손보감액환산 |  |
| 16 | 납입
 방법 | 생보승환환산 |  |
| 16 | 생보정산환산 | 생보승환환산 |  |
| 16 | 지급율 | 생보승환환산 |  |
| 16 | 손보환수환산 | 생보승환환산 |  |
| 16 | 손보부활환산 | 생보승환환산 |  |
| 16 | 손보감액환산 | 생보승환환산 |  |
| 16 | 생보승환환산 | 생보승환환산 |  |
| 16 | 생보승환환산 | 생보승환환산 |  |
| 17 | 보유
 계약상태 | 손보승환환산 |  |
| 17 | 생보
 성과율 | 손보승환환산 |  |
| 17 | 생보
 유지수수료 | 손보승환환산 |  |
| 17 | 생보정산환산 | 손보승환환산 |  |
| 17 | 생보정산환산 | 손보승환환산 |  |
| 17 | 생보정산환산 | 손보승환환산 |  |
| 17 | 손보승환환산 | 손보승환환산 |  |
| 17 | 손보승환환산 | 손보승환환산 |  |
| 18 | 보험사
 계약상태 | 생보정산환산 |  |
| 18 | 생보
 성과수수료 | 생보정산환산 |  |
| 18 | 손보
 유지수수료 | 생보정산환산 |  |
| 18 | 지급율 | 생보정산환산 |  |
| 18 | 지급율 | 생보정산환산 |  |
| 18 | 지급율 | 생보정산환산 |  |
| 18 | 생보정산환산 | 생보정산환산 |  |
| 18 | 생보정산환산 | 생보정산환산 |  |
| 19 | 보험사계약
 상세상태 | 지급율 | ##0.00 |
| 19 | 생보
 유지선지급 | 지급율 | ##0.00 |
| 19 | 익월수수료총계 | 지급율 | ##0.00 |
| 19 | 생보
 유지수수료 | 지급율 | ##0.00 |
| 19 | 생보
 유지수수료 | 지급율 | ##0.00 |
| 19 | 생보
 유지수수료 | 지급율 | ##0.00 |
| 19 | 지급율 | 지급율 | ##0.00 |
| 19 | 지급율 | 지급율 | ##0.00 |
| 20 | 보험사
 납입방법 | 생보유지수수료 |  |
| 20 | 손보
 성과율 | 생보유지수수료 |  |
| 20 | 손보
 유지수수료 | 생보유지수수료 |  |
| 20 | 손보
 유지수수료 | 생보유지수수료 |  |
| 20 | 손보
 유지수수료 | 생보유지수수료 |  |
| 20 | 생보
 유지수수료 | 생보유지수수료 |  |
| 20 | 생보
 유지수수료 | 생보유지수수료 |  |
| 21 | 도래
 회차 | 손보유지수수료 |  |
| 21 | 손보
 성과수수료 | 손보유지수수료 |  |
| 21 | 익월수수료총계 | 손보유지수수료 |  |
| 21 | 익월수수료총계 | 손보유지수수료 |  |
| 21 | 익월수수료총계 | 손보유지수수료 |  |
| 21 | 손보
 유지수수료 | 손보유지수수료 |  |
| 21 | 손보
 유지수수료 | 손보유지수수료 |  |
| 22 | 원도래
 회차 | 익월수수료총계 |  |
| 22 | 익월수수료총계 | 익월수수료총계 |  |
| 22 | 익월수수료총계 | 익월수수료총계 |  |
| 22 | 익월수수료총계 | 익월수수료총계 |  |
| 23 | 연체
 회차 | 연체회차 |  |
| 24 | 미유지
 회차 | 미유지회차 |  |
| 25 | 종납
 회차 | 종납회차 |  |
| 26 | 종납월 | 종납월 | yyyy-MM |
| 27 | 환수월 | 환수월도 | yyyy-MM |
| 28 | 계약일자 | 계약일자 |  |
| 29 | 원계약일자 | 원계약일자 |  |
| 30 | 원계약
 청약일자 | 원계약청약일자 |  |
| 31 | 상품
 구분 | 상품구분 |  |
| 32 | 상품명 | 상품명 |  |
| 33 | 보험료 | 보험료 |  |
| 34 | 수입수수료계 | 수입수수료계 |  |
| 35 | 환산보험료 | 환산보험료 |  |
| 36 | 초년도
 환산보험료 | 초년도환산보험료 |  |
| 37 | 보종 | 보종코드 |  |
| 38 | 지급타입 | 지급타입 |  |
| 39 | 조정율 | K율 | 0.000 |
| 40 | 조정환산 | K성적 |  |
| 41 | 정산(환산)
 성적 | 정산성적 |  |
| 42 | 지급율 | 지급율 | 0.000 |
| 43 | 지급(환수)수수료 | 지급수수료계 |  |
| 44 | 성과율 | 성과율 | 0.000 |
| 45 | 성과수수료 | 성과수수료 |  |
| 46 | 지점장명 | 팀장명 |  |
| 47 | 지점장
 지급율 | 팀장OR율 | 0.000 |
| 48 | 지점장수수료 | 팀장수수료 |  |
| 49 | 마감
 여부 | 마감여부 |  |
|  | NO | 업적년월 | yyyy-MM |
|  | 업적년월 | 업적년월 | yyyy-MM |
|  | 업적년월 | 업적년월 | yyyy-MM |
|  | 업적년월 | 업적년월 | yyyy-MM |
|  | 업적년월 | 업적년월 | yyyy-MM |
|  | 업적년월 | 업적년월 | yyyy-MM |
|  | 업적년월 | 업적년월 | yyyy-MM |
|  | 업적년월 | 업적년월 | yyyy-MM |

**`exGrid01` (format=`건별`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 본부명 |  |
| 1 | 본부명 | 본부명 |  |
| 2 | 지사명 | 지사명 |  |
| 2 | 지사명 | 지사명 |  |
| 3 | 지점명 | 지점명 |  |
| 3 | 지점명 | 지점명 |  |
| 4 | 팀명 | 팀명 |  |
| 4 | 팀명 | 팀명 |  |
| 5 | 사원코드 | 사원코드 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원명 | 사원명 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 보험사명 | 보험사코드 |  |
| 7 | 보험사명 | 보험사코드 |  |
| 8 | 증권번호 | 증권번호 |  |
| 8 | 증권번호 | 증권번호 |  |
| 9 | 정산
 대상 | 납입회차 |  |
| 9 | 납입
 회차 | 납입회차 |  |
| 10 | 납입
 회차 | 계약상태 |  |
| 10 | 계약
 상태 | 계약상태 |  |
| 11 | 계약
 상태 | 상품종류 |  |
| 11 | 상품
 종류 | 상품종류 |  |
| 12 | 상품
 종류 | 자동차상세구분 |  |
| 12 | 자동차
 상세구분 | 자동차상세구분 |  |
| 13 | 자동차
 상세구분 | 납입방법 |  |
| 13 | 납입
 방법 | 납입방법 |  |
| 14 | 납입
 방법 | 보유계약상태 |  |
| 14 | 보유
 계약상태 | 보유계약상태 |  |
| 15 | 보유
 계약상태 | 보험사계약상태 |  |
| 15 | 보험사
 계약상태 | 보험사계약상태 |  |
| 16 | 보험사
 계약상태 | 보험사계약상세상태 |  |
| 16 | 보험사계약
 상세상태 | 보험사계약상세상태 |  |
| 17 | 보험사계약
 상세상태 | 보험사납입방법 |  |
| 17 | 보험사
 납입방법 | 보험사납입방법 |  |
| 18 | 보험사
 납입방법 | 도래회차 |  |
| 18 | 도래
 회차 | 도래회차 |  |
| 19 | 도래
 회차 | 원도래회차 |  |
| 19 | 원도래
 회차 | 원도래회차 |  |
| 20 | 원도래
 회차 | 연체회차 |  |
| 20 | 연체
 회차 | 연체회차 |  |
| 21 | 연체
 회차 | 미유지회차 |  |
| 21 | 미유지
 회차 | 미유지회차 |  |
| 22 | 미유지
 회차 | 종납회차 |  |
| 22 | 종납
 회차 | 종납회차 |  |
| 23 | 종납
 회차 | 종납월 |  |
| 23 | 종납월 | 종납월 |  |
| 24 | 종납월 | 환수월도 |  |
| 24 | 환수월 | 환수월도 |  |
| 25 | 환수월 | 계약일자 |  |
| 25 | 계약일자 | 계약일자 |  |
| 26 | 계약일자 | 원계약일자 |  |
| 26 | 원계약일자 | 원계약일자 |  |
| 27 | 원계약일자 | 원계약청약일자 |  |
| 27 | 원계약
 청약일자 | 원계약청약일자 |  |
| 28 | 원계약
 청약일자 | 상품구분 |  |
| 28 | 상품
 구분 | 상품구분 |  |
| 29 | 상품
 구분 | 상품명 |  |
| 29 | 상품명 | 상품명 |  |
| 30 | 상품명 | 보험료 |  |
| 30 | 보험료 | 보험료 |  |
| 31 | 보험료 | 수입수수료계 |  |
| 31 | 수입수수료계 | 수입수수료계 |  |
| 32 | 수입수수료계 | 환산보험료 |  |
| 32 | 환산보험료 | 환산보험료 |  |
| 33 | 환산보험료 | 초년도환산보험료 |  |
| 33 | 초년도
 환산보험료 | 초년도환산보험료 |  |
| 34 | 초년도
 환산보험료 | 보종코드 |  |
| 34 | 보종 | 보종코드 |  |
| 35 | 보종 | 지급타입 |  |
| 35 | 지급타입 | 지급타입 |  |
| 36 | 지급타입 | K율 | 0.000 |
| 36 | 조정율 | K율 | 0.000 |
| 37 | 조정율 | K성적 |  |
| 37 | 조정환산 | K성적 |  |
| 38 | 조정환산 | 정산성적 |  |
| 38 | 정산(환산)
 성적 | 정산성적 |  |
| 39 | 정산(환산)
 성적 | 지급율 | 0.000 |
| 39 | 지급율 | 지급율 | 0.000 |
| 40 | 지급율 | 지급수수료계 |  |
| 40 | 지급(환수)수수료 | 지급수수료계 |  |
| 41 | 지급(환수)수수료 | 성과율 | 0.000 |
| 41 | 성과율 | 성과율 | 0.000 |
| 42 | 성과율 | 성과수수료 |  |
| 42 | 성과수수료 | 성과수수료 |  |
| 43 | 성과수수료 | 팀장명 |  |
| 43 | 지점장명 | 팀장명 |  |
| 44 | 지점장명 | 팀장OR율 | 0.000 |
| 44 | 지점장
 지급율 | 팀장OR율 | 0.000 |
| 45 | 지점장
 지급율 | 팀장수수료 |  |
| 45 | 지점장수수료 | 팀장수수료 |  |
| 46 | 지점장수수료 | 마감여부 |  |
| 46 | 마감
 여부 | 마감여부 |  |
| 47 | 마감
 여부 | 마감여부 |  |
|  | 업적년월 | 업적년월 |  |
|  | 업적년월 | 업적년월 |  |

**`exGrid01` (format=`고능률`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 정산성적 | 정산성적 |  |
| 3 | 정산성적 | 정산성적 |  |
| 4 | 고능률수수료 | 고능률수수료 |  |
| 4 | 고능률수수료 | 고능률수수료 |  |
|  | 업적년월 | 업적년월 | yyyy-MM |
|  | 업적년월 | 업적년월 | yyyy-MM |

**`exGrid00` (format=`고능률`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 정산성적 | 정산성적 |  |
| 4 | 고능률수수료 | 고능률수수료 |  |
|  | 업적년월 | 업적년월 | yyyy-MM |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 엑셀항목명 | 엑셀항목명 |  |
| 2 | 추출 | 추출 |  |
| 3 | 엑셀 | 엑셀 |  |
|  | 항목명 | 항목명 |  |

### Buttons (35)
- `Button00`: **엑셀2** → `div_searchf1_Button00_onclick`
- `btn_initSawon`: **..** → `div_search_btn_initCollectSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_Del`: **자료삭제** → `btn_Del_onclick`
- `btn_04`: **갱신건제외** → `fn_setTargetClearAll`
- `btn_05`: **당월환수부활** → `fn_setNoTarget`
- `btn_reset`: **정렬리셋** → `btn_07_onclick`
- `btn_07`: **지사타입연결** → `fn_getPayTypeJisa`
- `btn_exSample`: ** 엑셀 양식** → `btn_exSample_onclick`
- `btn_loadFile`: ** 엑셀 업로드** → `btn_loadFile_onclick`
- `btn_06`: **분급타입연결** → `fn_setPayTypeDiv`
- `btn_uploadExcel`: **FP수수료정산 엑셀자료 업로드** → `btn_uploadExcel_onclick`
- `btn_downExcel`: **엑셀양식 다운로드** → `btn_downExcel_onclick`
- `btn_02`: **자료생성** → `btn_02_onclick`
- `btn_01`: **보종연결** → `fn_workBoJongMatch`
- `btn_03`: **타입연결** → `fn_getPayType`
- `btn_08`: **성과정산** → `fn_setNoTarget`
- `btn_close`: **마감** → `btn_close_onclick`
- `btn_add`: **행추가** → `btn_add_onclick`
- `btn_delete`: **행삭제** → `btn_delete_onclick`
- _... and 10 more_

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (7)

- **[required]** `sInsure == "") sInsure = 'ISR000'; // if (Base.isEmpty(sInsure)` → 보험사를 선택해 주세요.
- **[required]** `Base.isEmpty(sInsure)` → 보험사를 선택해 주세요.
- **[required]** `Base.isEmpty(sInsure)` → 보험사를 선택해 주세요.
- **[business]** `ds_susuBasic_mst.rowcount == 0` → 복사할 행이 없습니다.
- **[required]** `Base.isEmpty(cdCode)` → 보험사를 선택 후 행추가해주세요.
- **[business]** `ds_ExcelData.rowcount == 0` → 엑셀파일을 먼저 불러오세요.
- **[business]** `ds_pattern.rowcount == 0` → 등록된 추출 패턴이 없습니다!
