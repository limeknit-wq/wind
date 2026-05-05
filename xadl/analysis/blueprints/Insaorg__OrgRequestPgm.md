# Insaorg\OrgRequestPgm.xfdl

## API Calls (7)

**1. line 183** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input:A

**2. line 233** — callback: `fn_afterSave`

**3. line 372** — callback: `fn_commonSetCallback`
- args: `"대표코드="+sDcode`

**4. line 417** — callback: `fn_afterSave`
- args: `[
            "colName="+colName
            ,"val="+val
          ].join(" ")`
- inDatasets: ds_input="+ds.name+":U

**5. line 469** — callback: `fn_afterSave`

**6. line 1145** — callback: ``
- args: `[
            "bonbuCode="+orgArray[0]
            ,"jisaCode="+orgArray[1]
            ,"jijumCode="+orgArray[2]
        ].join(" ")`
- outDatasets: ds.name+"=ds_output"

**7. line 1760** — callback: ``
- args: `args.join(" ")`

## DTOs (Datasets)

### `ds_00040` (2 cols)

| Column | Type | Size |
|---|---|---|
| 상세코드 | STRING | 256 |
| 상세명칭 | STRING | 256 |

### `ds_06411` (2 cols)

| Column | Type | Size |
|---|---|---|
| 상세코드 | STRING | 256 |
| 상세명칭 | STRING | 256 |

### `ds_06411S` (2 cols)

| Column | Type | Size |
|---|---|---|
| 상세코드 | STRING | 256 |
| 상세명칭 | STRING | 256 |

### `ds_06412` (2 cols)

| Column | Type | Size |
|---|---|---|
| 상세코드 | STRING | 256 |
| 상세명칭 | STRING | 256 |

### `ds_06412S` (2 cols)

| Column | Type | Size |
|---|---|---|
| 상세코드 | STRING | 256 |
| 상세명칭 | STRING | 256 |

### `ds_06413` (2 cols)

| Column | Type | Size |
|---|---|---|
| 상세코드 | STRING | 256 |
| 상세명칭 | STRING | 256 |

### `ds_06413S` (2 cols)

| Column | Type | Size |
|---|---|---|
| 상세코드 | STRING | 256 |
| 상세명칭 | STRING | 256 |

### `ds_06421` (2 cols)

| Column | Type | Size |
|---|---|---|
| 상세코드 | STRING | 256 |
| 상세명칭 | STRING | 256 |

### `ds_06421S` (2 cols)

| Column | Type | Size |
|---|---|---|
| 상세코드 | STRING | 256 |
| 상세명칭 | STRING | 256 |

### `ds_06422` (3 cols)

| Column | Type | Size |
|---|---|---|
| 상세코드 | STRING | 256 |
| 상세명칭 | STRING | 256 |
| 구분1 | STRING | 256 |

### `ds_06422S` (3 cols)

| Column | Type | Size |
|---|---|---|
| 상세코드 | STRING | 256 |
| 상세명칭 | STRING | 256 |
| 구분1 | STRING | 256 |

### `ds_06423` (2 cols)

| Column | Type | Size |
|---|---|---|
| 상세코드 | STRING | 256 |
| 상세명칭 | STRING | 256 |

### `ds_06424` (2 cols)

| Column | Type | Size |
|---|---|---|
| 상세코드 | STRING | 256 |
| 상세명칭 | STRING | 256 |

### `ds_bonbu` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_bonbuCd` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 100 |

