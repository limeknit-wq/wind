# Pay\PayJisaDetail_02F.xfdl

## API Calls (1)

**1. line 70** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: objDs.name+"=ds_output"

## DTOs (Datasets)

### `ds_incmCmsnCN` (35 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 15 |
| 사원명 | STRING | 40 |
| 직책명 | STRING | 100 |
| 보험사명 | STRING | 40 |
| 증권번호 | STRING | 50 |
| 상품명 | STRING | 100 |
| 상품보종 | STRING | 20 |
| 계약일자 | STRING | 10 |
| 계약자 | STRING | 50 |
| 납입방법 | STRING | 20 |
| 납입회차 | INT | 11 |
| 최종납입월도 | STRING | 10 |
| 최종납입일자 | STRING | 10 |
| 계약상태 | STRING | 20 |
| 계약상세상태 | STRING | 20 |
| 납입보험료 | BIGDECIMAL | 20 |
| 환산보험료 | BIGDECIMAL | 20 |
| 정산환산 | BIGDECIMAL | 20 |
| 초회수수료 | BIGDECIMAL | 20 |
| 유지수수료 | BIGDECIMAL | 20 |
| 환수수수료 | BIGDECIMAL | 20 |
| 부활수수료 | BIGDECIMAL | 20 |
| 본부장수수료 | BIGDECIMAL | 20 |
| 지점장수수료 | BIGDECIMAL | 20 |
| 팀장수수료 | BIGDECIMAL | 20 |
| 본부장환수수수료 | BIGDECIMAL | 20 |
| 지점장환수수수료 | BIGDECIMAL | 20 |
| 팀장환수수수료 | BIGDECIMAL | 20 |
| 본부장부활수수료 | BIGDECIMAL | 20 |
| 지점장부활수수료 | BIGDECIMAL | 20 |
| 팀장부활수수료 | BIGDECIMAL | 20 |
| 수수료합계 | BIGDECIMAL | 29 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업무구분 | STRING | 255 |
| 업적년월 | STRING | 10 |
| 사업단코드 | STRING | 255 |
| 상품구분 | STRING | 20 |

