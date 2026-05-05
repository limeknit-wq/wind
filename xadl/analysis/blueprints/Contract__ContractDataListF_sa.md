# Contract\ContractDataListF_sa.xfdl

## API Calls (1)

**1. line 155** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_ContractList=ds_output

## DTOs (Datasets)

### `ds_ContractList` (57 cols)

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
| 보험사구분 | STRING | 4 |
| 증권번호 | STRING | 50 |
| 계약자 | STRING | 200 |
| 피보험자 | STRING | 200 |
| 월납화보험료 | BIGDECIMAL | 256 |
| 납입보험료 | BIGDECIMAL | 20 |
| 환산보험료 | BIGDECIMAL | 20 |
| 환산보험료2차 | BIGDECIMAL | 256 |
| 환산보험료3차 | BIGDECIMAL | 256 |
| 조정환산액 | BIGDECIMAL | 22 |
| 계약상태 | STRING | 100 |
| 계약상태명 | STRING | 256 |
| 계약상세상태 | STRING | 50 |
| 계약상세상태명 | STRING | 256 |
| 수납상태 | STRING | 100 |
| 계약일자 | STRING | 8 |
| 납입방법 | STRING | 20 |
| 납입회차 | BIGDECIMAL | 20 |
| 최종납입일자 | STRING | 8 |
| 최종납입월도 | STRING | 8 |
| 보험사상품코드 | STRING | 256 |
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
| 계약상태변경일자 | STRING | 256 |
| 현재수금사용인코드 | STRING | 256 |
| 최초업로드_사용인코드 | STRING | 256 |
| 최초업로드_사원코드 | STRING | 256 |
| 최초업로드_사원명 | STRING | 256 |
| 비고 | STRING | 200 |
| DB계약적용여부 | STRING | 256 |
| 수금방법 | STRING | 20 |
| 이체일자 | STRING | 10 |
| 경과회차 | INT | 11 |
| 만기일자 | STRING | 256 |
| 보험만기구분 | STRING | 256 |
| 납입구분 | STRING | 256 |
| 협회지점번호 | STRING | 256 |
| 협회신고명 | STRING | 256 |
| 쉐어체크 | STRING | 256 |
| dnj | STRING | 256 |

### `ds_ContractList00` (43 cols)

| Column | Type | Size |
|---|---|---|
| 수금사원코드 | STRING | 256 |
| 수금사원명 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약자 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 상품명 | STRING | 256 |
| 납입보험료 | FLOAT | 10 |
| 환산보험료 | FLOAT | 10 |
| 상품종류 | STRING | 256 |
| 만기일자 | STRING | 256 |
| 보험만기 | STRING | 256 |
| 보험만기구분 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 납입구분 | STRING | 256 |
| 자동차번호 | STRING | 256 |
| 조직명 | STRING | 256 |
| 계약코드 | STRING | 256 |
| 조정환산액 | FLOAT | 10 |
| 최종납입일자 | STRING | 256 |
| 최종납입월도 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 경과회차 | STRING | 256 |
| 계약상태변경일자 | STRING | 256 |
| 수납상태 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 계약상세상태 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 원수사수금사용인코드 | STRING | 256 |
| 비고 | STRING | 256 |
| DB계약적용여부 | STRING | 256 |
| 보종코드 | STRING | 256 |
| 보종상세 | STRING | 256 |

