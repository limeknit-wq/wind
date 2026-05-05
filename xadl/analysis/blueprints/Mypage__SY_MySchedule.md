# Mypage\SY_MySchedule.xfdl

## API Calls (3)

**1. line 64** — callback: ``
- inDatasets: ds_input=ds_year
- outDatasets: ds_holyday=ds_output

**2. line 234** — callback: ``
- inDatasets: ds_login=ds_login
- outDatasets: ds_login=ds_login

**3. line 253** — callback: `fn_day`
- inDatasets: ds_input=ds_input
- outDatasets: ds_Schedule=ds_output

## DTOs (Datasets)

### `ds_Schedule` (14 cols)

| Column | Type | Size |
|---|---|---|
| 사원번호 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 시작시간 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 종료시간 | STRING | 256 |
| 일정제목 | STRING | 256 |
| 일정내용 | STRING | 256 |
| 순서여부 | STRING | 256 |
| 일정순서 | STRING | 256 |
| 종일여부 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 조회날짜 | STRING | 256 |
| 등록구분 | STRING | 256 |
| 장소 | STRING | 256 |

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
