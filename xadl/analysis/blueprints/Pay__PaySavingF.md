# Pay\PaySavingF.xfdl

## API Calls (4)

**1. line 79** — callback: `fn_afterSearch`
- args: `"종료일자="	+ sDate		
		  + " 점포코드="	+ sCd_Dept`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 124** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_listDetail:U

**3. line 240** — callback: `fn_afterSearchDetail`
- args: `"사원코드="	+ sawonCode
			  + " 적립구분="	+ savingGbn`
- inDatasets: ds_input=
- outDatasets: ds_listDetail=ds_output

**4. line 324** — callback: `fn_afterSearchDetail`
- inDatasets: ds_input=ds_inputD
- outDatasets: ds_listDetail=ds_output

## DTOs (Datasets)

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_inputD` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 사원코드 | STRING | 256 |

### `ds_list` (12 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 적립구분 | STRING | 256 |
| 건수 | STRING | 256 |
| 전월잔액 | BIGDECIMAL | 256 |
| 금액 | BIGDECIMAL | 256 |
| 당월잔액 | BIGDECIMAL | 256 |

### `ds_listDetail` (15 cols)

| Column | Type | Size |
|---|---|---|
| 적립일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 적립구분 | STRING | 256 |
| 전월잔액 | BIGDECIMAL | 256 |
| 금액 | BIGDECIMAL | 256 |
| 당월잔액 | BIGDECIMAL | 256 |
| 재지급일 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 비고 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |

### `ds_savingGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| GBN_CD | STRING | 256 |
| GBN_NM | STRING | 256 |

## UI Components

### Labels (23)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 기준일자
- `stc_01`: 15
- `sta_dept`: 조직
- `sta_sawon`: 사원
- `stc_03`: 15
- `stc_02`: 15
- `stc_04`: 10
- `stc_05`: ※ 상세내역 - "전체사원조회"는 상단의 선택한 조직과 하단의 기간을 기준으로 상세내역이 모두 조회됩니다.
- `stc_40`: 10
- `st_STitle`: 적립금 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_01`: 10
- `st_STitle`: 적립금 상세내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 10
- `stc_00`: 10
- `stc_03`: 10

### Input Controls (2)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm

### UI ↔ Dataset Bindings (2)
- `div_search.edt_sawon_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_sawon_nm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 본부명 |  |
| 2 | 지점명 | 지점명 |  |
| 3 | 센터(팀)명 | 센터명 |  |
| 4 | 팀명 | 팀명 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 적립구분 | 적립구분 |  |
| 8 | 건수 | 건수 |  |
| 9 | 전월잔액 | 전월잔액 |  |
| 10 | 당월잔액 | 당월잔액 |  |
|  | 사업단명 | 사업단명 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지급일자 | 재지급일 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 5 | 적립구분 | 적립구분 |  |
| 6 | 전월잔액 | 전월잔액 |  |
| 7 | 적립금액 | 금액 |  |
| 8 | 당월잔액 | 당월잔액 |  |
| 9 | 비고 | 비고 |  |
|  | 적립일자 | 적립일자 |  |

**`grd_dtiEX` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지급일자 | 재지급일 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 적립구분 | 적립구분 |  |
| 5 | 전월잔액 | 전월잔액 |  |
| 6 | 적립금액 | 금액 |  |
| 7 | 당월잔액 | 당월잔액 |  |
| 8 | 비고 | 비고 |  |
| 9 | 사업단명 | 사업단명 |  |
| 10 | 본부명 | 본부명 |  |
| 11 | 지점명 | 지점명 |  |
| 12 | 센터(팀)명 | 센터명 |  |
| 13 | 팀명 | 팀명 |  |
|  | 적립일자 | 적립일자 |  |

### Buttons (12)
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_add`: **행추가** → `Div00_btn_add_onclick`
- `btn_del`: **행삭제** → `Div00_btn_del_onclick`
- `btn_addSawon`: **신규사원추가** → `Div00_btn_addSawon_onclick`
- `btn_05`: ** 엑셀다운로드** → `Div00_btn_05_onclick`
- `btn_04`: **전체사원조회** → `Div00_btn_04_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
