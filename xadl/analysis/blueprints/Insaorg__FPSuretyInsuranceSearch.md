# Insaorg\FPSuretyInsuranceSearch.xfdl

## API Calls (2)

**1. line 98** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 143** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_YN` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 코드명 | STRING | 256 |

### `ds_input` (15 cols) ★ used in transaction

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
| 보증이력미존재여부 | STRING | 256 |

### `ds_list` (41 cols)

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
| 청구여부 | STRING | 256 |
| 최종청구일 | STRING | 256 |
| 최초발생년월 | STRING | 256 |
| 미환수금액 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_list_csv` (41 cols)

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
| 청구여부 | STRING | 256 |
| 최종청구일 | STRING | 256 |
| 최초발생년월 | STRING | 256 |
| 미환수금액 | STRING | 256 |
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

### `ds_se_upload` (8 cols)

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

## UI Components

### Labels (28)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3
- `sta_nmtype`: 계약상태
- `stc_35`: 10
- `stc_23`: 5
- `sta_riceiveDT`: 갱신대상
- `stc_10`: 15
- `stc_18`: 20
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_04`: 15
- `stc_05`: 5
- `stc_06`: 20
- `stc_08`: 15
- `stc_11`: 5
- `sta_riceiveDT00`: 가입방식
- `stc_03`: 15
- `stc_12`: 15
- `stc_00`: 15
- `stc_16`: 15
- `sta_recruitFP`: 사원명
- `stc_02`: 15
- `stc_14`: 15
- `stc_19`: 15
- `stc_20`: 15
- `Static00`: ※ 구전산과 동일하게 전체기간 조회됩니다.

### Input Controls (6)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm
- **Combo** (2): cbo_type00, cbo_type01
- **CheckBox** (2): chk_gbn2, chk_gbn

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 계약상태 | 보험계약상태 |  |
| 2 | 사업단명 | 사업단명 |  |
| 3 | 본부명 | 본부명 |  |
| 4 | 지점명 | 지점명 |  |
| 5 | 센터명 | 센터명 |  |
| 6 | 팀명 | 팀명 |  |
| 7 | 사원코드 | 사원코드 |  |
| 8 | 사원명 | 사원명 |  |
| 9 | 직책 | 직책 |  |
| 10 | 재직 | 재직구분명 |  |
| 11 | 생년월일 | 생년월일 |  |
| 12 | 가입방식 | 가입방식 |  |
| 13 | 가입금액(천) | 가입금액 |  |
| 14 | 인정금액 | 인정금액 |  |
| 15 | 적립금(한도) | 한도금액 |  |
| 16 | 증권번호 | 증권번호 |  |
| 17 | 계약시작일 | 계약시작일 |  |
| 18 | 계약종료일 | 계약종료일 |  |
| 19 | 갱신일자 | 갱신일자 |  |
| 20 | 보험시작일 | 보험시작일 |  |
| 21 | 보험종료일 | 보험종료일 |  |
| 22 | 증액일자 | 증액일자 |  |
| 23 | 증액금액 | 증액금액 |  |
| 24 | 감액일자 | 감액일자 |  |
| 25 | 감액금액 | 감액금액 |  |
| 26 | 보증인1 | 연대보증인1 |  |
| 27 | 관계 | 연대보증인1_관계 |  |
| 28 | 내용 | 연대보증인1_내용 |  |
| 29 | 보증인2 | 연대보증인2 |  |
| 30 | 관계 | 연대보증인2_관계 |  |
| 31 | 내용 | 연대보증인2_내용 |  |
| 32 | 보증인3 | 연대보증인3 |  |
| 33 | 관계 | 연대보증인3_관계 |  |
| 34 | 내용 | 연대보증인3_내용 |  |
| 35 | 적립율 | 적립율 |  |
| 36 | 청구
 여부 | 청구여부 |  |
| 37 | 최종청구일 | 최종청구일 |  |
| 38 | 최초
 발생년월 | 최초발생년월 |  |
| 39 | 미환수금액 | 미환수금액 |  |
| 40 | 비고 | 비고 |  |
|  | NO | (expr) |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **CSV** → `div_search_Button00_onclick`
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
