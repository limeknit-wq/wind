# Contract\ContractRegF_sa.xfdl

## API Calls (10)

**1. line 551** — callback: `fn_afterSearch`
- args: `"조직권한코드="+gv_orgAuthCode`
- inDatasets: ds_input=ds_input
- outDatasets: ds_conList=ds_output

**2. line 781** — callback: `fn_afterSave`
- args: `saveGBN=N`
- inDatasets: ds_input=ds_conAll:U

**3. line 809** — callback: `fn_afterSave`
- args: `saveGBN=N`
- inDatasets: ds_input=ds_conAll01:U

**4. line 837** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_addMan:U

**5. line 865** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_addMan01:U

**6. line 911** — callback: `fn_afterSave`
- inDatasets: "ds_input=ds_conDelInput", ,"ds_input=ds_conDelInput"

**7. line 1188** — callback: `fn_afterSearch`
- args: `"conNum="+StrConNum 
            +" crtNo="+crtNo 
            +" insuCode="+insuCode`
- outDatasets: ds_conAll=ds_output", ds_addMan=ds_shareList

**8. line 1274** — callback: `fn_afterSearch`
- args: `[
            "conNum="+StrConNum 
            ,"crtNo="+crtNo 
            ,"insuCode="+insuCode 
        ].join(" ")`
- outDatasets: "ds_conAll01=ds_output", ,"ds_addMan01=ds_shareList"

**9. line 1310** — callback: `fn_afterSearch`
- args: `[
            "보험사코드="+comSys.transNullToEmpty(insuCode)
            ,"증권번호="+comSys.transNullToEmpty(conNum)
        ].join(" ")`
- outDatasets: ds.name+"=ds_output"

**10. line 1443** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_input_conState:A

## DTOs (Datasets)

### `ds_ConStat` (15 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 255 |
| CD_CODE | STRING | 255 |
| NM_CODE | STRING | 255 |
| NM_REMARK | STRING | 255 |
| NO_SORT | STRING | 255 |
| STR_RELATION1 | STRING | 255 |
| STR_RELATION2 | STRING | 255 |
| STR_RELATION3 | STRING | 255 |
| STR_RELATION4 | STRING | 255 |
| STR_RELATION5 | STRING | 255 |
| STR_RELATION6 | STRING | 255 |
| NUM_RELATION1 | STRING | 255 |
| NUM_RELATION2 | STRING | 255 |
| NUM_RELATION3 | STRING | 255 |
| NUM_RELATION4 | STRING | 255 |

### `ds_ConStat_dtl` (15 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 255 |
| CD_CODE | STRING | 255 |
| NM_CODE | STRING | 255 |
| NM_REMARK | STRING | 255 |
| NO_SORT | STRING | 255 |
| STR_RELATION1 | STRING | 255 |
| STR_RELATION2 | STRING | 255 |
| STR_RELATION3 | STRING | 255 |
| STR_RELATION4 | STRING | 255 |
| STR_RELATION5 | STRING | 255 |
| STR_RELATION6 | STRING | 255 |
| NUM_RELATION1 | STRING | 255 |
| NUM_RELATION2 | STRING | 255 |
| NUM_RELATION3 | STRING | 255 |
| NUM_RELATION4 | STRING | 255 |

### `ds_Constat_dtl_C01` (15 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 255 |
| CD_CODE | STRING | 255 |
| NM_CODE | STRING | 255 |
| NM_REMARK | STRING | 255 |
| NO_SORT | STRING | 255 |
| STR_RELATION1 | STRING | 255 |
| STR_RELATION2 | STRING | 255 |
| STR_RELATION3 | STRING | 255 |
| STR_RELATION4 | STRING | 255 |
| STR_RELATION5 | STRING | 255 |
| STR_RELATION6 | STRING | 255 |
| NUM_RELATION1 | STRING | 255 |
| NUM_RELATION2 | STRING | 255 |
| NUM_RELATION3 | STRING | 255 |
| NUM_RELATION4 | STRING | 255 |

### `ds_Constat_dtl_C02` (15 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 255 |
| CD_CODE | STRING | 255 |
| NM_CODE | STRING | 255 |
| NM_REMARK | STRING | 255 |
| NO_SORT | STRING | 255 |
| STR_RELATION1 | STRING | 255 |
| STR_RELATION2 | STRING | 255 |
| STR_RELATION3 | STRING | 255 |
| STR_RELATION4 | STRING | 255 |
| STR_RELATION5 | STRING | 255 |
| STR_RELATION6 | STRING | 255 |
| NUM_RELATION1 | STRING | 255 |
| NUM_RELATION2 | STRING | 255 |
| NUM_RELATION3 | STRING | 255 |
| NUM_RELATION4 | STRING | 255 |

### `ds_Constat_dtl_C04` (15 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 255 |
| CD_CODE | STRING | 255 |
| NM_CODE | STRING | 255 |
| NM_REMARK | STRING | 255 |
| NO_SORT | STRING | 255 |
| STR_RELATION1 | STRING | 255 |
| STR_RELATION2 | STRING | 255 |
| STR_RELATION3 | STRING | 255 |
| STR_RELATION4 | STRING | 255 |
| STR_RELATION5 | STRING | 255 |
| STR_RELATION6 | STRING | 255 |
| NUM_RELATION1 | STRING | 255 |
| NUM_RELATION2 | STRING | 255 |
| NUM_RELATION3 | STRING | 255 |
| NUM_RELATION4 | STRING | 255 |

