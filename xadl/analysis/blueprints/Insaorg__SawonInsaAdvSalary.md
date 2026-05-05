# Insaorg\SawonInsaAdvSalary.xfdl

## API Calls (2)

**1. line 175** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: fv_outDs+"=ds_output"

**2. line 315** — callback: `fn_afterSave`
- inDatasets: ds_input="+fv_outDs+":U

## DTOs (Datasets)

### `ds_changeOrg` (15 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책명 | STRING | 256 |
| 입사일자 | STRING | 256 |
| 인사발령일자 | STRING | 256 |
| 내용 | STRING | 256 |
| 발령전 | STRING | 256 |
| 발령후 | STRING | 256 |
| 비고 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 근속년수 | STRING | 256 |
| 재직구분명 | STRING | 256 |

### `ds_gubun` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_input` (11 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책코드 | STRING | 256 |
| 위해촉구분 | STRING | 256 |
| 내근여부 | STRING | 256 |
| 사대보험가입여부 | STRING | 256 |
| 장애인여부 | STRING | 256 |
| 고용촉진대상자여부 | STRING | 256 |
| 조회기준년 | STRING | 256 |
| 내역유무 | STRING | 256 |

### `ds_list` (26 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 본부 | STRING | 4000 |
| 지사 | STRING | 50 |
| 지점 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 주민번호 | STRING | 20 |
| 직책코드 | STRING | 10 |
| 재직구분명 | STRING | 256 |
| 생년월일 | STRING | 1 |
| 만나이 | STRING | 1 |
| 입사일자 | STRING | 1 |
| 근속년수 | STRING | 1 |
| 작년급여 | STRING | 256 |
| 당해년도급여 | STRING | 256 |
| 근로기간 | STRING | 256 |
| 연차 | STRING | 256 |
| 사용연차 | STRING | 256 |
| 남은연차 | STRING | 256 |
| 내근여부 | STRING | 256 |
| 상시근로자 | STRING | 256 |
| 장애인여부 | STRING | 256 |
| 고용촉진대상자여부 | STRING | 256 |
| 사대보험 | STRING | 256 |
| 비고 | STRING | 256 |
| 직책 | STRING | 256 |

### `ds_pay` (16 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책명 | STRING | 256 |
| 입사일자 | STRING | 256 |
| 근속년수 | STRING | 256 |
| 근로계약시작일자 | STRING | 256 |
| 근로계약종료일자 | STRING | 256 |
| 급여 | STRING | 256 |
| 갱신일자 | STRING | 256 |
| 비고 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 재직구분명 | STRING | 256 |

### `ds_upgrade` (13 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책명 | STRING | 256 |
| 입사일자 | STRING | 256 |
| 인사발령일자 | STRING | 256 |
| 내용 | STRING | 256 |
| 발령전 | STRING | 256 |
| 발령후 | STRING | 256 |
| 비고 | STRING | 256 |
| 재직구분 | STRING | 256 |

### `ds_year` (26 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 본부 | STRING | 4000 |
| 지사 | STRING | 50 |
| 지점 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 주민번호 | STRING | 20 |
| 직책코드 | STRING | 10 |
| 재직구분명 | STRING | 256 |
| 생년월일 | STRING | 1 |
| 만나이 | STRING | 1 |
| 입사일자 | STRING | 1 |
| 근속년수 | STRING | 1 |
| 작년급여 | STRING | 256 |
| 당해년급여 | STRING | 256 |
| 근로기간 | STRING | 256 |
| 연차 | STRING | 256 |
| 사용연차 | STRING | 256 |
| 남은연차 | STRING | 256 |
| 내근여부 | STRING | 256 |
| 상시근로자 | STRING | 256 |
| 장애인여부 | STRING | 256 |
| 고용촉진대상자여부 | STRING | 256 |
| 사대보험 | STRING | 256 |
| 비고 | STRING | 256 |
| 직책 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (61)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_40`: 10
- `st_STitle`: 내근자현황
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_00`: 15
- `stc_01`: 15
- `stc_00`: 15
- `stc_00`: 15
- `stc_01`: 15
- `stc_00`: 15
- `stc_01`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 사원명
- `stc_01`: 15
- `stc_06`: 15
- `sta_cdJobres`: 사원코드
- `stc_07`: 15
- `stc_08`: 15
- `stc_10`: 15
- `sta_cdAuthority00`: 직책
- `sta_recruitFP00`: 위해촉구분
- `stc_03`: 15
- `stc_13`: 15
- `stc_02`: 20
- `sta_cdAuthority01`: 내역유무
- `stc_04`: 15
- `sta_cdAuthority02`: 조회기준년
- `stc_05`: 15
- `sta_cdAuthority03`: 선택
- `stc_11`: 5
- `stc_12`: 15
- `stc_00`: 10
- `stc_00`: 10
- `st_STitle`: 내근현황
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- _... and 21 more_

