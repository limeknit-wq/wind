# Contract\ContractKeepRatePer_2.xfdl

## API Calls (2)

**1. line 129** — callback: ``

**2. line 166** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output", ds_conTerm=ds_output2

## DTOs (Datasets)

### `Dataset00` (2 cols)

| Column | Type | Size |
|---|---|---|
| Column1 | STRING | 256 |
| Column0 | STRING | 256 |

### `ds_MSG` (1 cols)

| Column | Type | Size |
|---|---|---|
| MSG | STRING | 256 |

### `ds_conTerm` (2 cols)

| Column | Type | Size |
|---|---|---|
| 유지구분 | STRING | 256 |
| 계약기간 | STRING | 256 |

### `ds_input` (12 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| CD_DEPT01 | STRING | 256 |
| CD_DEPT02 | STRING | 256 |
| CD_DEPT03 | STRING | 256 |
| CD_DEPT04 | STRING | 256 |
| CD_DEPT05 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 산출년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 인사유의자등록여부 | STRING | 256 |
| 재직구분 | STRING | 256 |

### `ds_inputDetail` (6 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 기준년월 | STRING | 256 |
| 유지구분 | STRING | 256 |
| 유지시작회차 | STRING | 256 |
| 유지종료회차 | STRING | 256 |

### `ds_list` (56 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 입사일자 | STRING | 256 |
| 퇴사일자 | STRING | 256 |
| 산출년월 | STRING | 256 |
| 모집고02 | STRING | 256 |
| 유지고02 | STRING | 256 |
| 유지율02 | STRING | 256 |
| 모집고04 | STRING | 256 |
| 유지고04 | STRING | 256 |
| 유지율04 | STRING | 256 |
| 모집고07 | STRING | 256 |
| 유지고07 | STRING | 256 |
| 유지율07 | STRING | 256 |
| 모집고13 | STRING | 256 |
| 유지고13 | STRING | 256 |
| 유지율13 | STRING | 256 |
| 모집고14 | STRING | 256 |
| 유지고14 | STRING | 256 |
| 유지율14 | STRING | 256 |
| 모집고18 | STRING | 256 |
| 유지고18 | STRING | 256 |
| 유지율18 | STRING | 256 |
| 모집고19 | STRING | 256 |
| 유지고19 | STRING | 256 |
| 유지율19 | STRING | 256 |
| 모집고24 | STRING | 256 |
| 유지고24 | STRING | 256 |
| 유지율24 | STRING | 256 |
| 모집고25 | STRING | 256 |
| 유지고25 | STRING | 256 |
| 유지율25 | STRING | 256 |
| 낙폭_13_14 | STRING | 256 |
| 낙폭_18_19 | STRING | 256 |
| 낙폭_24_25 | STRING | 256 |
| 모집고2_6 | STRING | 256 |
| 유지고2_6 | STRING | 256 |
| 유지율2_6 | STRING | 256 |
| 모집고2_13 | STRING | 256 |
| 유지고2_13 | STRING | 256 |
| 유지율2_13 | STRING | 256 |
| 모집고2_19 | STRING | 256 |
| 유지고2_19 | STRING | 256 |
| 유지율2_19 | STRING | 256 |
| 모집고2_25 | STRING | 256 |
| 유지고2_25 | STRING | 256 |
| 유지율2_25 | STRING | 256 |
| 순서3 | STRING | 256 |
| 순서4 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| sup_사업단 | STRING | 256 |
| sup_지점 | STRING | 256 |
| sup_본부 | STRING | 256 |

### `ds_list_csv` (56 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 입사일자 | STRING | 256 |
| 퇴사일자 | STRING | 256 |
| 산출년월 | STRING | 256 |
| 모집고02 | STRING | 256 |
| 유지고02 | STRING | 256 |
| 유지율02 | STRING | 256 |
| 모집고04 | STRING | 256 |
| 유지고04 | STRING | 256 |
| 유지율04 | STRING | 256 |
| 모집고07 | STRING | 256 |
| 유지고07 | STRING | 256 |
| 유지율07 | STRING | 256 |
| 모집고13 | STRING | 256 |
| 유지고13 | STRING | 256 |
| 유지율13 | STRING | 256 |
| 모집고14 | STRING | 256 |
| 유지고14 | STRING | 256 |
| 유지율14 | STRING | 256 |
| 모집고18 | STRING | 256 |
| 유지고18 | STRING | 256 |
| 유지율18 | STRING | 256 |
| 모집고19 | STRING | 256 |
| 유지고19 | STRING | 256 |
| 유지율19 | STRING | 256 |
| 모집고24 | STRING | 256 |
| 유지고24 | STRING | 256 |
| 유지율24 | STRING | 256 |
| 모집고25 | STRING | 256 |
| 유지고25 | STRING | 256 |
| 유지율25 | STRING | 256 |
| 낙폭_13_14 | STRING | 256 |
| 낙폭_18_19 | STRING | 256 |
| 낙폭_24_25 | STRING | 256 |
| 모집고2_6 | STRING | 256 |
| 유지고2_6 | STRING | 256 |
| 유지율2_6 | STRING | 256 |
| 모집고2_13 | STRING | 256 |
| 유지고2_13 | STRING | 256 |
| 유지율2_13 | STRING | 256 |
| 모집고2_19 | STRING | 256 |
| 유지고2_19 | STRING | 256 |
| 유지율2_19 | STRING | 256 |
| 모집고2_25 | STRING | 256 |
| 유지고2_25 | STRING | 256 |
| 유지율2_25 | STRING | 256 |
| 순서3 | STRING | 256 |
| 순서4 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| sup_사업단 | STRING | 256 |
| sup_지점 | STRING | 256 |
| sup_본부 | STRING | 256 |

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

