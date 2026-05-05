# Insaorg\InsaSchedule.xfdl

## API Calls (3)

**1. line 66** — callback: ``
- inDatasets: ds_input=ds_year
- outDatasets: ds_holyday=ds_output

**2. line 236** — callback: ``
- inDatasets: ds_login=ds_login
- outDatasets: ds_login=ds_login

**3. line 254** — callback: `fn_day`
- inDatasets: ds_input=ds_input
- outDatasets: ds_Schedule=ds_output

## DTOs (Datasets)

### `ds_Schedule` (4 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 일정구분 | STRING | 256 |
| 달력표기일자 | STRING | 256 |
| 달력표기 | STRING | 256 |

### `ds_calendar` (7 cols)

| Column | Type | Size |
|---|---|---|
| day0 | INT | 256 |
| day1 | INT | 256 |
| day2 | INT | 256 |
| day3 | INT | 256 |
| day4 | INT | 256 |
| day5 | INT | 256 |
| day6 | INT | 256 |

### `ds_holyday` (2 cols)

| Column | Type | Size |
|---|---|---|
| date | STRING | 256 |
| str | STRING | 256 |

### `ds_input` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 조회날짜 | STRING | 8 |

### `ds_login` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사원번호 | STRING | 256 |
| 출석일자 | STRING | 256 |

### `ds_month` (6 cols)

| Column | Type | Size |
|---|---|---|
| year | INT | 256 |
| month | INT | 256 |
| day | INT | 256 |
| week | INT | 256 |
| row | INT | 256 |
| col | INT | 256 |

### `ds_today` (1 cols)

| Column | Type | Size |
|---|---|---|
| today | STRING | 256 |

### `ds_year` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 연도 | STRING | 4 |

## UI Components

### Labels (15)
- `Static00`: ■ 
- `Static01`: ■ 
- `Static02`: ■ 
- `Static03`: ■ 
- `Static04`: 위촉
- `Static05`: 해촉
- `Static06`: 소속이동
- `Static07`: 협회신고
- `Static08`: ■ 
- `Static09`: 전출입
- `Static10`: ●
- `Static11`: △
- `Static12`: ♠
- `Static13`: ▣
- `Static14`: ◆

### Grid Columns

**`calendar` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 |  |  |  |
| 1 | 월 |  |  |
| 2 | 화 |  |  |
| 3 | 수 |  |  |
| 4 | 목 |  |  |
| 5 | 금 |  |  |
| 6 | 다음 달 |  |  |
| 6 | 토 |  |  |
|  | 이전 달 |  |  |
|  | 일 |  |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
