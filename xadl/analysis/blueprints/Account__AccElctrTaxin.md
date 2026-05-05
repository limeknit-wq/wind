# Account\AccElctrTaxin.xfdl

## API Calls (8)

**1. line 120** — callback: `fn_afterSearch`
- args: `"DB명="+gv_DB`
- inDatasets: ds_in_list=ds_in_list
- outDatasets: ds_saup_file=ds_out_list

**2. line 135** — callback: `fn_afterSearch`
- args: `"DB명="+gv_DB`
- inDatasets: ds_in_list=ds_in_list
- outDatasets: fv_curDs+"=ds_out_list"

**3. line 216** — callback: `fn_afterSave`
- args: `"탭구분="+fv_tabGbn`
- inDatasets: ds_input=ds_saup_file:A

**4. line 244** — callback: `fn_afterSave`
- args: `"탭구분="+fv_tabGbn`
- inDatasets: ds_in_list="+fv_curDs+":A

**5. line 511** — callback: `fn_afterSearch2`
- args: `"DB명="+gv_DB`
- outDatasets: ds_bonbuCd=ds_out_bonbu

**6. line 646** — callback: `fn_afterSave`
- inDatasets: ds_in_ad=ds_in_list:U

**7. line 1010** — callback: `fn_afterSaveFile`
- inDatasets: ds_input=ds_saup_file:U

**8. line 1028** — callback: `fn_afterSaveFile`
- inDatasets: ds_input=ds_saup_file:U

## DTOs (Datasets)

### `ds_Bonbu` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_Jijum` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_Jisa` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_Team` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_bonbuCd` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 100 |

### `ds_bonbuCd2` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 100 |

### `ds_gbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_gds_UserInfo` (14 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 100 |
| 사원명 | STRING | 100 |
| 권한코드 | STRING | 100 |
| 권한 | STRING | 100 |
| 본부코드 | STRING | 100 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 100 |
| 지사명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 100 |
| 팀코드 | STRING | 256 |
| 팀명 | STRING | 100 |
| 버전 | STRING | 100 |
| 디비 | STRING | 256 |

### `ds_in_list` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 탭구분 | STRING | 20 |
| 확정년월 | STRING | 6 |
| 점포코드 | STRING | 10 |
| 시작년월 | STRING | 6 |
| 종료년월 | STRING | 6 |

