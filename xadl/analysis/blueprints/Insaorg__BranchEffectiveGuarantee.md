# Insaorg\BranchEffectiveGuarantee.xfdl

## API Calls (4)

**1. line 122** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 210** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 231** — callback: `fn_afterSearchDept`
- args: `점포레벨=2`
- outDatasets: ds_dept=ds_output

**4. line 244** — callback: `fn_afterSearchDept1`
- args: `점포레벨=5`
- outDatasets: ds_dept1=ds_output

## DTOs (Datasets)

### `ds_dept` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_dept1` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 255 |
| 유효담보코드 | STRING | 255 |
| 담보종료여부 | STRING | 255 |
| 담보목적 | STRING | 255 |

### `ds_list` (40 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 본부 | STRING | 256 |
| 지점 | STRING | 256 |
| 협회등록지점장명 | STRING | 256 |
| 직책 | STRING | 256 |
| 채무자 | STRING | 256 |
| 매매년월 | STRING | 256 |
| 매매금액 | STRING | 256 |
| 거래년월 | STRING | 256 |
| 거래금액 | STRING | 256 |
| 유효담보코드 | STRING | 256 |
| 담보내용 | STRING | 256 |
| 담보액 | STRING | 256 |
| 담보기간 | STRING | 256 |
| 담보시작일 | STRING | 256 |
| 담보종료일 | STRING | 256 |
| 종료예고일 | STRING | 256 |
| 담보종료여부 | STRING | 256 |
| 담보물소유자 | STRING | 256 |
| 설정자 | STRING | 256 |
| 담보순위 | STRING | 256 |
| 선순위설정금액 | STRING | 256 |
| 담보목적 | STRING | 256 |
| 등록일자 | STRING | 256 |
| 협회신고일 | STRING | 256 |
| 협회폐쇄일 | STRING | 256 |
| 매매환산가 | STRING | 256 |
| 거래환산가 | STRING | 256 |
| 담보가치_담보여력_싯가액 | STRING | 256 |
| 담보가치_담보여력_선순위액 | STRING | 256 |
| 담보가치_담보여력_담보여력액 | STRING | 256 |
| 담보가치_과부족_당사담보액 | STRING | 256 |
| 담보가치_과부족_과부족액 | STRING | 256 |
| 공동채무자사실확인서 | STRING | 256 |
| 등록사원코드 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 폰트 | STRING | 256 |
| 색상 | STRING | 256 |
| 체크 | STRING | 256 |
| 백그라운드 | STRING | 256 |

## UI Components

### Labels (18)
- `stc_40`: 15
- `st_STitle`: 입보리스트
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 5
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority00`: 담보종류
- `stc_01`: 10
- `stc_06`: 15
- `stc_02`: 15
- `stc_03`: 15
- `stc_04`: 15
- `sta_cdAuthority01`: 만기여부
- `sta_cdAuthority02`: 담보목적
- `stc_05`: 15

### Input Controls (3)
- **Combo** (3): cbo_cdType, cbo_cdType01, cbo_cdType02

### UI ↔ Dataset Bindings (3)
- `div_search.cbo_cdType.value` ↔ `ds_input.유효담보코드`
- `div_search.cbo_cdType01.value` ↔ `ds_input.담보종료여부`
- `div_search.cbo_cdType02.value` ↔ `ds_input.담보목적`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | No | (expr) |  |
| 2 | 본부 | 본부 |  |
| 3 | 지점 | 지점 |  |
| 4 | 지점
 폐쇄일 | 협회폐쇄일 |  |
| 5 | 직책 | 직책 |  |
| 6 | 대표명 | 협회등록지점장명 |  |
| 7 | 채무자 | 채무자 |  |
| 8 | 공동채무자
 사실확인서 | 공동채무자사실확인서 |  |
| 9 | 등록일자 | 등록일자 |  |
| 10 | 종류 | 유효담보코드 |  |
| 11 | 담보물
 목적 | 담보목적 |  |
| 12 | 담보물
 소유자 | 담보물소유자 |  |
| 13 | 설정자 | 설정자 |  |
| 14 | 만기
 여부 | 담보종료여부 |  |
| 15 | 담보 내용 | 담보기간 |  |
| 15 | 담보
 기간 | 담보기간 |  |
| 16 | 시작 | 담보시작일 |  |
| 17 | 종료 | 담보종료일 |  |
| 18 | 종료예고일 | 종료예고일 |  |
| 19 | 금액 | 담보액 |  |
| 20 | 근저당 담보가치 | 담보가치_담보여력_싯가액 |  |
| 20 | 담보여력 | 담보가치_담보여력_싯가액 |  |
| 20 | 싯가
 (A) | 담보가치_담보여력_싯가액 |  |
| 21 | 선순위
 (B) | 담보가치_담보여력_선순위액 |  |
| 22 | 차액
 (C=(A-B)) | 담보가치_담보여력_담보여력액 |  |
| 23 | 과부족 | 담보가치_과부족_당사담보액 |  |
| 23 | 당사담보
 (D) | 담보가치_과부족_당사담보액 |  |
| 24 | 차액
 (E=(C-D)) | 담보가치_과부족_과부족액 |  |
| 25 | 근저당 설정 내역 | 담보순위 |  |
| 25 | 담보
 순위 | 담보순위 |  |
| 26 | 선순위
 설정금액 | 선순위설정금액 |  |
| 27 | 매매가 | 매매년월 | expr:getColumn(currow, '매매년월') == '' || getColumn(currow, '매매년월') == 'undefined' || getColumn(currow, '매매년월') == null ? '' : '####-##' |
| 27 | 년월 | 매매년월 | expr:getColumn(currow, '매매년월') == '' || getColumn(currow, '매매년월') == 'undefined' || getColumn(currow, '매매년월') == null ? '' : '####-##' |
| 28 | 금액 | 매매금액 |  |
| 29 | 환산가
 (월0.42%) | 매매환산가 |  |
| 30 | 공시지가
 (기준시가) | 거래년월 | expr:getColumn(currow, '거래년월') == '' || getColumn(currow, '거래년월') == 'undefined' || getColumn(currow, '거래년월') == null ? '' : '####-##' |
| 30 | 년월 | 거래년월 | expr:getColumn(currow, '거래년월') == '' || getColumn(currow, '거래년월') == 'undefined' || getColumn(currow, '거래년월') == null ? '' : '####-##' |
| 31 | 금액 | 거래금액 |  |
| 32 | 환산가
 (0.7) | 거래환산가 |  |
| 33 | 비고 | 담보내용 |  |
|  |  | 체크 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `fn_new`
- `btn_03`: **행삭제** → `btn_del_onclick`
- `btn_02`: **행복사** → `btn_add00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
