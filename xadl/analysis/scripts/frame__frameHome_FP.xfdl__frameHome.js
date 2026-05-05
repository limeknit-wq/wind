/********************************************************************************
 * Name			: frameHome_FP.xfdl
 * Title		: 메인 화면 FP용
 * Desc			: 메인 화면 FP용
 * 작성자		: 양경호
 * 작성일		: 2016.12.08
 * 변경사항	: 
 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

//var fv_OrgAuthCode	= comSys.getUserInfo('조직권한코드');
var fv_NO_EMP      	= gv_userId;

var fv_curPage = 1;
var fv_totalCnt= 0;
 
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
 
	gfn_loadForm(obj);
	
	//공통코드 설정
	//var param = [
	//		{code:"IS40", dsName:"ds_IS40",targetObj:div_layout.div_main.Combo00} //증명서종류		 	        
//
	//	];
		
	//공통코드 가져오기
	//gfn_comCode(param);	
	
    fn_createLinkBtn();
    
    //공지사항조회
   // var sMOD = div_layout.div_main.Tab00.tabindex;
	fn_NoticeSearch();
	
	//게시판 테이블 정보 조회
	fn_searchBoardInfo();
	
	//팝업
    fn_PopOpen();
    
    fn_chartSearch();
     
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	div_layout.div_main.Combo00.index = -1;
}
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
/**
* 신계약 업적 조회
*/
function fn_chartSearch(){
		
		fsp_clear();
		fsp_addSearch("report:Home_p01_s2", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_contractList=ds_output_fp2"// outDs
			,"" //"사원코드="+fv_NO_EMP // args 
			,""
			,true
			);	
	
}
 
 /**
* 공지사항 게시판 정보 - 상세보기시 필요함..
*/
 function fn_searchBoardInfo()
{

	fsp_clear();
	fsp_addSearch("community:BoardList_01_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_boardInfo=ds_output"	// outDs
		,"BOARD_ID=00001"	// args 
		,"fn_searchBoardInfo2"
		,true   //isErrorNotCall

	); 
	  
}

 
 /**
* 지점 공지사항 게시판 정보 - 상세보기시 필요함..
*/
 function fn_searchBoardInfo2()
{

	fsp_clear();
	fsp_addSearch("community:BoardList_01_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_boardInfo00=ds_output"	// outDs
		,"BOARD_ID=00009"	// args 
		,""
		,true   //isErrorNotCall

	); 
	  
}
 
/**
* 공지사항 조회
*/
function fn_NoticeSearch()
{

	fsp_clear();
	fsp_addSearch("main:frameHome_NoticeList_s",false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_NoticeList=ds_output_notice"//sDsGbn	// outDs
		,"MOD=NT"//+sMOD	// args 
		,"fn_JijumNoticeSearch"
		,true
	);    
      
}
 
/**
* 지점공지사항 조회
*/
function fn_JijumNoticeSearch()
{
   // if(fv_OrgAuthCode == "04"|| fv_OrgAuthCode == "05"){
//			fv_OrgAuthCode = fv_OrgAuthCode;
//		}else{
//			fv_OrgAuthCode = "";
//		}
		trace(gv_orgAuthCode);
	fsp_clear();
	fsp_addSearch("community:Bo_BoardList_jisa_home_s2",false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_NoticeList_J=ds_output_notice_j"// outDs
		,"BOARD_ID=00045 BOARD_TABLE=BO_BOARD_00045" // 조직권한코드="+gv_orgAuthCode// args 
		,""
		,true
	);      
}

/**
* 팝업 조회
*/
function fn_PopOpen()
{
	var	sDsGbn = "";

	fsp_clear();
	fsp_addSearch("main:MainPopupOpen_s",false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_popup=ds_output_pop"	// outDs
		,""	// args 
		,"fn_afterPopup"
		,true
	);    
      
}

