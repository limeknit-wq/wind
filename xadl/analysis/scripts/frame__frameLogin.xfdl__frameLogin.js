/********************************************************************************
 * Name			: frameLogin.xfdl
 * Title		: 로그인화면
 * Desc			: 로그인화면
 * 작성자		:  
 * 작성일		: 2015.11.15
 * 변경사항	: 
 *******************************************************************************/

include "lib::comLib.xjs"; //공통함수 호출
//var fv_key = "AJIJHDSI(U#&U(*USIAFJU)Q(W@IPOASWJD";  // 암호화..
var CLIENT_IPADDRESS; 

var fv_userId = "";
var fv_YN = "F";

var authCodeYN = "F";//인증코드 확인여부, T:로그인 가능,F:로그인 불가능
var alimSendYN = "F";//휴대폰번호 알림톡 발송 여부

var phoneNum1 		= "";//로그인 유저의 등록된 휴대폰번호 1번째(ex. 010, 011..)
var phoneNum2 		= "";//로그인 유저의 등록된 휴대폰번호 2번째(ex. 1111, 111..)
var phoneNum3 		= "";//로그인 유저의 등록된 휴대폰번호 3번째(ex. 2222, 222..)
var userPhoneNum 	= "";//로그인 유저의 등록된 휴대폰번호(ex. 01011112222,01122223333..)
var empGbn 			= "";//직급명_new 설정값이 FP,CM,MP 사원 제외하고는 휴대폰인증(화면) 없이 로그인이 가능하다.
/*===============================================================================
 * 1. Form 관련 Script
 *=============================================================================*/
/********************************************************************************
 * Event	: Form onload
 * Desc		: Form의 모든 컴포넌트가 생성되고, 모든 Object가 Load 되었을 때에
              발생하는 Event
 *******************************************************************************/
function frameLogin_onload(obj:Form, e:LoadEventInfo)
{
	try {
		fv_userId = pv_userId;
		fv_YN =  pv_YN;
		
	} catch(ex) {}
	
	// ID 저장 여부를 읽어옴
	var chkID = application.getPrivateProfile("CHKID");
	if (chkID == "Y")
	{
		// ID를 읽어옴
		var saveID = application.getPrivateProfile("ID");
		if (!Base.isEmpty(saveID))
		{
			div_login.edt_ID.value = saveID;
			
			div_login.chk_saveID.value = chkID;
			div_login.edt_PW.setFocus();
		}
	}else{
		div_login.edt_ID.setFocus();
	}
	fsp_init();
	
	//client IP 호출...
	fnc_getClientIP();
		
	//comSys.oExtComp.getMacAddress()
	//ds_input.setColumn(0,"userIp",comSys.oExtComp.getIPAddress());
	
	if(fv_YN == "T"){
		
		div_login.Static01.visible = true;
		
		div_login.edt_ID.enable = false;
		div_login.edt_PW.enable = false;
		
		div_login.Button00.enable = false;	//ID찾기
		div_login.Button01.enable = false;	//pw찾기
		div_login.btn_Login.enable = false;
		div_login.chk_saveID.enable = false;
		btn_Close.enable = false;
		
		ds_input.setColumn(0,"AutoLoginYN",fv_YN);
		fn_Login();
	}
}
 
/*===============================================================================
 * 2. Dataset 관련 Script
 *=============================================================================*/
	
 
/*===============================================================================
 * 3. Grid 관련 Script
 *=============================================================================*/
 
 
/*===============================================================================
 * 4. Component 관련 Script
 *=============================================================================*/
/********************************************************************************
 * Event	: Button onclick
 * Desc		: 버튼을 마우스로 버튼을 눌렀다가 떼었을 때 발생하는 Event
 *******************************************************************************/
function btn_Login_onclick(obj:Button,  e:ClickEventInfo)
{

   // alert(" 잠시,... 서버 작업중입니다... 30분후에 접속하세요 !");
   // return false;
	fn_Login();
}

/********************************************************************************
 * Event	: Button onclick
 * Desc		: 버튼을 마우스로 버튼을 눌렀다가 떼었을 때 발생하는 Event
 *******************************************************************************/
