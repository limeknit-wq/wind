# Pay\PayRedemptionFPs.xfdl

## API Calls (15)

**1. line 121** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input

**2. line 149** — callback: `fn_afterSearchRepay`
- args: `"지급년월="		+ giveDate
				  + " 사원코드="	+ empCode	
				  + " 작업구분="	+ workGbn
				  + " 작업자="		+ worker`
- inDatasets: ds_input=
- outDatasets: ds_repay=ds_output

**3. line 178** — callback: `fn_afterSearchSmsTab`
- inDatasets: ds_input=ds_input_smsTab

**4. line 206** — callback: `fn_afterSearchSignTab`
- inDatasets: ds_input=ds_input_signTab

**5. line 308** — callback: `fn_afterSave`

**6. line 339** — callback: `fn_afterSave`

**7. line 370** — callback: `fn_afterSave`

**8. line 403** — callback: `fn_afterSave`

**9. line 434** — callback: `fn_afterSave`

**10. line 465** — callback: `fn_afterSave`

**11. line 655** — callback: `fn_afterSearchDetail`
- args: `"지급년월="		+ giveDate
			  + " 사원코드="	+ empCode	
			  + " 작업구분="	+ workGbn
			  + " 작업자="		+ FV_EMP_CODE`
- inDatasets: ds_input=
- outDatasets: ds_listDetail=ds_output

**12. line 685** — callback: `fn_afterSearchCounseling`
- args: `"사원코드="		+ empCode`
- inDatasets: ds_input=
- outDatasets: ds_counseling=ds_output

**13. line 712** — callback: `fn_afterSearchAccident`
- args: `"사원코드="		+ empCode`
- inDatasets: ds_input=
- outDatasets: ds_accident=ds_output

**14. line 739** — callback: `fn_afterSearchSms`
- args: `"사원코드="		+ empCode`
- inDatasets: ds_input=
- outDatasets: ds_sms=ds_output

**15. line 766** — callback: `fn_afterSearchSign`
- args: `"사원코드="		+ empCode`
- inDatasets: ds_input=
- outDatasets: ds_sign=ds_output

## DTOs (Datasets)

### `ds_accident` (22 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 일련번호 | INT | 256 |
| 사건구분 | STRING | 3 |
| 의뢰일 | STRING | 8 |
| 법원접수일 | STRING | 8 |
| 회차 | STRING | 3 |
| 심급 | STRING | 15 |
| 관할법원 | STRING | 80 |
| 사건번호 | STRING | 100 |
| 사건명 | STRING | 100 |
| 청구금액 | BIGDECIMAL | 18 |
| 피고 | STRING | 50 |
| 판결결과 | STRING | 50 |
| 조정결과 | STRING | 50 |
| 확정일 | STRING | 8 |
| 시효마감일 | STRING | 8 |
| 소취하일 | STRING | 8 |
| 취하이유 | STRING | 500 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 256 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 256 |

### `ds_counseling` (8 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 일련번호 | INT | 256 |
| 상담일자 | STRING | 8 |
| 상담내역 | STRING | 500 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 256 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 256 |

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 6 |
| 점포코드 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 작업자 | STRING | 10 |
| 조회년월구분 | STRING | 4 |

### `ds_input_signTab` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 지급년월 | STRING | 6 |
| 발송일자시작 | STRING | 8 |
| 발송일자종료 | STRING | 8 |

### `ds_input_smsTab` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 발송일자시작 | STRING | 8 |
| 발송일자종료 | STRING | 8 |

### `ds_list` (33 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 256 |
| 지급년월 | STRING | 6 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 위촉일자 | STRING | 8 |
| 해촉일자 | STRING | 8 |
| 위촉차월수 | INT | 256 |
| 해촉차월수 | INT | 256 |
| 본부코드 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지사코드 | STRING | 10 |
| 지사명 | STRING | 50 |
| 지점코드 | STRING | 10 |
| 지점명 | STRING | 50 |
| 팀코드 | STRING | 10 |
| 팀명 | STRING | 50 |
| 전월미환수금액 | BIGDECIMAL | 18 |
| 당월미환수금액 | BIGDECIMAL | 18 |
| 당월미환수총액 | BIGDECIMAL | 18 |
| 전체수당 | BIGDECIMAL | 18 |
| 커미션OVR수당 | BIGDECIMAL | 18 |
| IP수당 | BIGDECIMAL | 18 |
| SS수당 | BIGDECIMAL | 18 |
| PB수당 | BIGDECIMAL | 18 |
| 타생손보수당 | BIGDECIMAL | 18 |
| 미환수상환액_본인 | BIGDECIMAL | 18 |
| 미환수상환액_보증보험 | BIGDECIMAL | 18 |
| 미환수상환액_합계 | BIGDECIMAL | 18 |
| 기타수당 | BIGDECIMAL | 18 |
| 실지급액 | BIGDECIMAL | 18 |
| 특별신청금액 | BIGDECIMAL | 18 |
| 적립금액 | BIGDECIMAL | 18 |
| 합계 | BIGDECIMAL | 18 |

