# Pay\PayFPInsureResultPgm.xfdl

## API Calls (3)

**1. line 166** — callback: `fn_afterDataSearch`
- args: `MOD=CONT CL_CODE=IS74`
- outDatasets: ds_IS74=ds_output

**2. line 188** — callback: `fn_afterDataSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_InsureCD=ds_output

**3. line 384** — callback: `fn_afterDataSearch`
- inDatasets: ds_input=ds_input
- outDatasets: sDs+"=ds_output"

## DTOs (Datasets)

### `ds_IS74` (17 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 10 |
| CD_CODE | STRING | 10 |
| NM_CODE | STRING | 40 |
| NM_REMARK | STRING | 200 |
| YN_USE | STRING | 1 |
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
| YN_SYSTEM | STRING | 1 |
| NO_SORT | INT | 11 |

### `ds_InsureCD` (4 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 256 |
| ISRCORPNM | STRING | 256 |
| STR_RELATION2 | STRING | 256 |
| NO_SORT | STRING | 256 |

### `ds_basicCode` (7 cols)

| Column | Type | Size |
|---|---|---|
| 항목구분코드 | STRING | 256 |
| 항목코드 | STRING | 256 |
| 실제칼럼명 | STRING | 256 |
| 컬럼ID | STRING | 256 |
| user_type_id | STRING | 256 |
| max_length | STRING | 256 |
| 항목명 | STRING | 256 |

### `ds_input` (16 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 10 |
| 점포코드 | STRING | 10 |
| 보험사구분 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 시작회차 | INT | 2 |
| 종료회차 | INT | 2 |
| 계약시작일자 | STRING | 8 |
| 계약종료일자 | STRING | 8 |
| 증권번호 | STRING | 30 |
| 조회시작년월 | STRING | 6 |
| 조회종료년월 | STRING | 6 |
| 계약상태 | STRING | 100 |
| 조회구분 | STRING | 10 |
| 작업자 | STRING | 10 |
| 권한 | STRING | 256 |
| FP사원 | STRING | 256 |

### `ds_susuBasic_mst` (50 cols)

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 10 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 점포명 | STRING | 256 |
| 본부 | STRING | 10 |
| 지사 | STRING | 10 |
| 지점코드 | STRING | 10 |
| 팀코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 보험사명 | STRING | 256 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 위촉일자 | STRING | 10 |
| 해촉일자 | STRING | 10 |
| 해촉대상자 | STRING | 10 |
| 해촉차월수 | STRING | 10 |
| 지급대상자 | STRING | 1 |
| 분할지급건대상자 | STRING | 1 |
| 분급지급여부 | STRING | 1 |
| 분급대상자 | STRING | 1 |
| 지점장분급대상자 | STRING | 1 |
| 증권번호 | STRING | 50 |
| 수수료명 | STRING | 50 |
| 계약일자 | STRING | 10 |
| 납입회차 | STRING | 10 |
| 총지급회차 | STRING | 10 |
| 분급회차 | STRING | 10 |
| 분급여부 | STRING | 10 |
| 공유율 | STRING | 10 |
| 계약이관여부 | STRING | 10 |
| 보험사지급액 | BIGDECIMAL | 20 |
| FP기준금액 | BIGDECIMAL | 20 |
| 실지급액 | BIGDECIMAL | 20 |
| 지급액 | BIGDECIMAL | 20 |
| 최종지급액 | STRING | 20 |
| 적립액 | BIGDECIMAL | 20 |
| 총적립액 | BIGDECIMAL | 20 |
| MPOVR지급액 | BIGDECIMAL | 20 |
| MPOVR적립액 | BIGDECIMAL | 20 |
| MPOVR기준금액 | BIGDECIMAL | 20 |
| MPOVR기준지급율 | BIGDECIMAL | 20 |
| MPOVR지급율 | BIGDECIMAL | 20 |
| MPOVR적립율 | BIGDECIMAL | 20 |
| 지점장사원코드 | STRING | 10 |
| 지점장명 | STRING | 50 |
| 자료구분 | STRING | 256 |
| 증번ID | STRING | 50 |
| 갱신거부자 | STRING | 1 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (40)
- `st_STitle00`: 상세현황
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority00`: 지급년월
- `stc_03`: 15
- `stc_11`: 15
- `sta_cdAuthority`: 구분
- `stc_01`: 15
- `stc_06`: 15
- `sta_cdAuthority01`: 보험사
- `stc_02`: 15
- `stc_05`: 15
- `sta_cdAuthority03`: 회차
- `Static00`: ~
- `stc_17`: 15
- `sta_cdAuthority06`: 계약일자
- `stc_18`: 15
- `stc_14`: 15
- `stc_19`: 10
- `stc_20`: 20
- `stc_21`: 20
- `sta_cdAuthority02`: 조회(지급)년월
- `stc_13`: 10
- `stc_22`: 20
- `sta_cdAuthority07`: 증권번호
- `stc_24`: 15
- `stc_04`: 15
- `stc_12`: 15
- `sta_procSw`: 사원
- `stc_16`: 15
- `stc_40`: 15
- `sta_date`: 소계
- `stc_03`: 15
- `Static01`: ※ 지급년월(2019.08월) 이후부터 조회 가능
- `sta_cdAuthority05`: 계약상태

