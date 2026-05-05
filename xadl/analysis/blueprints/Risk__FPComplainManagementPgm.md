# Risk\FPComplainManagementPgm.xfdl

## API Calls (3)

**1. line 140** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 185** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 212** — callback: `fn_afterSave`
- args: `승인여부='Y'`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_input` (15 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 20 |
| 민원인 | STRING | 256 |
| 시작일자 | STRING | 16 |
| 종료일자 | STRING | 16 |
| 접수처명 | STRING | 256 |
| 진행상태 | STRING | 256 |
| 처리결과 | STRING | 256 |
| 증권번호 | STRING | 20 |
| 사원명 | STRING | 256 |
| 관련사원코드 | STRING | 256 |
| 민원구분 | STRING | 256 |
| 민원유형_대분류 | STRING | 256 |
| 민원유형_소분류 | STRING | 256 |
| 등록자사업단코드 | STRING | 256 |
| 로그인사원코드 | STRING | 256 |

### `ds_list` (63 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보종코드 | STRING | 256 |
| 실보험료 | STRING | 256 |
| 최종납입회차 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 주피보험자명 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 상품명 | STRING | 256 |
| 모집인사원코드 | STRING | 256 |
| 모집인사원명 | STRING | 256 |
| 모집인사업단 | STRING | 256 |
| 모집인본부 | STRING | 256 |
| 모집인지점 | STRING | 256 |
| 모집인연락처 | STRING | 256 |
| 수금인사원코드 | STRING | 256 |
| 수금인사원명 | STRING | 256 |
| 수금인사업단 | STRING | 256 |
| 수금인본부 | STRING | 256 |
| 수금인지점 | STRING | 256 |
| 모집인위촉일 | STRING | 256 |
| 모집인해촉일 | STRING | 256 |
| 모집인본부장 | STRING | 256 |
| 모집인지점장 | STRING | 256 |
| 수금인위촉일 | STRING | 256 |
| 수금인해촉일 | STRING | 256 |
| 관련임직원재정보증사항 | STRING | 256 |
| 접수번호 | STRING | 20 |
| 접수일 | STRING | 8 |
| 진행상태 | STRING | 10 |
| 제출기일 | STRING | 8 |
| 민원구분 | STRING | 10 |
| 민원유형_대분류 | STRING | 10 |
| 민원유형_소분류 | STRING | 10 |
| 민원유형_상세사유 | STRING | 256 |
| 민원인 | STRING | 10 |
| 요청내용 | STRING | 10 |
| 관련사원코드 | STRING | 10 |
| 사업단명 | STRING | 100 |
| 사원명 | STRING | 50 |
| 등록자 | STRING | 50 |
| 담당사원코드 | STRING | 10 |
| 사업단담당자 | STRING | 50 |
| 접수처명 | STRING | 50 |
| 접수경로 | STRING | 10 |
| 접수처담당자 | STRING | 256 |
| 처리결과 | STRING | 10 |
| 종결일자 | STRING | 8 |
| 접수서류첨부파일 | STRING | 256 |
| 비고 | STRING | 100 |
| 담당자 | STRING | 256 |
| 답변서등록일자 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 계약자 | STRING | 256 |
| 모집인 | STRING | 256 |
| 수금인 | STRING | 256 |
| 관련사원명 | STRING | 256 |
| 관련사원사업단명 | STRING | 256 |
| 사업단담당자전화번호 | STRING | 256 |
| 등록자사업단명 | STRING | 256 |
| color | STRING | 256 |

### `innerdataset` (12 cols)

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

## UI Components

### Labels (43)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 민원현황
- `stc_40`: 15
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_FP`: 관련임직원
- `stc_05`: 15
- `stc_08`: 15
- `stc_10`: 15
- `sta_riceiveDT`: 접수일자
- `stc_01`: 15
- `stc_03`: 20
- `stc_06`: 10
- `stc_07`: 20
- `stc_11`: 5
- `sta_dept00`: 민원인
- `stc_04`: 15
- `sta_state00`: 진행상태
- `sta_state01`: 처리결과
- `sta_state02`: 증권번호
- `stc_02`: 15
- `stc_00`: 15
- `sta_state03`: 접수처
- `stc_12`: 15
- `sta_state04`: 민원구분
- `stc_13`: 15
- `stc_14`: 15
- `stc_15`: 15
- `sta_state05`: 민원유형
- `stc_16`: 15
- `stc_17`: 15
- `sta_dept01`: 등록자 사업단
- `stc_18`: 15
- `stc_15`: 10
- `stc_00`: 15
- `stc_01`: 15
- `stc_02`: 15
- _... and 3 more_

