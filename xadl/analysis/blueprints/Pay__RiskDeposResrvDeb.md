# Pay\RiskDeposResrvDeb.xfdl

## API Calls (1)

**1. line 54** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 예치시작월 | STRING | 6 |
| 예치회차 | INT | 4 |
| 사원코드 | STRING | 15 |

### `ds_list` (96 cols)

| Column | Type | Size |
|---|---|---|
| 당월 | STRING | 12 |
| 전월 | STRING | 12 |
| 전월_예치_예치액 | BIGDECIMAL | 40 |
| 전월_예치_누적예치액 | BIGDECIMAL | 40 |
| 전월_예치_이자액 | BIGDECIMAL | 40 |
| 전월_예치_이자누계 | BIGDECIMAL | 40 |
| 전월_예치_계 | BIGDECIMAL | 40 |
| 전월_반환_예치반환액 | BIGDECIMAL | 40 |
| 전월_반환_예치과세 | BIGDECIMAL | 40 |
| 전월_반환_실반환액 | BIGDECIMAL | 40 |
| 전월_반환_이자반환액 | BIGDECIMAL | 40 |
| 전월_반환_이자과세 | BIGDECIMAL | 40 |
| 전월_반환_실이자액 | BIGDECIMAL | 40 |
| 전월_반환_총세후수령액 | BIGDECIMAL | 40 |
| 전월_계_누적예치액 | BIGDECIMAL | 40 |
| 전월_계_누적이자액 | BIGDECIMAL | 40 |
| 전월_계_위험준비예치금잔액 | BIGDECIMAL | 40 |
| 당월_예치_예치액 | BIGDECIMAL | 40 |
| 당월_예치_누적예치액 | BIGDECIMAL | 40 |
| 당월_예치_이자액 | BIGDECIMAL | 40 |
| 당월_예치_이자누계 | BIGDECIMAL | 40 |
| 당월_예치_계 | BIGDECIMAL | 40 |
| 당월_반환_예치반환액 | BIGDECIMAL | 40 |
| 당월_반환_예치과세 | BIGDECIMAL | 40 |
| 당월_반환_실반환액 | BIGDECIMAL | 40 |
| 당월_반환_이자반환액 | BIGDECIMAL | 40 |
| 당월_반환_이자과세 | BIGDECIMAL | 40 |
| 당월_반환_실이자액 | BIGDECIMAL | 40 |
| 당월_반환_총세후수령액 | BIGDECIMAL | 40 |
| 당월_계_누적예치액 | BIGDECIMAL | 40 |
| 당월_계_누적이자액 | BIGDECIMAL | 40 |
| 당월_계_위험준비예치금잔액 | BIGDECIMAL | 40 |
| 당월 | STRING | 12 |
| 전월 | STRING | 12 |
| 전월_예치_예치액 | BIGDECIMAL | 40 |
| 전월_예치_누적예치액 | BIGDECIMAL | 40 |
| 전월_예치_이자액 | BIGDECIMAL | 40 |
| 전월_예치_이자누계 | BIGDECIMAL | 40 |
| 전월_예치_계 | BIGDECIMAL | 40 |
| 전월_반환_예치반환액 | BIGDECIMAL | 40 |
| 전월_반환_예치과세 | BIGDECIMAL | 40 |
| 전월_반환_실반환액 | BIGDECIMAL | 40 |
| 전월_반환_이자반환액 | BIGDECIMAL | 40 |
| 전월_반환_이자과세 | BIGDECIMAL | 40 |
| 전월_반환_실이자액 | BIGDECIMAL | 40 |
| 전월_반환_총세후수령액 | BIGDECIMAL | 40 |
| 전월_계_누적예치액 | BIGDECIMAL | 40 |
| 전월_계_누적이자액 | BIGDECIMAL | 40 |
| 전월_계_위험준비예치금잔액 | BIGDECIMAL | 40 |
| 당월_예치_예치액 | BIGDECIMAL | 40 |
| 당월_예치_누적예치액 | BIGDECIMAL | 40 |
| 당월_예치_이자액 | BIGDECIMAL | 40 |
| 당월_예치_이자누계 | BIGDECIMAL | 40 |
| 당월_예치_계 | BIGDECIMAL | 40 |
| 당월_반환_예치반환액 | BIGDECIMAL | 40 |
| 당월_반환_예치과세 | BIGDECIMAL | 40 |
| 당월_반환_실반환액 | BIGDECIMAL | 40 |
| 당월_반환_이자반환액 | BIGDECIMAL | 40 |
| 당월_반환_이자과세 | BIGDECIMAL | 40 |
| 당월_반환_실이자액 | BIGDECIMAL | 40 |
| 당월_반환_총세후수령액 | BIGDECIMAL | 40 |
| 당월_계_누적예치액 | BIGDECIMAL | 40 |
| 당월_계_누적이자액 | BIGDECIMAL | 40 |
| 당월_계_위험준비예치금잔액 | BIGDECIMAL | 40 |
| 당월 | STRING | 12 |
| 전월 | STRING | 12 |
| 전월_예치_예치액 | BIGDECIMAL | 40 |
| 전월_예치_누적예치액 | BIGDECIMAL | 40 |
| 전월_예치_이자액 | BIGDECIMAL | 40 |
| 전월_예치_이자누계 | BIGDECIMAL | 40 |
| 전월_예치_계 | BIGDECIMAL | 40 |
| 전월_반환_예치반환액 | BIGDECIMAL | 40 |
| 전월_반환_예치과세 | BIGDECIMAL | 40 |
| 전월_반환_실반환액 | BIGDECIMAL | 40 |
| 전월_반환_이자반환액 | BIGDECIMAL | 40 |
| 전월_반환_이자과세 | BIGDECIMAL | 40 |
| 전월_반환_실이자액 | BIGDECIMAL | 40 |
| 전월_반환_총세후수령액 | BIGDECIMAL | 40 |
| 전월_계_누적예치액 | BIGDECIMAL | 40 |
| 전월_계_누적이자액 | BIGDECIMAL | 40 |
| 전월_계_위험준비예치금잔액 | BIGDECIMAL | 40 |
| 당월_예치_예치액 | BIGDECIMAL | 40 |
| 당월_예치_누적예치액 | BIGDECIMAL | 40 |
| 당월_예치_이자액 | BIGDECIMAL | 40 |
| 당월_예치_이자누계 | BIGDECIMAL | 40 |
| 당월_예치_계 | BIGDECIMAL | 40 |
| 당월_반환_예치반환액 | BIGDECIMAL | 40 |
| 당월_반환_예치과세 | BIGDECIMAL | 40 |
| 당월_반환_실반환액 | BIGDECIMAL | 40 |
| 당월_반환_이자반환액 | BIGDECIMAL | 40 |
| 당월_반환_이자과세 | BIGDECIMAL | 40 |
| 당월_반환_실이자액 | BIGDECIMAL | 40 |
| 당월_반환_총세후수령액 | BIGDECIMAL | 40 |
| 당월_계_누적예치액 | BIGDECIMAL | 40 |
| 당월_계_누적이자액 | BIGDECIMAL | 40 |
| 당월_계_위험준비예치금잔액 | BIGDECIMAL | 40 |