### `ds_Constat_dtl_C05` (15 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 255 |
| CD_CODE | STRING | 255 |
| NM_CODE | STRING | 255 |
| NM_REMARK | STRING | 255 |
| NO_SORT | STRING | 255 |
| STR_RELATION1 | STRING | 255 |
| STR_RELATION2 | STRING | 255 |
| STR_RELATION3 | STRING | 255 |
| STR_RELATION4 | STRING | 255 |
| STR_RELATION5 | STRING | 255 |
| STR_RELATION6 | STRING | 255 |
| NUM_RELATION1 | STRING | 255 |
| NUM_RELATION2 | STRING | 255 |
| NUM_RELATION3 | STRING | 255 |
| NUM_RELATION4 | STRING | 255 |

### `ds_Constat_dtl_C07` (15 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 255 |
| CD_CODE | STRING | 255 |
| NM_CODE | STRING | 255 |
| NM_REMARK | STRING | 255 |
| NO_SORT | STRING | 255 |
| STR_RELATION1 | STRING | 255 |
| STR_RELATION2 | STRING | 255 |
| STR_RELATION3 | STRING | 255 |
| STR_RELATION4 | STRING | 255 |
| STR_RELATION5 | STRING | 255 |
| STR_RELATION6 | STRING | 255 |
| NUM_RELATION1 | STRING | 255 |
| NUM_RELATION2 | STRING | 255 |
| NUM_RELATION3 | STRING | 255 |
| NUM_RELATION4 | STRING | 255 |

### `ds_Constat_dtl_C08` (15 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 255 |
| CD_CODE | STRING | 255 |
| NM_CODE | STRING | 255 |
| NM_REMARK | STRING | 255 |
| NO_SORT | STRING | 255 |
| STR_RELATION1 | STRING | 255 |
| STR_RELATION2 | STRING | 255 |
| STR_RELATION3 | STRING | 255 |
| STR_RELATION4 | STRING | 255 |
| STR_RELATION5 | STRING | 255 |
| STR_RELATION6 | STRING | 255 |
| NUM_RELATION1 | STRING | 255 |
| NUM_RELATION2 | STRING | 255 |
| NUM_RELATION3 | STRING | 255 |
| NUM_RELATION4 | STRING | 255 |

### `ds_addMan` (9 cols)

| Column | Type | Size |
|---|---|---|
| 계약코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 공유구분 | STRING | 256 |
| 공유율 | STRING | 256 |
| 비고 | STRING | 256 |
| 등록자 | STRING | 256 |
| 제휴사 | STRING | 256 |

### `ds_addMan01` (10 cols)

| Column | Type | Size |
|---|---|---|
| 계약코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 공유구분 | STRING | 256 |
| 공유율 | STRING | 256 |
| 비고 | STRING | 256 |
| 등록자 | STRING | 256 |
| 제휴사 | STRING | 256 |

### `ds_addMan_gbn` (15 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 255 |
| CD_CODE | STRING | 255 |
| NM_CODE | STRING | 255 |
| NM_REMARK | STRING | 255 |
| NO_SORT | STRING | 255 |
| STR_RELATION1 | STRING | 255 |
| STR_RELATION2 | STRING | 255 |
| STR_RELATION3 | STRING | 255 |
| STR_RELATION4 | STRING | 255 |
| STR_RELATION5 | STRING | 255 |
| STR_RELATION6 | STRING | 255 |
| NUM_RELATION1 | STRING | 255 |
| NUM_RELATION2 | STRING | 255 |
| NUM_RELATION3 | STRING | 255 |
| NUM_RELATION4 | STRING | 255 |

### `ds_addMan_gbn01` (2 cols)

| Column | Type | Size |
|---|---|---|
| 대표명칭 | STRING | 256 |
| 상세명칭 | STRING | 256 |

### `ds_conAll` (98 cols)

| Column | Type | Size |
|---|---|---|
| 계약코드 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 수금사원명 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 제휴사 | STRING | 256 |
| 보종코드 | STRING | 256 |
| 보종상세 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 상품코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 구분 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 납입보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 만기일자 | STRING | 256 |
| 보험만기 | STRING | 256 |
| 보험만기구분 | STRING | 256 |
| 초회납일 | STRING | 256 |
| 이체일자 | STRING | 256 |
| 수금방법 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 납입구분 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 계약자 | STRING | 256 |
| 계약자구분 | STRING | 256 |
| 계약자주민번호 | STRING | 256 |
| 계약자휴대폰 | STRING | 256 |
| 계약자전화번호 | STRING | 256 |
| 계약자우편번호 | STRING | 256 |
| 계약자집주소 | STRING | 256 |
| 계약자집상세주소 | STRING | 256 |
| 계약자이메일 | STRING | 256 |
| 계약자우편물수령 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 피보험자구분 | STRING | 256 |
| 피보험자주민번호 | STRING | 256 |
| 피보험자휴대폰 | STRING | 256 |
| 피보험자전화번호 | STRING | 256 |
| 피보험자우편번호 | STRING | 256 |
| 피보험자집주소 | STRING | 256 |
| 피보험자집상세주소 | STRING | 256 |
| 피보험자이메일 | STRING | 256 |
| 피보험자우편물수령 | STRING | 256 |
| 사업자등록번호 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 등록자 | STRING | 256 |
| 지역 | STRING | 256 |
| 비고 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 본인가족여부 | STRING | 256 |
| 부활일자 | STRING | 256 |
| 개시일자 | STRING | 256 |
| 자동차번호 | STRING | 256 |
| 차량명 | STRING | 256 |
| 차량종류 | STRING | 256 |
| 차량년식 | STRING | 256 |
| 차량가액 | STRING | 256 |
| 자동차_납입방법 | STRING | 256 |
| 자동차_납입회차 | STRING | 256 |
| 초회보험료 | STRING | 256 |
| 차회보험료 | STRING | 256 |
| 차회분납일 | STRING | 256 |
| 납입최고일 | STRING | 256 |
| 보종1 | STRING | 256 |
| 보종2 | STRING | 256 |
| 차량용도 | STRING | 256 |
| 계약경로 | STRING | 256 |
| 특약1 | STRING | 256 |
| 특약2 | STRING | 256 |
| 등급 | STRING | 256 |
| 자동차_비고 | STRING | 256 |
| 최종납입일자 | STRING | 256 |
| 최종납입월도 | STRING | 256 |
| 상태변경일자 | STRING | 256 |
| 실납입금액 | STRING | 256 |
| 계약상세상태 | STRING | 256 |
| 이관계약 | STRING | 256 |
| 효율성적 | STRING | 256 |
| 대표상품명 | STRING | 256 |
| 종피보험자 | STRING | 256 |
| 종피보험자구분 | STRING | 256 |
| 종피보험자생년월일 | STRING | 256 |
| 종피보험자휴대전화 | STRING | 256 |
| 종피보험자우편번호 | STRING | 256 |
| 종피보험자집주소 | STRING | 256 |
| 종피보험자집상세주소 | STRING | 256 |
| 세제적격 | STRING | 256 |
| 수정자 | STRING | 256 |
| 환산보험료2차 | STRING | 256 |
| 환산보험료3차 | STRING | 256 |
| DB계약적용여부 | STRING | 1 |
| 보험사코드 | STRING | 256 |
| 수정일자 | STRING | 256 |