### `ds_listDetail` (28 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | BIGDECIMAL | 18 |
| 지급년월 | STRING | 6 |
| 발생년월 | STRING | 6 |
| 본부 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 위촉일자 | STRING | 8 |
| 해촉일자 | STRING | 8 |
| 미환수구분코드 | STRING | 10 |
| 미환수구분명 | STRING | 40 |
| 상환금액 | BIGDECIMAL | 18 |
| 환수금액 | BIGDECIMAL | 18 |
| 수수료코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 증권번호 | STRING | 50 |
| 발생일자 | STRING | 8 |
| 작업구분 | STRING | 10 |
| 비고 | STRING | 255 |
| 수정자 | STRING | 15 |
| 수정자명 | STRING | 40 |
| 수정일자 | DATETIME | 256 |
| 등록자 | STRING | 15 |
| 등록자명 | STRING | 40 |
| 등록일자 | DATETIME | 256 |
| 수정불가여부 | STRING | 1 |

### `ds_repay` (21 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | BIGDECIMAL | 18 |
| 지급년월 | STRING | 6 |
| 발생년월 | STRING | 6 |
| 사원코드 | STRING | 10 |
| 미환수구분코드 | STRING | 10 |
| 미환수구분명 | STRING | 40 |
| 상환금액 | BIGDECIMAL | 18 |
| 환수금액 | BIGDECIMAL | 18 |
| 수수료코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 증권번호 | STRING | 50 |
| 발생일자 | STRING | 8 |
| 작업구분 | STRING | 10 |
| 비고 | STRING | 255 |
| 수정자 | STRING | 15 |
| 수정자명 | STRING | 40 |
| 수정일자 | DATETIME | 256 |
| 등록자 | STRING | 15 |
| 등록자명 | STRING | 40 |
| 등록일자 | DATETIME | 256 |
| 수정불가여부 | STRING | 1 |

### `ds_sign` (15 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 일련번호 | INT | 256 |
| 지급년월 | STRING | 6 |
| 귀속년도 | STRING | 4 |
| 문서번호 | STRING | 12 |
| 정산기준년월 | STRING | 6 |
| 요청금액 | BIGDECIMAL | 18 |
| 상환기한 | STRING | 8 |
| 발송일자 | STRING | 8 |
| 발송방식 | STRING | 3 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 256 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 256 |
| 비고 | STRING | 256 |

### `ds_sign_tab` (21 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 256 |
| 본부 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 256 |
| 일련번호 | INT | 256 |
| 지급년월 | STRING | 256 |
| 귀속년도 | STRING | 4 |
| 문서번호 | STRING | 12 |
| 정산기준년월 | STRING | 6 |
| 요청금액 | BIGDECIMAL | 18 |
| 상환기한 | STRING | 8 |
| 발송일자 | STRING | 8 |
| 발송방식 | STRING | 3 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 256 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 256 |
| 비고 | STRING | 256 |

### `ds_sms` (5 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 발송일자 | STRING | 8 |
| 수신번호 | STRING | 100 |
| 발신번호 | STRING | 16 |
| 발송내용 | STRING | 500 |