### `ds_ContractList_csv` (46 cols)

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
| 보험사구분 | STRING | 4 |
| 증권번호 | STRING | 50 |
| 계약자 | STRING | 200 |
| 피보험자 | STRING | 200 |
| 납입보험료 | BIGDECIMAL | 20 |
| 계약상태 | STRING | 100 |
| 계약상태명 | STRING | 256 |
| 계약상세상태 | STRING | 50 |
| 계약상세상태명 | STRING | 256 |
| 수납상태 | STRING | 100 |
| 계약일자 | STRING | 8 |
| 납입방법 | STRING | 20 |
| 납입회차 | BIGDECIMAL | 20 |
| 최종납입일자 | STRING | 8 |
| 최종납입월도 | STRING | 8 |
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
| 계약상태변경일자 | STRING | 256 |
| 현재수금사용인코드 | STRING | 256 |
| 최초업로드_사용인코드 | STRING | 256 |
| 최초업로드_사원코드 | STRING | 256 |
| 최초업로드_사원명 | STRING | 256 |
| 비고 | STRING | 200 |
| DB계약적용여부 | STRING | 256 |
| 수금방법 | STRING | 20 |
| 이체일자 | STRING | 10 |
| 계약자생년월일 | STRING | 15 |
| 경과회차 | INT | 11 |

### `ds_IS139` (15 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 255 |
| CD_CODE | STRING | 255 |
| NM_CODE | STRING | 255 |
| NM_REMARK | STRING | 255 |
| NO_SORT | STRING | 255 |
| STR_RELATION1 | STRING | 255 |
| STR_RELATION2 | STRING | 255 |
| STR_RELATION3 | STRING | 255 |
| STR_RELATION4 | STRING | 255 |
| STR_RELATION5 | STRING | 255 |
| STR_RELATION6 | STRING | 255 |
| NUM_RELATION1 | STRING | 255 |
| NUM_RELATION2 | STRING | 255 |
| NUM_RELATION3 | STRING | 255 |
| NUM_RELATION4 | STRING | 255 |

### `ds_IS139_1` (15 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 255 |
| CD_CODE | STRING | 255 |
| NM_CODE | STRING | 255 |
| NM_REMARK | STRING | 255 |
| NO_SORT | STRING | 255 |
| STR_RELATION1 | STRING | 255 |
| STR_RELATION2 | STRING | 255 |
| STR_RELATION3 | STRING | 255 |
| STR_RELATION4 | STRING | 255 |
| STR_RELATION5 | STRING | 255 |
| STR_RELATION6 | STRING | 255 |
| NUM_RELATION1 | STRING | 255 |
| NUM_RELATION2 | STRING | 255 |
| NUM_RELATION3 | STRING | 255 |
| NUM_RELATION4 | STRING | 255 |

### `ds_gds_UserInfo` (13 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 100 |
| 사원명 | STRING | 100 |
| 권한 | STRING | 100 |
| 본부코드 | STRING | 100 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 100 |
| 지사명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 100 |
| 팀코드 | STRING | 256 |
| 팀명 | STRING | 100 |
| 버전 | STRING | 100 |
| 디비 | STRING | 256 |

### `ds_goods_gbn` (15 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 10 |
| CD_CODE | STRING | 10 |
| NM_CODE | STRING | 40 |
| NM_REMARK | STRING | 200 |
| NO_SORT | INT | 11 |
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

### `ds_input` (12 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 수납상태 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 조회구분 | STRING | 256 |
| 조회값 | STRING | 256 |
| 재직구분 | STRING | 256 |

### `ds_insureCode` (4 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 10 |
| CD_CODE | STRING | 10 |
| NM_CODE | STRING | 40 |
| STR_RELATION2 | STRING | 60 |

### `ds_insureKind` (15 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 255 |
| CD_CODE | STRING | 255 |
| NM_CODE | STRING | 255 |
| NM_REMARK | STRING | 255 |
| NO_SORT | STRING | 255 |
| STR_RELATION1 | STRING | 255 |
| STR_RELATION2 | STRING | 255 |
| STR_RELATION3 | STRING | 255 |
| STR_RELATION4 | STRING | 255 |
| STR_RELATION5 | STRING | 255 |
| STR_RELATION6 | STRING | 255 |
| NUM_RELATION1 | STRING | 255 |
| NUM_RELATION2 | STRING | 255 |
| NUM_RELATION3 | STRING | 255 |
| NUM_RELATION4 | STRING | 255 |

