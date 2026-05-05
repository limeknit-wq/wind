# Pay\JisaProfitPgm.xfdl

## API Calls (4)

**1. line 191** — callback: `fn_afterSave`
- args: `"TABINDEX="+TabGbn`

**2. line 532** — callback: ``
- outDatasets: ds_excel=ds_output

**3. line 769** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input

**4. line 904** — callback: `fn_afterGridClick`
- inDatasets: ds_input_01=ds_in_jisaprofit

## DTOs (Datasets)

### `ds_YN` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 코드명 | STRING | 256 |

### `ds_confirm` (51 cols)

| Column | Type | Size |
|---|---|---|
| 신청일자 | STRING | 8 |
| 사원코드 | STRING | 10 |
| 일련번호 | STRING | 20 |
| 사원명 | STRING | 30 |
| 소속지점코드 | STRING | 10 |
| 주민번호 | STRING | 20 |
| 전화번호 | STRING | 15 |
| 가입방식 | STRING | 10 |
| 신용조회동의여부 | STRING | 1 |
| 위임장여부 | STRING | 1 |
| 신청가입금액 | BIGDECIMAL | 20 |
| 사서함번호 | STRING | 20 |
| 증권번호 | STRING | 20 |
| 증서번호 | STRING | 20 |
| 보험시작일 | STRING | 8 |
| 보험종료일 | STRING | 8 |
| 계약시작일 | STRING | 8 |
| 계약종료일 | STRING | 8 |
| 갱신대상여부 | STRING | 1 |
| 입금여부 | STRING | 1 |
| 입금일자 | STRING | 8 |
| 입금자명 | STRING | 50 |
| 보험료 | BIGDECIMAL | 20 |
| 공제금액 | BIGDECIMAL | 20 |
| 공제년월 | STRING | 6 |
| 증액일자 | STRING | 8 |
| 증액금액 | BIGDECIMAL | 20 |
| 가입가능여부 | STRING | 1 |
| KCB신용등급 | STRING | 10 |
| 불능사유 | STRING | 50 |
| 타사가입내역 | STRING | 50 |
| 가입가능금액 | BIGDECIMAL | 20 |
| 가능조건 | STRING | 50 |
| 가입금액 | BIGDECIMAL | 20 |
| 심사상태 | STRING | 10 |
| CK_심사 | STRING | 4 |
| org_심사 | STRING | 10 |
| 보험상태 | STRING | 10 |
| CK_보험 | STRING | 4 |
| org_보험 | STRING | 10 |
| 송금상태 | STRING | 10 |
| 송금월 | STRING | 6 |
| 청구여부 | STRING | 1 |
| 최종청구일자 | STRING | 8 |
| 비고1 | STRING | 50 |
| 비고2 | STRING | 50 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 점포명 | STRING | 256 |
| 직책 | STRING | 256 |
| 재직상태 | STRING | 256 |

### `ds_in_jisaprofit` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 항목구분 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 지점코드 | STRING | 256 |

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 처리구분 | STRING | 2 |
| 업적년월 | STRING | 6 |
| 점포코드 | STRING | 10 |
| 탭구분 | STRING | 1 |
| 지사지급율 | STRING | 10 |
| 지점공제율 | STRING | 10 |

### `ds_profit` (23 cols)

| Column | Type | Size |
|---|---|---|
| 점포명 | STRING | 50 |
| 업적년월 | STRING | 8 |
| 지사 | STRING | 10 |
| 지점 | STRING | 10 |
| 본사수령액 | BIGDECIMAL | 20 |
| 지점지급액 | BIGDECIMAL | 20 |
| 수수료지점공제액 | BIGDECIMAL | 20 |
| 시책차익 | BIGDECIMAL | 20 |
| 수입총액 | BIGDECIMAL | 20 |
| fp수수료 | BIGDECIMAL | 20 |
| fp시책수수료 | BIGDECIMAL | 20 |
| fp자동차 | BIGDECIMAL | 20 |
| 기타경비1 | BIGDECIMAL | 20 |
| 지급총계 | FLOAT | 256 |
| 지점1차수익 | FLOAT | 256 |
| 세후지급액 | BIGDECIMAL | 20 |
| 기타경비2 | BIGDECIMAL | 20 |
| 최종수익 | BIGDECIMAL | 20 |
| 비고 | STRING | 500 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 23 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 23 |

