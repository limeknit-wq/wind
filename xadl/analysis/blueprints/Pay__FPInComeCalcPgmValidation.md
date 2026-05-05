# Pay\FPInComeCalcPgmValidation.xfdl

## API Calls (1)

**1. line 121** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_tams=ds_output1

## DTOs (Datasets)

### `ds_input` (8 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 255 |
| 사원코드 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 회차s | INT | 256 |
| 회차e | INT | 256 |
| 조회구분 | STRING | 256 |

### `ds_input2` (2 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 사원코드 | STRING | 256 |

### `ds_kgamain` (33 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 6 |
| ACCITEMCODE | STRING | 10 |
| NO_EMP | STRING | 10 |
| SEQNO | STRING | 20 |
| CD_BRANCH | STRING | 10 |
| LONGSHORT_GB | STRING | 10 |
| CONTRACT_GB | STRING | 10 |
| ISRCORPCD | STRING | 10 |
| CONTACTNO | STRING | 20 |
| PAIDTIMES | INT | 6 |
| NM_KORNAME | STRING | 30 |
| DT_CONTRACT | STRING | 8 |
| NEXT_TIMES | INT | 6 |
| CONTRACT_ST | STRING | 10 |
| PAY_METHOD | STRING | 10 |
| INSUR_AND_CAR | STRING | 100 |
| BOJONG_CODE | STRING | 10 |
| MON_PREMIUM | BIGDECIMAL | 20 |
| ADT_PREMIUM | BIGDECIMAL | 20 |
| ISR_CHARGE | BIGDECIMAL | 20 |
| DT_REORG | STRING | 6 |
| K_RATE | BIGDECIMAL | 12 |
| A_RATE | BIGDECIMAL | 12 |
| K_PREMIUM | BIGDECIMAL | 20 |
| PAY_RATE | BIGDECIMAL | 12 |
| DELAY_RATE | BIGDECIMAL | 12 |
| PAY_CHARGE | BIGDECIMAL | 20 |
| CD_PAYTYPE | STRING | 10 |
| YN_TARGET | STRING | 1 |
| NO_REGIST | STRING | 10 |
| DT_REGIST | STRING | 23 |
| NO_MODIFY | STRING | 10 |
| DT_MODIFY | STRING | 23 |

### `ds_person` (7 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 50 |
| 데이터변경상태 | STRING | 2 |
| 마감여부 | STRING | 2 |

