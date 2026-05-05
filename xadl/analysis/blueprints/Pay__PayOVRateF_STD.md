# Pay\PayOVRateF_STD.xfdl

## API Calls (5)

**1. line 124** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_in_tree
- outDatasets: ds_tree=ds_output

**2. line 199** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**3. line 239** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**4. line 502** — callback: `fn_afterDelete`
- inDatasets: ds_input=ds_in_del:U

**5. line 543** — callback: `fn_afterDelete`
- inDatasets: ds_input=ds_in_del:U

## DTOs (Datasets)

### `ds_in_del` (6 cols)

| Column | Type | Size |
|---|---|---|
| 작업구분 | STRING | 255 |
| SEQ | STRING | 255 |
| 사업단코드 | STRING | 256 |
| 본부코드 | STRING | 255 |
| 지점코드 | STRING | 255 |
| 팀코드 | STRING | 255 |

### `ds_in_tree` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 256 |
| sGbn | STRING | 256 |

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 10 |
| 사업단코드 | STRING | 10 |
| 본부코드 | STRING | 10 |
| 지점코드 | STRING | 10 |
| 팀코드 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 직급코드 | STRING | 20 |

### `ds_list` (53 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | INT | 11 |
| 입력일자 | STRING | 8 |
| 사업단코드 | STRING | 10 |
| 사업단명 | STRING | 80 |
| 본부코드 | STRING | 10 |
| 본부명 | STRING | 80 |
| 지점코드 | STRING | 10 |
| 지점명 | STRING | 80 |
| 팀코드 | STRING | 10 |
| 팀명 | STRING | 80 |
| 사원코드 | STRING | 15 |
| 사원명 | STRING | 40 |
| 직책 | STRING | 100 |
| 재직구분 | STRING | 4 |
| 시작일자 | STRING | 8 |
| 종료일자 | STRING | 8 |
| 보험사구분 | STRING | 6 |
| 팀장사원번호 | STRING | 15 |
| 팀장사원명 | STRING | 40 |
| 지급율1 | BIGDECIMAL | 12 |
| 센터장사원번호 | STRING | 15 |
| 센터장사원명 | STRING | 40 |
| 지급율2 | BIGDECIMAL | 12 |
| 지점장사원번호 | STRING | 15 |
| 지점장사원명 | STRING | 40 |
| 지급율3 | BIGDECIMAL | 12 |
| 본부장사원번호 | STRING | 15 |
| 본부장사원명 | STRING | 40 |
| 지급율4 | BIGDECIMAL | 12 |
| 관리자코드5 | STRING | 15 |
| 관리자코드5사원명 | STRING | 40 |
| 지급율5 | BIGDECIMAL | 12 |
| 관리자코드6 | STRING | 15 |
| 관리자코드6사원명 | STRING | 40 |
| 지급율6 | BIGDECIMAL | 12 |
| 관리자코드7 | STRING | 15 |
| 관리자코드7사원명 | STRING | 40 |
| 지급율7 | BIGDECIMAL | 12 |
| 유치자사원번호 | STRING | 15 |
| 유치자사원명 | STRING | 40 |
| 유치지급율 | BIGDECIMAL | 12 |
| 유치자사원번호2 | STRING | 15 |
| 유치자사원명2 | STRING | 40 |
| 유치지급율2 | BIGDECIMAL | 12 |
| 유치자사원번호3 | STRING | 15 |
| 유치자사원명3 | STRING | 40 |
| 유치지급율3 | BIGDECIMAL | 12 |
| 유치자사원번호4 | STRING | 15 |
| 유치자사원명4 | STRING | 40 |
| 유치지급율4 | BIGDECIMAL | 12 |
| 유치자사원번호5 | STRING | 15 |
| 유치자사원명5 | STRING | 40 |
| 유치지급율5 | BIGDECIMAL | 12 |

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

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (22)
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
- `stc_07`: 15
- `sta_gbnDt01`: 사원
- `stc_08`: 15
- `stc_10`: 15
- `stc_11`: 15
- `sta_gbnDt03`: 직급
- `stc_12`: 15
- `stc_00`: 15
- `st_STitle00`: 조직
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]

