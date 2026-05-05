# Pay\PayMasterF_JisaDetail.xfdl

## API Calls (15)

**1. line 112** — callback: `fn_afterSearch`
- args: `"업적년월="	+ sDate		
		  + " 점포코드="	+ sCd_Dept`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 514** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_listDetail:U

**3. line 531** — callback: `fn_saveDetailBatch`
- args: `"업적년월=" + sDate + " 등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_listExcel

**4. line 788** — callback: `fn_afterSave`
- args: `"업적년월=" + sDate + " 등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_listExcel

**5. line 809** — callback: `fn_afterClose`
- args: `"업적년월=" 		+ sDate
		  + " 등록사원코드="	+ gv_userId`
- inDatasets: ds_input=

**6. line 881** — callback: `fn_afterSearchJisa`
- args: `"업적년월="	+ sDate		
		  + " 점포코드="	+ sCd_Dept`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list00=ds_output

**7. line 922** — callback: `fn_afterSearchDetail1`
- args: `"업적년월="	+ sDate		
		  + " 사원코드="	+ sSawonCode`
- outDatasets: ds_listDetail00=ds_output

**8. line 1018** — callback: `fn_afterSave1`
- args: `"지급일자=" + sDate + " 등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_list:U

**9. line 1133** — callback: `fn_afterSearchDetail`
- args: `"업적년월="	+ sDate		
		  + " 사원코드="	+ sSawonCode`
- outDatasets: ds_listDetail=ds_output

**10. line 1159** — callback: `fn_afterSearchObj`
- args: `"업적년월=" + sDate`
- outDatasets: ds_objCD=ds_output

**11. line 1182** — callback: `fn_afterSearchObjJisa`
- args: `"업적년월=" + sDate`
- outDatasets: ds_objCDJisa=ds_output

**12. line 1224** — callback: `fn_afterSearchMagam`
- args: `"업적년월=" + sDate`
- inDatasets: ds_input=ds_input
- outDatasets: ds_mgList=ds_output

**13. line 1364** — callback: `fn_afterMagam`
- args: `"구분="			+ sGbn
			  + " 업적년월="		+ sDate
			  + sArg
			  + " 등록사원코드="	+ gv_userId`
- inDatasets: "ds_input="

**14. line 1446** — callback: `fn_afterCreate`
- args: `"업적년월=" 		+ sDate
			  + " 등록사원코드="	+ gv_userId`

**15. line 1718** — callback: `fn_afterJisajangDT`
- args: `"업적년월=" 		+ date
		  + " 사원코드="	+ empCode`
- outDatasets: ds_bfTax=ds_output

## DTOs (Datasets)

### `ds_afTax` (4 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 항목명 | STRING | 256 |
| 금액 | BIGDECIMAL | 20 |
| 항목구분 | STRING | 256 |

### `ds_bfTax` (4 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 항목명 | STRING | 256 |
| 금액 | BIGDECIMAL | 20 |
| 항목구분 | STRING | 256 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 재직구분 | STRING | 256 |
| YN | STRING | 256 |
| 권한 | STRING | 256 |

### `ds_list` (32 cols)

| Column | Type | Size |
|---|---|---|
| 지급일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지사명 | STRING | 256 |
| 원장수수료 | STRING | 256 |
| 전월환수잔액 | STRING | 256 |
| 업적수수료_자동 | STRING | 256 |
| 업적수수료_수동 | STRING | 256 |
| 유사수당_세금미공제 | STRING | 256 |
| 유사수당_세금공제 | STRING | 256 |
| 현금시책_세금미공제 | STRING | 256 |
| 현금시책_세금공제 | STRING | 256 |
| 세전기타_자동 | STRING | 256 |
| 세전기타_수동 | STRING | 256 |
| 수수료계 | STRING | 256 |
| 과표계 | STRING | 256 |
| 소득세 | STRING | 256 |
| 주민세 | STRING | 256 |
| 차인지급액 | STRING | 256 |
| 세후기타_자동 | STRING | 256 |
| 세후기타_수동 | STRING | 256 |
| 세후경비_경리 | STRING | 256 |
| 적립금 | STRING | 256 |
| 수기적립금 | STRING | 256 |
| 수수료총액 | STRING | 256 |
| 기지급액 | STRING | 256 |
| 실지급액 | STRING | 256 |
| 비고 | STRING | 256 |
| 지사마감 | STRING | 256 |
| 본사마감 | STRING | 256 |

### `ds_list00` (28 cols)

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
| 지사장유사수당_수입 | STRING | 256 |
| 지사장유사수당_지급 | STRING | 256 |
| 지사장현금시책 | STRING | 256 |
| 과표 | STRING | 256 |
| 소득세 | STRING | 256 |
| 주민세 | STRING | 256 |
| 세후경비 | STRING | 256 |
| 기지급액 | STRING | 256 |
| 세후지급액 | STRING | 256 |
| 사원공제 | STRING | 256 |
| 세후전월정산 | STRING | 256 |
| 선지급액 | STRING | 256 |
| 적립금액 | STRING | 256 |
| 실지급액 | STRING | 256 |
| 입금액 | STRING | 256 |

### `ds_listDetail` (11 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 항목코드 | STRING | 256 |
| 항목구분 | STRING | 256 |
| 항목구분명 | STRING | 256 |
| 수당항목명 | STRING | 256 |
| 금액 | BIGDECIMAL | 256 |
| 등록구분 | STRING | 256 |
| 비고 | STRING | 256 |
| 일련번호 | STRING | 256 |

### `ds_listDetail00` (11 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 항목코드 | STRING | 256 |
| 항목구분 | STRING | 256 |
| 항목구분명 | STRING | 256 |
| 수당항목명 | STRING | 256 |
| 금액 | BIGDECIMAL | 256 |
| 등록구분 | STRING | 256 |
| 비고 | STRING | 256 |
| 일련번호 | STRING | 256 |

### `ds_listExcel` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 지사 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 원장수수료 | STRING | 256 |
| 업적수수료 | STRING | 256 |
| 지급수수료 | INT | 256 |
| 세전기타지급공제 | INT | 256 |
| 세후기타지급공제 | INT | 256 |
| 비고 | STRING | 2000 |

### `ds_mgList` (9 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 256 |
| 마감월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지사마감 | STRING | 256 |
| 본사마감 | STRING | 256 |

### `ds_objCD` (4 cols)

| Column | Type | Size |
|---|---|---|
| 항목코드 | STRING | 256 |
| 항목구분 | STRING | 256 |
| 수당항목명 | STRING | 256 |
| 수당항목명1 | STRING | 256 |

### `ds_objCDJisa` (4 cols)

| Column | Type | Size |
|---|---|---|
| 항목코드 | STRING | 256 |
| 항목구분 | STRING | 256 |
| 수당항목명 | STRING | 256 |
| 수당항목명1 | STRING | 256 |

### `ds_sample` (8 cols)

| Column | Type | Size |
|---|---|---|
| 지사 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 지급수수료 | STRING | 256 |
| 세전기타지급공제 | STRING | 256 |
| 세후기타지급공제경리 | STRING | 256 |
| 세후기지급공제 | STRING | 256 |

### `ds_smPay` (4 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 항목명 | STRING | 256 |
| 금액 | BIGDECIMAL | 20 |
| 항목구분 | STRING | 256 |

### `ds_yn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (37)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 업적년월
- `stc_02`: 15
- `sta_sawon`: 사원
- `stc_03`: 15
- `sta_worked`: 재직구분
- `stc_04`: 15
- `stc_05`: 15
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_06`: 15
- `stc_40`: 10
- `st_STitle`: 수수료지급 지사상세 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_title`: 비고
- `st_STitle00`: 수수료지급 지사집계 내역
- `stc_01`: 10
- `st_STitle`: 지사수당항목내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 10
- `stc_00`: 10
- `stc_03`: 10
- `stc_title`: 본사마감
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_title`: 지사마감
- `stc_title`: 지사장 세전/세후/유사수당
- `stc_01`: 10
- `st_STitle`: 본사수당항목내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 10
- `stc_00`: 10
- `stc_03`: 10

### Input Controls (6)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm
- **Combo** (1): cbo_worked
- **Radio** (1): rdo_mgGbn
- **CheckBox** (1): chk_zero
- **TextArea** (1): tea_mms

### Combo/Radio Options
- **cbo_worked** (Combo): - 전체 - | T=사용 | F=미사용
- **rdo_mgGbn** (Radio): 본사=본사 | 지사=지사

### UI ↔ Dataset Bindings (4)
- `div_search.edt_sawon_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_sawon_nm.value` ↔ `ds_input.사원명`
- `div_search.cbo_worked.value` ↔ `ds_input.재직구분`
- `div_search.chk_zero.value` ↔ `ds_input.YN`

### Grid Columns

**`grd_list00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 재직구분 | 재직구분 |  |
| 4 | 원장수수료 | 원장수수료 |  |
| 5 | 업적수수료 | 업적수수료_자동 |  |
| 6 | 지급수수료 | 업적수수료_수동 |  |
| 7 | 세전기타지급공제 | 세전기타_수동 |  |
| 8 | 세후기타지급공제 | 세후기타_수동 |  |
| 9 | 비고 | 비고 |  |
|  | 지사 | 지사명 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지사장 | 사원명 |  |
| 1 | 사원명 | 사원명 |  |
| 1 | 사원명 | 사원명 |  |
| 2 | 원장수수료 | 항목코드 |  |
| 2 | 수당항목 | 항목코드 |  |
| 2 | 수당항목 | 항목코드 |  |
| 3 | FP지급수수료 | 금액 |  |
| 3 | 금액 | 금액 |  |
| 3 | 금액 | 금액 |  |
| 4 | 분담금 | 등록구분 |  |
| 4 | 등록구분 | 등록구분 |  |
| 5 | 미수환입 | 비고 |  |
| 5 | 비  고 | 비고 |  |
| 6 | 세전누적미수금 | 세후전월정산 |  |
| 7 | 세전경비 | 적립금액 |  |
| 8 | 기타지급/공제 | 입금액 |  |
| 9 | 선지급액 | 실지급액 |  |
| 10 | 지사수당 합계 |  |  |
| 11 | 지사장
 유사수당(수입) |  |  |
