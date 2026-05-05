/********************************************************************************
 * Name			: Bo_BoardList.xfdl
 * Title		: 게시판 관리
 * Desc			: 게시판 관리
 * 작성자		: JY.CH
 * 작성일		: 2016.1.13
 * 변경사항	: 
 2016.10.18 S.H.J 수수료규정(환산/수정율) 게시판 작업..
 
 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_boardPreFix = "mega2014_bbs..BO_BOARD_";
 var fv_curPage = 1;
 var fv_pageRows = 30;
 var fv_totalCnt = 0;
 var fv_totalPage = 0;
 var fv_useReply = 0;
 var fv_userAuth;
 var tArgs = new Array();
 var tIDX;
 var t_isNew=0;
 var pagingNum;
 var fv_btnPageC = "F"; // 페이지 클릭여부
 
 var fv_OrgAuthCode = comSys.getUserInfo('조직권한코드');
 var pageView_flag = false;
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	if(fv_boardId== "0003006"){ // 상품정보 관련....
	
		//div_search.sta_insure.visible = true;
		//div_search.cbo_insure.visible = true;
		Div00.grd_list.autofittype = "none";
		Div00.grd_list.insertContentsCol(5);
		
		Div00.grd_list.setRealColSize(5,110);
		Div00.grd_list.setRealColSize(6,597)
		Div00.grd_list.setCellProperty( "Body", 5, "text", "bind:CATEGORY");
		Div00.grd_list.setCellProperty( "Body", 5, "background2", "white");
		Div00.grd_list.setCellProperty( "Head", 5, "linetype", "onlyhorz");
		
		//Div00.grd_list.autofittype = "col";
	}	
	else if(fv_boardId == "00042"){ // 수수료규정(환산/수정율)메뉴일때 보험사 보이기..2016.10.18
	
		div_search.sta_insure.visible = true;
		div_search.cbo_insure.visible = true;
		Div00.grd_list.autofittype = "none";
		Div00.grd_list.insertContentsCol(5);
		
		Div00.grd_list.setRealColSize(5,110);
		Div00.grd_list.setRealColSize(6,597)
		Div00.grd_list.setCellProperty( "Body", 5, "text", "bind:CATEGORY");
		Div00.grd_list.setCellProperty( "Body", 5, "background2", "white");
		Div00.grd_list.setCellProperty( "Head", 5, "linetype", "onlyhorz");
		
		//Div00.grd_list.autofittype = "col";
	}
					
	/*}else if(fv_boardId == "00045"){// 지사전용게시판 ..2016.10.18
		
		Div00.grd_list.autofittype = "none";
		Div00.grd_list.insertContentsCol(5);
		
		Div00.grd_list.setRealColSize(5,110);
		Div00.grd_list.setCellProperty( "Body", 5, "text", "bind:지점명");
		Div00.grd_list.setCellProperty( "Body", 5, "background2", "white");
		Div00.grd_list.setCellProperty( "Head", 5, "linetype", "onlyhorz");
		//Div00.grd_list.autofittype = "col";
	
	
	}else if(fv_boardId == "00038"){// 경조사 지원신청 ..2016.12.09
		
		Div00.grd_list.deleteContentsCol(3);
		Div00.grd_list.deleteContentsCol(3);
 */
	//}else if(fv_boardId == "00014"){
	//	div_search.sta_category.text = "보험사";
//	}else if(fv_boardId == "00052"){	// 비교설명자료
	//	div_search.sta_category.text = "보험사";
//	}
	
	
	fn_searchBoardInfo();
	gfn_setClearPage(Div00.div_pageNavigation);
	//밸리데이션 설정