function btn_Close_onclick(obj:Button,  e:ClickEventInfo)
{
	// 종료
	close("CLOSE");
}
 
/*===============================================================================
 * 5. User Function 관련 Script
 *=============================================================================*/
/********************************************************************************
 * Desc		: 로그인(사용자 정보 조회)
 * Param	: 없음
 * Return	: 없음
 *******************************************************************************/
function fn_Login()
{
	if(fv_YN == "T"){

		div_login.edt_ID.value  = fv_userId;
		      
	}else{  
	
		fv_userId = div_login.edt_ID.value;
		var userPw = div_login.edt_PW.value;

		if (Base.isEmpty(fv_userId))
		{
			//gfn_msg("I0018", "", ["아이디"]);
			alert("아이디를 입력하십시오!","알림");
			div_login.edt_ID.setFocus();
			return;
		}
		

		if (Base.isEmpty(userPw))
		{
			//gfn_msg("I0018", "", ["비밀번호"]);
			alert("비밀번호를 입력하십시오!","알림");
			div_login.edt_PW.setFocus();
			return;
		}
	} 
	 
	//비밀번호 암호화 Encrypt 데이터  -------------------------------------////		
	/*objCrypto = new Crypto();
	objCrypto.init("seed", 256,'ANSI-X.923');
	objKey = objCrypto.getKey(fv_key);
	 //   var no_password = ds_list.getColumn(ds_list.rowposition,'NO_PASSWORD');
		
		var buffer = new Buffer(pw);
		var objBuffer = objCrypto.encrypt(buffer, objKey);		
		var ExtObj = new ExtCommon();
		var base64 = ExtObj.encodeBase64(objBuffer);
		 
		ds_input.setColumn(0,"encPWD",base64); // 암호화 비번..	  	 
	  */  
	// 비번 암호화..end ---------------------------------------------------- ////
	
	  ds_input.setColumn(0,"passWd",userPw);
	// ID 저장
	if (div_login.chk_saveID.value == "Y")
	{
		application.setPrivateProfile("ID", div_login.edt_ID.value);
		application.setPrivateProfile("CHKID", div_login.chk_saveID.value);
	}
	else
	{
		application.setPrivateProfile("ID", "");
		application.setPrivateProfile("CHKID", div_login.chk_saveID.value);
	}
  
	ds_input.setColumn(0,"noEmp",fv_userId); // ID..	 
	
	//비밀번호 실패횟수 update 처리--------------------시작
	//trace("변경전:"+ds_input.getRowType(0));
	ds_input.updatecontrol = false;
	ds_input.setRowType(0, Dataset.ROWTYPE_UPDATE);
	ds_input.updatecontrol = true;
	
	//trace("변경후:"+ds_input.getRowType(0));
	
	
	fsp_clear();
	fsp_addSave(
		""		// insert
		, "10.metlife/common:login_failCount_s"	// update
		, ""	// delete
		, ""							// flag column 명
		, ""							// key sql id
		, 0								// key 증가 값
		, "" 
		, 0 
		, "N"							// 실행타입
	);
	// 서버 호출
	
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input:U"			// inDs
		, ""							// outDs
		, ""	// args
		, ""
		, false
	);
	//비밀번호 실패횟수 update 처리--------------------끝
	
	//fsp_init();
	fsp_clear();	
	fsp_addSearch("common:login_s", false);
	fsp_addSearch("common:login_menu_s", false); 
	fsp_addSearch("common:SELECT_MYMENU", false);  
		
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"gds_userInfo=ds_userInfo gds_menu=ds_menu gds_favorite=ds_mymenu"	// outDs
		,""	// args 
		,"fn_loginAfter"
		,false
		,false
		,false
		,"loginChk" // trid
		// ,true // isSSL  사용....
	);
	
	
	 
}

		
// Client IP 체크...
function fnc_getClientIP()
{   // jsp 를 이용하여, 외부로 나가는 실제 아이피를 찾는다...
    transaction("select","FSPService::xp_ipCheck.jsp","","","","fn_IP_callback"); 
} 
function fn_IP_callback(sid, ecd, emsg) 
{  
 
 if (!Base.isEmpty(CLIENT_IPADDRESS))
   ds_input.setColumn(0,"userIp",CLIENT_IPADDRESS);   // 실제 IP
 else 
   ds_input.setColumn(0,"userIp",comSys.oExtComp.getIPAddress());  // 기존방식...
 }