### `ds_saup_file` (7 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 확정년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 파일명 | STRING | 256 |
| 파일경로 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_tab1_excel` (35 cols)

| Column | Type | Size |
|---|---|---|
| 사업단 | STRING | 256 |
| 계산서구분 | STRING | 10 |
| 작성일자 | STRING | 10 |
| 승인번호 | STRING | 50 |
| 발급일자 | STRING | 10 |
| 전송일자 | STRING | 10 |
| 공급자사업자등록번호 | STRING | 30 |
| 공급자_종사업장번호 | STRING | 30 |
| 공급자_상호 | STRING | 100 |
| 공급자_대표자명 | STRING | 50 |
| 공급자_주소 | STRING | 15 |
| 공급받는자사업자등록번호 | STRING | 30 |
| 공급받는자_종사업장번호 | STRING | 30 |
| 공급받는자_상호 | STRING | 30 |
| 공급받는자_대표자명 | STRING | 30 |
| 공급받는자_주소 | STRING | 30 |
| 합계금액 | BIGDECIMAL | 20 |
| 공급가액 | BIGDECIMAL | 20 |
| 세액 | BIGDECIMAL | 20 |
| 전자세금계산서분류 | STRING | 50 |
| 전자세금계산서종류 | STRING | 50 |
| 발급유형 | STRING | 50 |
| 비고 | STRING | 200 |
| 영수청구구분 | STRING | 30 |
| 공급자_이메일 | STRING | 50 |
| 공급받는자_이메일1 | STRING | 50 |
| 공급받는자_이메일2 | STRING | 50 |
| 품목일자 | STRING | 10 |
| 품목명 | STRING | 100 |
| 품목규격 | STRING | 50 |
| 품목수량 | INT | 11 |
| 품목단가 | BIGDECIMAL | 20 |
| 품목공급가액 | BIGDECIMAL | 20 |
| 품목세액 | BIGDECIMAL | 20 |
| 품목비고 | STRING | 200 |

### `ds_tab1_list` (39 cols)

| Column | Type | Size |
|---|---|---|
| 사업단 | STRING | 256 |
| 계산서구분 | STRING | 256 |
| 작성일자 | STRING | 10 |
| 승인번호 | STRING | 50 |
| 발급일자 | STRING | 10 |
| 전송일자 | STRING | 10 |
| 공급자사업자등록번호 | STRING | 30 |
| 공급자_종사업장번호 | STRING | 30 |
| 공급자_상호 | STRING | 100 |
| 공급자_대표자명 | STRING | 50 |
| 공급자_주소 | STRING | 200 |
| 공급받는자사업자등록번호 | STRING | 30 |
| 공급받는자_종사업장번호 | STRING | 30 |
| 공급받는자_상호 | STRING | 30 |
| 공급받는자_대표자명 | STRING | 30 |
| 공급받는자_주소 | STRING | 200 |
| 합계금액 | BIGDECIMAL | 20 |
| 공급가액 | BIGDECIMAL | 20 |
| 세액 | BIGDECIMAL | 20 |
| 전자세금계산서분류 | STRING | 50 |
| 전자세금계산서종류 | STRING | 50 |
| 발급유형 | STRING | 50 |
| 비고 | STRING | 200 |
| 영수청구구분 | STRING | 30 |
| 공급자_이메일 | STRING | 50 |
| 공급받는자_이메일1 | STRING | 50 |
| 공급받는자_이메일2 | STRING | 50 |
| 품목일자 | STRING | 10 |
| 품목명 | STRING | 100 |
| 품목규격 | STRING | 50 |
| 품목수량 | INT | 11 |
| 품목단가 | BIGDECIMAL | 20 |
| 품목공급가액 | BIGDECIMAL | 20 |
| 품목세액 | BIGDECIMAL | 20 |
| 품목비고 | STRING | 200 |
| 일련번호 | BIGDECIMAL | 20 |
| 점포코드 | STRING | 10 |
| 체크 | STRING | 256 |
| 확정년월 | STRING | 256 |

### `ds_tab2_excel` (35 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | BIGDECIMAL | 20 |
| 확정년월 | STRING | 6 |
| 작성일자 | STRING | 10 |
| 승인번호 | STRING | 50 |
| 발급일자 | STRING | 10 |
| 전송일자 | STRING | 10 |
| 공급자사업자등록번호 | STRING | 30 |
| 공급자_종사업장번호 | STRING | 30 |
| 공급자_상호 | STRING | 100 |
| 공급자_대표자명 | STRING | 50 |
| 공급자_주소 | STRING | 15 |
| 공급받는자사업자등록번호 | STRING | 30 |
| 공급받는자_종사업장번호 | STRING | 30 |
| 공급받는자_상호 | STRING | 30 |
| 공급받는자_대표자명 | STRING | 30 |
| 공급받는자_주소 | STRING | 30 |
| 합계금액 | BIGDECIMAL | 20 |
| 공급가액 | BIGDECIMAL | 20 |
| 세액 | BIGDECIMAL | 20 |
| 전자세금계산서분류 | STRING | 50 |
| 전자세금계산서종류 | STRING | 50 |
| 발급유형 | STRING | 50 |
| 비고 | STRING | 200 |
| 영수청구구분 | STRING | 30 |
| 공급자_이메일 | STRING | 50 |
| 공급받는자_이메일1 | STRING | 50 |
| 공급받는자_이메일2 | STRING | 50 |
| 품목일자 | STRING | 10 |
| 품목명 | STRING | 100 |
| 품목규격 | STRING | 50 |
| 품목수량 | INT | 11 |
| 품목단가 | BIGDECIMAL | 20 |
| 품목공급가액 | BIGDECIMAL | 20 |
| 품목세액 | BIGDECIMAL | 20 |
| 품목비고 | STRING | 200 |

### `ds_tab2_list` (39 cols)

| Column | Type | Size |
|---|---|---|
| 계산서구분 | STRING | 256 |
| 작성일자 | STRING | 10 |
| 승인번호 | STRING | 50 |
| 발급일자 | STRING | 10 |
| 전송일자 | STRING | 10 |
| 공급자사업자등록번호 | STRING | 30 |
| 공급자_종사업장번호 | STRING | 30 |
| 공급자_상호 | STRING | 100 |
| 공급자_대표자명 | STRING | 50 |
| 공급자_주소 | STRING | 200 |
| 공급받는자사업자등록번호 | STRING | 30 |
| 공급받는자_종사업장번호 | STRING | 30 |
| 공급받는자_상호 | STRING | 30 |
| 공급받는자_대표자명 | STRING | 30 |
| 공급받는자_주소 | STRING | 200 |
| 합계금액 | BIGDECIMAL | 20 |
| 공급가액 | BIGDECIMAL | 20 |
| 세액 | BIGDECIMAL | 20 |
| 전자세금계산서분류 | STRING | 50 |
| 전자세금계산서종류 | STRING | 50 |
| 발급유형 | STRING | 50 |
| 비고 | STRING | 200 |
| 영수청구구분 | STRING | 30 |
| 공급자_이메일 | STRING | 50 |
| 공급받는자_이메일1 | STRING | 50 |
| 공급받는자_이메일2 | STRING | 50 |
| 품목일자 | STRING | 10 |
| 품목명 | STRING | 100 |
| 품목규격 | STRING | 50 |
| 품목수량 | INT | 11 |
| 품목단가 | BIGDECIMAL | 20 |
| 품목공급가액 | BIGDECIMAL | 20 |
| 품목세액 | BIGDECIMAL | 20 |
| 품목비고 | STRING | 200 |
| 일련번호 | BIGDECIMAL | 20 |
| 점포코드 | STRING | 10 |
| 확정년월 | STRING | 256 |
| 체크 | STRING | 256 |
| 사업단 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (25)
- `stc_40`: 15
- `stc_04`: 10
- `sta_FPCode`: 확정년월(업로드시,기준)
- `stc_05`: 15
- `stc_11`: 20
- `stc_12`: 10
- `stc_13`: 15
- `stc_00`: 15
- `sta_FPCode00`: 구간검색
- `stc_01`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `Static00`: 엑셀 업로드시 그리드
- `Static01`: 엑셀 양식 그리드
- `sta_dept01`: 계산서구분(필터)
- `Static02`: 본사업로드 후, 사업단 담당자 사업단 선택저장
- `stc_16`: 15
- `stc_00`: 3
- `Static00`: 엑셀 업로드시 그리드
- `Static01`: 엑셀 양식 그리드
- `sta_dept01`: 소속사업단
- `Static02`: 사업단용 업로드 양식을 받아서 올리세요
- `sta_dept00`: 계산서구분(필터)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_16`: 15
- `sta_dept01`: 소속사업단

