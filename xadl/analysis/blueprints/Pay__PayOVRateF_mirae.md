# Pay\PayOVRateF_mirae.xfdl

## API Calls (5)

**1. line 182** — callback: `fn_afterSearch`
- outDatasets: ds_IS15_2=ds_out

**2. line 236** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**3. line 275** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**4. line 412** — callback: `fn_afterDelete`
- inDatasets: ds_input=ds_in_del:U

**5. line 453** — callback: `fn_afterDelete`
- inDatasets: ds_input=ds_in_del:U

## DTOs (Datasets)

### `ds_IS15_2` (3 cols)

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 60 |
| 코드 | STRING | 60 |
| 명칭 | STRING | 60 |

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
| 센터코드 | STRING | 256 |
| 팀코드 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 보종 | STRING | 10 |
| 보험사코드 | STRING | 20 |
| 보험사구분 | STRING | 10 |

### `ds_list` (37 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | BIGDECIMAL | 20 |
| 본부코드 | STRING | 15 |
| 지사코드 | STRING | 15 |
| 지점코드 | STRING | 15 |
| 센터코드 | STRING | 256 |
| 팀코드 | STRING | 15 |
| 사원코드 | STRING | 15 |
| 시작일자 | STRING | 10 |
| 종료일자 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 50 |
| 사원명 | STRING | 50 |
| 보험사코드 | STRING | 15 |
| 보험사구분 | STRING | 15 |
| 보험사명 | STRING | 50 |
| 보종 | STRING | 50 |
| 관리자코드1 | STRING | 15 |
| 관리자명1 | STRING | 50 |
| 지급율1_1차년 | BIGDECIMAL | 20 |
| 관리자코드2 | STRING | 15 |
| 관리자명2 | STRING | 50 |
| 지급율2_1차년 | BIGDECIMAL | 20 |
| 관리자코드3 | STRING | 15 |
| 관리자명3 | STRING | 50 |
| 지급율3_1차년 | BIGDECIMAL | 20 |
| 관리자코드4 | STRING | 15 |
| 관리자명4 | STRING | 50 |
| 지급율4_1차년 | BIGDECIMAL | 20 |
| 관리자코드5 | STRING | 15 |
| 관리자명5 | STRING | 50 |
| 지급율5_1차년 | BIGDECIMAL | 20 |
| 관리자코드6 | STRING | 15 |
| 관리자명6 | STRING | 50 |
| 지급율6_1차년 | BIGDECIMAL | 20 |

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

### Labels (22)
- `stc_40`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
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

### Input Controls (6)
- **Edit** (2): edt_empNo, edt_empNm
- **Combo** (2): cbo_insCd, cbo_bojong
- **Radio** (2): rdo_schGbn, rdo_insGbn

### Combo/Radio Options
- **cbo_bojong** (Combo): - 전체 - | 장기=장기 | 일반=일반 | 자동차=자동차
- **rdo_schGbn** (Radio): 현재=현재규정 | 전체=전체규정
- **rdo_insGbn** (Radio): 전체 | L=생보 | N=손보

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단 | 본부명 |  |
| 2 | 본부 | 지사명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 센터 | 센터명 |  |
| 5 | 팀 | 팀명 |  |
| 6 | 사원코드 | 사원코드 |  |
| 7 | 사원명 | 사원명 |  |
| 8 |  |  |  |
| 9 | 보험사 | 보험사코드 |  |
| 10 | 보종 | 보종 |  |
| 11 | 계약 | 시작일자 |  |
| 11 | 시작년월 | 시작일자 |  |
| 12 | 종료년월 | 종료일자 |  |
| 13 | 관리자1 | 관리자코드1 |  |
| 13 | 코드 | 관리자코드1 |  |
| 14 | 명 | 관리자명1 |  |
| 16 | 율(%) | 지급율1_1차년 | ##0.00 |
| 17 | 관리자2 | 관리자코드2 |  |
| 17 | 코드 | 관리자코드2 |  |
| 18 | 명 | 관리자명2 |  |
| 20 | 율(%) | 지급율2_1차년 | ##0.00 |
| 21 | 관리자3 | 관리자코드3 |  |
| 21 | 코드 | 관리자코드3 |  |
| 22 | 명 | 관리자명3 |  |
| 24 | 율(%) | 지급율3_1차년 | ##0.00 |
| 25 | 관리자4 | 관리자코드4 |  |
| 25 | 코드 | 관리자코드4 |  |
| 26 | 명 | 관리자명4 |  |
| 28 | 율(%) | 지급율4_1차년 | ##0.00 |
| 29 | 관리자5 | 관리자코드5 |  |
| 29 | 코드 | 관리자코드5 |  |
| 30 | 명 | 관리자명5 |  |
| 32 | 율(%) | 지급율5_1차년 | ##0.00 |
| 33 | 관리자6 | 관리자코드6 |  |
| 33 | 코드 | 관리자코드6 |  |
| 34 | 명 | 관리자명6 |  |
| 36 | 율(%) | 지급율6_1차년 | ##0.00 |
|  |  | (expr) |  |

### Buttons (13)
- `btn_allDel`: **규정전체삭제** → `btn_allDel_onclick`
- `btn_initCollectSw`: **..** → `div_search_btn_initCollectSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_add`: **행추가** → `btn_add_onclick`
- `btn_baseRuleSet`: **규정기초설정** → `btn_baseRuleSet_onclick`
- `btn_empRuleCopy`: **사원규정복사** → `btn_empRuleCopy_onclick`
- `btn_orgRuleCopy`: **조직규정복사** → `btn_ruleCopy_onclick`
- `btn_ExcelUP`: **엑셀자료 업로드** → `btn_ExcelUP_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[required]** `Base.isEmpty(sDeptCd[0].code) && gbn == "조회"` → 조직을 선택하세요.
- **[required]** `!Base.isEmpty(strTeamName)` → 센터까지 선택 가능합니다.