/********************************************************************************
 * Desc		: 통신 콜백함수
 * Param	: 1. ErrorCode - Error Code
              2. ErrorMsg - Error Msg
              3. trId - transaction id
 * Return	: 없음
 *******************************************************************************/
function fn_loginAfter(ErrorCode, ErrorMsg, loginChk)
{
	var erInfo = null;
	//trace("error:"+ErrorMsg+" ErrorCode:"+ErrorCode);
	try{
            erInfo = ErrorMsg.split(":"); // 에로코드:메세지, SP에러메세지
	}catch(error){
		//alert(ErrorMsg); // SP 예외가 아닌경우 메세지만 출력
		return;
	}
	
	switch(erInfo[0]){
		case "LOGIN0001" : // 비밀번호 만료
			//comSys.showMsg(erInfo[1],"I");
			
			if(comSys.showMsg("비밀번호가 만료되어 갱신하시겠습니까?","Q"))
			{
				//만료 또는 초기 비밀번호 갱신팝업창 호출
				var oArgs = {
					pv_userId				: fv_userId
				};
				
				var rtn = comSys.openPopup("frame::ChangeExpPasswordRenew_p01.xfdl", "ChangeExpPasswordRenew_p01", oArgs); 
			}
			break;
		case "LOGIN0002" : // 일일 비밀번호 5회이상 실패. 임시비밀번호 발급 팝업으로 이동.
			
			// 2023.04.24 정성욱 과장 요청으로 초기화기능 없앰
			// 2024.03.07 유정목 수정 : 메가 담당자 요청으로 기존 사업단 문의 실행
			comSys.showMsg("비밀번호가 5회 이상 맞지 않아 잠긴 계정입니다. 사업단에 문의하세요.","I");
 			/*if(comSys.showMsg("해당 잠긴 계정에 대해 [비밀번호 초기화]를 진행하시겠습니까?","Q"))
 			{
 				//임시비밀번호 발급 팝업으로 이동.
 				var oArgs = {
 				};
 				
 				var rtn = comSys.openPopup("frame::popPasswordSearch.xfdl", "popPasswordSearch", oArgs); 
 			}*/
			break;
		case "LOGIN0004" : // 초기 비밀변호(Met!주민뒷7자리)로 로그인시. 비밀번호 변경 팝업으로 이동.
			
			if(comSys.showMsg("초기 비밀번호 변경을 해야 로그인이 가능합니다. 변경하시겠습니까?","Q"))
			{
				//만료 또는 초기 비밀번호 갱신팝업창 호출
				var oArgs = {
					pv_userId				: fv_userId
				};
				
				var rtn = comSys.openPopup("frame::ChangeExpPasswordRenew_p01.xfdl", "ChangeExpPasswordRenew_p01", oArgs); 
			}
			break;	
		default :
			//alert(erInfo[1]);
			break;
	} // End of switch
	
	
	//trace("gds_userInfo ==>"+gds_userInfo.saveXML());
	//trace("ErrorCode==>"+ErrorCode);
	//trace("ErrorMsg==>"+ErrorMsg);
	
	
	if(ErrorCode > -1)
	{
		gv_userId       = comSys.getUserInfo("사원코드");
		gv_userName     = comSys.getUserInfo("사원명");
		
		gv_Auth         = comSys.getUserInfo("권한명");
		gv_AuthCode     = comSys.getUserInfo("권한코드");	 
		
		gv_orgAuthCode  = comSys.getUserInfo("조직권한코드"); // 00:회사, 01:사업단, 02:본부, 03: , 04:지점, 05:센터, 06:팀, 99:FP
		gv_orgAuth      = comSys.getUserInfo("조직권한명");
		gv_orgAuthLevel = comSys.getUserInfo("조직권한레벨"); // 0:회사, 1:사업단,2:본부,3:지점,4:센터,5:팀,6:팀, 99:FP	
			
		// 조직정보 셋팅.
		gv_org1 = comSys.getUserInfo("사업단");
		gv_org2 = comSys.getUserInfo("본부");
		gv_org4 = comSys.getUserInfo("지점"); 
		gv_org5 = comSys.getUserInfo("센터");
		gv_org6 = comSys.getUserInfo("팀"); 
		 
		gv_org7 = comSys.getUserInfo("점포코드01");
		gv_org8 = comSys.getUserInfo("점포코드02");
		gv_org9 = comSys.getUserInfo("점포코드03"); 
		// 점포명 넣어주기
		gv_userDept = comSys.getUserInfo("지점명");
		
		// 휴대폰번호 설정.(발송할 인증번호 정보)
		userPhoneNum = comSys.transNullToEmpty(comSys.getUserInfo("휴대폰"));
		
		//직급명_new 설정값이 FP,CM,MP 사원 제외하고는 휴대폰인증(화면) 없이 로그인이 가능하다.
		empGbn = comSys.transNullToEmpty(comSys.getUserInfo("직급명_new"));
		
		// 전월 셋팅.//////////////////////
         // var today = Base.date.getDate(); 
         //gv_LastMonth = Base.date.addMonth(today, -1); 
         gv_LastMonth = comSys.getUserInfo("전월"); 
        // MAx 메뉴버전 : gv_MaxMnuVer
          gv_MaxMnuVer = comSys.getUserInfo("메뉴버전");
          gv_Multi     = comSys.getUserInfo("멀티권한여부");
          gv_Multi_01  = comSys.getUserInfo("멀티권한_사업단");
          gv_Multi_02  = comSys.getUserInfo("멀티권한_본부");
          gv_Multi_04  = comSys.getUserInfo("멀티권한_지점");
          gv_Multi_05  = comSys.getUserInfo("멀티권한_센터");
          gv_Multi_06  = comSys.getUserInfo("멀티권한_팀"); 
          
        gv_sawonGbn = comSys.getUserInfo("사원구분");  
        gv_dashboardGbn = comSys.getUserInfo("DashBoard_권한");
        // 조직레벨에 따른, 기본조회 점포코드 ////////////////////////////////////////
                 
           switch (gv_orgAuthCode) {
              case '00'    : gv_DeptQueryCode = "0000000000";  // 회사권한
						   break;
			  case '01'   : gv_DeptQueryCode = gv_org1; // 사업단
						   break;			   
			  case '02'   : gv_DeptQueryCode = gv_org2; // 본부
						   break;
			  //case '03'   : gv_DeptQueryCode = gv_org3; // 사용안함...
			  //			   break;
			  case '04'   : gv_DeptQueryCode = gv_org4; // 지점
						   break;
			  case '05'   : gv_DeptQueryCode = gv_org5; // 센터
						   break;
			  case '06'   : gv_DeptQueryCode = gv_org6; // 팀
						   break;			   			   			    			   
			  default    : gv_DeptQueryCode = "000";
						   break;
			}
    
    
	   // 전체 조직 셋팅 
	   /*
	   if (gv_orgAuthCode == '00'){
		   fsp_clear();	 	
		   fsp_addSearch("common:SELECT_ORG", false);  // 조직정보 추가로 가져오기.	
		   fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"gds_organAll=ds_orgAll"	// outDs
			,"afterGetOrg"	// args 
			,""
			,true 
		   );
		}   
	    */
	  
		  
		G_ISLOGIN = "Y";
	 
		if(fv_YN == "T"){//자동 재로그인
			gv_topFrame.form.reload();
			gv_bottomFrame.form.reload();
			gv_leftFrame.form.reload();
			gv_status = "WORK";
			gv_tabFrame.form.fn_tabCloseAll();
			
			//application.mainframe.position.width = 1280;
			//application.mainframe.position.height = 1024;
			application.mainframe.position.width = 1920;
			application.mainframe.position.height = 1040;
			
			this.close("OK");//로그인 완료.. 메인화면 이동!
			
		}else if(fv_YN == "F"){//첫로그인시 인증코드 div 호출
		
			if(empGbn == "FP" || empGbn == "CM" || empGbn == "MP"){//직급명_new 설정값이 FP,CM,MP 사원인 경우 휴대폰인증화면으로 이동.
				//휴대폰번호 체크 한 결과가 Y 인 경우만 휴대폰번호 인증화면 이동가능함.
				//휴대폰번호 등록이 안되어있거나, 자리수가 10~11자리가 아닌 경우 휴대폰번호 인증코드 발송이 안되므로 화면이동 제한됨.
				
				var phoneCheckYN = fn_onloadPhoneNum();
				if(phoneCheckYN == 'Y'){
					//로그인 1.Step 체크(로그인SP 체크 통과) 성공한 경우 form 이미지 변경
					form.style.background = "URL('theme://images/img_LOGIN_Bg_KakaoAuth.png')";
					
					//알림톡 인증 화면(div_alimTalkLoginAuth) 제어
					div_login.visible = false;
					div_login.enable = false;
					div_alimTalkLoginAuth.visible = true;
					div_alimTalkLoginAuth.enable = true;
					div_alimTalkLoginAuth.position.left = 40;
					div_alimTalkLoginAuth.position.top = 82;
					div_alimTalkLoginAuth.position.width = 319;
					div_alimTalkLoginAuth.position.height = 259;
					div_login.position.left = 432;
					div_login.position.top = 82;
					div_login.position.width = 319;
					div_login.position.height = 259;
				}
			} 
			else //if(empGbn != "FP" && empGbn != "CM" && empGbn != "MP"){//직급명_new 설정값이 FP,CM,MP 사원 제외하고는 휴대폰인증(화면) 없이 로그인이 가능하다.
			{
				this.close("OK");	//로그인 완료.. 메인화면 이동!
			}
			
		}
		//this.close("OK");
	} 
	 
}
function afterGetOrg(ErrorCode, ErrorMsg){

          // 지점
	      gds_organAll.filter("점포분류==04");  
		  gds_org1.copyData(gds_organAll,true);
		  
		  // 센터
	      gds_organAll.filter("점포분류==05");  
		  gds_org2.copyData(gds_organAll,true);
		  
	  	  // trace("gds_org2 ==>"+gds_org2.saveXML());
		  // 팀
	      gds_organAll.filter("점포분류==06");  
		  gds_org3.copyData(gds_organAll,true);
		
}
function edt_ID_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode == '13'){
	      fn_Login();
	   }
}

