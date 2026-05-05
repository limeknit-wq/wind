# Pay\FPPayReport.xfdl

## API Calls (2)

**1. line 101** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 204** — callback: ``
- args: `"ACCYYMM="+sDate+" NO_EMP="+sFPcd`
- outDatasets: ds_detail=ds_output

## DTOs (Datasets)

### `ds_detail` (24 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 256 |
| NM_BRANCH | STRING | 256 |
| NO_EMP | STRING | 256 |
| NM_KORNAME | STRING | 256 |
| ACCITEMCODE | STRING | 256 |
| ACCITEMNAME | STRING | 256 |
| ISRCORPNM | STRING | 256 |
| CONTACTNO | STRING | 256 |
| PAIDTIMES | STRING | 256 |
| NEXT_TIMES | STRING | 256 |
| CONTRACT_ST | STRING | 256 |
| CONTACTORNM | STRING | 256 |
| MON_PREMIUM | STRING | 256 |
| PAY_CHARGE | STRING | 256 |
| OR_PREMIUM | STRING | 256 |
| REC_COUNT | STRING | 256 |
| ADT_PREMIUM | STRING | 256 |
| K_RATE | STRING | 256 |
| A_RATE | STRING | 256 |
| K_PREMIUM | STRING | 256 |
| BIGO | STRING | 256 |
| NO_SORT1 | STRING | 256 |
| NO_SORT2 | STRING | 256 |
| NO_SORT3 | STRING | 256 |

### `ds_hold` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 코드명 | STRING | 256 |

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| NO_EMP | STRING | 10 |
| NM_EMP | STRING | 30 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 12 |
| CD_DEPT | STRING | 20 |
| NO_EMP | STRING | 20 |
| 퇴직여부 | STRING | 1 |

### `ds_ipbo` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 코드명 | STRING | 256 |

### `ds_list` (71 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 6 |
| NM_REGION | STRING | 10 |
| 점포명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 분급대상여부 | STRING | 6 |
| LIF_CNT | BIGDECIMAL | 11 |
| LIF_MON_PREMIUM | STRING | 40 |
| LIF_K_PREMIUM | STRING | 40 |
| LIF_PAY_RATE | STRING | 16 |
| FIR_CNT | BIGDECIMAL | 11 |
| FIR_MON_PREMIUM | STRING | 40 |
| FIR_K_PREMIUM | STRING | 40 |
| FIR_PAY_RATE | STRING | 16 |
| LF_CNT | BIGDECIMAL | 11 |
| GNR_CNT | BIGDECIMAL | 11 |
| CAR_CNT | BIGDECIMAL | 11 |
| LIF_OVERRIDE | STRING | 40 |
| FIR_OVERRIDE | STRING | 40 |
| ADD_OVERRIDE | BIGDECIMAL | 11 |
| PAY_F0203 | STRING | 40 |
| PAY_F0204 | STRING | 40 |
| PAY_F0205 | STRING | 40 |
| PAY_F0208 | STRING | 40 |
| PAY_F4001 | STRING | 40 |
| PAY_F4002 | STRING | 40 |
| PAY_F0101 | STRING | 40 |
| PAY_F0102 | STRING | 40 |
| PAY_F0104 | STRING | 40 |
| PAY_F0105 | STRING | 40 |
| PAY_F0301 | STRING | 40 |
| PAY_F0401 | STRING | 40 |
| PAY_F0402 | STRING | 40 |
| PAY_F0403 | STRING | 40 |
| RETURN_F3001 | STRING | 40 |
| RETURN_F3003 | STRING | 40 |
| RETURN_F3004 | STRING | 40 |
| RETURN_F3005 | STRING | 40 |
| RETURN_F3006 | STRING | 40 |
| RETURN_F3007 | STRING | 40 |
| RETURN_F3008 | STRING | 40 |
| RETURN_F3009 | STRING | 40 |
| RETURN_F3010 | STRING | 40 |
| RETURN_F3011 | STRING | 40 |
| RETURN_F3012 | STRING | 40 |
| RETURN_F3013 | STRING | 40 |
| RETURN_F3014 | STRING | 40 |
| RETURN_F3015 | STRING | 40 |
| RETURN_F3016 | STRING | 40 |
| RETURN_SUM | STRING | 40 |
| ADD_TAX_AMT | STRING | 40 |
| ADD_NAX_AMT | STRING | 40 |
| MIS_TAX_AMT | STRING | 40 |
| MIS_NAX_AMT | STRING | 40 |
| PAY_TOTAL | STRING | 40 |
| ADD_TOTAL | STRING | 40 |
| ASSESSMENT | STRING | 40 |
| TAX_AMOUNT | STRING | 40 |
| FREE_TOTAL | STRING | 40 |
| FORWARD_AMOUNT | STRING | 40 |
| REALPAY_AMOUNT | STRING | 40 |
| 계좌번호 | STRING | 20 |
| 은행명 | STRING | 40 |
| 예금주 | STRING | 30 |
| EDITMOD | STRING | 1 |
| YN_APPROVE | STRING | 1 |
| YN_IPBO | STRING | 1 |
| YN_CLOSE | STRING | 1 |
| YN_HOLD | STRING | 1 |
| YN_SENDCLOSE | STRING | 1 |
| RETURNAMOUNT | STRING | 256 |

## UI Components

