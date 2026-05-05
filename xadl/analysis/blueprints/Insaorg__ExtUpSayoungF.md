# Insaorg\ExtUpSayoungF.xfdl

## API Calls (6)

**1. line 206** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_insureCode=ds_output

**2. line 222** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_insureCode00=ds_output

**3. line 1221** — callback: `fn_callback`
- args: `in_var2=2`
- inDatasets: input=ds_conList90:A
- outDatasets: out_ds=output

**4. line 1659** — callback: `fn_callback3`
- args: `in_var2=2`
- inDatasets: input=ds_output_list:A
- outDatasets: out_ds=output

**5. line 1749** — callback: `fn_callback`
- args: `in_var2=2`
- inDatasets: input=ds_conList90:A
- outDatasets: out_ds=output

**6. line 1775** — callback: `fn_callback`
- args: `in_var2=2`
- inDatasets: input=ds_conList90:A
- outDatasets: out_ds=output

## DTOs (Datasets)

### `ds_ErrCode` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_basicCode` (3 cols)

| Column | Type | Size |
|---|---|---|
| 컬럼명 | STRING | 256 |
| 컬럼아이디 | STRING | 256 |
| 테이블명 | STRING | 256 |

### `ds_con` (100 cols)

| Column | Type | Size |
|---|---|---|
| 증권번호 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 납입보험료 | INT | 256 |
| 환산보험료 | INT | 256 |
| 최종납입년월 | STRING | 256 |
| 납입개월수 | STRING | 256 |
| 소멸일자 | STRING | 256 |
| 종납일자 | STRING | 256 |
| 종납횟수 | STRING | 256 |
| 종납회차 | STRING | 256 |
| 반환금액 | STRING | 256 |
| 성과_지사코드 | STRING | 256 |
| 성과_임차여부 | STRING | 256 |
| 성과_임차평가 | STRING | 256 |
| 성과_기본성과율 | STRING | 256 |
| 성과_차감성과율 | STRING | 256 |
| 성과_가삭감율 | STRING | 256 |
| 성과_임차달성율 | STRING | 256 |
| 성과_임차목표 | STRING | 256 |
| 성과_월초 | STRING | 256 |
| 성과_신계약환산 | INT | 256 |
| 성과_정산환산 | INT | 256 |
| 성과_차감환산 | INT | 256 |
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

### `ds_conList` (11 cols)

| Column | Type | Size |
|---|---|---|
| 증권번호 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 납입일자 | STRING | 256 |
| 보험료 | STRING | 256 |
| 상품명 | STRING | 256 |
| 계약자 | STRING | 256 |
| 사용인코드 | STRING | 256 |
| 사용인명 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 수납주기 | STRING | 256 |
| 수납상태 | STRING | 256 |

### `ds_conList00` (22 cols)

| Column | Type | Size |
|---|---|---|
| 계약코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 수금사원명 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 상품명 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 납입보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 조정환산액 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 만기일자 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 계약자 | STRING | 256 |
| 계약자주민번호 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 피보험자주민번호 | STRING | 256 |
| 계약사원코드 | STRING | 256 |
| 조직명 | STRING | 256 |
| 경과회차 | STRING | 256 |
| 연체회차 | STRING | 256 |
| 제휴사 | STRING | 256 |

### `ds_conList01` (22 cols)

| Column | Type | Size |
|---|---|---|
| 계약코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 수금사원명 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 상품명 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 납입보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 조정환산액 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 만기일자 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 계약자 | STRING | 256 |
| 계약자주민번호 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 피보험자주민번호 | STRING | 256 |
| 계약사원코드 | STRING | 256 |
| 조직명 | STRING | 256 |
| 경과회차 | STRING | 256 |
| 연체회차 | STRING | 256 |
| 제휴사 | STRING | 256 |

### `ds_conList90` (20 cols)

| Column | Type | Size |
|---|---|---|
| 작업일자 | STRING | 10 |
| 보험사명 | STRING | 256 |
| 사용인코드 | STRING | 50 |
| 이름 | STRING | 50 |
| 생년월일 | STRING | 10 |
| 주민번호 | STRING | 20 |
| 위촉일자 | STRING | 10 |
| 해촉일자 | STRING | 10 |
| 작업처리상태 | STRING | 10 |
| 작업로그 | STRING | 256 |
| 사원코드 | STRING | 10 |
| 소속명 | STRING | 256 |
| 인사등록여부 | STRING | 10 |
| 재직구분 | STRING | 10 |
| 사업단 | STRING | 256 |
| 본부 | STRING | 256 |
| 지점 | STRING | 256 |
| 팀 | STRING | 256 |
| 위해촉구분 | STRING | 10 |
| 오류코드명 | STRING | 256 |

