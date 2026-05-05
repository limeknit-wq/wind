# Company\CustomerSMS.xfdl

## API Calls (11)

**1. line 182** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_agent=ds_output

**2. line 247** — callback: ``
- inDatasets: =, =, (i=0;, =, +=, !=, ==, =, =, =, =, =, =, =, ==, =, =, =, =, =, !=, =, =, ==, =, =, =, =, receiveNum.substring(0,1)!='0'){, =, =, =, =, =, ==, =, i=0;, ==, =, =, ==, =, =, "in_ds=ds_sms", "in_var2=2"

**3. line 504** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_sms:U

**4. line 612** — callback: `fn_afterStateInfo`
- outDatasets: ds_stateInfo=ds_output_state

**5. line 653** — callback: `fn_afterCalcFile`
- args: `"점포코드="+sDeptCd+" 정산년월="+sDate`
- outDatasets: ds_calcFile=ds_output_calc

**6. line 762** — callback: `fn_afterSendResultCallback`
- args: `"발신사원코드="+sendEmpCode+" 발송일자시작="+sendDateS+" 발송일자종료="+sendDateE`
- outDatasets: ds_result_m=ds_output

**7. line 866** — callback: `fn_afterAuth`
- args: `구분=s1 구분2=s2`
- outDatasets: ds_syAuth=ds_output", ds_orgAuth=ds_output2

**8. line 1564** — callback: `fn_afterSendResultDetailCallback`
- args: `"결과구분="+resultGbn+" 발신사원코드="+sendEmpCode+" 전송일자="+sendDate+" 고객사발송요청코드="+sendReqCode`
- outDatasets: ds_result_dt=ds_output

**9. line 1584** — callback: `fn_afterSendResultDetailCallback`
- args: `"결과구분="+resultGbn+" 발신사원코드="+sendEmpCode+" 전송일자="+sendDate+" 고객사발송요청코드="+sendReqCode`
- outDatasets: ds_result_dt=ds_output

**10. line 1604** — callback: `fn_afterSendResultDetailCallback`
- args: `"결과구분="+resultGbn+" 발신사원코드="+sendEmpCode+" 전송일자="+sendDate+" 고객사발송요청코드="+sendReqCode`
- outDatasets: ds_result_dt=ds_output

**11. line 1624** — callback: `fn_afterSendResultDetailCallback`
- args: `"결과구분="+resultGbn+" 발신사원코드="+sendEmpCode+" 전송일자="+sendDate+" 고객사발송요청코드="+sendReqCode`
- outDatasets: ds_result_dt=ds_output

## DTOs (Datasets)

### `ds_addCus` (1 cols)

| Column | Type | Size |
|---|---|---|
| 휴대폰 | STRING | 11 |

### `ds_agent` (10 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 256 |
| 설계사사원코드 | STRING | 256 |
| 설계사명 | STRING | 256 |
| 휴대폰 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 재직 | STRING | 256 |
| 직급 | STRING | 256 |
| 직책 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 해촉일자 | STRING | 256 |

### `ds_calcFile` (10 cols)

| Column | Type | Size |
|---|---|---|
| 지사 | STRING | 10 |
| 지사명 | STRING | 50 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 총성공건수 | INT | 11 |
| SMS건수 | INT | 11 |
| MMS건수 | INT | 11 |
| 정산금액 | BIGDECIMAL | 20 |

### `ds_customer` (6 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 256 |
| 고객번호 | STRING | 256 |
| 고객명 | STRING | 256 |
| 휴대폰 | STRING | 256 |
| 관리사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_emoticon` (6 cols)

| Column | Type | Size |
|---|---|---|
| 0 | STRING | 10 |
| 1 | STRING | 10 |
| 2 | STRING | 10 |
| 3 | STRING | 10 |
| 4 | STRING | 10 |
| 5 | STRING | 10 |

### `ds_excel_sample` (2 cols)

| Column | Type | Size |
|---|---|---|
| 설계사명 | STRING | 50 |
| 수신번호 | STRING | 20 |

### `ds_group` (2 cols)

| Column | Type | Size |
|---|---|---|
| SEQ_GROUP | STRING | 256 |
| NM_GROUP | STRING | 256 |

### `ds_input` (14 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 20 |
| 발신사원코드 | STRING | 10 |
| 고객명 | STRING | 60 |
| 고객그룹 | STRING | 40 |
| 재직구분 | STRING | 256 |
| 직급코드 | STRING | 256 |
| 직책코드 | STRING | 256 |
| 위해촉구분 | STRING | 256 |
| 위해촉일자시작 | STRING | 256 |
| 위해촉일자종료 | STRING | 256 |
| 발송일자시작 | STRING | 256 |
| 발송일자종료 | STRING | 256 |
| 이름휴대폰구분 | STRING | 6 |
| 이름휴대폰 | STRING | 256 |

### `ds_input_dt` (4 cols)

| Column | Type | Size |
|---|---|---|
| MOD | STRING | 3 |
| 사원코드 | STRING | 10 |
| 전송일자 | STRING | 8 |
| 메시지 | STRING | 4000 |

### `ds_result_dt` (14 cols)

| Column | Type | Size |
|---|---|---|
| YN_CHECK | INT | 11 |
| IDX | INT | 11 |
| 발신사원코드 | STRING | 10 |
| 수신번호 | STRING | 20 |
| 발신번호 | STRING | 256 |
| 메시지 | STRING | 2000 |
| 발송상태코드 | STRING | 2 |
| 전송결과상태코드 | STRING | 4 |
| 전송결과상태명 | STRING | 250 |
| 전송시간 | DATETIME | 12 |
| 중계사발송요청코드 | STRING | 30 |
| 고객사발송요청코드 | STRING | 100 |
| 수신설계사명 | STRING | 40 |
| 문자종류명 | STRING | 256 |

### `ds_result_m` (11 cols)

| Column | Type | Size |
|---|---|---|
| 문자종류 | STRING | 3 |
| 발신사원코드 | STRING | 10 |
| 고객사발송요청코드 | STRING | 256 |
| 문자종류명 | STRING | 256 |
| 전송일자 | STRING | 8 |
| 메시지 | STRING | 2000 |
| 미전송건수 | INT | 256 |
| 전송건수 | INT | 11 |
| 성공건수 | INT | 11 |
| 실패건수 | INT | 11 |
| 정산금액 | BIGDECIMAL | 20 |

### `ds_sNum` (2 cols)

| Column | Type | Size |
|---|---|---|
| 번호 | STRING | 256 |
| 순서 | STRING | 256 |

### `ds_sc` (11 cols)

| Column | Type | Size |
|---|---|---|
| 0 | STRING | 10 |
| 1 | STRING | 10 |
| 2 | STRING | 10 |
| 3 | STRING | 10 |
| 4 | STRING | 10 |
| 5 | STRING | 10 |
| 6 | STRING | 10 |
| 7 | STRING | 10 |
| 8 | STRING | 10 |
| 9 | STRING | 10 |
| 10 | STRING | 10 |

### `ds_sms` (9 cols)

| Column | Type | Size |
|---|---|---|
| 설계사명 | STRING | 20 |
| 수신번호 | STRING | 50 |
| MOD | STRING | 1 |
| 제목 | STRING | 120 |
| 메시지 | STRING | 4000 |
| 날짜 | STRING | 8 |
| 시간 | STRING | 20 |
| 발신번호 | STRING | 20 |
| 발신사원코드 | STRING | 10 |

### `ds_sms_copy` (9 cols)

| Column | Type | Size |
|---|---|---|
| 설계사명 | STRING | 20 |
| 수신번호 | STRING | 50 |
| MOD | STRING | 1 |
| 제목 | STRING | 120 |
| 메시지 | STRING | 4000 |
| 날짜 | STRING | 8 |
| 시간 | STRING | 20 |
| 발신번호 | STRING | 20 |
| 발신사원코드 | STRING | 10 |

### `ds_stateInfo` (1 cols)

| Column | Type | Size |
|---|---|---|
| SMS_STATUS | STRING | 256 |

### `ds_syAuth` (5 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 256 |
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |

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

### Labels (47)
- `sta_nmCUSTOMER`: 고객그룹
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_01`: 15
- `stc_07`: 15
- `stc_04`: 20
- `stc_15`: 10
- `stc_08`: 15
- `sta_dept00`: 재직구분
- `stc_10`: 15
- `stc_11`: 15
- `stc_12`: 15
- `sta_nmCUSTOMER00`: 직책
- `sta_nmCUSTOMER01`: 직급
- `stc_13`: 15
- `stc_14`: 15
- `stc_16`: 15
- `sta_dept01`: 발송일자
- `stc_05`: 15
- `stc_03`: 15
- `stc_02`: 15
- `stc_06`: 15
- `sta_nmCUSTOMER`: 고객명
- `sta_YYMM`: 정산년월
- `sta_recruitFP`: 취급자(FP)
- `stc_17`: 15
- `stc_40`: 15
- `st_STitle00`: 특수문자
- `st_STitle01`: 이모티콘
- `stc_35`: 10
- `stc_title00`: 대분류
- `stc_title01`: 중분류
- `Static00`: 보험이 갱신되었  습니다.  고객님을 위해 최선을  다하겠습니다.
- `Static01`: 고객님의사랑  ♡。♥♡ ' ♥/  ♡ /  ˚♡+♡/ *   항상감사합니다!
- `Static00`: ※ 수신이 완료된 후 전송건수에 반영됩니다.       (1~2분 후 재조회 하세요.)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- _... and 7 more_

### Input Controls (16)
- **Edit** (5): edt_FPnm, edt_FPemp, edt_pNM, edt_pNamePhone, Edit00
- **Combo** (9): cbo_position00, cbo_position, cbo_position01, Combo02, Combo00, Combo01, Combo00, Combo01, Combo00
- **Radio** (1): Radio00
- **TextArea** (1): TextArea00

### Combo/Radio Options
- **Combo02** (Combo): 검색기간 | 위촉=위촉일 | 해촉=해촉일
- **Combo01** (Combo): 전체 | 이름=이름 | 휴대폰=휴대폰
- **Radio00** (Radio): 친구톡=친구톡 | 문자=문자

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점 | 지점명 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 총성공
 건수 | 총성공건수 |  |
| 5 | SMS
 건수 | SMS건수 |  |
| 6 | MMS
 건수 | MMS건수 |  |
| 7 | 정산금액 | 정산금액 |  |
|  | 지사 | 지사명 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 종류 | 체크 |  |
| 1 |  | 체크 |  |
| 2 | 전송일자 | 설계사명 |  |
| 2 | 설계사명 | 설계사명 |  |
| 3 | 전송메시지 | 휴대폰 | ###-####-#### |
| 3 | 연락처 | 휴대폰 | ###-####-#### |
| 4 | 대기
 건수 | 설계사사원코드 |  |
| 4 | 사원코드 | 설계사사원코드 |  |
| 5 | 전송
 건수 | 재직 |  |
| 5 | 재직구분 | 재직 |  |
| 6 | 성공
 건수 | 직급 |  |
| 6 | 직급 | 직급 |  |
| 7 | 실패
 건수 | 직책 |  |
| 7 | 직책 | 직책 |  |
| 8 | 정산
 금액 | 위촉일자 |  |
| 8 | 위촉일 | 위촉일자 |  |
| 9 | 해촉일 | 해촉일자 |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 |  | 설계사명 |  |
| 1 | 설계사명 | 설계사명 |  |
| 2 | 수신
 설계사명 | 수신번호 |  |
| 2 | 수신번호 | 수신번호 |  |
| 3 | 발신번호 | 발신번호 | ##-####-#### |
| 4 | 수신번호 | 수신번호 | ###-####-#### |
| 5 | 종류 | 문자종류명 |  |
| 6 | 전송결과 | 전송결과상태명 |  |
| 7 | 전송시간 | 전송시간 | yyyy-MM-dd HH:mm |
| 8 | 전송결과
 상태코드 | 전송결과상태코드 |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 수신번호 | 휴대폰 |  |

**`exGrid03` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 수신번호 | 수신번호 |  |
|  | 설계사명 | 설계사명 |  |

**`exGrid04` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 수신번호 | 수신번호 |  |
|  | 설계사명 | 설계사명 |  |

### Buttons (13)
- `btn_search`: **조회** → `fn_search`
- `btn_02`: **정산파일** → `fn_calcFile`
- `btn_01`: **상태정보** → `fn_stateInfo`
- `btn_04`: **재전송** → `fn_reSend`
- `btn_03`: **재조회** → `Tab00_tabpage3_btn_03_onclick`
- `btn_del00`: **추가** → `fn_addCus`
- `btn_del`: **삭제** → `fn_delete`
- `btn_select`: **선택** → `fn_addBtn`
- `Button01`: **보내기** → `fn_send`
- `Button00`: **예약전송** → `fn_send`
- `Button02`: **초기화** → `Div00_Div01_Button02_onclick`
- `btn_ExcelUP`: **엑셀파일 업로드** → `btn_ExcelUP_onclick`
- `btn_ExcelFormDown`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`

## Validations (11)

- **[required]** `sFPemp == "" && sDeptCd == "0000000001" && sCusNM == ""` → 조직 또는 취급자를 선택하십시오. 데이터가 너무 많습니다.
- **[required]** `Base.isEmpty(sHP)` → 발신자 정보가 없습니다. 내정보에서 등록 후 문자 보내세요.
- **[required]** `Base.isEmpty(sMSG)` → 메시지를 입력하세요.
- **[business]** `ds_sms.rowcount == 0` → 문자 전송할 대상을 선택 하세요.
- **[business]** `sCount == 0` → 재전송할 건을 선택하세요.
- **[business]** `ds_calcFile.rowcount == 0` → 정산자료가 없습니다.
- **[range]** `ds_sms.rowcount > 0` → 문자
- **[required]** `Base.isEmpty(sHP) \|\| sHP.length < 11` → 수신번호가 없거나 잘못 입력되었습니다.
- **[business]** `ds_sms.rowcount == 0` → 문자 전송할 대상을 선택 하세요.
- **[business]** `ds_sms.rowcount == 0` → 문자 전송할 대상을 선택 하세요.
- **[required]** `Base.isEmpty(sFPemp)` → 선택된 사원이 없습니다. 사원을 선택하세요.
