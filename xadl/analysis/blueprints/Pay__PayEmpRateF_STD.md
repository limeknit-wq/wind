# Pay\PayEmpRateF_STD.xfdl

## API Calls (6)

**1. line 126** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_in_tree
- outDatasets: ds_tree=ds_output

**2. line 210** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**3. line 259** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**4. line 428** — callback: `fn_afterDateSearch`
- outDatasets: ds_date=ds_out_today

**5. line 517** — callback: `fn_afterAllDelete`
- args: `"점포코드=" + sCd_Dept`
- inDatasets: ds_input=

**6. line 569** — callback: `fn_afterDelete`
- args: `"SEQ=" + seq`
- inDatasets: ds_input=

## DTOs (Datasets)

### `_ds_combo1` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn | STRING | 256 |
| datacolumn | STRING | 256 |

### `_ds_combo2` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn | STRING | 256 |
| datacolumn | STRING | 256 |

### `_ds_combo3` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn | STRING | 256 |
| datacolumn | STRING | 256 |

### `ds_date` (1 cols)

| Column | Type | Size |
|---|---|---|
| 시스템일자 | STRING | 8 |

### `ds_in_tree` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 256 |
| sGbn | STRING | 256 |

### `ds_input` (11 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 조회구분 | STRING | 10 |
| 본부코드 | STRING | 10 |
| 지사코드 | STRING | 10 |
| 지점코드 | STRING | 10 |
| 팀코드 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 보험사구분 | STRING | 10 |
| SEQ | STRING | 10 |
| 보종 | STRING | 10 |
| 직급코드 | STRING | 20 |
| 보험사코드 | STRING | 20 |

### `ds_inputCopy` (5 cols)

| Column | Type | Size |
|---|---|---|
| 기준사원코드 | STRING | 256 |
| 기준사원명 | STRING | 256 |
| 대상사원코드 | STRING | 256 |
| 대상사원명 | STRING | 256 |
| 보험사구분 | STRING | 256 |

### `ds_insGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 코드명 | STRING | 256 |

### `ds_itemType` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_list` (100 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 256 |
| 점포코드 | STRING | 256 |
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
| 조정율기준 | STRING | 256 |
| 보험사규정적용여부 | STRING | 1 |
| 적립율 | STRING | 256 |
| 지급제한일자 | STRING | 256 |
| 입력일자 | STRING | 256 |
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

### Labels (34)
- `stc_40`: 10
- `st_STitle`: 사원지급율(표준) 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `sta_rule`: 지급율설정 : 
- `sta_rule00`: 회차
- `Static00`: -
- `sta_rule01`: %
- `sta_gbnDt02`: 조회구분
- `stc_09`: 20
- `stc_35`: 10
- `stc_04`: 10
- `sta_gbn`: 조직
- `stc_05`: 15
- `sta_gbnDt`: 보험사
- `stc_00`: 15
- `stc_13`: 15
- `stc_14`: 15
- `stc_01`: 10
- `stc_02`: 20
- `stc_03`: 15
- `sta_gbnDt00`: 보종
- `stc_06`: 15
- `stc_07`: 15
- `sta_gbnDt01`: 사원
- `stc_08`: 15
- `stc_10`: 15
- `stc_11`: 15
- `sta_gbnDt03`: 직급
- `stc_12`: 15
- `stc_15`: 20
- `stc_16`: 10
- `st_STitle00`: 조직
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]

### Input Controls (12)
- **Edit** (5): edt_start, edt_end, edt_Value, edt_empNo, edt_empNm
- **Combo** (3): cbo_insCd, cbo_bojong, cbo_rank
- **Radio** (2): rdo_insGbn, rdo_schGbn
- **CheckBox** (2): cb_All, chk_tree_YN

### Combo/Radio Options
- **cbo_bojong** (Combo): - 전체 - | 장기=장기 | 일반=일반 | 자동차=자동차
- **rdo_insGbn** (Radio): 전체 | L=생보 | N=손보
- **rdo_schGbn** (Radio): 현재=현재규정 | 전체=전체규정

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지급제한일자 | 지급제한일자 |  |
| 2 | 입력일자 | 입력일자 |  |
| 3 | 본부 | 지사명 |  |
| 4 | 지점 | 지점명 |  |
| 5 | 센터(팀) | 팀명 |  |
| 6 | 사원코드 | 사원코드 |  |
| 7 | 사원명 | 사원명 |  |
| 8 | 직급 | 직책명 |  |
| 9 | 재직구분 | 재직구분 |  |
| 10 | 보험사구분 | 보험사구분 |  |
| 11 | 보험사명 | 보험사코드 |  |
| 12 | 보험사규정
 적용여부 | 보험사규정적용여부 |  |