### `ds_conAll01` (88 cols)

| Column | Type | Size |
|---|---|---|
| 계약코드 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 수금사원명 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 제휴사 | STRING | 256 |
| 보종코드 | STRING | 256 |
| 보종상세 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 상품코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 구분 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 납입보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 만기일자 | STRING | 256 |
| 보험만기 | STRING | 256 |
| 보험만기구분 | STRING | 256 |
| 초회납일 | STRING | 256 |
| 이체일자 | STRING | 256 |
| 수금방법 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 납입구분 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 계약자 | STRING | 256 |
| 계약자구분 | STRING | 256 |
| 계약자주민번호 | STRING | 256 |
| 계약자휴대폰 | STRING | 256 |
| 계약자전화번호 | STRING | 256 |
| 계약자우편번호 | STRING | 256 |
| 계약자집주소 | STRING | 256 |
| 계약자집상세주소 | STRING | 256 |
| 계약자이메일 | STRING | 256 |
| 계약자우편물수령 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 피보험자구분 | STRING | 256 |
| 피보험자주민번호 | STRING | 256 |
| 피보험자휴대폰 | STRING | 256 |
| 피보험자전화번호 | STRING | 256 |
| 피보험자우편번호 | STRING | 256 |
| 피보험자집주소 | STRING | 256 |
| 피보험자집상세주소 | STRING | 256 |
| 피보험자이메일 | STRING | 256 |
| 피보험자우편물수령 | STRING | 256 |
| 사업자등록번호 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 등록자 | STRING | 256 |
| 지역 | STRING | 256 |
| 비고 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 본인가족여부 | STRING | 256 |
| 부활일자 | STRING | 256 |
| 개시일자 | STRING | 256 |
| 자동차번호 | STRING | 256 |
| 차량명 | STRING | 256 |
| 차량종류 | STRING | 256 |
| 차량년식 | STRING | 256 |
| 차량가액 | STRING | 256 |
| 자동차_납입방법 | STRING | 256 |
| 자동차_납입회차 | STRING | 256 |
| 초회보험료 | STRING | 256 |
| 차회보험료 | STRING | 256 |
| 차회분납일 | STRING | 256 |
| 납입최고일 | STRING | 256 |
| 보종1 | STRING | 256 |
| 보종2 | STRING | 256 |
| 차량용도 | STRING | 256 |
| 계약경로 | STRING | 256 |
| 특약1 | STRING | 256 |
| 특약2 | STRING | 256 |
| 등급 | STRING | 256 |
| 자동차_비고 | STRING | 256 |
| 최종납입일자 | STRING | 256 |
| 최종납입월도 | STRING | 256 |
| 상태변경일자 | STRING | 256 |
| 실납입금액 | STRING | 256 |
| 계약상세상태 | STRING | 256 |
| 이관계약 | STRING | 256 |
| 효율성적 | STRING | 256 |
| 대표상품명 | STRING | 256 |
| 수정자 | STRING | 256 |
| DB계약적용여부 | STRING | 1 |
| 보험사코드 | STRING | 256 |
| 수정일자 | STRING | 256 |

### `ds_conAll02` (103 cols)

