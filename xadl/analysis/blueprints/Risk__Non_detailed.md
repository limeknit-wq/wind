# Risk\Non_detailed.xfdl

## API Calls (2)

**1. line 91** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 129** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_detail` (25 cols)

| Column | Type | Size |
|---|---|---|
| 사업단 | STRING | 256 |
| 본부 | STRING | 256 |
| 지점 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 입사일 | STRING | 256 |
| 퇴사일 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보종 | STRING | 256 |
| 보험료 | STRING | 256 |
| 회차 | STRING | 256 |
| 계약자 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 최종납입월 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 수금상태 | STRING | 256 |
| 계약일 | STRING | 256 |
| 소멸일 | STRING | 256 |
| 납입주기 | STRING | 256 |
| 상품명 | STRING | 256 |
| 모집인코드 | STRING | 256 |
| 모집인명 | STRING | 256 |
| 수금인코드 | STRING | 256 |
| 수금인명 | STRING | 256 |

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 사원명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 인사유의자여부 | STRING | 256 |
| 보험사코드 | STRING | 256 |

### `ds_list` (29 cols)

| Column | Type | Size |
|---|---|---|
| 모집월 | STRING | 256 |
| 모집고 | STRING | 256 |
| 1회 | STRING | 256 |
| 2회 | STRING | 256 |
| 3회 | STRING | 256 |
| 4회 | STRING | 256 |
| 5회 | STRING | 256 |
| 6회 | STRING | 256 |
| 7회 | STRING | 256 |
| 8회 | STRING | 256 |
| 9회 | STRING | 256 |
| 10회 | STRING | 256 |
| 11회 | STRING | 256 |
| 12회 | STRING | 256 |
| 13회 | STRING | 256 |
| 14회 | STRING | 256 |
| 15회 | STRING | 256 |
| 16회 | STRING | 256 |
| 17회 | STRING | 256 |
| 18회 | STRING | 256 |
| 19회 | STRING | 256 |
| 20회 | STRING | 256 |
| 21회 | STRING | 256 |
| 22회 | STRING | 256 |
| 23회 | STRING | 256 |
| 24회 | STRING | 256 |
| 25회 | STRING | 256 |
| 26회 | STRING | 256 |
| 계 | STRING | 256 |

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

### Labels (31)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_08`: 5
- `stc_00`: 15
- `sta_dept`: 조직
- `sta_01`: 조회년월
- `stc_02`: 15
- `sta_05`: 보험사
- `stc_06`: 15
- `stc_04`: 20
- `stc_07`: 5
- `stc_10`: 20
- `stc_11`: 5
- `stc_05`: 15
- `sta_02`: 보종구분
- `stc_12`: 15
- `stc_13`: 20
- `sta_06`: 사원
- `stc_18`: 15
- `sta_00`: 고액여부
- `stc_19`: 15
- `sta_FP03`: 최종추출년월 : 
- `stc_22`: 15
- `stc_01`: 15
- `stc_03`: 10
- `stc_01`: 10
- `sta_gridListCnt2`: [총 <b v='true'>0</b> 건]

### Input Controls (6)
- **Edit** (2): edt_recruitFP_cd, edt_recruitFP_nm
- **Combo** (3): cbo_insure, cbo_reason00, cbo_bojongCD
- **Radio** (1): Radio02

### Combo/Radio Options
- **cbo_reason00** (Combo): - 전체 - | A=보장성50만 | B=저축성150만
- **Radio02** (Radio): 전체 | L=생보 | N=손보

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 모집고 | 모집고 |  |
| 2 | 미유지 | 1회 |  |
| 2 | 1회 | 1회 |  |
| 3 | 2회 | 2회 |  |
| 4 | 3회 | 3회 |  |
| 5 | 4회 | 4회 |  |
| 6 | 5회 | 5회 |  |
| 7 | 6회 | 6회 |  |
| 8 | 7회 | 7회 |  |
| 9 | 8회 | 8회 |  |
| 10 | 9회 | 9회 |  |
| 11 | 10회 | 10회 |  |
| 12 | 11회 | 11회 |  |
| 13 | 12회 | 12회 |  |
| 14 | 13회 | 13회 |  |
| 15 | 14회 | 14회 |  |
| 16 | 15회 | 15회 |  |
| 17 | 16회 | 16회 |  |
| 18 | 17회 | 17회 |  |
| 19 | 18회 | 18회 |  |
| 20 | 19회 | 19회 |  |
| 21 | 20회 | 20회 |  |
| 22 | 21회 | 21회 |  |
| 23 | 22회 | 22회 |  |
| 24 | 23회 | 23회 |  |
| 25 | 24회 | 24회 |  |
| 26 | 25회 | 25회 |  |
| 27 | 26회 | 26회 |  |
| 28 | 계 | 계 |  |
|  | 모집월 | 모집월 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부 |  |
| 2 | 지점 | 지점 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 사원명 | 사원명 |  |
| 5 | 입사일 | 입사일 |  |
| 6 | 퇴사일 | 퇴사일 |  |
| 7 | 계약정보 | 보험사코드 |  |
| 7 | 보험사코드 | 보험사코드 |  |
| 8 | 증권번호 | 증권번호 |  |
| 9 | 보종 | 보종 |  |
| 10 | 보험료 | 보험료 |  |
| 11 | 회차 | 회차 |  |
| 12 | 계약자 | 계약자 |  |
| 13 | 피보험자 | 피보험자 |  |
| 14 | 최종납입월 | 최종납입월 |  |
| 15 | 계약상태 | 계약상태 |  |
| 16 | 수금상태 | 수금상태 |  |
| 17 | 계약일 | 계약일 |  |
| 18 | 소멸일 | 소멸일 |  |
| 19 | 납입주기 | 납입주기 |  |
| 20 | 상품명 | 상품명 |  |
| 21 | 모집인코드 | 모집인코드 |  |
| 22 | 모집인명 | 모집인명 |  |
| 23 | 수금인코드 | 수금인코드 |  |
| 24 | 수금인명 | 수금인명 |  |
|  | 관련사원 | 사업단 |  |
|  | 사업단 | 사업단 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initRecruitFP`: **..** → `div_search_btn_initRecruitFP_onclick`
- `btn_05`: **월말월초집중계약건 추출** → `div_search_Button00_onclick`
- `btn_02`: **엑셀** → `fn_excel`

### Popups (1)
- `pdp_commonBtn`: url=``