// 	div_detail.edt_cdProgram.valid = "required";
// 	div_detail.edt_nmProgram.valid = "required";
// 	div_detail.cbo_cdProgramGbn.valid = "required";
// 	div_detail.mae_noDisplay.valid = "required";
// 	div_detail.edt_noLevel.valid = "required,max:4";
// 	
// 	//공통코드 설정
// 	var param = [
// 			 {code:"SY13", dsName:"ds_sy13",targetObj:grd_list,bindcolumn:"CD_PROGRAMGBN",edit:"false"}
// 			,{code:"SY13", dsName:"ds_sy13",targetObj:div_detail.cbo_cdProgramGbn}
// 		];
// 		
// 	//공통코드 가져오기
// 	gfn_comCode(param);	

}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
    fn_search();
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회 호출
 */
 
 // 읽었는지 아닌지 판단
 function fn_readcheck()
{
	ds_check.setColumn(0,"BOARD_TABLE",fv_boardPreFix+fv_boardId);
	fsp_clear();
	fsp_addSearch("community:BO_BOARD_IS_READ_02",false);	// insert
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_check"	// inDs
		,"ds_idx=ds_output"	// outDs
		,""	// args 
		,"readCheck"
		,true
	);
}
 function readCheck(ErrorCode, ErrorMsg)
 {
	ds_list.addColumn("IS_READ","STRING");
	for(var i=0;i<ds_idx.rowcount;i++)
	{
		var row = ds_list.findRow("IDX",ds_idx.getColumn(i,"BOARD_IDX"));
		ds_list.setColumn(row,"IS_READ", "READ");
	}
 }
 function fn_isRead(sIdx)
{
	pageView_flag = true;
	fsp_clear();
	fsp_addSingle("community:BO_BOARD_IS_READ", "", 0, "", "B");
				
				// 서버 호출 
				fsp_callService(
					""
					,""
					,""	// inDs
					,""	// outDs
					,"BOARD_ID="+fv_boardId+" BOARD_IDX="+sIdx+" NO_EMP="+gv_userId	// args 
					,""
					,false
				);
	

}
 
function fn_searchBoardInfo()
{
	fsp_clear();
	fsp_addSearch("community:BoardList_01_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_boardInfo=ds_output_boardinfo"	// outDs
		,"BOARD_ID="+fv_boardId	// args 
		,"fn_afterSearchBoardInfo"
		,true
	);    
}

function fn_search(obj:Button)
{

	if (obj != null)
	{
		if (obj.name == "BTN_VIEW")
		{  
			Div00.visible = true;
			//fn_search();
			var DivID = removeChild("Div01");
			if (DivID != null) { DivID.destroy(); }
		}
		obj = null;
	}
	 
// 	
// 	if(comSys.transNullToEmpty(div_search.cbo_searchField.value) == '') {	   
// 	    
// 	    if (comSys.transNullToEmpty(div_search.edt_nmProgram.value)!=""){
// 	       alert(" 검색필드를 선택하세요 !! ");
// 	       return false;
// 	    } 
// 	
// 	} 
	var sFSP = "community:Bo_BoardList_s"
	
	var sCD_DEPT = "";
	/*if(fv_boardId == '00045'){
		sFSP = "community:Bo_BoardList_jisa_s";
		
		if(fv_OrgAuthCode == "04"|| fv_OrgAuthCode == "05"){
			fv_OrgAuthCode = fv_OrgAuthCode;
		}else{
			fv_OrgAuthCode = "";
		}
		
	}
   */
	if(fv_btnPageC == "F"){
		/////// 공지사항 페이징 안되서 주석처리 하고 검색할때만 1되도록 변경
		if(div_search.edt_nmProgram.value != null && pageView_flag != true){
			trace(pageView_flag);
			fv_curPage = 1;
		}
		
	} 
	  
	 
	fsp_clear();

	fsp_addPageSearch(sFSP,fv_curPage,fv_pageRows);
	//fsp_addSearch(sFSP,"false");
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_board_list"	// outDs
		,"조직권한코드="+fv_OrgAuthCode	// args 
		,"fn_afterSearch"
		,true
	);    
	
	pageView_flag = false;
	
}


/**
 * 수정 호출
 */
