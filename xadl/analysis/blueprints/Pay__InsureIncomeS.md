# Pay\InsureIncomeS.xfdl

## API Calls (3)

**1. line 99** — callback: `fn_afterContractSearch`
- args: `MOD=CONT CL_CODE=IS74`
- outDatasets: ds_IS74=ds_output

**2. line 230** — callback: ``
- args: `"업적년월="+strDat+" 점포코드="+sDeptCd+" 보험사코드="+sIS+" 작업용도=COL 작업내용="+sWorkC+" 증권번호="+sContractNo+" 조회시작년월="+sYYMM_S+" 조회종료년월="+sYYMM_E+" 조회구분="+sWorkGbn`
- outDatasets: sDs+"=ds_output"

**3. line 279** — callback: `fn_afterDataSearch`
- args: `"업적년월="+strDat+" 점포코드="+sDeptCd+" 사원코드="+fv_sFPCd+" 보험사코드="+sIS+" 작업용도=DAT 작업내용="+sWorkC+" 증권번호="+sContractNo+" 조회시작년월="+sYYMM_S+" 조회종료년월="+sYYMM_E+" 조회구분="+sWorkGbn+" 계약상태="+sContStat`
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

### `ds_susuBasic_mst` (101 cols)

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
| Column91 | STRING | 256 |
| Column92 | STRING | 256 |
| Column93 | STRING | 256 |
| Column94 | STRING | 256 |
| Column95 | STRING | 256 |
| Column96 | STRING | 256 |
| Column97 | STRING | 256 |
| Column98 | STRING | 256 |
| Column99 | STRING | 256 |
| Column100 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (32)
- `st_STitle00`: 상세
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 구분
- `stc_01`: 15
- `stc_06`: 15
- `stc_10`: 15
- `sta_cdAuthority00`: 업적년월
- `sta_cdAuthority01`: 보험사
- `stc_02`: 15
- `stc_03`: 15
- `sta_cdAuthority05`: 증권번호
- `stc_08`: 15
- `stc_11`: 15
- `sta_cdAuthority02`: 조회년월
- `stc_12`: 15
- `stc_16`: 15
- `stc_07`: 10
- `stc_05`: 15
- `sta_cdAuthority03`: 계약상태
- `stc_13`: 10
- `stc_14`: 15
- `stc_17`: 15
- `stc_18`: 20
- `stc_19`: 20
- `stc_20`: 20
- `stc_40`: 15

### Input Controls (4)
- **Edit** (1): edt_ContractNo
- **Combo** (1): cbo_Insure
- **Radio** (1): Radio00
- **CheckBox** (1): CheckBox00

### Combo/Radio Options
- **Radio00** (Radio): L=생보 | N=손보

### Grid Columns

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 항목구분코드 | 항목구분코드 |  |
| 1 | 항목코드 | 항목코드 |  |
| 2 | 실제칼럼명 | 실제칼럼명 |  |
| 3 | 컬럼ID | 컬럼ID |  |
| 4 | user_type_id | user_type_id |  |
| 5 | max_length | max_length |  |
| 6 | 항목명 | 항목명 |  |

**`exGrd_detail` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | Column1 | Column1 |  |
| 2 | Column2 | Column2 |  |
| 3 | Column3 | Column3 |  |
| 4 | Column4 | Column4 |  |
| 5 | Column5 | Column5 |  |
| 6 | Column6 | Column6 |  |
| 7 | Column7 | Column7 |  |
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
| 91 | Column91 | Column91 |  |
| 92 | Column92 | Column92 |  |
| 93 | Column93 | Column93 |  |
| 94 | Column94 | Column94 |  |
| 95 | Column95 | Column95 |  |
| 96 | Column96 | Column96 |  |
| 97 | Column97 | Column97 |  |
| 98 | Column98 | Column98 |  |
| 99 | Column99 | Column99 |  |
| 100 | Column100 | Column100 |  |
|  | Column0 | Column0 |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Btn_Gugan_Search`: **구간조회** → `div_search_Btn_Gugan_Search_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[required]** `Base.isEmpty(sIS)` → 보험사를 선택하세요
- **[required]** `(Base.isEmpty(sIS)) \|\| (sIS == "ISR000") \|\| (sIS == "ISR100") \|\| (sIS == "ISR200` → 보험사를 선택하세요.[전체]를 선택할 수 없습니다.
