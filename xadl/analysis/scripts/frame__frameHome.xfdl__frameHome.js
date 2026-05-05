/********************************************************************************
 * Name			: frameHome.xfdl
 * Title		: 메인 화면
 * Desc			: 메인 화면
 * 작성자		: IC,Kim
 * 작성일		: 2019.05.07
 * 변경사항		: 
 
 2020.05.07 손혜진 - 전체적으로 소스 정리
 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_NO_EMP      	= gv_userId;
var fv_NM_EMP      	= gv_userName;
var fv_Dept			= gv_userDept;
var fv_OrgAuth		= gv_Auth;
var fv_AUTHORITY	= comSys.transNullToEmpty(gds_userInfo.getColumn(0,"CD_AUTHORITY"));

var fv_rankNm 		= comSys.transNullToEmpty(gds_userInfo.getColumn(0,"직책"));

var fv_curPage = 1;
var fv_totalCnt= 0;

var fv_idx = 0; // 메인 홍보 사진 인덱스
var FV_DOCU_ROOT = application.services["FSPService"].url; //첨부파일경로
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
 
	gfn_loadForm(obj);

	// Todo-List 
    // 날짜셋팅
    var Nowdate = new Date(); 
    var Today = Nowdate.toFormatString("%Y%m%d"); 
        Today = Today.substring(0,4)+"."+Today.substring(4,6)+"."+Today.substring(6,8);

    var week = new Array('일','월','화','수','목','금','토');
    var strToday = Today+'  '+week[Nowdate.getDay()]+'요일';
    div_container.Div03.Static09.text = strToday;
    div_container.Div03.Static09.text = strToday;
    

	//게시판/내정보 사진/당월실적/보수교육 이수기간/메인이미지조회
	fn_search();

    // 스케줄...셋팅
    fn_getSchedule();
   
	//팝업
    fn_PopOpen();
    
//     var org5 = comSys.transNullToEmpty(gds_userInfo.getColumn(0,"팀명"));
// 	var org4 = comSys.transNullToEmpty(gds_userInfo.getColumn(0,"센터명"));
	var org3 = comSys.transNullToEmpty(gds_userInfo.getColumn(0,"지점명"));
	var org2 = comSys.transNullToEmpty(gds_userInfo.getColumn(0,"본부명"));
	var org1 = comSys.transNullToEmpty(gds_userInfo.getColumn(0,"사업단명"));
	
	fv_Dept = org3 <> '' ? org3 : org2 <> '' ? org2 : org1;
	//fv_Dept = org5 <> '' ? org5 : org4 <> '' ? org4 : org3 <> '' ? org3 : org2 <> '' ? org2 : org1;
	
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	
}
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
* 게시판/내정보 사진/당월실적/보수교육 이수기간/메인이미지
**/
function fn_search()
{
	fsp_clear();
	fsp_addSearch("main:frameHome_NoticeList_s", false); //게시판
	fsp_addSearch("main:frameHome_getSawonInfo_s",false); //내정보 사진, 당월실적, 보수교육 이수기간
	fsp_addSearch("common:frameHome_mainImg_s",false); // 메인이미지
	
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		, "ds_NoticeList=ds_output_notice_1"	//전사공지 - 회사공지 (커뮤니티 > 본사게시판 > 전사공지 > [회사]공지사항)
		+" ds_NoticeList01=ds_output_notice_2" 	//전사공지 - 준법 (커뮤니티 > 본사게시판 > 전사공지 > 준법)
		+" ds_NoticeList02=ds_output_notice_3" 	//전사공지 - 규정 (준법감시 > 준법게시판 > 준법게시판 > 규정관리)			  
		+" ds_insaList=ds_output_notice_4" 		//업무알림방 - 인사자료 (커뮤니티 > 본사게시판 > 전사공지 > 인사자료)
		+" ds_EduList00=ds_output_notice_5" 	//업무알림방 - 준법양식 (준법감시 > 준법게시판 > 준법게시판 > 준법양식)
		+" ds_EduList=ds_output_notice_6" 		//업무알림방 - 교육공지 (준법감시 > 교육운영 > 교육운영관리 > 교육과정이수현황)
		+" ds_NoticeList03=ds_output_notice_7"  //전사공지 - 본사상품자료 (커뮤니티 > 본사게시판 > 상품(교육) > 본사상품자료)
		+" ds_NoticeList04=ds_output_notice_8"  //전사공지 - 생명보험사 (커뮤니티 > 본사게시판 > 상품(교육) > 생명보험사)
		+" ds_NoticeList05=ds_output_notice_9"  //전사공지 - 생명보험사 (커뮤니티 > 본사게시판 > 상품(교육) > 손해보험사)
		+" ds_person_info=ds_output_person"		//내정보 사진, 당월실적, 보수교육 이수기간 //outDs 
		+" ds_mainImg=ds_out_mi"				//메인이미지
		,""// args 
		,"fn_afterSearch"
		,true
	);
}