### Input Controls (5)
- **Edit** (2): edt_empNo, edt_empNm
- **Combo** (1): cbo_rank
- **Radio** (1): rdo_schGbn
- **CheckBox** (1): chk_tree_YN

### Combo/Radio Options
- **rdo_schGbn** (Radio): 현재=현재규정 | 전체=전체규정

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 입력일자 | 입력일자 |  |
| 2 | 사업단 | 사업단명 |  |
| 3 | 본부 | 본부명 |  |
| 4 | 지점 | 지점명 |  |
| 5 | 팀 | 팀명 |  |
| 6 | 사원코드 | 사원코드 |  |
| 7 | 사원명 | 사원명 |  |
| 8 | 직급 | 직책 |  |
| 9 | 재직구분 | 재직구분 |  |
| 10 | 시작일자 | 시작일자 | yyyy-MM |
| 11 | 종료일자 | 종료일자 | yyyy-MM |
| 12 | 팀장 | 팀장사원번호 |  |
| 12 | 코드 | 팀장사원번호 |  |
| 13 | 명 | 팀장사원명 |  |
| 14 | 센터장 | 센터장사원번호 |  |
| 14 | 코드 | 센터장사원번호 |  |
| 15 | 명 | 센터장사원명 |  |
| 16 | 지점장 | 지점장사원번호 |  |
| 16 | 코드 | 지점장사원번호 |  |
| 17 | 명 | 지점장사원명 |  |
| 18 | 본부장 | 본부장사원번호 |  |
| 18 | 코드 | 본부장사원번호 |  |
| 19 | 명 | 본부장사원명 |  |
| 20 | 유치자 | 유치자사원번호 |  |
| 20 | 코드 | 유치자사원번호 |  |
| 21 | 명 | 유치자사원명 |  |
| 22 | 지급율(%) | 유치지급율 |  |
|  |  | 규정삭제 |  |

**`exGrid00` (format=`MegaValue`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 입력일자 | 입력일자 |  |
| 2 | 본부 | 지사명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 팀 | 팀명 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 직급 | 직책명 |  |
| 8 | 재직구분 | 재직구분 |  |
| 9 | 시작일자 | 시작일자 | yyyy-MM |
| 10 | 종료일자 | 종료일자 | yyyy-MM |
| 11 | 유치자1 | 유치자사원번호 |  |
| 11 | 코드 | 유치자사원번호 |  |
| 12 | 명 | 유치자사원명 |  |
| 14 | 지급율(%) | 유치지급율 | ##0.000 |
| 15 | 유치자2 | 유치자사원번호2 |  |
| 15 | 코드 | 유치자사원번호2 |  |
| 16 | 명 | 유치자사원명2 |  |
| 18 | 지급율(%) | 유치지급율2 | ##0.000 |
| 19 | 유치자3 | 유치자사원번호3 |  |
| 19 | 코드 | 유치자사원번호3 |  |
| 20 | 명 | 유치자사원명3 |  |
| 22 | 지급율(%) | 유치지급율3 | ##0.000 |
| 23 | 유치자4 | 유치자사원번호4 |  |
| 23 | 코드 | 유치자사원번호4 |  |
| 24 | 명 | 유치자사원명4 |  |
| 26 | 지급율(%) | 유치지급율4 | ##0.000 |
| 27 | 유치자5 | 유치자사원번호5 |  |
| 27 | 코드 | 유치자사원번호5 |  |
| 28 | 명 | 유치자사원명5 |  |
| 30 | 지급율(%) | 유치지급율5 | ##0.000 |
|  |  | 규정삭제 |  |

### Buttons (11)
- `btn_allDel`: **규정전체삭제** → `btn_allDel_onclick`
- `btn_rule`: **규정복사** → `btn_ruleCopy_onclick`
- `btn_initCollectSw`: **..** → `div_search_btn_initCollectSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_add`: **행추가** → `btn_add_onclick`
- `btn_expend`: **>** → `btn_expend_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[required]** `Base.isEmpty(sDeptCd[0].code) && gbn == "조회"` → 조직을 선택하세요.
- **[required]** `Base.isEmpty(empNo)` → 상단에서 사원을 선택하세요.
