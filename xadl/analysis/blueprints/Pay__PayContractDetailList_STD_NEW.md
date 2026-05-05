# Pay\PayContractDetailList_STD_NEW.xfdl

## API Calls (1)

**1. line 103** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (12 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 8 |
| 사원코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 본부코드 | STRING | 10 |
| 지사코드 | STRING | 10 |
| 지점코드 | STRING | 10 |
| 센터코드 | STRING | 10 |
| 팀코드 | STRING | 10 |
| 구분 | STRING | 10 |
| 증권번호 | STRING | 30 |
| 보험사구분 | STRING | 50 |
| 조회조직구분 | STRING | 10 |

### `ds_list` (36 cols)

| Column | Type | Size |
|---|---|---|
| 수령사원코드 | STRING | 256 |
| 수령사원명 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 상품구분 | STRING | 256 |
| 상품명 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 제휴사명 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 최종납입일 | STRING | 256 |
| 구분 | STRING | 256 |
| 상세구분 | STRING | 256 |
| 상태 | STRING | 256 |
| 보험료 | FLOAT | 10 |
| 환산보험료 | FLOAT | 10 |
| OA환산 | FLOAT | 10 |
| 초회수수료 | FLOAT | 15 |
| 유지수수료 | FLOAT | 10 |
| 환수수수료 | FLOAT | 10 |
| OA수수료 | FLOAT | 10 |
| 기타수수료 | FLOAT | 10 |
| 수수료총액 | FLOAT | 10 |
| 총액OA제외 | FLOAT | 10 |
| 지급수수료 | FLOAT | 10 |
| 차량번호 | STRING | 256 |
| 자동차비례수수료 | FLOAT | 10 |
| 자동차성과수수료 | FLOAT | 10 |
| 수금수수료 | FLOAT | 10 |
| 제휴사구분 | STRING | 10 |
| 보종 | STRING | 50 |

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

### Labels (34)
- `stc_40`: 15
- `stc_02`: 3
- `stc_09`: 20
- `stc_35`: 10
- `stc_01`: 10
- `stc_02`: 3
- `sta_cdParentSearch`: 업적년월
- `sta_cdParentSearch00`: 조직
- `stc_03`: 15
- `sta_cdParentSearch01`: 사원
- `stc_04`: 15
- `stc_05`: 15
- `sta_ynRetire`: 보험사
- `stc_07`: 15
- `stc_10`: 15
- `stc_00`: 15
- `sta_ynRetire00`: 증권번호
- `stc_06`: 15
- `stc_08`: 15
- `stc_11`: 15
- `sta_cdParentSearch02`: 조회구분
- `stc_12`: 15
- `stc_13`: 20
- `stc_14`: 15
- `stc_15`: 15
- `stc_16`: 3
- `stc_17`: 20
- `sta_cdParentSearch03`: 조회기준
- `stc_18`: 20
- `stc_19`: 15
- `Static08`: * 모집자(수금자) 선택시 : 조직 및 사원은 모집자(수금자) 기준의 조직 및 사원임
- `Static00`: * [수금자 선택 조회] 업적년월 : 2020.06월 이후부터 가능
- `Static08`: * 최종납입일 : 계약월 + 납입회차 로 역산 (보험사별 제공되는 수수료 데이터에 최종납입일이 정확하게 표현 안됨)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (7)
- **Edit** (3): edt_sawon_cd, edt_sawon_nm, Edit00
- **Combo** (2): cbo_insure, Combo01
- **Radio** (2): rdo_insGbn, rdo_JojicGbn

### Combo/Radio Options
- **Combo01** (Combo): 정상=정상 | 예외=예외 | 시책제외=시책제외 | 전체=전체
- **rdo_insGbn** (Radio): 전체 | L=생보 | N=손보
- **rdo_JojicGbn** (Radio): 모집=모집자 | 수금=수금자

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 수령사원명 |  |
| 2 | 사업단명 | 사업단명 |  |
| 3 | 본부명 | 본부명 |  |
| 4 | 지점명 | 지점명 |  |
| 5 | 센터(팀)명 | 센터명 |  |
| 6 | 팀명 | 팀명 |  |
| 7 | 증권번호 | (expr) |  |
| 8 | 상품
 구분 | 상품구분 |  |
| 9 | 상품명 | 상품명 |  |
| 10 | 계약일자 | 계약일자 |  |
| 11 | 보험사명 | 보험사명 |  |
| 12 | 계약자 | 계약자명 |  |
| 13 | 납입방법 | 납입방법 |  |
| 14 | 납입
 회차 | 납입회차 |  |
| 15 | 계약
 구분 | 구분 |  |
| 16 | 차량번호 | 차량번호 |  |
| 17 | 상세구분 | 상세구분 |  |
| 18 | 최종
 납입일 | 최종납입일 |  |
| 19 | 상태 | 상태 |  |
| 20 | 보험료 | 보험료 |  |
| 21 | 환산보험료 | 환산보험료 |  |
| 22 | OA환산 | OA환산 |  |
| 23 | 모집수수료 | 초회수수료 |  |
| 24 | OA수수료 | OA수수료 |  |
| 25 | 계약관리수수료 | 유지수수료 |  |
| 26 | 환수수수료 | 환수수수료 |  |
| 27 | 기타수수료 | 기타수수료 |  |
| 28 | 수수료총액 | 수수료총액 |  |
| 29 | 총액(OA제외) | 총액OA제외 |  |
| 30 | 수금
 수수료 | 수금수수료 |  |
| 31 | 자동차
 비례 | 자동차비례수수료 |  |
| 32 | 자동차
 성과 | 자동차성과수수료 |  |
| 33 | 보험사
 구분 | 보험사구분 |  |
| 34 | 보종 | 보종 |  |
| 35 | 수금사원정보 | 수금사원코드 |  |
| 35 | 사원코드 | 수금사원코드 |  |
| 36 | 사원명 | 수금사원명 |  |
| 37 | 사업단명 | 수금사업단명 |  |
| 38 | 본부명 | 수금본부명 |  |
| 39 | 지점명 | 수금지점명 |  |
| 40 | 센터(팀)명 | 수금센터명 |  |
| 41 | 팀명 | 수금팀명 |  |
|  | 모집사원정보 | 수령사원코드 |  |
|  | 사원코드 | 수령사원코드 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_dwnExcel00`: **csv 내려받기** → `btn_dwnExcel00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
