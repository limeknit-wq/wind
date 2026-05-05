# Risk\MyConArchitect.xfdl

## API Calls (6)

**1. line 119** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 164** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input2
- outDatasets: ds_detail=ds_output

**3. line 194** — callback: `fn_afterGenerating`
- args: `"기준년월="+baseYear`
- outDatasets: ds_list=ds_output

**4. line 232** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**5. line 371** — callback: `fn_afterGenDate`
- inDatasets: ds_input=ds_input
- outDatasets: ds_genDate=ds_output

**6. line 551** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_detail` (28 cols)

| Column | Type | Size |
|---|---|---|
| 기준년월 | STRING | 6 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 모집사원코드 | STRING | 10 |
| 모집사원명 | STRING | 40 |
| 입사일자 | STRING | 8 |
| 퇴직일자 | STRING | 8 |
| 모집직상점포 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 증권번호 | STRING | 50 |
| 보종코드 | STRING | 50 |
| 보험료 | BIGDECIMAL | 20 |
| 회차 | BIGDECIMAL | 20 |
| 계약자명 | STRING | 200 |
| 주피보험자명 | STRING | 200 |
| 최종납입월 | STRING | 8 |
| 계약상태 | STRING | 50 |
| 수납상태 | STRING | 30 |
| 계약일자 | STRING | 8 |
| 소멸일자 | STRING | 8 |
| 납입주기 | STRING | 20 |
| 상품명 | STRING | 200 |
| 수금사원코드 | STRING | 10 |
| 수금_사원명 | STRING | 40 |
| 생년월일 | STRING | 256 |

### `ds_genDate` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종추출년월 | STRING | 256 |

### `ds_input` (11 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 조회구분 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 기준년월 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보종코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사유서구분 | STRING | 256 |
| 인사유의자등록여부 | STRING | 256 |
| 3개월연속여부 | STRING | 256 |
| 진행상태 | STRING | 256 |

### `ds_input2` (11 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 조회구분 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 기준년월 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보종코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사유서구분 | STRING | 256 |
| 인사유의자등록여부 | STRING | 256 |
| 3개월연속여부 | STRING | 256 |
| 진행상태 | STRING | 256 |

### `ds_list` (27 cols)

| Column | Type | Size |
|---|---|---|
| 선택 | STRING | 1 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 사원명 | STRING | 40 |
| 기준년월 | STRING | 6 |
| 모집사원코드 | STRING | 10 |
| 모집직상점포 | STRING | 10 |
| 전전월비율_건수 | BIGDECIMAL | 8 |
| 전전월비율_보험료 | BIGDECIMAL | 8 |
| 전월비율_건수 | BIGDECIMAL | 8 |
| 전월비율_보험료 | BIGDECIMAL | 8 |
| 당월비율_건수 | BIGDECIMAL | 8 |
| 당월비율_보험료 | BIGDECIMAL | 8 |
| 당월신계약_건수 | INT | 11 |
| 당월신계약_보험료 | BIGDECIMAL | 20 |
| 생보건수 | INT | 11 |
| 생보보험료 | BIGDECIMAL | 20 |
| 손보건수 | INT | 11 |
| 손보보험료 | BIGDECIMAL | 20 |
| 총건수 | INT | 11 |
| 총보험료 | BIGDECIMAL | 20 |
| 인사유의자등록여부 | STRING | 1 |
| 연속여부_3개월 | STRING | 1 |
| 사유서여부 | STRING | 1 |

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

### Labels (44)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `stc_03`: 10
- `stc_01`: 10
- `sta_gridListCnt2`: [총 <b v='true'>0</b> 건]
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_08`: 5
- `stc_00`: 15
- `sta_dept`: 조직
- `sta_01`: 기준년월
- `stc_02`: 15
- `stc_06`: 15
- `stc_04`: 20
- `stc_07`: 5
- `stc_10`: 20
- `stc_11`: 5
- `sta_04`: 사유서제출여부
- `stc_01`: 15
- `stc_13`: 20
- `stc_14`: 15
- `stc_16`: 15
- `sta_06`: 사원
- `sta_03`: 진행상태
- `stc_17`: 15
- `stc_18`: 15
- `sta_00`: 인사유의자등록여부
- `stc_19`: 15
- `sta_07`: 3개월연속여부
- `stc_21`: 15
- `sta_FP03`: 최종추출년월 : 
- `stc_22`: 15
- `stc_03`: 15
- `sta_05`: 보험사
- `stc_05`: 15
- `stc_13`: 20
- `stc_02`: 15
- `sta_02`: 보종구분
- _... and 4 more_

### Input Controls (9)
- **Edit** (2): edt_SawonCd, edt_SawonNm
- **Combo** (6): cbo_state, cbo_reason, cbo_personnel, cbo_sequence, cbo_insure, cbo_bojongCD
- **Radio** (1): Radio02

