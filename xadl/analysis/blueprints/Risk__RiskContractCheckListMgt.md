# Risk\RiskContractCheckListMgt.xfdl

## API Calls (1)

**1. line 129** — callback: `fn_afterSearch`
- inDatasets: ds_input_RCCL=ds_input_RCCL

## DTOs (Datasets)

### `ds_input_RCCL` (20 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 20 |
| ISRCORPCD | STRING | 20 |
| CONTACTDT_S | STRING | 16 |
| CONTACTDT_E | STRING | 16 |
| S_DELAY | INT | 2 |
| E_DELAY | INT | 2 |
| RISK_GB01 | STRING | 2 |
| RISK_GB02 | STRING | 2 |
| RISK_GB03 | STRING | 2 |
| RISK_GB04 | STRING | 2 |
| RISK_GB05 | STRING | 2 |
| RISK_GB06 | STRING | 2 |
| RISK_GB07 | STRING | 2 |
| RISK_GB08 | STRING | 2 |
| RISK_GB09 | STRING | 2 |
| RISK_GB10 | STRING | 2 |
| RISK_GB11 | STRING | 2 |
| RISK_GB12 | STRING | 2 |
| RECEIVE_STS | STRING | 255 |
| TABGBN | STRING | 255 |

### `ds_tab1` (35 cols)

| Column | Type | Size |
|---|---|---|
| 모집_본부명 | STRING | 50 |
| 모집_지사명 | STRING | 50 |
| 모집_지점명 | STRING | 50 |
| 모집_사원코드 | STRING | 10 |
| 모집_사원명 | STRING | 30 |
| 모집_직책 | STRING | 30 |
| 수금_지점명 | STRING | 50 |
| 수금_사원코드 | STRING | 10 |
| 수금_사원명 | STRING | 30 |
| 수금_직책 | STRING | 30 |
| 관리자_지점명 | STRING | 50 |
| 관리자_사원코드 | STRING | 10 |
| 관리자_사원명  | STRING | 30 |
| 관리자_직책 | STRING | 30 |
| 특별위촉여부 | STRING | 10 |
| 보험사명 | STRING | 50 |
| 증권번호 | STRING | 20 |
| 계약자명 | STRING | 50 |
| 계약일자 | STRING | 8 |
| 최종납입월도 | STRING | 6 |
| 최종납입회차 | INT | 11 |
| 도래회차 | INT | 11 |
| 납입주기 | STRING | 20 |
| 수금방법 | STRING | 20 |
| 계약상태 | STRING | 20 |
| 원보험료 | BIGDECIMAL | 20 |
| 월납P | BIGDECIMAL | 20 |
| 환산P_1차년도 | BIGDECIMAL | 20 |
| 점유율 | BIGDECIMAL | 20 |
| 주피보험자 | STRING | 50 |
| 상품명 | STRING | 100 |
| 보종명 | STRING | 50 |
| 접수상태 | STRING | 50 |
| DATACOUNT | INT | 11 |
| SORT_ISR | INT | 11 |

### `ds_tab2` (11 cols)

| Column | Type | Size |
|---|---|---|
| 모집_본부 | STRING | 50 |
| 모집_지사 | STRING | 50 |
| 모집_지점 | STRING | 50 |
| 모집_사원코드 | STRING | 10 |
| 모집_사원명 | STRING | 30 |
| 모집_직책 | STRING | 20 |
| 총건수 | INT | 11 |
| 총월납P | BIGDECIMAL | 20 |
| 종신건수 | INT | 11 |
| 종신월납P | BIGDECIMAL | 20 |
| JUM_PCT | BIGDECIMAL | 20 |

### `ds_tab2_1` (11 cols)

| Column | Type | Size |
|---|---|---|
| 모집_본부 | STRING | 50 |
| 모집_지사 | STRING | 50 |
| 모집_지점 | STRING | 50 |
| 모집_사원코드 | STRING | 10 |
| 모집_사원명 | STRING | 30 |
| 모집_직책 | STRING | 20 |
| 총건수 | INT | 11 |
| 총월납P | BIGDECIMAL | 20 |
| 종신건수 | INT | 11 |
| 종신월납P | BIGDECIMAL | 20 |
| JUM_PCT | BIGDECIMAL | 20 |

### `ds_tab3` (11 cols)

