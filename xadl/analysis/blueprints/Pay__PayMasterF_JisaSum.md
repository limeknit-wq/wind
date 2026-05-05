# Pay\PayMasterF_JisaSum.xfdl

## API Calls (2)

**1. line 76** — callback: `fn_afterSearch`
- args: `"업적년월="	+ sDate		
		  + " 점포코드="	+ sCd_Dept`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 169** — callback: `fn_afterCreate`
- args: `"업적년월=" + sDate
			  + " 등록사원코드=" + gv_userId`
- inDatasets: ds_input=

## DTOs (Datasets)

### `ds_list` (27 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지사명 | STRING | 256 |
| 구분 | STRING | 256 |
| 원장수수료 | STRING | 256 |
| 지급수수료 | STRING | 256 |
| 분담금 | STRING | 256 |
| 미수환입 | STRING | 256 |
| 세전누적미수금 | STRING | 256 |
| 세전경비 | STRING | 256 |
| 기타지급공제 | STRING | 256 |
| 지사수당합계 | STRING | 256 |
| 지사장유사수당 | STRING | 256 |
| 지사장현금시책 | STRING | 256 |
| 소득세 | STRING | 256 |
| 주민세 | STRING | 256 |
| 세후경비 | STRING | 256 |
| 기지급액 | STRING | 256 |
| 세후지급액 | STRING | 256 |
| 사원공제 | STRING | 256 |
| 세후전월정산 | STRING | 256 |
| 적립금액 | STRING | 256 |
| 입금액 | STRING | 256 |
| 실지급액 | STRING | 256 |
| 과표 | STRING | 256 |
| 선지급액 | STRING | 256 |

## UI Components

### Labels (12)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 업적년월
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_40`: 10
- `st_STitle`: 수수료지급 지사집계 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사번 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 원장수수료 | 원장수수료 |  |
| 4 | FP지급수수료 | 지급수수료 |  |
| 5 | 분담금 | 분담금 |  |
| 6 | 미수환입 | 미수환입 |  |
| 7 | 세전누적미수금 | 세전누적미수금 |  |
| 8 | 세전경비 | 세전경비 |  |
| 9 | 기타지급/공제 | 기타지급공제 |  |
| 10 | 지사수당 합계 | 지사수당합계 |  |
| 11 | 자사장유사수당 | 지사장유사수당 |  |
| 12 | 지사장현금시책 | 지사장현금시책 |  |
| 13 | 과표 | 과표 |  |
| 14 | 소득세 | 소득세 |  |
| 15 | 주민세 | 주민세 |  |
| 16 | 세후경비 | 세후경비 |  |
| 17 | 기지급액 | 기지급액 |  |
| 18 | 차인지급액 | 세후지급액 |  |
| 19 | 사원공제분 | 사원공제 |  |
| 20 | 세후전월정산 | 세후전월정산 |  |
| 21 | 선지급액 | 선지급액 |  |
| 22 | 적립금 | 적립금액 |  |
| 23 | 입금액 | 입금액 |  |
| 24 | 지사 실지급액 | 실지급액 |  |
|  | 지사 | 지사명 |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_create`: **집계** → `btn_create_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
