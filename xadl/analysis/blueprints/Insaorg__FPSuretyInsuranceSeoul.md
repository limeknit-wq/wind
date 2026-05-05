# Insaorg\FPSuretyInsuranceSeoul.xfdl

## API Calls (10)

**1. line 178** — callback: `fn_afterSearch`
- outDatasets: ds_code=ds_output_code

**2. line 240** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds+"=ds_output"

**3. line 352** — callback: `fn_afterSave`
- args: `"TABINDEX="+fv_TabGbn`

**4. line 605** — callback: ``
- outDatasets: ds_excel=ds_output

**5. line 855** — callback: `fn_afterSave`

**6. line 1072** — callback: `fn_afterSave`
- args: `"TABINDEX="+fv_TabGbn`
- inDatasets: ds_input=ds_list2:U

**7. line 1121** — callback: `fn_afterSave`
- args: `"TABINDEX="+fv_TabGbn`
- inDatasets: ds_input=ds_list2:U

**8. line 1362** — callback: `fn_afterSave`
- args: `"TABINDEX="+fv_TabGbn`
- inDatasets: ds_input=ds_list2:U

**9. line 1599** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input

**10. line 1630** — callback: `fn_afterSave2`
- inDatasets: ds_input=ds_se_upload

## DTOs (Datasets)

### `ds_YN` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 코드명 | STRING | 256 |

### `ds_code` (3 cols)

| Column | Type | Size |
|---|---|---|
| 분류 | STRING | 256 |
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_empInfo` (23 cols)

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

### `ds_input` (15 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 20 |
| 신청시작일자 | STRING | 16 |
| 신청종료일자 | STRING | 16 |
| 보험상태 | STRING | 20 |
| 가입방식 | STRING | 20 |
| TABINDEX | STRING | 20 |
| 심사상태 | STRING | 2 |
| 송금월 | STRING | 12 |
| 송금상태 | STRING | 2 |
| 구분 | STRING | 1 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 256 |
| 청구기준년월 | STRING | 6 |
| 갱신대상 | STRING | 256 |
| 갱신대상사용여부 | STRING | 256 |

### `ds_list` (27 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 신청일자 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |
| 재직구분명 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 전화번호 | STRING | 256 |
| 가입방식 | STRING | 256 |
| 가입금액 | STRING | 256 |
| 가입구분 | STRING | 256 |
| 청약일 | STRING | 256 |
| 신용조회동의여부 | STRING | 256 |
| 가입가능여부 | STRING | 256 |
| 사유 | STRING | 256 |
| 한도금액 | STRING | 256 |
| 유효보증금액 | STRING | 256 |
| 가능금액 | STRING | 256 |
| 보험료 | STRING | 256 |
| 심사상태 | STRING | 256 |
| 가입완료처리 | STRING | 256 |
| 비고 | STRING | 256 |
| 첨부파일명 | STRING | 256 |
| 첨부파일경로 | STRING | 256 |

### `ds_list2` (33 cols)

| Column | Type | Size |
|---|---|---|
| 신청일자 | STRING | 256 |
| 보험계약상태 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 재직상태 | STRING | 256 |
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
| 보증보험_청구여부 | STRING | 256 |
| 보증보험_청구일자 | STRING | 256 |
| 보증보험_발생년월 | STRING | 256 |
| 보증보험_최종년월 | STRING | 256 |
| 보증보험_미환수금액 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_list3` (21 cols)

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