function edt_PW_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode == '13'){
	      fn_Login();
	   }
}
//첫로그인 화면에서의 로그인 버튼
function btn_Login_onkeydown(obj:Button, e:KeyEventInfo)
{
		if (e.keycode == '13'){
	      fn_Login();
	   }
}
//두번째로그인 화면(알림톡 로그인인증)에서의 로그인 버튼
function btn_Login2_onkeydown(obj:Button, e:KeyEventInfo)
{
	if (e.keycode == '13'){
	      callMainFrame();
	}
}
function Button02_onclick(obj:Button,  e:ClickEventInfo)
{
	//system.execBrowser("http://as82.kr/kgaasset/");
}

//비밀번호 찾기
function Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = {
		
	};
	
	var rtn = comSys.openPopup("frame::popPasswordSearch.xfdl", "popPasswordSearch", oArgs); 
}

//1.step(sp에서 로그인체크), 2.step 알림톡 인증코드 체크 모두 통과 후 메인 화면 호출
function callMainFrame() {
	var authCode = div_alimTalkLoginAuth.div_authItem.edt_authCode.value;//인증코드

	if(alimSendYN == 'F'){
		alert("발송버튼 클릭하여 인증코드 발송해주세요.","알림");
		div_alimTalkLoginAuth.div_authItem.btn_sendAuthCode.setFocus();
		return;
	}else if (Base.isEmpty(authCode))
	{
		//gfn_msg("I0018", "", ["아이디"]);
		alert("인증코드를 입력하십시오!","알림");
		div_alimTalkLoginAuth.div_authItem.edt_authCode.setFocus();
		return;
	}else if(authCodeYN == 'F'){
		alert("[인증] 버튼 클릭을 통한 인증코드 체크 후 로그인 바랍니다.","알림");
		div_alimTalkLoginAuth.div_authItem.edt_authCode.setFocus();
		return;
	}
	
	this.close("OK");//로그인 완료.. 메인화면 이동!

}