### Input Controls (2)
- **Combo** (2): Combo00, Combo00

### Combo/Radio Options
- **Combo00** (Combo): - 선택 - | 전자=전자 | 종이=종이 | - 선택 - | 전자=전자 | 종이=종이

### UI ↔ Dataset Bindings (57)
- `edt_cdProgram.value` ↔ `ds_list.CD_PROGRAM`
- `cbo_cdParent.value` ↔ `ds_list.CD_PARENT`
- `cbo_cdProgramGbn.value` ↔ `ds_list.CD_PROGRAMGBN`
- `edt_nmProgram.value` ↔ `ds_list.NM_PROGRAM`
- `edt_noLevel.value` ↔ `ds_list.NO_LEVEL`
- `edt_url.value` ↔ `ds_list.URL`
- `chk_ynUse.value` ↔ `ds_list.YN_USE`
- `edt_btn01Nm.value` ↔ `ds_list.BTN_NAM_01`
- `chk_btnYn01.value` ↔ `ds_list.BTN_YN_01`
- `edt_btn02Nm.value` ↔ `ds_list.BTN_NAM_02`
- `chk_btnYn02.value` ↔ `ds_list.BTN_YN_02`
- `edt_btn03Nm.value` ↔ `ds_list.BTN_NAM_03`
- `chk_btnYn03.value` ↔ `ds_list.BTN_YN_03`
- `edt_btn04Nm.value` ↔ `ds_list.BTN_NAM_04`
- `chk_btnYn04.value` ↔ `ds_list.BTN_YN_04`
- `edt_btn05Nm.value` ↔ `ds_list.BTN_NAM_05`
- `chk_btnYn05.value` ↔ `ds_list.BTN_YN_05`
- `edt_btn06Nm.value` ↔ `ds_list.BTN_NAM_06`
- `chk_btnYn06.value` ↔ `ds_list.BTN_YN_06`
- `edt_btn07Nm.value` ↔ `ds_list.BTN_NAM_07`
- `chk_btnYn07.value` ↔ `ds_list.BTN_YN_07`
- `edt_btn08Nm.value` ↔ `ds_list.BTN_NAM_08`
- `chk_btnYn08.value` ↔ `ds_list.BTN_YN_08`
- `edt_btn09Nm.value` ↔ `ds_list.BTN_NAM_09`
- `chk_btnYn09.value` ↔ `ds_list.BTN_YN_09`
- `edt_btn10Nm.value` ↔ `ds_list.BTN_NAM_10`
- `chk_btnYn10.value` ↔ `ds_list.BTN_YN_10`
- `edt_btn11Nm.value` ↔ `ds_list.BTN_NAM_11`
- `chk_btnYn11.value` ↔ `ds_list.BTN_YN_11`
- `edt_btn12Nm.value` ↔ `ds_list.BTN_NAM_12`
- _... and 27 more_

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 계산서구분 | 작성일자 |  |
| 1 | 작성일자 | 작성일자 |  |
| 2 | 작성일자 | 승인번호 |  |
| 2 | 승인번호 | 승인번호 |  |
| 3 | 승인번호 | 발급일자 |  |
| 3 | 발급일자 | 발급일자 |  |
| 4 | 발급일자 | 전송일자 |  |
| 4 | 전송일자 | 전송일자 |  |
| 5 | 전송일자 | 공급자사업자등록번호 |  |
| 5 | 공급자사업자등록번호 | 공급자사업자등록번호 |  |
| 6 | 공급자사업자등록번호 | 공급자_종사업장번호 |  |
| 6 | 공급자_종사업장번호 | 공급자_종사업장번호 |  |
| 7 | 공급자_종사업장번호 | 공급자_상호 |  |
| 7 | 공급자_상호 | 공급자_상호 |  |
| 8 | 공급자_상호 | 공급자_대표자명 |  |
| 8 | 공급자_대표자명 | 공급자_대표자명 |  |
| 9 | 공급자_대표자명 | 공급자_주소 |  |
| 9 | 공급자_주소 | 공급자_주소 |  |
| 10 | 공급자_주소 | 공급받는자사업자등록번호 |  |
| 10 | 공급받는자사업자등록번호 | 공급받는자사업자등록번호 |  |
| 11 | 공급받는자사업자등록번호 | 공급받는자_종사업장번호 |  |
| 11 | 공급받는자_종사업장번호 | 공급받는자_종사업장번호 |  |
| 12 | 공급받는자_종사업장번호 | 공급받는자_상호 |  |
| 12 | 공급받는자_상호 | 공급받는자_상호 |  |
| 13 | 공급받는자_상호 | 공급받는자_대표자명 |  |
| 13 | 공급받는자_대표자명 | 공급받는자_대표자명 |  |
| 14 | 공급받는자_대표자명 | 공급받는자_주소 |  |
| 14 | 공급받는자_주소 | 공급받는자_주소 |  |
| 15 | 공급받는자_주소 | 합계금액 |  |
| 15 | 합계금액 | 합계금액 |  |
| 16 | 합계금액 | 공급가액 |  |
| 16 | 공급가액 | 공급가액 |  |
| 17 | 공급가액 | 세액 |  |
| 17 | 세액 | 세액 |  |
| 18 | 세액 | 전자세금계산서분류 |  |
| 18 | 전자세금계산서분류 | 전자세금계산서분류 |  |
| 19 | 전자세금계산서분류 | 전자세금계산서종류 |  |
| 19 | 전자세금계산서종류 | 전자세금계산서종류 |  |
| 20 | 전자세금계산서종류 | 발급유형 |  |
| 20 | 발급유형 | 발급유형 |  |
| 21 | 발급유형 | 비고 |  |
| 21 | 비고 | 비고 |  |
| 22 | 비고 | 영수청구구분 |  |
| 22 | 영수청구구분 | 영수청구구분 |  |
| 23 | 영수청구구분 | 공급자_이메일 |  |
| 23 | 공급자_이메일 | 공급자_이메일 |  |
| 24 | 공급자_이메일 | 공급받는자_이메일1 |  |
| 24 | 공급받는자_이메일1 | 공급받는자_이메일1 |  |
| 25 | 공급받는자_이메일1 | 공급받는자_이메일2 |  |
| 25 | 공급받는자_이메일2 | 공급받는자_이메일2 |  |
| 26 | 공급받는자_이메일2 | 품목일자 |  |
| 26 | 품목일자 | 품목일자 |  |
| 27 | 품목일자 | 품목명 |  |
| 27 | 품목명 | 품목명 |  |
| 28 | 품목명 | 품목규격 |  |
| 28 | 품목규격 | 품목규격 |  |
| 29 | 품목규격 | 품목수량 |  |
| 29 | 품목수량 | 품목수량 |  |
| 30 | 품목수량 | 품목단가 |  |
| 30 | 품목단가 | 품목단가 |  |
| 31 | 품목단가 | 품목공급가액 |  |
| 31 | 품목공급가액 | 품목공급가액 |  |
| 32 | 품목공급가액 | 품목세액 |  |
| 32 | 품목세액 | 품목세액 |  |
| 33 | 품목세액 | 품목비고 |  |
| 33 | 품목비고 | 품목비고 |  |
| 34 | 품목비고 | 품목비고 |  |
|  | 사업단 | 계산서구분 |  |
|  | 계산서구분 | 계산서구분 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단 | 확정년월 |  |
| 1 | 사업단 | 확정년월 |  |
| 1 | 확정년월 | 확정년월 |  |
| 2 | 계산서구분 | 파일명 |  |
| 2 | 계산서구분 | 파일명 |  |
| 2 | 파일 첨부 | 파일명 |  |
| 3 | 작성일자 | 등록 |  |
| 3 | 작성일자 | 등록 |  |
| 4 | 승인번호 | 비고 |  |
| 4 | 승인번호 | 비고 |  |
| 4 | 비고 | 비고 |  |
| 5 | 발급일자 | 발급일자 |  |
| 5 | 발급일자 | 발급일자 |  |
| 6 | 전송일자 | 전송일자 |  |
| 6 | 전송일자 | 전송일자 |  |
| 7 | 공급자사업자등록번호 | 공급자사업자등록번호 |  |
| 7 | 공급자사업자등록번호 | 공급자사업자등록번호 |  |
| 8 | 공급자_종사업장번호 | 공급자_종사업장번호 |  |
| 8 | 공급자_종사업장번호 | 공급자_종사업장번호 |  |
| 9 | 공급자_상호 | 공급자_상호 |  |
| 9 | 공급자_상호 | 공급자_상호 |  |
| 10 | 공급자_대표자명 | 공급자_대표자명 |  |
| 10 | 공급자_대표자명 | 공급자_대표자명 |  |
| 11 | 공급자_주소 | 공급자_주소 |  |
| 11 | 공급자_주소 | 공급자_주소 |  |
| 12 | 공급받는자사업자등록번호 | 공급받는자사업자등록번호 |  |
| 12 | 공급받는자사업자등록번호 | 공급받는자사업자등록번호 |  |
| 13 | 공급받는자_종사업장번호 | 공급받는자_종사업장번호 |  |
| 13 | 공급받는자_종사업장번호 | 공급받는자_종사업장번호 |  |
| 14 | 공급받는자_상호 | 공급받는자_상호 |  |
| 14 | 공급받는자_상호 | 공급받는자_상호 |  |
| 15 | 공급받는자_대표자명 | 공급받는자_대표자명 |  |
| 15 | 공급받는자_대표자명 | 공급받는자_대표자명 |  |
| 16 | 공급받는자_주소 | 공급받는자_주소 |  |
| 16 | 공급받는자_주소 | 공급받는자_주소 |  |
| 17 | 합계금액 | 합계금액 |  |
| 17 | 합계금액 | 합계금액 |  |
| 18 | 공급가액 | 공급가액 |  |
| 18 | 공급가액 | 공급가액 |  |
| 19 | 세액 | 세액 |  |
| 19 | 세액 | 세액 |  |
| 20 | 전자세금계산서분류 | 전자세금계산서분류 |  |
| 20 | 전자세금계산서분류 | 전자세금계산서분류 |  |
| 21 | 전자세금계산서종류 | 전자세금계산서종류 |  |
| 21 | 전자세금계산서종류 | 전자세금계산서종류 |  |
| 22 | 발급유형 | 발급유형 |  |
| 22 | 발급유형 | 발급유형 |  |
| 23 | 비고 | 비고 |  |
| 23 | 비고 | 비고 |  |
| 24 | 영수청구구분 | 영수청구구분 |  |
| 24 | 영수청구구분 | 영수청구구분 |  |
| 25 | 공급자_이메일 | 공급자_이메일 |  |
| 25 | 공급자_이메일 | 공급자_이메일 |  |
| 26 | 공급받는자_이메일1 | 공급받는자_이메일1 |  |
| 26 | 공급받는자_이메일1 | 공급받는자_이메일1 |  |
| 27 | 공급받는자_이메일2 | 공급받는자_이메일2 |  |
| 27 | 공급받는자_이메일2 | 공급받는자_이메일2 |  |
| 28 | 품목일자 | 품목일자 |  |
| 28 | 품목일자 | 품목일자 |  |
| 29 | 품목명 | 품목명 |  |
| 29 | 품목명 | 품목명 |  |
| 30 | 품목규격 | 품목규격 |  |
| 30 | 품목규격 | 품목규격 |  |
| 31 | 품목수량 | 품목수량 |  |
| 31 | 품목수량 | 품목수량 |  |
| 32 | 품목단가 | 품목단가 |  |
| 32 | 품목단가 | 품목단가 |  |
| 33 | 품목공급가액 | 품목공급가액 |  |
| 33 | 품목공급가액 | 품목공급가액 |  |
| 34 | 품목세액 | 품목세액 |  |
| 34 | 품목세액 | 품목세액 |  |
| 35 | 품목비고 | 품목비고 |  |
| 35 | 품목비고 | 품목비고 |  |
|  | 확정년월 | 점포코드 |  |
|  | 확정년월 | 점포코드 |  |
|  | 사업단 | 점포코드 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단 | 점포코드 |  |
| 1 | 사업단 | 점포코드 |  |
| 2 | 계산서구분 | 계산서구분 |  |
| 2 | 계산서구분 | 계산서구분 |  |
| 3 | 작성일자 | 작성일자 |  |
| 3 | 작성일자 | 작성일자 |  |
| 4 | 승인번호 | 승인번호 |  |
| 4 | 승인번호 | 승인번호 |  |
| 5 | 발급일자 | 발급일자 |  |
| 5 | 발급일자 | 발급일자 |  |
| 6 | 전송일자 | 전송일자 |  |
| 6 | 전송일자 | 전송일자 |  |
| 7 | 공급자사업자등록번호 | 공급자사업자등록번호 |  |
| 7 | 공급자사업자등록번호 | 공급자사업자등록번호 |  |
| 8 | 공급자_종사업장번호 | 공급자_종사업장번호 |  |
| 8 | 공급자_종사업장번호 | 공급자_종사업장번호 |  |
| 9 | 공급자_상호 | 공급자_상호 |  |
| 9 | 공급자_상호 | 공급자_상호 |  |
| 10 | 공급자_대표자명 | 공급자_대표자명 |  |
| 10 | 공급자_대표자명 | 공급자_대표자명 |  |
| 11 | 공급자_주소 | 공급자_주소 |  |
| 11 | 공급자_주소 | 공급자_주소 |  |
| 12 | 공급받는자사업자등록번호 | 공급받는자사업자등록번호 |  |
| 12 | 공급받는자사업자등록번호 | 공급받는자사업자등록번호 |  |
| 13 | 공급받는자_종사업장번호 | 공급받는자_종사업장번호 |  |
| 13 | 공급받는자_종사업장번호 | 공급받는자_종사업장번호 |  |
| 14 | 공급받는자_상호 | 공급받는자_상호 |  |
| 14 | 공급받는자_상호 | 공급받는자_상호 |  |
| 15 | 공급받는자_대표자명 | 공급받는자_대표자명 |  |
| 15 | 공급받는자_대표자명 | 공급받는자_대표자명 |  |
| 16 | 공급받는자_주소 | 공급받는자_주소 |  |
| 16 | 공급받는자_주소 | 공급받는자_주소 |  |
| 17 | 합계금액 | 합계금액 |  |
| 17 | 합계금액 | 합계금액 |  |
| 18 | 공급가액 | 공급가액 |  |
| 18 | 공급가액 | 공급가액 |  |
| 19 | 세액 | 세액 |  |
| 19 | 세액 | 세액 |  |
| 20 | 전자세금계산서분류 | 전자세금계산서분류 |  |
| 20 | 전자세금계산서분류 | 전자세금계산서분류 |  |
| 21 | 전자세금계산서종류 | 전자세금계산서종류 |  |
| 21 | 전자세금계산서종류 | 전자세금계산서종류 |  |
| 22 | 발급유형 | 발급유형 |  |
| 22 | 발급유형 | 발급유형 |  |
| 23 | 비고 | 비고 |  |
| 23 | 비고 | 비고 |  |
| 24 | 영수청구구분 | 영수청구구분 |  |
| 24 | 영수청구구분 | 영수청구구분 |  |
| 25 | 공급자_이메일 | 공급자_이메일 |  |
| 25 | 공급자_이메일 | 공급자_이메일 |  |
| 26 | 공급받는자_이메일1 | 공급받는자_이메일1 |  |
| 26 | 공급받는자_이메일1 | 공급받는자_이메일1 |  |
| 27 | 공급받는자_이메일2 | 공급받는자_이메일2 |  |
| 27 | 공급받는자_이메일2 | 공급받는자_이메일2 |  |
| 28 | 품목일자 | 품목일자 |  |
| 28 | 품목일자 | 품목일자 |  |
| 29 | 품목명 | 품목명 |  |
| 29 | 품목명 | 품목명 |  |
| 30 | 품목규격 | 품목규격 |  |
| 30 | 품목규격 | 품목규격 |  |
| 31 | 품목수량 | 품목수량 |  |
| 31 | 품목수량 | 품목수량 |  |
| 32 | 품목단가 | 품목단가 |  |
| 32 | 품목단가 | 품목단가 |  |
| 33 | 품목공급가액 | 품목공급가액 |  |
| 33 | 품목공급가액 | 품목공급가액 |  |
| 34 | 품목세액 | 품목세액 |  |
| 34 | 품목세액 | 품목세액 |  |
| 35 | 품목비고 | 품목비고 |  |
| 35 | 품목비고 | 품목비고 |  |
|  | 확정년월 | 확정년월 |  |
|  | 확정년월 | 확정년월 |  |