### Input Controls (10)
- **Edit** (5): edt_Time_s, edt_Time_e, edt_ContractNo, edt_procSw_cd, edt_procSw_nm
- **Combo** (1): cbo_Insure
- **Radio** (2): Radio00, Radio00
- **CheckBox** (2): cb_ISRALL, CheckBox00

### Combo/Radio Options
- **Radio00** (Radio): L=생보 | N=손보 | 보기=보기 | 숨김=숨김

### Grid Columns

**`exGrd_detail` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지급년월 | 지급년월 | expr:getRowLevel(currow) > 0 ? '': '####-##' |
| 2 | 본부명 | 본부명 |  |
| 3 | 지점명 | 지점명 |  |
| 4 | 팀명 | 팀명 |  |
| 5 | 보험사명 | 보험사명 |  |
| 6 | 증권번호 | 증권번호 |  |
| 7 | 사원코드 | 사원코드 |  |
| 8 | 사원명 | 사원명 |  |
| 9 | 위촉일자 | 위촉일자 |  |
| 10 | 해촉일자 | 해촉일자 |  |
| 11 | 해촉
 대상자 | 해촉대상자 |  |
| 12 | 해촉
 차월수 | 해촉차월수 |  |
| 13 | 지급
 대상자 | 지급대상자 |  |
| 14 | 분급
 지급여부 | 분급지급여부 |  |
| 15 | 분급
 대상자 | 분급대상자 |  |
| 16 | 지점장
 분급대상자 | 지점장분급대상자 |  |
| 17 | 갱신
 거부자 | 갱신거부자 |  |
| 18 | 수수료명 | 수수료명 |  |
| 19 | 계약일자 | 계약일자 |  |
| 20 | 납입
 회차 | 납입회차 |  |
| 21 | 총지급
 회차 | 총지급회차 |  |
| 22 | 분급
 회차 | 분급회차 |  |
| 23 | 분급
 여부 | 분급여부 |  |
| 24 | 공유율 | 공유율 |  |
| 25 | 계약이관
 여부 | 계약이관여부 |  |
| 26 | 보험사
 지급액 | 보험사지급액 |  |
| 27 | FP기준금액 | FP기준금액 |  |
| 28 | 실지급액 | 실지급액 |  |
| 29 | 지급액 | 지급액 |  |
| 30 | 최종지급액 | 최종지급액 |  |
| 31 | 적립액 | 적립액 |  |
| 32 | 지점장
 사원코드 | 지점장사원코드 |  |
| 33 | 지점장명 | 지점장명 |  |
| 34 | MPOVR
 지급액 | MPOVR지급액 |  |
| 35 | MPOVR
 적립액 | MPOVR적립액 |  |
| 36 | MPOVR
 기준금액 | MPOVR기준금액 |  |
| 37 | MPOVR
 지급율 | MPOVR지급율 |  |
| 38 | MPOVR
 적립율 | MPOVR적립율 |  |
| 39 | 총적립액 | 총적립액 |  |
| 40 | 자료구분 | 자료구분 |  |
|  | No |  |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Btn_Gugan_Search`: **구간조회** → `div_search_Btn_Gugan_Search_onclick`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_initProcSw`: **..** → `div_search_btn_initProcSw_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[required]** `Base.isEmpty(sIS)` → 보험사를 선택하세요
- **[required]** `Base.isEmpty(aData[2].code)` → 지점을 선택하세요.
- **[required]** `(Base.isEmpty(sIS)) \|\| (sIS == "ISR000") \|\| (sIS == "ISR100") \|\| (sIS == "ISR200` → 보험사를 선택하세요.[전체]를 선택할 수 없습니다.
