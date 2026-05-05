# Pay\PayEtcDeductPgm.xfdl

## API Calls (3)

**1. line 137** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input

**2. line 266** — callback: `fn_afterSave`

**3. line 630** — callback: `fn_afterAllDelete`
- inDatasets: ds_input=ds_input

## DTOs (Datasets)

### `ds_code` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 10 |
| 코드명 | STRING | 50 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 8 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 등록사원코드 | STRING | 10 |
| 작업구분 | STRING | 50 |

### `ds_insure` (1 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |

### `ds_list` (12 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | BIGDECIMAL | 20 |
| 지급년월 | STRING | 6 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 구분코드 | STRING | 10 |
| 구분명 | STRING | 50 |
| 과표여부 | STRING | 1 |
| 기지급공제여부 | STRING | 1 |
| 원천세공제여부 | STRING | 1 |
| 지급공제항목 | STRING | 100 |
| 지급공제액 | BIGDECIMAL | 20 |
| 비고 | STRING | 100 |

### `ds_list01` (22 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 이행보증보험료공제 | BIGDECIMAL | 20 |
| 지원보증보험료공제 | BIGDECIMAL | 20 |
| 신원보증보험료공제 | BIGDECIMAL | 20 |
| SCC | BIGDECIMAL | 20 |
| 손보응시등록수수료 | BIGDECIMAL | 20 |
| 미환수상환액 | BIGDECIMAL | 20 |
| 정착지원수수료회입 | BIGDECIMAL | 20 |
| 시책물품회입 | BIGDECIMAL | 20 |
| APP보험료공제 | BIGDECIMAL | 20 |
| 민영보험공제 | BIGDECIMAL | 20 |
| MDRT등록비공제 | BIGDECIMAL | 20 |
| 연말정산공제 | BIGDECIMAL | 20 |
| 산재보험공제 | BIGDECIMAL | 20 |
| FP컨퍼런스 | BIGDECIMAL | 20 |
| 채권압류금액공제 | BIGDECIMAL | 20 |
| 한국기업데이터 | BIGDECIMAL | 20 |
| 학자금상환 | BIGDECIMAL | 20 |
| VIP세미나 | BIGDECIMAL | 20 |
| 일련번호 | BIGDECIMAL | 20 |
| 지급년월 | STRING | 6 |
| 사원명 | STRING | 50 |

### `ds_list02` (34 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 장례서비스 | BIGDECIMAL | 20 |
| 장기위촉시상품 | BIGDECIMAL | 20 |
| Fast_Start | BIGDECIMAL | 20 |
| MET_1810_캠페인 | BIGDECIMAL | 20 |
| 푸르덴셜생명 | BIGDECIMAL | 20 |
| 한화생명 | BIGDECIMAL | 20 |
| 건강검진 | BIGDECIMAL | 20 |
| 리쿠르팅지원 | BIGDECIMAL | 20 |
| 동양생명 | BIGDECIMAL | 20 |
| 삼성생명 | BIGDECIMAL | 20 |
| 창립기념 | BIGDECIMAL | 20 |
| Acting_MP | BIGDECIMAL | 20 |
| 강사료 | BIGDECIMAL | 20 |
| 출장비 | BIGDECIMAL | 20 |
| 미래에셋 | BIGDECIMAL | 20 |
| MMC | BIGDECIMAL | 20 |
| 복리후생 | BIGDECIMAL | 20 |
| Special_Subsidy | BIGDECIMAL | 20 |
| w_challenge | BIGDECIMAL | 20 |
| ActingMP_정착지원금 | BIGDECIMAL | 20 |
| MDRT | BIGDECIMAL | 20 |
| Agency_Growth_Promotion | BIGDECIMAL | 20 |
| PB적립금 | BIGDECIMAL | 20 |
| 소비자보호_우수지점 | BIGDECIMAL | 20 |
| KB손보 | BIGDECIMAL | 20 |
| 동부화재 | BIGDECIMAL | 20 |
| 메리츠화재 | BIGDECIMAL | 20 |
| 한화손보 | BIGDECIMAL | 20 |
| 현대해상 | BIGDECIMAL | 20 |
| 삼성화재 | BIGDECIMAL | 20 |
| 일련번호 | BIGDECIMAL | 20 |
| 지급년월 | STRING | 6 |
| 사원명 | STRING | 50 |