### `ds_sms_tab` (5 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 발송일자 | STRING | 8 |
| 수신번호 | STRING | 100 |
| 발신번호 | STRING | 16 |
| 발송내용 | STRING | 500 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (42)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_01`: 15
- `sta_dept`: 조직
- `sta_sawon`: 사원(미환수 관리 조회용)
- `stc_03`: 15
- `stc_02`: 15
- `sta_text00`: (문자발송이력 Tab, 상환안내문 리스트 Tab 조회용)
- `stc_04`: 15
- `sta_FP`: 발송일자
- `stc_05`: 15
- `stc_40`: 10
- `st_STitle`: 미환수 관리 Master
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `st_STitle00`: 미환수 상세내역
- `stc_40`: 10
- `stc_00`: 10
- `stc_01`: 10
- `stc_02`: 10
- `stc_03`: 10
- `stc_04`: 10
- `stc_05`: 10
- `stc_06`: 10
- `sta_gridListCnt03`: [총 <b v='true'>0</b> 건]
- `sta_text`: 카카오톡 어플에서 [메트라이프금융서비스] 검색하여 등록 한 대상만 친구톡 수신 가능합니다.
- `st_STitle02`: 문자발송
- `sta_gridListCnt01`: [총 <b v='true'>0</b> 건]
- `st_STitle01`: 상담내역
- `sta_gridListCnt02`: [총 <b v='true'>0</b> 건]
- `st_STitle04`: 사건관리
- `sta_gridListCnt04`: [총 <b v='true'>0</b> 건]
- `st_STitle03`: 상환안내문
- `st_STitle`: 상환내역(한 사원의 결과조회)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 문자발송이력
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- _... and 2 more_

### Input Controls (3)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm
- **Combo** (1): Combo00

### Combo/Radio Options
- **Combo00** (Combo): 지급=지급년월 | 해촉=해촉년월

### UI ↔ Dataset Bindings (2)
- `div_search.edt_sawon_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_sawon_nm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 1 | 핸드폰번호 | 본부명 |  |
| 1 | 사번 | 본부명 |  |
| 1 | 지점 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 2 | 발송내용 | 지점명 |  |
| 2 | 구분 | 지점명 |  |
| 2 | 사원코드 | 지점명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 사번 | 사원코드 |  |
| 3 | 상환금액 | 사원코드 |  |
| 3 | 사원명 | 사원코드 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 사원명 | 사원명 |  |
| 4 | 환수금액 | 사원명 |  |
| 4 | 발송일자 | 사원명 |  |
| 4 | 성명 | 사원명 |  |
| 5 | 위촉일자 | 귀속년도 | yyyy |
| 5 | 발생일자 | 귀속년도 | yyyy |
| 5 | 수신번호 | 귀속년도 | yyyy |
| 5 | 귀속년도 | 귀속년도 | yyyy |
| 6 | 해촉일자 | 문서번호 |  |
| 6 | 비고 | 문서번호 |  |
| 6 | 발송내용 | 문서번호 |  |
| 6 | 문서번호 | 문서번호 |  |
| 7 | 전월 미환수총액 | 정산기준년월 | yyyy-MM |
| 7 | 정산기준년월 | 정산기준년월 | yyyy-MM |
| 8 | 수수료금액 | 요청금액 |  |
| 8 | com/over | 요청금액 |  |
| 8 | 요청금액 | 요청금액 |  |
| 9 | IP 등 | 상환기한 |  |
| 9 | 상환기한 | 상환기한 |  |
| 10 | PB | 발송일자 |  |
| 10 | 발송일자 | 발송일자 |  |
| 11 | SS | 발송방식 |  |
| 11 | 발송방식 | 발송방식 |  |
| 12 | 기타 | 비고 |  |
| 12 | 비고 | 비고 |  |
| 13 | 타생손보 | 타생손보수당 |  |
| 14 | 합계 | 전체수당 |  |
| 15 | 상환금액 | 미환수상환액_본인 |  |
| 15 | 본인 | 미환수상환액_본인 |  |
| 16 | 보증보험 | 미환수상환액_보증보험 |  |
| 17 | 합계 | 미환수상환액_합계 |  |
| 18 | 적립금액
 (참고용) | 적립금액 |  |
| 19 | 특별신청
 (참고용) | 특별신청금액 |  |
| 20 | 합계 | 합계 |  |
| 21 | 실지급액 | 실지급액 |  |
| 22 | 당월 미환수금액 | 당월미환수금액 |  |
| 23 | 당월 미환수 총액 | 당월미환수총액 |  |
|  |  | 체크 |  |
|  | 발송일자 | 체크 |  |
|  | 지급년월 | 체크 |  |
|  | 본부 | 체크 |  |
|  |  | 체크 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 사원코드 |  |
| 1 | 사번 | 사원코드 |  |
| 2 | 지점 | 미환수구분코드 |  |
| 2 | 구분 | 미환수구분코드 |  |
| 3 | 사번 | 상환금액 |  |
| 3 | 상환금액 | 상환금액 |  |
| 4 | 사원명 | 환수금액 |  |
| 4 | 환수금액 | 환수금액 |  |
| 5 | 위촉일자 | 발생일자 |  |
| 5 | 발생일자 | 발생일자 |  |
| 6 | 해촉일자 | 비고 |  |
| 6 | 비고 | 비고 |  |
| 7 | 구분 | 미환수구분코드 |  |
| 8 | 상환금액 | 상환금액 |  |
| 9 | 환수금액 | 환수금액 |  |
| 10 | 발생일자 | 발생일자 |  |
| 11 | 비고 | 비고 |  |
|  | 지급년월 | 지급년월 | yyyy-MM |
|  | 지급년월 | 지급년월 | yyyy-MM |

