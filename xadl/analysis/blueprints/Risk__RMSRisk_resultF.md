# Risk\RMSRisk_resultF.xfdl

## API Calls (3)

**1. line 78** — callback: `fn_afterSearch`
- args: `"기준년월="		+ nDate
		  + " 점포코드="		+ nDeptCD	
		  + " 사원코드="	    + nSaCode	
		  + " 리스크등급="	    + nRiskGbn	
		  + " 당월실적구분="	+ nChkVal`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output", ds_YYMM=ds_output2

**2. line 159** — callback: `fn_afterSearchCode`
- inDatasets: ds_input=
- outDatasets: ds_gubun=ds_output

**3. line 219** — callback: `fn_afterCal`
- args: `"기준년월="		+ nData`
- inDatasets: ds_input=

## DTOs (Datasets)

### `ds_YYMM` (6 cols)

| Column | Type | Size |
|---|---|---|
| yymm1 | STRING | 6 |
| yymm2 | STRING | 6 |
| yymm3 | STRING | 6 |
| yymm4 | STRING | 6 |
| yymm5 | STRING | 6 |
| yymm6 | STRING | 6 |

### `ds_gubun` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 평가등급 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_list` (72 cols)

| Column | Type | Size |
|---|---|---|
| 본부코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 256 |
| MFSCode | STRING | 256 |
| 사원명 | STRING | 256 |
| 직급 | STRING | 256 |
| 재직상태 | STRING | 256 |
| 총점 | STRING | 256 |
| 해당월등급 | STRING | 256 |
| 전월등급 | STRING | 256 |
| 고객평가시책상품_a1 | STRING | 256 |
| 고객평가시책상품_a2 | STRING | 256 |
| 고객평가시책상품_a3 | STRING | 256 |
| 고객평가시책상품_a4 | STRING | 256 |
| 미유지율_b1 | STRING | 256 |
| 미유지율_b2 | STRING | 256 |
| 미유지율_b3 | STRING | 256 |
| 미유지율_b4 | STRING | 256 |
| 미유지율_b5 | STRING | 256 |
| 미유지율_b6 | STRING | 256 |
| 미유지율_b7 | STRING | 256 |
| 미유지율_b8 | STRING | 256 |
| 연체율_c1 | STRING | 256 |
| 연체율_c2 | STRING | 256 |
| 연체율_c3 | STRING | 256 |
| 연체율_c4 | STRING | 256 |
| 연체율_c5 | STRING | 256 |
| 연체율_c6 | STRING | 256 |
| 업적변동_d1 | STRING | 256 |
| 업적변동_d2 | STRING | 256 |
| 업적변동_d3 | STRING | 256 |
| 동계모상_e1 | STRING | 256 |
| 동계모상_e2 | STRING | 256 |
| 가족계약_f1 | STRING | 256 |
| 가족계약_f2 | STRING | 256 |
| 가족계약_f3 | STRING | 256 |
| 가족계약_f4 | STRING | 256 |
| 관심계약_g1 | STRING | 256 |
| 관심계약_g2 | STRING | 256 |
| 관심계약_g3 | STRING | 256 |
| 관심계약_g4 | STRING | 256 |
| d3일자계약_h1 | STRING | 256 |
| 동일일자다량신계약_i1 | STRING | 256 |
| 동일일자다량신계약_i2 | STRING | 256 |
| 동일정보_j1 | STRING | 256 |
| 동일정보_j2 | STRING | 256 |
| 동일정보_j3 | STRING | 256 |
| 동일정보_j4 | STRING | 256 |
| 동일정보_j5 | STRING | 256 |
| 동일정보_j6 | STRING | 256 |
| 동일정보_j7 | STRING | 256 |
| 동일정보_j8 | STRING | 256 |
| 불완전판매계약_k1 | STRING | 256 |
| 불완전판매계약_k2 | STRING | 256 |
| 가상계좌납입_l1 | STRING | 256 |
| 가상계좌납입_l2 | STRING | 256 |
| 가상계좌납입_l3 | STRING | 256 |
| 가상계좌납입_l4 | STRING | 256 |
| 자동이체해지_m1 | STRING | 256 |
| 자동이체해지_m2 | STRING | 256 |
| 청약시간차_p1 | STRING | 256 |
| 청약시간차_p2 | STRING | 256 |
| 담보및추심_q1 | STRING | 256 |
| 담보및추심_q2 | STRING | 256 |
| 담보및추심_q3 | STRING | 256 |
| 담보및추심_q4 | STRING | 256 |
| 담보및추심_q5 | STRING | 256 |
| 코드발급_r1 | STRING | 256 |
| 비활동모집인_s1 | STRING | 256 |
| 비활동모집인_s2 | STRING | 256 |
| 비활동모집인_s3 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (24)
- `sta_dept`: 평가월
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_01`: 20
- `stc_02`: 10
- `stc_03`: 15
- `sta_dept00`: 조직
- `stc_04`: 15
- `stc_05`: 15
- `stc_06`: 15
- `stc_07`: 15
- `stc_08`: 15
- `stc_10`: 15
- `sta_recruitFP`: 사원
- `stc_11`: 15
- `stc_00`: 10
- `Static02`: 평가지수결과
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `sta_dept`: 조회월
- `sta_dept00`: 평가항목
- `sta_dept01`: 재직상태

### Input Controls (4)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm
- **Combo** (2): Combo00, Combo00

### Combo/Radio Options
- **Combo00** (Combo): - 전체 - | 재직=재직 | 퇴직=퇴직 | 위촉=위 | - 전체 - | 고객평가시책=고객평가 또는 시책상품 | 미유지율=미유지율 | 연체율=연체율 | 업적변동=업적변동

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점 | 지점명 |  |
| 2 | MFSCode | MFSCode |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 직급 | 직급 |  |
| 5 | 재직상태 | 재직상태 |  |
| 6 | 총점 | 총점 |  |
| 7 | 해당월등급 | 해당월등급 |  |
| 8 | 전월등급 | 전월등급 |  |
| 9 | 고객평가 또는 시책 상품 | 고객평가시책상품_a1 |  |
| 9 | A-1 | 고객평가시책상품_a1 |  |
| 10 | A-2 | 고객평가시책상품_a2 |  |
| 11 | A-3 | 고객평가시책상품_a3 |  |
| 12 | A-4 | 고객평가시책상품_a4 |  |
| 13 | 미유지율 | 미유지율_b1 |  |
| 13 | B-1 | 미유지율_b1 |  |
| 14 | B-2 | 미유지율_b2 |  |
| 15 | B-3 | 미유지율_b3 |  |
| 16 | B-4 | 미유지율_b4 |  |
| 17 | B-5 | 미유지율_b5 |  |
| 18 | B-6 | 미유지율_b6 |  |
| 19 | B-7 | 미유지율_b7 |  |
| 20 | B-8 | 미유지율_b8 |  |
| 21 | 연체율 | 연체율_c1 |  |
| 21 | C-1 | 연체율_c1 |  |
| 22 | C-2 | 연체율_c2 |  |
| 23 | C-3 | 연체율_c3 |  |
| 24 | C-4 | 연체율_c4 |  |
| 25 | C-5 | 연체율_c5 |  |
| 26 | C-6 | 연체율_c6 |  |
| 27 | 업적변동 | 업적변동_d1 |  |
| 27 | D-1 | 업적변동_d1 |  |
| 28 | D-2 | 업적변동_d2 |  |
| 29 | D-3 | 업적변동_d3 |  |
| 30 | 동계모상 | 동계모상_e1 |  |
| 30 | E-1 | 동계모상_e1 |  |
| 31 | E-2 | 동계모상_e2 |  |
| 32 | 가족계약 | 가족계약_f1 |  |
| 32 | F-1 | 가족계약_f1 |  |
| 33 | F-2 | 가족계약_f2 |  |
| 34 | F-3 | 가족계약_f3 |  |
| 35 | F-4 | 가족계약_f4 |  |
| 36 | 관심계약 | 관심계약_g1 |  |
| 36 | G-1 | 관심계약_g1 |  |
| 37 | G-2 | 관심계약_g2 |  |
| 38 | G-3 | 관심계약_g3 |  |
| 39 | G-4 | 관심계약_g4 |  |
| 40 | D-3일자 계약 | d3일자계약_h1 |  |
| 40 | H-1 | d3일자계약_h1 |  |
| 41 | 동일일자 다량 신계약 | 동일일자다량신계약_i1 |  |
| 41 | I-1 | 동일일자다량신계약_i1 |  |
| 42 | I-2 | 동일일자다량신계약_i2 |  |
| 43 | 동일정보 | 동일정보_j1 |  |
| 43 | J-1 | 동일정보_j1 |  |
| 44 | J-2 | 동일정보_j2 |  |
| 45 | J-3 | 동일정보_j3 |  |
| 46 | J-4 | 동일정보_j4 |  |
| 47 | J-5 | 동일정보_j5 |  |
| 48 | J-6 | 동일정보_j6 |  |
| 49 | J-7 | 동일정보_j7 |  |
| 50 | J-8 | 동일정보_j8 |  |
| 51 | 불완전판매계약 | 불완전판매계약_k1 |  |
| 51 | K-1 | 불완전판매계약_k1 |  |
| 52 | K-2 | 불완전판매계약_k2 |  |
| 53 | 가상계좌 납입 | 가상계좌납입_l1 |  |
| 53 | L-1 | 가상계좌납입_l1 |  |
| 54 | L-2 | 가상계좌납입_l2 |  |
| 55 | L-3 | 가상계좌납입_l3 |  |
| 56 | L-4 | 가상계좌납입_l4 |  |
| 57 | 자동이체 해지 | 자동이체해지_m1 |  |
| 57 | M-1 | 자동이체해지_m1 |  |
| 58 | M-2 | 자동이체해지_m2 |  |
| 59 | 청약 시간차 | 청약시간차_p1 |  |
| 59 | P-1 | 청약시간차_p1 |  |
| 60 | P-2 | 청약시간차_p2 |  |
| 61 | 담보 및 추심 | 담보및추심_q1 |  |
| 61 | Q-1 | 담보및추심_q1 |  |
| 62 | Q-2 | 담보및추심_q2 |  |
| 63 | Q-3 | 담보및추심_q3 |  |
| 64 | Q-4 | 담보및추심_q4 |  |
| 65 | Q-5 | 담보및추심_q5 |  |
| 66 | 코드발급 | 코드발급_r1 |  |
| 66 | R-1 | 코드발급_r1 |  |
| 67 | 비활동 모집인 | 비활동모집인_s1 |  |
| 67 | S-1 | 비활동모집인_s1 |  |
| 68 | S-2 | 비활동모집인_s2 |  |
| 69 | S-3 | 비활동모집인_s3 |  |
|  | 본부 | 본부명 |  |

### Buttons (8)
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **평가지수 산출** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