function fn_new(obj)
{
	var DivID = removeChild("Div01");
	if (DivID != null) { DivID.destroy(); }
	var sBodardTable = fv_boardPreFix+fv_boardId;
	//trace(sBodardTable);
	tArgs[0] = sBodardTable; //게시판 테이블
	tArgs[1] = fv_boardId;//게시판 아이디
	tArgs[3] = ds_boardInfo; //게시판 정보 [ 데이터 셋 값 받아온다 ]
	tArgs[7] = 1;
	tArgs[8] = '';
	var PageView = new Div("Div01",0,0,1000,1000);
	//PageView.url="Community::Bo_Boardview.xfdl";
	
 
	//if(fv_boardId == '00045'){
	//	PageView.url="Community::Bo_BoardModify_jisa.xfdl";
	//}else
	// if(fv_boardId == '00038'){
	//	PageView.url="Community::Bo_BoardModify_fm.xfdl";
	//}else{
		PageView.url="Community::Bo_BoardModify.xfdl";
	//}
	
	
	this.addChild("Div01",PageView);
	PageView.show();
	PageView.positiontype = "position2";
	PageView.position2.left = 0;
	PageView.position2.top = 0;
	PageView.position2.bottom = 0;
	PageView.position2.right = 0;
	PageView.visible = true;
	Div01.visible = true;
	Div00.visible = false;
}

/**
 * 삭제 호출
 */
function fn_delete()
{
    alert("삭제");
}

/**
 * 저장 호출
 */
function fn_save()
{
  
}

/**
 * 출력 호출
 */
function fn_print()
{
   //alert("출력");
	if(Div00.visible == false)
	{
		Div01.Main.Div_webEditor.print(false);
	}
}

/**
 * 엑셀 호출
 */
function fn_excel()
{
   alert("엑셀");
}