### `innerdataset` (10 cols)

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

## UI Components

### Labels (41)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_recruitFP`: 수금사원
- `stc_01`: 15
- `stc_03`: 5
- `sta_insure`: 보험사
- `stc_11`: 15
- `stc_13`: 15
- `sta_conDate`: 계약일자
- `stc_37`: 10
- `stc_02`: 20
- `sta_recruitFP00`: 모집사원
- `stc_04`: 15
- `stc_05`: 15
- `stc_06`: 15
- `stc_07`: 20
- `sta_insure00`: 계약구분
- `stc_08`: 15
- `stc_12`: 15
- `sta_conDate00`: 계약상태
- `stc_10`: 15
- `stc_14`: 15
- `sta_conDate01`: 수납상태
- `stc_15`: 15
- `stc_16`: 15
- `stc_17`: 5
- `stc_18`: 20
- `sta_insure01`: 추가조건
- `stc_19`: 15
- `stc_20`: 5
- `stc_21`: ※ 가상계좌 · 방문수금 · 부활건 등은 원수사 수금반영이 늦기 때문에 수금확인시 참고바랍니다.
- `stc_22`: ※ 계약상태가 정상이고 수납상태가 실효,실효예정인 경우 수납반영이 되지 않았거나 이관 또는 미성립계약일 수 있습니다.
- `stc_24`: 12
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_25`: 15
- `sta_dept02`: 수금사원 재직구분
- `stc_26`: ※ "월납화보험료"란, 보험료 납입방법 (월납, 2개월납, 6개월납, 연납, 일시납) 보험료를 월단위로 환산한 보험료를 의미합니다.
- _... and 1 more_

### Input Controls (13)
- **Edit** (5): edt_collectFP_nm, edt_collectFP_cd, edt_recruitFP_cd, edt_recruitFP_nm, edt_find
- **Combo** (6): cmb_status, cmb_sstatus, cmb_fnd, cmb_insuCode, cbo_insure, Combo01
- **Radio** (2): rdo_conType, Radio02

### Combo/Radio Options
- **cmb_sstatus** (Combo): 전체 | 정상=정상 | 연체=연체 | 실효=실효
- **cmb_fnd** (Combo): 전체 | 증권번호=증권번호 | 계약자명=계약자명 | 피보험자명=피보험자명
- **rdo_conType** (Radio): 전체 | 장기=장기 | 일반=일반
- **Radio02** (Radio): 전체 | L=생보 | N=손보

### Grid Columns

**`Grid00` (format=`default`)**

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
 구분 | 보험사구분 |  |
| 7 | 증권번호 | 증권번호 |  |
| 8 | 계약자 | 계약자 |  |
| 9 | 피보험자 | 피보험자 |  |
| 10 | 월납화보험료 | 월납화보험료 |  |
| 11 | 보험료 | 납입보험료 |  |
| 12 | 환산보험료 | 환산보험료 |  |
| 13 | 2차년환산 | 환산보험료2차 |  |
| 14 | 3차년환산 | 환산보험료3차 |  |
| 15 | 조정환산액 | 조정환산액 |  |
| 16 | 계약상태 | 계약상태명 |  |
| 17 | 계약상세 | 계약상세상태명 |  |
| 18 | 수납상태 | 수납상태 |  |
| 19 | 계약일자 | 계약일자 |  |
| 20 | 납입방법 | 납입방법 |  |
| 21 | 납입
 회차 | 납입회차 |  |
| 22 | 최종납일 | 최종납입일자 |  |
| 23 | 최종월도 | 최종납입월도 |  |
| 24 | 보험사상품코드 | 보험사상품코드 |  |
| 25 | 상품명 | 상품명 |  |
| 26 | 중분류 | 중분류 |  |
| 27 | 상품종류 | 상품종류 |  |
| 28 | 보험만기 | 보험만기 |  |
| 29 | 보험만기
 구분 | 보험만기구분 |  |
| 30 | 납입
 기간 | 납입기간 |  |
| 31 | 납입
 구분 | 납입구분 |  |
| 32 | 만기일자 | 만기일자 | yyyy-MM-dd |
| 33 | 상태변경일 | 계약상태변경일자 | yyyy-MM-dd |
| 34 | 사업단 | 사업단명 |  |
| 35 | 본부 | 본부명 |  |
| 36 | 지점 | 지점명 |  |
| 37 | 센터(팀) | 센터명 |  |
| 38 | 팀 | 팀명 |  |
| 39 | 비고 | 비고 |  |
| 40 | DB계약여부 | DB계약적용여부 |  |
| 41 | 수금방법 | 납입방법 |  |
| 42 | 이체일 | 이체일자 |  |
| 43 | 경과회차 | 경과회차 |  |
| 44 | 협회번호 | 협회지점번호 |  |
| 45 | 협회지점명 | 협회신고명 |  |
| 46 | 쉐어체크 | 쉐어체크 |  |
|  | NO |  |  |

**`Grid01_bak` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 수금사원 | 수금사원명 |  |
| 2 | 모집사원 | 모집사원명 |  |
| 3 | 보험사명 | 보험사명 |  |
| 4 | 구분 | 보험사구분 |  |
| 5 | 증권번호 | 증권번호 |  |
| 6 | 계약자 | 계약자 |  |
| 7 | 피보험자 | 피보험자 |  |
| 8 | 월납화보험료 | 월납화보험료 |  |
| 9 | 보험료 | 납입보험료 |  |
| 10 | 환산보험료 | 환산보험료 |  |
| 11 | 환산보험료2차 | 환산보험료2차 |  |
| 12 | 환산보험료3차 | 환산보험료3차 |  |
| 13 | 조정환산액 | 조정환산액 |  |
| 14 | 계약상태 | 계약상태 |  |
| 15 | 계약상세 | 계약상세상태 |  |
| 16 | 수납상태 | 수납상태 |  |
| 17 | 계약일자 | 계약일자 |  |
| 18 | 납입방법 | 납입방법 |  |
| 19 | 납입회차 | 납입회차 |  |
| 20 | 최종납일 | 최종납입일자 |  |
| 21 | 최종월도 | 최종납입월도 |  |
| 22 | 보험사상품코드 | 보험사상품코드 |  |
| 23 | 상품명 | 상품명 |  |
| 24 | 중분류 | 중분류 |  |
| 25 | 보종 | 보종코드 |  |
| 26 | 보종상세 | 보종상세 |  |
| 27 | 만기일자 | 만기일자 |  |
| 28 | 보험만기 | 보험만기 |  |
| 29 | 만기구분 | 보험만기구분 |  |
| 30 | 납입기간 | 납입기간 |  |
| 31 | 납입구분 | 납입구분 |  |
| 32 | 상태변경일 | 계약상태변경일자 |  |
| 33 | 사업단 | 사업단명 |  |
| 34 | 본부 | 본부명 |  |
| 35 | 지점 | 지점명 |  |
| 36 | 센터 | 센터명 |  |
| 37 | 팀 | 팀명 |  |
| 38 | 원수사용인코드 | 원수사수금사용인코드 |  |
| 39 | 비고 | 비고 |  |
| 40 | DB계약여부 | DB계약적용여부 |  |
|  | 수금사원코드 | 수금사원코드 |  |

### Buttons (10)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_collectFP_clear`: **...** → `div_search_btn_collectFP_clear_onclick`
- `btn_recruitFP_clear`: **...** → `div_search_btn_recruitFP_clear_onclick`
- `Button03`: **CSV** → `div_search_Button03_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[required]** `cmb.index == 0 \|\| comSys.transNullToEmpty(cmb.value) == ""` → 검색 조건을 선택하세요 !
