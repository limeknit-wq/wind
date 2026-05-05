# Pay\PayRuleReg_Busan.xfdl

## API Calls (5)

**1. line 221** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_reg=ds_output

**2. line 262** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_search=ds_output

**3. line 300** — callback: `fn_afterSave`
- args: `작업구분=I`
- inDatasets: ds_input=ds_reg:U

**4. line 401** — callback: `fn_afterDelete`
- args: `작업구분=D`
- inDatasets: ds_input=ds_reg:A

**5. line 445** — callback: `fn_afterDelete`
- inDatasets: ds_input=ds_in_del:U

## DTOs (Datasets)

### `ds_in_del` (7 cols)

| Column | Type | Size |
|---|---|---|
| 작업구분 | STRING | 255 |
| SEQ | STRING | 255 |
| 본부코드 | STRING | 255 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 255 |
| 팀코드 | STRING | 255 |
| 사원코드 | STRING | 256 |

### `ds_input` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 20 |
| 사업단코드 | STRING | 10 |
| 본부코드 | STRING | 10 |
| 지점코드 | STRING | 10 |
| 팀코드 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 보종 | STRING | 10 |
| 보험사코드 | STRING | 20 |
| 보험사구분 | STRING | 10 |
| 직책코드 | STRING | 256 |

### `ds_itemType` (3 cols)

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 256 |
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_reg` (96 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 256 |
| 본부코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책명 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 상품보종 | STRING | 256 |
| 납입시작 | STRING | 256 |
| 납입종료 | STRING | 256 |
| 납입주기 | STRING | 256 |
| 상품코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 지급기준 | STRING | 256 |
| 수수료직급 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 총지급회차 | STRING | 256 |
| 총지급율 | STRING | 256 |
| 선지급월 | STRING | 256 |
| 연체 | STRING | 256 |
| 보험보증 | STRING | 256 |
| 초회지급기준 | STRING | 256 |
| 적립율 | STRING | 256 |
| 지급제한일자 | STRING | 256 |
| 지급율01 | STRING | 256 |
| 지급율02 | STRING | 256 |
| 지급율03 | STRING | 256 |
| 지급율04 | STRING | 256 |
| 지급율05 | STRING | 256 |
| 지급율06 | STRING | 256 |
| 지급율07 | STRING | 256 |
| 지급율08 | STRING | 256 |
| 지급율09 | STRING | 256 |
| 지급율10 | STRING | 256 |
| 지급율11 | STRING | 256 |
| 지급율12 | STRING | 256 |
| 지급율13 | STRING | 256 |
| 지급율14 | STRING | 256 |
| 지급율15 | STRING | 256 |
| 지급율16 | STRING | 256 |
| 지급율17 | STRING | 256 |
| 지급율18 | STRING | 256 |
| 지급율19 | STRING | 256 |
| 지급율20 | STRING | 256 |
| 지급율21 | STRING | 256 |
| 지급율22 | STRING | 256 |
| 지급율23 | STRING | 256 |
| 지급율24 | STRING | 256 |
| 지급율25 | STRING | 256 |
| 지급율26 | STRING | 256 |
| 지급율27 | STRING | 256 |
| 지급율28 | STRING | 256 |
| 지급율29 | STRING | 256 |
| 지급율30 | STRING | 256 |
| 지급율31 | STRING | 256 |
| 지급율32 | STRING | 256 |
| 지급율33 | STRING | 256 |
| 지급율34 | STRING | 256 |
| 지급율35 | STRING | 256 |
| 지급율36 | STRING | 256 |
| 지급율37 | STRING | 256 |
| 지급율38 | STRING | 256 |
| 지급율39 | STRING | 256 |
| 지급율40 | STRING | 256 |
| 지급율41 | STRING | 256 |
| 지급율42 | STRING | 256 |
| 지급율43 | STRING | 256 |
| 지급율44 | STRING | 256 |
| 지급율45 | STRING | 256 |
| 지급율46 | STRING | 256 |
| 지급율47 | STRING | 256 |
| 지급율48 | STRING | 256 |
| 지급율49 | STRING | 256 |
| 지급율50 | STRING | 256 |
| 지급율51 | STRING | 256 |
| 지급율52 | STRING | 256 |
| 지급율53 | STRING | 256 |
| 지급율54 | STRING | 256 |
| 지급율55 | STRING | 256 |
| 지급율56 | STRING | 256 |
| 지급율57 | STRING | 256 |
| 지급율58 | STRING | 256 |
| 지급율59 | STRING | 256 |
| 지급율60 | STRING | 256 |
| 종료구분 | STRING | 256 |
| 구분2 | STRING | 256 |

### `ds_search` (65 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 100 |
| 시작일자 | STRING | 100 |
| 종료일자 | STRING | 100 |
| 보험사명 | STRING | 100 |
| 상품보종 | STRING | 256 |
| 지급율01 | STRING | 100 |
| 지급율02 | STRING | 100 |
| 지급율03 | STRING | 100 |
| 지급율04 | STRING | 100 |
| 지급율05 | STRING | 100 |
| 지급율06 | STRING | 100 |
| 지급율07 | STRING | 100 |
| 지급율08 | STRING | 100 |
| 지급율09 | STRING | 100 |
| 지급율10 | STRING | 100 |
| 지급율11 | STRING | 100 |
| 지급율12 | STRING | 100 |
| 지급율13 | STRING | 100 |
| 지급율14 | STRING | 100 |
| 지급율15 | STRING | 100 |
| 지급율16 | STRING | 100 |
| 지급율17 | STRING | 100 |
| 지급율18 | STRING | 100 |
| 지급율19 | STRING | 100 |
| 지급율20 | STRING | 100 |
| 지급율21 | STRING | 100 |
| 지급율22 | STRING | 100 |
| 지급율23 | STRING | 100 |
| 지급율24 | STRING | 100 |
| 지급율25 | STRING | 100 |
| 지급율26 | STRING | 100 |
| 지급율27 | STRING | 100 |
| 지급율28 | STRING | 100 |
| 지급율29 | STRING | 100 |
| 지급율30 | STRING | 100 |
| 지급율31 | STRING | 100 |
| 지급율32 | STRING | 100 |
| 지급율33 | STRING | 100 |
| 지급율34 | STRING | 100 |
| 지급율35 | STRING | 100 |
| 지급율36 | STRING | 100 |
| 지급율37 | STRING | 100 |
| 지급율38 | STRING | 100 |
| 지급율39 | STRING | 100 |
| 지급율40 | STRING | 100 |
| 지급율41 | STRING | 100 |
| 지급율42 | STRING | 100 |
| 지급율43 | STRING | 100 |
| 지급율44 | STRING | 100 |
| 지급율45 | STRING | 100 |
| 지급율46 | STRING | 100 |
| 지급율47 | STRING | 100 |
| 지급율48 | STRING | 100 |
| 지급율49 | STRING | 100 |
| 지급율50 | STRING | 100 |
| 지급율51 | STRING | 100 |
| 지급율52 | STRING | 100 |
| 지급율53 | STRING | 100 |
| 지급율54 | STRING | 100 |
| 지급율55 | STRING | 100 |
| 지급율56 | STRING | 100 |
| 지급율57 | STRING | 100 |
| 지급율58 | STRING | 100 |
| 지급율59 | STRING | 100 |
| 지급율60 | STRING | 100 |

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

### Labels (39)
- `sta_gbnDt03`: 보험사
- `sta_gbnDt02`: 조회구분
- `stc_09`: 20
- `stc_35`: 10
- `stc_04`: 10
- `sta_gbn`: 조직
- `stc_05`: 15
- `stc_13`: 15
- `stc_01`: 10
- `stc_02`: 20
- `stc_07`: 15
- `sta_gbnDt01`: 사원
- `stc_08`: 15
- `stc_10`: 15
- `stc_11`: 15
- `stc_12`: 15
- `stc_00`: 15
- `sta_gbnDt00`: 보종
- `stc_03`: 15
- `stc_40`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `sta_rule`: 지급율설정 : 
- `sta_rule00`: 회차
- `Static00`: -
- `sta_rule01`: %
- `stc_09`: 20
- `stc_35`: 10
- `stc_04`: 10
- `stc_13`: 15
- `sta_gbnDt03`: 보험사
- `stc_12`: 15
- `sta_gbnDt00`: 직책
- `stc_00`: 15
- `sta_gbn`: 조직
- `stc_05`: 15
- `stc_01`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_04`: 10