### `ds_list03` (10 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 보험사명 | STRING | 10 |
| 시상구분 | STRING | 20 |
| 시상내역 | STRING | 100 |
| 시상금 | BIGDECIMAL | 20 |
| 일련번호 | BIGDECIMAL | 20 |
| 지급년월 | STRING | 6 |
| 사원명 | STRING | 50 |
| 보험사코드 | STRING | 10 |
| 작업구분 | STRING | 100 |

### `ds_list04` (10 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 보험사명 | STRING | 10 |
| 시상구분 | STRING | 20 |
| 시상내역 | STRING | 100 |
| 시상금 | BIGDECIMAL | 20 |
| 일련번호 | BIGDECIMAL | 20 |
| 지급년월 | STRING | 6 |
| 사원명 | STRING | 50 |
| 보험사코드 | STRING | 10 |
| 작업구분 | STRING | 100 |

## UI Components

### Labels (15)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `sta_cdAuthority`: 지급년월
- `stc_02`: 15
- `sta_collectSw`: 사원
- `stc_03`: 15
- `stc_01`: 15
- `sta_workname`: 지급공제구분
- `stc_40`: 10
- `st_STitle`: 예외처리[기타지급공제] 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_06`: 15
- `stc_02`: 15

### Input Controls (3)
- **Edit** (2): edt_sw_cd, edt_collectSw_nm
- **Combo** (1): cbo_JigubGbn

### UI ↔ Dataset Bindings (3)
- `div_search.edt_sw_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_collectSw_nm.value` ↔ `ds_input.사원명`
- `div_search.cbo_JigubGbn.value` ↔ `ds_input.작업구분`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 구분명 | 구분명 |  |
| 4 | 과표
 여부 | 과표여부 |  |
| 5 | 기지급
 공제여부 | 기지급공제여부 |  |
| 6 | 지급공제항목 | 지급공제항목 |  |
| 7 | 지급공제액 | 지급공제액 |  |
|  | 지급년월 | 지급년월 |  |

**`exGrid03` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 보험사명 | 보험사명 |  |
| 4 | 시상구분 | 시상구분 |  |
| 5 | 시상내역 | 시상내역 |  |
| 6 | 시상금 | 시상금 |  |
|  | 지급년월 | 지급년월 |  |

**`exGrid04` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 보험사명 | 보험사명 |  |
| 4 | 시상구분 | 시상구분 |  |
| 5 | 시상내역 | 시상내역 |  |
| 6 | 시상금 | 시상금 |  |
|  | 지급년월 | 지급년월 |  |

**`exGrid_sample01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 이행보증
 보험료공제 | 이행보증보험료공제 |  |
| 2 | 지원보증
 보험료공제 | 지원보증보험료공제 |  |
| 3 | 신원보증
 보험료공제 | 신원보증보험료공제 |  |
| 4 | SCC | SCC |  |
| 5 | 손보응시
 등록수수료 | 손보응시등록수수료 |  |
| 6 | 미환수
 상환액 | 미환수상환액 |  |
| 7 | 정착지원
 수수료회입 | 정착지원수수료회입 |  |
| 8 | 시책물품
 회입 | 시책물품회입 |  |
| 9 | APP보험료
 공제 | APP보험료공제 |  |
| 10 | 민영
 보험공제 | 민영보험공제 |  |
| 11 | MDRT
 등록비공제 | MDRT등록비공제 |  |