### `ds_tams` (48 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 6 |
| ACCITEMCODE | STRING | 10 |
| NO_EMP | STRING | 10 |
| 사원명 | STRING | 256 |
| SEQNO | STRING | 20 |
| CD_BRANCH | STRING | 10 |
| NM_TEXT | STRING | 256 |
| LONGSHORT_GB | STRING | 10 |
| CONTRACT_GB | STRING | 10 |
| ISRCORPCD | STRING | 10 |
| CONTACTNO | STRING | 20 |
| PAIDTIMES | INT | 6 |
| NM_KORNAME | STRING | 30 |
| DT_CONTRACT | STRING | 8 |
| NEXT_TIMES | INT | 6 |
| CONTRACT_ST | STRING | 10 |
| PAY_METHOD | STRING | 10 |
| INSUR_AND_CAR | STRING | 100 |
| BOJONG_CODE | STRING | 10 |
| MON_PREMIUM | BIGDECIMAL | 20 |
| ADT_PREMIUM | BIGDECIMAL | 20 |
| ISR_CHARGE | BIGDECIMAL | 20 |
| DT_REORG | STRING | 6 |
| K_RATE | BIGDECIMAL | 12 |
| A_RATE | BIGDECIMAL | 12 |
| K_PREMIUM | BIGDECIMAL | 20 |
| PAY_RATE | BIGDECIMAL | 12 |
| DELAY_RATE | BIGDECIMAL | 12 |
| PAY_CHARGE | BIGDECIMAL | 20 |
| CD_PAYTYPE | STRING | 10 |
| YN_TARGET | STRING | 1 |
| NO_REGIST | STRING | 10 |
| DT_REGIST | STRING | 23 |
| NO_MODIFY | STRING | 10 |
| DT_MODIFY | STRING | 23 |
| NEW_MON_PREMIUM | STRING | 256 |
| NEW_ADT_PREMIUM | STRING | 256 |
| NEW_K_RATE | STRING | 256 |
| NEW_K_PREMIUM | STRING | 256 |
| NEW_PAY_RATE | STRING | 256 |
| NEW_PAY_CHARGE | STRING | 256 |
| NEW_CD_PAYTYPE | STRING | 256 |
| NEW_CONTRACT_ST | STRING | 256 |
| NEW_ISR_CHARGE | STRING | 256 |
| 점포명 | STRING | 256 |
| 적용시작일자 | STRING | 256 |
| 정산대상여부 | STRING | 256 |
| 계약일자 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (24)
- `stc_40`: 15
- `st_STitle`: FP수수료 검증
- `sta_dept`: 업적년월
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_01`: 10
- `sta_cdAuthority03`: 3rd
- `stc_02`: 15
- `stc_03`: 15
- `sta_dept00`: 조직
- `stc_04`: 5
- `stc_05`: 20
- `sta_FP`: 증권번호
- `stc_06`: 15
- `sta_FP00`: 사원번호
- `stc_07`: 15
- `stc_08`: 15
- `stc_10`: 15
- `Static00`: ~
- `stc_11`: 15
- `sta_cdJobres`: 회차
- `sta_cdAuthority02`: 2nd
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (7)
- **Edit** (4): Edit00, Edit01, edt_Time_s, edt_Time_e
- **Combo** (1): Combo00
- **Radio** (2): Radio00, Radio01

### Combo/Radio Options
- **Radio00** (Radio): L=생보 | N=손보 | C=전체
- **Radio01** (Radio): ALL=전체 | NO=틀린것만

### UI ↔ Dataset Bindings (2)
- `div_search.Edit00.value` ↔ `ds_output1.ENTRY_DATE`
- `div_search.Edit01.value` ↔ `ds_output1.ENTRY_DATE`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 수수료항목코드
 IS71 | ACCITEMCODE |  |
| 2 | 사원
 번호 | NO_EMP |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 지점명 | 점포명 |  |
| 5 | 장단
 구분 | LONGSHORT_GB |  |
| 6 | 계약
 구분 | CONTRACT_GB |  |
| 7 | 보험사 | ISRCORPCD |  |
| 8 | 증권번호 | CONTACTNO |  |
| 9 | 회차 | PAIDTIMES |  |
| 10 | 사원명 | NM_KORNAME |  |
| 11 | 계약일자 | DT_CONTRACT |  |
| 12 | 도래
 회차 | NEXT_TIMES |  |
| 13 | 계약
 상태 | CONTRACT_ST |  |
| 14 | 납입
 방법 | PAY_METHOD |  |
| 15 | 상품명
 차량번호 | INSUR_AND_CAR |  |
| 16 | 보종
 코드 | BOJONG_CODE |  |
| 17 | 보험료 | MON_PREMIUM |  |
| 18 | 환산
 수정P
 일반화재
 총수수료 | ADT_PREMIUM |  |
| 19 | 보험사
 지급액 | ISR_CHARGE |  |
| 20 | 개편
 년월 | DT_REORG |  |
| 21 | K율 | K_RATE | 0.00 |
| 22 | 가산율 | A_RATE | 0.00 |
| 23 | K성적 | K_PREMIUM |  |
| 24 | 지급
 환수
 부활율 | PAY_RATE | 0.00 |
| 25 | 연체율 | DELAY_RATE | 0.00 |
| 26 | 지급
 환수
 부활
 자동차
 수수료 | PAY_CHARGE |  |
| 27 | 정산지급
 타입 | CD_PAYTYPE |  |
| 28 | 정산
 대상
 여부 | YN_TARGET |  |
| 29 | 검증데이터 | NEW_MON_PREMIUM |  |
| 29 | 보험료 | NEW_MON_PREMIUM |  |
| 30 | 환산
 수정P
 일반화재
 총수수료 | NEW_ADT_PREMIUM |  |
| 31 | 보험사
 지급액 | NEW_ISR_CHARGE |  |
| 32 | K율 | NEW_K_RATE | 0.00 |
| 33 | K성적 | NEW_K_PREMIUM |  |
| 34 | 지급
 환수
 부활율 | NEW_PAY_RATE | 0.00 |
| 35 | 지급
 환수
 부활
 자동차
 수수료 | NEW_PAY_CHARGE |  |
| 36 | 정산지급
 타입 | NEW_CD_PAYTYPE |  |
| 37 | 정산
 대상
 여부 | 정산대상여부 |  |
| 38 | 계약
 구분 | NEW_CONTRACT_ST |  |
| 39 | 계약
 일자 | 계약일자 |  |
| 40 | 적용
 시작
 일자 | 적용시작일자 |  |
| 41 | 점포명 | 점포명 |  |
|  | 원본데이터 | ACCYYMM |  |
|  | 원본데이터 | ACCYYMM |  |
|  | 업적
 년월 | ACCYYMM |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
