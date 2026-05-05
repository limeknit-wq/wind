# Risk\LargeAmountPayList.xfdl

## API Calls (1)

**1. line 82** — callback: ``
- args: `"점포코드="+sDeptCd+" 시작일자="+sDateS+" 종료일자="+sDateE+" 시작회차="+sCountS+" 종료회차="+sCountE`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 10 |

### `ds_list` (39 cols)

| Column | Type | Size |
|---|---|---|
| 모집_본부명 | STRING | 50 |
| 모집_지사명 | STRING | 50 |
| 모집_지점명 | STRING | 50 |
| 모집인사원코드 | STRING | 10 |
| 모집인사원명 | STRING | 30 |
| 모집_직책 | STRING | 10 |
| FP_본부명 | STRING | 50 |
| FP_지사명 | STRING | 50 |
| FP_지점명 | STRING | 50 |
| FP_사원코드 | STRING | 10 |
| FP_사원명 | STRING | 30 |
| FP_업적년월 | STRING | 6 |
| FP_지급일자 | STRING | 8 |
| FP_수수료 | BIGDECIMAL | 20 |
| 특별위촉여부 | STRING | 10 |
| 보험사명 | STRING | 30 |
| 증권번호 | STRING | 20 |
| 계약자명 | STRING | 30 |
| 계약일자 | STRING | 8 |
| 최종납입월도 | STRING | 8 |
| 최종납입회차 | STRING | 20 |
| 도래회차 | INT | 6 |
| 납입주기 | STRING | 10 |
| 수금방법 | STRING | 20 |
| 계약상태 | STRING | 50 |
| 원보험료 | BIGDECIMAL | 20 |
| 월납P | BIGDECIMAL | 20 |
| 총환산P | BIGDECIMAL | 20 |
| 점유율 | BIGDECIMAL | 20 |
| 주피보험자 | STRING | 50 |
| 상품명 | STRING | 100 |
| 보종코드 | STRING | 10 |
| 접수상태 | STRING | 10 |
| 고액계약 | STRING | 50 |
| 다건계약 | STRING | 50 |
| 수금_지점명 | STRING | 50 |
| 수금사원코드 | STRING | 10 |
| 수금_사원명 | STRING | 30 |
| 수금_직책 | STRING | 10 |

## UI Components

### Labels (19)
- `stc_09`: 20
- `stc_35`: 10
- `sta_date`: 보험사
- `stc_03`: 15
- `stc_06`: 10
- `stc_04`: 5
- `stc_07`: 20
- `sta_dept`: 조직
- `stc_00`: 15
- `stc_01`: 15
- `stc_05`: 15
- `sta_date01`: 계약일자
- `stc_08`: 15
- `stc_02`: 15
- `sta_date00`: 연체
- `sta_date02`: ~
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3

### Input Controls (3)
- **Edit** (2): edt_S, edt_E
- **Combo** (1): cbo_insure

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 모집인 | 모집_본부명 |  |
| 1 | 본부 | 모집_본부명 |  |
| 2 | 지사 | 모집_지사명 |  |
| 3 | 지점 | 모집_지점명 |  |
| 4 | 사번 | 모집인사원코드 |  |
| 5 | 성명 | 모집인사원명 |  |
| 6 | 직책 | 모집_직책 |  |
| 7 | 특별위촉 | 특별위촉여부 |  |
| 8 | 수수료 수령인 | FP_본부명 |  |
| 8 | 본부 | FP_본부명 |  |
| 9 | 지사 | FP_지사명 |  |
| 10 | 지점 | FP_지점명 |  |
| 11 | 사번 | FP_사원코드 |  |
| 12 | 성명 | FP_사원명 |  |
| 13 | 업적년월 | FP_업적년월 | ####-## |
| 14 | 지급년월 | FP_지급일자 | ####-## |
| 15 | 지급액 | FP_수수료 |  |
| 16 | 접수상태 | 접수상태 |  |
| 17 | 계약상태 | 계약상태 |  |
| 18 | 고액계약 | 고액계약 |  |
| 19 | 다건계약 | 다건계약 |  |
| 20 | 보험사 | 보험사명 |  |
| 21 | 증권번호 | 증권번호 |  |
| 22 | 계약자 | 계약자명 |  |
| 23 | 계약일자 | 계약일자 |  |
| 24 | 최종월도 | 최종납입월도 | ####-## |
| 25 | 납입회차 | 최종납입회차 |  |
| 26 | 도래회차 | 도래회차 |  |
| 27 | 납입방법 | 납입주기 |  |
| 28 | 보험료 | 원보험료 |  |
| 29 | 월납환산P | 월납P |  |
| 30 | 환산(수정)P | 총환산P |  |
| 31 |    점유율   (성적/월납) | 점유율 |  |
| 32 | 상품명 | 상품명 |  |
| 33 | 수금방법 | 수금방법 |  |
| 34 | 수금인 | 수금_지점명 |  |
| 34 | 지점 | 수금_지점명 |  |
| 35 | 사번 | 수금사원코드 |  |
| 36 | 성명 | 수금_사원명 |  |
| 37 | 직책 | 수금_직책 |  |
|  | No |  |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