| Column | Type | Size |
|---|---|---|
| 계약코드 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 수금사원명 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 제휴사 | STRING | 256 |
| 보종코드 | STRING | 256 |
| 보종상세 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 상품코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 구분 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 납입보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 만기일자 | STRING | 256 |
| 보험만기 | STRING | 256 |
| 보험만기구분 | STRING | 256 |
| 초회납일 | STRING | 256 |
| 이체일자 | STRING | 256 |
| 수금방법 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 납입구분 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 계약자 | STRING | 256 |
| 계약자구분 | STRING | 256 |
| 계약자주민번호 | STRING | 256 |
| 계약자휴대폰 | STRING | 256 |
| 계약자전화번호 | STRING | 256 |
| 계약자우편번호 | STRING | 256 |
| 계약자집주소 | STRING | 256 |
| 계약자집상세주소 | STRING | 256 |
| 계약자이메일 | STRING | 256 |
| 계약자우편물수령 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 피보험자구분 | STRING | 256 |
| 피보험자주민번호 | STRING | 256 |
| 피보험자휴대폰 | STRING | 256 |
| 피보험자전화번호 | STRING | 256 |
| 피보험자우편번호 | STRING | 256 |
| 피보험자집주소 | STRING | 256 |
| 피보험자집상세주소 | STRING | 256 |
| 피보험자이메일 | STRING | 256 |
| 피보험자우편물수령 | STRING | 256 |
| 사업자등록번호 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 등록자 | STRING | 256 |
| 지역 | STRING | 256 |
| 비고 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 본인가족여부 | STRING | 256 |
| 부활일자 | STRING | 256 |
| 개시일자 | STRING | 256 |
| 자동차번호 | STRING | 256 |
| 차량명 | STRING | 256 |
| 차량종류 | STRING | 256 |
| 차량년식 | STRING | 256 |
| 차량가액 | STRING | 256 |
| 자동차_납입방법 | STRING | 256 |
| 자동차_납입회차 | STRING | 256 |
| 초회보험료 | STRING | 256 |
| 차회보험료 | STRING | 256 |
| 차회분납일 | STRING | 256 |
| 납입최고일 | STRING | 256 |
| 보종1 | STRING | 256 |
| 보종2 | STRING | 256 |
| 차량용도 | STRING | 256 |
| 계약경로 | STRING | 256 |
| 특약1 | STRING | 256 |
| 특약2 | STRING | 256 |
| 등급 | STRING | 256 |
| 자동차_비고 | STRING | 256 |
| 최종납입일자 | STRING | 256 |
| 최종납입월도 | STRING | 256 |
| 상태변경일자 | STRING | 256 |
| 실납입금액 | STRING | 256 |
| 계약상세상태 | STRING | 256 |
| 이관계약 | STRING | 256 |
| 효율성적 | STRING | 256 |
| 대표상품명 | STRING | 256 |
| 대인1 | STRING | 256 |
| 대인2 | STRING | 256 |
| 대인2금액 | STRING | 256 |
| 대물 | STRING | 256 |
| 대물금액 | STRING | 256 |
| 자손 | STRING | 256 |
| 자손금액 | STRING | 256 |
| 무보 | STRING | 256 |
| 무보금액 | STRING | 256 |
| 자차 | STRING | 256 |
| 자차금액 | STRING | 256 |
| 배기량 | STRING | 256 |
| 최초등록일 | STRING | 256 |
| 검사일자 | STRING | 256 |
| 부속품명 | STRING | 256 |
| 부품가격 | STRING | 256 |
| 차량대체 | STRING | 256 |
| 수정자 | STRING | 256 |
| DB계약적용여부 | STRING | 1 |

### `ds_conDelInput` (3 cols)

| Column | Type | Size |
|---|---|---|
| 계약코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |

### `ds_conList` (46 cols)

| Column | Type | Size |
|---|---|---|
| 계약코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 수금사원명 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 상품명 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 납입보험료 | FLOAT | 256 |
| 환산보험료 | FLOAT | 256 |
| 조정환산액 | FLOAT | 256 |
| 환산P | STRING | 256 |
| 납입방법 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 만기일자 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 계약상태명 | STRING | 256 |
| 수납상태 | STRING | 256 |
| 계약자 | STRING | 256 |
| 계약자주민번호 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 피보험자주민번호 | STRING | 256 |
| 계약사원코드 | STRING | 256 |
| 조직명 | STRING | 256 |
| GA_조직명 | STRING | 256 |
| 경과회차 | STRING | 256 |
| 연체회차 | STRING | 256 |
| 이체일자 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 지역 | STRING | 256 |
| 계약자구분 | STRING | 256 |
| 자동차번호 | STRING | 256 |
| 최종납입일자 | STRING | 256 |
| 계약등록구분 | STRING | 256 |
| 최종납입월도 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 대표상품명 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 세제적격 | STRING | 256 |
| 계약상세상태 | STRING | 256 |
| 상태변경일자 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보종코드 | STRING | 256 |
| 보종상세 | STRING | 256 |
| 피보험자구분 | STRING | 256 |

### `ds_conList_csv` (46 cols)

| Column | Type | Size |
|---|---|---|
| 계약코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 수금사원명 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 상품명 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 납입보험료 | FLOAT | 256 |
| 환산보험료 | FLOAT | 256 |
| 조정환산액 | FLOAT | 256 |
| 환산P | STRING | 256 |
| 납입방법 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 만기일자 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 계약상태명 | STRING | 256 |
| 수납상태 | STRING | 256 |
| 계약자 | STRING | 256 |
| 계약자주민번호 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 피보험자주민번호 | STRING | 256 |
| 계약사원코드 | STRING | 256 |
| 조직명 | STRING | 256 |
| GA_조직명 | STRING | 256 |
| 경과회차 | STRING | 256 |
| 연체회차 | STRING | 256 |
| 이체일자 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 지역 | STRING | 256 |
| 계약자구분 | STRING | 256 |
| 자동차번호 | STRING | 256 |
| 최종납입일자 | STRING | 256 |
| 계약등록구분 | STRING | 256 |
| 최종납입월도 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 대표상품명 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 세제적격 | STRING | 256 |
| 계약상세상태 | STRING | 256 |
| 상태변경일자 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보종코드 | STRING | 256 |
| 보종상세 | STRING | 256 |
| 피보험자구분 | STRING | 256 |

### `ds_deposit_his` (10 cols)

| Column | Type | Size |
|---|---|---|
| 수납일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 보험사 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 납입월도 | STRING | 256 |
| 납입일자 | STRING | 256 |
| 보험료 | STRING | 256 |
| 구분 | STRING | 256 |
| 수납번호 | STRING | 256 |

### `ds_deposit_his00` (10 cols)

| Column | Type | Size |
|---|---|---|
| 수납일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 보험사 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 납입월도 | STRING | 256 |
| 납입일자 | STRING | 256 |
| 보험료 | STRING | 256 |
| 구분 | STRING | 256 |
| 수납번호 | STRING | 256 |

