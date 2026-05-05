# Pay\PayPB1Give.xfdl

## API Calls (1)

**1. line 98** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_code` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 10 |
| 코드명 | STRING | 50 |

### `ds_input` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시작지급년월 | STRING | 6 |
| 종료지급년월 | STRING | 6 |
| 조회구분 | STRING | 50 |
| 점포코드 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 보험사코드 | STRING | 10 |
| 구분 | STRING | 10 |
| 상이자료조회 | STRING | 1 |
| 작업자 | STRING | 10 |

### `ds_list` (36 cols)

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 6 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 보험사코드 | STRING | 10 |
| 수수료코드 | STRING | 10 |
| 수수료명 | STRING | 50 |
| 직책코드 | STRING | 10 |
| 직책명 | STRING | 50 |
| 직급코드 | STRING | 10 |
| 직급명 | STRING | 50 |
| 지급액 | BIGDECIMAL | 256 |
| 총지급율 | STRING | 10 |
| 지급율 | STRING | 10 |
| 유지가감율 | STRING | 10 |
| 익월환수성적 | FLOAT | 10 |
| 자격정지자 | STRING | 1 |
| 증액불가자 | STRING | 1 |
| IQA25유지율 | FLOAT | 10 |
| NMC | BIGDECIMAL | 256 |
| 위촉일자 | STRING | 10 |
| 해촉일자 | STRING | 10 |
| 위촉차월수 | INT | 10 |
| 해촉차월수 | INT | 10 |
| 구분 | STRING | 50 |
| 본부코드 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지사코드 | STRING | 10 |
| 지사명 | STRING | 50 |
| 지점코드 | STRING | 10 |
| 지점명 | STRING | 50 |
| 팀코드 | STRING | 10 |
| 팀명 | STRING | 50 |
| 적립액 | BIGDECIMAL | 256 |
| 분급적립액 | BIGDECIMAL | 256 |
| RISk적립액 | BIGDECIMAL | 256 |
| 기지급총액 | BIGDECIMAL | 256 |

## UI Components

### Labels (18)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 지급년월
- `sta_sw`: 사원
- `stc_04`: 15
- `stc_05`: 15
- `stc_01`: 15
- `sta_dept`: 조직
- `sta_cdAuthority01`: 지급구분
- `stc_06`: 15
- `stc_02`: 15
- `stc_40`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_05`: 15

### Input Controls (4)
- **Edit** (2): edt_sw_cd, edt_sw_nm
- **Combo** (1): cbo_JigubGbn
- **CheckBox** (1): chk_jeGbn

### UI ↔ Dataset Bindings (3)
- `div_search.edt_sw_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_sw_nm.value` ↔ `ds_input.사원명`
- `chk_jeGbn.value` ↔ `ds_input.재직여부`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 본부명 |  |
| 2 | 지점명 | 지점명 |  |
| 3 | 팀명 | 팀명 |  |
| 4 | 사원코드 | 사원코드 |  |
| 5 | 사원명 | 사원명 |  |
| 6 | 직책 | 직책명 |  |
| 7 | 위촉일 | 위촉일자 |  |
| 8 | 위촉
 차월 | 위촉차월수 |  |
| 9 | 해촉일 | 해촉일자 |  |
| 10 | 자격
 정지 | 자격정지자 |  |
| 11 | 증액
 불가 | 증액불가자 |  |
| 12 | 구분 | 구분 |  |
| 13 | 25IQA
 유지율 | IQA25유지율 |  |
| 14 | 지급율 | 지급율 |  |
| 15 | 유지
 가감율 | 유지가감율 |  |
| 16 | 총
 지급율 | 총지급율 |  |
| 17 | NMC | NMC |  |
| 18 | 익월
 환수성적 | 익월환수성적 |  |
| 19 | 지급액 | 지급액 |  |
| 20 | 증액불가
 적립액 | 적립액 |  |
| 21 | 분급
 적립액 | 분급적립액 |  |
| 22 | RISK
 적립액 | RISk적립액 |  |
| 23 | 기지급
 총액 | 기지급총액 |  |
|  | 지급년월 | 지급년월 |  |

### Buttons (7)
- `btn_initSw`: **..** → `div_search_btn_initSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