| 12 | 연말정산
 공제 | 연말정산공제 |  |
| 13 | 산재보험
 공제 | 산재보험공제 |  |
| 14 | FP
 컨퍼런스 | FP컨퍼런스 |  |
| 15 | 채권압류
 금액공제 | 채권압류금액공제 |  |
| 16 | 한국기업
 데이터 | 한국기업데이터 |  |
| 17 | 학자금
 상환 | 학자금상환 |  |
| 18 | VIP
 세미나 | VIP세미나 |  |
|  | 사원코드 | 사원코드 |  |

**`exGrid_sample02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 장례서비스 | 장례서비스 |  |
| 2 | 장기위촉
 시상품 | 장기위촉시상품 |  |
| 3 | Fast Start | Fast_Start |  |
| 4 | MET 1810
 캠페인 | MET_1810_캠페인 |  |
| 5 | 푸르덴셜
 생명 | 푸르덴셜생명 |  |
| 6 | 한화생명 | 한화생명 |  |
| 7 | 건강검진 | 건강검진 |  |
| 8 | 리쿠르팅
 지원 | 리쿠르팅지원 |  |
| 9 | 동양생명 | 동양생명 |  |
| 10 | 삼성생명 | 삼성생명 |  |
| 11 | 창립기념 | 창립기념 |  |
| 12 | Acting MP | Acting_MP |  |
| 13 | 강사료 | 강사료 |  |
| 14 | 출장비 | 출장비 |  |
| 15 | 미래에셋 | 미래에셋 |  |
| 16 | MMC | MMC |  |
| 17 | 복리후생 | 복리후생 |  |
| 18 | Special
 Subsidy | Special_Subsidy |  |
| 19 | w challenge | w_challenge |  |
| 20 | ActingMP
 정착지원금 | ActingMP_정착지원금 |  |
| 21 | MDRT | MDRT |  |
| 22 | Agency
 Growth 
 Promotion | Agency_Growth_Promotion |  |
| 23 | PB적립금 | PB적립금 |  |
| 24 | 소비자보호
 우수지점 | 소비자보호_우수지점 |  |
| 25 | KB손보 | KB손보 |  |
| 26 | 동부화재 | 동부화재 |  |
| 27 | 메리츠화재 | 메리츠화재 |  |
| 28 | 한화손보 | 한화손보 |  |
| 29 | 현대해상 | 현대해상 |  |
| 30 | 삼성화재 | 삼성화재 |  |
|  | 사원코드 | 사원코드 |  |

**`exGrid_sample03` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 보험사명 |  |
| 2 | 시상구분 | 시상구분 |  |
| 3 | 시상내역 | 시상내역 |  |
| 4 | 시상금 | 시상금 |  |
|  | 사원코드 | 사원코드 |  |

**`exGrid_sample04` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 보험사명 |  |
| 2 | 시상구분 | 시상구분 |  |
| 3 | 시상내역 | 시상내역 |  |
| 4 | 시상금 | 시상금 |  |
|  | 사원코드 | 사원코드 |  |

### Buttons (14)
- `btn_initCollectSw`: **..** → `div_search_btn_initCollectSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_add`: **행추가** → `btn_add_onclick`
- `btn_del`: **행삭제** → `btn_del_onclick`
- `btn_allDel`: **일괄삭제** → `btn_allDel_onclick`
- `btn_uploadExcel`: **[시책금] 엑셀자료 업로드** → `btn_uploadExcel_onclick`
- `btn_downExcel`: **엑셀양식 다운로드** → `btn_downExcel_onclick`
- `btn_uploadExcel`: **[시책물품(생보/손보)] 엑셀자료 업로드** → `btn_uploadExcel_onclick`
- `btn_downExcel`: **엑셀양식 다운로드** → `btn_downExcel_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[business]** `fv_TabGbn == 0` → [기타지급공제총괄]에서는 [저장] 할 수  없습니다.