### `ds_gds_UserInfo` (13 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 100 |
| 사원명 | STRING | 100 |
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

### `ds_goods_gbn` (15 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 10 |
| CD_CODE | STRING | 10 |
| NM_CODE | STRING | 40 |
| NM_REMARK | STRING | 200 |
| NO_SORT | INT | 11 |
| STR_RELATION1 | STRING | 60 |
| STR_RELATION2 | STRING | 60 |
| STR_RELATION3 | STRING | 60 |
| STR_RELATION4 | STRING | 60 |
| STR_RELATION5 | STRING | 60 |
| STR_RELATION6 | STRING | 60 |
| NUM_RELATION1 | BIGDECIMAL | 20 |
| NUM_RELATION2 | BIGDECIMAL | 20 |
| NUM_RELATION3 | BIGDECIMAL | 20 |
| NUM_RELATION4 | BIGDECIMAL | 20 |

### `ds_goods_gbn00` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_input` (12 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 조회값 | STRING | 256 |
| 조회구분 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 계약등록구분 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 점포코드 | STRING | 256 |

### `ds_input_conState` (9 cols)

| Column | Type | Size |
|---|---|---|
| 계약코드 | STRING | 256 |
| 제휴사 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 변경구분 | STRING | 256 |
| 비고 | STRING | 256 |
| 계약상세상태 | STRING | 256 |

### `ds_insureCode` (3 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 255 |
| CD_CODE | STRING | 255 |
| NM_CODE | STRING | 255 |

### `ds_insureCode00` (3 cols)

| Column | Type | Size |
|---|---|---|
| 결과1 | STRING | 256 |
| 결과2 | STRING | 256 |
| 결과3 | STRING | 256 |

### `ds_insureCode01` (4 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 10 |
| CD_CODE | STRING | 10 |
| NM_CODE | STRING | 40 |
| STR_RELATION2 | STRING | 60 |

### `ds_insureCode02` (3 cols)

| Column | Type | Size |
|---|---|---|
| 결과1 | STRING | 256 |
| 결과2 | STRING | 256 |
| 결과3 | STRING | 256 |

### `ds_insureKind` (15 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 255 |
| CD_CODE | STRING | 255 |
| NM_CODE | STRING | 255 |
| NM_REMARK | STRING | 255 |
| NO_SORT | STRING | 255 |
| STR_RELATION1 | STRING | 255 |
| STR_RELATION2 | STRING | 255 |
| STR_RELATION3 | STRING | 255 |
| STR_RELATION4 | STRING | 255 |
| STR_RELATION5 | STRING | 255 |
| STR_RELATION6 | STRING | 255 |
| NUM_RELATION1 | STRING | 255 |
| NUM_RELATION2 | STRING | 255 |
| NUM_RELATION3 | STRING | 255 |
| NUM_RELATION4 | STRING | 255 |

### `ds_payList` (6 cols)

| Column | Type | Size |
|---|---|---|
| NO | STRING | 20 |
| 최종월도 | STRING | 6 |
| 납입회차 | BIGDECIMAL | 11 |
| 납입보험료 | STRING | 20 |
| 영수일자 | STRING | 8 |
| 수금방법 | STRING | 10 |

### `ds_payList01` (6 cols)

| Column | Type | Size |
|---|---|---|
| NO | STRING | 20 |
| 최종월도 | STRING | 6 |
| 납입회차 | BIGDECIMAL | 11 |
| 납입보험료 | STRING | 20 |
| 영수일자 | STRING | 8 |
| 수금방법 | STRING | 10 |

### `ds_sawonInfo` (9 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책명 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 조직도 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |

### `innerdataset` (56 cols)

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
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (121)
- `stc_insureNum21`: 계약자관계
- `stc_insureNum22`: 지 역
- `stc_insureNum23`: 이관계약
- `stc_insureNum16`: 계약상태
- `stc_insureNum17`: 최종납월
- `stc_insureNum18`: 최종납일
- `stc_insureNum11`: 효율성적
- `stc_insureNum12`: 실납입금액
- `stc_insureNum13`: 납입방법
- `stc_insureNum03`: 증권번호
- `Static10`:   ~
- `Static09`: 일
- `Static22`: 회차
- `Static32`: 공유사원
- `Static43`: 수납이력 (본사관리)
- `stc_insureNum`: 모집사원
- `stc_insureNum00`: 수금사원
- `stc_14`: 6
- `stc_01`: 6
- `stc_insureNum01`: 상품명
- `stc_insureNum04`: 계약일자
- `stc_insureNum05`: 보험기간
- `stc_insureNum06`: 환산2차
- `stc_insureNum07`: 환산1차
- `stc_insureNum08`: 보험료(월)
- `stc_insureNum09`: 환산3차
- `stc_insureNum10`: 수금방법
- `stc_insureNum14`: 납입기간
- `stc_insureNum15`: 초회납일
- `stc_insureNum19`: DB계약적용
- `stc_insureNum24`: 부활일자
- `stc_insureNum25`: 비고
- `stc_insureNum26`: 최종수정자
- `stc_12`: 8
- `stc_insureNum02`: 계약자
- `stc_insureNum20`: 생년월일
- `stc_insureNum27`: 주소
- `stc_insureNum31`: 주소
- `stc_insureNum32`: 생년월일
- `stc_insureNum33`: 피보험자
- _... and 81 more_