/**
* 팝업 오픈
*/
function fn_afterPopup(){
	
	var sMainSize = application.mainframe.position;
// 	
// 	trace("전체 ==>"+application.mainframe.position);
// 	trace("left ==>"+application.mainframe.position.left);
// 	trace("top   ==>"+application.mainframe.position.top);
// 	trace("right ==>"+application.mainframe.position.right);
// 	trace("bottom ==>"+application.mainframe.position.bottom);
// 	
// 	trace("width ==>"+application.mainframe.position.width);
// 	trace("height ==>"+application.mainframe.position.height);

	var sCloseType; 	//오픈타입
	var sNSEQNO;        //일련번호
	var chkID;          //안보기 체크여부
	 
	var j = 0;		//팝업띄운 창 갯수
	for(var i=0; i < ds_popup.getRowCount(); i++){
		
		var sOpenYn = true; //팝업오픈 가능여부
		
		sCloseType = ds_popup.getColumn(i,"OPEN_TYPE"); 			//오픈타입
		sNSEQNO = ds_popup.getColumn(i,"NSEQNO"); 					//일련번호
		chkID = application.getPrivateProfile("CHKID_"+sNSEQNO+"_"+fv_NO_EMP); 	//안보기 체크여부
		
		if(sCloseType == '01'){
	
			var today = Base.date.getDate();
			
			if(chkID == today){
				sOpenYn = false;
			}
			
		}else if(sCloseType == '02'){
			 
			if(chkID == "T"){
				sOpenYn = false;
			}
			
		}
	
		// 팝업 띄우기
		if(sOpenYn){
	
			var sWIDTH = ds_popup.getColumn(i,"OPEN_WIDTH");
			var sHEIGHT = ds_popup.getColumn(i,"OPEN_HEIGHT");
 
			var sTOP = application.mainframe.position.top;
			var sLEFT = application.mainframe.position.left;
			
				sTOP = 10;// sTOP+(j*10);
				sLEFT = sLEFT+(j*150);
			
			if(sTOP >= 100){
				sTOP = 10;
				//sTOP =  sTOP+(j*100);
			}
			
			if(sLEFT >= 1500){
				sLEFT = 120;
				sLEFT = sLEFT+(j*300);
			}
			
			j = j+1;	
					
			var oArgs = {  
						  pv_NSEQNO:	sNSEQNO,
						  pv_TITLE:		ds_popup.getColumn(i,"TITLE"),
						  pv_BBS:		ds_popup.getColumn(i,"BBS_NO"),
						  pv_LINK:		ds_popup.getColumn(i,"LINK_NO"),
						  pv_OPEN:		ds_popup.getColumn(i,"OPEN_TYPE"),
						  pv_TYPE:		ds_popup.getColumn(i,"POPUP_TYPE"),
						  pv_PATH:		ds_popup.getColumn(i,"POPUP_PATH"),
						  pv_CON:		ds_popup.getColumn(i,"CON"),
						  pv_NO_SORT:	ds_popup.getColumn(i,"NO_SORT"),
// 						  pv_top:  		sTOP,
// 						  pv_left:  	sLEFT,
// 						  pv_width:		sWIDTH,
// 						  pv_height:	sHEIGHT
						 };    
		 
			var sOption = "autosize=false,resizable=true,modeless=true,width="+sWIDTH+",height="+sHEIGHT+",top="+sTOP+",left="+sLEFT;
 
			var rtn = comSys.openPopup("Company::MainPopupOpen.xfdl", "MainPopupOpen_"+sNSEQNO, oArgs, sOption);
		}
 
	}
}


/**
* 뉴스 조회
*/
function div_layout_div_main_Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	fn_searchBoardInfo(e.postindex);
}

 
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
 
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
 * 일일리포트팝업
 */
function fn_dayListPop(){

	var oArgs = "";  
	             
    var rtn = comSys.openPopup("Report::Home_p01.xfdl", "Report_p01", oArgs, "autosize=false,status=true,modeless=true,width=600,height=891");	

}

