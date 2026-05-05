// UI 프레임셋 alias 정의
var gv_topFrame;			// 상단메뉴 Frame
var gv_leftFrame;			// 좌측메뉴 Frame
var gv_FrameSet;			// HOME, 마이메뉴, 좌측메뉴, 업무영역 HFrameSet
var gv_workFrame;			// 업무영역 Frame
var gv_tabFrame;			// Tab메뉴 Frame
var gv_bottomFrame;			// 업무영역 Frame
var gv_homeFrame;			// Home Frame
var gv_VFrameSetMain;		// 상단메뉴 및 Home Frame, HFrameSet0 으로 구성
var gv_VFrameSet;			// Tab메뉴 및 Work FrameSet 으로 구성
var gv_HFrameSet;
var gv_TitleBarFrame;       // Title Frame

// Application에서 Global하게 사용하는 변수
var gv_status = "HOME";		// HOME or WORK 값을 가짐
var gv_statusLeft = "HIDE";	// SHOW or HIDE 값을 가짐
var gv_activeWinId;			// Active화면 Id

// 시스템환경변수에서 설정한 값
var gv_themeFile;				// theme File Id
var gv_styleFile;				// css   File Id
var gv_maxOpenMenu = 0;				// 최대화면수
var gv_quickMenuYN;				// QuikMenu 사용 여부
var gv_bLogin = false;          //로그인 여부
// Application 최초 실행시 발생하는 이벤트
function application_onload(obj:Object, e:LoadEventInfo)
{

    //---------------------------------------------------    <Service prefixid="svc_dev" type="JSP" url="http://61.36.95.178:7010/" version="0" communicationversion="0" cachelevel="none"/>
    // adl별로 실행모드 설정
    //-----------------------------------------------------------------------
	var sXadlUrl = application.xadl;
    //trace("sXadlUrl : " + sXadlUrl);
	var sUrl     = sXadlUrl.substr(sXadlUrl.indexOf("//") + 2);
	    sUrl     = sXadlUrl.substring(0, sXadlUrl.indexOf('/xplatform')+1);   
	var port = "";

	//각각의 Frame alias 정의
	gv_VFrameSetMain = application.mainframe.VFrameSet0;
	gv_HFrameSet     = application.mainframe.VFrameSet0.HFrameSet0;
	gv_VFrameSet     = application.mainframe.VFrameSet0.HFrameSet0.VFrameSet1;
	gv_workFrame     = application.mainframe.VFrameSet0.HFrameSet0.VFrameSet1.workFrameSet;

	gv_topFrame      = application.mainframe.VFrameSet0.Top;
	gv_homeFrame     = application.mainframe.VFrameSet0.HFrameSet0.VFrameSet1.homeFrame;
	gv_leftFrame     = application.mainframe.VFrameSet0.HFrameSet0.Left;
	gv_tabFrame      = application.mainframe.VFrameSet0.HFrameSet0.VFrameSet1.Tab;
	gv_bottomFrame   = application.mainframe.VFrameSet0.Bottom;
	
	//테마변경
	application.themeid = gv_themeId+".xtheme";
	
	// 로그인 팝업
	rtn = afn_loginProcess();

	if (rtn == "OK")
	{
		afn_setFrameSize();	
		afn_setTitlebar();
		
		if (gv_action == 'MetTEST'){
		   gv_topFrame.formurl     = "frame::frameTop_TEST.xfdl";
		   }
		else
		{
 		   gv_topFrame.formurl     = "frame::frameTop.xfdl";	
 		}
  		gv_leftFrame.formurl    = "frame::frameLeft.xfdl";
  		
  		//if(parseInt(gv_orgAuthCode) < 06  ){
			gv_homeFrame.formurl    = "frame::frameHome.xfdl";
  		//}else{
		//	gv_homeFrame.formurl    = "frame::frameHome_FP.xfdl";
  		//}

  		gv_tabFrame.formurl     = "frame::frameTab.xfdl";
		gv_bottomFrame.formurl  = "frame::frameBottom.xfdl";
		application.mainframe.visible = true;
		application.mainframe.activate();
	}
	else if (rtn == "CLOSE")
	{
		exit();
	}
}

function afn_loginProcess()
{
	var nMoniterIndex = system.getMonitorIndex(system.cursorx, system.cursory); //모니터번호
	var objScreenSize = system.getScreenRect(nMoniterIndex);
	var nScreenLeft   = objScreenSize.left;
	var nScreenTop    = objScreenSize.top;
	var nScreenRight  = objScreenSize.right;
	var nScreenBottom = objScreenSize.bottom;
	var nScreenWidth  = nScreenRight - nScreenLeft;
	var nScreenHeight = nScreenBottom - nScreenTop;
	
	//로그인 화면 기동
	//application.mainframe.visible = true;
	application.mainframe.position.width = 0;
	application.mainframe.position.height = 0;

	var objFrame = new ChildFrame("Login", nScreenLeft+(nScreenWidth/2)-202, nScreenTop+(nScreenHeight/2)-123, nScreenLeft+(nScreenWidth/2)+202,  nScreenTop+(nScreenHeight/2)+123);
	objFrame.showtitlebar  = false;
	objFrame.layered = true;
	objFrame.style.background = "transparent";
	objFrame.showontaskbar =  true;
	objFrame.formurl = "frame::frameLogin.xfdl";
	var rtn = objFrame.showModal("Login", application.mainframe);

	//application.mainframe.position.width = 1280;
	//application.mainframe.position.height = 1024;
	//return rtn;
	
	/** 화면사이즈 변경 작업 **/
	application.mainframe.position.width = 1920;
	application.mainframe.position.height = 1040;
	return rtn;
	
}