### `ds_conchk` (3 cols)

| Column | Type | Size |
|---|---|---|
| 전체건수 | STRING | 256 |
| 신규 | STRING | 256 |
| 수정 | STRING | 256 |

### `ds_excel` (91 cols)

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

### `ds_excel00` (91 cols)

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

### `ds_excel_all` (91 cols)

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

### `ds_format` (11 cols)

| Column | Type | Size |
|---|---|---|
| 증권번호 | STRING | 256 |
| 보험료 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 납입월도 | STRING | 256 |
| 납입일자 | STRING | 256 |
| 상품명 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약자 | STRING | 256 |
| 사용인코드 | STRING | 256 |
| 이체일자 | STRING | 256 |
| 수납상태 | STRING | 256 |

### `ds_his` (2 cols)

| Column | Type | Size |
|---|---|---|
| 작업일자 | STRING | 256 |
| 건수 | STRING | 256 |

### `ds_insureCode` (2 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |

### `ds_insureCode00` (2 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |

### `ds_insureCode01` (2 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |

### `ds_match_dtl` (14 cols)

| Column | Type | Size |
|---|---|---|
| 업무구분 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 제휴사코드 | STRING | 256 |
| 제휴사명 | STRING | 256 |
| 자체용어 | STRING | 256 |
| 파일명 | STRING | 256 |
| 시트갯수 | STRING | 256 |
| 시트명 | STRING | 256 |
| 적용시트 | STRING | 256 |
| 제휴사용어 | STRING | 256 |
| 상단제외행갯수 | STRING | 256 |
| 하단제외행갯수 | STRING | 256 |
| 비고 | STRING | 256 |
| 최종마감처리일 | STRING | 256 |

### `ds_match_info` (6 cols)

| Column | Type | Size |
|---|---|---|
| 대표코드 | STRING | 256 |
| 상세코드 | STRING | 256 |
| 대표명칭 | STRING | 256 |
| 상세명칭 | STRING | 256 |
| 구분1 | STRING | 256 |
| 매칭정보 | STRING | 256 |

### `ds_match_mst` (10 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 제휴사코드 | STRING | 256 |
| 업무구분 | STRING | 256 |
| 파일명 | STRING | 256 |
| 시트갯수 | STRING | 256 |
| 시트명 | STRING | 256 |
| 상단제외행갯수 | STRING | 256 |
| 하단제외행갯수 | STRING | 256 |
| 비고 | STRING | 256 |
| 처리여부 | STRING | 256 |

### `ds_option` (11 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 주민번호_13자리 | STRING | 256 |
| 주민번호_7자리 | STRING | 256 |
| 주민번호_6자리 | STRING | 256 |
| 이름정상여부 | STRING | 256 |
| 이름_기호옵션 | STRING | 256 |
| 생년월일_6자리 | STRING | 256 |
| 생년월일_7자리 | STRING | 256 |
| 생년월일_8자리 | STRING | 256 |
| 주민_앞두자리제외 | STRING | 256 |
| 등록자 | STRING | 256 |

### `ds_output` (11 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 증권번호 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 납입일자 | STRING | 256 |
| 보험료 | STRING | 256 |
| Column4 | STRING | 256 |
| Column5 | STRING | 256 |
| Column6 | STRING | 256 |
| Column7 | STRING | 256 |
| Column8 | STRING | 256 |
| Column9 | STRING | 256 |
| Column10 | STRING | 256 |

### `ds_output_excel` (27 cols)

| Column | Type | Size |
|---|---|---|
| 증권번호 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 모집_사용인 | STRING | 256 |
| 수금_사용인 | STRING | 256 |
| 최종월도 | STRING | 256 |
| 최종회차 | STRING | 256 |
| 최종납입일 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약자 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 상품명 | STRING | 256 |
| 납입보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 환산보험료2차 | STRING | 256 |
| 환산보험료3차 | STRING | 256 |
| 효율성적 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 만기일자 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 보험만기 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 차량명 | STRING | 256 |
| 임시1 | STRING | 256 |
| 임시2 | STRING | 256 |
| 임시3 | STRING | 256 |

