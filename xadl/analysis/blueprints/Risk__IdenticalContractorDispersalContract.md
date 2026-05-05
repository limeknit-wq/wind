# Risk\IdenticalContractorDispersalContract.xfdl

## API Calls (9)

**1. line 113** — callback: `fn_afterSearch`
- args: `구분=A`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list_00=ds_output

**2. line 124** — callback: `fn_afterSearch`
- args: `구분=B`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list_01=ds_output

**3. line 164** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list_00:U

**4. line 193** — callback: `fn_afterSave2`
- args: `"승인구분="+gbn`
- inDatasets: ds_input=ds_list_copy:A

**5. line 331** — callback: `fn_afterSearch_det`
- args: `" 구분=A"
				  +" 기준년월="+nDate
				  +" 수금지점="+jijum
				  +" 사원="+code`
- outDatasets: ds_list_02=ds_output

**6. line 352** — callback: `fn_afterSearch_det`
- args: `" 구분=B"
				  +" 기준년월="+nDate
				  +" 수금지점="+jijum
				  +" 사원="+name`
- outDatasets: ds_list_02=ds_output

**7. line 374** — callback: `fn_afterGenDate`
- inDatasets: ds_input=ds_input
- outDatasets: ds_genDate=ds_output

**8. line 562** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**9. line 640** — callback: `fnc_getExcel`
- args: `" 구분=A"
				  +" 기준년월="+nDate
				  +" 수금지점="+jijum`
- outDatasets: ds_list_03=ds_output

## DTOs (Datasets)

### `ds_YN` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| name | STRING | 256 |

### `ds_genDate` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종추출년월 | STRING | 256 |

### `ds_input` (12 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 진행상태 | STRING | 256 |
| 사유등록 | STRING | 256 |
| 인사유의자 | STRING | 256 |
| 관심계약 | STRING | 256 |
| 계약자 | STRING | 256 |
| 사원명 | STRING | 256 |
| 기준년월 | STRING | 256 |
| 보종코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |

### `ds_list_00` (23 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 진행상태 | STRING | 256 |
| 인사유의자 | STRING | 256 |
| 사유등록 | STRING | 256 |
| 전전월해당유무 | STRING | 256 |
| 직전월해당유무 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 동일계약자수 | STRING | 256 |
| 계약총건수 | STRING | 256 |
| 정상 | STRING | 256 |
| 실효 | STRING | 256 |
| 해약 | STRING | 256 |
| 해지 | STRING | 256 |
| 반송 | STRING | 256 |
| 청약철회 | STRING | 256 |

### `ds_list_01` (13 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 256 |
| 계약자 | STRING | 256 |
| 분산모집자수 | STRING | 256 |
| 계약총건수 | STRING | 256 |
| 정상 | STRING | 256 |
| 실효 | STRING | 256 |
| 해약 | STRING | 256 |
| 반송 | STRING | 256 |
| 청약철회 | STRING | 256 |
| 해지 | STRING | 256 |

### `ds_list_02` (25 cols)

| Column | Type | Size |
|---|---|---|
| 사업단 | STRING | 256 |
| 지점 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 입사일 | STRING | 256 |
| 퇴사일 | STRING | 256 |
| 보험사 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보종 | STRING | 256 |
| 보험료 | STRING | 256 |
| 회차 | STRING | 256 |
| 계약자 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 최종납입월 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 수금상태 | STRING | 256 |
| 계약일 | STRING | 256 |
| 소멸일 | STRING | 256 |
| 납입주기 | STRING | 256 |
| 상품명 | STRING | 256 |
| 모집인코드 | STRING | 256 |
| 모집인 | STRING | 256 |
| 수금인코드 | STRING | 256 |
| 수금인 | STRING | 256 |
| 계약자생년월일 | STRING | 256 |

### `ds_list_03` (25 cols)