### Combo/Radio Options
- **Radio02** (Radio): 전체 | L=생보 | N=손보

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 관련사원 | 사업단명 |  |
| 1 | 사업단 | 사업단명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 사원코드 | 모집사원코드 |  |
| 4 | 사원명 | 사원명 |  |
| 5 | 자기계약비율 | 당월비율_건수 |  |
| 5 | 건수비율 | 당월비율_건수 |  |
| 6 | 보험료비율 | 당월비율_보험료 |  |
| 7 | 신계약 | 당월신계약_건수 |  |
| 7 | 건수 | 당월신계약_건수 |  |
| 8 | 보험료 | 당월신계약_보험료 |  |
| 9 | 자기계약 | 생보건수 |  |
| 9 | 생보 | 생보건수 |  |
| 9 | 건수 | 생보건수 |  |
| 10 | 보험료 | 생보보험료 |  |
| 11 | 손보 | 손보건수 |  |
| 11 | 건수 | 손보건수 |  |
| 12 | 보험료 | 손보보험료 |  |
| 13 | 전체 | 총건수 |  |
| 13 | 건수 | 총건수 |  |
| 14 | 보험료 | 총보험료 |  |
| 15 | 3개월
 연속여부 | 연속여부_3개월 |  |
| 16 | 인사유의자
 등록여부 | 인사유의자등록여부 |  |
| 17 | 사유서
 제출여부 | 사유서여부 |  |
|  |  | 선택 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점 | 지점명 |  |
| 2 | 사원코드 | 모집사원코드 |  |
| 3 | 사원명 | 모집사원명 |  |
| 4 | 입사일 | 입사일자 |  |
| 5 | 퇴사일 | 퇴사일자 |  |
| 6 | 계약정보 | 보험사코드 |  |
| 6 | 보험사코드 | 보험사코드 |  |
| 7 | 증권번호 | 증권번호 |  |
| 8 | 보종 | 보종코드 |  |
| 9 | 보험료 | 보험료 |  |
| 10 | 회차 | 회차 |  |
| 11 | 계약자 | 계약자명 |  |
| 12 | 생년월일 | 생년월일 |  |
| 13 | 피보험자 | 주피보험자명 |  |
| 14 | 최종납입월 | 최종납입월 | yyyy-MM |
| 15 | 계약상태 | 계약상태 |  |
| 16 | 수금상태 | 수납상태 |  |
| 17 | 계약일 | 계약일자 |  |
| 18 | 소멸일 | 소멸일자 |  |
| 19 | 납입주기 | 납입주기 |  |
| 20 | 상품명 | 상품명 |  |
| 21 | 모집인코드 | 모집사원코드 |  |
| 22 | 모집인명 | 모집사원명 |  |
| 23 | 수금인코드 | 수금사원코드 |  |
| 24 | 수금인명 | 수금_사원명 |  |
|  | 관련사원 | 사업단명 |  |
|  | 사업단 | 사업단명 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점 | 지점명 |  |
| 2 | 사원코드 | 모집사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 전전월비율 | 전전월비율_건수 |  |
| 4 | 건수비율 | 전전월비율_건수 |  |
| 5 | 보험료비율 | 전전월비율_보험료 |  |
| 6 | 직전월비율 | 전월비율_건수 |  |
| 6 | 건수비율 | 전월비율_건수 |  |
| 7 | 보험료비율 | 전월비율_보험료 |  |
| 8 | 당월비율 | 당월비율_건수 |  |
| 8 | 건수비율 | 당월비율_건수 |  |
| 9 | 보험료비율 | 당월비율_보험료 |  |
| 10 | 당월신계약 | 당월신계약_건수 |  |
| 10 | 건수 | 당월신계약_건수 |  |
| 11 | 보험료 | 당월신계약_보험료 |  |
| 12 | 자기계약 | 생보건수 |  |
| 12 | 생보 | 생보건수 |  |
| 12 | 건수 | 생보건수 |  |
| 13 | 보험료 | 생보보험료 |  |
| 14 | 손보 | 손보건수 |  |
| 14 | 건수 | 손보건수 |  |
| 15 | 보험료 | 손보보험료 |  |
| 16 | 전체 | 총건수 |  |
| 16 | 건수 | 총건수 |  |
| 17 | 보험료 | 총보험료 |  |
| 18 | 3개월
 연속여부 | 연속여부_3개월 |  |
| 19 | 인사유의자
 등록여부 | 인사유의자등록여부 |  |
| 20 | 사유서
 제출여부 | 사유서여부 |  |
|  | 관련사원 | 사업단명 |  |
|  | 사업단 | 사업단명 |  |

### Buttons (11)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **인사유의자 등록** → `btn_01_onclick`
- `btn_02`: **엑셀** → `fn_excel`
- `btn_05`: **자기계약건 추출** → `div_search_btn_05_onclick`
- `btn_reset00`: **...** → `div_search_btn_reset_onclick`
- `btn_05`: **조회** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