//인증코드 체크
function div_search_btn_thisM_onclick(obj:Button,  e:ClickEventInfo)
{
	var authCode = div_alimTalkLoginAuth.div_authItem.edt_authCode.value;
	if (Base.isEmpty(authCode))
	{
		//gfn_msg("I0018", "", ["아이디"]);
		alert("인증코드를 입력하십시오!","알림");
		div_alimTalkLoginAuth.div_authItem.edt_authCode.setFocus();
		return;
	}

	//인증코드 체크 결과 text visible처리
	div_alimTalkLoginAuth.div_authItem.sta_authCodeChkText.visible = true;
	
	//인증코드 체크
	
	var authCothJSP = ds_output.getColumn(0, "authCode");//JSP에서 랜덤 추출한 인증코드(숫자형태6자리)
	
	if(authCothJSP == authCode){
		authCodeYN = "T";//인증코드 확인 성공!
	}else{
		authCodeYN == "F"//인증코드 불일치 실패!
	}
	
	if(authCodeYN == "T"){
		div_alimTalkLoginAuth.div_authItem.sta_authCodeChkText.text = "(인증코드가 정상확인되었습니다.)";
		div_alimTalkLoginAuth.div_authItem.sta_authCodeChkText.color = "green";
		div_alimTalkLoginAuth.btn_Login.setFocus();
	}else if(authCodeYN == "F"){
		div_alimTalkLoginAuth.div_authItem.sta_authCodeChkText.text = "(인증코드가 올바르지 않습니다.)";
		div_alimTalkLoginAuth.div_authItem.sta_authCodeChkText.color = "red";
	}
		
}