### Labels (30)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_01`: 10
- `stc_15`: 10
- `stc_09`: 20
- `stc_00`: 20
- `st_STitle`: 조회건수
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_08`: 5
- `stc_00`: 15
- `sta_dept`: 조직
- `sta_recruitFP`: 사원
- `stc_01`: 15
- `stc_04`: 5
- `stc_06`: 15
- `sta_caseGbn`: 보험사
- `stc_07`: 15
- `stc_13`: 15
- `sta_payNum00`: 인사유의자등록
- `sta_monthCal00`: 해당월
- `stc_03`: 15
- `stc_11`: 15
- `sta_caseGbn00`: 조회기준
- `stc_02`: 15
- `stc_05`: 15
- `stc_10`: 15
- `stc_12`: 15
- `stc_17`: 15
- `Static00`: * 유지율을 클릭하면 상세내역을 볼 수 있습니다.

### Input Controls (7)
- **Edit** (2): edt_SawonCd, edt_SawonNm
- **Combo** (2): cbo_YN00, cbo_insure
- **Radio** (2): rdo_caseGbn, Radio00
- **CheckBox** (1): CheckBox00

### Combo/Radio Options
- **cbo_YN00** (Combo): - 전체 - | 1=등록 | 2=미등록
- **cbo_insure** (Combo): - 전체 - | T=사용 | F=미사용
- **rdo_caseGbn** (Radio): A=사업단별 | B=본부별 | C=지점별 | D=FP별
- **Radio00** (Radio): 전체 | L=생보 | N=손보

### UI ↔ Dataset Bindings (2)
- `div_search.edt_SawonCd.value` ↔ `ds_input.사원코드`
- `div_search.edt_SawonNm.value` ↔ `ds_input.사원명`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 본부명 |  |
| 2 | 지점명 | 지점명 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 사원명 | 사원명 |  |
| 5 | 입사일자 | 입사일자 |  |
| 6 | 퇴사일자 | 퇴사일자 |  |
| 7 | 해당월도 산출 고액계약유지율 | 모집고02 |  |
| 7 | 2회유지율 | 모집고02 |  |
| 7 | 모집고 | 모집고02 |  |
| 8 | 유지고 | 유지고02 |  |
| 9 | 유지율 | 유지율02 |  |
| 10 | 4회유지율 | 모집고04 |  |
| 10 | 모집고 | 모집고04 |  |
| 11 | 유지고 | 유지고04 |  |
| 12 | 유지율 | 유지율04 |  |
| 13 | 7회유지율 | 모집고07 |  |
| 13 | 모집고 | 모집고07 |  |
| 14 | 유지고 | 유지고07 |  |
| 15 | 유지율 | 유지율07 |  |
| 16 | 13회유지율 | 모집고13 |  |
| 16 | 모집고 | 모집고13 |  |
| 17 | 유지고 | 유지고13 |  |
| 18 | 유지율 | 유지율13 |  |
| 19 | 14회유지율 | 모집고14 |  |
| 19 | 모집고 | 모집고14 |  |
| 20 | 유지고 | 유지고14 |  |
| 21 | 유지율 | 유지율14 |  |
| 22 | 18회유지율 | 모집고18 |  |
| 22 | 모집고 | 모집고18 |  |
| 23 | 유지고 | 유지고18 |  |
| 24 | 유지율 | 유지율18 |  |
| 25 | 19회유지율 | 모집고19 |  |
| 25 | 모집고 | 모집고19 |  |
| 26 | 유지고 | 유지고19 |  |
| 27 | 유지율 | 유지율19 |  |
| 28 | 24회유지율 | 모집고24 |  |
| 28 | 모집고 | 모집고24 |  |
| 29 | 유지고 | 유지고24 |  |
| 30 | 유지율 | 유지율24 |  |
| 31 | 25회유지율 | 모집고25 |  |
| 31 | 모집고 | 모집고25 |  |
| 32 | 유지고 | 유지고25 |  |
| 33 | 유지율 | 유지율25 |  |
| 34 | 고액계약유지율차 | 낙폭_13_14 |  |
| 34 | 13-14낙폭 | 낙폭_13_14 |  |
| 34 |  | 낙폭_13_14 |  |
| 35 | 18-19낙폭 | 낙폭_18_19 |  |
| 35 |  | 낙폭_18_19 |  |
| 36 | 24-25낙폭 | 낙폭_24_25 |  |
| 36 |  | 낙폭_24_25 |  |
| 37 | 고액계약통산유지율 | 모집고2_6 |  |
| 37 | 2~6회 | 모집고2_6 |  |
| 37 | 모집고 | 모집고2_6 |  |
| 38 | 유지고 | 유지고2_6 |  |
| 39 | 유지율 | 유지율2_6 |  |
| 40 | 2~13회 | 모집고2_13 |  |
| 40 | 모집고 | 모집고2_13 |  |
| 41 | 유지고 | 유지고2_13 |  |
| 42 | 유지율 | 유지율2_13 |  |
| 43 | 2~19회 | 모집고2_19 |  |
| 43 | 모집고 | 모집고2_19 |  |
| 44 | 유지고 | 유지고2_19 |  |
| 45 | 유지율 | 유지율2_19 |  |
| 46 | 2~25회 | 모집고2_25 |  |
| 46 | 모집고 | 모집고2_25 |  |
| 47 | 유지고 | 유지고2_25 |  |
| 48 | 유지율 | 유지율2_25 |  |
|  | 관련사원 | 사업단명 |  |
|  | 사업단명 | 사업단명 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `Button03`: **CSV** → `div_search_Button03_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