| Column | Type | Size |
|---|---|---|
| 모집_본부 | STRING | 50 |
| 모집_지사 | STRING | 50 |
| 모집_지점 | STRING | 50 |
| 모집_사원코드 | STRING | 10 |
| 모집_사원명 | STRING | 30 |
| 모집_직책 | STRING | 20 |
| 지점계_건수 | INT | 11 |
| FP_건수 | INT | 11 |
| 지점계_월납P | BIGDECIMAL | 20 |
| FP_월납P | BIGDECIMAL | 20 |
| JUM_PCT | BIGDECIMAL | 20 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (44)
- `stc_09`: 20
- `stc_35`: 10
- `sta_date`: 원수사
- `stc_03`: 15
- `stc_06`: 10
- `stc_04`: 5
- `stc_07`: 20
- `sta_dept`: 조직
- `stc_00`: 15
- `stc_12`: 15
- `sta_date00`: 실적기준
- `stc_01`: 15
- `stc_02`: 15
- `sta_date01`: 연체
- `stc_08`: 15
- `Static00`: ~
- `stc_05`: 15
- `stc_10`: 15
- `sta_date02`: 계약일자
- `stc_40`: 15
- `stc_cdProgram`: 계약구분
- `stc_12`: 15
- `stc_00`: 15
- `stc_01`: 15
- `stc_02`: 15
- `stc_03`: 15
- `stc_04`: 15
- `stc_06`: 15
- `stc_07`: 15
- `stc_08`: 15
- `stc_09`: 15
- `stc_10`: 15
- `stc_11`: 15
- `stc_13`: 15
- `stc_14`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle01`: 점포별
- `st_STitle00`: FP별
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- _... and 4 more_

### Input Controls (16)
- **Edit** (2): edt_start, edt_end
- **Combo** (2): cbo_insure, cbo_state
- **CheckBox** (12): CheckBox00, CheckBox01, CheckBox02, CheckBox03, CheckBox04, CheckBox05, CheckBox06, CheckBox07, CheckBox08, CheckBox09, CheckBox10, CheckBox11

### Combo/Radio Options
- **cbo_state** (Combo): - 전체 - | 접수=접수 | 정산=정산

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 모집인 | 모집_본부 |  |
| 1 | 본부 | 모집_본부 |  |
| 1 | 점포 | 모집_본부 |  |
| 1 | 본부 | 모집_본부 |  |
| 1 | 모집인 | 모집_본부 |  |
| 1 | 본부 | 모집_본부 |  |
| 2 | 지사 | 모집_지사 |  |
| 2 | 지사 | 모집_지사 |  |
| 2 | 지사 | 모집_지사 |  |
| 3 | 지점 | 모집_지점 |  |
| 3 | 지점 | 모집_지점 |  |
| 3 | 지점 | 모집_지점 |  |
| 4 | 사원코드 | 모집_사원코드 |  |
| 4 | 총
 건수 | 모집_사원코드 |  |
| 4 | 사원코드 | 모집_사원코드 |  |
| 5 | 사원명 | 모집_사원명 |  |
| 5 | 총
 월납
 환산P | 모집_사원명 |  |
| 5 | 사원명 | 모집_사원명 |  |
| 6 | 직책 | 모집_직책 |  |
| 6 | 종신
 건수 | 모집_직책 |  |
| 6 | 직책 | 모집_직책 |  |
| 7 | 특별
 위촉 | 지점계_건수 |  |
| 7 | 종신
 월납
 환산P | 지점계_건수 |  |
| 7 | 지점계 | 지점계_건수 |  |
| 7 | 건 | 지점계_건수 |  |
| 8 | 접수
 정산 | 지점계_월납P |  |
| 8 | 비율(%) | 지점계_월납P |  |
| 8 | 월납
 환산P | 지점계_월납P |  |
| 9 | 계약
 상태 | FP_건수 |  |
| 9 | FP | FP_건수 |  |
| 9 | 건 | FP_건수 |  |
| 10 | 보험사명 | FP_월납P |  |
| 10 | 월납
 환산P | FP_월납P |  |
| 11 | 증권번호 | JUM_PCT |  |
| 11 | 비율(%) | JUM_PCT |  |
| 12 | 계약자 | 계약자명 |  |
| 13 | 계약일자 | 계약일자 |  |
| 14 | 최종
 월도 | 최종납입월도 | yyyy-MM |
| 15 | 납입
 회차 | 최종납입회차 |  |
| 16 | 도래
 회차 | 도래회차 |  |
| 17 | 납입
 방법 | 납입주기 |  |
| 18 | 보험료 | 원보험료 |  |
| 19 | 월납
 환산p | 월납P |  |
| 20 | 환산
 (수정)P | 환산P_1차년도 |  |
| 21 | 점유율
 (성적/월납) | 점유율 | 0.00 |
| 22 | 보험
 종목 | 보종명 |  |
| 23 | 상품명 | 상품명 |  |
| 24 | 수금인 | 수금_지점명 |  |
| 24 | 지점 | 수금_지점명 |  |
| 25 | 사원코드 | 수금_사원코드 |  |
| 26 | 사원명 | 수금_사원명 |  |
| 27 | 직책 | 수금_직책 |  |
|  | No |  |  |
|  | No |  |  |
|  | No |  |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 모집인 | 모집_본부 |  |
| 1 | 본부 | 모집_본부 |  |
| 2 | 지사 | 모집_지사  |  |
| 3 | 지점 | 모집_지점 |  |
| 4 | 사번 | 모집_사원코드 |  |
| 5 | 성명 | 모집_사원명 |  |
| 6 | 직책 | 모집_직책 |  |
| 7 | 총
 건수 | 총건수 |  |
| 8 | 총
 월납
 환산P | 총월납P |  |
| 9 | 종신
 건수 | 종신건수 |  |
| 10 | 종신
 월납
 환산P | 종신월납P |  |
| 11 | 비율(%) | JUM_PCT |  |
|  | No |  |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