### `ds_list_excelUp` (23 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 신청일자 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 전화번호 | STRING | 256 |
| 가입방식 | STRING | 256 |
| 가입금액 | STRING | 256 |
| 가입구분 | STRING | 256 |
| 청약일 | STRING | 256 |
| 신용조회동의여부 | STRING | 256 |
| 가입가능여부 | STRING | 256 |
| 사유 | STRING | 256 |
| 가입한도금액 | STRING | 256 |
| 유효보증금액 | STRING | 256 |
| 가능금액 | STRING | 256 |
| 보험료 | STRING | 256 |
| 심사상태 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_sawon` (5 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |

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

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (42)
- `sta_send`: 심사상태
- `stc_35`: 10
- `stc_23`: 5
- `sta_riceiveDT`: 신청일자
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
- `sta_sMonth`: 청구기준년월
- `stc_12`: 15
- `stc_00`: 15
- `stc_16`: 15
- `sta_recruitFP`: 사원명
- `stc_19`: 15
- `stc_02`: 15
- `stc_14`: 15
- `stc_15`: 15
- `stc_17`: 15
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_40`: 15
- `Static00`:  보증보험 자료 업로드
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_40`: 15
- `Static00`:  보증보험 자료 업로드
- `st_STitle`: 서울보증보험관리
- _... and 2 more_

### Input Controls (8)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm
- **Combo** (3): cbo_type00, cbo_type01, cbo_send
- **Radio** (1): Radio00
- **CheckBox** (2): chk_Target00, chk_gbn

### Combo/Radio Options
- **cbo_send** (Combo): - 전체 - | 1=송금 | 0=미송금
- **Radio00** (Radio): A=보기 | B=닫기

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 명칭 | 사원코드 |  |
| 1 | 사원코드 | 사원코드 |  |
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 가입방식 | 가입방식 |  |
| 3 | 가입방식 | 가입방식 |  |
| 4 | 신청금액 | 신청금액 |  |
| 4 | 신청금액 | 신청금액 |  |
| 5 | 보험시작일 | 보험시작일 |  |
| 5 | 보험시작일 | 보험시작일 |  |
| 6 | 보험종료일 | 보험종료일 |  |
| 6 | 보험종료일 | 보험종료일 |  |
| 7 | 증권번호 | 증권번호 |  |
| 7 | 증권번호 | 증권번호 |  |
|  | 분류 | 신청일자 |  |
|  | 신청일자 | 신청일자 |  |
|  | 신청일자 | 신청일자 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 신청일자 | 보증보험_청구일자 |  |
| 1 | 청구일자 | 보증보험_청구일자 |  |
| 2 | 사원정보 | 본부명 |  |
| 2 | 본부 | 본부명 |  |
| 2 | 본부명 | 본부명 |  |
| 3 | 지점 | 지점명 |  |
| 3 | 지점명 | 지점명 |  |
| 4 | 사원코드 | 사원코드 |  |
| 4 | 사원코드 | 사원코드 |  |
| 5 | 사원명 | 사원명 |  |
| 5 | 사원명 | 사원명 |  |
| 6 | 직급 | 재직상태 |  |
| 6 | 재직상태 | 재직상태 |  |
| 7 | 생년월일 | 직책 |  |
| 7 | 직급 | 직책 |  |
| 8 |  | 생년월일 |  |
| 8 | 생년월일 | 생년월일 |  |
| 9 | 상세 | 가입방식 |  |
| 9 | 가입방식 | 가입방식 |  |
| 10 | 가입방식 | 가입금액 |  |
| 10 | 가입금액 | 가입금액 |  |
| 11 | 가입
 금액(천) | 증권번호 |  |
| 11 | 증권번호 | 증권번호 |  |
| 12 | 구분 | 계약시작일 |  |
| 12 | 계약시작일 | 계약시작일 |  |
| 13 | 청약일 | 계약종료일 |  |
| 13 | 계약종료일 | 계약종료일 |  |
| 14 | 신용조회
 동의여부 | 보험시작일 |  |
| 14 | 보험시작일 | 보험시작일 |  |
| 15 | 가입
 가능
 여부 | 보험종료일 |  |
| 15 | 보험종료일 | 보험종료일 |  |
| 16 | 사유 | 보증보험_발생년월 |  |
| 16 | 최초
 발생년월 | 보증보험_발생년월 |  |
| 17 | 가입한도
 금액(천) | 보증보험_미환수금액 |  |
| 17 | 미환수금액 | 보증보험_미환수금액 |  |
| 18 | 유효보증
 금액(천) | 보증보험_청구금액 |  |
| 18 | 청구금액 | 보증보험_청구금액 |  |
| 19 | 가능
 금액(천) | 보증보험_지급금액 |  |
| 19 | 지급금액 | 보증보험_지급금액 |  |
| 20 | 보험료(원) | 보증보험_보상완료일 |  |
| 20 | 보상완료일 | 보증보험_보상완료일 |  |
| 21 | 심사상태 | 비고 |  |
| 21 | 비고 | 비고 |  |
| 22 | 가입완료
 처리 |  |  |
| 23 | 사업단 | 사업단명 |  |
| 24 | 전화번호 | 전화번호 |  |
| 25 | 비고 | 비고 |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 신청일자 | 보험계약상태 |  |
| 1 | 계약
 상태 | 보험계약상태 |  |
| 2 | 사업단 | 사업단명 |  |
| 2 | 사업단 | 사업단명 |  |
| 3 | 본부 | 본부명 |  |
| 3 | 본부 | 본부명 |  |
| 4 | 지점 | 지점명 |  |
| 4 | 지점 | 지점명 |  |
| 5 | 사원코드 | 센터명 |  |
| 5 | 센터 | 센터명 |  |
| 6 | 사원명 | 팀명 |  |
| 6 | 팀 | 팀명 |  |
| 7 | 직급 | 사원코드 |  |
| 7 | 사원번호 | 사원코드 |  |
| 8 | 생년월일 | 사원명 |  |
| 8 | 사원명 | 사원명 |  |
| 9 | 전화번호 | 직책 |  |
| 9 | 직급 | 직책 |  |
| 10 | 가입방식 | 재직상태 |  |
| 10 | 재직상태 | 재직상태 |  |
| 11 | 가입금액(천) | 생년월일 |  |
| 11 | 생년월일 | 생년월일 |  |
| 12 | 구분 | 가입방식 |  |
| 12 | 가입방식 | 가입방식 |  |
| 13 | 청약일 | 가입금액 |  |
| 13 | 가입금액(천) | 가입금액 |  |
| 14 | 신용조회
 동의여부 | 인정금액 |  |
| 14 | 인정금액(천) | 인정금액 |  |
| 15 | 가입가능
 여부 | 증권번호 |  |
| 15 | 증권번호 | 증권번호 |  |
| 16 | 사유 | 계약시작일 |  |
| 16 | 계약시작일 | 계약시작일 |  |
| 17 | 가입한도
 금액(천) | 계약종료일 |  |
| 17 | 계약종료일 | 계약종료일 |  |
| 18 | 유효보증금액(천) | 갱신일자 | yyyy-MM-dd |
| 18 | 갱신일 | 갱신일자 | yyyy-MM-dd |
| 19 | 가능금액(천) | 보험시작일 |  |
| 19 | 보험시작일 | 보험시작일 |  |
| 20 | 보험료(원) | 보험종료일 |  |
| 20 | 보험종료일 | 보험종료일 |  |
| 21 | 심사상태 | 증액일자 | yyyy-MM-dd |
| 21 | 증액일자 | 증액일자 | yyyy-MM-dd |
| 22 | 비고 | 증액금액 |  |
| 22 | 증액금액 | 증액금액 |  |
| 23 | 감액일자 | 감액일자 |  |
| 24 | 감액금액 | 감액금액 |  |
| 25 | 적립금(한도) | 한도금액 |  |
| 26 | 파일첨부 | 첨부파일명 |  |
| 30 | 비고 | 비고 |  |
| 31 | 청구여부 | 보증보험_청구여부 |  |
| 32 | 최종청구일 | 보증보험_청구일자 |  |
| 33 | 최초
 발생년월 | 보증보험_발생년월 | ####-## |
| 34 | 최종년월 | 보증보험_최종년월 | ####-## |
| 35 | 미환수금액 | 보증보험_미환수금액 |  |
|  | 일련번호 | (expr) |  |
|  | NO | (expr) |  |

### Buttons (20)
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_03`: **보증보험청구대상자조회** → `div_search_btn03_onclick`
- `Button00`: **CSV** → `div_search_Button00_onclick`
- `btn_09`: **청구완료** → `btn_03_onclick`
- `btn_04`: **행삭제** → `btn_02_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_06`: **저장** → `Div00_btn03_onclick`
- `btn_07`: **종료** → `Div00_btn00_onclick`
- `btn_06`: **저장** → `Div00_btn03_onclick`
- `btn_07`: **종료** → `Div00_btn00_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_money`: **저장** → `btn_01_onclick`
- `btn_03`: **엑셀파일 업로드** → `btn_ExcelUP_onclick`
- `btn_05`: **재신청** → `btn_05_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (22)

- **[business]** `comSys.showMsg("삭제하시겠습니까?","Q")` → 청구완료 버튼을 이용해주세요.
- **[required]** `Base.isEmpty(ds_list.getColumn(i, "사유"))` → 사유는 필수 항목입니다.
- **[required]** `Base.isEmpty(ds_list.getColumn(i, "가입가능여부"))` → 가입가능여부는 필수 항목입니다.
- **[business]** `dState <> 'S01' && FV_EMP_ORG_LEVEL <> '00' && FV_EMP_ORG_LEVEL <> '01'` → 심사/가입완료된 데이터는 삭제할 수 없습니다.
- **[range]** `thisRow < 0` → 재신청할 데이터를 선택해주세요.
- **[business]** `rowType <> Dataset.ROWTYPE_NORMAL` → 수정/신규생성 중인 데이터는 재신청할 수 없습니다.
- **[business]** `sReason == '01' \|\| sReason == '02'` → 승인완료/예정인 데이터는 재신청할 수 없습니다.
- **[business]** `sState == 'S01'` → 진행 중인 데이터는 재신청할 수 없습니다.
- **[range]** `ds_empInfo.rowcount < 1` → 해당 사원의 서울보증보험 이력이 없습니다.
- **[required]** `Base.isEmpty(sSawonCd)` → 사원을 먼저 선택하셔야 합니다.
- **[business]** `comSys.transNullToEmpty(sYN) == ''` → 심사를 위해서 가입가능여부 체크가 필요합니다.
- **[business]** `comSys.transNullToEmpty(sYN) == 'N'` → 보증보험 가입이 불가능한 사원입니다.
- **[business]** `comSys.transNullToEmpty(sReason) == ''` → 심사를 위해서 사유 입력이 필요합니다.
- **[required]** `!Base.isEmpty(nFileNM)` → 첨부를 위해 먼저 기존 파일을 삭제해주세요
- **[business]** `!rtn` → 다운로드중 오류 발생
- **[business]** `e.col == 26 && sData==''` → 일괄처리할 보험상태를 먼저 선택하세요!
- **[required]** `Base.isEmpty(sDate)` → 가입방식을 선택하세요
- **[required]** `Base.isEmpty(insuType)` → 일괄처리할 보험상태를 먼저 선택하세요!
- **[business]** `sCount==0` → 보증보험청구 완료할 건이 없습니다.
- **[business]** `tabGbn != 1` → 청약승인탭에서 조회가능합니다.
- **[required]** `Base.isEmpty(sEmpCd)` → 사원을 먼저 선택해주세요.
- **[required]** `Base.isEmpty(sHSU)` → 가입방식을 먼저 선택해주세요.
