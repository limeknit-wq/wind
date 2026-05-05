# Insaorg\InsurePerformanceBond.xfdl

## API Calls (2)

**1. line 125** — callback: `fn_afterSearch`
- args: `"TABINDEX="+TabGbn`
- inDatasets: ds_input=ds_input

**2. line 206** — callback: `fn_afterSave`
- args: `"TABINDEX="+TabGbn`

## DTOs (Datasets)

### `ds_gbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 1 |
| 코드명 | STRING | 2 |

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 10 |
| 년도 | STRING | 4 |
| 상태 | STRING | 10 |

### `ds_tab00` (10 cols)

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 1 |
| 보험사코드 | STRING | 10 |
| 예금질권_합계 | BIGDECIMAL | 20 |
| 보증대체_납입보험료 | STRING | 256 |
| 콘도질권 | STRING | 256 |
| 영업보증_가입금액 | BIGDECIMAL | 20 |
| 영업보증_보험료 | BIGDECIMAL | 20 |
| 이행보증_가입금액 | BIGDECIMAL | 20 |
| 이행보증_보험료 | BIGDECIMAL | 20 |
| 총입보금 | BIGDECIMAL | 20 |

### `ds_tab01` (16 cols)

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 1 |
| 보험사코드 | STRING | 10 |
| 영업보증_시작일 | STRING | 8 |
| 영업보증_종료일 | STRING | 8 |
| 영업보증_만기여부 | STRING | 1 |
| 영업보증_가입금액 | BIGDECIMAL | 20 |
| 영업보증_갱신일 | STRING | 8 |
| 영업보증_보험료 | BIGDECIMAL | 20 |
| 이행보증_시작일 | STRING | 8 |
| 이행보증_종료일 | STRING | 8 |
| 이행보증_만기여부 | STRING | 1 |
| 이행보증_가입금액 | BIGDECIMAL | 20 |
| 이행보증_갱신일 | STRING | 8 |
| 이행보증_보험료 | BIGDECIMAL | 20 |
| 이행보증_상태 | STRING | 20 |
| 비고 | STRING | 1000 |

### `ds_tab02` (10 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 10 |
| 은행코드 | STRING | 10 |
| 질권완료일 | STRING | 8 |
| 일련번호 | INT | 11 |
| 계좌번호 | STRING | 20 |
| 통장만기일 | STRING | 8 |
| 상태 | STRING | 10 |
| 금액 | BIGDECIMAL | 20 |
| 비고 | STRING | 1000 |
| 만기여부 | STRING | 1 |

### `ds_tab03` (16 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 10 |
| 상품명 | STRING | 100 |
| 증권번호 | STRING | 50 |
| 가입일자 | STRING | 8 |
| 보험료 | BIGDECIMAL | 20 |
| 실납입보험료 | BIGDECIMAL | 20 |
| 납입횟수 | INT | 11 |
| 최종월도 | STRING | 6 |
| 납입방법 | STRING | 20 |
| 상태 | STRING | 20 |
| 최종납입보험료 | BIGDECIMAL | 20 |
| 예상해약환급금 | BIGDECIMAL | 20 |
| 예상해약환급율 | BIGDECIMAL | 7 |
| 만기일 | STRING | 8 |
| 비고 | STRING | 1000 |
| 만기여부 | STRING | 1 |

### `ds_tab04` (13 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | INT | 11 |
| 콘도명 | STRING | 50 |
| 회원번호 | STRING | 15 |
| 지역 | STRING | 8 |
| 면적 | STRING | 15 |
| 계약일자 | STRING | 8 |
| 만기일자 | STRING | 8 |
| 입회보증금 | BIGDECIMAL | 20 |
| 시설관리유지료 | BIGDECIMAL | 20 |
| 질권자_보험사코드 | STRING | 10 |
| 질권설정액 | BIGDECIMAL | 20 |
| 비고 | STRING | 1000 |
| 만기여부 | STRING | 1 |

## UI Components