| 12 | 지사장
 유사수당(지급) |  |  |
| 13 | 지사장현금시책 |  |  |
|  | 지사 | 사원코드 |  |
|  | 사원코드 | 사원코드 |  |
|  | 사원코드 | 사원코드 |  |

**`exGrid01` (format=`201709`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지사장 | 소득세 |  |
| 2 | 원장수수료 | 주민세 |  |
| 3 | FP지급수수료 | 세후경비 |  |
| 4 | 분담금 | 기지급액 |  |
| 5 | 미수환입 | 세후지급액 |  |
| 6 | 세전누적미수금 | 사원공제 |  |
| 7 | 세전경비 | 세후전월정산 |  |
| 8 | 기타지급/공제 | 선지급액 |  |
| 9 | 지사수당 합계 | 적립금액 |  |
| 10 | 지사장
 유사수당(수입) | 실지급액 |  |
| 11 | 지사장
 유사수당(지급) |  |  |
| 12 | 지사장현금시책 |  |  |
|  | 지사 | 과표 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지사
 마감 | 사원코드 |  |
| 1 | 사원코드 | 사원코드 |  |
| 2 | 지사 | 사원명 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 사원코드 | 재직구분 |  |
| 3 | 재직구분 | 재직구분 |  |
| 4 | 사원명 | 원장수수료 |  |
| 4 | 원장수수료 | 원장수수료 |  |
| 5 | 재직
 구분 | 업적수수료 |  |
| 5 | 업적수수료 | 업적수수료 |  |
| 6 | 원장수수료 | 지급수수료 |  |
| 6 | 지급수수료 | 지급수수료 |  |
| 7 | 전월미환수잔액 | 세전기타지급공제 |  |
| 7 | 세전기타지급공제 | 세전기타지급공제 |  |
| 8 | 업적수수료 | 세후기타지급공제 |  |
| 8 | 세후기타지급공제 | 세후기타지급공제 |  |
| 9 | 지급수수료 | 비고 |  |
| 9 | 비고 | 비고 |  |
| 10 | 유사수당 |  |  |
| 11 | 현금시책 |  |  |
| 12 | 세전기타
 지급/공제 | (expr) |  |
| 13 | 수당계 | (expr) |  |
| 14 | 과표 | 과표계 |  |
| 15 | 소득세(3%) | 소득세 |  |
| 16 | 주민세(10%) | 주민세 |  |
| 17 | 기지급액 | 기지급액 |  |
| 18 | 세후기타
 지급/공제
 (경리) | (expr) |  |
| 19 | 세후기타
 지급/공제 | (expr) |  |
| 20 | 적립금 | 적립금 |  |
| 21 | 실지급액 | 실지급액 |  |
|  | 본사
 마감 | 지사 |  |
|  | 지사 | 지사 |  |

**`grd_mgList` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 마감월 | 항목명 |  |
| 1 | 지사 | 항목명 |  |
| 1 | 항목명 | 항목명 |  |
| 1 | 항목명 | 항목명 |  |
| 1 | 항목명 | 항목명 |  |
| 2 | 지사 | 금액 |  |
| 2 | 지사마감 | 금액 |  |
| 2 | 금액 | 금액 |  |
| 2 | 금액 | 금액 |  |
| 2 | 금액 | 금액 |  |
| 3 | 지사마감 | 본사마감 |  |
| 3 | 본사마감 | 본사마감 |  |
| 4 | 본사마감 | 본사마감 |  |
|  |  | 업적년월 | yyyy-MM |
|  | 마감월 | 업적년월 | yyyy-MM |
|  | 업적년월 | 업적년월 | yyyy-MM |
|  | 업적년월 | 업적년월 | yyyy-MM |
|  | 업적년월 | 업적년월 | yyyy-MM |

### Buttons (23)
- `btn_initSawon`: **..** → `div_search_btn_initCollectSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **기초자료생성** → `btn_basicSet_onclick`
- `btn_02`: **본사마감** → `btn_endBonsa_onclick`
- `btn_03`: **지사마감** → `btn_endJisa_onclick`
- `btn_cloase`: **닫기** → `div_bigo_div_search_btn_cloase_onclick`
- `btn_05`: **행추가** → `Div00_btn_add_onclick`
- `btn_06`: **행삭제** → `Div00_btn_del_onclick`
- `btn_04`: **저장** → `fn_saveDetail`
- `btn_uploadExcel`: **수당항목
일괄 업로드** → `btn_uploadExcel_onclick`
- `btn_downExcel`: **엑셀양식
다운로드** → `btn_downExcel_onclick`
- `btn_close`: **닫기** → `div_mgBonbu_div_search_btn_close_onclick`
- `btn_mgBonbu`: **마감** → `fn_btn_mg_onclick`
- `btn_rmgBonbu`: **마감취소** → `fn_btn_mg_onclick`
- `btn_close`: **닫기** → `div_mgJisa_div_search_btn_close_onclick`
- `btn_mgJisa`: **마감** → `fn_btn_mg_onclick`
- `btn_rmgJisa`: **마감취소** → `fn_btn_mg_onclick`
- `btn_close`: **닫기** → `div_JIsajangDT_div_search_btn_close_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (11)

- **[range]** `dWonJang <= 0 && dUpJeok <> 0` → 원장수수료가 0 또는 음수인 경우 지급수수료는 추가할 수 없습니다. 세전기타로 입력하세요. 해당사원 :
- **[range]** `dUpJeokAuto == 0 && dUpJeok <> 0 && (dUpJeok < dWonJang / 2 \|\| dUpJeok > dWonJan` → 업적수수료가 0 인 경우 지급수수료는 원장수수료의 50~100% 로 설정해야합니다. 해당사원 :
- **[business]** `tResultX == false` → 지사항목만 추가/변경 할 수 있습니다.
- **[range]** `dWonJang <= 0 && dUpJeok <> 0` → 원장수수료가 0 또는 음수인 경우 지급수수료는 추가할 수 없습니다. 세전기타로 입력하세요.
- **[range]** `dUpJeokAuto == 0 && dUpJeok <> 0 && (dUpJeok < dWonJang / 2 \|\| dUpJeok > dWonJan` → 업적수수료가 0 인 경우 지급수수료는 원장수수료의 50~100% 로 설정해야합니다.
- **[range]** `pay[6] <= 0 && pay[12] < 0` → 수당계가 0 또는 음수인 경우 세후기타지급공제 금액은 음수를 입력할 수 없습니다!
- **[range]** `pay[6] - pay[8] - pay[9] + pay[13] - pay[14] < pay[12]` → 수당계가 양수인 경우 세후기타지급공제 금액은 수당계-원천세-세후(경리)-적립금 을 초과할 수 없습니다 !
- **[range]** `pay[6] - pay[8] - pay[9] + pay[13] - pay[14] + pay[12] < 0` → 수당계가 양수인 경우 세후기타지급공제 금액은 수당계-원천세-세후(경리)-적립금 을 초과할 수 없습니다 !
- **[range]** `pay[6] <= 0 && pay[12] < 0` → 수당계가 0 또는 음수인 경우 세후기타지급공제 금액은 음수를 입력할 수 없습니다!
- **[range]** `pay[6] - pay[8] - pay[9] + pay[13] - pay[14] < pay[12]` → 수당계가 양수인 경우 세후기타지급공제 금액은 수당계-원천세-세후(경리)-적립금 을 초과할 수 없습니다 !
- **[range]** `pay[6] - pay[8] - pay[9] + pay[13] - pay[14] + pay[12] < 0` → 수당계가 양수인 경우 세후기타지급공제 금액은 수당계-원천세-세후(경리)-적립금 을 초과할 수 없습니다 !
