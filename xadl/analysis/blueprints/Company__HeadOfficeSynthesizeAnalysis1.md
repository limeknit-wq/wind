# Company\HeadOfficeSynthesizeAnalysis1.xfdl

## API Calls (2)

**1. line 62** — callback: `fn_afterSearch`
- args: `fv_args`
- outDatasets: "=ds_output"

**2. line 181** — callback: `fn_afterBatch`
- args: `"점포코드="+sDeptCd+" 업적년월="+sDate+" 등록사원코드="+gv_userId`

## DTOs (Datasets)

### `ds_list` (83 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 256 |
| NM_REGION | STRING | 256 |
| CD_REGION | STRING | 256 |
| NM_DIVISION | STRING | 256 |
| CD_DIVISION | STRING | 256 |
| NM_BRANCH | STRING | 256 |
| CD_BRANCH | STRING | 256 |
| NO_SORT1 | STRING | 256 |
| NO_SORT2 | STRING | 256 |
| ROW_LEVEL | STRING | 256 |
| ROW_NUM | STRING | 256 |
| T01_F01 | STRING | 256 |
| T01_F02 | STRING | 256 |
| T01_F03 | STRING | 256 |
| T01_F04 | STRING | 256 |
| T01_F05 | STRING | 256 |
| T01_F06 | STRING | 256 |
| T01_F07 | STRING | 256 |
| T01_F08 | STRING | 256 |
| T01_F09 | STRING | 256 |
| T01_F10 | STRING | 256 |
| T01_F11 | STRING | 256 |
| T01_F12 | STRING | 256 |
| T01_F13 | STRING | 256 |
| T01_F14 | STRING | 256 |
| T01_F15 | STRING | 256 |
| T01_F16 | STRING | 256 |
| T01_F17 | STRING | 256 |
| T01_F18 | STRING | 256 |
| T01_F19 | STRING | 256 |
| T01_F20 | STRING | 256 |
| T01_F21 | STRING | 256 |
| T01_F22 | STRING | 256 |
| T01_F23 | STRING | 256 |
| T01_F24 | STRING | 256 |
| LBULPAN_TOT | STRING | 256 |
| T01_F25 | STRING | 256 |
| T01_F26 | STRING | 256 |
| T01_F27 | STRING | 256 |
| T01_F28 | STRING | 256 |
| FBULPAN_TOT | STRING | 256 |
| T01_F29 | STRING | 256 |
| T01_F30 | STRING | 256 |
| T01_F31 | STRING | 256 |
| T01_F32 | STRING | 256 |
| T01_F33 | STRING | 256 |
| FPIPBO_CNT | STRING | 256 |
| T01_F34 | STRING | 256 |
| T01_F35 | STRING | 256 |
| T01_F36 | STRING | 256 |
| T01_F37 | STRING | 256 |
| T01_F38 | STRING | 256 |
| FPIPBO_TOT | STRING | 256 |
| T01_F39 | STRING | 256 |
| T01_F40 | STRING | 256 |
| T01_F41 | STRING | 256 |
| T01_F42 | STRING | 256 |
| BRIPBO_TOT | STRING | 256 |
| T01_F43 | STRING | 256 |
| T01_F44 | STRING | 256 |
| T01_F45 | STRING | 256 |
| T01_F46 | STRING | 256 |
| T01_F47 | STRING | 256 |
| T01_F48 | STRING | 256 |
| T01_F49 | STRING | 256 |
| T01_F50 | STRING | 256 |
| T01_F51 | STRING | 256 |
| T01_F52 | STRING | 256 |
| T01_F53 | STRING | 256 |
| T01_F54 | STRING | 256 |
| T01_F55 | STRING | 256 |
| T01_F56 | STRING | 256 |
| T01_F57 | STRING | 256 |
| T01_F58 | STRING | 256 |
| T01_F59 | STRING | 256 |
| T01_F60 | STRING | 256 |
| T01_F61 | STRING | 256 |
| T01_F62 | STRING | 256 |
| T01_F63 | STRING | 256 |
| T01_F64 | STRING | 256 |
| GADONG_RATE | STRING | 256 |
| JEONGCH_RATE | STRING | 256 |
| YN_CLOSE | STRING | 256 |