### Input Controls (160)
- **Edit** (69): Edit04, custNam, addr001, custCode, custNam00, addr002, Edit08, strConNum, Edit10, edt_period, itemCode, org_strConNum, pay_cnt, Edit00, Edit01, itemCode01, addr00, Edit02, Edit03, Edit05, Edit06, addr04, addr03, sawonCode, sawonCode2, find_sawonCode, conNum, Edit09, sawonName, sawonName2, Edit11, E
- **Combo** (35): conManGbn, conManGbn00, Combo20, Combo19, Combo21, cmbSujum, cmbConStat, Combo09, cmbRef, Combo12, Combo00, Combo02, itemgbn, Combo17, itemBCode, cbo_Tax, conManGbn, conManGbn00, Combo21, cmbSujum, cmbConStat, Combo09, cmbRef, Combo12, Combo02, itemgbn, itemBCode, Combo17, conManGbn00, cmbFnd, cb_st
- **Radio** (3): Radio00, rdoInsuType, Radio02
- **CheckBox** (9): chk_conNcus, CheckBox00, chk_state, chk_conNcus, CheckBox00, chk_state, chk_conNcus, CheckBox00, chkNewCon
- **MaskEdit** (32): addrCode001, MaskEdit05, conJuminNo, MaskEdit08, addrCode002, conJuminNo00, strDate2, MaskEdit03, msk_yymm, msk_ymd, MaskEdit04, MaskEdit00, addrCode00, MaskEdit02, MaskEdit06, MaskEdit07, MaskEdit01, addrCode001, MaskEdit05, conJuminNo, MaskEdit08, addrCode002, conJuminNo00, MaskEdit07, strDate2, M
- **Calendar** (12): strDate3, strDate1, edate, chgdate, start_date, strDate00, strDate3, strDate1, edate, chgdate, start_date, strDate00

### Combo/Radio Options
- **conManGbn** (Combo): 내국인=내국인 | 외국인=외국인 | 사업자=사업자 | 내국인=내국인 | 외국인=외국인 | 사업자=사업자
- **conManGbn00** (Combo): 내국인=내국인 | 외국인=외국인 | 사업자=사업자 | 내국인=내국인 | 외국인=외국인 | 사업자=사업자 | 내국인=내국인 | 외국인=외국인 | 사업자=사업자
- **Combo20** (Combo): 년납=년납 | 세납=세납
- **Combo19** (Combo): 년만기=년만기 | 세만기=세만기 | 종신=종신
- **Combo21** (Combo): 월납=월납 | 2개월납=2개월납 | 3개월납=3개월납 | 6개월납=6개월납 | 년납=년납 | 일시납=일시납 | 분납=분납(자동차) | 일시납=일시납 | 2회납=2회납 | 4회납=4회납 | 12회납=12회납 | 24회납=24회납 | 36회납=36회납
- **cmbSujum** (Combo): 자동이체=자동이체 | 카드=카드 | 지로=지로 | 방문수금=방문수금 | 자동이체=자동이체 | 카드=카드 | 지로=지로 | 방문수금=방문수금
- **cmbRef** (Combo): 일반=일반 | 본인=본인 | 가족=가족 | 일반=일반 | 본인=본인 | 가족=가족
- **Combo12** (Combo): -- 선택 -- | 외부이관=외부이관 | 내부이관=내부이관 | -- 선택 -- | 외부이관=외부이관 | 내부이관=내부이관
- **Combo00** (Combo): 자택=자택 | 직장=직장
- **Combo02** (Combo): -- 선택 -- | T=적용 | F=미적용 | -- 선택 -- | T=적용 | F=미적용
- **cbo_Tax** (Combo): Y=Y | N=N
- **itemgbn** (Combo): 일반=일반 | 단체=단체
- **cmbFnd** (Combo): - 전체 - | 10=증권번호 | 20=계약자명 | 25=수금사원코드 | 30=수금사원명 | 32=모집사원코드 | 35=모집사원명 | 50=피보험자명 | 60=생년월일 | 70=휴대폰
- **cb_status** (Combo): 전체 | 정상=정상 | 실효=실효 | 해지=해지 | 해약=해약 | 반송=반송 | 청약철회=청약철회
- **chkMonth** (Combo): - 전체 - | 월납=월납 | 년납=년납 | 일시납=일시납 | 3개월납=3개월납 | 6개월납=6개월납
- **Combo01** (Combo): Y=Y | N=N
- **Radio00** (Radio): 생보=생보 | 손보=손보
- **rdoInsuType** (Radio): 전체 | 장기=장기 | 일반=일반
- **Radio02** (Radio): 전체 | L=생보 | N=손보