### Input Controls (9)
- **Edit** (2): edt_nmKorname01, edt_nmKorname02
- **Combo** (2): cbo_cdJobres, Combo01
- **Radio** (1): Radio00
- **CheckBox** (4): chk_deskDutyYN, chk_insureYN, chk_disabledYN, chk_hireYN

### Combo/Radio Options
- **Combo01** (Combo): - 전체 - | 위촉=위촉 | 해촉=해촉
- **Radio00** (Radio): A=전체 | Y=유 | N=무

### UI ↔ Dataset Bindings (1)
- `div_search.chk_deskDutyYN.value` ↔ `ds_input.내근여부`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 조직 | 지사명 |  |
| 1 | 본부 | 지사명 |  |
| 1 | 조직 | 지사명 |  |
| 1 | 본부 | 지사명 |  |
| 1 | 지사 | 지사명 |  |
| 1 | 지사 | 지사명 |  |
| 1 | 지사 | 지사명 |  |
| 2 | 지사 | 지점명 |  |
| 2 | 지사 | 지점명 |  |
| 2 | 지점 | 지점명 |  |
| 2 | 지점 | 지점명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 지점 | 사원코드 |  |
| 3 | 지점 | 사원코드 |  |
| 3 | 사원코드 | 사원코드 |  |
| 3 | 사원코드 | 사원코드 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 사원코드 | 사원명 |  |
| 4 | 사원코드 | 사원명 |  |
| 4 | 사원명 | 사원명 |  |
| 4 | 사원명 | 사원명 |  |
| 4 | 사원명 | 사원명 |  |
| 5 | 사원명 |  |  |
| 5 | 사원명 |  |  |
| 5 |  |  |  |
| 5 |  |  |  |
| 6 | 주민번호 | 직책명 |  |
| 6 | 주민번호 | 직책명 |  |
| 6 | 직책 | 직책명 |  |
| 6 | 직책 | 직책명 |  |
| 6 | 직책 | 직책명 |  |
| 7 | 직책 | 재직구분명 |  |
| 7 | 직책 | 재직구분명 |  |
| 7 | 재직 | 재직구분명 |  |
| 7 | 입사일자 | 재직구분명 |  |
| 7 | 재직 | 재직구분명 |  |
| 8 | 재직 | 입사일자 |  |
| 8 | 재직 | 입사일자 |  |
| 8 | 입사일자 | 입사일자 |  |
| 8 | 입사일자 | 입사일자 |  |
| 8 | 재직구분 | 입사일자 |  |
| 8 | 입사일자 | 입사일자 |  |
| 8 | 입사일자 | 입사일자 |  |
| 9 | 생년월일 | 근속년수 |  |
| 9 | 생년월일 | 근속년수 |  |
| 9 |  | 근속년수 |  |
| 9 | 입사일 | 근속년수 |  |
| 9 | 근속년수 | 근속년수 |  |
| 9 | 근속년수 | 근속년수 |  |
| 9 | 근속년수 | 근속년수 |  |
| 10 | 만나이 | 급여 |  |
| 10 | 근속년수 | 급여 |  |
| 10 | 발령 및 승진일 | 급여 |  |
| 10 | 인사발령일자 | 급여 |  |
| 10 | 근로계약기간 | 급여 |  |
| 10 | 급여현황 | 급여 |  |
| 10 | 작년도 | 급여 |  |
| 11 | 입사일 | 급여 |  |
| 11 | 입사일 | 급여 |  |
| 11 |  | 급여 |  |
| 11 | 총연차일수 | 급여 |  |
| 11 | 발령전 | 급여 |  |
| 11 | 당해년도 | 급여 |  |
| 12 | 근속년수 | 근로계약시작일자 |  |
| 12 | 사용연차 | 근로계약시작일자 |  |
| 12 | 발령후 | 근로계약시작일자 |  |
| 12 | 급여 | 근로계약시작일자 |  |
| 12 | 근로계약기간 | 근로계약시작일자 |  |
| 13 | 급여현황 | 근로계약종료일자 |  |
| 13 | 작년급여 | 근로계약종료일자 |  |
| 13 | 남은연차 | 근로계약종료일자 |  |
| 13 | 내용 | 근로계약종료일자 |  |
| 13 | 갱신일자 | 근로계약종료일자 |  |
| 14 | 당해년급여 | 갱신일자 |  |
| 14 |  | 갱신일자 |  |
| 14 | 내근 | 갱신일자 |  |
| 14 | 비고 | 갱신일자 |  |
| 14 | 비고 | 갱신일자 |  |
| 14 | 갱신일자 | 갱신일자 |  |
| 15 | 근로기간 | 비고 |  |
| 15 | 상시근로자 | 비고 |  |
| 15 | 비고 | 비고 |  |
| 16 | 연차현황 | 장애인여부 |  |
| 16 | 총연차일수 | 장애인여부 |  |
| 16 | 장애인 | 장애인여부 |  |
| 17 | 사용연차 | 고용촉진대상자여부 |  |
| 17 | 고용촉진 | 고용촉진대상자여부 |  |
| 18 | 남은연차 | 사대보험 |  |
| 18 | 4대보험 | 사대보험 |  |
| 19 | 근로계약 | 비고 |  |
| 19 | 내근 | 비고 |  |
| 19 | 비고 | 비고 |  |
| 20 | 상시근로자 | 상시근로자 |  |
| 21 | 장애인 | 장애인여부 |  |
| 22 | 고용촉진 | 고용촉진대상자여부 |  |
| 23 | 4대보험 | 사대보험 |  |
| 24 | 비고 | 비고 |  |
|  | NO | 본부명 |  |
|  | NO | 본부명 |  |
|  | 조직 | 본부명 |  |
|  | 본부 | 본부명 |  |
|  | 본부 | 본부명 |  |
|  | 조직 | 본부명 |  |
|  | 본부 | 본부명 |  |

### Buttons (21)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_addRow`: **행추가** → `fn_btn_addTabRow_onclick`
- `btn_delRow`: **행삭제** → `fn_btn_deleteTabRow_onclick`
- `btn_save`: **저장** → `fn_save`
- `btn_save`: **저장** → `fn_save`
- `btn_addRow`: **행추가** → `fn_btn_addTabRow_onclick`
- `btn_delRow`: **행삭제** → `fn_btn_deleteTabRow_onclick`
- `btn_addRow`: **행추가** → `fn_btn_addTabRow_onclick`
- `btn_delRow`: **행삭제** → `fn_btn_deleteTabRow_onclick`
- `btn_save`: **저장** → `fn_save`
- `btn_save`: **저장** → `fn_save`
- `btn_addRow`: **행추가** → `fn_btn_addTabRow_onclick`
- `btn_delRow`: **행삭제** → `fn_btn_deleteTabRow_onclick`
- `btn_addRow`: **행추가** → `fn_btn_addTabRow_onclick`
- `btn_delRow`: **행삭제** → `fn_btn_deleteTabRow_onclick`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[business]** `!fn_isMaster()` → 사원을 선택해주세요.
- **[business]** `!fn_isMaster()` → 사원을 선택해주세요.
