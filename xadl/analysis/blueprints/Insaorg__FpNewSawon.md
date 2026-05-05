# Insaorg\FpNewSawon.xfdl

## API Calls (6)

**1. line 136** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output", ds_static=ds_output_static

**2. line 173** — callback: `fn_afterSearch_report`
- inDatasets: ds_input=ds_in_report
- outDatasets: ds_report=ds_output

**3. line 279** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input00
- outDatasets: ds_list=ds_output

**4. line 401** — callback: `fn_afterSearch`
- args: `"GBN=S 신청일련번호="+sSEQ +" 점포코드="+sCd_Dept`
- outDatasets: ds_list=ds_output

**5. line 448** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**6. line 613** — callback: `fn_after_approve`
- args: `"일련번호="+sSEQ`
- outDatasets: ds_approve_his=ds_output2

## DTOs (Datasets)

### `ds_approve_his` (6 cols)

| Column | Type | Size |
|---|---|---|
| 승인상태명 | STRING | 256 |
| 처리일자 | STRING | 256 |
| 신청_지점명 | STRING | 256 |
| 신청자 | STRING | 256 |
| 승인_지점명 | STRING | 256 |
| 승인자 | STRING | 256 |

### `ds_in_report` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 직상점포코드 | STRING | 256 |
| 멘토_사원코드 | STRING | 256 |
| 입사자_사원코드 | STRING | 256 |
| 조회구분 | STRING | 256 |
| 위촉예정일 | STRING | 256 |

### `ds_input` (12 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 조회시작일 | STRING | 256 |
| 조회종료일 | STRING | 256 |
| 직상점포 | STRING | 256 |
| 본사_진행상태 | STRING | 256 |
| 멘토_사원코드 | STRING | 256 |
| 멘토_사원명 | STRING | 256 |
| 입사자_사원코드 | STRING | 256 |
| 입사자_사원명 | STRING | 256 |
| 조회일자구분 | STRING | 256 |
| 조회구분 | STRING | 256 |
| 본사승인제외여부 | STRING | 256 |

### `ds_list` (61 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | INT | 256 |
| 신청일자 | STRING | 256 |
| 입사구분 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 경력 | STRING | 256 |
| 권한명 | STRING | 256 |
| 후보자 | STRING | 256 |
| 신청자명 | STRING | 256 |
| 신청자_사원코드 | STRING | 256 |
| 채널명 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 자택주소 | STRING | 256 |
| 자택주소상세 | STRING | 256 |
| 휴대폰번호 | STRING | 256 |
| 이메일 | STRING | 256 |
| 신용리스크 | STRING | 256 |
| 보증보험 | STRING | 256 |
| 보험사이동 | STRING | 256 |
| 보험업법위반 | STRING | 256 |
| 본사_승인완료일 | STRING | 256 |
| 본사_승인자 | STRING | 256 |
| 생보_구분 | STRING | 256 |
| 생보_등록일 | STRING | 256 |
| 손보_구분 | STRING | 256 |
| 손보_등록일 | STRING | 256 |
| 변액_합격일 | STRING | 256 |
| 변액_합격번호 | STRING | 256 |
| 지점승인 | STRING | 256 |
| 지점승인일 | STRING | 256 |
| 본사승인 | STRING | 256 |
| 본사승인일 | STRING | 256 |
| 승인상태 | STRING | 256 |
| 미결사유 | STRING | 256 |
| 위촉제한 | STRING | 256 |
| 교육수료 | STRING | 256 |
| 교육수료일 | STRING | 256 |
| 생보협회_구분 | STRING | 256 |
| 재정보증_연대보증인1 | STRING | 256 |
| 재정보증_연대보증인2 | STRING | 256 |
| MLK지사코드 | STRING | 256 |
| 생년월일 | STRING | 6 |
| 재위촉여부 | STRING | 2 |
| 위촉기준미달여부 | STRING | 1 |
| 위촉기준미달항목 | STRING | 39 |
| 보증보험가입여부 | STRING | 1 |
| 분급대상여부 | STRING | 1 |
| 현재_년월일 | STRING | 17 |
| 협회_고유번호 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본사_진행상태 | STRING | 256 |
| 생보협회_자격 | STRING | 256 |
| 손보협회_자격 | STRING | 256 |
| 생보협회_등록일자 | STRING | 256 |
| 손보협회_등록일자 | STRING | 256 |
| 사업단_진행상태 | STRING | 256 |
| 사업단_승인완료일 | STRING | 256 |
| 사업단_미승인사유 | STRING | 256 |