### `ds_list1` (83 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 256 |
| NM_REGION | STRING | 256 |
| CD_REGION | STRING | 256 |
| NM_DIVISION | STRING | 256 |
| CD_DIVISION | STRING | 256 |
| NM_BRANCH | STRING | 256 |
| CD_BRANCH | STRING | 256 |
| NO_SORT1 | STRING | 256 |
| NO_SORT2 | STRING | 256 |
| ROW_LEVEL | STRING | 256 |
| ROW_NUM | STRING | 256 |
| T01_F01 | STRING | 256 |
| T01_F02 | STRING | 256 |
| T01_F03 | STRING | 256 |
| T01_F04 | STRING | 256 |
| T01_F05 | STRING | 256 |
| T01_F06 | STRING | 256 |
| T01_F07 | STRING | 256 |
| T01_F08 | STRING | 256 |
| T01_F09 | STRING | 256 |
| T01_F10 | STRING | 256 |
| T01_F11 | STRING | 256 |
| T01_F12 | STRING | 256 |
| T01_F13 | STRING | 256 |
| T01_F14 | STRING | 256 |
| T01_F15 | STRING | 256 |
| T01_F16 | STRING | 256 |
| T01_F17 | STRING | 256 |
| T01_F18 | STRING | 256 |
| T01_F19 | STRING | 256 |
| T01_F20 | STRING | 256 |
| T01_F21 | STRING | 256 |
| T01_F22 | STRING | 256 |
| T01_F23 | STRING | 256 |
| T01_F24 | STRING | 256 |
| LBULPAN_TOT | STRING | 256 |
| T01_F25 | STRING | 256 |
| T01_F26 | STRING | 256 |
| T01_F27 | STRING | 256 |
| T01_F28 | STRING | 256 |
| FBULPAN_TOT | STRING | 256 |
| T01_F29 | STRING | 256 |
| T01_F30 | STRING | 256 |
| T01_F31 | STRING | 256 |
| T01_F32 | STRING | 256 |
| T01_F33 | STRING | 256 |
| FPIPBO_CNT | STRING | 256 |
| T01_F34 | STRING | 256 |
| T01_F35 | STRING | 256 |
| T01_F36 | STRING | 256 |
| T01_F37 | STRING | 256 |
| T01_F38 | STRING | 256 |
| FPIPBO_TOT | STRING | 256 |
| T01_F39 | STRING | 256 |
| T01_F40 | STRING | 256 |
| T01_F41 | STRING | 256 |
| T01_F42 | STRING | 256 |
| BRIPBO_TOT | STRING | 256 |
| T01_F43 | STRING | 256 |
| T01_F44 | STRING | 256 |
| T01_F45 | STRING | 256 |
| T01_F46 | STRING | 256 |
| T01_F47 | STRING | 256 |
| T01_F48 | STRING | 256 |
| T01_F49 | STRING | 256 |
| T01_F50 | STRING | 256 |
| T01_F51 | STRING | 256 |
| T01_F52 | STRING | 256 |
| T01_F53 | STRING | 256 |
| T01_F54 | STRING | 256 |
| T01_F55 | STRING | 256 |
| T01_F56 | STRING | 256 |
| T01_F57 | STRING | 256 |
| T01_F58 | STRING | 256 |
| T01_F59 | STRING | 256 |
| T01_F60 | STRING | 256 |
| T01_F61 | STRING | 256 |
| T01_F62 | STRING | 256 |
| T01_F63 | STRING | 256 |
| T01_F64 | STRING | 256 |
| GADONG_RATE | STRING | 256 |
| JEONGCH_RATE | STRING | 256 |
| YN_CLOSE | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (17)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_23`: 5
- `stc_04`: 10
- `sta_state`: 기준년월
- `stc_00`: 15
- `stc_02`: 15
- `stc_07`: 15
- `sta_ynRetire02`: 조회기준
- `stc_01`: 20
- `stc_03`: 15
- `sta_ynRetire`: 조회기간
- `stc_10`: 15
- `stc_05`: 15
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (1)
- **Radio** (1): Radio01

### Combo/Radio Options
- **Radio01** (Radio): A=본부별 | B=지사별 | C=지점별

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 기준년월 | NM_REGION |  |
| 1 | 본부 | NM_REGION |  |
| 2 | 소속 | NM_DIVISION |  |
| 2 | NO | NM_DIVISION |  |
| 2 | 지사 | NM_DIVISION |  |
| 3 | 본부 | NM_BRANCH |  |
| 3 | 지점 | NM_BRANCH |  |
| 4 | 지사 | T01_F01 |  |
| 4 | 생보 신계약 | T01_F01 |  |
| 4 | 건수 | T01_F01 |  |
| 5 | 지점 | T01_F02 |  |
| 5 | 보험료 | T01_F02 |  |
| 6 | 생보 신계약 | T01_F03 |  |
| 6 | 건수 | T01_F03 |  |
| 6 | 수수료 | T01_F03 |  |
| 7 | 보험료 | T01_F04 |  |
| 7 | 손보 신계약 | T01_F04 |  |
| 7 | 건수 | T01_F04 |  |
| 8 | 수수료 | T01_F05 |  |
| 8 | 보험료 | T01_F05 |  |
| 9 | 손보 신계약 | T01_F06 |  |
| 9 | 건수 | T01_F06 |  |
| 9 | 수수료 | T01_F06 |  |
| 10 | 보험료 | T01_F07 |  |
| 10 | 생보 유지 | T01_F07 |  |
| 10 | 건수 | T01_F07 |  |
| 11 | 수수료 | T01_F08 |  |
| 11 | 보험료 | T01_F08 |  |
| 12 | 생보 유지 | T01_F09 |  |
| 12 | 건수 | T01_F09 |  |
| 12 | 수수료 | T01_F09 |  |
| 13 | 보험료 | T01_F10 |  |
| 13 | 손보 유지 | T01_F10 |  |
| 13 | 건수 | T01_F10 |  |
| 14 | 수수료 | T01_F11 |  |
| 14 | 보험료 | T01_F11 |  |
| 15 | 손보 유지 | T01_F12 |  |
| 15 | 건수 | T01_F12 |  |
| 15 | 수수료 | T01_F12 |  |
| 16 | 보험료 | T01_F14 |  |
| 16 | 설계사 | T01_F14 |  |
| 16 | 신규 | T01_F14 |  |
| 17 | 수수료 | T01_F15 |  |
| 17 | 말소 | T01_F15 |  |
| 18 | 설계사 | T01_F47 |  |
| 18 | 전월말 | T01_F47 |  |
| 18 | 기준
 설계사 | T01_F47 |  |
| 19 | 신규 | T01_F48 |  |
| 19 | 비가동
 설계사 | T01_F48 |  |
| 20 | 말소 | T01_F17 |  |
| 20 | 가동 | T01_F17 |  |
| 21 | 당월말 | T01_F46 |  |
| 21 | 전년
 동월
 신규 | T01_F46 |  |
| 22 | 기준
 설계사 | T01_F49 |  |
| 22 | 전년
 동월
 재적 | T01_F49 |  |
| 23 | 비가동
 설계사 | T01_F18 |  |
| 23 | 정착 | T01_F18 |  |
| 24 | 가동 | T01_F50 |  |
| 24 | 비가동 설계사 전환 | T01_F50 |  |
| 24 | 비가동 | T01_F50 |  |
| 25 | 전년
 동월
 신규 | T01_F51 |  |
| 25 | 가동
 전환 | T01_F51 |  |
| 26 | 전년
 동월
 재적 | T01_F52 | 0.00 |
| 26 | 전환율 | T01_F52 | 0.00 |
| 27 | 정착 | T01_F19 |  |
| 27 | 환수수수료 | T01_F19 |  |
| 28 | 비가동 설계사 전환 | T01_F20 |  |
| 28 | 비가동 | T01_F20 |  |
| 28 | 수수료합계 | T01_F20 |  |
| 29 | 가동
 전환 | T01_F21 |  |
| 29 | 불완전판매건수 생보 | T01_F21 |  |
| 29 | 품보 | T01_F21 |  |
| 30 | 전환율 | T01_F22 |  |
| 30 | 민원해지 | T01_F22 |  |
| 31 | 생보만 등록한 설계사 | T01_F23 |  |
| 31 | 신규 | T01_F23 |  |
| 31 | 무효 | T01_F23 |  |
| 32 | 정착 | T01_F24 |  |
| 32 | 청약철회 | T01_F24 |  |
| 33 | 정착률 | LBULPAN_TOT |  |
| 33 | 불판계 | LBULPAN_TOT |  |
| 34 | 손보만 등록한 설계사 | T01_F25 |  |
| 34 | 신규 | T01_F25 |  |
| 34 | 불완전판매 손보 | T01_F25 |  |
| 34 | 품보 | T01_F25 |  |
| 35 | 정착 | T01_F26 |  |
| 35 | 민원해지 | T01_F26 |  |
| 36 | 정착률 | T01_F27 |  |
| 36 | 무효 | T01_F27 |  |
| 37 | 생보 전체 등록한 설계사 | T01_F28 |  |
| 37 | 신규 | T01_F28 |  |
| 37 | 청약철회 | T01_F28 |  |
| 38 | 정착 | FBULPAN_TOT |  |
| 38 | 불판계 | FBULPAN_TOT |  |
| 39 | 정착률 | T01_F29 |  |
| 39 | 설계사 입보 건수 | T01_F29 |  |
| 39 | 보증보험 | T01_F29 |  |
| 40 | 손보 전체 등록한 설계사 | T01_F30 |  |
| 40 | 신규 | T01_F30 |  |
| 40 | 질권 | T01_F30 |  |
| 41 | 정착 | T01_F31 |  |
| 41 | 근저당 | T01_F31 |  |
| 42 | 정착률 | T01_F32 |  |
| 42 | 공증 | T01_F32 |  |
| 43 | 환수수수료 | T01_F33 |  |
| 43 | 무 | T01_F33 |  |
| 44 | 수수료합계 | FPIPBO_CNT |  |
| 44 | 계 | FPIPBO_CNT |  |
| 45 | 불완전판매건수 생보 | T01_F34 |  |
| 45 | 품보 | T01_F34 |  |
| 45 | 설계사 입보 금액 | T01_F34 |  |
| 45 | 보증보험 | T01_F34 |  |
| 46 | 민원해지 | T01_F35 |  |
| 46 | 질권 | T01_F35 |  |
| 47 | 무효 | T01_F36 |  |
| 47 | 근저당 | T01_F36 |  |
| 48 | 청약철회 | T01_F37 |  |
| 48 | 공증 | T01_F37 |  |
| 49 | 불판계 | T01_F38 |  |
| 49 | 무 | T01_F38 |  |
| 50 | 불완전판매 손보 | FPIPBO_TOT |  |
| 50 | 품보 | FPIPBO_TOT |  |
| 50 | 계 | FPIPBO_TOT |  |
| 51 | 민원해지 | T01_F39 |  |
| 51 | 점포장 입보 | T01_F39 |  |
| 51 | 질권 | T01_F39 |  |
| 52 | 무효 | T01_F40 |  |
| 52 | 근저당 | T01_F40 |  |
| 53 | 청약철회 | T01_F41 |  |
| 53 | 은행예적금 | T01_F41 |  |
| 54 | 불판계 | T01_F42 |  |
| 54 | 무 | T01_F42 |  |
| 55 | 설계사 입보 건수 | BRIPBO_TOT |  |
| 55 | 보증보험 | BRIPBO_TOT |  |
| 55 | 계 | BRIPBO_TOT |  |
| 56 | 질권 | T01_F43 |  |
| 56 | 담보 내역 | T01_F43 |  |
| 56 | 입보액 | T01_F43 |  |
| 57 | 근저당 | T01_F44 |  |
| 57 | 위험충당금 | T01_F44 |  |
| 58 | 공증 | T01_F45 |  |
| 58 | 유지수수료
 직평균20% | T01_F45 |  |
| 59 | 무 | GADONG_RATE | 0.00 |
| 59 | 가동률 | GADONG_RATE | 0.00 |
| 60 | 계 | JEONGCH_RATE | 0.00 |
| 60 | 정착률 | JEONGCH_RATE | 0.00 |
| 61 | 설계사 입보 금액 | T01_F34 |  |
| 61 | 보증보험 | T01_F34 |  |
| 62 | 질권 | T01_F35 |  |
| 63 | 근저당 | T01_F36 |  |
| 64 | 공증 | T01_F37 |  |
| 65 | 무 | T01_F38 |  |
| 66 | 계 | FPIPBO_TOT |  |
| 67 | 점포장 입보 | T01_F39 |  |
| 67 | 질권 | T01_F39 |  |
| 68 | 근저당 | T01_F40 |  |
| 69 | 은행예적금 | T01_F41 |  |
| 70 | 무 | T01_F42 |  |
| 71 | 계 | BRIPBO_TOT |  |
| 72 | 담보 내역 | T01_F43 |  |
| 72 | 입보액 | T01_F43 |  |
| 73 | 위험충당금 | T01_F44 |  |
| 74 | 유지수수료
 직평균20% | T01_F45 |  |
| 75 | 가동률 | GADONG_RATE | 0.00 |
| 76 | 정착률 | JEONGCH_RATE | 0.00 |
|  | NO | ROW_NUM |  |
|  | 소속 | ROW_NUM |  |
|  | NO | ROW_NUM |  |

### Buttons (8)
- `btn_01`: **자료생성** → `btn_01_onclick`
- `btn_02`: **등록 마감** → `div_search_btn_02_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
