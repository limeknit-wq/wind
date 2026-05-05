# Pay\PayRuleReg_H.xfdl

## API Calls (3)

**1. line 152** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 191** — callback: `fn_afterSave`
- args: `작업구분=I`
- inDatasets: ds_input=ds_list:U

**3. line 280** — callback: `fn_afterDelete`
- inDatasets: ds_input=ds_in_del:U

## DTOs (Datasets)

### `ds_in_del` (26 cols)

| Column | Type | Size |
|---|---|---|
| 작업구분 | STRING | 256 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 직급 | STRING | 100 |
| 시작일자 | STRING | 10 |
| 종료일자 | STRING | 10 |
| 보험사구분 | STRING | 20 |
| 보험사코드 | STRING | 10 |
| 보험사명 | STRING | 40 |
| 선지급개월 | INT | 11 |
| 상품보종 | STRING | 20 |
| 초회수수료 | BIGDECIMAL | 8 |
| 유지수수료 | BIGDECIMAL | 8 |
| 일반수수료 | BIGDECIMAL | 8 |
| 자동차수수료 | BIGDECIMAL | 8 |
| 수금수수료 | BIGDECIMAL | 8 |
| 본부코드 | STRING | 10 |
| 본부명 | STRING | 80 |
| 지사코드 | STRING | 10 |
| 지사명 | STRING | 80 |
| 지점코드 | STRING | 10 |
| 지점명 | STRING | 80 |
| 센터코드 | STRING | 10 |
| 센터명 | STRING | 80 |
| 팀코드 | STRING | 10 |
| 팀명 | STRING | 80 |

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 조회기준 | STRING | 10 |
| 본부코드 | STRING | 10 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 10 |
| 팀코드 | STRING | 10 |
| 사원코드 | STRING | 10 |

### `ds_list` (25 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 직급 | STRING | 100 |
| 시작일자 | STRING | 10 |
| 종료일자 | STRING | 10 |
| 보험사구분 | STRING | 20 |
| 보험사코드 | STRING | 10 |
| 보험사명 | STRING | 40 |
| 선지급개월 | INT | 11 |
| 상품보종 | STRING | 20 |
| 초회수수료 | BIGDECIMAL | 8 |
| 유지수수료 | BIGDECIMAL | 8 |
| 일반수수료 | BIGDECIMAL | 8 |
| 자동차수수료 | BIGDECIMAL | 8 |
| 수금수수료 | BIGDECIMAL | 8 |
| 본부코드 | STRING | 10 |
| 본부명 | STRING | 80 |
| 지사코드 | STRING | 10 |
| 지사명 | STRING | 80 |
| 지점코드 | STRING | 10 |
| 지점명 | STRING | 80 |
| 센터코드 | STRING | 10 |
| 센터명 | STRING | 80 |
| 팀코드 | STRING | 10 |
| 팀명 | STRING | 80 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (17)
- `stc_40`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `sta_gbnDt02`: 조회구분
- `stc_09`: 20
- `stc_35`: 10
- `stc_04`: 10
- `sta_gbn`: 조직
- `stc_05`: 15
- `stc_13`: 15
- `stc_01`: 10
- `stc_02`: 20
- `sta_gbnDt01`: 사원
- `stc_08`: 15
- `stc_10`: 15
- `stc_11`: 15
- `stc_00`: 15

### Input Controls (3)
- **Edit** (2): edt_empNo, edt_empNm
- **Radio** (1): rdo_schGbn

### Combo/Radio Options
- **rdo_schGbn** (Radio): 현재=현재규정 | 전체=전체규정

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 직급 | 직급 |  |
| 4 | 적용기간 | 시작일자 |  |
| 6 | 보험사구분 | 보험사구분 |  |
| 7 | 보험사명 | 보험사명 |  |
| 8 | 선지급개월 | 선지급개월 |  |
| 9 | 상품보종 | 상품보종 |  |
| 10 | 모집수수료 | 초회수수료 | ##0.00 |
| 11 | 계약관리수수료 | 유지수수료 | ##0.00 |
| 12 | 일반수수료 | 일반수수료 | ##0.00 |
| 13 | 자동차수수료 | 자동차수수료 | ##0.00 |
| 14 | 수금수수료 | 수금수수료 | ##0.00 |
| 15 | 사업단 | 본부명 |  |
| 16 | 본부 | 지사명 |  |
| 17 | 지점 | 지점명 |  |
| 18 | 센터(팀) | 센터명 |  |
| 19 | 팀 | 팀명 |  |
|  |  | 규정삭제 |  |

### Buttons (9)
- `btn_initCollectSw`: **..** → `div_search_btn_initCollectSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_baseRuleSet`: **규정기초설정** → `btn_basicSet_onclick`
- `btn_empRuleCopy`: **사원규정복사** → `btn_ruleCopy_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[required]** `Base.isEmpty(sDeptCd[0].code) && gbn == "조회"` → 조직을 선택하세요.
