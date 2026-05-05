# Insaorg\FPSuretyInsurance.xfdl

## API Calls (8)

**1. line 224** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds+"=ds_output"

**2. line 307** — callback: `fn_afterSave`
- args: `"TABINDEX="+sTabIdx`

**3. line 485** — callback: ``
- outDatasets: ds_excel=ds_output

**4. line 731** — callback: `fn_afterSave`

**5. line 926** — callback: `fn_afterSave`
- args: `"TABINDEX="+fv_TabGbn`

**6. line 1195** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list2:U

**7. line 1399** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input

**8. line 1430** — callback: `fn_afterSave2`
- inDatasets: ds_input=ds_se_upload

## DTOs (Datasets)

### `ds_YN` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 코드명 | STRING | 256 |

### `ds_input` (14 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 20 |
| 신청시작일자 | STRING | 16 |
| 신청종료일자 | STRING | 16 |
| 보험상태 | STRING | 20 |
| 가입방식 | STRING | 20 |
| TABINDEX | STRING | 20 |
| 갱신대상 | STRING | 2 |
| 송금월 | STRING | 12 |
| 송금상태 | STRING | 2 |
| 구분 | STRING | 1 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 256 |
| 청구기준년월 | STRING | 6 |
| 갱신대상사용여부 | STRING | 256 |

### `ds_list` (43 cols)

| Column | Type | Size |
|---|---|---|
| 보험계약상태 | STRING | 256 |
| 신청일자 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 가입방식 | STRING | 256 |
| 가입금액 | STRING | 256 |
| 인정금액 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보험시작일 | STRING | 256 |
| 보험종료일 | STRING | 256 |
| 계약시작일 | STRING | 256 |
| 계약종료일 | STRING | 256 |
| 갱신일자 | STRING | 256 |
| 증액일자 | STRING | 256 |
| 증액금액 | STRING | 256 |
| 감액일자 | STRING | 256 |
| 감액금액 | STRING | 256 |
| 첨부파일명 | STRING | 256 |
| 첨부파일경로 | STRING | 256 |
| 연대보증인1 | STRING | 256 |
| 연대보증인1_관계 | STRING | 256 |
| 연대보증인1_내용 | STRING | 256 |
| 연대보증인2 | STRING | 256 |
| 연대보증인2_관계 | STRING | 256 |
| 연대보증인2_내용 | STRING | 256 |
| 연대보증인3 | STRING | 256 |
| 연대보증인3_관계 | STRING | 256 |
| 연대보증인3_내용 | STRING | 256 |
| 적립율 | STRING | 256 |
| 보증보험_청구여부 | STRING | 256 |
| 보증보험_청구일자 | STRING | 256 |
| 보증보험_발생년월 | STRING | 256 |
| 보증보험_미환수금액 | STRING | 256 |
| 비고 | STRING | 256 |
| 한도금액 | STRING | 256 |
| 재직구분명 | STRING | 256 |

### `ds_list2` (21 cols)