| Column | Type | Size |
|---|---|---|
| 사업단 | STRING | 256 |
| 지점 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 입사일 | STRING | 256 |
| 퇴사일 | STRING | 256 |
| 보험사 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보종 | STRING | 256 |
| 보험료 | STRING | 256 |
| 회차 | STRING | 256 |
| 계약자 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 최종납입월 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 수금상태 | STRING | 256 |
| 계약일 | STRING | 256 |
| 소멸일 | STRING | 256 |
| 납입주기 | STRING | 256 |
| 상품명 | STRING | 256 |
| 모집인코드 | STRING | 256 |
| 모집인 | STRING | 256 |
| 수금인코드 | STRING | 256 |
| 수금인 | STRING | 256 |
| 계약자생년월일 | STRING | 256 |

### `ds_list_copy` (20 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 진행상태 | STRING | 256 |
| 인사유의자 | STRING | 256 |
| 사유등록 | STRING | 256 |
| 전전월해당유무 | STRING | 256 |
| 직전월해당유무 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 동일계약자수 | STRING | 256 |
| 계약총건수 | STRING | 256 |
| 정상 | STRING | 256 |
| 실효 | STRING | 256 |
| 해약 | STRING | 256 |
| 반송 | STRING | 256 |
| 청약철회 | STRING | 256 |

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

