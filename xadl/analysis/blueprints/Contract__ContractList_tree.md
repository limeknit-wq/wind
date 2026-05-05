# Contract\ContractList_tree.xfdl

## API Calls (3)

**1. line 255** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_in_tree
- outDatasets: ds_tree=ds_output

**2. line 325** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_list"

**3. line 910** — callback: `fn_afterSave`
- inDatasets: ds_input="+sTargetDstxt+":U

## DTOs (Datasets)

### `ds_IS37` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_IS61` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_basicList` (51 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 256 |
| 접수정산 | STRING | 256 |
| 계약상태_원수사 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 계약상태_지사 | STRING | 256 |
| 지사_계약상태 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 구증권번호 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 계약자전화번호 | STRING | 256 |
| 주피보험자명 | STRING | 256 |
| 보험료 | STRING | 256 |
| 월납P | STRING | 256 |
| 보험가입금액 | STRING | 256 |
| 총환산P | STRING | 256 |
| 계약일자 | STRING | 256 |
| 최종납입월도 | STRING | 256 |
| 최종납입일 | STRING | 256 |
| 당월입금일 | STRING | 256 |
| 당월최종월도 | STRING | 256 |
| 전월입금일 | STRING | 256 |
| 전월최종월도 | STRING | 256 |
| 전전월입금일 | STRING | 256 |
| 전전월최종월도 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 도래회차 | STRING | 256 |
| 보험종목 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 보험기간 | STRING | 256 |
| 상품명 | STRING | 256 |
| 가상계좌 | STRING | 256 |
| 소멸일자 | STRING | 256 |
| 모집FP코드 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 관리사원코드 | STRING | 256 |
| 관리사원명 | STRING | 256 |
| 수금FP코드 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 수금사원명 | STRING | 256 |
| 계약자수정여부 | STRING | 1 |
| 비교확인서여부 | STRING | 1 |
| 비고 | STRING | 256 |
| 계약저주소1 | STRING | 256 |

### `ds_carList` (31 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 관리FP코드 | STRING | 256 |
| 관리사원코드 | STRING | 256 |
| 관리사원명 | STRING | 256 |
| 모집FP코드 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 보험료 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 주피보험자명 | STRING | 256 |
| 상품명 | STRING | 256 |
| uid | STRING | 256 |
| 보험개시일자 | STRING | 256 |
| 보험종기일자 | STRING | 256 |
| 물건구분 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 결제방법 | STRING | 256 |
| 비교확인서여부 | STRING | 1 |
| 비고 | STRING | 256 |
| 계약저주소1 | STRING | 256 |

### `ds_in_tree` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 256 |
| sGbn | STRING | 256 |

### `ds_input` (24 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| SHOP_CD | STRING | 256 |
| RECSAWON_CD | STRING | 256 |
| COLSAWON_CD | STRING | 256 |
| MNGSAWON_CD | STRING | 256 |
| MNG_GUBUN | STRING | 256 |
| INSURE_CD | STRING | 256 |
| INSURE_NUM | STRING | 256 |
| CON_SDATE | STRING | 256 |
| CON_EDATE | STRING | 256 |
| CON_JUMIN | STRING | 256 |
| CON_NAME | STRING | 256 |
| INSURED_NAME | STRING | 256 |
| HP_NUM | STRING | 256 |
| PAY_KIND | STRING | 256 |
| LPAY_SDATE | STRING | 256 |
| LPAY_EDATE | STRING | 256 |
| CON_STATE | STRING | 256 |
| SU_STATE | STRING | 256 |
| CON_GUBUN | STRING | 256 |
| CAR_NUM | STRING | 256 |
| ACC_STATE | STRING | 256 |
| OVERDUE_S | STRING | 256 |
| OVERDUE_E | STRING | 256 |
| JJ_GBN | STRING | 256 |