### `ds_output_list` (9 cols)

| Column | Type | Size |
|---|---|---|
| 사용인코드 | STRING | 256 |
| 이름 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 해촉일자 | STRING | 256 |
| 위해촉상태 | STRING | 256 |
| 소속명 | STRING | 256 |
| 소속코드 | STRING | 256 |

### `ds_output_list01` (9 cols)

| Column | Type | Size |
|---|---|---|
| 사용인코드 | STRING | 256 |
| 이름 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 해촉일자 | STRING | 256 |
| 위해촉상태 | STRING | 256 |
| 소속명 | STRING | 256 |
| 소속코드 | STRING | 256 |

### `ds_output_list02` (9 cols)

| Column | Type | Size |
|---|---|---|
| 사용인코드 | STRING | 256 |
| 이름 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 해촉일자 | STRING | 256 |
| 위해촉상태 | STRING | 256 |
| 소속명 | STRING | 256 |
| 소속코드 | STRING | 256 |

### `ds_output_list03` (9 cols)

| Column | Type | Size |
|---|---|---|
| 사용인코드 | STRING | 256 |
| 이름 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 해촉일자 | STRING | 256 |
| 위해촉상태 | STRING | 256 |
| 소속명 | STRING | 256 |
| 소속코드 | STRING | 256 |

### `ds_output_list04` (9 cols)

| Column | Type | Size |
|---|---|---|
| 사용인코드 | STRING | 256 |
| 이름 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 해촉일자 | STRING | 256 |
| 위해촉상태 | STRING | 256 |
| 소속명 | STRING | 256 |
| 소속코드 | STRING | 256 |

### `ds_output_list05` (9 cols)

| Column | Type | Size |
|---|---|---|
| 사용인코드 | STRING | 256 |
| 이름 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 해촉일자 | STRING | 256 |
| 위해촉상태 | STRING | 256 |
| 소속명 | STRING | 256 |
| 소속코드 | STRING | 256 |

### `ds_output_list06` (9 cols)

| Column | Type | Size |
|---|---|---|
| 사용인코드 | STRING | 256 |
| 이름 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 해촉일자 | STRING | 256 |
| 위해촉상태 | STRING | 256 |
| 소속명 | STRING | 256 |
| 소속코드 | STRING | 256 |

### `ds_pattern` (7 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 항목명 | STRING | 256 |
| 엑셀 | STRING | 256 |
| 수금 | STRING | 256 |
| 엑셀항목명 | STRING | 256 |
| 작업자 | STRING | 256 |
| 최종작업일 | STRING | 256 |

### `ds_pattern00` (7 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 항목명 | STRING | 256 |
| 엑셀 | STRING | 256 |
| 추출 | STRING | 256 |
| 엑셀항목명 | STRING | 256 |
| 작업자 | STRING | 256 |
| 최종작업일 | STRING | 256 |

### `ds_rertn` (1 cols)

| Column | Type | Size |
|---|---|---|
| 처리건수 | STRING | 256 |

### `ds_sheet_all` (12 cols)

| Column | Type | Size |
|---|---|---|
| 증권번호 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 납입일자 | STRING | 256 |
| 보험료 | STRING | 256 |
| 상품명 | STRING | 256 |
| 계약자 | STRING | 256 |
| 사용인코드 | STRING | 256 |
| 사용인명 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 납입주기 | STRING | 256 |
| 수납상태 | STRING | 256 |
| 이체일자 | STRING | 500 |

### `ds_state` (3 cols)

| Column | Type | Size |
|---|---|---|
| 수납년월 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 처리건수 | STRING | 256 |

### `ds_suList` (6 cols)

| Column | Type | Size |
|---|---|---|
| 작업일자 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 처리건수 | STRING | 256 |
| 작업구분 | STRING | 256 |
| 작업처리상태 | STRING | 256 |

### `ds_suList01` (18 cols)

| Column | Type | Size |
|---|---|---|
| 작업일자 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 사용인코드 | STRING | 256 |
| 이름 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 해촉일자 | STRING | 256 |
| 위해촉상태 | STRING | 256 |
| 소속명 | STRING | 256 |
| 소속코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 작업처리상태 | STRING | 256 |
| 작업로그 | STRING | 256 |
| 인사등록여부 | STRING | 256 |