//핸드폰 발송번호 체크
function div_alimTalkLoginAuth_div_authItem_btn_sendAuthCode_onclick(obj:Button,  e:ClickEventInfo)
{
	var phoneNum1 = div_alimTalkLoginAuth.div_authItem.edt_phoneNum1.value;
	var phoneNum2 = div_alimTalkLoginAuth.div_authItem.edt_phoneNum2.value;
	var phoneNum3 = div_alimTalkLoginAuth.div_authItem.edt_phoneNum3.value;
	var phoneNum123 = phoneNum1 + phoneNum2 + phoneNum3;
	
	if (Base.isEmpty(phoneNum1))
	{
		alert("휴대폰번호1 를 입력하십시오!","알림");
		div_alimTalkLoginAuth.div_authItem.edt_phoneNum1.setFocus();
		return;
	}else if (Base.isEmpty(phoneNum2))
	{
		alert("휴대폰번호2 를 입력하십시오!","알림");
		div_alimTalkLoginAuth.div_authItem.edt_phoneNum2.setFocus();
		return;
	}else if (Base.isEmpty(phoneNum3))
	{
		alert("휴대폰번호3 를 입력하십시오!","알림");
		div_alimTalkLoginAuth.div_authItem.edt_phoneNum3.setFocus();
		return;
	}
	
	//알림톡 발송 처리 로직*********************************************************************시작
	if(comSys.showMsg(phoneNum1+"-"+phoneNum2+"-"+phoneNum3+" 의 번호로 인증번호를 전송하시겠습니까?\n\n* 휴대폰번호가 변경된 경우 지점 OM에게 변경요청 후 진행바랍니다.","Q"))
	{
		alert("해당 휴대폰번호로 인증코드를 발송하였습니다. 확인바랍니다.","알림");
		alimSendYN = "T";//휴대폰번호로 인증코드 발송여부 확인!
		
		//인증코드 초기화
		authCodeYN = "F";//인증코드 확인여부 초기화
		div_alimTalkLoginAuth.div_authItem.edt_authCode.value = "";//인증코드 데이터 초기화
		div_alimTalkLoginAuth.div_authItem.sta_authCodeChkText.visible = false;//인증코드 체크 결과 text visible처리
		
		//var objDate = new Date();
		//var today = objDate.toFormatString("%Y%m%d%H%M%S");
		
		//사원코드,수신번호 jsp로 파라메터 전송.
		transaction("alimResult"
		, "FSPService::Jsp/alimSend.jsp?empCode="+fv_userId+"&receivePhoneNum="+phoneNum123
		, ""
		, "ds_output=ds_output"
		, "in_var2=2"
		, "fn_afterSend"
		, true  //true(비동기식) [false : 동기식]
		, 0
		, false);

	}
	//알림톡 발송 처리 로직*********************************************************************끝
	
	
	
	
}
/******************************************************************************
 * Function name: gf_JSONToString
 * Description	: JSON Object를 JSON String으로 변환하여 리턴한다.
 * Parameter 	: JSON Object
 * Return		: JSON String
 ******************************************************************************/