## UI Components

### Labels (50)
- `stc_35`: 10
- `stc_18`: 20
- `stc_05`: 10
- `sta_wonsusa00`: 예치 시작월
- `stc_00`: 15
- `stc_03`: 15
- `sta_wonsusa01`: 예치 회차
- `stc_01`: 15
- `sta_emp`: 사원
- `stc_02`: 15
- `stc_04`: 15
- `Static02`: 예치
- `Static03`: 전월
- `Static04`: 계
- `Static01`: 당월
- `Static05`: 예치
- `Static06`: 반환
- `Static07`: 계
- `Static09`: 누적 예치액 (1)
- `Static8`: 예치액
- `Static10`: 이자액
- `Static11`: 누적 이자액(2)
- `Static12`: 계 (3) = (1) + (2)
- `Static13`: 예치 반환액 (4) = (1)*지급율
- `Static14`: 예치과세(3.3%) (5) = (4)*3.3%
- `Static15`: 실 반환액 (6) = (4)-(5)
- `Static16`: 이자 반환액 (7) = (2)*지급율
- `Static17`: 이자과세(15.4%) (8) = (7)*15.4%
- `Static18`: 실 이자액 (9) = (7)-(8)
- `Static19`: 총 세후 수령액 (10) = (3)+(9)
- `Static20`: 누적 예치액 (11) = (1)-(4)
- `Static21`: 누적 이자액 (12) = (2)-(7)
- `Static22`: 위험준비예치금잔액  (13) = (11)+(12)
- `Static23`: 예치액
- `Static24`: 누적 예치액 (1)
- `Static25`: 이자액
- `Static26`: 누적 이자액(2)
- `Static27`: 계 (3) = (1)+(2)
- `Static28`: 예치 반환액 (4) = (1)*지급율
- `Static29`: 예치과세(3.3%) (5) = (4)*3.3%
- _... and 10 more_

### Input Controls (33)
- **Edit** (3): edt_DeposRnd, edt_empCd, edt_empNm
- **MaskEdit** (30): MaskEdit00, Edit01, Edit02, Edit03, Edit04, Edit05, Edit06, Edit07, Edit08, Edit09, Edit10, Edit11, Edit12, Edit13, Edit14, Edit15, Edit16, Edit17, Edit18, Edit19, Edit20, Edit21, Edit22, Edit23, Edit24, Edit25, Edit26, Edit27, Edit28, Edit29

### UI ↔ Dataset Bindings (60)
- `MaskEdit00.value` ↔ `ds_list.전월_예치_예치액`
- `Static13.text` ↔ `ds_list.`
- `Static14.text` ↔ `ds_list.`
- `Static15.text` ↔ `ds_list.`
- `Static16.text` ↔ `ds_list.`
- `Static17.text` ↔ `ds_list.`
- `Static18.text` ↔ `ds_list.`
- `Static19.text` ↔ `ds_list.`
- `Static20.text` ↔ `ds_list.`
- `Static21.text` ↔ `ds_list.`
- `Static22.text` ↔ `ds_list.`
- `Static23.text` ↔ `ds_list.`
- `Static24.text` ↔ `ds_list.`
- `Static25.text` ↔ `ds_list.`
- `Static26.text` ↔ `ds_list.`
- `Static27.text` ↔ `ds_list.`
- `Static28.text` ↔ `ds_list.`
- `Static29.text` ↔ `ds_list.`
- `Static30.text` ↔ `ds_list.`
- `Static31.text` ↔ `ds_list.`
- `Static32.text` ↔ `ds_list.`
- `Static33.text` ↔ `ds_list.`
- `Static34.text` ↔ `ds_list.`
- `Static35.text` ↔ `ds_list.`
- `Static36.text` ↔ `ds_list.`
- `Static37.text` ↔ `ds_list.`
- `Static03.text` ↔ `ds_list.전월`
- `.` ↔ `.`
- `Static04.text` ↔ `ds_list.`
- `Edit01.value` ↔ `ds_list.전월_예치_누적예치액`
- _... and 30 more_

### Buttons (7)
- `btn_empInit`: **..** → `div_search_btn_empInit_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_save`: **저장** → `fn_save`
- `btn_new`: **신규** → `fn_new`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[range]** `toNumber(DeposRnd,0) < 1` → 회차를 입력해주세요.