### `ds_sunap_his` (12 cols)

| Column | Type | Size |
|---|---|---|
| 수납년월 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 납입일자 | STRING | 256 |
| 보험료 | STRING | 256 |
| 상품명 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 수납상태 | STRING | 256 |
| 계약자 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 이체일자 | STRING | 256 |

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

### Labels (48)
- `Static08`: ↓↓↓ 엑셀 항목에서 사용인코드 등록에 필요한 항목 추출 ↓↓↓
- `Static03`: 작업일 :
- `Static00`: 엑셀 건수 :
- `Static06`: 실제 추출건수:
- `Static09`: 최종작업일:
- `stc_09`: 20
- `stc_35`: 10
- `stc_23`: 5
- `stc_10`: 15
- `sta_riceiveDT`: 작업일자
- `stc_03`: 20
- `stc_06`: 10
- `stc_07`: 20
- `stc_11`: 5
- `sta_state00`: 보험사
- `stc_02`: 15
- `sta_FP00`: 반영상태
- `stc_04`: 15
- `stc_12`: 15
- `sta_state01`: 오류코드
- `stc_13`: 15
- `stc_16`: 15
- `sta_FP02`: 검색조건
- `stc_17`: 15
- `stc_01`: 15
- `sta_dept`: 사용인등록 오류건 확인 후  반영작업
- `stc_09`: 20
- `stc_35`: 10
- `stc_23`: 5
- `stc_10`: 15
- `sta_riceiveDT`: 작업일자
- `stc_03`: 20
- `stc_06`: 10
- `sta_FP00`: 구분
- `stc_04`: 15
- `stc_01`: 15
- `sta_dept`: 사용인코드 업로드 이력
- `stc_01`: 10
- `Static00`: 사용인 보험사별 옵션 셋팅
- `Static03`: 주민번호
- _... and 8 more_

### Input Controls (29)
- **Edit** (10): edt_drag, Edit00, Edit01, Edit02, Edit04, Edit03, edt_suNo, edt_dbName, insuCode, insuCode_DB
- **Combo** (3): cbo_YN00, cbo_YN01, cbo_YN02
- **Radio** (4): rdoSonBo, rdoSangBo, Radio01, Radio00
- **CheckBox** (11): chkbox_delyn, CheckBox00, CheckBox00, CheckBox01, CheckBox02, CheckBox03, CheckBox06, CheckBox09, CheckBox07, CheckBox04, CheckBox05
- **Calendar** (1): strDate

### Combo/Radio Options
- **cbo_YN02** (Combo): - 전체 - | 10=이름 | 20=생년월일 | 30=주민번호 | 40=사원코드 | 50=사원명
- **Radio01** (Radio): 00=전체 | 10=비매칭 | 20=매칭 | 30=인사미반영 | 40=위촉 | 50=해촉
- **Radio00** (Radio): 전체

### UI ↔ Dataset Bindings (9)
- `Div00.CheckBox00.value` ↔ `ds_option.주민번호_13자리`
- `Div00.CheckBox01.value` ↔ `ds_option.주민번호_7자리`
- `Div00.CheckBox02.value` ↔ `ds_option.주민번호_6자리`
- `Div00.CheckBox06.value` ↔ `ds_option.이름정상여부`
- `Div00.CheckBox09.value` ↔ `ds_option.이름_기호옵션`
- `Div00.CheckBox03.value` ↔ `ds_option.생년월일_6자리`
- `Div00.CheckBox07.value` ↔ `ds_option.생년월일_7자리`
- `Div00.CheckBox04.value` ↔ `ds_option.생년월일_8자리`
- `Div00.CheckBox05.value` ↔ `ds_option.주민_앞두자리제외`

### Grid Columns

**`Grid09` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 건수 | 건수 |  |
|  | 작업일자 | 작업일자 |  |