### Input Controls (11)
- **Edit** (5): Edit00, Edit01, Edit02, edt_sawon_nm, edt_sawon_cd
- **Combo** (6): cbo_YN00, cbo_YN02, cbo_YN01, cbo_YN03, cbo_YN04, cbo_YN05

### Combo/Radio Options
- **cbo_YN05** (Combo): - 전체 - | 1=본사 | 2=본사아님

### UI ↔ Dataset Bindings (2)
- `div_search.edt_sawon_nm.value` ↔ `ds_input.사원명`
- `div_search.edt_sawon_cd.value` ↔ `ds_input.관련사원코드`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 접수번호 | 접수번호 |  |
| 2 | 접수일 | 접수일 |  |
| 3 | 진행상태 | 진행상태 |  |
| 4 | 제출기일 | 제출기일 |  |
| 5 | 처리결과 | 처리결과 |  |
| 6 | 종결일자 | 종결일자 |  |
| 7 | 사업단담당자 | 사업단담당자 |  |
| 8 | 민원구분 | 민원구분 |  |
| 9 | 민원유형 | 민원유형_대분류 |  |
| 9 | 대분류 | 민원유형_대분류 |  |
| 10 | 소분류 | 민원유형_소분류 |  |
| 11 | 민원인 | 민원인 |  |
| 12 | 요청내용 | 요청내용 |  |
| 13 | 관련임직원 | 사업단명 |  |
| 13 | 사업단명 | 사업단명 |  |
| 14 | 사원명 | 사원명 |  |
| 15 | 접수처명 | 접수처명 |  |
| 16 | 증권번호 | 증권번호 |  |
| 17 | 등록자 | 등록자사업단명 |  |
| 17 | 사업단명 | 등록자사업단명 |  |
| 18 | 사원명 | 등록자 |  |
| 19 | 접수경로 | 접수경로 |  |
| 20 | 비고 | 비고 |  |
|  |  | CHK |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 접수일 | 접수일 |  |
| 2 | 진행상태 | 진행상태 |  |
| 3 | 제출기일 | 제출기일 |  |
| 4 | 민원구분 | 민원구분 |  |
| 5 | 민원유형 | 민원유형_대분류 |  |
| 5 | 대분류 | 민원유형_대분류 |  |
| 6 | 소분류 | 민원유형_소분류 |  |
| 7 | 민원인 | 민원인 |  |
| 8 | 요청내용 | 요청내용 |  |
| 9 | 접수 | 접수처명 |  |
| 9 | 접수처명 | 접수처명 |  |
| 10 | 접수경로 | 접수경로 |  |
| 11 | 담당자 | 접수처담당자 |  |
| 12 | 처리결과 | 처리결과 |  |
| 13 | 답변서업로드일 | 답변서등록일자 |  |
| 14 | 종결일자 | 종결일자 |  |
| 15 | 관련임직원 | 사업단명 |  |
| 15 | 사업단명 | 사업단명 |  |
| 16 | 본부명 | 본부명 |  |
| 17 | 지점명 | 지점명 |  |
| 18 | 사원코드 | 관련사원코드 |  |
| 19 | 사원명 | 사원명 |  |
| 20 | 등록자 | 등록자사업단명 |  |
| 20 | 사업단명 | 등록자사업단명 |  |
| 21 | 등록자 | 등록자 |  |
| 22 | 사업단담당자 | 사업단담당자 |  |
| 23 | 계약정보 | 보험사 |  |
| 23 | 보험사 | 보험사 |  |
| 24 | 증권번호 | 증권번호 |  |
| 25 | 보종 | 보종 |  |
| 26 | 보험료 | 보험료 |  |
| 27 | 회차 | 회차 |  |
| 28 | 계약자 | 계약자 |  |
| 29 | 계약일자 | 계약일자 |  |
| 30 | 계약상태 | 계약상태 |  |
| 31 | 상품명 | 상품명 |  |
| 32 | 모집인 | 모집인 |  |
| 33 | 수금인 | 수금인 |  |
| 34 | 비고 | 비고 |  |
|  | 접수번호 | 접수번호 |  |

### Buttons (10)
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_03`: **본사승인 일괄 처리** → `Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
