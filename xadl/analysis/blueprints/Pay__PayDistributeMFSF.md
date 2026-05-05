# Pay\PayDistributeMFSF.xfdl

## API Calls (3)

**1. line 72** — callback: `fn_afterSearch`
- args: `"종료일자="	+ sDate		
		  + " 점포코드="	+ sCd_Dept`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 115** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_listDetail:U

**3. line 229** — callback: `fn_afterSearchDetail`
- args: `"사원코드="	+ sawonCode
			  + " 적립구분="	+ savingGbn`
- inDatasets: ds_input=
- outDatasets: ds_listDetail=ds_output

## DTOs (Datasets)

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_list` (10 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 적립구분 | STRING | 256 |
| 건수 | STRING | 256 |
| 전월잔액 | BIGDECIMAL | 256 |
| 금액 | BIGDECIMAL | 256 |
| 당월잔액 | BIGDECIMAL | 256 |

### `ds_listDetail` (9 cols)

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
| 비고 | STRING | 256 |

### `ds_savingGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| GBN_CD | STRING | 256 |
| GBN_NM | STRING | 256 |

## UI Components

### Labels (31)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 업적년월
- `stc_01`: 15
- `sta_dept`: 조직
- `sta_sawon`: 사원
- `stc_03`: 15
- `stc_02`: 15
- `stc_04`: 15
- `sta_ynRetire`: 증권번호
- `stc_10`: 15
- `stc_13`: 15
- `sta_cdAuthority02`: 조회년월
- `stc_16`: 15
- `stc_12`: 10
- `stc_06`: 20
- `stc_07`: 20
- `stc_05`: 15
- `stc_40`: 10
- `st_STitle`: 분급 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_01`: 10
- `st_STitle`: 분할지급이력
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 10
- `stc_00`: 10
- `stc_03`: 10

### Input Controls (3)
- **Edit** (3): edt_sawon_cd, edt_sawon_nm, edt_ContractNo

### UI ↔ Dataset Bindings (2)
- `div_search.edt_sawon_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_sawon_nm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원 | 사원코드 |  |
| 1 | 코드 | 사원코드 |  |
| 2 | 성명 | 사원명 |  |
| 3 | 분급정보 |  |  |
| 3 | 시작일자 |  |  |
| 4 | 종료일자 |  |  |
| 5 | 본부명 | 본부명 |  |
| 6 | 지사명 | 지사명 |  |
| 7 | 지점명 | 지점명 |  |
| 8 | 건수 | 건수 |  |
| 9 | 당월 발생 분급수수료 | 금액 |  |
| 9 | (총)수수료 | 금액 |  |
| 10 | 분할지급액 | 당월잔액 |  |
| 11 | 차감액
 (잔액) |  |  |
| 12 | 이전년월
 분할지급액 |  |  |
| 13 | 분급
 총수수료 |  |  |
|  | 업적년월 |  |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 4 | 수수료구분 |  |  |
| 5 | 분급대상
 사원코드 |  |  |
| 6 | 분급대상
 사원명 |  |  |
| 7 | 보험사 |  |  |
| 8 | 증권번호 |  |  |
| 9 | 회차 |  |  |
| 10 | 지급율
 (%) |  |  |
| 11 | 계약일자 |  |  |
| 12 | 분급총액 |  |  |
| 13 | 분할
 지급액 | 금액 |  |
| 14 | 총
 분급
 회차 |  |  |
| 15 | 분급
 회차 |  |  |
| 16 | 지급년월 |  |  |
| 17 | 완료
 여부 |  |  |
|  | 업적년월 | 적립일자 |  |

### Buttons (11)
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `Btn_Gugan_Search`: **구간조회** → `div_search_Btn_Gugan_Search_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_add`: **행추가** → `Div00_btn_add_onclick`
- `btn_del`: **행삭제** → `Div00_btn_del_onclick`
- `btn_addSawon`: **신규사원추가** → `Div00_btn_addSawon_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