/**
* 조회 후 처리
**/
function fn_afterSearch(ErrorCode, ErrorMsg){
    
    if(ErrorCode < 0) return;
    
    ds_NoticeList.rowposition = -1;		//전사공지 - 회사공지 (커뮤니티 > 본사게시판 > 전사공지 > [회사]공지사항)
    ds_NoticeList01.rowposition = -1;   //전사공지 - 준법 (커뮤니티 > 본사게시판 > 전사공지 > 준법)
    ds_NoticeList03.rowposition = -1;   //전사공지 - 규정 (준법감시 > 준법게시판 > 준법게시판 > 규정관리)
    ds_insaList.rowposition = -1;       //업무알림방 - 인사자료 (커뮤니티 > 본사게시판 > 전사공지 > 인사자료)
    ds_EduList00.rowposition = -1;      //업무알림방 - 준법양식 (준법감시 > 준법게시판 > 준법게시판 > 준법양식)
    ds_notice_manual.rowposition = -1;  //업무알림방 - 준법양식 (준법감시 > 준법게시판 > 준법게시판 > 매뉴얼
    
    //사진 불러오기
    fn_after_SawonInfo(); 
    
    // 메인 이미지 셋팅
    if(ds_mainImg.rowcount <> 0){
		fn_afterSearchImage(); 
    }
     
}

 //사진 불러오기
function fn_after_SawonInfo(){ 

	var sImg     = comSys.transNullToEmpty(ds_person_info.getColumn(0, "사진"));
	var sImgPath = comSys.transNullToEmpty(ds_person_info.getColumn(0, "사진경로"));
	var sEduDate = comSys.transNullToEmpty(ds_person_info.getColumn(0, "이수기간"));
	
	// 전자서명 여부...
	var mSign     = comSys.transNullToEmpty(ds_person_info.getColumn(0, "전자서명여부"));
	var mSignDept = comSys.transNullToEmpty(ds_person_info.getColumn(0, "사업단코드"));  // 0000000003 : 메가리치만....
	/*if (mSign == 'N' && mSignDept == '0000000003'){
	   
		chkID = application.getPrivateProfile("CHKID_"+"MainPopupOpen_Sign1"+"_"+fv_NO_EMP); 	//안보기 체크여부
		var today = Base.date.getDate();
		if(chkID <> today){
			fn_LoginPopOpen_Sign();
		}
	}*/
	
	div_container.Div03.Static44.text = sEduDate;
	if (sImg != ""){
		//div_container.Div03.ImageViewer00.style.background ="#ffffffb3 URL('theme://images/img_banner.png') no-repeat 68% 0";
		div_container.Div03.ImageViewer00.style.background = "#ffffffb3 URL('"+FV_DOCU_ROOT+"Emp/Emp/"+sImg+"') stretch 50% 50%";
		
	}
	else {
		div_container.Div03.ImageViewer00.style.background ="#ffffffb3 URL('theme://images/img_banner.png') no-repeat 68% 0";
	}	
}    

// 전자서명관련...
function fn_LoginPopOpen_Sign(){
    
// 	var oArgs = {	pv_dataset:ds_select_row,
// 					pv_Date:today,
// 					pv_gbn:'main'}; 
		var oArgs = { 
		    pv_TITLE:"MainPopupOpen_Sign1"
		};
		var rtn = comSys.openPopup("Company::MainPopupOpen_02.xfdl", "MainPopupOpen_02", oArgs, "");
	 
}

