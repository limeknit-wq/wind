/********************************************************************************
 * Name			: BoardMaster.xfdl
 * Title		: 게시판 관리
 * Desc			: 게시판 관리
 * 작성자		: 양경호
 * 작성일		: 2016.1.13
 * 변경사항	: 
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
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	// 20180117 s 
    //today = Base.date.getDate();
	//bToday = Base.date.addMonth(today, -1);
	//cp_periodCal_First00.cal_from.value = bToday;
	
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	div_search.cp_periodCal.setData(['20190101', today]);  // gv_LastMonth
	
	//----------------------------------------------------
	fn_admin();
	fn_searchBoardInfo();
	fn_SyBgntWeeklyReport_user();
	gfn_setClearPage(Div00.div_pageNavigation);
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
 function fn_SyBgntWeeklyReport_user()
{
	fsp_clear();
	fsp_addSearch("company:SyBgntWeeklyReport_user", false);  //본부 사원
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_SyBgntWeeklyReport_user=ds_SyBgntWeeklyReport_user"	// outDs
		,""	// args 
		,"fn_afterSyBgntWeeklyReport_user"
		,true
		,false
		,true
	);
}
function fn_afterSyBgntWeeklyReport_user()
{
	div_search.combo_SyBgntWeeklyReport_user.index=0;
}

function fn_admin()
{
		fsp_clear();
		fsp_addSearch("company:SY_BgntRequest_AuthRegPgm_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_sawon=ds_sawon"	// outDs
			,""// args 
			,"fn_afteradmin"
			,true
			,false
			,true
		);
}
function fn_afteradmin()
{
	div_search.cbo_searchField_dev.index=0;
}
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
		,false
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
		,false
		,true
	);    
}

function fn_search(obj:Button)
{
	if (obj != null)
	{
		trace(obj.name);
		if (obj.name == "BTN_VIEW")
		{  
			// 20170421 s 1페이지 이상에서 조회 버튼을 클릭했을 경우 첫페이지로 조회를 변경
			fv_curPage = 1;
			Div00.visible = true;
			//fn_search();
			var DivID = removeChild("Div01");
			if (DivID != null) { DivID.destroy(); }
		}
		obj = null;
	}
	ds_input.setColumn(0,'DATE_S',div_search.cp_periodCal.getData()[0]);
	ds_input.setColumn(0,'DATE_E',div_search.cp_periodCal.getData()[1]);
	
	
	
	fsp_clear();
	fsp_addPageSearch("company:SY_BgntRequestList_S",fv_curPage,fv_pageRows);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""	// args 
		,"fn_afterSearch"
		,true
	);    
}


/**
 * 수정 호출
 */
function fn_new(obj)
{
	var DivID = removeChild("Div01");
	if (DivID != null) { DivID.destroy(); }
	var sBodardTable = fv_boardPreFix+fv_boardId;
	tArgs[0] = sBodardTable; //게시판 테이블
	tArgs[1] = fv_boardId;//게시판 아이디
	tArgs[3] = ds_boardInfo; //게시판 정보 [ 데이터 셋 값 받아온다 ]
	tArgs[7] = 1;
	tArgs[8] = '';
	var PageView = new Div("Div01",0,0,1000,1000);
	PageView.url="Community::PROGRAM_RequestList_Modify.xfdl";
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
   alert("출력");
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
		sta_gridListCnt.visible = true;
        ds_input.setColumn(0,"BOARD_TABLE",fv_boardPreFix+fv_boardId);
        ds_input.setColumn(0,"BOARD_ID",fv_boardId);
        ds_input.setColumn(0,"NOTICENUM",ds_boardInfo.getColumn(0,"NOTICENUM"));
        fv_pageRows = ds_boardInfo.getColumn(0,"PAGESIZE");
        fv_useReply = ds_boardInfo.getColumn(0,"USEREPLY");
        var sUseFile = ds_boardInfo.getColumn(0,"USEFILE");
        var sUseCate = ds_boardInfo.getColumn(0,"USECATEGORY");
        var sUseCateId = ds_boardInfo.getColumn(0,"CATEGORIES");
        //BO03
        
        // 게시판별, 중요,공지 보여줄지 체크
        //if (fv_boardId =="00013" || fv_boardId=='00016' || fv_boardId=='00021'){ // 경영회의실,아이디어공모방,시책공지
        //Div00.grd_list.deleteContentsCol(4);  // 중요
        //Div00.grd_list.deleteContentsCol(5); // 공지.
        
       // Div00.grd_list.setFormatColProperty(4,'size',0);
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
//        if(sUseCate == 1 && (!Base.isEmpty(sUseCateId)))
//        {
			//공통코드 설정CATEGORY
 			var param = [
// 					 {code:sUseCateId, dsName:"ds_categorySearch",selecttype:"A",targetObj:div_search.cbo_category},
// 					{code:sUseCateId, dsName:"ds_category",selecttype:"B",targetObj:Div00.grd_list,bindcolumn:"CATEGORY",edit:"false"},
 					{code:"BD02", dsName:"ds_status",targetObj:ds_status}
 			];
			//공통코드 가져오기
			gfn_comCode(param);	        
//        }
//        else
//        {
            // div_search.sta_category.visible = false;
            // div_search.cbo_category.visible = false;
            fn_search();
//        }
    }
}