// 새로고침시 적용
function afn_formRefresh(userId)
{
	var nMoniterIndex = system.getMonitorIndex(system.cursorx, system.cursory); //모니터번호
	var objScreenSize = system.getScreenRect(nMoniterIndex);
	var nScreenLeft   = objScreenSize.left;
	var nScreenTop    = objScreenSize.top;
	var nScreenRight  = objScreenSize.right;
	var nScreenBottom = objScreenSize.bottom;
	var nScreenWidth  = nScreenRight - nScreenLeft;
	var nScreenHeight = nScreenBottom - nScreenTop;
	
	//로그인 화면 기동
	//application.mainframe.visible = true;
	application.mainframe.position.width = 0;
	application.mainframe.position.height = 0;
	
	var objFrame = new ChildFrame("Login", nScreenLeft+(nScreenWidth/2)-202, nScreenTop+(nScreenHeight/2)-123, nScreenLeft+(nScreenWidth/2)+202,  nScreenTop+(nScreenHeight/2)+123);
	objFrame.showtitlebar  = false;
	objFrame.layered = true;
	objFrame.style.background = "transparent";
	objFrame.showontaskbar = true;
	objFrame.formurl = "frame::frameLogin.xfdl";
	var rtn = objFrame.showModal("Login", application.mainframe,{pv_userId:userId, pv_YN:"T"});
	
	//application.mainframe.position.width = 1280;
	//application.mainframe.position.height = 1024;
	//return rtn;
	
	/** 화면사이즈 변경 작업 **/
	application.mainframe.position.width = 1920;
	application.mainframe.position.height = 1040;
	return rtn;
}





function afn_setTitlebar()
{
	var objTitlebar = application.mainframe.titlebar;
	var nDivWid = 600;
	var nRightG = 90;
	var nCx	    = application.mainframe.position.width;

	var objDiv = new Div();
	objDiv.init("div_title", (nCx - nRightG - nDivWid), 0, (nCx - nRightG), 26);
	objTitlebar.addChild(objDiv.name, objDiv);
	objDiv.scrollbars = "none";
	objDiv.url = "frame::frameTitleBar.xfdl";
	objDiv.show();
	
	gv_TitleBarFrame = objTitlebar.div_title;
    
    gv_bLogin = true;
}


/*-----------------------------------------------------------------------
 * 설명    : mainframe 크기 및 위치 설정
               - 해상도가 1280x762 보다 작을경우 Maximize
               - 모니터의 가운데에 뜨도록 함
             LeftTab, LeftMenu, VFrameSet1, Home의 크기 및 위치 설정
 *-----------------------------------------------------------------------*/
function afn_setFrameSize()
{
	// mainframe 크기 및 위치 설정
	var nMoniterIndex = system.getMonitorIndex(system.cursorx, system.cursory);
	var strScreenRes  = system.getScreenResolution(nMoniterIndex);
	var nScreenX      = new Number(strScreenRes.split(" ")[0]);
	var nScreenY      = new Number(strScreenRes.split(" ")[1]);
	var objScreenSize = system.getScreenRect(nMoniterIndex);
	var nScreenLeft   = objScreenSize.left;
	var nScreenTop    = objScreenSize.top;
	var nScreenWidth  = objScreenSize.width;
	var nScreenHeight = objScreenSize.height;

//	if (nScreenX < 1280 || nScreenY < 1024)
//	{
//		application.mainframe.openstatus = "maximize";
//	}
//	else
//	{
//		application.mainframe.move(nScreenLeft + nScreenWidth/2 - 1280/2, nScreenTop + (nScreenHeight-40)/2 - 984/2);
//	}

	/** 화면사이즈 변경 작업 **/
	if (nScreenX < 1920 || nScreenY < 1040)
	{
		application.mainframe.openstatus = "maximize";
	}
	else
	{
		application.mainframe.move(nScreenLeft + nScreenWidth/2 - 1920/2, nScreenTop + (nScreenHeight-40)/2 - 1040/2);
	}
}