/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearchBoardInfo(ErrorCode, ErrorMsg) 
{
	
    if(ErrorCode > -1)
    {
		//Page_Mode = Div00;
		sta_gridListCnt.visible = true;
// 		if (ds_boardInfo.getColumn(0,'MOVIEYN')) // 동영상 게시판
// 		{
// 			Div00.grd_list.insertContentsCol(2);
// 			Div00.grd_list.setCellProperty('Head',2,'text','동영상');
// 			//Div00.grd_list.setCellProperty('Body',2,'text',"bind:MOVIEURL");
// 			Div00.grd_list.setCellProperty('Body',2,'displaytype','image');
// 			Div00.grd_list.setCellProperty('Body',2,'expr','expr:fn_getGridVideosIcon(MOVIEURL)');
// 			Div00.grd_list.setCellProperty('Body',2,'align','center middle');
// 		}
        ds_input.setColumn(0,"BOARD_TABLE",fv_boardPreFix+fv_boardId);
        ds_input.setColumn(0,"BOARD_ID",fv_boardId);
        ds_input.setColumn(0,"NOTICENUM",ds_boardInfo.getColumn(0,"NOTICENUM"));
        fv_pageRows = ds_boardInfo.getColumn(0,"PAGESIZE");
         
        
        fv_useReply = ds_boardInfo.getColumn(0,"USEREPLY");
        var sUseFile = ds_boardInfo.getColumn(0,"USEFILE");
        var sUseCate = ds_boardInfo.getColumn(0,"USECATEGORY");
        var sUseCateId = ds_boardInfo.getColumn(0,"CATEGORIES");
        //BO03
        
        Div00.Static02.text = ds_boardInfo.getColumn(0,"BOARDNAME");
        // 게시판별, 중요,공지 보여줄지 체크
        //if (fv_boardId =="00013" || fv_boardId=='00016' || fv_boardId=='00021'){ // 경영회의실,아이디어공모방,시책공지
        //Div00.grd_list.deleteContentsCol(4);  // 중요
        //Div00.grd_list.deleteContentsCol(5); // 공지.
        
        //Div00.grd_list.setFormatColProperty(4,'size',0);
        //Div00.grd_list.setFormatColProperty(5,'size',0);
        //}
        
        
        if(sUseCate == 0 || (Base.isEmpty(sUseCateId)))
        {
            var nIdx = Div00.grd_list.getBindCellIndex("body","CATEGORY");
            
            Div00.grd_list.deleteContentsCol(nIdx);
        } 
                
        if(fv_useReply == 0)
        {
            var nIdx = Div00.grd_list.getBindCellIndex("body","REPLYCOUNT");
            
            Div00.grd_list.deleteContentsCol(nIdx);
        }
        
        if(sUseFile == 0)
        {
            var nIdx = Div00.grd_list.getBindCellIndex("body","FILECOUNT");
            
            Div00.grd_list.deleteContentsCol(nIdx);
        }      
        
        if(sUseCate == 1 && (!Base.isEmpty(sUseCateId)))
        {
			if(fv_boardId == "00042"){ // 2016.10.18 수수료규정(환산/수정율) 화면일때
	
					div_search.sta_insure.visible = true;
					div_search.cbo_insure.visible = true;
					
						
					//공통코드 설정
					var param = [
							{code:sUseCateId, dsName:"ds_categorySearch",selecttype:"A",targetObj:div_search.cbo_category} 
							,{code:sUseCateId, dsName:"ds_category",selecttype:"B",targetObj:Div00.grd_list,bindcolumn:"CATEGORY",edit:"false"} 
							, {code:"IS01", dsName:"ds_IS01",selecttype:"A",targetObj:div_search.cbo_insure}
				 
						];
						
					//공통코드 가져오기
					gfn_comCode(param);

			}else{
				    //공통코드 설정CATEGORY
					var param = [
							 {code:sUseCateId, dsName:"ds_categorySearch",selecttype:"A",targetObj:div_search.cbo_category} 
							,{code:sUseCateId, dsName:"ds_category",selecttype:"B",targetObj:Div00.grd_list,bindcolumn:"CATEGORY",edit:"false"} 
					];
					//공통코드 가져오기
					gfn_comCode(param);	  
				    
			}
			/*      
			if(fv_boardId == "00014"){
				//
				ds_categorySearch.addRow();	
				ds_categorySearch.setColumn(ds_categorySearch.rowposition, "CD_CODE", "ISR000");
				ds_categorySearch.setColumn(ds_categorySearch.rowposition, "NM_CODE", "생손보전체");
				ds_categorySearch.setColumn(ds_categorySearch.rowposition, "NO_SORT", "1");
				
				ds_categorySearch.addRow();	
				ds_categorySearch.setColumn(ds_categorySearch.rowposition, "CD_CODE", "ISR100");
				ds_categorySearch.setColumn(ds_categorySearch.rowposition, "NM_CODE", "생보전체");
				ds_categorySearch.setColumn(ds_categorySearch.rowposition, "NO_SORT", "10");
				
				ds_categorySearch.addRow();	
				ds_categorySearch.setColumn(ds_categorySearch.rowposition, "CD_CODE", "ISR200");
				ds_categorySearch.setColumn(ds_categorySearch.rowposition, "NM_CODE", "손보전체");
				ds_categorySearch.setColumn(ds_categorySearch.rowposition, "NO_SORT", "20");
				
				ds_categorySearch.updateSortGroup("S:+NO_SORT");
				
				//
				ds_category.addRow();	
				ds_category.setColumn(ds_category.rowposition, "CD_CODE", "ISR000");
				ds_category.setColumn(ds_category.rowposition, "NM_CODE", "생손보전체");
				ds_category.setColumn(ds_category.rowposition, "NO_SORT", "1");
				
				ds_category.addRow();	
				ds_category.setColumn(ds_category.rowposition, "CD_CODE", "ISR100");
				ds_category.setColumn(ds_category.rowposition, "NM_CODE", "생보전체");
				ds_category.setColumn(ds_category.rowposition, "NO_SORT", "10");
				
				ds_category.addRow();	
				ds_category.setColumn(ds_category.rowposition, "CD_CODE", "ISR200");
				ds_category.setColumn(ds_category.rowposition, "NM_CODE", "손보전체");
				ds_category.setColumn(ds_category.rowposition, "NO_SORT", "20");
				
				ds_category.updateSortGroup("S:+NO_SORT");
				
			}
			*/
        }
        else
        {
            div_search.sta_category.visible = false;
            div_search.cbo_category.visible = false;
            fn_search();
        }
    }
}

