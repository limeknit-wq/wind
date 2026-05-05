# Insaorg\FpNewMember_executives.xfdl

## API Calls (4)

**1. line 150** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 228** — callback: ``

**3. line 304** — callback: `fn_afterSearch`
- args: `"GBN=S 신청일련번호="+sSEQ +" 점포코드="+sCd_Dept`
- outDatasets: ds_list=ds_output

**4. line 349** — callback: ``

## DTOs (Datasets)

### `ds_approve_his` (9 cols)

| Column | Type | Size |
|---|---|---|
| 신청일련번호 | STRING | 256 |
| 지점신청일 | STRING | 256 |
| 신청자 | STRING | 256 |
| 본부승인일 | STRING | 256 |
| 본부승인자 | STRING | 256 |
| 본사승인일 | STRING | 256 |
| 본사승인자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_input` (12 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 조회시작일 | STRING | 256 |
| 조회종료일 | STRING | 256 |
| 직상점포코드 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 승인상태 | STRING | 256 |
| 멘토_사원코드 | STRING | 256 |
| 입사자_사원코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 조회구분 | STRING | 256 |
| 본사승인제외여부 | STRING | 256 |

### `ds_list` (28 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | BIGDECIMAL | 20 |
| 신청일자 | STRING | 8 |
| 사업단명 | STRING | 80 |
| 채널명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지사명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 사원명 | STRING | 40 |
| 사원코드 | STRING | 10 |
| 주민번호 | STRING | 14 |
| 권한명 | STRING | 50 |
| 직급명 | STRING | 40 |
| 소개자 | STRING | 40 |
| 신청자_사원코드 | STRING | 10 |
| 사업단처리상태 | STRING | 2 |
| 사업단_승인완료일 | STRING | 8 |
| 사업단_승인자 | STRING | 10 |
| 본사_승인자명 | STRING | 256 |
| 사업단_미승인사유 | STRING | 80 |
| 본사_승인완료일 | STRING | 8 |
| 본사_승인자 | STRING | 10 |
| 본사_미승인사유 | STRING | 80 |
| 재직구분 | STRING | 40 |
| 신청사원명 | STRING | 40 |
| 위촉서류 | STRING | 1 |
| 재직구분명 | STRING | 6 |
| 승인상태 | STRING | 256 |

### `innerdataset` (6 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (25)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_01`: 20
- `stc_03`: 15
- `sta_cdJobres00`: 신청일자
- `stc_05`: 15
- `stc_06`: 15
- `sta_cdJobres01`: 입사구분
- `sta_cdJobres02`: 재직구분
- `stc_02`: 15
- `stc_04`: 15
- `stc_07`: 20
- `stc_08`: 5
- `sta_cdJobres03`: 승인상태
- `stc_10`: 15
- `stc_11`: 15
- `sta_recruitFP`: 사원
- `stc_12`: 15
- `stc_40`: 15
- `stc_15`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (6)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm
- **Combo** (3): Combo00, Combo01, Combo02
- **CheckBox** (1): CheckBox00

### Combo/Radio Options
- **Combo00** (Combo): - 전체 - | 108=후보자 | 101=위촉 | 106=미위촉퇴사
- **Combo01** (Combo): -전체- | 0=신규 | 1=재위촉
- **Combo02** (Combo): - 전체 - | 108=후보자 | 101=위촉 | 106=미위촉퇴사

### UI ↔ Dataset Bindings (2)
- `div_search.edt_sawon_cd.value` ↔ `ds_input.입사자_사원코드`
- `div_search.edt_sawon_nm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 |  후보자 기본정보 | 사업단명 |  |
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 후보자명 | 사원명 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 주민번호 | 주민번호 |  |
| 7 | 직급 | 직급명 |  |
| 8 | 재직구분 | 재직구분명 |  |
| 9 | 신청자 | 신청사원명 |  |
| 10 | 승인상태 | 승인상태 |  |
| 11 | 본사 | 본사_승인완료일 |  |
| 11 | 처리일자 | 본사_승인완료일 |  |
| 12 | 처리자 | 본사_승인자명 |  |
| 13 | 미승인사유 | 본사_미승인사유 |  |
|  | 신청일자 | 신청일자 |  |

### Buttons (9)
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **후보자 등록** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