function gf_JSONToString(object)
{
    var isArray = (object.join && object.pop && object.push
                    && object.reverse && object.shift && object.slice && object.splice);
    var results = [];
 
    for (var i in object) {
        var value = object[i];
         
        if (typeof value == "object") 
            results.push((isArray ? "" : "\"" + i.toString() + "\" : ")
                             + gf_JSONObjectToString(value));
        else if (value)
            results.push((isArray ? "" : "\"" + i.toString() + "\" : ") 
                            + (typeof value == "string" ? "\"" + value + "\"" : value));
    }
     
    return (isArray ? "[" : "[{") + results.join(", ") + (isArray ? "]" : "}]");
}

function gf_StringToJSON(strJson)
{
    return eval("(" + strJson + ")");
}

//인증체크 div 화면 view시 로그인유저의 휴대폰정보 설정하기.
function fn_onloadPhoneNum() {
	//return 'Y' : 로그인 계정에 등록된 휴대폰번호가 정상인 경우. 인증화면으로 이동가능 처리.
	//return 'N' : 로그인 계정에 등록된 휴대폰번호가 없거나 자리수가 안맞는경우. 인증화면으로 이동못하게 하기위함.

	if(userPhoneNum == ''){
		alert("해당 로그인 계정의 휴대폰번호가 설정되어 있지않습니다.\n\n지점 OM에게 확인요청 후 진행바랍니다.","알림");
		return 'N';
	}else if(userPhoneNum.length == 11){// 휴대폰번호(010-1111-2222) 010 으로 시작하는 11자리의 길이
		phoneNum1 = userPhoneNum.substring(0,3);
		phoneNum2 = userPhoneNum.substring(3,7);
		phoneNum3 = userPhoneNum.substring(7,11);
		//trace(phoneNum1+"-"+phoneNum2+"-"+phoneNum3);
		
		//휴대폰번호 1,2,3 값 설정
		div_alimTalkLoginAuth.div_authItem.edt_phoneNum1.value = phoneNum1;
		div_alimTalkLoginAuth.div_authItem.edt_phoneNum2.value = phoneNum2;
		div_alimTalkLoginAuth.div_authItem.edt_phoneNum3.value = phoneNum3;
		
		return 'Y';
	}else if(userPhoneNum.length == 10){// 휴대폰번호(011-111-2222) 010 으로 시작하지 않는 10자리의 길이
		phoneNum1 = userPhoneNum.substring(0,3);
		phoneNum2 = userPhoneNum.substring(3,6);
		phoneNum3 = userPhoneNum.substring(6,10);
		//trace(phoneNum1+"-"+phoneNum2+"-"+phoneNum3);
		
		//휴대폰번호 1,2,3 값 설정
		div_alimTalkLoginAuth.div_authItem.edt_phoneNum1.value = phoneNum1;
		div_alimTalkLoginAuth.div_authItem.edt_phoneNum2.value = phoneNum2;
		div_alimTalkLoginAuth.div_authItem.edt_phoneNum3.value = phoneNum3;
		
		return 'Y';
	}else {
		alert("해당 로그인 계정의 휴대폰번호 자리수가 10자리 또는 11자리가 아닙니다.\n\n지점 OM에게 확인요청 후 진행바랍니다.","알림");
		return 'N';
	}
}

function fn_afterSend(){
	
	//trace(ds_output.saveXML());
	//trace(ds_output.getColumn(0,"authCode"));//JSP에서 랜덤 추출한 인증코드6자리 출력.
}