### Labels (23)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority00`: 업적년월
- `stc_03`: 15
- `stc_01`: 20
- `stc_12`: 10
- `stc_05`: 15
- `sta_FP`: 사원(FP)
- `stc_02`: 15
- `stc_04`: 15
- `sta_FP00`: 건별포함
- `stc_06`: 15
- `stc_07`: 15
- `sta_FP01`: 퇴직자
- `stc_08`: 15
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `st_STitle`: 본사신고 최종 지급조서
- `stc_12`: 10

### Input Controls (4)
- **Edit** (2): edt_FPcd, edt_FPnm
- **CheckBox** (2): CheckBox00, CheckBox01

### UI ↔ Dataset Bindings (2)
- `div_search.edt_FPcd.value` ↔ `ds_info.NO_EMP`
- `div_search.edt_FPnm.value` ↔ `ds_info.NM_EMP`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 소속 | NM_REGION |  |
| 1 | 본부 | NM_REGION |  |
| 2 | 지점 | 점포명 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 사원명 | 사원명 |  |
| 5 | 분급여부 | 분급대상여부 |  |
| 6 | 입보상태 | YN_IPBO |  |
| 7 | 지급보류 | YN_HOLD |  |
| 8 | 산출수수료 | PAY_TOTAL |  |
| 9 | 수수료
 가감
 (세전) | ADD_TOTAL |  |
| 10 | 과세표준 | ASSESSMENT |  |
| 11 | 원천징수
 (3.3%) | TAX_AMOUNT |  |
| 12 | 기타가감
 (세후) | FREE_TOTAL |  |
| 13 | 전월부치 | FORWARD_AMOUNT |  |
| 14 | 실지급액 | REALPAY_AMOUNT |  |
| 15 | 업적부문 | LIF_CNT |  |
| 15 | 생보 신계약 | LIF_CNT |  |
| 15 | 건수 | LIF_CNT |  |
| 16 | 월P | LIF_MON_PREMIUM |  |
| 17 | K성적 | LIF_K_PREMIUM |  |
| 18 | 손보신계약 | FIR_CNT |  |
| 18 | 건수 | FIR_CNT |  |
| 19 | 월P | FIR_MON_PREMIUM |  |
| 20 | K성적 | FIR_K_PREMIUM |  |
| 21 | 생손보계약관리 | LF_CNT |  |
| 21 | 건수 | LF_CNT |  |
| 22 | 일반 | GNR_CNT |  |
| 23 | 자동차 | CAR_CNT |  |
| 24 | 수수료부문 | PAY_F0101 |  |
| 24 | 모집
 (신계약) | PAY_F0101 |  |
| 25 | 계약관리 | PAY_F0102 |  |
| 26 | 성과
 (건별) | PAY_F0104 |  |
| 27 | 선지급 | PAY_F0105 |  |
| 28 | 화재/일반 | PAY_F0301 |  |
| 29 | 자동차 | PAY_F0403 |  |
| 30 | 표준FP | PAY_F0208 |  |
| 31 | 신인
 정착지원 | PAY_F4001 |  |
| 32 | 도입수수료 | PAY_F4002 |  |
| 33 | 환수 | RETURNAMOUNT |  |
| 33 | 모집/계약관리 | RETURNAMOUNT |  |
| 34 | 화재/일반 | RETURN_F3005 |  |
| 35 | 표준FP | RETURN_F3015 |  |
| 36 | 자동차 | RETURN_F3016 |  |
| 37 | 환수계 | RETURN_SUM |  |
| 38 | 추가수수료 | ADD_TAX_AMT |  |
| 38 | 과세 | ADD_TAX_AMT |  |
| 39 | 비과세 | ADD_NAX_AMT |  |
| 40 | 공제 | MIS_TAX_AMT |  |
| 40 | 과세 | MIS_TAX_AMT |  |
| 41 | 비과세 | MIS_NAX_AMT |  |
| 42 | 입금계좌 | 계좌번호 |  |
| 42 | 계좌번호 | 계좌번호 |  |
| 43 | 은행명 | 은행명 |  |
| 44 | 예금주 | 예금주 |  |
|  | No |  |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 수수료종류 | ACCITEMNAME |  |
| 2 | 원수사 | ISRCORPNM |  |
| 3 | 증권번호 | CONTACTNO |  |
| 4 | 도래회차 | NEXT_TIMES |  |
| 5 | 납입회차 | PAIDTIMES |  |
| 6 | 상태 | CONTRACT_ST |  |
| 7 | 계약자 | CONTACTORNM |  |
| 8 | 보험료 | MON_PREMIUM |  |
| 9 | 지급수수료 | PAY_CHARGE |  |
| 10 | 성과수수료 | OR_PREMIUM |  |
| 11 | 건수 | REC_COUNT |  |
| 12 | 환산(수정)P | ADT_PREMIUM |  |
| 13 | K율 | K_RATE | 0.00 |
| 14 | 가산율 | A_RATE | 0.00 |
| 15 | K성적 | K_PREMIUM |  |
| 16 | 비고 | BIGO |  |
|  | No |  |  |

### Buttons (9)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **명세출력** → `fn_reportPrint`
- `btn_02`: **전체출력** → `fn_reportPrint`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[required]** `Base.isEmpty(sNo_emp)&&Base.isEmpty(aData[0].code)` → 조회할 조직을 선택하세요
- **[range]** `sMoney <= 0` → 명세 내역이 없습니다.
- **[required]** `Base.isEmpty(sNO_EMP)` → 명세 내역이 없습니다.