### Buttons (19)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_05`: **전체삭제** → `fn_allDelete`
- `btn_12`: **1. 저장전,승인번호 중복체크** → `Tab00_tabpage1_Button00_onclick`
- `btn_04`: **엑셀파일열기** → `Tab00_tabpage1_btn_ExcelUP_onclick`
- `btn_03`: **양식다운로드** → `Tab00_tabpage1_btn_ExcelFormDown_onclick`
- `btn_01`: **행추가** → `Tab00_tabpage1_Button01_onclick`
- `btn_02`: **행삭제** → `Tab00_tabpage1_Button02_onclick`
- `Button00`: **1. 저장전,승인번호 중복체크** → `Tab00_tabpage2_Button00_onclick`
- `btn_09`: **엑셀파일열기** → `Tab00_tabpage1_btn_ExcelUP_onclick`
- `btn_08`: **양식다운로드** → `Tab00_tabpage1_btn_ExcelFormDown_onclick`
- `btn_06`: **행추가** → `Tab00_tabpage2_Button01_onclick`
- `btn_07`: **행삭제** → `Tab00_tabpage1_Button03_onclick`
- `btn_10`: **행추가** → `Tab00_tabpage3_Button01_onclick`
- `btn_11`: **행삭제** → `Tab00_tabpage3_Button02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[business]** `nFileNM == ''` → 파일이 없습니다 !
- **[business]** `vFile_up` → 파일 업로드 오류