### UI ↔ Dataset Bindings (211)
- `Tab00.tabpage2.Combo17.value` ↔ `ds_conAll01.제휴사`
- `Tab00.tabpage2.itemNam.value` ↔ `ds_conAll01.상품명`
- `Tab00.tabpage2.itemBCode.value` ↔ `ds_conAll01.보종코드`
- `Tab00.tabpage2.itemgbn.value` ↔ `ds_conAll01.보종상세`
- `div_search.conJuminNo01.value` ↔ `ds_conAll.계약자주민번호`
- `div_search.sawonName00.value` ↔ `ds_conAll.모집사원명`
- `Tab00.tabpage1.itemCode00.value` ↔ `ds_conAll.대표상품명`
- `Tab00.tabpage3.reDate00.value` ↔ `ds_conAll02.차회분납일`
- `Div01.div_sawon.div_sawonM.sawonNum.value` ↔ `ds_sawonMain.사원코드`
- `Div01.div_sawon.div_sawonM.sawonNum.value` ↔ `ds_sawonMain.사원코드`
- `Tab00.tabpage3.MaskEdit00.value` ↔ `ds_conAll02.차량가액`
- `Tab00.tabpage3.Combo04.value` ↔ `ds_conAll02.특약1`
- `Tab00.tabpage3.Combo07.value` ↔ `ds_conAll02.특약2`
- `Tab00.tabpage3.Combo08.value` ↔ `ds_conAll02.차량용도`
- `Tab00.tabpage3.Combo02.value` ↔ `ds_conAll02.차량종류`
- `Tab00.tabpage3.Edit06.value` ↔ `ds_conAll02.차량년식`
- `Tab00.tabpage3.Combo11.value` ↔ `ds_conAll02.계약경로`
- `Tab00.tabpage1.Edit04.value` ↔ `ds_conAll.계약자전화번호`
- `Tab00.tabpage1.conManGbn.value` ↔ `ds_conAll.계약자구분`
- `Tab00.tabpage1.custNam.value` ↔ `ds_conAll.계약자`
- `Tab00.tabpage1.addrCode001.value` ↔ `ds_conAll.계약자우편번호`
- `Tab00.tabpage1.addr001.value` ↔ `ds_conAll.계약자집주소`
- `Tab00.tabpage1.MaskEdit05.value` ↔ `ds_conAll.계약자휴대폰`
- `Tab00.tabpage1.conJuminNo.value` ↔ `ds_conAll.계약자주민번호`
- `Tab00.tabpage1.conManGbn00.value` ↔ `ds_conAll.피보험자구분`
- `Tab00.tabpage1.custNam00.value` ↔ `ds_conAll.피보험자`
- `Tab00.tabpage1.MaskEdit08.value` ↔ `ds_conAll.피보험자휴대폰`
- `Tab00.tabpage1.addrCode002.value` ↔ `ds_conAll.피보험자우편번호`
- `Tab00.tabpage1.addr002.value` ↔ `ds_conAll.피보험자집주소`
- `Tab00.tabpage1.Edit08.value` ↔ `ds_conAll.피보험자전화번호`
- _... and 181 more_

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 보험사명 |  |
| 1 | 사원코드 | 보험사명 |  |
| 1 | 사원명 | 보험사명 |  |
| 1 | 보험사 | 보험사명 |  |
| 2 | 사원명 | 증권번호 |  |
| 2 | 사원명 | 증권번호 |  |
| 2 | 직책명 | 증권번호 |  |
| 2 | 증권번호 | 증권번호 |  |
| 3 | 공유구분 | 계약자 |  |
| 3 | 공유구분 | 계약자 |  |
| 3 | 주민번호 | 계약자 |  |
| 3 | 계약자명 | 계약자 |  |
| 4 | 공유율 | 납입보험료 |  |
| 4 | 공유율 | 납입보험료 |  |
| 4 | 조직도 | 납입보험료 |  |
| 4 | 납입보험료 | 납입보험료 |  |
| 5 | 원수사환산P | 환산보험료 |  |
| 6 | 환산P | 환산P |  |
| 7 | 조정성적 | 조정환산액 |  |
| 8 | 상품종류 | 상품종류 |  |
| 9 | 계약구분 | 계약구분 |  |
| 10 | 계약상태 | 계약상태명 |  |
| 11 | 계약상세 | 계약상세상태 |  |
| 12 | 수납상태 | 수납상태 |  |
| 13 | 수금사원 | 수금사원명 |  |
| 14 | 계약사원 | 모집사원명 |  |
| 15 | 이체일 | 이체일자 |  |
| 16 | 납입회차 | 납입회차 |  |
| 17 | 최종납일 | 최종납입일자 |  |
| 18 | 최종월도 | 최종납입월도 |  |
| 19 | 보험사 | 보험사명 |  |
| 20 | 상품명 | 상품명 |  |
| 21 | 피보험자 | 피보험자 |  |
| 22 | 수납등록 | 계약등록구분 |  |
| 23 | 납기 | 납입기간 |  |
| 24 | 세제적격 | 세제적격 |  |
|  | 증권번호 | 계약일자 |  |
|  | 증권번호 | 계약일자 |  |
|  | 사원코드 | 계약일자 |  |
|  | 계약일자 | 계약일자 |  |

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 최종월도 | 최종월도 | yyyy-MM |
| 1 | 최종월도 | 최종월도 | yyyy-MM |
| 2 | 납입보험료 | 납입보험료 |  |
| 2 | 납입보험료 | 납입보험료 |  |
| 3 | 영수일자 | 영수일자 |  |
| 3 | 영수일자 | 영수일자 |  |
| 4 | 수금방법 | 수금방법 |  |
| 4 | 수금방법 | 수금방법 |  |
|  | 납입회차 | 납입회차 |  |
|  | 납입회차 | 납입회차 |  |