**`Grid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 사용인코드 | 사용인코드 |  |
| 1 | 엑셀 | 이름 |  |
| 1 | 이름 | 이름 |  |
| 2 | 추출 | 생년월일 |  |
| 2 | 생년월일 | 생년월일 |  |
| 3 | 엑셀항목명 | 주민번호 |  |
| 3 | 주민번호 | 주민번호 |  |
| 4 | 작업자 | 위촉일자 |  |
| 4 | 위촉일자 | 위촉일자 |  |
| 5 | 최종작업일 | 해촉일자 |  |
| 5 | 해촉일자 | 해촉일자 |  |
| 6 | 위해촉상태 | 위해촉상태 |  |
| 7 | 소속명 | 소속명 |  |
| 8 | 소속코드 | 소속코드 |  |
|  | 항목명 | 항목명 |  |

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 사용인코드 | 사용인코드 |  |
| 1 | 보험사명 | 이름 |  |
| 1 | 보험사명 | 이름 |  |
| 1 | 이름 | 이름 |  |
| 2 | 모집_사용인 | 생년월일 |  |
| 2 | 처리상태 | 생년월일 |  |
| 2 | 생년월일 | 생년월일 |  |
| 3 | 수금_사용인 | 주민번호 |  |
| 3 | 처리건수 | 주민번호 |  |
| 3 | 주민번호 | 주민번호 |  |
| 4 | 최종월도 | 위촉일자 |  |
| 4 | 초기화 | 위촉일자 |  |
| 4 | 위촉일자 | 위촉일자 |  |
| 5 | 최종회차 | 해촉일자 |  |
| 5 | 해촉일자 | 해촉일자 |  |
| 6 | 최종납입일 | 위해촉상태 |  |
| 6 | 위해촉상태 | 위해촉상태 |  |
| 7 | 계약상태 | 소속명 |  |
| 7 | 소속명 | 소속명 |  |
| 8 | 계약일자 | 소속코드 |  |
| 8 | 소속코드 | 소속코드 |  |
| 9 | 계약자 | 계약자 |  |
| 10 | 피보험자 | 피보험자 |  |
| 11 | 상품명 | 상품명 |  |
| 12 | 납입보험료 | 납입보험료 |  |
| 13 | 환산보험료 | 환산보험료 |  |
| 14 | 환산보험료2차 | 환산보험료2차 |  |
| 15 | 환산보험료3차 | 환산보험료3차 |  |
| 16 | 효율성적 | 효율성적 |  |
| 17 | 상품종류 | 상품종류 |  |
| 18 | 만기일자 | 만기일자 |  |
| 19 | 납입방법 | 납입방법 |  |
| 20 | 보험만기 | 보험만기 |  |
| 21 | 납입기간 | 납입기간 |  |
| 22 | 차량번호 | 차량번호 |  |
| 23 | 차량명 | 차량명 |  |
| 24 | 임시1 | 임시1 |  |
| 25 | 임시2 | 임시2 |  |
| 26 | 임시3 | 임시3 |  |
|  | 증권번호 | 작업일자 |  |
|  | 작업일자 | 작업일자 |  |

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 사용인코드 | 사용인코드 |  |
| 0 | 사용인코드 | 사용인코드 |  |
| 1 | 보험사명 | 보험사명 |  |
| 1 | 이름 | 보험사명 |  |
| 1 | 이름 | 보험사명 |  |
| 1 | 보험사명 | 보험사명 |  |
| 2 | 사원코드 | 이름 |  |
| 2 | 생년월일 | 이름 |  |
| 2 | 생년월일 | 이름 |  |
| 2 | 이름 | 이름 |  |
| 3 | 사업단 | 생년월일 |  |
| 3 | 주민번호 | 생년월일 |  |
| 3 | 주민번호 | 생년월일 |  |
| 3 | 생년월일 | 생년월일 |  |
| 4 | 본부 | 주민번호 |  |
| 4 | 위촉일자 | 주민번호 |  |
| 4 | 위촉일자 | 주민번호 |  |
| 4 | 주민번호 | 주민번호 |  |
| 5 | 지점 | 사용인코드 |  |
| 5 | 해촉일자 | 사용인코드 |  |
| 5 | 해촉일자 | 사용인코드 |  |
| 5 | 사용인 | 사용인코드 |  |
| 6 | 사용인코드 | 위촉일자 |  |
| 6 | 위해촉상태 | 위촉일자 |  |
| 6 | 위해촉상태 | 위촉일자 |  |
| 6 | 위촉일자 | 위촉일자 |  |
| 7 | 이름 | 해촉일자 |  |
| 7 | 소속명 | 해촉일자 |  |
| 7 | 소속명 | 해촉일자 |  |
| 7 | 해촉일자 | 해촉일자 |  |
| 8 | 생년월일 | 위해촉구분 |  |
| 8 | 소속코드 | 위해촉구분 |  |
| 8 | 소속코드 | 위해촉구분 |  |
| 8 | 위해촉 | 위해촉구분 |  |
| 9 | 주민번호 | 재직구분 |  |
| 9 | 재직구분 | 재직구분 |  |
| 10 | 위촉일자 | 인사등록여부 |  |
| 10 | 인사반영 | 인사등록여부 |  |
| 11 | 해촉일자 | 작업처리상태 |  |
| 11 | 작업처리상태 | 작업처리상태 |  |
| 12 | 위해촉상태 | 오류코드명 |  |
| 12 | 오류코드 | 오류코드명 |  |
| 13 | 소속명 | 작업로그 |  |
| 13 | 작업로그 | 작업로그 |  |
| 14 | 소속코드 | 사원코드 |  |
| 14 | 사원코드 | 사원코드 |  |
| 15 | 인사반영 | 사업단 |  |
| 15 | 사업단 | 사업단 |  |
| 16 | 처리상태 | 본부 |  |
| 16 | 본부 | 본부 |  |
| 17 | 작업로그 | 지점 |  |
| 17 | 지점 | 지점 |  |
| 18 | 팀 | 팀 |  |
|  | 작업일자 | 작업일자 |  |
|  | 작업일자 | 작업일자 |  |

**`Grid03` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 사용인코드 | 사용인코드 |  |
| 1 | 이름 | Column1 |  |
| 1 | Column1 | Column1 |  |
| 2 | 생년월일 | Column2 |  |
| 2 | Column2 | Column2 |  |
| 3 | 주민번호 | Column3 |  |
| 3 | Column3 | Column3 |  |
| 4 | 위촉일자 | Column4 |  |
| 4 | Column4 | Column4 |  |
| 5 | 해촉일자 | Column5 |  |
| 5 | Column5 | Column5 |  |
| 6 | 위해촉상태 | Column6 |  |
| 6 | Column6 | Column6 |  |
| 7 | 소속명 | Column7 |  |
| 7 | Column7 | Column7 |  |
| 8 | 소속코드 | Column8 |  |
| 8 | Column8 | Column8 |  |
| 9 | Column9 | Column9 |  |
| 10 | Column10 | Column10 |  |
| 11 | Column11 | Column11 |  |
| 12 | Column12 | Column12 |  |
| 13 | Column13 | Column13 |  |
| 14 | Column14 | Column14 |  |
| 15 | Column15 | Column15 |  |
| 16 | Column16 | Column16 |  |
| 17 | Column17 | Column17 |  |
| 18 | Column18 | Column18 |  |
| 19 | Column19 | Column19 |  |
| 20 | Column20 | Column20 |  |
| 21 | Column21 | Column21 |  |
| 22 | Column22 | Column22 |  |
| 23 | Column23 | Column23 |  |
| 24 | Column24 | Column24 |  |
| 25 | Column25 | Column25 |  |
| 26 | Column26 | Column26 |  |
| 27 | Column27 | Column27 |  |
| 28 | Column28 | Column28 |  |
| 29 | Column29 | Column29 |  |
| 30 | Column30 | Column30 |  |
| 31 | Column31 | Column31 |  |
| 32 | Column32 | Column32 |  |
| 33 | Column33 | Column33 |  |
| 34 | Column34 | Column34 |  |
| 35 | Column35 | Column35 |  |
| 36 | Column36 | Column36 |  |
| 37 | Column37 | Column37 |  |
| 38 | Column38 | Column38 |  |
| 39 | Column39 | Column39 |  |
| 40 | Column40 | Column40 |  |
| 41 | Column41 | Column41 |  |
| 42 | Column42 | Column42 |  |
| 43 | Column43 | Column43 |  |
| 44 | Column44 | Column44 |  |
| 45 | Column45 | Column45 |  |
| 46 | Column46 | Column46 |  |
| 47 | Column47 | Column47 |  |
| 48 | Column48 | Column48 |  |
| 49 | Column49 | Column49 |  |
| 50 | Column50 | Column50 |  |
| 51 | Column51 | Column51 |  |
| 52 | Column52 | Column52 |  |
| 53 | Column53 | Column53 |  |
| 54 | Column54 | Column54 |  |
| 55 | Column55 | Column55 |  |
| 56 | Column56 | Column56 |  |
| 57 | Column57 | Column57 |  |
| 58 | Column58 | Column58 |  |
| 59 | Column59 | Column59 |  |
| 60 | Column60 | Column60 |  |
| 61 | Column61 | Column61 |  |
| 62 | Column62 | Column62 |  |
| 63 | Column63 | Column63 |  |
| 64 | Column64 | Column64 |  |
| 65 | Column65 | Column65 |  |
| 66 | Column66 | Column66 |  |
| 67 | Column67 | Column67 |  |
| 68 | Column68 | Column68 |  |
| 69 | Column69 | Column69 |  |
| 70 | Column70 | Column70 |  |
| 71 | Column71 | Column71 |  |
| 72 | Column72 | Column72 |  |
| 73 | Column73 | Column73 |  |
| 74 | Column74 | Column74 |  |
| 75 | Column75 | Column75 |  |
| 76 | Column76 | Column76 |  |
| 77 | Column77 | Column77 |  |
| 78 | Column78 | Column78 |  |
| 79 | Column79 | Column79 |  |
| 80 | Column80 | Column80 |  |
| 81 | Column81 | Column81 |  |
| 82 | Column82 | Column82 |  |
| 83 | Column83 | Column83 |  |
| 84 | Column84 | Column84 |  |
| 85 | Column85 | Column85 |  |
| 86 | Column86 | Column86 |  |
| 87 | Column87 | Column87 |  |
| 88 | Column88 | Column88 |  |
| 89 | Column89 | Column89 |  |
| 90 | Column90 | Column90 |  |
|  | Column0 | Column0 |  |

**`Grid04` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 사용인코드 | 사용인코드 |  |
| 1 | 이름 | 이름 |  |
| 2 | 생년월일 | 생년월일 |  |
| 3 | 주민번호 | 주민번호 |  |
| 4 | 위촉일자 | 위촉일자 |  |
| 5 | 해촉일자 | 해촉일자 |  |
| 6 | 위해촉상태 | 위해촉상태 |  |
| 7 | 소속명 | 소속명 |  |
| 8 | 소속코드 | 소속코드 |  |

**`Grid05` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 사용인코드 | 사용인코드 |  |
| 1 | 이름 | 이름 |  |
| 2 | 생년월일 | 생년월일 |  |
| 3 | 주민번호 | 주민번호 |  |
| 4 | 위촉일자 | 위촉일자 |  |
| 5 | 해촉일자 | 해촉일자 |  |
| 6 | 위해촉상태 | 위해촉상태 |  |
| 7 | 소속명 | 소속명 |  |
| 8 | 소속코드 | 소속코드 |  |

### Buttons (22)
- `btn_07`: ** 3. 사용인 코드 업로드** → `Tab00_tabpage1_Button02_onclick`
- `btn_06`: ** 2.패턴으로 추출** → `fnc_getPattern`
- `btn_03`: ** 엑셀파일 업로드** → `div_upExcel_Button00_onclick`
- `btn_05`: ** 1.불필요 라인제거** → `div_upExcel_Button01_onclick`
- `btn_02`: ** 패턴 저장** → `Tab00_tabpage1_pattern_save_onclick`
- `btn_09`: ** 불필요 라인제거** → `Tab00_tabpage1_btn_delRow_onclick`
- `btn_01`: **삭제** → `Tab00_tabpage1_Button05_onclick`
- `btn_08`: **CSV** → `Tab00_tabpage1_Button03_onclick`
- `btn_04`: **0. 업로드 옵션셋팅** → `Tab00_tabpage1_Button06_onclick`
- `Button00`: ** 선택건 계약이관** → `Tab00_tabpage2_Button00_onclick`
- `Button02`: **   전체 일괄이관** → `Tab00_tabpage2_Button02_onclick`
- `btn_11`: **엑셀** → `btn_dwnExcel_onclick`
- `btn_10`: **초기화** → `Tab00_tabpage2_btn_clear_onclick`
- `btn_12`: **오류건 엑셀받기** → `tab2_btn_click`
- `Button00`: **저장반영** → `Div00_Button00_onclick`
- `Button01`: **종료** → `Div00_Button01_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (50)