### `ds_promot` (20 cols)

| Column | Type | Size |
|---|---|---|
| 점포명 | STRING | 50 |
| 업적년월 | STRING | 8 |
| 지사 | STRING | 10 |
| 지점 | STRING | 10 |
| 시책총금액 | BIGDECIMAL | 20 |
| 지사시상 | BIGDECIMAL | 20 |
| 점포지역시책 | BIGDECIMAL | 20 |
| 지사수령액 | BIGDECIMAL | 20 |
| 지점지급율 | BIGDECIMAL | 20 |
| 지점수령액 | BIGDECIMAL | 20 |
| 지역시상 | BIGDECIMAL | 20 |
| FP시상 | BIGDECIMAL | 20 |
| 지점지급총액 | BIGDECIMAL | 20 |
| 기지급액 | BIGDECIMAL | 20 |
| 최종지급액 | BIGDECIMAL | 20 |
| 비고 | STRING | 500 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 23 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 23 |

### `ds_sawon` (5 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |

### `ds_se_sample` (13 cols)

| Column | Type | Size |
|---|---|---|
| 신청일자 | STRING | 256 |
| 사원번호 | STRING | 256 |
| 성명 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 전화번호 | STRING | 256 |
| 가입방식코드 | STRING | 256 |
| 신청금액 | STRING | 256 |
| 보험시작일 | STRING | 256 |
| 보험종료일 | STRING | 256 |
| 계약시작일 | STRING | 256 |
| 계약종료일 | STRING | 256 |
| 신용조회동의여부 | STRING | 256 |
| 보험료 | STRING | 256 |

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
| 지사 | STRING | 10 |
| 지사명 | STRING | 50 |
| 소속지점코드 | STRING | 10 |
| 점포명 | STRING | 50 |
| 재직상태 | STRING | 1 |
| 직책 | STRING | 50 |

### `ds_susu` (25 cols)

| Column | Type | Size |
|---|---|---|
| 점포명 | STRING | 50 |
| 업적년월 | STRING | 8 |
| 지사 | STRING | 10 |
| 지점 | STRING | 10 |
| 본사수령수수료 | BIGDECIMAL | 20 |
| 지사수령수수료 | BIGDECIMAL | 20 |
| 지사자동차수수료 | BIGDECIMAL | 20 |
| 지사소계 | BIGDECIMAL | 20 |
| 지점공제율 | BIGDECIMAL | 20 |
| 지점공제액 | BIGDECIMAL | 20 |
| 지점기본공제액 | BIGDECIMAL | 20 |
| 지점공제소계 | BIGDECIMAL | 20 |
| 지점지급액 | BIGDECIMAL | 20 |
| 기타경비1 | BIGDECIMAL | 20 |
| 추가경비1 | FLOAT | 256 |
| 세후금액 | BIGDECIMAL | 20 |
| 기타경비2 | BIGDECIMAL | 20 |
| 추가경비2 | FLOAT | 256 |
| 임차 | BIGDECIMAL | 20 |
| 비고 | STRING | 500 |
| 최종지급수수료 | BIGDECIMAL | 20 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 23 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 23 |

### `ds_tab04` (21 cols)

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

### `ds_tab05` (21 cols)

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

### `ds_upload` (4 cols)

| Column | Type | Size |
|---|---|---|
| 지점명 | STRING | 256 |
| 거래일시 | STRING | 256 |
| 출금액 | STRING | 256 |
| 거래내용 | STRING | 256 |