### Buttons (33)
- `btn_new`: **신규** → `btn_new_onclick`
- `btn_save`: **저장** → `btn_save_onclick`
- `btn_delete`: **삭제** → `Tab00_tabpage1_btn_delete_onclick`
- `Button01`: **변경저장** → `Tab00_tabpage1_Button01_onclick`
- `btn_sunap`: **사업단 수납관리** → `Tab00_tabpage1_btn_sunap_onclick`
- `Button07`: **종피보험자 추가** → `Tab00_tabpage1_Button07_onclick`
- `btn_sunap00`: **수금이관** → `Tab00_tabpage1_btn_sunap_onclick`
- `btn_save00`: **저장** → `fnc_addMan`
- `btn_delete00`: **삭제** → `Tab00_tabpage1_btn_delete00_onclick`
- `addMan_new`: **추가** → `Tab00_tabpage1_addMan_new_onclick`
- `btn_baeseo`: ** 배서** → `Tab00_tabpage1_btn_baeseo_onclick`
- `btn_depositPop`: **새창으로 보기** → `fn_btn_depositPop_onclick`
- `btn_new`: **신규** → `Tab00_tabpage2_btn_new_onclick`
- `btn_save`: **저장** → `Tab00_tabpage2_btn_save_onclick`
- `btn_delete`: **삭제** → `Tab00_tabpage2_btn_delete_onclick`
- `Button01`: **변경저장** → `Tab00_tabpage2_Button01_onclick`
- `btn_sunap`: **사업단 수납관리** → `Tab00_tabpage2_btn_sunap_onclick`
- `btn_baeseo`: ** 배서** → `Tab00_tabpage2_btn_baeseo_onclick`
- `btn_sunap00`: **수금이관** → `Tab00_tabpage1_btn_sunap_onclick`
- `btn_save00`: **저장** → `fnc_addMan2`
- `btn_delete00`: **삭제** → `Tab00_tabpage2_btn_delete00_onclick`
- `addMan_new`: **추가** → `Tab00_tabpage2_addMan_new_onclick`
- `btn_depositPop2`: **새창으로 보기** → `fn_btn_depositPop_onclick`
- `Button00`: **숨기기** → `Div00_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- _... and 8 more_

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (50)

- **[business]** `trId == "save00"` → 계약내용이 성공적으로 저장되었습니다 !
- **[business]** `trId == "del"` → 삭제 완료!!!
- **[business]** `trId == "save01"` → 저장 완료!!!
- **[business]** `trId == "save0101"` → 저장 완료!!!
- **[business]** `trId == "change_constat"` → 계약상태변경, 저장 완료!!!
- **[business]** `sConNum == TestVar` → 이미 등록되어 있는 증권번호 입니다 !
- **[business]** `sConNum == TestVar` → 이미 등록되어 있는 증권번호 입니다 !
- **[business]** `RtnMagam == "N"` → 해당월은 이미 계약마감이 되었습니다 !
- **[business]** `gv_NewCon == 'Y'` → 계약사원코드가 없습니다! 사원 조회후 등록하세요
- **[business]** `gv_NewCon == 'Y'` → 수금사원코드가 없습니다! 사원 조회후 등록하세요
- **[required]** `comSys.transNullToEmpty(Tab00.tabpage1.custNam.value) == ""` → 계약자명을 넣으세요 !
- **[required]** `comSys.transNullToEmpty(Tab00.tabpage1.strConNum.value) == ""` → 증권번호를 넣으세요 !
- **[business]** `strSNO.substr(0,1) == "0"` → 증권번호 앞자리 '0'을 제거해 주세요 !
- **[required]** `comSys.transNullToEmpty(Tab00.tabpage1.itemNam.value) == ""` → 상품명을 선택하세요 !
- **[business]** `Tab00.tabpage1.Combo17.index ==-1` → 제휴보험사를 선택하세요 !
- **[business]** `ds_conAll.getColumn(0, '제휴사') == 'ISR111'` → (구)신한생명 계약정보는 저장 불가합니다.
- **[business]** `Tab00.tabpage1.itemgbn.index == -1` → 상품종류를 선택하세요
- **[business]** `Tab00.tabpage1.Edit10.text == ''` → [년납]일때는 기간을 정확히 넣으세요 !
- **[business]** `(Tab00.tabpage1.Combo19.index != 2) && Tab00.tabpage1.edt_period.text == ''` → [년납,종신(X)]일때는 기간을 정확히 넣으세요 !
- **[business]** `gv_NewCon1 == 'Y'` → 계약사원코드가 없습니다! 사원 조회후 등록하세요
- **[business]** `gv_NewCon1 == 'Y'` → 수금사원코드가 없습니다! 사원 조회후 등록하세요
- **[business]** `Tab00.tabpage2.custNam.text ==''` → 계약자명을 넣으세요 !
- **[business]** `Tab00.tabpage2.strConNum.text ==''` → 증권번호를 넣으세요 !
- **[business]** `Tab00.tabpage2.itemNam.text ==''` → 상품명을 선택하세요 !
- **[business]** `Tab00.tabpage2.Combo17.index ==-1` → 제휴보험사를 선택하세요 !
- **[business]** `Tab00.tabpage2.itemgbn.index == -1` → 상품종류를 선택하세요
- **[business]** `strConNum =='' \|\| strConNum =='undefined'` → 계약을 먼저 선택하세요 !
- **[required]** `comSys.transNullToEmpty(ds_addMan.getColumn(i,"공유율")) == ""` → 공유율을 입력해주세요.
- **[range]** `numYul > 100` → 공유율이 100 이 넘습니다. 다시 입력하세요. !
- **[business]** `Tab00.tabpage1.conNum.value == '' \|\| Tab00.tabpage1.conNum.value=='0'` → 계약내용을 먼저 저장하신후, 계약사원을 추가하세요. !
- **[required]** `comSys.transNullToEmpty(ds_addMan01.getColumn(i,"공유율")) == ""` → 공유율을 입력해주세요.
- **[range]** `numYul > 100` → 공유율이 100 이 넘습니다. 다시 입력하세요. !
- **[business]** `Tab00.tabpage2.conNum.value == '' \|\| Tab00.tabpage2.conNum.value=='0'` → 계약내용을 먼저 저장하신후, 계약사원을 추가하세요. !
- **[business]** `strConNum == ''` → 계약코드에 문제가 있습니다. 저장실패 !
- **[business]** `strConCode == ''` → 증권번호에 문제가 있습니다. 저장실패 !
- **[business]** `strChgdate == ''` → 계약변경일자를 선택하세요.
- **[business]** `Tab00.tabpage1.Combo17.text == ''` → 보험사 구분을 선택하세요!
- **[business]** `Tab00.tabpage1.Combo17.text == ''` → 보험사를 선택하세요!
- **[required]** `Tab00.tabpage2.strConNum.text == ""` → 증권번호를 먼저 입력하세요 !
- **[required]** `Tab00.tabpage2.conNum.text == ""` → 계약을 먼저 선택 하신후 추가하세요 !
- _... and 10 more_