- **[range]** `nErrorCode < 0` → 저장 실패 :
- **[range]** `nErrorCode < 0` → 저장 완료!!! (
- **[range]** `nErrorCode < 0` → 저장 실패 :
- **[range]** `nErrorCode < 0` → 저장 완료!!! (
- **[range]** `nErrorCode < 0` → 저장 실패 :
- **[range]** `nErrorCode < 0` → 저장 완료!!! (
- **[range]** `nErrorCode < 0` → 저장 실패 :
- **[range]** `nErrorCode < 0` → 저장 완료!!! (
- **[range]** `nErrorCode < 0` → 저장 실패 :
- **[range]** `nErrorCode < 0` → 저장 완료!!! (
- **[range]** `nErrorCode < 0` → 저장 실패 :
- **[range]** `nErrorCode < 0 ) alert(" 저장 실패 : " + strErrorMsg` → 최종 매칭 완료 !!!
- **[range]** `nErrorCode < 0` → 저장 실패 :
- **[range]** `nErrorCode < 0 ) alert(" 저장 실패 : " + strErrorMsg` → 엑셀파일 옵션 저장 완료!!!
- **[range]** `nErrorCode < 0` → 저장 실패 :
- **[range]** `nErrorCode < 0 ) alert(" 저장 실패 : " + strErrorMsg` → 수입추출 패턴 저장 완료!!!
- **[range]** `nErrorCode < 0` → 저장 실패 :
- **[range]** `nErrorCode < 0 ) alert(" 저장 실패 : " + strErrorMsg` → 프로시져 생성완료!!! (
- **[range]** `nErrorCode < 0` → 저장 실패 :
- **[range]** `nErrorCode < 0 ) alert(" 저장 실패 : " + strErrorMsg` → 저장 완료!!!
- **[range]** `nErrorCode < 0` → 저장 실패 :
- **[range]** `nErrorCode < 0` → 수납정보 이관 저장 완료!!! [
- **[range]** `nErrorCode < 0` → 저장 실패 :
- **[range]** `nErrorCode < 0 ) alert(" 저장 실패 : " + strErrorMsg` → 계약으로 이관 저장 완료!!!
- **[range]** `nErrorCode < 0` → 삭제 실패 :
- **[range]** `nErrorCode < 0 ) alert(" 삭제 실패 : " + strErrorMsg` → 사용인코드 삭제 완료!!!
- **[range]** `nErrorCode < 0` → 저장 실패 :
- **[range]** `nErrorCode < 0 ) alert(" 저장 실패 : " + strErrorMsg` → 사용인코드 일괄 저장 완료!!!
- **[range]** `nErrorCode < 0` → 수납번호 생성 실패 :
- **[range]** `nErrorCode < 0` → 저장 실패 :
- **[range]** `nErrorCode < 0 ) alert(" 저장 실패 : " + strErrorMsg` → 입금(수납)내역이 성공적으로 삭제되었습니다 !
- **[range]** `nErrorCode < 0` → 저장 실패 :
- **[range]** `nErrorCode < 0 ) alert(" 저장 실패 : " + strErrorMsg` → 입금(수납)내역이 성공적으로 삭제되었습니다 !
- **[range]** `nErrorCode < 0` → 업로드 옵션저장 실패 :
- **[range]** `nErrorCode < 0 ) alert(" 업로드 옵션저장 실패 : " + strErrorMsg` → 업로드 옵션 저장 완료!!!
- **[business]** `rdoVal1) rdoVal = rdoVal1; if(rdoVal2) rdoVal = rdoVal2; ds_excel00.clearData();` → 제휴사를 선택하세요 !
- **[business]** `ds_excel00.rowcount == 0` → 엑셀파일을 먼저 불러오세요.
- **[business]** `ds_pattern00.rowcount == 0` → 등록된 추출 패턴이 없습니다!
- **[business]** `ds_output_list.rowcount == 0` → 계약자료를 추출하세요..
- **[business]** `rdoVal1) rdoVal = rdoVal1; if(rdoVal2) rdoVal = rdoVal2; ds_excel00.clearData();` → 업로드 할 엑셀자료 - 제휴사를 선택하세요 !
- _... and 10 more_