function afn_Dialog(strId, strURL, nLeft, nTop, nWidth, nHeight, bShowTitle, strAlign, isModeless)
{
    // Modeless의 경우 창이 이미 떠있으면 포커스만 이동
    if ( isModeless ) {
        var objPopup = application.popupframes[strId];
        
        if ( objPopup != null ) {
            if ( objPopup.openstatus == "minimize" ) {
                objPopup.openstatus = "normal";
            }
            
            objPopup.setFocus();
            return;
        }
    }
    
    var newChild = null;
    var objParentFrame = mainframe;
    var nRight  = 0;
    var nBottom = 0;
    var bAutoSize = false;
    
    if ( nLeft < 0 )    nLeft = system.cursorx;
    if ( nTop < 0 )     nTop  = system.cursory;
    
    if ( nWidth < 0 && nHeight < 0) {
        bAutoSize = true;
    }
    
    newChild = new ChildFrame;
    
    nRight  = nLeft + nWidth;
    nBottom = nTop + nHeight;
    
    // 화면 밖으로 벗어나는 Dialog 방지
    var nMonitor = system.getMonitorIndex((nLeft+nRight)/2,(nTop+nBottom)/2);
    var rectScreen = system.getScreenRect(nMonitor);
    
    if(nBottom > rectScreen.bottom) {
        nTop = rectScreen.bottom - (nBottom - nTop);
        nBottom = rectScreen.bottom;
    } 
    
    if(nTop < rectScreen.top) {
        nBottom = rectScreen.top + (nBottom - nTop);
        nTop = rectScreen.top;
    }
    
    if(nRight > rectScreen.right) {
        nLeft = rectScreen.right - (nRight - nLeft);
        nRight = rectScreen.right;
    }
    
    if(nLeft < rectScreen.left) {
        nRight = rectScreen.left + (nRight - nLeft);
        nLeft = rectScreen.left;
    }
    
    newChild.init(strId, nLeft, nTop, nRight, nBottom, strURL);
    
    if (!bShowTitle) newChild.showtitlebar = false;
    
    if(bShowTitle) {        // 메뉴화면을 팝업화면으로 동시 사용할때
        newChild.style.background = "transparent";
        newChild.style.border = "1 solid #2d6da3";
    } else {
        newChild.style.background = "transparent";
        newChild.style.border = "0px none #ffffffff";
    }
    newChild.layered  = true;
    newChild.autosize = bAutoSize;
    
    if (isModeless == true) {
        return newChild.showModeless(objParentFrame, "");
    } else {
        var rtn = newChild.showModal(objParentFrame, "");
        return rtn;
    }
}

function application_onerror(obj:Object, e:ErrorEventInfo)
{
	// statuscode에 서버의 에러코드가 넘어옴
	/*
	trace("=========== Application On Error ===========");
	trace("errorcode 	: ["+e.errorcode+"]");
	trace("errormsg 	: ["+e.errormsg+"]");
	trace("errorobj 	: ["+e.errorobj.name+"]");
	trace("eventid 		: ["+e.eventid+"]");
	trace("locationuri 	: ["+e.locationuri+"]");
	trace("requesturi 	: ["+e.requesturi+"]");
	trace("statuscode 	: ["+e.statuscode+"]");
	*/
	// 사용자가 ESC키를 눌렀을 경우 ESC통신 중단 방지처리
	if (e.errorcode == -2147418039) 
	{
		//return true;  // ESC 안먹게...ESC 해도 통신중단 안되게...할지..
		//application.setWaitCursor(false) 
		application.usewaitcursor=true; // 프로그래스바가 팝업 으로 되어 있을경우는 팝업을 닫는 동작을 처리. // 문제는 디비에 진행된 트랜젝션은 살아있음.
		
	}

	// Theme 화일에서 이미지를을 찾을 수 없습니다.
	if (e.errorcode == 65552) 
	{
		return true;
	}
	
	var strErrMsg  = "ErrorCode : " + e.statuscode + " \n";
		strErrMsg += "ErrorCode : " + e.errormsg ;
	
}

var isActivateFrame = true; //frame이 닫히는 중인지 구분하기 위해
function MainFrame_onclose(obj:MainFrame, e:CloseEventInfo)
{
	isActivateFrame = false; //개별 frame이 닫힐때 오류 방지를 위해
}

function MainFrame_onsize(obj:MainFrame, e:SizeEventInfo)
{
	afn_move(e.cx); //titlebar에 추가한 항목 위치 조정
}

function afn_move(nCx)
{
	if(gv_bLogin)
	{
		var nDivWid = 500;
		var nRightG = 90;
		var nCx	    = application.mainframe.position.width;
	
		gv_TitleBarFrame.position = "absolute "+(nCx - nRightG - nDivWid)+" 0 "+(nCx-90)+" 26";
	    //gv_TitleBarFrame.position.right = (nCx-90);
		//gv_TitleBarFrame.position.left = gv_TitleBarFrame.position.right-270;
	}
}


/********************************************************************************
 * Event	: Application onbeforeexit
 * Desc		: 애플리케이션이 종료되기 전에 발생하는 이벤트
 *******************************************************************************/
function application_onbeforeexit(obj:Object, e:ExitEventInfo)
{
// 	try {
// 		gv_homeFrame.form.push_close();
// 	} catch (e) {trace(e);}
}
