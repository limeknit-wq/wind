# Risk\LongShortManySalesReport.xfdl

## API Calls (6)

**1. line 134** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 172** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 202** — callback: `fn_afterSave2`
- args: `"승인구분="+gbn`
- inDatasets: ds_input=ds_list_copy:A

**4. line 364** — callback: `fn_afterGenDate`
- inDatasets: ds_input=ds_input
- outDatasets: ds_genDate=ds_output

**5. line 516** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**6. line 876** — callback: `fn_afterDocuSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_filelist=ds_output

## DTOs (Datasets)

### `Dataset00` (2 cols)

| Column | Type | Size |
|---|---|---|
| Column1 | STRING | 256 |
| Column0 | STRING | 256 |

### `ds_filelist` (4 cols)

| Column | Type | Size |
|---|---|---|
| 기준년월 | STRING | 256 |
| 관련사원코드 | STRING | 256 |
| 사유서파일명 | STRING | 256 |
| 사유서경로 | STRING | 256 |

### `ds_genDate` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종추출년월 | STRING | 256 |

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_input` (14 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 관련사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 진행상태 | STRING | 256 |
| 관심계약여부 | STRING | 256 |
| 인사유의자여부 | STRING | 256 |
| 사유서파일명 | STRING | 256 |
| 패널티 | STRING | 256 |
| 자기계약여부 | STRING | 256 |
| 기준년월 | STRING | 256 |

### `ds_list` (35 cols)

| Column | Type | Size |
|---|---|---|
| 진행상태 | STRING | 50 |
| 관심계약여부 | STRING | 50 |
| 인사유의자여부 | STRING | 50 |
| 사유서파일명 | STRING | 10 |
| 사유서경로 | STRING | 30 |
| 자동추출결과 | STRING | 256 |
| 자기계약여부 | STRING | 256 |
| 패널티 | STRING | 256 |
| RMS등급 | STRING | 256 |
| 전전월고액미유건여부 | STRING | 256 |
| 직전월고액미유건여부 | STRING | 256 |
| 사업단 | STRING | 256 |
| 지점 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 입사일 | STRING | 256 |
| 퇴사일 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보종 | STRING | 256 |
| 보험료 | STRING | 256 |
| 회차 | STRING | 256 |
| 계약자 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 최종납입월 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 수금상태 | STRING | 256 |
| 계약일 | STRING | 256 |
| 소멸년월 | STRING | 256 |
| 납입주기 | STRING | 256 |
| 상품명 | STRING | 256 |
| 모집인 | STRING | 256 |
| 수금인 | STRING | 256 |
| 생손보구분 | STRING | 256 |
| 중분류 | STRING | 256 |

### `ds_list_copy` (34 cols)

| Column | Type | Size |
|---|---|---|
| 진행상태 | STRING | 50 |
| 관심계약여부 | STRING | 50 |
| 인사유의자여부 | STRING | 50 |
| 사유서파일명 | STRING | 10 |
| 사유서경로 | STRING | 30 |
| 자동추출결과 | STRING | 256 |
| 자기계약여부 | STRING | 256 |
| 패널티 | STRING | 256 |
| RMS등급 | STRING | 256 |
| 전전월고액미유건여부 | STRING | 256 |
| 직전월고액미유건여부 | STRING | 256 |
| 사업단 | STRING | 256 |
| 지점 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 입사일 | STRING | 256 |
| 퇴사일 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보종 | STRING | 256 |
| 보험료 | STRING | 256 |
| 회차 | STRING | 256 |
| 계약자 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 최종납입월 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 수금상태 | STRING | 256 |
| 계약일 | STRING | 256 |
| 소멸년월 | STRING | 256 |
| 납입주기 | STRING | 256 |
| 상품명 | STRING | 256 |
| 모집인 | STRING | 256 |
| 수금인 | STRING | 256 |
| 기준년월 | STRING | 256 |

### `ds_result` (4 cols)

| Column | Type | Size |
|---|---|---|
| 기준년월 | STRING | 256 |
| 관련사원코드 | STRING | 256 |
| 사유서파일명 | STRING | 256 |
| 사유서경로 | STRING | 256 |

### `innerdataset` (14 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (49)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_09`: 20
- `stc_35`: 10
- `stc_05`: 15
- `sta_dept`: 조직
- `stc_23`: 5
- `sta_collectFP`: 관련임직원
- `stc_01`: 15
- `stc_13`: 20
- `stc_14`: 20
- `stc_03`: 15
- `sta_riceiveDT`: 기준년월
- `stc_04`: 15
- `sta_riceiveDT00`: 사업단 자기계약
- `stc_02`: 15
- `sta_collectFP00`: 진행상태
- `stc_07`: 15
- `stc_08`: 15
- `sta_collectFP01`: 사유서
- `stc_10`: 15
- `sta_collectFP02`: 소멸월조회
- `stc_11`: 15
- `stc_12`: 15
- `stc_16`: 15
- `stc_00`: 5
- `stc_06`: 15
- `sta_collectFP03`: 패널티
- `sta_collectFP04`: 증권번호
- `sta_collectFP05`: 관심계약 등록여부
- `sta_collectFP07`: 인사유의자 등록여부
- `stc_17`: 15
- `stc_18`: 15
- `stc_19`: 15
- `stc_20`: 15
- `stc_21`: 15
- `stc_22`: 15
- `stc_24`: 15
- `stc_25`: 20
- `sta_collectFP06`: 보험사
- _... and 9 more_

### Input Controls (10)
- **Edit** (3): edt_SawonCd, edt_SawonNm, Edit01
- **Combo** (7): cbo_YN02, cbo_YN00, cbo_YN01, cbo_YN03, cbo_YN04, cbo_YN05, cbo_YN06

### Combo/Radio Options
- **cbo_YN02** (Combo): - 전체 - | Y=해당 | N=미해당
- **cbo_YN03** (Combo): - 전체 - | 1=제출 | 2=미제출
- **cbo_YN04** (Combo): - 전체 - | 1=해당 | 2=미해당
- **cbo_YN05** (Combo): - 전체 - | 1=등록 | 2=미등록
- **cbo_YN06** (Combo): - 전체 - | 1=등록 | 2=미등록

### UI ↔ Dataset Bindings (2)
- `div_search.edt_SawonCd.value` ↔ `ds_input.관련사원코드`
- `div_search.edt_SawonNm.value` ↔ `ds_input.사원명`

### Grid Columns

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사유서 업로드 | 사유서파일명 |  |
| 2 | RMS등급 | RMS등급 |  |
| 3 | 전전월고액
 미유건여부 | 전전월고액미유건여부 |  |
| 4 | 직전월고액
 미유건여부 | 직전월고액미유건여부 |  |
| 5 | 관련사원 | 사업단 |  |
| 5 | 사업단 | 사업단 |  |
| 6 | 지점 | 지점 |  |
| 7 | 사원코드 | 사원코드 |  |
| 8 | 사원명 | 사원명 |  |
| 9 | 입사일 | 입사일 |  |
| 10 | 퇴사일 | 퇴사일 |  |
| 11 | 계약정보 | 보험사코드 |  |
| 11 | 보험사 | 보험사코드 |  |
| 12 | 증권번호 | 증권번호 |  |
| 13 | 보종 | 보종 |  |
| 14 | 보험료 | 보험료 |  |
| 15 | 회차 | 회차 |  |
| 16 | 계약자 | 계약자 |  |
| 17 | 피보험자 | 피보험자 |  |
| 18 | 최종납입월 | 최종납입월 |  |
| 19 | 계약상태 | 계약상태 |  |
| 20 | 수금상태 | 수금상태 |  |
| 21 | 계약일 | 계약일 |  |
| 22 | 소멸월 | 소멸년월 |  |
| 23 | 납입주기 | 납입주기 |  |
| 24 | 상품명 | 상품명 |  |
| 25 | 모집인 | 모집인 |  |
| 26 | 수금인 | 수금인 |  |
| 27 | 집중모니터링선정여부 | 관심계약여부 |  |
| 27 | 관심계약 | 관심계약여부 |  |
| 28 | 인사유의자 | 인사유의자여부 |  |
| 29 | 사업단 자기계약 | 자동추출결과 |  |
| 29 | 자동추출결과 | 자동추출결과 |  |
| 30 | 자기계약여부 | 자기계약여부 |  |
| 31 | 패널티 | 패널티 |  |
|  | 진행상태 | 진행상태 |  |

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 진행상태 | 진행상태 |  |
| 2 | 사유서 업로드 | 사유서파일명 |  |
| 6 | RMS등급 | RMS등급 |  |
| 7 | 전전월고액
 미유건여부 | 전전월고액미유건여부 |  |
| 8 | 직전월고액
 미유건여부 | 직전월고액미유건여부 |  |
| 9 | 관련사원 | 사업단 |  |
| 9 | 사업단 | 사업단 |  |
| 10 | 지점 | 지점 |  |
| 11 | 사원코드 | 사원코드 |  |
| 12 | 사원명 | 사원명 |  |
| 14 | 입사일 | 입사일 |  |
| 15 | 퇴사일 | 퇴사일 |  |
| 16 | 계약정보 | 보험사코드 |  |
| 16 | 보험사 | 보험사코드 |  |
| 17 | 증권번호 | 증권번호 |  |
| 18 | 생손보구분 | 생손보구분 |  |
| 19 | 중분류 | 중분류 |  |
| 20 | 보험료 | 보험료 |  |
| 21 | 회차 | 회차 |  |
| 22 | 계약자 | 계약자 |  |
| 23 | 피보험자 | 피보험자 |  |
| 24 | 최종납입월 | 최종납입월 |  |
| 25 | 계약상태 | 계약상태 |  |
| 26 | 수금상태 | 수금상태 |  |
| 27 | 계약일 | 계약일 |  |
| 28 | 소멸월 | 소멸년월 |  |
| 29 | 납입주기 | 납입주기 |  |
| 30 | 상품명 | 상품명 |  |
| 31 | 모집인 | 모집인 |  |
| 32 | 수금인 | 수금인 |  |
| 33 | 집중모니터링선정여부 | 관심계약여부 |  |
| 33 | 관심계약 | 관심계약여부 |  |
| 34 | 인사유의자 | 인사유의자여부 |  |
| 35 | 사업단 자기계약 | 자동추출결과 |  |
| 35 | 자동추출결과 | 자동추출결과 |  |
| 36 | 자기계약여부 | 자기계약여부 |  |
| 37 | 패널티 | 패널티 |  |
|  |  | CHK |  |

### Buttons (12)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_05`: **고액미유지건 추출** → `div_search_Button00_onclick`
- `btn_04`: **고액계약미유지사유서 (다운받기)** → `btn_ExcelFormDown_onclick`
- `btn_03`: **본사승인 처리** → `Button00_onclick`
- `btn_06`: **사업단승인 처리** → `Button00_onclick`
- `btn_07`: **사유서 일괄 다운로드** → `btn_making_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[required]** `Base.isEmpty(fileNm)` → 다운로드할 사유서 파일이 없습니다.
- **[business]** `!rtn` → 다운로드중 오류 발생\n
- **[business]** `!rtn` → 다운로드중 오류 발생\n