/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) 
{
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
    }
    
    if (ds_check.rowcount < 1) { ds_check.addRow(); }
    ds_check.setColumn(0,"BOARD_ID",fv_boardId);
    ds_check.setColumn(0,"NO_EMP",gds_userInfo.getColumn(0,"NO_EMP"));
    
	fn_readcheck();    // 읽기여부 체크..
	
	ds_list.rowposition=-1;
	if (div_search.cbo_searchField.index == -1) div_search.cbo_searchField.index=0;
}

function fn_pageAfter(sTargetId,nViewPage)
{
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
	var PageView = new Div("Div01",0,0,1000,1000);
	if (tArgs[4] == true) { PageView.url="Company::SY_BgntRequestList_View.xfdl"; }
	else { PageView.url="Company::SY_BgntRequestList_Modify.xfdl"; }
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
function fn_status(vars)
{
	return ds_status.getColumn(ds_status.findRow("CD_CODE",vars),"NM_CODE");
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
	trace(this.ds_list.saveXML());
}
function div_search_SEQNO_VIEW_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode == 13)
	{
		div_search.CHK_IS_ME.setFocus(); // 다른 컴포넌트로 포커스를 옮겨줘서 현재 값을 데이터셋에 저장.
		fn_search();
		obj.setFocus(); // 포커스 복귀
	}
}

function div_search_CheckBox00_onclick(obj:CheckBox,  e:ClickEventInfo)
{
	div_search.combo_SyBgntWeeklyReport_user.enable = !obj.value;
	div_search.cbo_searchField_dev.enable = !obj.value;
	div_search.SEQNO_VIEW.enable = !obj.value;
	cp_periodCal_First00.enable = !obj.value;
	div_search.cbo_searchField.enable = !obj.value;
	ds_input.setColumn(0,'IS_ME',obj.value);

}

function Div00_ImageViewer00_onclick(obj:ImageViewer,  e:ClickEventInfo)
{
	var bSucc;
	bSucc = application.open("modeless", "Community::MESSAGE_RECEIVE.xfdl", this, {a:'aaa', b:'bbb'}, "showtitlebar=true showstatusbar=false,openalign=center bottom");
	application.modeless.openalign = "center middle" ; 

}

function div_search_CHK_IS_ME_onkeydown(obj:CheckBox, e:KeyEventInfo)
{
	if (e.keycode == 13)
	{
		div_search.SEQNO_VIEW.setFocus(); // 다른 컴포넌트로 포커스를 옮겨줘서 현재 값을 데이터셋에 저장.
		fn_search();
		obj.setFocus(); // 포커스 복귀
	}
}

function div_search_cbo_searchField_onkeydown(obj:Combo, e:KeyEventInfo)
{
	if (e.keycode == 13)
	{
		div_search.SEQNO_VIEW.setFocus(); // 다른 컴포넌트로 포커스를 옮겨줘서 현재 값을 데이터셋에 저장.
		fn_search();
		obj.setFocus(); // 포커스 복귀
	}
}