### `ds_bonbuPop` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_change` (48 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 신청년도 | STRING | 256 |
| 신청월도 | STRING | 256 |
| 신청회차 | STRING | 256 |
| 개설처리구분 | STRING | 256 |
| 개설처리상세 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지사명 | STRING | 256 |
| 신청지점명 | STRING | 256 |
| 신청지점코드 | STRING | 256 |
| 지점장코드 | STRING | 256 |
| 지점장명 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 지점장휴대전화 | STRING | 256 |
| 전화번호 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 상세주소 | STRING | 256 |
| 지역 | STRING | 256 |
| 평수 | STRING | 256 |
| FAX | STRING | 256 |
| 변경전지점명 | STRING | 256 |
| 변경전지점장코드 | STRING | 256 |
| 변경전지점장명 | STRING | 256 |
| 변경전주민번호 | STRING | 256 |
| 변경전지점장휴대전화 | STRING | 256 |
| 변경전전화번호 | STRING | 256 |
| 변경전우편번호 | STRING | 256 |
| 변경전주소 | STRING | 256 |
| 변경전상세주소 | STRING | 256 |
| 변경전지역 | STRING | 256 |
| 변경전평수 | STRING | 256 |
| 변경전FAX | STRING | 256 |
| 신청일자 | STRING | 256 |
| 본사진행상태 | STRING | 256 |
| 본사진행상태변경일 | STRING | 256 |
| 등기진행상태 | STRING | 256 |
| 등기진행상태변경일 | STRING | 256 |
| 협회진행상태 | STRING | 256 |
| 협회진행상태변경일 | STRING | 256 |
| 파일명 | STRING | 256 |
| 파일경로 | STRING | 256 |
| 비고 | STRING | 256 |
| 협회등록코드 | STRING | 256 |
| 협회등록일 | STRING | 256 |
| CHK | STRING | 256 |

### `ds_changeApply` (46 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 신청년도 | STRING | 256 |
| 신청월도 | STRING | 256 |
| 신청회차 | STRING | 256 |
| 개설처리구분 | STRING | 256 |
| 개설처리상세 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지사명 | STRING | 256 |
| 신청지점명 | STRING | 256 |
| 신청지점코드 | STRING | 256 |
| 지점장코드 | STRING | 256 |
| 지점장명 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 지점장휴대전화 | STRING | 256 |
| 전화번호 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 상세주소 | STRING | 256 |
| 지역 | STRING | 256 |
| 평수 | STRING | 256 |
| 변경전지점명 | STRING | 256 |
| 변경전지점장코드 | STRING | 256 |
| 변경전지점장명 | STRING | 256 |
| 변경전주민번호 | STRING | 256 |
| 변경전지점장휴대전화 | STRING | 256 |
| 변경전전화번호 | STRING | 256 |
| 변경전우편번호 | STRING | 256 |
| 변경전주소 | STRING | 256 |
| 변경전상세주소 | STRING | 256 |
| 변경전지역 | STRING | 256 |
| 변경전평수 | STRING | 256 |
| 신청일자 | STRING | 256 |
| 본사진행상태 | STRING | 256 |
| 본사진행상태변경일 | STRING | 256 |
| 등기진행상태 | STRING | 256 |
| 등기진행상태변경일 | STRING | 256 |
| 협회진행상태 | STRING | 256 |
| 협회진행상태변경일 | STRING | 256 |
| 파일명 | STRING | 256 |
| 파일경로 | STRING | 256 |
| 비고 | STRING | 256 |
| 협회등록코드 | STRING | 256 |
| 협회등록일 | STRING | 256 |
| CHK | STRING | 256 |

### `ds_chasu` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 값 | STRING | 256 |

### `ds_chasuS` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 값 | STRING | 256 |

### `ds_close` (38 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 신청년도 | STRING | 256 |
| 신청월도 | STRING | 256 |
| 신청회차 | STRING | 256 |
| 개설처리구분 | STRING | 256 |
| 개설처리상세 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지사명 | STRING | 256 |
| 신청지점명 | STRING | 256 |
| 신청지점코드 | STRING | 256 |
| 지점장코드 | STRING | 256 |
| 지점장명 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 지점장협회상태 | STRING | 256 |
| 지점장휴대전화 | STRING | 256 |
| 전화번호 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 상세주소 | STRING | 256 |
| 지역 | STRING | 256 |
| 평수 | STRING | 256 |
| FAX | STRING | 256 |
| 신청일자 | STRING | 256 |
| 본사진행상태 | STRING | 256 |
| 본사진행상태변경일 | STRING | 256 |
| 등기진행상태 | STRING | 256 |
| 등기진행상태변경일 | STRING | 256 |
| 협회진행상태 | STRING | 256 |
| 협회진행상태변경일 | STRING | 256 |
| 폐점일자 | STRING | 256 |
| 폐점사유 | STRING | 256 |
| 폐점사유상세 | STRING | 256 |
| 비고 | STRING | 256 |
| 협회등록코드 | STRING | 256 |
| 협회등록일 | STRING | 256 |
| CHK | STRING | 256 |