### `ds_longList` (51 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 256 |
| 모집사용인코드 | STRING | 20 |
| 모집사원코드 | STRING | 10 |
| 모집사원명 | STRING | 40 |
| 수금사용인코드 | STRING | 20 |
| 수금사원코드 | STRING | 10 |
| 수금사원명 | STRING | 40 |
| 보험사코드 | STRING | 10 |
| 보험사명 | STRING | 40 |
| 생손보구분 | STRING | 4 |
| 증권번호 | STRING | 50 |
| 계약자 | STRING | 200 |
| 피보험자 | STRING | 200 |
| 보험료 | BIGDECIMAL | 20 |
| 월납화보험료 | STRING | 256 |
| 환산보험료 | BIGDECIMAL | 20 |
| 환산2차보험료 | BIGDECIMAL | 22 |
| 환산3차보험료 | BIGDECIMAL | 22 |
| 조정환산액 | BIGDECIMAL | 22 |
| 계약상태 | STRING | 100 |
| 계약상세상태 | STRING | 50 |
| 수납상태 | STRING | 100 |
| 계약일자 | STRING | 8 |
| 납입방법 | STRING | 20 |
| 납입회차 | BIGDECIMAL | 20 |
| 최종납일 | STRING | 8 |
| 최종월도 | STRING | 8 |
| 보험사상품코드 | STRING | 30 |
| 상품명 | STRING | 200 |
| 중분류 | STRING | 256 |
| 상품종류 | STRING | 20 |
| 보험만기 | STRING | 20 |
| 납입기간 | STRING | 20 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 센터명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 상태변경일 | STRING | 256 |
| 현재수금사용인코드 | STRING | 256 |
| 최초업로드_사용인코드 | STRING | 256 |
| 최초업로드_사원코드 | STRING | 256 |
| 최초업로드_사원명 | STRING | 256 |
| 비고 | STRING | 200 |
| DB계약여부 | STRING | 256 |
| 수금방법 | STRING | 20 |
| 이체일 | STRING | 10 |
| 계약자생년월일 | STRING | 15 |
| 경과회차 | INT | 11 |
| 협회지점번호 | STRING | 256 |
| 협회신고명 | STRING | 256 |

### `ds_longList_csv` (45 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 256 |
| 모집사용인코드 | STRING | 20 |
| 모집사원코드 | STRING | 10 |
| 모집사원명 | STRING | 40 |
| 수금사용인코드 | STRING | 20 |
| 수금사원코드 | STRING | 10 |
| 수금사원명 | STRING | 40 |
| 보험사코드 | STRING | 10 |
| 보험사명 | STRING | 40 |
| 생손보구분 | STRING | 4 |
| 증권번호 | STRING | 50 |
| 계약자 | STRING | 200 |
| 피보험자 | STRING | 200 |
| 보험료 | BIGDECIMAL | 20 |
| 계약상태 | STRING | 100 |
| 계약상세상태 | STRING | 50 |
| 수납상태 | STRING | 100 |
| 계약일자 | STRING | 8 |
| 납입방법 | STRING | 20 |
| 납입회차 | BIGDECIMAL | 20 |
| 최종납일 | STRING | 8 |
| 최종월도 | STRING | 8 |
| 상품코드 | STRING | 30 |
| 상품명 | STRING | 200 |
| 환산보험료 | BIGDECIMAL | 20 |
| 조정환산액 | BIGDECIMAL | 22 |
| 상품종류 | STRING | 20 |
| 보험만기 | STRING | 20 |
| 납입기간 | STRING | 20 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 센터명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 상태변경일 | STRING | 256 |
| 현재수금사용인코드 | STRING | 256 |
| 최초업로드_사용인코드 | STRING | 256 |
| 최초업로드_사원코드 | STRING | 256 |
| 최초업로드_사원명 | STRING | 256 |
| 비고 | STRING | 200 |
| DB계약여부 | STRING | 256 |
| 수금방법 | STRING | 20 |
| 이체일 | STRING | 10 |
| 계약자생년월일 | STRING | 15 |
| 경과회차 | INT | 11 |

### `ds_tree` (7 cols)

| Column | Type | Size |
|---|---|---|
| lvl | INT | 11 |
| 점포코드 | STRING | 50 |
| 점포명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| NM_CODE | STRING | 40 |
| 퇴직색상 | STRING | 30 |

