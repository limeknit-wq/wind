# Company\PayContractDetailList_STD_ifc.xfdl

## API Calls (1)

**1. line 104** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (12 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 255 |
| 사원코드 | STRING | 15 |
| 보험사코드 | STRING | 255 |
| 본부코드 | STRING | 15 |
| 지사코드 | STRING | 15 |
| 지점코드 | STRING | 15 |
| 센터코드 | STRING | 15 |
| 팀코드 | STRING | 15 |
| 점포코드 | STRING | 256 |
| 구분 | STRING | 10 |
| 증권번호 | STRING | 30 |
| 보험사구분 | STRING | 255 |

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

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (26)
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
- `Static08`: * 최종납입일 : 계약월 + 납입회차 로 역산 (보험사별 제공되는 수수료 데이터에 최종납입일이 정확하게 표현 안됨)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (6)
- **Edit** (3): edt_sawon_cd, edt_sawon_nm, Edit00
- **Combo** (2): cbo_insure, Combo01
- **Radio** (1): rdo_insGbn

### Combo/Radio Options
- **Combo01** (Combo): 정상=정상 | 예외=예외 | 시책제외=시책제외 | 전체=전체
- **rdo_insGbn** (Radio): 전체 | L=생보 | N=손보

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 수령사원명 |  |
| 2 | 사업부 | 사업단명 |  |
| 3 | 본부 | 본부명 |  |
| 4 | 지점 | 지점명 |  |
| 5 | 센터(팀) | 센터명 |  |
| 6 | 팀 | 팀명 |  |
| 7 | 증권번호 | (expr) |  |
| 8 | 상품구분 | 상품구분 |  |
| 9 | 상품명 | 상품명 |  |
| 10 | 계약일자 | 계약일자 |  |
| 11 | 보험사명 | 제휴사명 |  |
| 12 | 계약자 | 계약자명 |  |
| 13 | 납입방법 | 납입방법 |  |
| 14 | 납입회차 | 납입회차 |  |
| 15 | 계약구분 | 구분 |  |
| 16 | 차량번호 | 차량번호 |  |
| 17 | 상세구분 | 상세구분 |  |
| 18 | 최종납입일 | 최종납입일 |  |
| 19 | 상태 | 상태 |  |
| 20 | 보험료 | 보험료 |  |
| 21 | 환산보험료 | 환산보험료 |  |
| 22 | OA환산 | OA환산 |  |
| 23 | 초회수수료 | 초회수수료 |  |
| 24 | OA수수료 | OA수수료 |  |
| 25 | 유지수수료 | 유지수수료 |  |
| 26 | 환수수수료 | 환수수수료 |  |
| 27 | 기타수수료 | 기타수수료 |  |
| 28 | 수수료총액 | 수수료총액 |  |
| 29 | 총액(OA제외) | 총액OA제외 |  |
| 30 | 수금수수료 | 수금수수료 |  |
| 31 | 자동차비례 | 자동차비례수수료 |  |
| 32 | 자동차성과 | 자동차성과수수료 |  |
| 33 | 제휴사구분 | 제휴사구분 |  |
| 34 | 보종 | 보종 |  |
|  | 사원코드 | 수령사원코드 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_dwnExcel00`: **csv 내려받기** → `btn_dwnExcel00_onclick`
- `btn_dwnExcel01`: **csv 내려받기2** → `div_search_btn_dwnExcel01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