function fn_createLinkBtn()
{
    var nGap = 55;
    var nLeft = 0;
    var oDiv = div_layout.div_main.div_linkNavigation.div_linkContents;
    var nBtnNm = "";
    var oLinktn;
    
    for(var i=0; i<ds_link.rowcount; i++)
    {
        nBtnNm = "btn_link_"+i;
        oLinktn = new Button(nBtnNm, nLeft, 0, nLeft+105, 114);
        
        oDiv.addChild(nBtnNm,oLinktn);
        oLinktn.class = ds_link.getColumn(i,"CLASS_ICON");
        oLinktn.text = ds_link.getColumn(i,"NM_ICON");
        oLinktn.taborder = i;
        oLinktn.onclick.setHandler(oButton_onclick);
       
        oLinktn.show();
        nLeft = nLeft+91+nGap;
        
        oDiv.position.right = oLinktn.position.right;
    }
        
    fn_setLinkNaviBtn();
}
 
function oButton_onclick(obj:Button, e:ClickEventInfo)
{
   
   // 자동차견적비교(1) : 자동로그인처리 
   var kcarURL;
   var juminNo = gds_userInfo.getColumn(0,"주민번호")
   kcarURL ="http://kgacar.com/login_ok_tams.asp?NO_EMP="+gv_userId+"&JUMIN="+juminNo+"&menuID=";
   ds_link.setColumn(1,"URL",kcarURL);
   
   // 사이버교육센터(3),보장분석(4) : 자동로그인처리 
   var cyber_ID = "kga"+gv_userId;
   var cyber_NM = gv_userName;
   
   var cyber_URL;    
   var cyber_URL2;
   
   cyber_URL ="http://nktams.kgaasset.com/KGA/Company/xp_homeLink.jsp?gbn=1&cyber_ID="+cyber_ID+"&cyber_NM="+cyber_NM;   
   cyber_URL2 ="http://nktams.kgaasset.com/KGA/Company/xp_homeLink.jsp?gbn=2&cyber_ID="+cyber_ID+"&cyber_NM="+cyber_NM;
   
   ds_link.setColumn(3,"URL",cyber_URL);
   ds_link.setColumn(5,"URL",cyber_URL2);
    
   
	
	var i = obj.taborder; // button.taborder 에 임시로, 커럼 순서값을 넣고가져온다. 
    var linkType = ds_link.getColumn(i,"LINKTYPE");
    // trace(obj.name + " : " + obj.text+":"+ obj.taborder + ":" + linkType);
    if (linkType == "URL"){
	  system.execBrowser(ds_link.getColumn(i,"URL")); 
	}else if(linkType == "POP"){
		var URL = ds_link.getColumn(i,"URL");
		
		var oArgs = {pv_sIdx:null, pv_sFPemp:null, pv_sFPnm:null};
		
		var rtn = comSys.openPopup(URL, "CustomerSMS", oArgs);
	} else if(linkType == "MENU"){
		var URL = ds_link.getColumn(i, "URL");
		gfn_openMenu(URL,"","T");
	}

}
function fn_setNavation()
{
    var nMinusCnt = 5-ds_contents.rowcount;
    var oNaviationDiv = div_layout.div_main.div_pageNavigation.div_navigation;
    var sBtnPix = "btn_no";
    var sBtnNm = "";
    var oBtn;
    var nDefaultWidth = 140;
    var nMinusWidth = 0;
    var nDefaultLeft = 170;
    if(ds_contents.rowcount > 0)
    {
        
        if(fv_curPage == 1)
        {
            oNaviationDiv.btn_prev.enable = false;
        }
        else
        {
            oNaviationDiv.btn_prev.enable = true;
        }
        
        if((((fv_curPage-1)*5)+ds_contents.rowcount) < fv_totalCnt)
        {
            oNaviationDiv.btn_next.enable = true;
        }
        else
        {
            oNaviationDiv.btn_next.enable = false;
        }
        
        for(var i=0; i<5; i++)
        {
            sBtnNm = sBtnPix+(i+1);
            oBtn = oNaviationDiv.components[sBtnNm];
            oBtn.class = "btn_MAIN_PageNum";
            oBtn.text = "1";
            if(i==0)
            {
                oBtn.visible = true;
            }
            else
            {
                oBtn.visible = false;
            }
        }
        
        for(var i=0; i<ds_contents.rowcount; i++)
        {
            sBtnNm = sBtnPix+(i+1);
            oBtn = oNaviationDiv.components[sBtnNm];
            oBtn.visible = true;
            sBtnText = (((fv_curPage-1)*5)+1)+i;
            oBtn.text = sBtnText;
            if(i == ds_contents.rowposition)
            {
                oBtn.class = "btn_MAIN_PageNumS";
            }
            else
            {
                oBtn.class = "btn_MAIN_PageNum";
            }             
        }
                
        nMinusWidth = nMinusCnt*20;
        
    }
    else
    {
        nMinusWidth = 4*20;
        for(var i=0; i<5; i++)
        {
            sBtnNm = sBtnPix+(i+1);
            oBtn = oNaviationDiv.components[sBtnNm];
            oBtn.class = "btn_MAIN_PageNum";
            oBtn.text = "1";
            if(i==0)
            {
                oBtn.visible = true;
            }
            else
            {
                oBtn.visible = false;
            }
        }
        oNaviationDiv.btn_prev.enable = false;
        oNaviationDiv.btn_next.enable = false;
    }
    
    oNaviationDiv.position2.width = nDefaultWidth-nMinusWidth;
    oNaviationDiv.position2.left = nDefaultLeft+(nMinusWidth/2);
}
function fn_setLinkNaviBtn()
{
     var oLinkContents = div_layout.div_main.div_linkNavigation.div_linkContents;
     var oLinkNavigation = div_layout.div_main.div_linkNavigation;
     
     if(oLinkNavigation.position.right < oLinkContents.position.right)
     {
          div_layout.div_main.btn_LinkNext.visible = true;
     }
     else
     {
          div_layout.div_main.btn_LinkNext.visible = false;
     }
     
     if(oLinkContents.position.left < 0)
     {
          div_layout.div_main.btn_LinkPrev.visible = true;
     }
     else
     {
          div_layout.div_main.btn_LinkPrev.visible = false;
     }
}    

