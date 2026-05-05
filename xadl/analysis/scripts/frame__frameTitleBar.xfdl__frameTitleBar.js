/********************************************************************************
 * Name			:  frameTitleBar.xfdl
 * Title		: 타이틀바 화면
 * Desc			: 타이틀바 화면
 * 작성자		: 양경호
 * 작성일		: 2015.12.29
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	

	
	if(gv_action == "TEST_KGA_MAIN") test_ver.visible = true;
	var sUserNm = gv_userName + " (" + gv_userId + ") "+gv_userDept +" "+comSys.getUserInfo("직책");
	sta_userNm.text = sUserNm;
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/


/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/



/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/


/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
/*function frameTitleBar_ontimer(obj:Form, e:TimerEventInfo) {
	var sMM = gv_timer.substr(0,3);  // gv_timer = 6000 앞에 두자리...60분, 00 초.
	var sSS = gv_timer.substr(3,2);
	
	var nMM;
	var nSS;
	
	if(sSS == "00") {
	    nMM = parseInt(sMM);
	    
	    --nMM;
	    
	    sSS = "59";
	} else {
	    nSS = parseInt(sSS);
	    
	    --nSS;
	}
	
	if(!Base.isEmpty(nMM)) {
	    sMM = (nMM.toString().length == 1) ? "0"+nMM : nMM.toString();
	}
	
	if(!Base.isEmpty(nSS)) {
	    sSS = (nSS.toString().length == 1) ? "0"+nSS : nSS.toString();
	}

    stc_timer.text = "<b v='true'>"+sMM+" : "+sSS+"</b>";
    gv_timer = sMM+sSS;
}
*/
// 로그아웃
function Button01_onclick(obj:Button,  e:ClickEventInfo) {
	if(comSys.showMsg("I0114","Q")) {
	    application.exit();
	}
}

// 비밀번호 변경
function Button02_onclick(obj:Button,  e:ClickEventInfo) {
	var rtn = comSys.openPopup("Mypage::ChangePassword_p01.xfdl", "ChangePassword_p01", "");
}
function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var rtn = comSys.openPopup("Company::CustomerSMS.xfdl", "CustomerSMS", "");
}
