# frame\frameLogin.xfdl

## API Calls (3)

**1. line 208** — callback: ``
- inDatasets: ds_input=ds_input:U

**2. line 225** — callback: `fn_loginAfter`
- inDatasets: ds_input=ds_input
- outDatasets: gds_userInfo=ds_userInfo, gds_menu=ds_menu, gds_favorite=ds_mymenu

**3. line 401** — callback: ``
- args: `afterGetOrg`
- inDatasets: ds_input=ds_input
- outDatasets: gds_organAll=ds_orgAll

## DTOs (Datasets)

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| noEmp | STRING | 10 |
| passWd | STRING | 256 |
| userIp | STRING | 256 |
| encPWD | STRING | 256 |
| AutoLoginYN | STRING | 256 |

### `ds_output` (1 cols)

| Column | Type | Size |
|---|---|---|
| authCode | STRING | 6 |

## UI Components

### Labels (8)
- `Static01`: 자동 로그인 중입니다..
- `Static01`: 알림톡 로그인 인증  
- `sta_authCode`: 인증코드
- `sta_authCode00`: 휴대폰번호
- `Static00`: -
- `Static01`: -
- `sta_authCodeChkText`: (인증코드 정상확인되었습니다.)
- `stc_nowPW01`:   1. 입력된 휴대폰번호로 발송버튼 클릭 후 알림톡 발송      2. 알림톡으로 전달받은 인증코드 입력 후 LOGIN

### Input Controls (7)
- **Edit** (6): edt_ID, edt_PW, edt_authCode, edt_phoneNum1, edt_phoneNum2, edt_phoneNum3
- **CheckBox** (1): chk_saveID

### UI ↔ Dataset Bindings (2)
- `div_login.edt_ID.value` ↔ `ds_input.noEmp`
- `div_login.edt_PW.value` ↔ `ds_input.passWd`

### Buttons (5)
- `Button02`: **원격지원요청** → `Button02_onclick`
- `Button01`: **비밀번호찾기** → `Button01_onclick`
- `Button00`: **ID찾기**
- `btn_sendAuthCode`: **발송** → `div_alimTalkLoginAuth_div_authItem_btn_sendAuthCode_onclick`
- `btn_sendAuthCode00`: **인증** → `div_search_btn_thisM_onclick`

## Validations (13)

- **[business]** `` → 잠시,... 서버 작업중입니다... 30분후에 접속하세요 !
- **[required]** `Base.isEmpty(fv_userId)` → 아이디를 입력하십시오!
- **[required]** `Base.isEmpty(userPw)` → 비밀번호를 입력하십시오!
- **[business]** `alimSendYN == 'F'` → 발송버튼 클릭하여 인증코드 발송해주세요.
- **[required]** `Base.isEmpty(authCode)` → 인증코드를 입력하십시오!
- **[business]** `authCodeYN == 'F'` → [인증] 버튼 클릭을 통한 인증코드 체크 후 로그인 바랍니다.
- **[required]** `Base.isEmpty(authCode)` → 인증코드를 입력하십시오!
- **[required]** `Base.isEmpty(phoneNum1)` → 휴대폰번호1 를 입력하십시오!
- **[required]** `Base.isEmpty(phoneNum2)` → 휴대폰번호2 를 입력하십시오!
- **[required]** `Base.isEmpty(phoneNum3)` → 휴대폰번호3 를 입력하십시오!
- **[business]** `comSys.showMsg(phoneNum1+"-"+phoneNum2+"-"+phoneNum3+" 의 번호로 인증번호를 전송하시겠습니까?\n\n` → 해당 휴대폰번호로 인증코드를 발송하였습니다. 확인바랍니다.
- **[business]** `userPhoneNum == ''` → 해당 로그인 계정의 휴대폰번호가 설정되어 있지않습니다.\n\n지점 OM에게 확인요청 후 진행바랍니다.
- **[length]** `userPhoneNum.length == 10` → 해당 로그인 계정의 휴대폰번호 자리수가 10자리 또는 11자리가 아닙니다.\n\n지점 OM에게 확인요청 후 진행바랍니다.