### `innerdataset` (12 cols)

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
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (60)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_recruitFP`: 모집사원
- `stc_01`: 15
- `stc_02`: 15
- `sta_collectFP`: 수금사원
- `stc_03`: 5
- `stc_04`: 15
- `stc_06`: 15
- `sta_mngGubun`: 관리구분
- `stc_08`: 15
- `sta_insure`: 보험사
- `stc_10`: 15
- `sta_insureNum`: 증권번호
- `stc_12`: 15
- `stc_13`: 15
- `stc_14`: 15
- `sta_conDate`: 계약일자
- `stc_16`: 15
- `stc_18`: 5
- `stc_20`: 5
- `stc_21`: 15
- `sta_cdAuthority06`: 계약자
- `stc_24`: 15
- `stc_25`: 15
- `sta_cdAuthority07`: 피보험자
- `stc_26`: 15
- `stc_27`: 15
- `sta_ynRetire00`: 계약상태
- `stc_29`: 15
- `stc_30`: 15
- `stc_34`: 15
- `stc_37`: 10
- `sta_statename`: 수금상태
- `stc_07`: 15
- `stc_15`: 15
- `stc_05`: 20
- _... and 20 more_

### Input Controls (15)
- **Edit** (7): edt_insureNum, edt_conName, edt_insurantName, edt_recruitFP_cd, edt_recruitFP_nm, edt_collectFP_nm, edt_collectFP_cd
- **Combo** (4): cbo_insure, cbo_conState, Combo00, work01
- **Radio** (3): rdo_mngGubun, Radio00, Radio01
- **CheckBox** (1): chk_tree

### Combo/Radio Options
- **cbo_insure** (Combo): - 전체 - | T=사용 | F=미사용
- **cbo_conState** (Combo): - 전체 - | T=사용 | F=미사용
- **Combo00** (Combo): -전체- | 정상=정상 | 연체=연체 | 실효=실효
- **rdo_mngGubun** (Radio): 0=모집사원 | 1=수금사원
- **Radio00** (Radio): 전체 | L=생보 | N=손보
- **Radio01** (Radio): 전체 | 장기=장기 | 일반=일반

### UI ↔ Dataset Bindings (9)
- `div_search.edt_collectFP_cd.value` ↔ `ds_input.COLSAWON_CD`
- `div_search.cbo_insure.value` ↔ `ds_input.INSURE_CD`
- `div_search.edt_insureNum.value` ↔ `ds_input.INSURE_NUM`
- `div_search.edt_conName.value` ↔ `ds_input.CON_NAME`
- `div_search.edt_insurantName.value` ↔ `ds_input.INSURED_NAME`
- `div_search.cbo_conState.value` ↔ `ds_input.CON_STATE`
- `div_search.edt_recruitFP_cd.value` ↔ `ds_input.RECSAWON_CD`
- `div_search.rdo_mngGubun.value` ↔ `ds_input.MNG_GUBUN`
- `div_search.Combo00.value` ↔ `ds_input.SU_STATE`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 수금
 사원코드 | 수금사원코드 |  |
| 2 | 수금
 사원명 | 수금사원명 |  |
| 3 | 모집
 사원코드 | 모집사원코드 |  |
| 4 | 모집
 사원명 | 모집사원명 |  |
| 5 | 보험사명 | 보험사명 |  |
| 6 | 생손보
 구분 | 생손보구분 |  |
| 7 | 증권번호 | 증권번호 |  |
| 8 | 계약자 | 계약자 |  |
| 9 | 피보험자 | 피보험자 |  |
| 10 | 월납화보험료 | 월납화보험료 |  |
| 11 | 보험료 | 보험료 |  |
| 12 | 환산보험료 | 환산보험료 |  |
| 13 | 2차년환산 | 환산2차보험료 |  |
| 14 | 3차년환산 | 환산3차보험료 |  |
| 15 | 조정환산액 | 조정환산액 |  |
| 16 | 계약상태 | 계약상태 |  |
| 17 | 계약상세 | 계약상세상태 |  |
| 18 | 수납상태 | 수납상태 |  |
| 19 | 계약일자 | 계약일자 |  |
| 20 | 납입방법 | 납입방법 |  |
| 21 | 납입
 회차 | 납입회차 |  |
| 22 | 최종납일 | 최종납일 |  |
| 23 | 최종월도 | 최종월도 |  |
| 24 | 보험사상품코드 | 보험사상품코드 |  |
| 25 | 상품명 | 상품명 |  |
| 26 | 중분류 | 중분류 |  |
| 27 | 상품종류 | 상품종류 |  |
| 28 | 보험만기 | 보험만기 |  |
| 29 | 납입
 기간 | 납입기간 |  |
| 30 | 상태변경일 | 상태변경일 |  |
| 31 | 사업단 | 사업단명 |  |
| 32 | 본부 | 본부명 |  |
| 33 | 지점 | 지점명 |  |
| 34 | 센터(팀) | 센터명 |  |
| 35 | 팀 | 팀명 |  |
| 36 | 현재수금 | 수금사용인코드 |  |
| 36 | 사용인코드 | 수금사용인코드 |  |
| 37 | 메가넷계약 최초 업로드 사용인 | 최초업로드_사용인코드 |  |
| 37 | 사용인코드 | 최초업로드_사용인코드 |  |
| 38 | 사원코드 | 최초업로드_사원코드 |  |
| 39 | 사원명 | 최초업로드_사원명 |  |
| 40 | 비고 | 비고 |  |
| 41 | DB계약여부 | DB계약여부 |  |
| 42 | 수금방법 | 수금방법 |  |
| 43 | 이체일 | 이체일 |  |
| 44 | 경과회차 | 경과회차 |  |
| 45 | 협회번호 | 협회지점번호 |  |
| 46 | 협회지점명 | 협회신고명 |  |
|  | NO |  |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 수금
 사원코드 | 수금사원코드 |  |
| 2 | 수금
 사원명 | 수금사원명 |  |
| 3 | 모집
 사원코드 | 모집사원코드 |  |
| 4 | 모집
 사원명 | 모집사원명 |  |
| 5 | 보험사명 | 보험사명 |  |
| 6 | 생손보
 구분 | 생손보구분 |  |
| 7 | 증권번호 | 증권번호 |  |
| 8 | 계약자 | 계약자 |  |
| 9 | 피보험자 | 피보험자 |  |
| 10 | 월납화보험료 | 월납화보험료 |  |
| 11 | 보험료 | 보험료 |  |
| 12 | 환산보험료 | 환산보험료 |  |
| 13 | 2차년환산 | 환산2차보험료 |  |
| 14 | 3차년환산 | 환산3차보험료 |  |
| 15 | 조정환산액 | 조정환산액 |  |
| 16 | 계약상태 | 계약상태 |  |
| 17 | 계약상세 | 계약상세상태 |  |
| 18 | 수납상태 | 수납상태 |  |
| 19 | 계약일자 | 계약일자 |  |
| 20 | 납입방법 | 납입방법 |  |
| 21 | 납입
 회차 | 납입회차 |  |
| 22 | 최종납일 | 최종납일 |  |
| 23 | 최종월도 | 최종월도 |  |
| 24 | 보험사상품코드 | 보험사상품코드 |  |
| 25 | 상품명 | 상품명 |  |
| 26 | 중분류 | 중분류 |  |
| 27 | 상품종류 | 상품종류 |  |
| 28 | 보험만기 | 보험만기 |  |
| 29 | 납입
 기간 | 납입기간 |  |
| 30 | 상태변경일 | 상태변경일 |  |
| 31 | 사업단 | 사업단명 |  |
| 32 | 본부 | 본부명 |  |
| 33 | 지점 | 지점명 |  |
| 34 | 센터(팀) | 센터명 |  |
| 35 | 팀 | 팀명 |  |
| 36 | 현재수금
 사용인 | 수금사용인코드 |  |
| 37 | 최초업로드
 사용인코드 | 최초업로드_사용인코드 |  |
| 38 | 최초업로드
 사원코드 | 최초업로드_사원코드 |  |
| 39 | 최초업로드
 사원명 | 최초업로드_사원명 |  |
| 40 | 비고 | 비고 |  |
| 41 | DB계약여부 | DB계약여부 |  |
| 42 | 수금방법 | 수금방법 |  |
| 43 | 이체일 | 이체일 |  |
| 44 | 생년월일 | 계약자생년월일 |  |
| 45 | 경과회차 | 경과회차 |  |
| 46 | 협회번호 | 협회지점번호 |  |
| 47 | 협회지점명 | 협회신고명 |  |
|  | NO |  |  |

### Buttons (11)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `Button01`: **..** → `div_search_Button01_onclick`
- `Button02`: **..** → `div_search_Button02_onclick`
- `Button03`: **CSV** → `div_search_Button03_onclick`
- `Button04`: **조회 Reset** → `div_search_Button04_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