### `ds_report` (46 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | BIGDECIMAL | 20 |
| 신청일자 | STRING | 8 |
| 입사구분 | STRING | 40 |
| 교육수료 | STRING | 40 |
| 교육수료월 | STRING | 8 |
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 사원명 | STRING | 40 |
| 사원코드 | STRING | 10 |
| 주민번호 | STRING | 14 |
| 권한명 | STRING | 50 |
| 위촉예정일 | STRING | 8 |
| 소개자 | STRING | 40 |
| 소개자_사원코드 | STRING | 10 |
| 멘토 | STRING | 40 |
| mentor_사원코드 | STRING | 10 |
| MP | STRING | 40 |
| MP_사원코드 | STRING | 10 |
| 본부승인결과 | STRING | 3 |
| 위촉제한_본부승인일 | STRING | 8 |
| 본사승인일 | STRING | 8 |
| 승인상태 | STRING | 3 |
| 미결사유 | STRING | 100 |
| 재직구분 | STRING | 40 |
| 신청사원명 | STRING | 40 |
| 위촉제한 | STRING | 1 |
| 멘티인원 | INT | 11 |
| 생보협회_구분 | STRING | 3 |
| 입사자_MLK사번 | STRING | 20 |
| 소개자_MLK사번 | STRING | 20 |
| 멘토_MLK사번 | STRING | 20 |
| MP_MLK사번 | STRING | 20 |
| 등록교육수료일_생보 | STRING | 8 |
| 등록교육수료일_3보 | STRING | 8 |
| 시험_생보 | STRING | 8 |
| 시험_3보 | STRING | 8 |
| MLK지사코드 | STRING | 50 |
| 생년월일 | STRING | 12 |
| 재위촉여부 | STRING | 1 |
| 위촉기준미달여부 | STRING | 1 |
| 위촉기준미달항목 | STRING | 39 |
| 보증보험가입여부 | STRING | 1 |
| 분급대상여부 | STRING | 1 |
| 입과월 | STRING | 6 |
| FPTC_구분 | STRING | 3 |

### `ds_static` (5 cols)

| Column | Type | Size |
|---|---|---|
| 신청 | STRING | 256 |
| 본사승인 | STRING | 256 |
| 본사반려 | STRING | 256 |
| 보완완료 | STRING | 256 |
| 거절 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (31)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_01`: 20
- `stc_05`: 15
- `stc_06`: 15
- `sta_cdJobres02`: 심사상태
- `stc_04`: 15
- `stc_08`: 20
- `stc_10`: 10
- `stc_11`: 5
- `sta_recruitFP`: 사원
- `stc_02`: 15
- `stc_03`: 15
- `stc_40`: 15
- `stc_15`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `Static00`: ▣ 위촉신청자 심사현황 ▶▶
- `Static01`: 신청
- `stc_00`: 15
- `stc_02`: 15
- `stc_01`: 15
- `stc_04`: 15
- `Static02`: 본사 승인
- `Static03`: 본사 보류
- `Static04`: 보완완료
- `Static05`: 거절
- `st_STitle00`: 심사(승인)상태 처리 이력
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]

### Input Controls (10)
- **Edit** (7): edt_FPcd00, edt_FPnm00, Edit00, Edit01, Edit02, Edit03, Edit04
- **Combo** (2): Combo00, Combo01
- **CheckBox** (1): CheckBox00

### Combo/Radio Options
- **Combo01** (Combo): A=협회등록예정일 | B=신청일자

### UI ↔ Dataset Bindings (8)
- `Edit04.value` ↔ `ds_static.거절`
- `Edit03.value` ↔ `ds_static.미결`
- `Edit02.value` ↔ `ds_static.본사보류`
- `Edit01.value` ↔ `ds_static.본사승인`
- `Edit00.value` ↔ `ds_static.신청`
- `div_search.Combo00.value` ↔ `ds_input.본사_진행상태`
- `div_search.edt_FPcd00.value` ↔ `ds_input.입사자_사원코드`
- `div_search.edt_FPnm00.value` ↔ `ds_input.입사자_사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 위촉 후보자 기본정보 | 사업단명 |  |
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 사원명 | 사원명 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 주민번호 | 주민번호 |  |
| 7 | 직급 | 직급코드 |  |
| 8 | 자격구분 | 생보협회_자격 |  |
| 8 | 생보 | 생보협회_자격 |  |
| 9 | 손보 | 손보협회_자격 |  |
| 10 | 협회등록일 | 생보협회_등록일자 |  |
| 10 | 생보 | 생보협회_등록일자 |  |
| 11 | 손보 | 손보협회_등록일자 |  |
| 12 | 협회 고유번호 | 협회_고유번호 |  |
| 13 | 신청자 | 신청자_사원코드 |  |
| 13 | 사번 | 신청자_사원코드 |  |
| 14 | 성명 | 신청자명 |  |
| 15 | 위촉제한 | 위촉제한_여부 |  |
| 16 | 협회등록예정일 | 입사일자 |  |
| 17 | 전자서명 
여부 | 전자서명_완료여부 |  |
| 18 | 전자서명 
등록일시 | 전자서명등록일시 |  |
| 19 | 사업단 승인 현황 | 사업단_승인완료일 |  |
| 19 | 처리일자 | 사업단_승인완료일 |  |
| 20 | 승인결과 | 사업단_진행상태 |  |
| 21 | 미결사유 | 사업단_미승인사유 |  |
| 22 | 본사 승인처리 | 본사_승인완료일 |  |
| 22 | 처리일자 | 본사_승인완료일 |  |
| 23 | 승인결과 | 본사_진행상태 |  |
| 24 | 미결사유 | 본사_미승인사유 |  |
| 25 | 비고 | 비고 |  |
|  | 신청일자 | 신청일자 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 처리일자 | 처리일자 |  |
| 2 | 처리자_지점명 | 신청_지점명 |  |
| 3 | 처리자 | 신청자 |  |
|  | 심사상태 | 승인상태명 |  |

### Buttons (11)
- `Button01`: **위촉내신서**
- `Button02`: **신청마감**
- `Button03`: **신청해제**
- `btn_reset00`: **...** → `div_search_btn_reset00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