/**
* 메인 이미지 셋팅
*/
function fn_afterSearchImage(){
	
	var imgF = ds_mainImg.getColumn(0,"이미지경로");
	//div_layout.div_center.stc_mainImg.background = "URL('"+fV_SERVER_URL+"File/"+imgF+"') stretch center middle";
	div_container.ImageViewer00.image = "URL('"+FV_DOCU_ROOT+imgF+"')";
	
	fn_setNavation(); //페이징처리
}

/**
 * 메인 홍보 사진 셋팅 및 롤링 처리
 */
function fn_setNavation()
{
	
    var nMinusCnt = ds_mainImg.rowcount;
    var oNaviationDiv = div_container.div_pageNavigation00.div_navigation;
    var sBtnPix = "btn_no";
    var sBtnNm = "";
    var oBtn;
    var nDefaultWidth = 0;
    var nMinusWidth = 0;
    var nDefaultLeft = (div_container.div_pageNavigation00.position.width - nDefaultWidth)/2;
    if(nMinusCnt < 0) return;

	for(var i=0; i < nMinusCnt; i++){
		sBtnNm = sBtnPix+(i+1);
		oBtn = oNaviationDiv.components[sBtnNm];
		oBtn.visible = true;
    
		if(i == ds_mainImg.rowposition)
		{
        oBtn.class = "btn_MAIN_PageNumS";
		}
		else
		{
        oBtn.class = "btn_MAIN_PageNum";
		}    
     
		nDefaultLeft = nDefaultLeft-10;
                     
	}
        
    oNaviationDiv.position2.left = nDefaultLeft;
    
    //이미지 롤링 시작
    if(ds_mainImg.rowcount <= 1) return;
    fn_startRollingMainPR(); 
}

//이미지 롤링 타이머 설정
function fn_startRollingMainPR()
{
	this.setTimer(1,6000);  // 10초 : 10000
}

// 설정한 타이머에 의해 이미지 롤링 처리
function frameHome_ontimer(obj:Form, e:TimerEventInfo)
{
	if(e.timerid == 1){
		
		var sCount = ds_mainImg.getRowCount()-1;
		var sContents;
		if(fv_idx > sCount-1){ //인덱스 초기화
				fv_idx = 0;
			}else{
				++fv_idx;
			}
			
		sContents = ds_mainImg.getColumn(fv_idx,"이미지경로");	
		div_container.ImageViewer00.image = "URL('"+FV_DOCU_ROOT+sContents+"')";
		
		ds_mainImg.rowposition = fv_idx;
 
		fn_setNavation(); // 선택 번호 표시
	}
	
}

//홈화면 focus out시 롤링 종료
function fn_endRollingMainPR(obj:Div, e:KillFocusEventInfo)
{
	this.killTimer(1);  
}
// 메인 홍보 사진 롤링 작업 끝 ---------------------------------------------------------------------------------------------

/**
* 이미지 번호 클릭시 이미지 셋팅 및 선택한 번호 강조 표시
**/
function div_layout_div_main_div_pageNavigation_div_navigation_btn_no_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_mainImg.rowcount < 0) return;
	
	var sBtnNm = obj.name;
	var nRow = parseInt(sBtnNm.replace("btn_no",""))-1;
 
	if(ds_mainImg.rowposition == nRow) return;

	ds_mainImg.rowposition = nRow;
	
	if(ds_mainImg.rowposition == -1) return;
	
	var imgF = ds_mainImg.getColumn(nRow,"이미지경로");
	//div_layout.div_center.stc_mainImg.background = "URL('"+fV_SERVER_URL+"File/"+imgF+"') stretch center middle";
	
	div_container.ImageViewer00.image = "URL('"+FV_DOCU_ROOT+imgF+"')";
	// 버튼 표시
	var sBtnPix = "btn_no";
	var oBtn;
	var oNaviationDiv = div_container.div_pageNavigation00.div_navigation;
	
	for(var i=0; i < ds_mainImg.rowcount; i++){
		sBtnNm = sBtnPix+(i+1);
		oBtn = oNaviationDiv.components[sBtnNm];
		
		if(i == ds_mainImg.rowposition){
			oBtn.class = "btn_MAIN_PageNumS";
		}else{
			oBtn.class = "btn_MAIN_PageNum";
		}    
	}
}