/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) 
{

    //sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
   fv_btnPageC = "F";
    if(ds_list.rowcount > 0)
    {
        var nTotalCnt = ds_list.getColumn(0,"_T_CNT");
        if(!Base.isEmpty(nTotalCnt))
        {
            fv_totalCnt = nTotalCnt;
            fv_totalPage = Math.floor((fv_totalCnt/fv_pageRows) + (fv_totalCnt%fv_pageRows>0 ? 1 : 0));
        }
        
        //Div00.sta_gridListCnt.text = "[<b v='true'>"+fv_curPage+" / "+fv_totalPage+"</b> Page]";
        sta_gridListCnt.text = "[<b v='true'>"+fv_curPage+" / "+fv_totalPage+"</b> Page]";
        
        gfn_setPage(Div00.div_pageNavigation,fv_curPage,fv_pageRows,fv_totalCnt);
 
    }
    else
    {
		sta_gridListCnt.visible = false;
        //Div00.sta_gridListCnt.visible = false;
        gfn_setPage(Div00.div_pageNavigation,1,1,1);
 
    }
    if (ds_check.rowcount < 1) { ds_check.addRow(); }
    ds_check.setColumn(0,"BOARD_ID",fv_boardId);
    ds_check.setColumn(0,"NO_EMP",gds_userInfo.getColumn(0,"NO_EMP"));
	fn_readcheck();    // 읽기여부 체크..
	ds_list.rowposition=-1;
}

function fn_pageAfter(sTargetId,nViewPage)
{
	fv_btnPageC = "T";
	
    fv_curPage = nViewPage;
    fn_search();
}
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
function openBoardDetail(sBoardIdx,bViewMode,reply_ds_detail)
{

    var buff = new Buffer();
    var sBodardTable = fv_boardPreFix+fv_boardId;
    //replyGBN != undefined ? replyGBN : 0;
    bViewMode = (Base.isEmpty(bViewMode)) ? false : bViewMode;
	tArgs[0] = sBodardTable; //게시판 테이블
	tArgs[1] = fv_boardId;//게시판 아이디
	tArgs[2] = sBoardIdx; //게시판 IDX정보
	tArgs[3] = ds_boardInfo; //게시판 정보 [ 데이터 셋 값 받아온다 ]
	tArgs[4] = bViewMode; //뷰모드인지 여부 (true : 수정불가  / false :  수정가능)
	tArgs[5] = ds_check; //읽기 정보 데이터셋
	tArgs[6] = tIDX;
	tArgs[7] = 0;
	tArgs[8] = reply_ds_detail;
	tArgs[9] = comSys.transNullToEmpty(ds_list.getColumn(reply_ds_detail,"FILECOUNT"));
	var PageView = new Div("Div01",0,0,1000,1000);
	if (tArgs[4] == true) { 
		PageView.url="Community::Bo_BoardView.xfdl"; 
	}else { 
			//if(fv_boardId == '00045'){
		 
			//	PageView.url="Community::Bo_BoardModify_jisa.xfdl"; 
			//}else{
				 
				PageView.url="Community::Bo_BoardModify.xfdl"; 
			//}
	}
	this.addChild("Div01",PageView);
	PageView.show();
	PageView.positiontype = "position2";
	PageView.position2.left = 0;
	PageView.position2.top = 0;
	PageView.position2.bottom = 0;
	PageView.position2.right = 0;
	PageView.visible = true;
	Div01.visible = true;
	Div00.visible = false;
	fn_search();
}

function fn_getGridIcon(sVal)
{
 /*
    var rtn = "";
    switch(sVal)
    {
       case "NOTICE" : rtn = "URL('theme://images/ico_WF_Notice.png')"; break;
       case "IMPORT" : rtn = "URL('theme://images/ico_WF_Important.png')"; break;
       case "NEW" : rtn = "URL('theme://images/ico_WF_New.png')"; break;
    }
    return rtn;
   */
}

function fn_getGridViewIcon(sVal)
{
    var rtn = "";
    switch(sVal)
    {
       case "READ" : rtn = "URL('theme://images/img_WF_mail_O.png')"; break;
       default : rtn = "URL('theme://images/img_WF_mail_N.png')"; break;
    }
    
    return rtn;

}
function fn_getGridVideosIcon(sVal)
{
    var rtn = "";
    if (undefined != sVal) { rtn = "URL('theme://images/CCTV.png')"; }
    
    return rtn;
}
function fn_getGridFileIcon(nVal)
{
/*
    var rtn = "";
    
    if(nVal > 0) rtn = "URL('theme://images/ico_WF_AddFile.png')";
    
    return rtn;
    */
}

function fn_getGridReplyIcon(nVal) // 답글 뎁스 표현이밎.
{

    var rtn = "";
    
    if(nVal > 0){
     var sIMG = "img_WF_Reply_1.png";
     var sPer = 0;
       if (nVal == 1) sPer = 1;
       else sPer = 2.3 * nVal;     
       
     rtn = "URL('theme://images/"+sIMG+"') "+sPer+"% middle";
    
     
    }
    return rtn;
    
}