**`exGrid05` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 핸드폰번호(수신) | 수신번호 | ########### |
| 2 | 발송내용 | 발송내용 |  |
|  | 발송일자 | 발송일자 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 내용 | 상담내역 |  |
|  | 상담일자 | 상담일자 |  |

**`exGrid04` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 구분 | 사건구분 |  |
| 3 | 의뢰일 | 의뢰일 |  |
| 4 | 법원접수일 | 법원접수일 |  |
| 5 | 회차 | 회차 |  |
| 6 | 심급 | 심급 |  |
| 7 | 관할법월 | 관할법월 |  |
| 8 | 사건번호 | 사건번호 |  |
| 9 | 사건명 | 사건명 |  |
| 10 | 청구금액 | 청구금액 |  |
| 11 | 피고 | 피고 |  |
| 12 | 판결결과 | 판결결과 |  |
| 13 | 조정결과 | 조정결과 |  |
| 14 | 확정일 | 확정일 |  |
| 15 | 시효마감일 | 시효마감일 |  |
| 16 | 소취하일 | 소취하일 |  |
| 17 | 취하이유 | 취하이유 |  |
|  | 일련번호 | 일련번호 |  |

**`exGrid03` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 문서번호 | 문서번호 |  |
| 2 | 정산기준년월 | 정산기준년월 | yyyy-MM |
| 3 | 요청금액 | 요청금액 |  |
| 4 | 상환기한 | 상환기한 |  |
| 5 | 발송일자 | 발송일자 |  |
| 6 | 발송방식 | 발송방식 |  |
| 7 | 안내문 | 상세보기 |  |
| 9 | 비고 | 비고 |  |
|  | 귀속년도 | 귀속년도 | yyyy |

**`exGrid06` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점 | 지점명 |  |
| 2 | 사번 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 위촉일자 | 위촉일자 |  |
| 5 | 해촉일자 | 해촉일자 |  |
| 6 | 전월 미환수총액 | 전월미환수금액 |  |
| 7 | 수수료금액 | 커미션OVR수당 |  |
| 7 | com/over | 커미션OVR수당 |  |
| 8 | IP 등 | IP수당 |  |
| 9 | PB | PB수당 |  |
| 10 | SS | SS수당 |  |
| 11 | 기타 | 기타수당 |  |
| 12 | 타생손보 | 타생손보수당 |  |
| 13 | 합계 | 전체수당 |  |
| 14 | 상환금액 | 미환수상환액_본인 |  |
| 14 | 본인 | 미환수상환액_본인 |  |
| 15 | 보증보험 | 미환수상환액_보증보험 |  |
| 16 | 합계 | 미환수상환액_합계 |  |
| 17 | 적립금액
 (참고용) | 적립금액 |  |
| 18 | 특별신청
 (참고용) | 특별신청금액 |  |
| 19 | 합계 | 합계 |  |
| 20 | 실지급액 | 실지급액 |  |
| 21 | 당월 미환수금액 | 당월미환수금액 |  |
| 22 | 당월 미환수 총액 | 당월미환수총액 |  |
|  | 본부 | 본부명 |  |

### Buttons (21)
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_add03`: **행추가** → `Div00_btn_add03_onclick`
- `btn_del03`: **행삭제** → `Div00_btn_del03_onclick`
- `btn_03`: **문자일괄발송** → `btn_03_onclick`
- `btn_00`: **상환안내문일괄등록** → `btn_00_onclick`
- `btn_del02`: **행삭제** → `Div00_btn_del02_onclick`
- `btn_add02`: **행추가** → `Div00_btn_add02_onclick`
- `btn_add`: **행추가** → `Div00_btn_add_onclick`
- `btn_del`: **행삭제** → `Div00_btn_del_onclick`
- `btn_del01`: **행삭제** → `Div00_btn_del01_onclick`
- `btn_add01`: **행추가** → `Div00_btn_add01_onclick`
- `btn_del00`: **행삭제** → `Div00_btn_del00_onclick`
- `btn_add00`: **행추가** → `Div00_btn_add00_onclick`
- `btn_00`: **상환안내문 일괄출력** → `Tab00_tabpage5_btn_00_onclick`
- `btn_del00`: **행삭제** → `Tab00_tabpage5_btn_del00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
