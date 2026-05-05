# Pay\PayGradeRichF_FF.xfdl

## API Calls (3)

**1. line 135** — callback: `fn_afterSearch`
- inDatasets: ds_in_close=ds_input, ds_input=ds_input
- outDatasets: ds_endState=ds_out_close, ds_list=ds_output

**2. line 176** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 299** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_input

## DTOs (Datasets)

### `ds_endState` (3 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 수수료등급마감 | STRING | 256 |
| 마감여부 | STRING | 256 |

### `ds_in_del` (6 cols)

| Column | Type | Size |
|---|---|---|
| 작업구분 | STRING | 255 |
| SEQ | STRING | 255 |
| 사업단코드 | STRING | 256 |
| 본부코드 | STRING | 255 |
| 지점코드 | STRING | 255 |
| 팀코드 | STRING | 255 |

### `ds_input` (9 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 10 |
| 등록여부 | STRING | 2 |
| 반영직급 | STRING | 5 |
| 가동여부 | STRING | 5 |
| 관리자확인 | STRING | 5 |
| 사원코드 | STRING | 20 |
| 본부코드 | STRING | 20 |
| 지사코드 | STRING | 20 |
| 지점코드 | STRING | 20 |

### `ds_list` (18 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 255 |
| 사원코드 | STRING | 255 |
| 사원명 | STRING | 255 |
| 입사일자 | STRING | 256 |
| 본부명 | STRING | 255 |
| 지점명 | STRING | 255 |
| 위촉일자 | STRING | 255 |
| 등록여부 | STRING | 255 |
| 마감여부 | STRING | 255 |
| 반영직급 | STRING | 255 |
| 반영직급_손보 | STRING | 256 |
| 업적지급율 | STRING | 255 |
| 가동여부 | STRING | 255 |
| 관리자확인 | STRING | 255 |
| 비고 | STRING | 256 |
| 본부코드 | STRING | 255 |
| 지사코드 | STRING | 255 |
| 지점코드 | STRING | 255 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (32)
- `stc_40`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `sta_gbnDt04`: 가동여부
- `sta_gbnDt05`: 등급입력구분
- `sta_gbnDt03`: 수수료직급
- `stc_21`: ※ 전월복사 및 신규사원추가 시 해당 업적월을 기준으로 가동여부가 갱신됩니다, 가동여부확인이 필요할 수 있습니다.
- `sta_gbnDt02`: 관리자확인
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
- `stc_03`: 20
- `stc_06`: 10
- `stc_07`: 15
- `sta_gbnDt00`: 업적년월
- `stc_12`: 15
- `stc_14`: 15
- `stc_15`: 15
- `stc_16`: 15
- `stc_17`: 15
- `stc_18`: 15
- `stc_19`: 10

### Input Controls (8)
- **Edit** (3): edt_empNo, edt_empNm, edt_close
- **Combo** (5): cbo_payRank, cbo_operYn, cbo_rankRegGbn, cbo_mngChk, cbo_mngChkSave

### Combo/Radio Options
- **cbo_rankRegGbn** (Combo): - 전체 - | T=신규 | F=기존

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 2 | 사원명 | 사원명 |  |
| 3 | 입사일자 | 입사일자 |  |
| 4 | 본부명 | 본부명 |  |
| 5 | 지점명 | 지점명 |  |
| 6 | 반영직급(생보) | 반영직급 |  |
| 7 | 반영직급(손보) | 반영직급_손보 |  |
| 8 | 가동여부 | 가동여부 |  |
| 9 | 관리자확인 | 관리자확인 |  |
| 10 | 특이사항 | 비고 |  |
|  | 사원코드 | 사원코드 |  |

### Buttons (13)
- `btn_initCollectSw`: **..** → `div_search_btn_initCollectSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_baseRuleSet`: **전월복사** → `btn_basicSet_onclick`
- `btn_empRuleCopy`: **신규사원추가** → `btn_ruleCopy_onclick`
- `btn_closeMng`: **마감관리** → `btn_closeMng_onclick`
- `btn_add`: **행추가** → `btn_add_onclick`
- `btn_del`: **행삭제** → `btn_del_onclick`
- `btn_mngChkBat`: **일괄처리-관리자확인** → `btn_mngChkBat_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (6)

- **[required]** `Base.isEmpty(sDeptCd[0].code) && gbn == "조회"` → 조직을 선택하세요.
- **[business]** `fv_closeYn == "T"` → 이미 마감된 업적월입니다.
- **[business]** `fv_closeYn == "T"` → 이미 마감된 업적월입니다.
- **[business]** `fv_closeYn == "T"` → 이미 마감된 업적월입니다.
- **[business]** `ds_list.rowcount == 0) return; if(fv_closeYn == "T"` → 이미 마감된 업적월입니다.
- **[required]** `Base.isEmpty(mngChk)` → 관리자 확인 상태를 선택하세요.