### Labels (42)
- `sta_FP03`: 최종추출년월 : 
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_01`: 20
- `stc_03`: 15
- `stc_11`: 20
- `stc_13`: 5
- `stc_12`: 15
- `sta_target`: 사원
- `stc_08`: 15
- `stc_06`: 15
- `sta_state`: 사유
- `sta_state01`: 관심계약
- `stc_02`: 15
- `sta_state02`: 인사유의자
- `stc_05`: 15
- `stc_07`: 15
- `stc_14`: 15
- `stc_15`: 15
- `stc_16`: 15
- `sta_riceiveDT`: 기준년월
- `stc_20`: 10
- `stc_01`: 15
- `stc_02`: 15
- `sta_state01`: 진행상태
- `sta_state00`: 계약자
- `stc_07`: 15
- `stc_00`: 15
- `st_STitle01`: 계약상세
- `sta_gridListCnt01`: [총 <b v='true'>0</b> 건]
- `stc_03`: 10
- `stc_01`: 10
- `stc_00`: 10
- `st_STitle`: 사원 기준
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `stc_01`: 10
- `stc_00`: 10
- _... and 2 more_

### Input Controls (7)
- **Edit** (3): edt_SawonCd, edt_SawonNm, edt_gbn
- **Combo** (4): cbo_YN00, cbo_YN01, cbo_YN02, cbo_YN03

### Combo/Radio Options
- **cbo_YN00** (Combo): - 전체 - | 1=등록 | 2=미등록
- **cbo_YN01** (Combo): - 전체 - | 1=등록 | 2=미등록
- **cbo_YN02** (Combo): - 전체 - | 1=등록 | 2=미등록

### UI ↔ Dataset Bindings (2)
- `div_search.edt_SawonCd.value` ↔ `ds_input.사원코드`
- `div_search.edt_SawonNm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점 | 지점 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 입사일 | 입사일 |  |
| 5 | 퇴사일 | 퇴사일 |  |
| 6 | 계약정보 | 보험사 |  |
| 6 | 보험사 | 보험사 |  |
| 7 | 증권번호 | 증권번호 |  |
| 8 | 보종 | 보종 |  |
| 9 | 보험료 | 보험료 |  |
| 10 | 회차 | 회차 |  |
| 11 | 계약자 | 계약자 |  |
| 12 | 계약자생년월일 | 계약자생년월일 |  |
| 13 | 피보험자 | 피보험자 |  |
| 14 | 최종납입월 | 최종납입월 |  |
| 15 | 계약상태 | 계약상태 |  |
| 16 | 수금상태 | 수금상태 |  |
| 17 | 계약일 | 계약일 |  |
| 18 | 소멸일 | 소멸일 |  |
| 19 | 납입주기 | 납입주기 |  |
| 20 | 상품명 | 상품명 |  |
| 21 | 모집인코드 | 모집인코드 |  |
| 22 | 모집인 | 모집인 |  |
| 23 | 수금인코드 | 수금인코드 |  |
| 24 | 수금인 | 수금인 |  |
|  | 관련사원 | 사업단 |  |
|  | 사업단 | 사업단 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 진행상태 | 인사유의자 |  |
| 1 | 분산모집자수 | 인사유의자 |  |
| 1 | 인사유의자 | 인사유의자 |  |
| 2 | 인사유의자 | 사유등록 |  |
| 2 | 계약총건수 | 사유등록 |  |
| 2 | 사유등록 | 사유등록 |  |
| 3 | 관리자의견 | 전전월해당유무 |  |
| 3 | 정상 | 전전월해당유무 |  |
| 3 | 전전월해당유무 | 전전월해당유무 |  |
| 4 | 전전월 | 직전월해당유무 |  |
| 4 | 실효 | 직전월해당유무 |  |
| 4 | 직전월해당유무 | 직전월해당유무 |  |
| 5 | 직전월 | 사업단명 |  |
| 5 | 해약 | 사업단명 |  |
| 5 | 사업단 | 사업단명 |  |
| 6 | 사업단 | 본부명 |  |
| 6 | 해지 | 본부명 |  |
| 6 | 본부 | 본부명 |  |
| 7 | 본부 | 지점명 |  |
| 7 | 지점 | 지점명 |  |
| 8 | 지점 | 사원코드 |  |
| 8 | 사원코드 | 사원코드 |  |
| 9 | 센터(팀) | 사원명 |  |
| 9 | 사원명 | 사원명 |  |
| 10 | 팀 | 재직구분 |  |
| 10 | 재직구분 | 재직구분 |  |
| 11 | 사원코드 | 동일계약자수 |  |
| 11 | 동일계약자수 | 동일계약자수 |  |
| 12 | 사원명 | 계약총건수 |  |
| 12 | 계약총건수 | 계약총건수 |  |
| 13 | 재직구분 | 정상 |  |
| 13 | 정상 | 정상 |  |
| 14 | 동일계약자수 | 실효 |  |
| 14 | 실효 | 실효 |  |
| 15 | 계약총건수 | 해약 |  |
| 15 | 해약 | 해약 |  |
| 16 | 정상 | 해지 |  |
| 16 | 해지 | 해지 |  |
| 17 | 실효 | 실효 |  |
| 18 | 해약 | 해약 |  |
| 19 | 해지 | 해지 |  |
|  | bind:CHK | 진행상태 |  |
|  | 계약자 | 진행상태 |  |
|  | 진행상태 | 진행상태 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점 | 지점 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 입사일 | 입사일 |  |
| 5 | 퇴사일 | 퇴사일 |  |
| 6 | 계약정보 | 보험사 |  |
| 6 | 보험사 | 보험사 |  |
| 7 | 증권번호 | 증권번호 |  |
| 8 | 보종 | 보종 |  |
| 9 | 보험료 | 보험료 |  |
| 10 | 회차 | 회차 |  |
| 11 | 계약자 | 계약자 |  |
| 12 | 계약자생년월일 | 계약자생년월일 |  |
| 13 | 피보험자 | 피보험자 |  |
| 14 | 최종납입월 | 최종납입월 |  |
| 15 | 계약상태 | 계약상태 |  |
| 16 | 수금상태 | 수금상태 |  |
| 17 | 계약일 | 계약일 |  |
| 18 | 소멸일 | 소멸일 |  |
| 19 | 납입주기 | 납입주기 |  |
| 20 | 상품명 | 상품명 |  |
| 21 | 모집인코드 | 모집인코드 |  |
| 22 | 모집인 | 모집인 |  |
| 23 | 수금인코드 | 수금인코드 |  |
| 24 | 수금인 | 수금인 |  |
|  | 관련사원 | 사업단 |  |
|  | 사업단 | 사업단 |  |

### Buttons (14)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_del`: **행삭제** → `btn_02_onclick`
- `btn_add`: **행추가** → `btn_01_onclick`
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_01`: **동일계약자자료 추출** → `div_search_Button00_onclick`
- `btn_02`: **사업단승인 처리** → `Button00_onclick`
- `btn_03`: **본사승인 처리** → `Button00_onclick`
- `btn_04`: **해당사원 받기** → `btn_04_onclick`
- `btn_10`: **지점전체 받기** → `btn_10_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