// Todo-List 일정 가져오기
function fn_getSchedule()
{
	ds_Schedule.setColumn(0,'사원번호',gv_userId);
	ds_Schedule.setColumn(0,'GBN','h');
	//trace("사원번호="+gv_userId+' ; '+ds_Schedule.getColumn(0,'사원번호'));
	fsp_clear();
	fsp_addSearch("mypage:frameHome_schedule_S", false);  //일정정보 조회
	fsp_callService(
		""
		,""
		,"ds_input=ds_Schedule"	// inDs
		,"ds_Schedule=ds_out_sc"	// outDs
		,""	// args 
		,"fn_after_schedule"
		,true
	);
}

// Todo-List 일정 가져오기 후처리
function fn_after_schedule(ErrorCode, ErrorMsg){

	if(ErrorCode < 0) return;
    
	ds_Schedule.rowposition=-1;
}

/**
* 팝업 조회
*/
function fn_PopOpen()
{
	//var	deptCd = (gv_orgAuthCode == '00' ? gv_DeptCode : gv_org1); // 전체 권한의 경우 회사코드, 아닌 경우 사업단코드로 조회

	var	deptCd = gv_org1;
    var dept_Jijum = gv_org4; // 지점코드..
     
    
    if (dept_Jijum != '0000004651'){  // 사업단 신규생성 사전작업으로,,, 임시로 막아놓음  메가리치>메가본부>메가수도권북부 [지점] 여기는 팝업안뜨게...
    
		fsp_clear();
		fsp_addSearch("main:MainPopupOpen_s",false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_popup=ds_output_pop"	// outDs
			,"점포코드="+deptCd	// args 
			,"fn_afterPopup"
			,true
		);    
    } 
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
			
				sTOP =  10; //sTOP+(j*40);
				sLEFT = sLEFT+(j*150);
			
			if(sTOP >= 100){
				sTOP = 10; //10;
				//sTOP =  sTOP+(j*40);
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
						  
						  pv_X_COOR :  ds_popup.getColumn(i,"X_COOR"),						//버튼 생성
						  pv_Y_COOR :  ds_popup.getColumn(i,"Y_COOR"),						//버튼 생성
						  pv_X_COOR2 : ds_popup.getColumn(i,"X_COOR2"),				//버튼 가로사이즈
						  pv_Y_COOR2 : ds_popup.getColumn(i,"Y_COOR2")				//버튼 세로사이즈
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
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/

 
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
* 사이즈 맞추기 작업
**/
function fn_fullscreen() {
	div_container.position2 = "absolute l:12% r:12% t:0 h:100%";
	div_container.Div03.Static44.style.font.size = 13;
	div_container.Div03.ImageViewer00.position2 = "absolute l:31.5% w:126 t:8.18% h:142";
}

/**
* 홈화면 조정
**/
function frameHome_onsize(obj:Form, e:SizeEventInfo)
{	
	if(e.cx > 1276) {
		fn_fullscreen();
	} else if(e.cx <= 1276) {
		div_container.position2 = "absolute l:1% r:1% t:0 h:100%";
		div_container.Div03.ImageViewer00.position2 = "absolute l:32.6% w:90 t:10% h:110";
	} 
	
	if(e.cx <= 1400) {
// 		div_container.Div03.Static42.style.font.size = 8;
// 		div_container.Div03.Static43.style.font.size = 8;
	}
	 
	if(e.cx <= 980){
		div_container.Div03.Static44.style.font.size = 10;
	}
}

/**
* 전사공지 게시판 상세팝업
**/
function fn_NoticeDetailSearch(obj:Grid, e:GridClickEventInfo){
	 
	var sBoardTable = "";
	var sBoardId;    //게시판 아이디
	var sBoardIdx;   //게시판 IDX정보
	var sFileYN;	//파일존재여부
	
	var tpgId = div_container.Div05.Tab01.components[div_container.Div05.Tab01.tabindex];
	              
	switch(tpgId.name){
		case "tpg_compNotice":  // 공지사항
			sBoardTable	= "mega2014_bbs..BO_BOARD_07010301";
			sBoardId	=	"07010301";
			sBoardIdx	= 	ds_NoticeList.getColumn(e.row,"IDX");
			sFileYN		= 	ds_NoticeList.getColumn(e.row,"FILECOUNT");
			break;
		case "tpg_compliance":  // 준법
			sBoardTable	= "mega2014_bbs..BO_BOARD_07010304";
			sBoardId	=	"07010304";
			sBoardIdx	= 	ds_NoticeList01.getColumn(e.row,"IDX");
			sFileYN		= 	ds_NoticeList01.getColumn(e.row,"FILECOUNT");
			break;
		case "tpg_ruleNotice":  // 규정관리
			sBoardTable	= "mega2014_bbs..BO_BOARD_07022210";
			sBoardId	=	"07022210";
			sBoardIdx	= 	ds_NoticeList02.getColumn(e.row,"IDX");
			sFileYN		= 	ds_NoticeList02.getColumn(e.row,"FILECOUNT");
			break;
		case "tpg_goods":  // 본사상품자료
			sBoardTable	= "mega2014_bbs..BO_BOARD_07022205";
			sBoardId	=	"07022205";
			sBoardIdx	= 	ds_NoticeList03.getColumn(e.row,"IDX");
			sFileYN		= 	ds_NoticeList03.getColumn(e.row,"FILECOUNT");
			break;
		case "tpg_life":  // 생명보험사
			sBoardTable	= "mega2014_bbs..BO_BOARD_07022206";
			sBoardId	=	"07022206";
			sBoardIdx	= 	ds_NoticeList04.getColumn(e.row,"IDX");
			sFileYN		= 	ds_NoticeList04.getColumn(e.row,"FILECOUNT");
			break;
		case "tpg_loss":  // 손해보험사
			sBoardTable	= "mega2014_bbs..BO_BOARD_07022207";
			sBoardId	=	"07022207";
			sBoardIdx	= 	ds_NoticeList05.getColumn(e.row,"IDX");
			sFileYN		= 	ds_NoticeList05.getColumn(e.row,"FILECOUNT");
			break;
	}
 
	var oArgs = {pv_sBoardTable:sBoardTable, 	//게시판 테이블
				 pv_sBoardId:   sBoardId,	    //게시판 아이디
	             pv_sBoardIdx:  sBoardIdx,  	//게시판 IDX정보
	             pv_boardInfo: 	ds_boardInfo,  	//
	             pv_FileYN: 	sFileYN 
	             };  
	var sOption = "resizable=true";//,autosize=false,width=1200,height=900"; 
	             
    var rtn = comSys.openPopup("Community::Bo_BoardView_popup.xfdl", "Report_p02", oArgs, sOption);	
       
 }
 
/**
* 업무알리방 게시판 상세팝업
**/
 function fn_NoticeDetailSearch2(obj:Grid, e:GridClickEventInfo){
  
	var sBoardTable = "";
	var sBoardId;    //게시판 아이디
	var sBoardIdx;   //게시판 IDX정보
	var sFileYN;	//파일존재여부
	              
	var tpgId = div_container.Div04.Tab00.components[div_container.Div04.Tab00.tabindex];
	              
	switch(tpgId.name){
		case "tpg_insaData":  // 인사자료
			sBoardTable	= "mega2014_bbs..BO_BOARD_07010308"; // mega2014_bbs..BO_BOARD_07010301
			sBoardId	=	"07010308";
			sBoardIdx	= 	ds_insaList.getColumn(e.row,"IDX");
			sFileYN		= 	ds_insaList.getColumn(e.row,"FILECOUNT");
			break;
		case "tpg_compliance":  // 준법양식 
			sBoardTable	= "mega2014_bbs..BO_BOARD_07022211";
			sBoardId	=	"07022211";
			sBoardIdx	= 	ds_EduList00.getColumn(e.row,"IDX");
			sFileYN		= 	ds_EduList00.getColumn(e.row,"FILECOUNT");
 			break;
		case "tpg_manual":  // 매뉴얼 
			sBoardTable	= "mega2014_bbs..BO_BOARD_07010310";
			sBoardId	=	"07010310";
			sBoardIdx	= 	ds_notice_manual.getColumn(e.row,"IDX");
			sFileYN		= 	ds_notice_manual.getColumn(e.row,"FILECOUNT");
			break;
		 
	} 
	var oArgs = {pv_sBoardTable:sBoardTable, 	//게시판 테이블
				 pv_sBoardId:   sBoardId,	    //게시판 아이디
	             pv_sBoardIdx:  sBoardIdx,  	//게시판 IDX정보
	             pv_boardInfo: 	ds_boardInfo,  	//
	             pv_FileYN: 	sFileYN 
	             };  
	var sOption = "resizable=true";//,autosize=false,width=1200,height=900";  
	             
    var rtn = comSys.openPopup("Community::Bo_BoardView_popup.xfdl", "Report_p200", oArgs, sOption);	
       
}

/**
* 교육공지 바로가기
**/
function div_container_Div04_Tab00_tpg_eduNotice_Grid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	gfn_openMenu("MN080804","","T");	
}

/**
* 메뉴 바로가기
**/
function fn_btnGoOpen(obj:Button,  e:ClickEventInfo)
{
	switch(obj.name){ 
	    case "btn_cntrSch": // 계약조회
			gfn_openMenu("MN04020101","","T");	
			break;
		case "btn_GoodsData": // 상품자료실  
			gfn_openMenu("MN0201601","","T");	
			break;
		case "btn_paystub": // 급여명세서 
			gfn_openMenu("MN060402","","T");
			break;
		case "btn_certificate": // 증명서발급..
			gfn_openMenu("MN0101025","","T");	
			break;
		case "btn_carCmpr": // 자동차비교견적 
			gfn_openMenu("MN090501","","T");	
			break;
		case "btn_insCmpr": // 보험비교확인서 
			gfn_openMenu("MN04020201","","T");	
			break;
		case "btn_incmpSale":  // 불완전판매 
			gfn_openMenu("MN08050201","","T");	
			break;
// 		case "btn_mntnRate":  // 유지율 
// 			gfn_openMenu("MN04020103","","T");	
// 			break;
		case "btn_mntnRate":  // 유지율 
			gfn_openMenu("MN030301","","T");	
			break;
    }
}

/**
* URL 바로가기 
**/
function fn_btnGoUrl(obj:Button,  e:ClickEventInfo)
{
	var intraURL = "";    
	switch(obj.name){ 
		case "btn_joinPlan": //가입설계
			intraURL ="http://www.gasupport.co.kr/Gasys/mega/inc/pop_insuCon.asp";   
			// system.execBrowser(intraURL);
			//system.execShell(intraURL);
			gfn_execEX_Web(intraURL);
			break;		   
		case "btn_insHome": //보험사 홈페이지
			intraURL ="http://www.gasupport.co.kr/Gasys/mega/inc/pop_insu.asp";   
			// system.execBrowser(intraURL);  
			//system.execShell(intraURL);
			gfn_execEX_Web(intraURL);
			break;
		case "btn_mymng": //마이매니저(보장분석)
			// intraURL ="http://mega.ohmymanager.com/index.html"; (기존URL)
			intraURL = application.services["JSP_ROOT"].url+"/orginsa/LinkOpen_Mega.jsp?id="+gds_userInfo.getColumn(0, "사원코드")+"&name="+gds_userInfo.getColumn(0, "사원명");
			// system.execBrowser(intraURL);
			//system.execShell(intraURL);
			gfn_execEX_Web(intraURL);
			break;
		case "btn_invRcm": //투자권유센터 
			//intraURL ="https://www.goldentreefa.com/";
			intraURL ="https://megasign.co.kr/";
			// system.execBrowser(intraURL);
			//system.execShell(intraURL);
			gfn_execEX_Web(intraURL);
			break;
		case "btn_insTexEdu": //보험과세금교육센터
			var sBoardTable = "";
			var sBoardId;    //게시판 아이디
			var sFileYN;	//파일존재여부
			
			sBoardTable	= "mega2014_bbs..BO_BOARD_07010305";
			sBoardId	=	"07010305";
			
			var oArgs = {pv_sBoardTable:sBoardTable, 	//게시판 테이블
				 pv_sBoardId:   sBoardId,	    //게시판 아이디
	             pv_sBoardIdx:  10,  	//게시판 IDX정보
	             pv_boardInfo: 	ds_boardInfo,  	//
	             pv_FileYN: 	'Y' 
	             };  
			var sOption = "resizable=true";//,autosize=false,width=1200,height=900"; 
			var rtn = comSys.openPopup("Community::Bo_BoardView_popup.xfdl", "Report_p02", oArgs, sOption);	
			//gfn_openMenu("MN0201606");
			/*comSys.showMsg("준비중입니다","I","");*/
			break;
		case "btn_exprtGroup": //전문가 그룹
			intraURL ="http://www.gasupport.co.kr/Gasys/mega/inc/pop_grp.asp";   
			// system.execBrowser(intraURL);
			//system.execShell(intraURL);
			gfn_execEX_Web(intraURL);
			break;
		case "btn_megaHome": //메가 홈페이지
			intraURL ="http://www.megafn.com/";   
			// system.execBrowser(intraURL);
			//system.execShell(intraURL);
			gfn_execEX_Web(intraURL);
			break;
		case "btn_insCmpr": //보험상품비교확인서(모바일)  
			intraURL ="https://megasign.co.kr/";   
			// system.execBrowser(intraURL);
			//system.execShell(intraURL);
			gfn_execEX_Web(intraURL);
			break;
		case "btn_incmpSale": //보험상품비교확인서(서면출력)
			intraURL ="https://mega.ohmymanager.com/index_real.html";   
			// system.execBrowser(intraURL);
			//system.execShell(intraURL);
			gfn_execEX_Web(intraURL);
			break;
	 }	 
}

/**
* 일정 리스트 클릭시
**/
function div_layout_div_main_Grid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	open_popup('view',e.row);
}

