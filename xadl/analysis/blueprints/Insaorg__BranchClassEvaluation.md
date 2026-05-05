# Insaorg\BranchClassEvaluation.xfdl

## API Calls (4)

**1. line 105** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output", ds_list01=ds_output01

**2. line 122** — callback: `fn_afterSearchYear`
- inDatasets: ds_input=ds_input
- outDatasets: ds_listYear=ds_output

**3. line 175** — callback: `fn_afterSave`
- args: `"MOD=U NO_REGIST="+gv_userId`
- inDatasets: ds_input=ds_list:U

**4. line 217** — callback: `fn_afterGradeUpdate`
- inDatasets: ds_input=ds_input:U

## DTOs (Datasets)

### `ds_input` (8 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 255 |
| 평가년도 | STRING | 255 |
| 분기 | STRING | 255 |
| 탭 | STRING | 255 |
| RECEIVE_STS1 | STRING | 256 |
| RECEIVE_STS2 | STRING | 256 |
| RECEIVE_STS3 | STRING | 256 |
| NO_REGIST | STRING | 256 |

### `ds_list` (57 cols)

| Column | Type | Size |
|---|---|---|
| EVAL_YYYY | STRING | 256 |
| QUARTER | STRING | 256 |
| CD_REGION | STRING | 256 |
| NM_REGION | STRING | 256 |
| CD_DIVISION | STRING | 256 |
| CD_BRANCH | STRING | 256 |
| NM_BRANCH | STRING | 256 |
| NM_DIVISION | STRING | 256 |
| DT_BIRTH | STRING | 256 |
| BR_GUBUN | STRING | 256 |
| SALES_MON | STRING | 256 |
| EVAL_MON | STRING | 256 |
| ROW_NUM | STRING | 256 |
| B_MON1 | BIGDECIMAL | 256 |
| B_MON2 | BIGDECIMAL | 256 |
| B_MON3 | BIGDECIMAL | 256 |
| B_AVER | BIGDECIMAL | 256 |
| U_MON1 | BIGDECIMAL | 256 |
| U_MON2 | BIGDECIMAL | 256 |
| U_MON3 | BIGDECIMAL | 256 |
| U_AVER | BIGDECIMAL | 256 |
| M_MON1 | BIGDECIMAL | 256 |
| M_MON2 | BIGDECIMAL | 256 |
| M_MON3 | BIGDECIMAL | 256 |
| M_AVER | BIGDECIMAL | 256 |
| S_MON1 | BIGDECIMAL | 256 |
| S_MON2 | BIGDECIMAL | 256 |
| S_MON3 | BIGDECIMAL | 256 |
| S_AVER | BIGDECIMAL | 256 |
| C_MON1 | BIGDECIMAL | 256 |
| C_MON2 | BIGDECIMAL | 256 |
| C_MON3 | BIGDECIMAL | 256 |
| C_AVER | BIGDECIMAL | 256 |
| U_RAT1 | BIGDECIMAL | 256 |
| U_RAT2 | BIGDECIMAL | 256 |
| U_RAT3 | BIGDECIMAL | 256 |
| U_RATA | BIGDECIMAL | 256 |
| N_CNT1 | BIGDECIMAL | 256 |
| N_CNT2 | BIGDECIMAL | 256 |
| N_CNT3 | BIGDECIMAL | 256 |
| N_CNTTOT | BIGDECIMAL | 256 |
| B_CNT1 | BIGDECIMAL | 256 |
| B_CNT2 | BIGDECIMAL | 256 |
| B_CNT3 | BIGDECIMAL | 256 |
| B_CNTTOT | BIGDECIMAL | 256 |
| BN_RATE | BIGDECIMAL | 256 |
| CUR_GRADE | STRING | 256 |
| EVAL_U | STRING | 256 |
| EVAL_M | STRING | 256 |
| EVAL_S | STRING | 256 |
| EVAL_R | STRING | 256 |
| EVAL_SCORE | STRING | 256 |
| YN_ACHIEVE | STRING | 256 |
| EVAL_GRADE | STRING | 256 |
| SAL_GRADE | STRING | 256 |
| MON_GRADE | STRING | 256 |
| APY_GRADE | STRING | 256 |

### `ds_list01` (57 cols)

