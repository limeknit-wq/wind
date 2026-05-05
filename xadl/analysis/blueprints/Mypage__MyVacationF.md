# Mypage\MyVacationF.xfdl

## API Calls (6)

**1. line 83** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 120** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_list:U

**3. line 306** — callback: `fn_afterDetailSearch`
- args: `"사원코드="		+ nSawonCd
		  + " 연차기준년="	+ nDayOffYear`
- inDatasets: ds_input=
- outDatasets: ds_holidayHis=ds_holidayHis

**4. line 332** — callback: `fn_afterCreateSearch`
- args: `조회구분=C`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**5. line 374** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_list:U

**6. line 421** — callback: `fn_afterDetailSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_holidayHis:U

## DTOs (Datasets)

### `ds_gubun` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_holidayHis` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 연차년도 | STRING | 256 |
| 연차사용일자 | STRING | 256 |
| 연차구분 | STRING | 256 |

### `ds_input` (10 cols) ★ used in transaction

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
| 연차기준년 | STRING | 256 |

### `ds_list` (17 cols)

| Column | Type | Size |
|---|---|---|
| 본부 | STRING | 4000 |
| 지사 | STRING | 50 |
| 지점 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 주민번호 | STRING | 20 |
| 직책코드 | STRING | 10 |
| 재직구분명 | STRING | 256 |
| 내근여부 | STRING | 1 |
| 사대보험가입여부 | STRING | 1 |
| 장애인여부 | STRING | 1 |
| 고용촉진대상자여부 | STRING | 1 |
| 연차 | STRING | 256 |
| 입사년차 | STRING | 256 |
| 사용연차 | STRING | 256 |
| 남은연차 | STRING | 256 |
| 직책 | STRING | 256 |

## UI Components

### Labels (14)
- `stc_40`: 10
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority01`: 연차기준년
- `stc_00`: 10
- `st_STitle`: 연차 상세 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `stc_02`: 10
- `st_STitle`: 내근자현황
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 연차사용일자 | 지사 |  |
| 1 | 지사 | 지사 |  |
| 2 | 연차구분 | 지점 |  |
| 2 | 지점 | 지점 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 사원명 | 사원명 |  |
| 5 | 직책 | 직책 |  |
| 6 | 재직구분 | 재직구분명 |  |
| 7 | 연차 | 연차 |  |
| 8 | 입사년차 | 입사년차 |  |
| 9 | 사용연차 | 사용연차 |  |
| 10 | 남은연차 | 남은연차 |  |
|  | 연차년도 | 본부 |  |
|  | 본부 | 본부 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