/**
* 그리드 공지 아이콘
*/
function fn_getGridIcon(sVal)
{
    var rtn = "";
    switch(sVal)
    {
       case "NOTICE" : rtn = "URL('theme://images/ico_WF_Notice.png')"; break;
       case "IMPORT" : rtn = "URL('theme://images/ico_WF_Important.png')"; break;
       case "NEW" : rtn = "URL('theme://images/ico_WF_New.png')"; break;
    }
    
    return rtn;
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
* 메인화면 크기 제한
*/
function frameHome_onsize(obj:Form, e:SizeEventInfo)
{
	if(e.cx < 1276)
	{
	    div_layout.position.width = 1276;
	}
	else
	{
	    div_layout.position.width = e.cx;
	}
}

/**
* 각 버튼 해당 페이지 이동..
*/
function fn_btnGoOpen(obj:Button,  e:ClickEventInfo)
{ 

	var mUrl = "";
	var menuID = "";
	var juminNo = gds_userInfo.getColumn(0,"주민번호");
    switch(obj.name){ 
		case "btn_notice":			//공지사항
			gfn_openMenu("MN0201001");	
			break;
			
		case "btn_NC":  			//신계약
		    gfn_openMenu("MN040102");
			break;
		case "btn_contract": 		//보유계약
			gfn_openMenu("MN04020101");
			break;
		case "btn_sugeum":   		// 수금관리
			gfn_openMenu("MN04020303");
			break;
			
		case "btn_comparison":  	//비교견적
			menuID = "/car/dambo_index";
			mUrl ="http://kgacar.com/login_ok_tams.asp?NO_EMP="+gv_userId+"&JUMIN="+juminNo+"&menuID="+menuID;
			system.execBrowser(mUrl);
			break;
		case "btn_carContract":  	//자동차계약
		    menuID = "/car/geyak_mangi_list";
			mUrl ="http://kgacar.com/login_ok_tams.asp?NO_EMP="+gv_userId+"&JUMIN="+juminNo+"&menuID="+menuID;
			system.execBrowser(mUrl);
			break;
		case "btn_expiration":  	//만기관리
		    menuID = "/car/geyak_mangi_list";
			mUrl ="http://kgacar.com/login_ok_tams.asp?NO_EMP="+gv_userId+"&JUMIN="+juminNo+"&menuID="+menuID;
			system.execBrowser(mUrl);
			break;
		case "btn_PI":  			//분납관리
		    menuID = "/car/geyak_bunnap_list";
			mUrl ="http://kgacar.com/login_ok_tams.asp?NO_EMP="+gv_userId+"&JUMIN="+juminNo+"&menuID="+menuID;
			system.execBrowser(mUrl);
			break;
		case "btn_OL":				// 미유지(연체,실효)
			gfn_openMenu("MN04020309");
			break;
// 		case "btn_RT": 				//갱신대상건
// 			gfn_openMenu("MN04020310");
// 			break;
		case "btn_List":  			//설계목록
		     menuID = "/car/report_list";
			mUrl ="http://kgacar.com/login_ok_tams.asp?NO_EMP="+gv_userId+"&JUMIN="+juminNo+"&menuID="+menuID;
			system.execBrowser(mUrl);
			break;
		case "btn_pay":  			//수수료조회
		    alert("화면개발중");
			break;
		case "btn_doc":   // 서류양식
			gfn_openMenu("MN020601");
			break;
		case "btn_TR":	//일일리포트
			fn_dayListPop();
			break;
 
    }
}

/**
* 공지사항 더보기
*/
function fn_NoticeGoOpen(obj:Button,  e:ClickEventInfo)
{
 
	switch(obj.name){ 
		case "btn_more":
			gfn_openMenu("MN0201001","","T");	
			break;
		case "btn_more00":
			gfn_openMenu("MN0201003","","T");	
			break;
	}

}
 
 
/**
* 퀵런처 < > 버튼
*/
function fn_btnLinkMove(obj:Button,  e:ClickEventInfo)
{
	var oDiv; 
	switch(obj.name){
		case "btn_LinkNext":
			oDiv = div_layout.div_main.div_linkNavigation.div_linkContents;	
			oDiv.position.x = parseInt(oDiv.position.x)-147;
			fn_setLinkNaviBtn();
			break;
		case "btn_LinkPrev":
			oDiv = div_layout.div_main.div_linkNavigation.div_linkContents;
			oDiv.position.x = parseInt(oDiv.position.x)+147;
			fn_setLinkNaviBtn();
			break;
	
	}
 
}


/**
* 공지사항 상세 조회
*/
function fn_NoticeDetailSearch(obj:Grid, e:GridClickEventInfo){
 
	var TabIndex = div_layout.div_main.Tab00.tabindex;
	
	var sBoardTable = "";
	var sBoardId;    //게시판 아이디
	var sBoardIdx;   //게시판 IDX정보
	var sFileYN;	//파일존재여부
	                	              
	switch(obj.name){
		case "Grid00":
			sBoardTable	= "BO_BOARD_00001";
			sBoardId	=	"00001";
			sBoardIdx	= 	ds_NoticeList.getColumn(e.row,"IDX");
			sDs_boardInfo = ds_boardInfo;
			sFileYN		= 	ds_NoticeList.getColumn(e.row,"FILECOUNT");
			break;
		case "Grid01":
			sBoardTable	= "BO_BOARD_00045";  
			sBoardId		=	"00045"
			sBoardIdx		= 	ds_NoticeList_J.getColumn(e.row,"IDX");
			sDs_boardInfo 	= 	ds_boardInfo00;
			sFileYN			= 	ds_NoticeList_J.getColumn(e.row,"FILECOUNT");
			break;
 
			
	}
 
	var oArgs = {pv_sBoardTable:sBoardTable 	//게시판 테이블이름
				 ,pv_sBoardId:   sBoardId   	 //게시판 아이디
	             ,pv_sBoardIdx:  sBoardIdx  	//게시판 IDX정보
	             ,pv_boardInfo: sDs_boardInfo  	//데이터셋
	             ,pv_FileYN: 	sFileYN 
	                
	             };  
	 var sOption = "autosize=true"; 
	             
    var rtn = comSys.openPopup("Community::Bo_BoardView_popup.xfdl", obj.name, oArgs, sOption);	
       
 }

/**
* 원수사지원바로가기
*/ 
function div_layout_div_main_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	var nRow = ds_IS40.findRow("CD_CODE",e.postvalue);
	var sURL = ds_IS40.getColumn(nRow,"NM_REMARK");
	
	system.execBrowser(sURL);
}
 