| Column | Type | Size |
|---|---|---|
| EVAL_YYYY | STRING | 256 |
| QUARTER | STRING | 256 |
| CD_REGION | STRING | 256 |
| NM_REGION | STRING | 256 |
| CD_DIVISION | STRING | 256 |
| NM_DIVISION | STRING | 256 |
| CD_BRANCH | STRING | 256 |
| NM_BRANCH | STRING | 256 |
| DT_BIRTH | STRING | 256 |
| BR_GUBUN | STRING | 256 |
| SALES_MON | STRING | 256 |
| EVAL_MON | STRING | 256 |
| ROW_NUM | STRING | 256 |
| B_MON1 | STRING | 256 |
| B_MON2 | STRING | 256 |
| B_MON3 | STRING | 256 |
| B_AVER | STRING | 256 |
| U_MON1 | STRING | 256 |
| U_MON2 | STRING | 256 |
| U_MON3 | STRING | 256 |
| U_AVER | STRING | 256 |
| M_MON1 | STRING | 256 |
| M_MON2 | STRING | 256 |
| M_MON3 | STRING | 256 |
| M_AVER | STRING | 256 |
| S_MON1 | STRING | 256 |
| S_MON2 | STRING | 256 |
| S_MON3 | STRING | 256 |
| S_AVER | STRING | 256 |
| C_MON1 | STRING | 256 |
| C_MON2 | STRING | 256 |
| C_MON3 | STRING | 256 |
| C_AVER | STRING | 256 |
| U_RAT1 | STRING | 256 |
| U_RAT2 | STRING | 256 |
| U_RAT3 | STRING | 256 |
| U_RATA | STRING | 256 |
| N_CNT1 | STRING | 256 |
| N_CNT2 | STRING | 256 |
| N_CNT3 | STRING | 256 |
| N_CNTTOT | STRING | 256 |
| B_CNT1 | STRING | 256 |
| B_CNT2 | STRING | 256 |
| B_CNT3 | STRING | 256 |
| B_CNTTOT | STRING | 256 |
| BN_RATE | STRING | 256 |
| CUR_GRADE | STRING | 256 |
| EVAL_U | STRING | 256 |
| EVAL_M | STRING | 256 |
| EVAL_S | STRING | 256 |
| EVAL_R | STRING | 256 |
| EVAL_SCORE | STRING | 256 |
| YN_ACHIEVE | STRING | 256 |
| EVAL_GRADE | STRING | 256 |
| SAL_GRADE | STRING | 256 |
| MON_GRADE | STRING | 256 |
| APY_GRADE | STRING | 256 |

### `ds_listYear` (37 cols)

| Column | Type | Size |
|---|---|---|
| EVAL_YYYY | STRING | 256 |
| CD_REGION | STRING | 256 |
| NM_REGION | STRING | 256 |
| CD_DIVISION | STRING | 256 |
| NM_DIVISION | STRING | 256 |
| B_QUARTER1 | STRING | 256 |
| B_QUARTER2 | STRING | 256 |
| B_QUARTER3 | STRING | 256 |
| B_QUARTER4 | STRING | 256 |
| U_QUARTER1 | STRING | 256 |
| U_QUARTER2 | STRING | 256 |
| U_QUARTER3 | STRING | 256 |
| U_QUARTER4 | STRING | 256 |
| M_QUARTER1 | STRING | 256 |
| M_QUARTER2 | STRING | 256 |
| M_QUARTER3 | STRING | 256 |
| M_QUARTER4 | STRING | 256 |
| S_QUARTER1 | STRING | 256 |
| S_QUARTER2 | STRING | 256 |
| S_QUARTER3 | STRING | 256 |
| S_QUARTER4 | STRING | 256 |
| C_QUARTER1 | STRING | 256 |
| C_QUARTER2 | STRING | 256 |
| C_QUARTER3 | STRING | 256 |
| C_QUARTER4 | STRING | 256 |
| R_QUARTER1 | STRING | 256 |
| R_QUARTER2 | STRING | 256 |
| R_QUARTER3 | STRING | 256 |
| R_QUARTER4 | STRING | 256 |
| Y_QUARTER1 | STRING | 256 |
| Y_QUARTER2 | STRING | 256 |
| Y_QUARTER3 | STRING | 256 |
| Y_QUARTER4 | STRING | 256 |
| GRADE1 | STRING | 256 |
| GRADE2 | STRING | 256 |
| GRADE3 | STRING | 256 |
| GRADE4 | STRING | 256 |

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

### Labels (18)
- `stc_40`: 15
- `st_STitle`: 점포(지점단위)등급 사정평가 내역
- `stc_00`: 3
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 5
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority00`: 평가년도
- `stc_01`: 10
- `stc_04`: 15
- `stc_03`: 5
- `sta_cdAuthority01`: 정산여부
- `stc_05`: 15
- `sta_cdAuthority03`: 3rd
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_cdAuthority02`: 2nd
- `sta_cdAuthority04`: 1st

### Input Controls (3)
- **Combo** (3): Combo00, Combo01, Combo02