### `ds_pymntCmsnRow` (35 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 15 |
| 사원명 | STRING | 40 |
| 직책명 | STRING | 100 |
| 보험사명 | STRING | 40 |
| 증권번호 | STRING | 50 |
| 상품명 | STRING | 100 |
| 상품보종 | STRING | 20 |
| 계약일자 | STRING | 10 |
| 계약자 | STRING | 50 |
| 납입방법 | STRING | 20 |
| 납입회차 | INT | 11 |
| 최종납입월도 | STRING | 10 |
| 최종납입일자 | STRING | 10 |
| 계약상태 | STRING | 20 |
| 계약상세상태 | STRING | 20 |
| 납입보험료 | BIGDECIMAL | 20 |
| 환산보험료 | BIGDECIMAL | 20 |
| 정산환산 | BIGDECIMAL | 20 |
| 초회수수료 | BIGDECIMAL | 20 |
| 유지수수료 | BIGDECIMAL | 20 |
| 환수수수료 | BIGDECIMAL | 20 |
| 부활수수료 | BIGDECIMAL | 20 |
| 본부장수수료 | BIGDECIMAL | 20 |
| 지점장수수료 | BIGDECIMAL | 20 |
| 팀장수수료 | BIGDECIMAL | 20 |
| 본부장환수수수료 | BIGDECIMAL | 20 |
| 지점장환수수수료 | BIGDECIMAL | 20 |
| 팀장환수수수료 | BIGDECIMAL | 20 |
| 본부장부활수수료 | BIGDECIMAL | 20 |
| 지점장부활수수료 | BIGDECIMAL | 20 |
| 팀장부활수수료 | BIGDECIMAL | 20 |
| 수수료합계 | BIGDECIMAL | 29 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (11)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority`: 업적년월
- `stc_01`: 15
- `stc_02`: 15
- `sta_cdAuthority00`: 구분
- `stc_01`: 15
- `stc_15`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (1)
- **Radio** (1): rdo_Gbn

### Combo/Radio Options
- **rdo_Gbn** (Radio): 증번=증번 | 상세=상세

### Grid Columns

**`exGrid00` (format=`증번`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 직책명 | 직책명 |  |
| 3 | 보험사명 | 보험사명 |  |
| 4 | 증권번호 | 증권번호 |  |
| 5 | 상품명 | 상품명 |  |
| 6 | 상품보종 | 상품보종 |  |
| 7 | 계약일자 | 계약일자 |  |
| 8 | 계약자 | 계약자 |  |
| 9 | 납입방법 | 납입방법 |  |
| 10 | 납입
 회차 | 납입회차 |  |
| 11 | 최종납입월도 | 최종납입월도 | yyyy-MM |
| 12 | 최종납입일자 | 최종납입일자 |  |
| 13 | 계약상태 | 계약상태 |  |
| 14 | 계약상세상태 | 계약상세상태 |  |
| 15 | 납입보험료 | 납입보험료 |  |
| 16 | 환산보험료 | 환산보험료 |  |
| 17 | 정산환산 | 정산환산 |  |
| 18 | 모집수수료 | 초회수수료 |  |
| 19 | 계약관리수수료 | 유지수수료 |  |
| 20 | 환수수수료 | 환수수수료 |  |
| 21 | 부활수수료 | 부활수수료 |  |
| 22 | 본부장수수료 | 본부장수수료 |  |
| 23 | 지점장수수료 | 지점장수수료 |  |
| 24 | 팀장수수료 | 팀장수수료 |  |
| 25 | 본부장
 환수수수료 | 본부장환수수수료 |  |
| 26 | 지점장
 환수수수료 | 지점장환수수수료 |  |
| 27 | 팀장
 환수수수료 | 팀장환수수수료 |  |
| 28 | 본부장
 부활수수료 | 본부장부활수수료 |  |
| 29 | 지점장
 부활수수료 | 지점장부활수수료 |  |
| 30 | 팀장
 부활수수료 | 팀장부활수수료 |  |
| 31 | 수수료합계 | 수수료합계 |  |
| 32 | 본부명 | 본부명 |  |
| 33 | 지점명 | 지점명 |  |
| 34 | 센터(팀)명 | 센터명 |  |
|  | 사원코드 | 사원코드 |  |

**`exGrid00` (format=`상세`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지급사원명 | 지급사원명 |  |
| 2 | 직책명 | 직책명 |  |
| 3 | 보험사명 | 보험사명 |  |
| 4 | 증권번호 | 증권번호 |  |
| 5 | 상품명 | 상품명 |  |
| 6 | 납입보험료 | 납입보험료 |  |
| 7 | 환산보험료 | 환산보험료 |  |
| 8 | 계약일자 | 계약일자 |  |
| 9 | 수수료명 | 수수료명 |  |
| 10 | 지급액 | 지급액 |  |
| 11 | 사업단 | 사업단 |  |
| 12 | 본부명 | 본부명 |  |
| 13 | 지점명 | 지점명 |  |
| 14 | 센터명 | 센터명 |  |
|  | 지급사원코드 | 지급사원코드 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 직책명 | 직책명 |  |
| 3 | 보험사명 | 보험사명 |  |
| 4 | 증권번호 | 증권번호 |  |
| 5 | 상품명 | 상품명 |  |
| 6 | 상품보종 | 상품보종 |  |
| 7 | 계약일자 | 계약일자 |  |
| 8 | 계약자 | 계약자 |  |
| 9 | 납입방법 | 납입방법 |  |
| 10 | 납입
 회차 | 납입회차 |  |
| 11 | 최종납입월도 | 최종납입월도 | yyyy-MM |
| 12 | 최종납입일자 | 최종납입일자 |  |
| 13 | 계약상태 | 계약상태 |  |
| 14 | 계약상세상태 | 계약상세상태 |  |
| 15 | 납입보험료 | 납입보험료 |  |
| 16 | 환산보험료 | 환산보험료 |  |
| 17 | 정산환산 | 정산환산 |  |
| 18 | 모집수수료 | 초회수수료 |  |
| 19 | 계약관리수수료 | 유지수수료 |  |
| 20 | 환수수수료 | 환수수수료 |  |
| 21 | 부활수수료 | 부활수수료 |  |
| 22 | 본부장수수료 | 본부장수수료 |  |
| 23 | 지점장수수료 | 지점장수수료 |  |
| 24 | 팀장수수료 | 팀장수수료 |  |
| 25 | 본부장
 환수수수료 | 본부장환수수수료 |  |
| 26 | 지점장
 환수수수료 | 지점장환수수수료 |  |
| 27 | 팀장
 환수수수료 | 팀장환수수수료 |  |
| 28 | 본부장
 부활수수료 | 본부장부활수수료 |  |
| 29 | 지점장
 부활수수료 | 지점장부활수수료 |  |
| 30 | 팀장
 부활수수료 | 팀장부활수수료 |  |
| 31 | 수수료합계 | 수수료합계 |  |
| 32 | 본부명 | 본부명 |  |
| 33 | 지점명 | 지점명 |  |
| 34 | 센터명 | 센터명 |  |
|  | 사원코드 | 사원코드 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