/**
* 일정 리스트 상세 팝업
**/
function open_popup(type,row)
{ 
    ds_select_row.enableevent=false;
	ds_select_row.clearData();
	ds_select_row.enableevent=true;
	ds_select_row.addRow();
    ds_select_row.copyRow(0,ds_Schedule,row);
    var today = Base.date.getDate();
	var sOption = "autosize=false,width=700,height=520";
	var oArgs = {	pv_dataset:ds_select_row,
					pv_Date:today,
					pv_gbn:'main'};
    var rtn = comSys.openPopup("Mypage::SY_MySchedule_popup.xfdl", "SY_MyScheduleEdit", oArgs, sOption);
    
} 



function div_container_Div05_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	
	var tpgId = div_container.Div05.Tab01.components[div_container.Div05.Tab01.tabindex];
	
	if(tpgId.name == 'tpg_compNotice'){ //회사공지
		gfn_openMenu("MN0201501","","T")
	} else if(tpgId.name == 'tpg_compliance'){ //준법
		gfn_openMenu("MN0201504","","T")
	} else if(tpgId.name == 'tpg_ruleNotice'){ //규정
		gfn_openMenu("MN08010102","","T")
	} else if(tpgId.name == 'tpg_goods'){ //본사상품자료
		gfn_openMenu("MN0201601","","T")
	} else if(tpgId.name == 'tpg_life'){ //생명보험사
		gfn_openMenu("MN0201602","","T")
	} else if(tpgId.name == 'tpg_loss'){ //손해보험사
		gfn_openMenu("MN0201603","","T")
	} 
	
}

function div_container_Div04_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	
	var tpgId = div_container.Div04.Tab00.components[div_container.Div04.Tab00.tabindex];
	
	if(tpgId.name == 'tpg_insaData'){ //인사자료
		gfn_openMenu("MN0201508","","T");
	} else if(tpgId.name == 'tpg_compliance'){ //준법양식
		gfn_openMenu("MN08010103","","T")
	} else if(tpgId.name == 'tpg_eduNotice'){ //교육공지
		gfn_openMenu("MN080804","","T")
	} 
}