### Combo/Radio Options
- **Combo00** (Combo): S=정산 | 0=접수
- **Combo01** (Combo): S=정산 | 0=접수
- **Combo02** (Combo): S=정산 | 0=접수

### UI ↔ Dataset Bindings (3)
- `div_search.Combo00.value` ↔ `ds_input.RECEIVE_STS1`
- `div_search.Combo01.value` ↔ `ds_input.RECEIVE_STS2`
- `div_search.Combo02.value` ↔ `ds_input.RECEIVE_STS3`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 분기 | NM_REGION |  |
| 1 | 본부 | NM_REGION |  |
| 2 | 본부 | NM_DIVISION |  |
| 2 | 지사 | NM_DIVISION |  |
| 3 | 지사 |  |  |
| 3 | 지점 |  |  |
| 4 | 지점 | B_QUARTER1 | #,### |
| 4 | 조직(업적년월) | B_QUARTER1 | #,### |
| 4 | 재적 분기별 평균 | B_QUARTER1 | #,### |
| 4 | 1분기 | B_QUARTER1 | #,### |
| 5 | 개설월 | B_QUARTER2 |  |
| 5 | 2분기 | B_QUARTER2 |  |
| 6 | 점포구분 | B_QUARTER3 |  |
| 6 | 3분기 | B_QUARTER3 |  |
| 7 | 개설
 차월 | B_QUARTER4 |  |
| 7 | 4분기 | B_QUARTER4 |  |
| 8 | 평가
 차월 | U_QUARTER1 |  |
| 8 | 유실적 분기별 평균 | U_QUARTER1 |  |
| 8 | 1분기 | U_QUARTER1 |  |
| 9 | 조직(업적년월) | U_QUARTER2 |  |
| 9 | 재적 | U_QUARTER2 |  |
| 9 | 1월 | U_QUARTER2 |  |
| 9 | 2분기 | U_QUARTER2 |  |
| 10 | 2월 | U_QUARTER3 |  |
| 10 | 3분기 | U_QUARTER3 |  |
| 11 | 3월 | U_QUARTER4 |  |
| 11 | 4분기 | U_QUARTER4 |  |
| 12 | 직3개월
 평균 | M_QUARTER1 |  |
| 12 | 업적(업적년월) | M_QUARTER1 |  |
| 12 | 월납P 분기별 평균 | M_QUARTER1 |  |
| 12 | 1분기 | M_QUARTER1 |  |
| 13 | 유실적(업적년월) | M_QUARTER2 |  |
| 13 | 1월 | M_QUARTER2 |  |
| 13 | 2분기 | M_QUARTER2 |  |
| 14 | 2월 | M_QUARTER3 |  |
| 14 | 3분기 | M_QUARTER3 |  |
| 15 | 3월 | M_QUARTER4 |  |
| 15 | 4분기 | M_QUARTER4 |  |
| 16 | 직3개월
 평균 | S_QUARTER1 |  |
| 16 | 총수수료 분기별 평균 | S_QUARTER1 |  |
| 16 | 1분기 | S_QUARTER1 |  |
| 17 | 업적(업적년월) | S_QUARTER2 |  |
| 17 | 월납P | S_QUARTER2 |  |
| 17 | 1월 | S_QUARTER2 |  |
| 17 | 2분기 | S_QUARTER2 |  |
| 18 | 2월 | S_QUARTER3 |  |
| 18 | 3분기 | S_QUARTER3 |  |
| 19 | 3월 | S_QUARTER4 |  |
| 19 | 4분기 | S_QUARTER4 |  |
| 20 | 직3개월
 평균 | R_QUARTER1 | 0.00 |
| 20 | 유지율(업적년월) | R_QUARTER1 | 0.00 |
| 20 | 13회차 유지율 분기별 평균 | R_QUARTER1 | 0.00 |
| 20 | 1분기 | R_QUARTER1 | 0.00 |
| 21 | 총수수료 | R_QUARTER2 | 0.00 |
| 21 | 1월 | R_QUARTER2 | 0.00 |
| 21 | 2분기 | R_QUARTER2 | 0.00 |
| 22 | 2월 | R_QUARTER3 | 0.00 |
| 22 | 3분기 | R_QUARTER3 | 0.00 |
| 23 | 3월 | R_QUARTER4 | 0.00 |
| 23 | 4분기 | R_QUARTER4 | 0.00 |
| 24 | 직3개월
 평균 | GRADE1 |  |
