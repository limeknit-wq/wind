# Risk\RMSResultF.xfdl

## API Calls (4)

**1. line 72** — callback: `fn_afterSearch`
- args: `"적용년월="		+ nDate
		  + " 점포코드="		+ nDeptCD`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 100** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 159** — callback: `fn_afterSearchCode`
- inDatasets: ds_input=
- outDatasets: ds_gubun=ds_output

**4. line 219** — callback: `fn_afterCal`
- args: `"적용년월="		+ nData
			  + " 등록사원코드="	+ gv_userId`
- inDatasets: ds_input=

## DTOs (Datasets)

### `ds_gubun` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 평가등급 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_list` (29 cols)

| Column | Type | Size |
|---|---|---|
| 사업단 | STRING | 10 |
| 사업단명 | STRING | 80 |
| 본부 | STRING | 10 |
| 본부명 | STRING | 80 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 80 |
| 센터 | STRING | 10 |
| 센터명 | STRING | 80 |
| 팀 | STRING | 10 |
| 팀명 | STRING | 80 |
| 적용월 | STRING | 6 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 정기_종신 | BIGDECIMAL | 20 |
| 생손보계 | BIGDECIMAL | 20 |
| 기초리스크 | BIGDECIMAL | 20 |
| 연체율 | BIGDECIMAL | 12 |
| 연체가중치 | BIGDECIMAL | 12 |
| 미유지금액 | BIGDECIMAL | 20 |
| 미유지율가중치 | BIGDECIMAL | 12 |
| 말일자비중 | BIGDECIMAL | 12 |
| 말일자가중치 | BIGDECIMAL | 12 |
| 근속월수 | INT | 11 |
| 근속월가중치 | BIGDECIMAL | 12 |
| 리스크총액 | BIGDECIMAL | 20 |
| 보증금액 | BIGDECIMAL | 20 |
| 잔존리스크 | BIGDECIMAL | 20 |
| 평가등급 | STRING | 20 |
| 전월집중관리여부 | STRING | 256 |

## UI Components

### Labels (19)
- `sta_dept`: 산출월
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_01`: 20
- `stc_02`: 10
- `stc_03`: 15
- `sta_dept00`: 조직
- `sta_dept01`: 평가등급
- `stc_04`: 15
- `stc_05`: 15
- `sta_collectSw`: 사원
- `stc_06`: 15
- `stc_07`: 15
- `stc_00`: 10
- `Static02`: RMS 결과
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10

### Input Controls (3)
- **Edit** (2): edt_sawonCD, edt_sawonNM
- **Combo** (1): cbo_gubun

### UI ↔ Dataset Bindings (3)
- `div_search.cbo_gubun.value` ↔ `ds_input.평가등급`
- `div_search.edt_sawonCD.value` ↔ `ds_input.사원코드`
- `div_search.edt_sawonNM.value` ↔ `ds_input.사원명`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 센터 | 센터명 |  |
| 4 | 팀 | 팀명 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 정기_종신 | 정기_종신 |  |
| 8 | 생손보계 | 생손보계 |  |
| 9 | 기초리스크 | 기초리스크 |  |
| 10 | 연체율 | 연체율 |  |
| 11 | 연체가중치 | 연체가중치 |  |
| 12 | 미유지금액 | 미유지금액 |  |
| 13 | 미유지율가중치 | 미유지율가중치 |  |
| 14 | 말일자비중 | 말일자비중 |  |
| 15 | 말일자가중치 | 말일자가중치 |  |
| 16 | 근속월수 | 근속월수 |  |
| 17 | 근속월가중치 | 근속월가중치 |  |
| 18 | 리스크총액 | 리스크총액 |  |
| 19 | 보증금액 | 보증금액 |  |
| 20 | 잔존리스크 | 잔존리스크 |  |
| 21 | 평가등급 | 평가등급 |  |
| 22 | 전월집중
 관리대상매칭 | 전월집중관리여부 |  |
|  | 사업단 | 사업단명 |  |

### Buttons (8)
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **RMS 산출** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