### `ds_confirmYN` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_dept` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 100 |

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

### `ds_input` (15 cols)

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점명 | STRING | 256 |
| 기간구분 | STRING | 256 |
| 신청년도 | STRING | 256 |
| 신청월도 | STRING | 256 |
| 신청회차 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 지점장코드 | STRING | 256 |
| 개설처리상세 | STRING | 256 |
| 본사진행상태 | STRING | 256 |
| 등기진행상태 | STRING | 256 |
| 협회진행상태 | STRING | 256 |

### `ds_insure` (3 cols)

| Column | Type | Size |
|---|---|---|
| 결과1 | STRING | 256 |
| 결과2 | STRING | 256 |
| 결과3 | STRING | 256 |

### `ds_jijum` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_jijumChk` (3 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |

### `ds_jijumNames` (3 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |

### `ds_jijumPop` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_jisa` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_jisaPop` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_mm` (1 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |

### `ds_open` (36 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 신청년도 | STRING | 256 |
| 신청월도 | STRING | 256 |
| 신청회차 | STRING | 256 |
| 개설처리구분 | STRING | 256 |
| 개설처리상세 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지사명 | STRING | 256 |
| 신청지점명 | STRING | 256 |
| 신청지점코드 | STRING | 256 |
| 지점장코드 | STRING | 256 |
| 지점장명 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 지점장휴대전화 | STRING | 256 |
| 전화번호 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 상세주소 | STRING | 256 |
| 지역 | STRING | 256 |
| 평수 | STRING | 256 |
| FAX | STRING | 256 |
| 신청일자 | STRING | 256 |
| 본사진행상태 | STRING | 256 |
| 본사진행상태변경일 | STRING | 256 |
| 등기진행상태 | STRING | 256 |
| 등기진행상태변경일 | STRING | 256 |
| 협회진행상태 | STRING | 256 |
| 협회진행상태변경일 | STRING | 256 |
| 파일명 | STRING | 256 |
| 파일경로 | STRING | 256 |
| 비고 | STRING | 256 |
| 협회등록코드 | STRING | 256 |
| 협회등록일 | STRING | 256 |
| CHK | STRING | 256 |

### `ds_team` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_teamPop` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_user` (39 cols)

| Column | Type | Size |
|---|---|---|
| 접수일련번호 | STRING | 256 |
| 시험일련번호 | STRING | 256 |
| 신청일자 | STRING | 256 |
| 신청자명 | STRING | 256 |
| 신청자주민번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 소속점포코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 응시지역 | STRING | 256 |
| 응시지역명 | STRING | 256 |
| 시험종목 | STRING | 256 |
| 시험종목명 | STRING | 256 |
| 핸드폰번호 | STRING | 256 |
| 유선번호 | STRING | 256 |
| 사진파일명 | STRING | 256 |
| 사진URL | STRING | 256 |
| 사진유무 | STRING | 256 |
| 접수상태 | STRING | 256 |
| 접수상태명 | STRING | 256 |
| 수험표파일명 | STRING | 256 |
| 수험표URL | STRING | 256 |
| 수험번호 | STRING | 256 |
| 시험일자 | STRING | 256 |
| 시험시간 | STRING | 256 |
| 시험장소 | STRING | 256 |
| 비고 | STRING | 256 |
| 시험점수_보험 | STRING | 256 |
| 시험점수_3보험 | STRING | 256 |
| 합격여부 | STRING | 256 |
| 합격여부명 | STRING | 256 |
| 전송 | STRING | 256 |
| 체크 | STRING | 256 |
| 등록사원명 | STRING | 256 |
| 수정사원명 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |

### `innerdataset` (8 cols)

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

## UI Components

### Labels (51)
- `stc_40`: 10
- `st_STitle`: 지점개설 리스트
- `stc_35`: 10
- `stc_00`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_16`: 20
- `st_STitle`: 지점변경 리스트
- `st_STitle00`: [처리 상세 변경 신청 항목만 입력해주세요. (예. 지점명변경시 / 지점명만 기재)]
- `stc_35`: 10
- `stc_00`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_16`: 20
- `st_STitle`: 지점폐점 리스트
- `stc_35`: 10
- `stc_00`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_16`: 20
- `sta_dept01`: 지점명
- `sta_dept03`: 처리구분
- `sta_dept`: 소속
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 10
- `sta_dept00`: 기간
- `stc_03`: 10
- `stc_04`: 20
- `stc_23`: 5
- `stc_01`: 10
- `stc_02`: 10
- `stc_05`: 10
- `stc_07`: 20
- `stc_11`: 20
- `sta_dept04`: 상태(본사)
- `stc_12`: 10
- `stc_13`: 5
- `stc_10`: 20
- `stc_14`: 20
- `sta_dept05`: 상태(등기)
- `stc_15`: 10
- `stc_16`: 20
- _... and 11 more_

### Input Controls (29)
- **Edit** (5): edt_jijumName, edt_empName, edt_empCode, edt_jijumName, edt_jijumName
- **Combo** (23): cmb_gbn2A, cmb_gbnA, cmb_gbn2A, cmb_gbnA, cmb_gbn2A, cmb_gbnA, cmb_gbnD, cmb_stateB, cmb_stateD, cmb_stateH, cb_Team, cb_Jijum, cmb_dateGbn, cmb_month, cmb_cnt, cb_Bonbu, cb_Jisa, cb_Jijum, cb_Team, cb_Jisa, cb_Bonbu, cb_Jijum, cb_Team
- **Calendar** (1): cal_year

### Combo/Radio Options
- **cmb_gbnA** (Combo): 본사진행상태=본사 | 등기진행상태=등기 | 본사진행상태=본사 | 등기진행상태=등기 | 본사진행상태=본사 | 등기진행상태=등기
- **cmb_dateGbn** (Combo): 신청차수=신청차수 | 신청일자=신청일자

### Grid Columns

**`grd_jijumNames` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 본부명 | 본부명 |  |
| 0 | 본부명 | 본부명 |  |
| 1 | 지사명 | 지사명 |  |
| 1 | 지사명 | 지사명 |  |
| 2 | 지점명 | 지점명 |  |
| 2 | 지점명 | 지점명 |  |

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 신청차수 | 신청년도 |  |
| 1 | 년도 | 신청년도 |  |
| 1 | 신청차수 | 신청년도 |  |
| 1 | 년도 | 신청년도 |  |
| 1 | 신청차수 | 신청년도 |  |
| 1 | 년도 | 신청년도 |  |
| 4 | 월 | 신청월도 |  |
| 4 | 월 | 신청월도 |  |
| 4 | 월 | 신청월도 |  |
| 5 | 회차 | 신청회차 |  |
| 5 | 회차 | 신청회차 |  |
| 5 | 회차 | 신청회차 |  |
| 6 | 작업구분 | 개설처리구분 |  |
| 6 | 처리 
구분 | 개설처리구분 |  |
| 6 | 작업구분 | 개설처리구분 |  |
| 6 | 처리 
구분 | 개설처리구분 |  |
| 6 | 작업구분 | 개설처리구분 |  |
| 6 | 처리 
구분 | 개설처리구분 |  |
| 7 | 처리상세 | 개설처리상세 |  |
| 7 | 처리상세 | 개설처리상세 |  |
| 7 | 처리상세 | 개설처리상세 |  |
| 8 | 소속 | 본부명 |  |
| 8 | 선택지점정보 | 본부명 |  |
| 8 | 신청지점 | 본부명 |  |
| 8 | 신청지점 | 본부명 |  |
| 10 | 지점정보 | 신청지점명 |  |
| 10 | 신청 지점명 | 신청지점명 |  |
| 12 | 지점장 | 협회등록코드 |  |
| 12 | 협회 
등록코드 | 협회등록코드 |  |
| 12 | 지점정보 | 협회등록코드 |  |
| 12 | 협회 
등록코드 | 협회등록코드 |  |
| 13 | 신청지점명 | 지점장코드 |  |
| 13 | 지점장 | 지점장코드 |  |
| 15 | 주민번호 | 주민번호 | ######-####### |
| 15 | 변경지점정보 
(지점장) | 주민번호 | ######-####### |
| 15 | 지점장 | 주민번호 | ######-####### |
| 15 | 주민번호 | 주민번호 | ######-####### |
| 16 | 지점장휴대전화 | 지점장휴대전화 |  |
| 16 | 지점장휴대전화 | 지점장휴대전화 |  |
| 17 | 전화번호 | 지점장협회상태 |  |
| 17 | 지점장협회상태 | 지점장협회상태 |  |
| 18 | FAX | 전화번호 |  |
| 18 | 주민번호 | 전화번호 |  |
| 18 | 전화번호 | 전화번호 |  |
| 19 | 지역 | FAX |  |
| 19 | 지점장휴대전화 | FAX |  |
| 19 | FAX | FAX |  |
| 20 | 면적㎡ | 지역 |  |
| 20 | 변경지점정보 
(전화번호) | 지역 |  |
| 20 | 지역 | 지역 |  |
| 21 | 우편번호 | 평수 |  |
| 21 | 변경지점정보 
(FAX) | 평수 |  |
| 21 | 면적㎡ | 평수 |  |
| 22 | 주소 | 우편번호 |  |
| 22 | 변경지점정보 
(지점주소) | 우편번호 |  |
| 22 | 지역 | 우편번호 |  |
| 22 | 우편번호 | 우편번호 |  |
| 23 | 상세주소 | 주소 |  |
| 23 | 면적㎡ | 주소 |  |
| 23 | 주소 | 주소 |  |
| 24 | 우편번호 | 상세주소 |  |
| 24 | 상세주소 | 상세주소 |  |
| 25 | 첨부파일 | 폐점사유 |  |
| 25 | 주소 | 폐점사유 |  |
| 25 | 신청사유 | 폐점사유 |  |
| 26 | 상세주소 | 폐점사유상세 |  |
| 27 | 진행상태 | 신청일자 |  |
| 27 | 신청일자 | 신청일자 |  |
| 28 | 진행상태 | 본사진행상태 |  |
| 28 | 신청일자 | 본사진행상태 |  |
| 28 | 첨부파일 | 본사진행상태 |  |
| 28 | 본사 | 본사진행상태 |  |
| 29 | 본사 | 등기진행상태 |  |
| 29 | 등기 | 등기진행상태 |  |
| 30 | 등기 | 폐점일자 |  |
| 30 | 폐점일자 | 폐점일자 |  |
| 31 | 협회 | 협회진행상태 |  |
| 31 | 진행상태 | 협회진행상태 |  |
| 31 | 신청일자 | 협회진행상태 |  |
| 31 | 협회 | 협회진행상태 |  |
| 32 | 진행내용 | 비고 |  |
| 32 | 본사 | 비고 |  |
| 32 | 진행내용 | 비고 |  |
| 33 | 협회사항 | 등기진행상태 |  |
| 33 | 협회 
등록코드 | 등기진행상태 |  |
| 33 | 등기 | 등기진행상태 |  |
| 34 | 협회등록일 | 협회진행상태 |  |
| 34 | 협회 | 협회진행상태 |  |
| 36 | 진행내용 | 비고 |  |
| 37 | 협회 |  |  |
|  |  | CHK |  |
|  |  | CHK |  |
|  |  | CHK |  |

**`grd_list` (format=`ex_down`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 신청차수 | 신청년도 |  |
| 1 | 년도 | 신청년도 |  |
| 4 | 월 | 신청월도 |  |
| 5 | 회차 | 신청회차 |  |
| 6 | 작업구분 | 개설처리구분 |  |
| 6 | 처리 
구분 | 개설처리구분 |  |
| 7 | 처리상세 | 개설처리상세 |  |
| 8 | 선택지점정보 | 본부명 |  |
| 8 | 신청지점 | 본부명 |  |
| 12 | 협회 
등록코드 | 협회등록코드 |  |
| 13 | 신청지점명 | 신청지점명 |  |
| 15 | 변경전지점정보 | 변경전지점명 |  |
| 15 | 지점명 | 변경전지점명 |  |
| 16 | 지점장 | 변경전지점장코드 |  |
| 18 | 주민번호 | 변경전주민번호 | ######-####### |
| 19 | 지점장휴대전화 | 변경전지점장휴대전화 |  |
| 20 | 변경지점정보 
(전화번호) | 변경전전화번호 |  |
| 21 | 지역 | 변경전지역 |  |
| 22 | 면적㎡ | 변경전평수 |  |
| 23 | 우편번호 | 변경전우편번호 |  |
| 24 | 주소 | 변경전주소 |  |
| 25 | 상세주소 | 변경전상세주소 |  |
| 26 | 변경지점정보 
(지점장) | 지점장코드 |  |
| 26 | 지점장 | 지점장코드 |  |
| 29 | 주민번호 | 주민번호 | ######-####### |
| 30 | 지점장휴대전화 | 지점장휴대전화 |  |
| 31 | 변경지점정보 
(전화번호) | 전화번호 |  |
| 32 | 변경지점정보
 (FAX) | FAX |  |
| 33 | 변경지점정보 
(지점주소) | 지역 |  |
| 33 | 지역 | 지역 |  |
| 34 | 면적㎡ | 평수 |  |
| 35 | 우편번호 | 우편번호 |  |
| 36 | 주소 | 주소 |  |
| 37 | 상세주소 | 상세주소 |  |
| 39 | 첨부파일 | 파일명 |  |
| 42 | 진행상태 | 신청일자 |  |
| 42 | 신청일자 | 신청일자 |  |
| 43 | 본사 | 본사진행상태 |  |
| 44 | 등기 | 등기진행상태 |  |
| 45 | 협회 | 협회진행상태 |  |
| 47 | 진행내용 | 비고 |  |
| 48 | 협회 |  |  |
|  |  | CHK |  |

### Buttons (23)
- `btn_new`: **행추가** → `btn_new_onclick`
- `btn_del`: **행삭제** → `btn_del_onclick`
- `btn_setAll`: **상태일괄저장** → `fn_btn_setAll_onclick`
- `btn_new`: **행추가** → `btn_new_onclick`
- `btn_del`: **행삭제** → `btn_del_onclick`
- `btn_setAll`: **상태일괄저장** → `fn_btn_setAll_onclick`
- `btn_new`: **행추가** → `btn_new_onclick`
- `btn_del`: **행삭제** → `btn_del_onclick`
- `btn_setAll`: **상태일괄저장** → `fn_btn_setAll_onclick`
- `btn_clearEmp`: **...** → `div_search_btn_clearEmp_onclick`
- `btn_set`: **선택** → `fn_btn_pdv_ok_onclick`
- `btn_chk`: **중복확인** → `fn_btn_chkJijum`
- `btn_list`: **등록지점확인** → `fn_btn_chkJijum`
- `btn_set`: **선택** → `fn_btn_pdv_ok_onclick`
- `btn_chk`: **중복확인** → `fn_btn_chkJijum`
- `btn_list`: **등록지점확인** → `fn_btn_chkJijum`
- `btn_set`: **선택** → `fn_btn_pdv_ok_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (4)
- `pdv_orgSearch2`: url=``
- `pdv_orgSearch`: url=``
- `pdv_orgSearch3`: url=``
- `pdp_commonBtn`: url=``