function fn_getGridReplyPading(nVal) // 답글 뎁스 표현이밎.
{

    var rtn = "";
    
    if(nVal > 0){
     var sIMG = "img_WF_Reply_1.png";
     var sPer = 0;
       if (nVal ==1) sPer = 30;  // 뎁스1
       else if(nVal == 2 ) sPer = 23 * nVal;  // 뎁스2    
       //else if(nVal > 3 ) sPer = 23 * nVal;     
       else sPer = 20 * nVal;     
       
     //rtn = "URL('theme://images/"+sIMG+"') "+sPer+"% middle";
     rtn = "0 0 0 "+sPer;
     
    }
    return rtn;
    
}

function fn_getGridBold(nVal) // 굵게 표시...
{
/*
    var rtn = "";
    
    if(nVal =='NOTICE'){
    
      rtn = "Gulim,9,bold";
     
    }
    return rtn;
    */
} 

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/


function grd_list_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
    var sIdx = ds_list.getColumn(e.row,"IDX");
    var sMoveGbn = ds_list.getColumn(e.row,"MOVEGBN");
    var bViewMode = true;
    var bIsAdmin = false;
    if(sMoveGbn <> "1")
    {
    	if(gv_userId == ds_list.getColumn(e.row,"NO_EMP") || gv_userId.toUpperCase() == "ADMIN")
		{
			bViewMode = false;
		}
		else
		{
		   var sAdminId = ds_boardInfo.getColumn(0,"ADMIN_ID");
		   
		   if(!Base.isEmpty(sAdminId))
		   {
		       var aAdminId = sAdminId.split(",");
		       
		       var nIdx = Base.array.indexOf(aAdminId, gv_userId);
		       
		       if(nIdx > -1)
		       {
		           bViewMode = false;
		       }	       
		   }
		}
    }
    if (ds_check.rowcount < 1) { ds_check.addRow(); }
    ds_check.setColumn(0,"BOARD_IDX",sIdx);
    fn_isRead(sIdx);
	openBoardDetail(sIdx,bViewMode,e.row);
}
function grd_list_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	if ( obj.getCellText(e.row,e.cell) == ds_list.getColumn(e.row,"NM_KORNAME") )
	{
		if (gv_userName != obj.getCellText(e.row,e.cell) )
		{
			var oArgs = {TARGET_EMP:ds_list.getColumn(e.row,"NO_EMP"),NO_EMP:gv_userId,TARGET_NAME:ds_list.getColumn(e.row,"NM_KORNAME")};
			var rtn = comSys.openPopup("Community::MESSAGE.xfdl","SENDMESSAGE",oArgs);
			return;
		}
	}
	var sIdx = ds_list.getColumn(e.row,"IDX");
	var sMoveGbn = ds_list.getColumn(e.row,"MOVEGBN");
	var bViewMode = true;
	var bIsAdmin = false;
	if(sMoveGbn <> "1")
	{
		if(gv_userId == ds_list.getColumn(e.row,"NO_EMP") || gv_userId.toUpperCase() == "ADMIN")
		{
			bViewMode = false;
		}
		else
		{
		   var sAdminId = ds_boardInfo.getColumn(0,"ADMIN_ID");
			   
		   if(!Base.isEmpty(sAdminId))
		   {
			   var aAdminId = sAdminId.split(",");
			   
			   var nIdx = Base.array.indexOf(aAdminId, gv_userId);
				   
			   if(nIdx > -1)
			   {
				   bViewMode = false;
			   }	       
		   }
		}
	}
	
	if (ds_check.rowcount < 1) { ds_check.addRow(); }
	ds_check.setColumn(0,"BOARD_IDX",sIdx);
	fn_isRead(sIdx);

	openBoardDetail(sIdx,true,e.row);
}
function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	//trace(this.ds_list.saveXML());
}
function div_search_edt_nmProgram_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode == 13)
	{
		div_search.cbo_searchField.setFocus(); // 다른 컴포넌트로 포커스를 옮겨줘서 현재 값을 데이터셋에 저장.
		fn_search();
		obj.setFocus(); // 포커스 복귀
	}
}