| 24 | 분기별 점포등급(업적년월) | GRADE1 |  |
| 24 | 1분기 | GRADE1 |  |
| 25 | 유지율(업적년월) | GRADE2 |  |
| 25 | 2~13회 합산(%) | GRADE2 |  |
| 25 | 1월 | GRADE2 |  |
| 25 | 2분기 | GRADE2 |  |
| 26 | 2월 | GRADE3 |  |
| 26 | 3분기 | GRADE3 |  |
| 27 | 3월 | GRADE4 |  |
| 27 | 4분기 | GRADE4 |  |
| 28 | 직3개월
 평균 | U_RATA | 0.00 |
| 29 | 불완전판매율 | N_CNT1 |  |
| 29 | 신계약건수 | N_CNT1 |  |
| 29 | 1월 | N_CNT1 |  |
| 30 | 2월 | N_CNT2 |  |
| 31 | 3월 | N_CNT3 |  |
| 32 | 계 | N_CNTTOT |  |
| 33 | 불완전판매건수(발생월) | B_CNT1 |  |
| 33 | 1월 | B_CNT1 |  |
| 34 | 2월 | B_CNT2 |  |
| 35 | 3월 | B_CNT3 |  |
| 36 | 계 | B_CNTTOT |  |
| 37 | 불판율 | BN_RATE | 00.00 |
| 38 | 현
 등급 | CUR_GRADE |  |
| 39 | 업적
 등급 | SAL_GRADE |  |
| 40 | 차월
 적용 | MON_GRADE |  |
| 41 | 업적
 +
 차월 | APY_GRADE |  |
| 42 | 평가
 등급 | EVAL_GRADE |  |
|  | 년도 | EVAL_YYYY |  |
|  | 년도 | EVAL_YYYY |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 분기 | QUARTER |  |
| 2 | 본부 | NM_REGION |  |
| 3 | 지사 | NM_DIVISION |  |
| 4 | 지점 | NM_BRANCH |  |
| 5 | 개설월 | DT_BIRTH |  |
| 6 | 점포구분 | BR_GUBUN |  |
| 7 | 개설
 차월 | SALES_MON |  |
| 8 | 평가
 차월 | EVAL_MON |  |
| 9 | 조직(업적년월) | B_MON1 |  |
| 9 | 재적 | B_MON1 |  |
| 9 | 1월 | B_MON1 |  |
| 10 | 2월 | B_MON2 |  |
| 11 | 3월 | B_MON3 |  |
| 12 | 직3개월
 평균 | B_AVER |  |
| 13 | 유실적(업적년월) | U_MON1 |  |
| 13 | 1월 | U_MON1 |  |
| 14 | 2월 | U_MON2 |  |
| 15 | 3월 | U_MON3 |  |
| 16 | 직3개월
 평균 | U_AVER |  |
| 17 | 업적(업적년월) | M_MON1 |  |
| 17 | 월납P | M_MON1 |  |
| 17 | 1월 | M_MON1 |  |
| 18 | 2월 | M_MON2 |  |
| 19 | 3월 | M_MON3 |  |
| 20 | 직3개월
 평균 | M_AVER |  |
| 21 | 총수수료 | S_MON1 |  |
| 21 | 1월 | S_MON1 |  |
| 22 | 2월 | S_MON2 |  |
| 23 | 3월 | S_MON3 |  |
| 24 | 직3개월
 평균 | S_AVER |  |
| 25 | 유지율(업적년월) | U_RAT1 | 0.00 |
| 25 | 2~13회 합산(%) | U_RAT1 | 0.00 |
| 25 | 1월 | U_RAT1 | 0.00 |
| 26 | 2월 | U_RAT2 | 0.00 |
| 27 | 3월 | U_RAT3 | 0.00 |
| 28 | 직3개월
 평균 | U_RATA | 0.00 |
| 29 | 불완전판매율 | N_CNT1 |  |
| 29 | 신계약건수 | N_CNT1 |  |
| 29 | 1월 | N_CNT1 |  |
| 30 | 2월 | N_CNT2 |  |
| 31 | 3월 | N_CNT3 |  |
| 32 | 계 | N_CNTTOT |  |
| 33 | 불완전판매건수(발생월) | B_CNT1 |  |
| 33 | 1월 | B_CNT1 |  |
| 34 | 2월 | B_CNT2 |  |
| 35 | 3월 | B_CNT3 |  |
| 36 | 계 | B_CNTTOT |  |
| 37 | 불판율 | BN_RATE | 00.00 |
| 38 | 현
 등급 | CUR_GRADE |  |
| 39 | 업적
 등급 | SAL_GRADE |  |
| 40 | 차월
 적용 | MON_GRADE |  |
| 41 | 업적
 +
 차월 | APY_GRADE |  |
| 42 | 평가
 등급 |  |  |
|  | 년도 | EVAL_YYYY |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: ** 평가생성** → `fn_GradeUpdate`
- `btn_02`: **정산여부조회** → `div_search_btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