## UI Components

### Labels (23)
- `stc_35`: 10
- `stc_23`: 5
- `sta_riceiveDT`: 업적년월
- `stc_10`: 15
- `stc_18`: 20
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_04`: 15
- `stc_05`: 5
- `stc_40`: 15
- `stc_02`: 3
- `Static01`: %
- `stc_01`: 15
- `sta_riceiveDT01`: 지점공제율
- `stc_00`: 15
- `Static00`: %
- `stc_03`: 15
- `sta_riceiveDT00`: 지사지급율
- `sta_riceiveDT00`: 지사지급율
- `Static00`: %
- `sta_riceiveDT01`: 지점지급율
- `Static01`: %
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (4)
- **Edit** (4): Edit01, Edit00, Edit00, Edit01

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 거래일시 | 거래일시 |  |
| 2 | 출금액 | 출금액 |  |
| 3 | 거래내용 | 거래내용 |  |
|  | 지점명 | 지점명 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 |  | 업적년월 |  |
| 1 | 업적년월 | 업적년월 |  |
| 1 |  | 업적년월 |  |
| 1 | 업적년월 | 업적년월 |  |
| 1 |  | 업적년월 |  |
| 1 |  | 업적년월 |  |
| 1 | 업적년월 | 업적년월 |  |
| 2 |  | 점포명 |  |
| 2 | 점포명 | 점포명 |  |
| 2 |  | 점포명 |  |
| 2 | 점포명 | 점포명 |  |
| 2 |  | 점포명 |  |
| 2 |  | 점포명 |  |
| 2 | 점포명 | 점포명 |  |
| 3 | ① | 본사수령액 |  |
| 3 | 수수료정산액 | 본사수령액 |  |
| 3 | ① | 본사수령액 |  |
| 3 | 시책총금액 | 본사수령액 |  |
| 3 | 수 입 | 본사수령액 |  |
| 3 | ① | 본사수령액 |  |
| 3 | 본사수령액 | 본사수령액 |  |
| 4 | ②=①*지급율 | 지점지급액 |  |
| 4 | 지사수령수수료 | 지점지급액 |  |
| 4 | ② | 지점지급액 |  |
| 4 | 지사시상 | 지점지급액 |  |
| 4 | ② | 지점지급액 |  |
| 4 | 지점지급액 | 지점지급액 |  |
| 5 | ③ | 수수료지점공제액 |  |
| 5 | 지사자동차수수료 | 수수료지점공제액 |  |
| 5 | ③=②*지사지급율 | 수수료지점공제액 |  |
| 5 | 지사수령액 | 수수료지점공제액 |  |
| 5 | ③ | 수수료지점공제액 |  |
| 5 | 수수료지점공제액 | 수수료지점공제액 |  |
| 6 | ④=②+③ | 시책차익 |  |
| 6 | 지사소계 | 시책차익 |  |
| 6 | ④ | 시책차익 |  |
| 6 | 지점지급율 | 시책차익 |  |
| 6 | ④ | 시책차익 |  |
| 6 | 시책차익 | 시책차익 |  |
| 7 | ⑤ | 수입총액 |  |
| 7 | 지점공제율 | 수입총액 |  |
| 7 | ⑤=③*④ | 수입총액 |  |
| 7 | 지점수령액 | 수입총액 |  |
| 7 | ⑤=②+③+④ | 수입총액 |  |
| 7 | 수입총액 | 수입총액 |  |
| 8 | ⑥=④*⑤ | fp수수료 |  |
| 8 | 지점공제액 | fp수수료 |  |
| 8 | ⑥ | fp수수료 |  |
| 8 | 지역시상 | fp수수료 |  |
| 8 | 지 출 | fp수수료 |  |
| 8 | ⑥ | fp수수료 |  |
| 8 | fp수수료 | fp수수료 |  |
| 9 | ⑦ | fp시책수수료 |  |
| 9 | 기본공제액 | fp시책수수료 |  |
| 9 | ⑦ | fp시책수수료 |  |
| 9 | fp시상 | fp시책수수료 |  |
| 9 | ⑦ | fp시책수수료 |  |
| 9 | fp시책수수료 | fp시책수수료 |  |
| 10 | ⑧=⑥+⑦ | fp자동차 |  |
| 10 | 지점공제소계 | fp자동차 |  |
| 10 | ⑧=⑤+⑥+⑦ | fp자동차 |  |
| 10 | 지점지급총액 | fp자동차 |  |
| 10 | ⑧ | fp자동차 |  |
| 10 | fp자동차 | fp자동차 |  |
| 11 | ⑨=④-⑦ | 기타경비1 |  |
| 11 | 지점지급액 | 기타경비1 |  |
| 11 | ⑨ | 기타경비1 |  |
| 11 | 기지급(수기) | 기타경비1 |  |
| 11 | ⑨ | 기타경비1 |  |
| 11 | 지점경비1(수기) | 기타경비1 |  |
| 12 | ⑩ | 지급총계 |  |
| 12 | 기타경비1 | 지급총계 |  |
| 12 | ⑩=⑧-⑨ | 지급총계 |  |
| 12 | 최종지급액(세전) | 지급총계 |  |
| 12 | ⑩=⑥+⑦+⑧+⑨ | 지급총계 |  |
| 12 | 지급총계 | 지급총계 |  |
| 13 | ⑪ | 지점1차수익 |  |
| 13 | 추가경비1 | 지점1차수익 |  |
| 13 | 비고 | 지점1차수익 |  |
| 13 | 손 익 | 지점1차수익 |  |
| 13 | ⑪=⑤-⑩ | 지점1차수익 |  |
| 13 | 지점1차수익 | 지점1차수익 |  |
| 14 | ⑫=⑨-⑩-⑪ | 세후지급액 |  |
| 14 | 세후금액 | 세후지급액 |  |
| 14 | ⑫(수수료의세후) | 세후지급액 |  |
| 14 | 세후지급액 | 세후지급액 |  |
| 15 | ⑬ | 기타경비2 |  |
| 15 | 기타경비2 | 기타경비2 |  |
| 15 | ⑬ | 기타경비2 |  |
| 15 | 지점경비2(수기) | 기타경비2 |  |
| 16 | ⑭ | 최종수익 |  |
| 16 | 추가경비2 | 최종수익 |  |
| 16 | ⑭=⑫-⑬ | 최종수익 |  |
| 16 | 최종수익 | 최종수익 |  |
| 17 | ⑮=⑫-⑬-⑭ | 비고 |  |
| 17 | 최종지급수수료 | 비고 |  |
| 17 |  | 비고 |  |
| 17 | 비고 | 비고 |  |
| 18 | 임차(참고용) | 임차 |  |
| 19 | 비고 | 비고 |  |
|  | No |  |  |
|  | No |  |  |
|  |  |  |  |
|  |  |  |  |
|  | No |  |  |

### Buttons (14)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `Button00`: **1. 수수료 집계** → `Tab00_tabpage1_Button00_onclick`
- `btn_03`: **시책 집계** → `btn_03_onclick`
- `btn_03`: **손익 집계** → `Tab00_tabpage3_btn_03_onclick`
- `btn_04`: **기타경비2 업로드**
- `btn_05`: **경비계좌업로드양식** → `Tab00_tabpage3_btn_05_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[required]** `Base.isEmpty(insuType)` → 일괄처리할 보험상태를 선택하지않았습니다.
- **[required]** `Base.isEmpty(aData[1].code)` → 지사를 선택하세요 !
- **[required]** `Base.isEmpty(insuType) && sCK == "1"` → 일괄처리할 보험상태를 먼저 선택하세요!