### Input Controls (11)
- **Edit** (5): edt_empNo, edt_empNm, edt_start, edt_end, edt_Value
- **Combo** (2): cbo_bojong, cbo_rank
- **Radio** (3): rdo_schGbn, rdo_insGbn, rdo_insGbn
- **CheckBox** (1): cb_All

### Combo/Radio Options
- **cbo_bojong** (Combo): - 전체 - | 장기=장기 | 일반=일반 | 자동차=자동차
- **rdo_schGbn** (Radio): 현재=현재규정 | 전체=전체규정
- **rdo_insGbn** (Radio): 전체 | 생보=생보 | 손보=손보 | 생보=생보 | 손보=손보

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지급제한일자 | 시작일자 |  |
| 1 | 시작일자 | 시작일자 |  |
| 2 | 입력일자 | 종료일자 |  |
| 2 | 종료일자 | 종료일자 |  |
| 3 | 사업단 | 선지급개월수 |  |
| 3 | 선지급월 | 선지급개월수 |  |
| 4 | 본부 | 총지급회차 |  |
| 4 | 총지급회차 | 총지급회차 |  |
| 5 | 지점 | 지급율01 |  |
| 5 | 1회차 | 지급율01 |  |
| 6 | 센터(팀) | 지급율02 |  |
| 6 | 2회차 | 지급율02 |  |
| 7 | 팀 | 지급율03 |  |
| 7 | 3회차 | 지급율03 |  |
| 8 | 사원코드 | 지급율04 |  |
| 8 | 4회차 | 지급율04 |  |
| 9 | 사원명 | 지급율05 |  |
| 9 | 5회차 | 지급율05 |  |
| 10 | 직급 | 지급율06 |  |
| 10 | 6회차 | 지급율06 |  |
| 11 | 재직구분 | 지급율07 |  |
| 11 | 7회차 | 지급율07 |  |
| 12 | 보험사구분 | 지급율08 |  |
| 12 | 8회차 | 지급율08 |  |
| 13 | 보험사명 | 지급율09 |  |
| 13 | 9회차 | 지급율09 |  |
| 14 | 선지급월 | 지급율10 |  |
| 14 | 10회차 | 지급율10 |  |
| 15 | 총지급회차 | 지급율11 |  |
| 15 | 11회차 | 지급율11 |  |
| 16 | 상품보종 | 지급율12 |  |
| 16 | 12회차 | 지급율12 |  |
| 17 | 시작일자 | 지급율13 |  |
| 17 | 13회차 | 지급율13 |  |
| 18 | 종료일자 | 지급율14 |  |
| 18 | 14회차 | 지급율14 |  |
| 19 | 1회차 | 지급율15 |  |
| 19 | 15회차 | 지급율15 |  |
| 20 | 2회차 | 지급율16 |  |
| 20 | 16회차 | 지급율16 |  |
| 21 | 3회차 | 지급율17 |  |
| 21 | 17회차 | 지급율17 |  |
| 22 | 4회차 | 지급율18 |  |
| 22 | 18회차 | 지급율18 |  |
| 23 | 5회차 | 지급율19 |  |
| 23 | 19회차 | 지급율19 |  |
| 24 | 6회차 | 지급율20 |  |
| 24 | 20회차 | 지급율20 |  |
| 25 | 7회차 | 지급율21 |  |
| 25 | 21회차 | 지급율21 |  |
| 26 | 8회차 | 지급율22 |  |
| 26 | 22회차 | 지급율22 |  |
| 27 | 9회차 | 지급율23 |  |
| 27 | 23회차 | 지급율23 |  |
| 28 | 10회차 | 지급율24 |  |
| 28 | 24회차 | 지급율24 |  |
| 29 | 11회차 | 지급율25 |  |
| 29 | 25회차 | 지급율25 |  |
| 30 | 12회차 | 지급율26 |  |
| 30 | 26회차 | 지급율26 |  |
| 31 | 13회차 | 지급율27 |  |
| 31 | 27회차 | 지급율27 |  |
| 32 | 14회차 | 지급율28 |  |
| 32 | 28회차 | 지급율28 |  |
| 33 | 15회차 | 지급율29 |  |
| 33 | 29회차 | 지급율29 |  |
| 34 | 16회차 | 지급율30 |  |
| 34 | 30회차 | 지급율30 |  |
| 35 | 17회차 | 지급율31 |  |
| 35 | 31회차 | 지급율31 |  |
| 36 | 18회차 | 지급율32 |  |
| 36 | 32회차 | 지급율32 |  |
| 37 | 19회차 | 지급율33 |  |
| 37 | 33회차 | 지급율33 |  |
| 38 | 20회차 | 지급율34 |  |
| 38 | 34회차 | 지급율34 |  |
| 39 | 21회차 | 지급율35 |  |
| 39 | 35회차 | 지급율35 |  |
| 40 | 22회차 | 지급율36 |  |
| 40 | 36회차 | 지급율36 |  |
| 41 | 23회차 | 지급율37 |  |
| 41 | 37회차 | 지급율37 |  |
| 42 | 24회차 | 지급율38 |  |
| 42 | 38회차 | 지급율38 |  |
| 43 | 25회차 | 지급율39 |  |
| 43 | 39회차 | 지급율39 |  |
| 44 | 26회차 | 지급율40 |  |
| 44 | 40회차 | 지급율40 |  |
| 45 | 27회차 | 지급율41 |  |
| 45 | 41회차 | 지급율41 |  |
| 46 | 28회차 | 지급율42 |  |
| 46 | 42회차 | 지급율42 |  |
| 47 | 29회차 | 지급율43 |  |
| 47 | 43회차 | 지급율43 |  |
| 48 | 30회차 | 지급율44 |  |
| 48 | 44회차 | 지급율44 |  |
| 49 | 31회차 | 지급율45 |  |
| 49 | 45회차 | 지급율45 |  |
| 50 | 32회차 | 지급율46 |  |
| 50 | 46회차 | 지급율46 |  |
| 51 | 33회차 | 지급율47 |  |
| 51 | 47회차 | 지급율47 |  |
| 52 | 34회차 | 지급율48 |  |
| 52 | 48회차 | 지급율48 |  |
| 53 | 35회차 | 지급율49 |  |
| 53 | 49회차 | 지급율49 |  |
| 54 | 36회차 | 지급율50 |  |
| 54 | 50회차 | 지급율50 |  |
| 55 | 37회차 | 지급율51 |  |
| 55 | 51회차 | 지급율51 |  |
| 56 | 38회차 | 지급율52 |  |
| 56 | 52회차 | 지급율52 |  |
| 57 | 39회차 | 지급율53 |  |
| 57 | 53회차 | 지급율53 |  |
| 58 | 40회차 | 지급율54 |  |
| 58 | 54회차 | 지급율54 |  |
| 59 | 41회차 | 지급율55 |  |
| 59 | 55회차 | 지급율55 |  |
| 60 | 42회차 | 지급율56 |  |
| 60 | 56회차 | 지급율56 |  |
| 61 | 43회차 | 지급율57 |  |
| 61 | 57회차 | 지급율57 |  |
| 62 | 44회차 | 지급율58 |  |
| 62 | 58회차 | 지급율58 |  |
| 63 | 45회차 | 지급율59 |  |
| 63 | 59회차 | 지급율59 |  |
| 64 | 46회차 | 지급율60 |  |
| 64 | 60회차 | 지급율60 |  |
| 65 | 47회차 | 지급율47 | ##0.00 |
| 66 | 48회차 | 지급율48 | ##0.00 |
| 67 | 49회차 | 지급율49 | ##0.00 |
| 68 | 50회차 | 지급율50 | ##0.00 |
| 69 | 51회차 | 지급율51 | ##0.00 |
| 70 | 52회차 | 지급율52 | ##0.00 |
| 71 | 53회차 | 지급율53 | ##0.00 |
| 72 | 54회차 | 지급율54 | ##0.00 |
| 73 | 55회차 | 지급율55 | ##0.00 |
| 74 | 56회차 | 지급율56 | ##0.00 |
| 75 | 57회차 | 지급율57 | ##0.00 |
| 76 | 58회차 | 지급율58 | ##0.00 |
| 77 | 59회차 | 지급율59 | ##0.00 |
| 78 | 60회차 | 지급율60 | ##0.00 |
|  |  | 상품보종 |  |
|  | 상품보종 | 상품보종 |  |

### Buttons (11)
- `btn_initCollectSw`: **..** → `div_search_btn_initCollectSw_onclick`
- `btn_allDel`: **규정전체삭제** → `btn_allDel_onclick`
- `btn_empRuleCopy`: **사원규정복사** → `btn_empRuleCopy_onclick`
- `btn_baseRuleSet`: **규정기초설정** → `btn_baseRuleSet_onclick`
- `btn_setTime`: **적용** → `btn_setTime_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[required]** `Base.isEmpty(sDeptCd[0].code)` → 조직을 선택하세요.
- **[required]** `Base.isEmpty(sDeptCd[0].code)` → 사업단을 선택하세요.
- **[required]** `Base.isEmpty(rnkCd)` → 직책을 선택하세요.