### Labels (14)
- `stc_40`: 15
- `stc_09`: 20
- `stc_35`: 10
- `sta_date`: 년월
- `stc_03`: 15
- `stc_04`: 10
- `stc_02`: 15
- `sta_insure`: 보험사
- `stc_08`: 15
- `stc_00`: 15
- `sta_state`: 상태
- `stc_01`: 15
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (2)
- **Combo** (2): cbo_insure, cbo_state

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사 | 회원번호 |  |
| 1 | 보험사 | 회원번호 |  |
| 1 | 금액 | 회원번호 |  |
| 1 | 상품명 | 회원번호 |  |
| 1 | 회원번호 | 회원번호 |  |
| 2 | 예금질권 | 지역 |  |
| 2 | (법정) 영업보증 | 지역 |  |
| 2 | 계약시작일 | 지역 |  |
| 2 | 은행 | 지역 |  |
| 2 | 증권번호 | 지역 |  |
| 2 | 지역 | 지역 |  |
| 3 |  보증대체 납입보험료 | 면적 |  |
| 3 | 계약종료일 | 면적 |  |
| 3 | 계좌번호 | 면적 |  |
| 3 | 가입일자 | 면적 |  |
| 3 | 면적 | 면적 |  |
| 4 | 부동산설정 | 계약일자 |  |
| 4 | 가입금액 | 계약일자 |  |
| 4 | 질권완료일 | 계약일자 |  |
| 4 | 보험료 | 계약일자 |  |
| 4 | 계약일자 | 계약일자 |  |
| 5 | 법정영업보증보험 | 만기일자 |  |
| 5 | 가입금액 | 만기일자 |  |
| 5 | 최종갱신일 | 만기일자 |  |
| 5 | 통장만기일 | 만기일자 |  |
| 5 | 실납입보험료 | 만기일자 |  |
| 5 | 만기일자 | 만기일자 |  |
| 6 | 보험료 | 입회보증금 |  |
| 6 | 보험료 | 입회보증금 |  |
| 6 | 상태 | 입회보증금 |  |
| 6 | 납입횟수 | 입회보증금 |  |
| 6 | 입회보증금 | 입회보증금 |  |
| 7 | 선지급이행보증보험 | 시설관리유지료 |  |
| 7 | 가입금액 | 시설관리유지료 |  |
| 7 | (선지급) 이행보증보험 | 시설관리유지료 |  |
| 7 | 계약시작일 | 시설관리유지료 |  |
| 7 | 비고 | 시설관리유지료 |  |
| 7 | 최종월도 | 시설관리유지료 |  |
| 7 | 시설관리유지료 | 시설관리유지료 |  |
| 8 | 보험료 | 질권자_보험사코드 |  |
| 8 | 계약종료일 | 질권자_보험사코드 |  |
| 8 | 납입방법 | 질권자_보험사코드 |  |
| 8 | 질권내역 | 질권자_보험사코드 |  |
| 8 | 질권자 | 질권자_보험사코드 |  |
| 9 | 총입보금 | 질권설정액 |  |
| 9 | 가입금액 | 질권설정액 |  |
| 9 | 상태 | 질권설정액 |  |
| 9 | 설정액 | 질권설정액 |  |
| 10 | 최종갱신일 | 비고 |  |
| 10 | 최종납입보험료 | 비고 |  |
| 10 | 비고 | 비고 |  |
| 11 | 보험료 | 예상해약환급금 |  |
| 11 | 예상해약환급금 | 예상해약환급금 |  |
| 12 | 상태 | 예상해약환급율 | 0.00 |
| 12 | 예상해약환급율 | 예상해약환급율 | 0.00 |
| 13 | 비고 | 만기일 |  |
| 13 | 만기일 | 만기일 |  |
| 14 | 비고 | 비고 |  |
|  | 구분 | 콘도명 |  |
|  | 구분 | 콘도명 |  |
|  | 보험사 | 콘도명 |  |
|  | 보험사 | 콘도명 |  |
|  | 콘도현황 | 콘도명 |  |
|  | 콘도명 | 콘도명 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[business]** `dsGbn==true` → 수정중 탭 이동 불가