| Column | Type | Size |
|---|---|---|
| 보증보험_청구일자 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 재직상태 | STRING | 256 |
| 직책 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 가입방식 | STRING | 256 |
| 가입금액 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보험시작일 | STRING | 256 |
| 보험종료일 | STRING | 256 |
| 계약시작일 | STRING | 256 |
| 계약종료일 | STRING | 256 |
| 보증보험_발생년월 | STRING | 256 |
| 보증보험_미환수금액 | STRING | 256 |
| 보증보험_청구금액 | STRING | 256 |
| 보증보험_지급금액 | STRING | 256 |
| 보증보험_보상완료일 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_sawon` (5 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |

### `ds_se_sample` (8 cols)

| Column | Type | Size |
|---|---|---|
| 신청일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 가입방식 | STRING | 256 |
| 신청금액 | STRING | 256 |
| 보험시작일 | STRING | 256 |
| 보험종료일 | STRING | 256 |
| 증권번호 | STRING | 256 |

### `ds_se_upload` (8 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 신청일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 가입방식 | STRING | 256 |
| 신청금액 | STRING | 256 |
| 보험시작일 | STRING | 256 |
| 보험종료일 | STRING | 256 |
| 증권번호 | STRING | 256 |

### `ds_send` (19 cols)

| Column | Type | Size |
|---|---|---|
| 신청일자 | STRING | 8 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 주민번호 | STRING | 20 |
| 전화번호 | STRING | 15 |
| 가입방식 | STRING | 10 |
| 보험료 | BIGDECIMAL | 20 |
| 송금월 | STRING | 6 |
| 비고1 | STRING | 50 |
| 비고2 | STRING | 50 |
| 일련번호 | STRING | 20 |
| 본부 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 50 |
| 소속지점코드 | STRING | 10 |
| 점포명 | STRING | 50 |
| 재직상태 | STRING | 1 |
| 직책 | STRING | 50 |

### `ds_tab04` (25 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 20 |
| 청구일자 | STRING | 8 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 재직여부 | STRING | 1 |
| 직책 | STRING | 50 |
| 주민번호 | STRING | 15 |
| 가입방식 | STRING | 10 |
| 가입금액 | BIGDECIMAL | 15 |
| 증권번호 | STRING | 30 |
| 사서함번호 | STRING | 30 |
| 보험시작일 | STRING | 8 |
| 보험종료일 | STRING | 8 |
| 계약시작일 | STRING | 8 |
| 계약종료일 | STRING | 8 |
| 청구금액 | BIGDECIMAL | 15 |
| 지급금액 | BIGDECIMAL | 15 |
| 보상완료일 | STRING | 8 |
| 비고1 | STRING | 200 |
| NO | INT | 11 |
| 최초발생년월 | STRING | 256 |
| 미환수금액 | STRING | 256 |

### `ds_tab05` (23 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 20 |
| 청구일자 | STRING | 8 |
| 본부 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지사 | STRING | 10 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 재직여부 | STRING | 1 |
| 직책 | STRING | 50 |
| 주민번호 | STRING | 15 |
| 가입방식 | STRING | 10 |
| 가입금액 | BIGDECIMAL | 15 |
| 증권번호 | STRING | 30 |
| 사서함번호 | STRING | 30 |
| 보험시작일 | STRING | 8 |
| 보험종료일 | STRING | 8 |
| 계약시작일 | STRING | 8 |
| 계약종료일 | STRING | 8 |
| 청구금액 | BIGDECIMAL | 15 |
| 지급금액 | BIGDECIMAL | 15 |
| 보상완료일 | STRING | 8 |

### `ds_test` (10 cols)

| Column | Type | Size |
|---|---|---|
| 사번 | STRING | 256 |
| 성명 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 지점 | STRING | 256 |
| 위촉일 | STRING | 256 |
| 해촉일 | STRING | 256 |
| 최초발생년월 | STRING | 256 |
| 발생종료월 | STRING | 256 |
| 미환수금액 | STRING | 256 |
| 이행보증보험가입금액 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (34)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_40`: 15
- `Static00`:  보증보험 자료 업로드
- `stc_35`: 10
- `stc_23`: 5
- `stc_10`: 15
- `stc_18`: 20
- `stc_01`: 15
- `sta_nmtype`: 계약상태
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_04`: 15
- `stc_05`: 5
- `stc_06`: 20
- `stc_07`: 15
- `stc_08`: 15
- `stc_11`: 5
- `sta_riceiveDT00`: 가입방식
- `sta_cdParentSearch00`: 갱신대상
- `stc_03`: 15
- `stc_13`: 15
- `sta_sendm`: 청구기준년월
- `stc_12`: 15
- `stc_00`: 15
- `stc_16`: 15
- `sta_recruitFP`: 사원명
- `stc_19`: 15
- `stc_02`: 15
- `stc_14`: 15
- `stc_15`: 15
- `Static00`: ※ 구전산과 동일하게 전체기간 조회됩니다.

### Input Controls (8)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm
- **Combo** (2): cbo_type00, cbo_type01
- **Radio** (1): Radio00
- **CheckBox** (3): chk_Target00, chk_gbn, chk_gbn00

### Combo/Radio Options
- **Radio00** (Radio): A=보기 | B=닫기

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 가입방식 | 가입방식 |  |
| 4 | 신청금액 | 신청금액 |  |
| 5 | 보험시작일 | 보험시작일 |  |
| 6 | 보험종료일 | 보험종료일 |  |
| 7 | 증권번호 | 증권번호 |  |
|  | 신청일자 | 신청일자 |  |

**`grd_list00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 가입방식 | 가입방식 |  |
| 4 | 신청금액 | 신청금액 |  |
| 5 | 보험시작일 | 보험시작일 |  |
| 6 | 보험종료일 | 보험종료일 |  |
| 7 | 증권번호 | 증권번호 |  |
|  | 신청일자 | 신청일자 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 계약상태 | 보증보험_청구일자 |  |
| 1 | 청구일자 | 보증보험_청구일자 |  |
| 2 | 사업단명 | 본부명 |  |
| 2 | 본부명 | 본부명 |  |
| 3 | 본부명 | 지점명 |  |
| 3 | 지점명 | 지점명 |  |
| 4 | 지점명 | 사원코드 |  |
| 4 | 사원코드 | 사원코드 |  |
| 5 | 센터명 | 사원명 |  |
| 5 | 사원명 | 사원명 |  |
| 6 | 팀명 | 재직상태 |  |
| 6 | 재직상태 | 재직상태 |  |
| 7 | 사원코드 | 직책 |  |
| 7 | 직책 | 직책 |  |
| 8 | 사원명 | 생년월일 |  |
| 8 | 생년월일 | 생년월일 |  |
| 9 | 직책 | 가입방식 |  |
| 9 | 가입방식 | 가입방식 |  |
| 10 | 재직 | 가입금액 |  |
| 10 | 가입금액 | 가입금액 |  |
| 11 | 생년월일 | 증권번호 |  |
| 11 | 증권번호 | 증권번호 |  |
| 12 |  | 계약시작일 |  |
| 12 | 계약시작일 | 계약시작일 |  |
| 13 | 가입방식 | 계약종료일 |  |
| 13 | 계약종료일 | 계약종료일 |  |
| 14 | 가입금액(천) | 보증보험_발생년월 | yyyy-MM |
| 14 | 최초
 발생년월 | 보증보험_발생년월 | yyyy-MM |