| 13 | 조정율기준 | 조정율기준 |  |
| 14 | 총지급회차 | 총지급회차 |  |
| 15 | 상품보종 | 상품보종 |  |
| 16 | 시작일자 | 시작일자 |  |
| 17 | 종료일자 | 종료일자 |  |
| 18 | 초회 | 지급율01 | ##0.00 |
| 19 | 2회차 | 지급율02 | ##0.00 |
| 20 | 3회차 | 지급율03 | ##0.00 |
| 21 | 4회차 | 지급율04 | ##0.00 |
| 22 | 5회차 | 지급율05 | ##0.00 |
| 23 | 6회차 | 지급율06 | ##0.00 |
| 24 | 7회차 | 지급율07 | ##0.00 |
| 25 | 8회차 | 지급율08 | ##0.00 |
| 26 | 9회차 | 지급율09 | ##0.00 |
| 27 | 10회차 | 지급율10 | ##0.00 |
| 28 | 11회차 | 지급율11 | ##0.00 |
| 29 | 12회차 | 지급율12 | ##0.00 |
| 30 | 13회차 | 지급율13 | ##0.00 |
| 31 | 14회차 | 지급율14 | ##0.00 |
| 32 | 15회차 | 지급율15 | ##0.00 |
| 33 | 16회차 | 지급율16 | ##0.00 |
| 34 | 17회차 | 지급율17 | ##0.00 |
| 35 | 18회차 | 지급율18 | ##0.00 |
| 36 | 19회차 | 지급율19 | ##0.00 |
| 37 | 20회차 | 지급율20 | ##0.00 |
| 38 | 21회차 | 지급율21 | ##0.00 |
| 39 | 22회차 | 지급율22 | ##0.00 |
| 40 | 23회차 | 지급율23 | ##0.00 |
| 41 | 24회차 | 지급율24 | ##0.00 |
| 42 | 25회차 | 지급율25 | ##0.00 |
| 43 | 26회차 | 지급율26 | ##0.00 |
| 44 | 27회차 | 지급율27 | ##0.00 |
| 45 | 28회차 | 지급율28 | ##0.00 |
| 46 | 29회차 | 지급율29 | ##0.00 |
| 47 | 30회차 | 지급율30 | ##0.00 |
| 48 | 31회차 | 지급율31 | ##0.00 |
| 49 | 32회차 | 지급율32 | ##0.00 |
| 50 | 33회차 | 지급율33 | ##0.00 |
| 51 | 34회차 | 지급율34 | ##0.00 |
| 52 | 35회차 | 지급율35 | ##0.00 |
| 53 | 36회차 | 지급율36 | ##0.00 |
| 54 | 37회차 | 지급율37 | ##0.00 |
| 55 | 38회차 | 지급율38 | ##0.00 |
| 56 | 39회차 | 지급율39 | ##0.00 |
| 57 | 40회차 | 지급율40 | ##0.00 |
| 58 | 41회차 | 지급율41 | ##0.00 |
| 59 | 42회차 | 지급율42 | ##0.00 |
| 60 | 43회차 | 지급율43 | ##0.00 |
| 61 | 44회차 | 지급율44 | ##0.00 |
| 62 | 45회차 | 지급율45 | ##0.00 |
| 63 | 46회차 | 지급율46 | ##0.00 |
| 64 | 47회차 | 지급율47 | ##0.00 |
| 65 | 48회차 | 지급율48 | ##0.00 |
| 66 | 49회차 | 지급율49 | ##0.00 |
| 67 | 50회차 | 지급율50 | ##0.00 |
| 68 | 51회차 | 지급율51 | ##0.00 |
| 69 | 52회차 | 지급율52 | ##0.00 |
| 70 | 53회차 | 지급율53 | ##0.00 |
| 71 | 54회차 | 지급율54 | ##0.00 |
| 72 | 55회차 | 지급율55 | ##0.00 |
| 73 | 56회차 | 지급율56 | ##0.00 |
| 74 | 57회차 | 지급율57 | ##0.00 |
| 75 | 58회차 | 지급율58 | ##0.00 |
| 76 | 59회차 | 지급율59 | ##0.00 |
| 77 | 60회차 | 지급율60 | ##0.00 |
|  |  | 규정삭제 |  |

### Buttons (14)
- `btn_allDel`: **규정전체삭제** → `btn_allDel_onclick`
- `btn_basicSet`: **기초설정** → `btn_basicSet_onclick`
- `btn_ruleCopy`: **규정복사** → `btn_ruleCopy_onclick`
- `btn_setTime`: **적용** → `btn_setTime_onclick`
- `btn_initCollectSw`: **..** → `div_search_btn_initCollectSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_expend`: **>** → `btn_expend_onclick`
- `btn_add`: **행추가** → `btn_add_onclick`
- `btn_copy`: **행복사** → `btn_copy_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (4)

- **[required]** `Base.isEmpty(sDeptCd[0].code)` → 조직을 선택하세요.
- **[business]** `fv_OrgAuthCode!=00` → 지급율 수정은 '매월 24일 오후6시이전'까지 가능합니다.
- **[required]** `Base.isEmpty(noEmp)` → 왼쪽 리스트에서 지급율을 추가할 사원을 선택하세요.
- **[business]** `ds_list.rowcount == 0` → 복사할 행이 없습니다.
