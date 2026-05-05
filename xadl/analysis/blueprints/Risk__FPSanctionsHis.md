# Risk\FPSanctionsHis.xfdl

## API Calls (3)

**1. line 139** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 207** — callback: `fn_afterSave`
- args: `"작업구분="+workGbn`
- inDatasets: ds_input="+inDs+":U

**3. line 503** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_detail=ds_output

## DTOs (Datasets)

### `ds_detail` (29 cols)

| Column | Type | Size |
|---|---|---|
| 심의위일련번호 | INT | 11 |
| 심의회차 | STRING | 2 |
| 대상자일련번호 | INT | 11 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 대상사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 입사일자 | STRING | 8 |
| 퇴직일자 | STRING | 8 |
| 재직구분명 | STRING | 100 |
| 진행상태 | STRING | 2 |
| 대상등록일 | STRING | 8 |
| 선정사유 | STRING | 2 |
| 해당제제명 | STRING | 2 |
| 과태료부과 | STRING | 1 |
| 유효제재이력 | STRING | 1 |
| 소명서파일명 | STRING | 100 |
| 소명서파일경로 | STRING | 200 |
| 결과제재명 | STRING | 2 |
| 수령확인 | DATETIME | 23 |
| 상벌사항등록 | STRING | 1 |
| 지점의견 | STRING | 100 |
| 사업단의견 | STRING | 100 |
| 비고 | STRING | 100 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | STRING | 120 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | STRING | 120 |

### `ds_input` (18 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 작업구분 | STRING | 255 |
| 조직 | STRING | 10 |
| 관련임직원 | STRING | 10 |
| 기준년월 | STRING | 6 |
| 등록일 | STRING | 8 |
| 기준년도 | STRING | 4 |
| 심의회차 | STRING | 2 |
| 선정사유 | STRING | 2 |
| 진행상태_등록 | STRING | 2 |
| 진행상태_소명 | STRING | 2 |
| 진행상태_검토 | STRING | 2 |
| 진행상태_확정 | STRING | 2 |
| 결과제재명_주의 | STRING | 2 |
| 결과제재명_경고 | STRING | 2 |
| 결과제재명_정지 | STRING | 2 |
| 결과제재명_해촉 | STRING | 2 |
| 결과제재명_과태료 | STRING | 2 |
| 심의위일련번호 | INT | 11 |

### `ds_list` (8 cols)

| Column | Type | Size |
|---|---|---|
| 기준년도 | STRING | 256 |
| 심의회차 | STRING | 256 |
| 심위개최일 | STRING | 256 |
| 기준년월 | STRING | 256 |
| 소명시작일 | STRING | 256 |
| 소명종료일 | STRING | 256 |
| 제재통보일 | STRING | 256 |
| 제재시행일 | STRING | 256 |

## UI Components

### Labels (53)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_03`: 5
- `sta_mngGubun`: 관련임직원
- `stc_08`: 15
- `sta_date01`: 기준년월
- `stc_10`: 15
- `sta_insureNum`: 선정사유
- `stc_12`: 15
- `stc_18`: 5
- `stc_20`: 5
- `stc_37`: 10
- `stc_05`: 20
- `stc_17`: 20
- `stc_19`: 20
- `stc_22`: 20
- `sta_insure00`: 제심위 회차
- `stc_28`: 15
- `sta_insureNum00`: 진행상태
- `stc_38`: 15
- `stc_39`: 5
- `stc_44`: 20
- `stc_06`: 15
- `sta_recruitFP01`: 등록일
- `stc_07`: 15
- `stc_11`: 5
- `stc_13`: 20
- `sta_insureNum01`: 결과제재명
- `stc_14`: 15
- `stc_16`: 15
- `stc_21`: 15
- `sta_cdJobres00`: 년도
- `stc_24`: 3
- `stc_27`: 15
- `sta_recruitFP02`: 회차
- `stc_29`: 15
- `stc_30`: 15
- _... and 13 more_

### Input Controls (13)
- **Edit** (3): edt_insureNum03, edt_sawon_cd, edt_sawon_nm
- **Combo** (1): cbo_Selection
- **CheckBox** (9): CheckBox03, CheckBox06, CheckBox07, CheckBox08, CheckBox09, CheckBox00, CheckBox01, CheckBox02, CheckBox04

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 |  | 심의회차 |  |
| 1 |  | 심의회차 |  |
| 2 | 제심위개최일 | 심위개최일 |  |
| 3 | 기준년월 | 기준년월 | @@@@-@@ |
| 4 | 소명기간 | 소명시작일 |  |
| 4 | 시작일 | 소명시작일 |  |
| 5 | 마감일 | 소명종료일 |  |
| 6 | 제재통보일 | 제재통보일 |  |
| 7 | 제재시행일 | 제재시행일 |  |
|  |  | 기준년도 |  |
|  | 제심위 회차 | 기준년도 |  |
|  |  | 기준년도 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 회차 | 심의회차 |  |
| 1 |  | 심의회차 |  |
| 1 |  | 심의회차 |  |
| 2 | 진행상태 | 진행상태 |  |
| 3 | 등록일 | 대상등록일 |  |
| 4 | 선정사유 | 선정사유 |  |
| 5 | 해당제재명 | 해당제제명 |  |
| 6 | 과태료부과 | 과태료부과 |  |
| 7 | 유효제재이력 | 유효제재이력 |  |
| 8 |  | 첨부 |  |
| 10 | 결과제재명 | 결과제재명 |  |
| 11 | 결과통지서 | 다운로드 |  |
| 12 | 수령확인 | 수령확인 |  |
| 13 | 상벌사항등록 | 상벌사항등록 |  |
| 14 | 사업단 | 사업단명 |  |
| 15 | 본부 | 본부명 |  |
| 16 | 지점 | 지점명 |  |
| 17 |  | 대상사원코드 |  |
| 19 | 사원명 | 사원명 |  |
| 20 | 위촉일 | 입사일자 |  |
| 21 | 해촉일 | 퇴직일자 |  |
| 22 | 재직구분 | 재직구분명 |  |
| 23 | 비고 | 비고 |  |
|  | 체크 | 체크 |  |
|  | 소명서 | 체크 |  |
|  | 사원코드 | 체크 |  |

### Buttons (12)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initSawon00`: **..** → `div_search_btn_initSawon_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_03`: **행추가** → `btn_03_onclick`
- `btn_04`: **행삭제** → `btn_04_onclick`
- `btn_excelDt`: **엑셀 다운로드** → `btn_excelDt_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (6)

- **[business]** `!comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) return; comSys.exportExcel2(exGr` → 다운로드가 완료 되었습니다!
- **[business]** `!comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) return; comSys.exportExcel2(exGr` → 다운로드가 완료 되었습니다!
- **[business]** `ds_detail.getRowType(nRow) == Dataset.ROWTYPE_INSERT` → 정보 등록후 파일등록이 가능합니다.
- **[required]** `!Base.isEmpty(ds_detail.getColumn(ds_detail.rowposition,"삭제"))` → 기등록 파일 삭제 후 재첨부하세요.
- **[business]** `ds_detail.getRowType(e.row) == Dataset.ROWTYPE_INSERT` → 정보 등록후 파일삭제가 가능합니다.
- **[required]** `Base.isEmpty(nFileNM)` → 내려받을 결과통지서가 없습니다.