| 15 | 인정금액 | 보증보험_미환수금액 |  |
| 15 | 미환수금액 | 보증보험_미환수금액 |  |
| 16 | 적립금(한도) | 보증보험_청구금액 |  |
| 16 | 청구금액 | 보증보험_청구금액 |  |
| 17 | 증권번호 | 보증보험_지급금액 |  |
| 17 | 지급금액 | 보증보험_지급금액 |  |
| 18 | 계약시작일 | 보증보험_보상완료일 |  |
| 18 | 보상완료일 | 보증보험_보상완료일 |  |
| 19 | 계약종료일 | 비고 |  |
| 19 | 비고 | 비고 |  |
| 20 | 갱신일자 | 갱신일자 |  |
| 21 | 보증인1 | 연대보증인1 |  |
| 22 | 관계 | 연대보증인1_관계 |  |
| 23 | 내용 | 연대보증인1_내용 |  |
| 24 | 보증인2 | 연대보증인2 |  |
| 25 | 관계 | 연대보증인2_관계 |  |
| 26 | 내용 | 연대보증인2_내용 |  |
| 27 | 보증인3 | 연대보증인3 |  |
| 28 | 관계 | 연대보증인3_관계 |  |
| 29 | 내용 | 연대보증인3_내용 |  |
| 30 | 적립율 | 적립율 |  |
| 31 | 첨부파일 | 첨부파일명 |  |
| 35 | 청구
 여부 | 보증보험_청구여부 |  |
| 36 | 최종청구일 | 보증보험_청구일자 |  |
| 37 | 최초
 발생년월 | 보증보험_발생년월 | ####-## |
| 38 | 최종년월 |  | ####-## |
| 39 | 미환수금액 | 보증보험_미환수금액 |  |
| 41 | 비고 | 비고 |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |

### Buttons (13)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_06`: **저장** → `Div00_btn03_onclick`
- `btn_07`: **종료** → `Div00_btn00_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_excel`: ** 엑셀 업로드** → `btn_loadFile_onclick`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (9)

- **[business]** `ds_list.getColumn(i,"가입방식")<>'B' && ds_list.getColumn(i,"심사상태")<>'S05'` → 기간입력은 계약시작일과 계약종료일에만 입력해주세요.
- **[business]** `comSys.transNullToEmpty(sYN) == ''` → 심사를 위해서 가입가능여부 체크가 필요합니다.
- **[business]** `comSys.transNullToEmpty(sReason) == ''` → 심사를 위해서 사유 입력이 필요합니다.
- **[business]** `!rtn` → 다운로드중 오류 발생
- **[business]** `e.col == 26 && sData==''` → 일괄처리할 보험상태를 먼저 선택하세요!
- **[required]** `Base.isEmpty(sDate)` → 가입방식을 선택하세요
- **[required]** `Base.isEmpty(insuType)` → 일괄처리할 보험상태를 먼저 선택하세요!
- **[business]** `sCount==0` → 보증보험청구 완료할 건이 없습니다.
- **[business]** `tabGbn != 1` → 청약승인탭에서 조회가능합니다.
