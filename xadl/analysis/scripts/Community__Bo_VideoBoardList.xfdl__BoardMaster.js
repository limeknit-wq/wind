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
 var fv_allCheck = "0";
 var fv_NO_EMP = gv_userId;
 var fv_is_read;
   
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	
	Div02.Board.btn_list.visible = false;
	
	fn_searchBoardInfo();
	gfn_setClearPage(Div00.div_pageNavigation);
	Div00.position2.width = this.position.width;
	for(var i=0;i<7;i++)
	{
		ds_size.setColumn(0,'col'+i,Div00.grd_list.getRealColSize(i));
	}
 
	 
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
/* function fn_readcheck()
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
*/

//조회한 유저 가져오기
 function fn_readcheck()
{
	//ds_check.copyData(ds_readuser);
	
	ds_check.setColumn(0,"BOARD_IDX",ds_input.getColumn(0,"IDX"));
	
	fsp_clear();
	fsp_addSearch("community:Board_Read_User",false);	// insert
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_check"	// inDs
		,"ds_readuser=ds_output"	// outDs
		,""	// args 
		,""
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
	);    
}

function fn_search(obj:Button)
{

 Div02.Board.btn_list.visible = false;
 
	if (obj != null)
	{
		if (obj.name == "BTN_VIEW")
		{
			Div00.visible = true;
			var DivID = removeChild("Div01");
			if (DivID != null) { DivID.destroy(); }
			ds_video.clear();
			//Div02.Video00.ds_videos.clearData();
			Div02.WebPage.Navigate("about:blank", "","_self", "", "");
			//Div02.Video00.visible = false;
			Div02.QRCODE.visible = false;
			Div00.position2.width = this.position.width;
			Div00.grd_list.position2.right=0;
			ds_check.clearData();
			//this.Div01.destroy();
			//removeChild("Div01");
			for(var i=0;i<7;i++)
			{
				//if(i==4) continue;
				Div00.grd_list.setFormatColProperty(i,'size',ds_size.getColumn(0,'col'+i));
			}
		
		}
		obj = null;
	}
	//ds_file.clear();

	fsp_clear();
	fsp_addPageSearch("community:Smart_BoardModify_s",fv_curPage,fv_pageRows);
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
	ds_video.clear();
	//Div02.Video00.ds_videos.clearData();
	Div02.WebPage.Navigate("about:blank", "","_self", "", "");
	Div02.WebPage.visible = false;
	var sBodardTable = fv_boardPreFix+fv_boardId;
	//trace(sBodardTable);
	tArgs[0] = sBodardTable; //게시판 테이블
	tArgs[1] = fv_boardId;//게시판 아이디
	tArgs[3] = ds_boardInfo; //게시판 정보 [ 데이터 셋 값 받아온다 ]
	tArgs[7] = 1;
	tArgs[8] = '';
	var PageView = new Div("Div01",0,0,1000,1000);
	PageView.url="Community::Bo_VideoBoardModify.xfdl";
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
*  수정..
**/
function btn_modify_onclick(obj:Button,  e:ClickEventInfo)
{
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_detail)) {
		comSys.showMsg("I0010","I");
        return;
    }
    
    if(!comSys.showMsg("C0001","Q")) return;
	
	var sBoardId =  ds_boardInfo.getColumn(0,"BOARD_ID");

	fsp_clear();
	fsp_addSave(
		""	// insert
		, "community:BoardModify_01_new_u"	// update
		, ""	// delete
		, ""	// flag column 명
		, ""	// key sql id
		, 0	// key 증가 값
		, "" 
		, 0 
		, "N"	// 실행타입
	);

	// 서버 호출 
	this.fsp_callService(
		""
		,""
		,"ds_input=ds_detail:U"	// inDs
		,""	// outDs
		,"BOARD_TABLE="+fv_boardPreFix+sBoardId	// args 
		,"fn_afterSave"
		,false
		,false
		,false
	);  

// 	var sIdx = ds_list.getColumn(ds_list.rowposition,"IDX");
//     var sMoveGbn = ds_list.getColumn(ds_list.rowposition,"MOVEGBN");
//     var bViewMode = true;
//     var bIsAdmin = false;
//     if(sMoveGbn <> "1")
//     {
//     	if(gv_userId == ds_list.getColumn(ds_list.rowposition,"NO_EMP") || gv_userId.toUpperCase() == "ADMIN")
// 		{
// 			bViewMode = false;
// 		}
// 		else
// 		{
// 		   var sAdminId = ds_boardInfo.getColumn(0,"ADMIN_ID");
// 		   
// 		   if(!Base.isEmpty(sAdminId))
// 		   {
// 		       var aAdminId = sAdminId.split(",");
// 		       
// 		       var nIdx = Base.array.indexOf(aAdminId, gv_userId);
// 		       
// 		       if(nIdx > -1)
// 		       {
// 		           bViewMode = false;
// 		       }	       
// 		   }
// 		}
//     }
//     
//     if (ds_check.rowcount < 1) { ds_check.addRow(); }
//     
//     ds_check.setColumn(0,"BOARD_IDX",sIdx);
// 	openBoardDetail(sIdx,bViewMode,ds_list.rowposition);
}

/**
 * 조회 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
	fn_content_search(); //293 라인으로...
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
		//Page_Mode = Div00;
		//sta_gridListCnt.visible = true;
        ds_input.setColumn(0,"BOARD_TABLE",fv_boardPreFix+fv_boardId);
        ds_input.setColumn(0,"BOARD_ID",fv_boardId);
        {
        ds_input.setColumn(0,"NOTICENUM",ds_boardInfo.getColumn(0,"NOTICENUM"));
        fv_pageRows = ds_boardInfo.getColumn(0,"PAGESIZE");
        fv_useReply = ds_boardInfo.getColumn(0,"USEREPLY");
        var sUseFile = ds_boardInfo.getColumn(0,"USEFILE");
        var sUseCate = ds_boardInfo.getColumn(0,"USECATEGORY");
        var sUseCateId = ds_boardInfo.getColumn(0,"CATEGORIES");
        //BO03
        if(sUseCate == 0 || (Base.isEmpty(sUseCateId)))
            var nIdx = Div00.grd_list.getBindCellIndex("body","CATEGORY");
            
           // Div00.grd_list.deleteContentsCol(nIdx); //임시삭제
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
			//공통코드 설정CATEGORY
			var param = [
					 {code:sUseCateId, dsName:"ds_categorySearch",selecttype:"A",targetObj:div_search.cbo_category} 
					,{code:sUseCateId, dsName:"ds_category",selecttype:"B",targetObj:Div00.grd_list,bindcolumn:"CATEGORY",edit:"false"} 
			];
			//공통코드 가져오기
			gfn_comCode(param);	 
			       
			ds_category.addRow();
			ds_category.setColumn(ds_category.rowposition, "CD_CODE", "ISREDU");
			ds_category.setColumn(ds_category.rowposition, "NM_CODE", "현장교육");
			ds_category.setColumn(ds_category.rowposition, "NO_SORT", "999");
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
    sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
    
    if(ds_list.rowcount > 0)
    {
        var nTotalCnt = ds_list.getColumn(0,"_T_CNT");
        if(!Base.isEmpty(nTotalCnt))
        {
            fv_totalCnt = nTotalCnt;
            fv_totalPage = Math.floor((fv_totalCnt/fv_pageRows) + (fv_totalCnt%fv_pageRows>0 ? 1 : 0));
        }
        
        Div00.sta_gridListCnt.text = "[<b v='true'>"+fv_curPage+" / "+fv_totalPage+"</b> Page]";
        //sta_gridListCnt.text = "[<b v='true'>"+fv_curPage+" / "+fv_totalPage+"</b> Page]";
        
        gfn_setPage(Div00.div_pageNavigation,fv_curPage,fv_pageRows,fv_totalCnt);
		Div02.WebPage.visible = false;
		Div02.QRCODE.visible = false; //임시
		
		var url = ds_detail.getColumn(ds_detail.rowposition,'URL');
		
        if (ds_check.getColumn(0,'BOARD_IDX') != undefined && undefined != ds_detail.getColumn(ds_detail.findRow('IDX',ds_check.getColumn(0,'BOARD_IDX')),'URL'))
        {
		/*	Div02.Video00.visible = true;
			Div02.Video00.videos.visible = true;
			Div02.Video00.ds_videos.copyData(ds_video);
			Div02.Video00.ds_videos.addRow();
			Div02.Video00.ds_videos.setColumn(0,'URL',ds_list.getColumn(ds_list.findRow('IDX',ds_check.getColumn(0,'BOARD_IDX')),'MOVIEURL'));
			Div02.Video00.videos.Navigate("about:blank", "","_self", "", "");
		*/	
			
			Div02.WebPage.visible = true; 
	        Div02.WebPage.progid = "shell.explorer.2";
	        Div02.WebPage.show(); 
			Div02.WebPage.Navigate2(url, "", "_self", "", "");


			// QRCODE ...
		/*	Div02.QRCODE.visible = true;
			var URL = ds_detail.getColumn(0,"URL");
			var QRLINK = URL; //"http://211.115.110.167:8080/fsp/QRcode/index.html?text="+URL;
			var Headers = "Content-Type: application/x-www-form-urlencoded";
			Div02.QRCODE.Navigate2(QRLINK, "", "_self", "", Headers);

			Div02.Board.Grid00.position2.right = 137;
			*/
		}
		else
		{
			Div02.Board.Grid00.position2.right=0;
		}
		ds_check.clearData();
    }
    else
    {
		//sta_gridListCnt.visible = false;
        Div00.sta_gridListCnt.visible = false;
    }
   
    if (ds_check.rowcount < 1) { ds_check.addRow(); }
    ds_check.setColumn(0,"BOARD_ID",fv_boardId);
    ds_check.setColumn(0,"NO_EMP",gds_userInfo.getColumn(0,"NO_EMP"));
	fn_readcheck();    
	ds_list.rowposition=-1;
	
	ds_detail.rowposition=-1;
}

function fn_category()
{
	return ds_category.getColumn(ds_category.findRow('CD_CODE',ds_detail.getColumn(0,'CATEGORY')),'NM_CODE');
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
	PageView.url="Community::Bo_VideoBoardModify.xfdl";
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
	Div02.visible = false;
	//fn_search();
}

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
    var rtn = "";
    
    if(nVal > 0) rtn = "URL('theme://images/ico_WF_AddFile.png')";
    
    return rtn;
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
       if (nVal ==1) sPer = 27;  // 뎁스1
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
    var rtn = "";
    
    if(nVal =='NOTICE'){
    
      rtn = "Gulim,9,bold";
     
    }
    return rtn;
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
function grd_list_oncellclick(obj:Grid, e:GridClickEventInfo)
{

		var sIdx = ds_list.getColumn(e.row,"IDX");
		ds_input.setColumn(0,'IDX',sIdx);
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
		ds_check.clearData();
		if (ds_check.rowcount < 1) { 
		      ds_check.addRow(); 
		}
		ds_check.setColumn(0,"BOARD_IDX",sIdx);
		fn_isRead(sIdx);
		
// 		if ( gv_orgAuthCode == '00'){ // 조직권한.
// 		
// 		    Div02.Board.btn_01.visible=true;		    
// 		}
// 		else {
// 		
// 		    Div02.Board.btn_01.visible=false;		    
// 		}
		
		//Grid00.setFormatColProperty(0,"size", iwidth0); 
		
		Div00.grd_list.setFormatColProperty(0,'size',0);
		Div00.grd_list.setFormatColProperty(1,'size',0);
		Div00.grd_list.setFormatColProperty(2,'size',0);
		//Div00.grd_list.setFormatColProperty(3,'size',0);
		
		Div00.grd_list.setFormatColProperty(4,'size',0);
		Div00.grd_list.setFormatColProperty(5,'size',0); 
		Div00.grd_list.setFormatColProperty(6,'size',0);
		//Div00.grd_list.setFormatColProperty(8,'size',0);
		//Div00.grd_list.setFormatColProperty(9,'size',0);
		
		Div02.visible = true;
		Div02.visible = true;
		if(gv_orgAuthCode == '00'){
			Div02.Board.btn_modify.visible = true;
		}
		Div02.QRCODE.visible = false;
		//Div02.btn_list.visible = true;
		Div00.position2.width = 656;
		fn_content_search();
		
	
}

function fn_content_search()
{
	ds_video.clear();
	ds_file.clear();
	fsp_clear();
	fsp_addSearch("community:BoardModify_01_s", false);  //글정보 조회
	fsp_addSearch("community:BoardModify_02_s", false);  //첨부파일 목록 조회
	//fsp_addSearch("community:BoardModify_07_s", false);  //작성자의 그룹 조회
	
	//if(fv_viewMode)
	//{
	    //fsp_addSingle("community:BoardModify_04_i", false);  //글작성자가 아닌 경우 조회수 증가
	//}
	fsp_addSearch("community:BO_VIDEO", false);  //동영상 링크

	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_detail=ds_output ds_video=ds_video ds_file=ds_file"	// outDs
		,""	// args 
		,"fn_afterSearch"
		,true
	);
// 	// connect the server 
// 	fsp_callService(
// 		""
// 		,""
// 		,"ds_input=ds_input"	// inDs
// 		,"ds_detail=ds_output ds_file=ds_file ds_comment=ds_comment ds_move=ds_move totalscore=ds_score ds_group=ds_group"	// outDs
// 		,"NO_EMP="+gv_userId	// args 
// 		,"fn_afterSearch"
// 		,true
// 	);
}

function fn_onsize(obj:Form, e:SizeEventInfo)
{
	//Div02.Video00.ds_videos.setColumn(0,'URL',"https://youtu.be/dmE0MzHD5Ok");
//	Div02.Video00.videos.Navigate("about:blank", "","_self", "", "");	
}

function Div02_Board_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
//	trace(e.postvalue);
	Div02.Video00.ds_videos.setColumn(0,'URL',e.postvalue);
	Div02.Video00.videos.Navigate("about:blank", "","_self", "", "");	
}

function grd_fileGrid_onheadclick(obj:Grid, e:GridClickEventInfo)
{
	if(e.col == 0) //파일선택
	{
	
	    fv_allCheck = (fv_allCheck == "0") ? "1" : "0";
	    
	    for(var i=0; i<ds_file.rowcount; i++)
	    {
	       ds_file.setColumn(i,"CHK",fv_allCheck);
	    }
	}
	if (e.col == 2)
	{
		var nCnt = ds_file.getCaseCount("CHK == '1'");
		var sChk;
		if(nCnt == 0) {
			comSys.showMsg("I0120","I");
			return;
		}
		if (nCnt == 1)
		{
			var fileNm = ds_file.getColumn(ds_file.rowposition, "FILE_NAME");
			fv_fileDownloadPath = comSys.fileDialog("SAVE", "", fileNm);
		}
		else if (nCnt > 1)
		{
			fv_fileDownloadPath = comSys.fileDialog("FOLDER", "");
		}
		else { return; }
		if(!Base.isEmpty(fv_fileDownloadPath))
		{
			var fileCont;
			var fileNm;
			var vfile;
			var sFilePath;

			if(nCnt == 1) {
				fileCont = ds_file.getColumn(0, "BINFILE");
				fileNm = ds_file.getColumn(0, "FILE_NAME");
				vfile = new VirtualFile(fv_fileDownloadPath, VirtualFile.openWrite | VirtualFile.openBinary);
				vfile.write(fileCont);
				vfile.close();
			}
			else {
			//선택한 여러개 다운로드 .. 일단 막자
				for(var i=0; i<ds_file.rowcount; i++) {
					if (ds_file.getColumn(i,'CHK') == '1')
					{
						fileCont = ds_file.getColumn(i, "BINFILE");
						fileNm = ds_file.getColumn(i, "FILE_NAME");
						sFilePath = fv_fileDownloadPath + "\\" + fileNm;
						trace(sFilePath);
					}
					vfile = new VirtualFile(sFilePath, VirtualFile.openWrite | VirtualFile.openBinary);
					vfile.write(fileCont);
					vfile.close();
				}
			}
			
			comSys.showMsg("I0124","I");
		}
	}
}

function fn_download(obj:Grid, e:GridClickEventInfo)
{
	if (e.col == 2)
	{
		var fileNm = ds_file.getColumn(ds_file.rowposition, "FILE_NAME");
		fv_fileDownloadPath = comSys.fileDialog("SAVE", "", fileNm);
		if(!Base.isEmpty(fv_fileDownloadPath))
		{
			var fileCont;
			var fileNm;
			var vfile;
			var sFilePath;

			fileCont = ds_file.getColumn(0, "BINFILE");
			fileNm = ds_file.getColumn(0, "FILE_NAME");
			vfile = new VirtualFile(fv_fileDownloadPath, VirtualFile.openWrite | VirtualFile.openBinary);
			vfile.write(fileCont);
			vfile.close();
			comSys.showMsg("I0124","I");
		}
	}
}

/*
   그리드에 파일사이즈 합계 반환 (Expr에 사용)
*/
function fn_getFileSiz(nSize)
{
    nSize = parseInt(nSize);  

    var sVal = "";
    if(nSize > 0)
    {
		if(nSize>(1*1024*1024))
		{
			 sVal = Math.round(( nSize / 1024)/1024,2)+" MB"
		}
		else
		{
			 sVal = Math.round(( nSize / 1024),2)+" KB"
		}
    }
   
    return sVal;
}

/*
   파일 확장자에 따른 icon 처리
*/
function fn_getFileIco(sFileName){
	var rtn;
	
	sFileName = sFileName.toString();
	var i_idx = sFileName.lastIndexOf('.') + 1;
	
	var strFileIco = sFileName.substr(i_idx);
	
	var sFileType = strFileIco.toUpperCase();
	
	switch(sFileType)
	{
	    case "TXT" :
	    case "CVS" :
	         rtn = "URL('theme://images/ico_text.png')";
	    break;
	    
	    case "XLS" :
	    case "XLSX" :	    
	         rtn = "URL('theme://images/ico_Excel.png')";
	    break;     
	    
	    case "PPT" :
	    case "PPTX" :	    
	         rtn = "URL('theme://images/ico_ppt.png')";
	    break;         
	    
	    
	    case "DOC" :
	    case "DOCX" :	    
		    rtn = "URL('theme://images/ico_Word.png')";	
	    break;    	 
	       
	    case "HWP" : rtn = "URL('theme://images/ico_hwp.png')"; break;
	    case "JPG" : rtn = "URL('theme://images/ico_JPG.png')"; break;
	    case "PNG" : rtn = "URL('theme://images/ico_PNG.png')"; break;
	    case "BMP" : rtn = "URL('theme://images/ico_BMP.png')"; break;
	    case "GIF" : rtn = "URL('theme://images/ico_GIF.png')"; break;
	    case "JPG" : rtn = "URL('theme://images/ico_JPG.png')";break;
	    case "ZIP" : rtn = "URL('theme://images/ico_JPG.png')"; break;
	    case "DB" : rtn = "URL('theme://images/ico_DB.png')"; break;
	    case "HTML" : rtn = "URL('theme://images/ico_HTML.png')"; break;
	    case "XML" : rtn = "URL('theme://images/ico_XML.png')"; break;
	    
	    default : rtn = "URL('theme://images/ico_File.png')"; break;	     
	}
	
	return rtn;	
}

function fn_board_modify(obj:Grid, e:GridClickEventInfo)
{ 
 
	 if(e.row==0 && e.cell==5) { // 읽은 사람 조회...
		var oArgs = {Readuser:ds_readuser};
		
		var rtn = comSys.openPopup("Community::BoardReadCheck.xfdl", "BoardReadCheck", oArgs);	
	 }	  
	 if(e.row==0 && e.cell==2) {  // 수정시....반영...
	 
		if (e.clickitem == 'text' || e.clickitem ==  'control') //컴포넌트에 클릭 했을EO
		{
			ds_video.clearData();
			//Div02.Video00.ds_videos.clearData();
			//Div02.Video00.videos.Navigate("about:blank", "","_self", "", "");
			//Div02.Video00.videos.visible = false;
			var sIdx = ds_detail.getColumn(0,"IDX");
			var sMoveGbn = ds_detail.getColumn(0,"MOVEGBN");
			var bIsAdmin = false;
			ds_check.setColumn(0,"BOARD_IDX",sIdx);
			var sBodardTable = fv_boardPreFix+fv_boardId;
			var bViewMode = false;
			tArgs[0] = ds_input.getColumn(0,'BOARD_TABLE'); //게시판 테이블
			tArgs[1] = ds_input.getColumn(0,'BOARD_ID');//게시판 아이디
			tArgs[2] = sIdx; //게시판 IDX정보
			tArgs[3] = ds_boardInfo; //게시판 정보 [ 데이터 셋 값 받아온다 ]
			tArgs[4] = bViewMode; //뷰모드인지 여부 (true : 수정불가  / false :  수정가능)
			tArgs[5] = ds_check; //읽기 정보 데이터셋
			tArgs[6] = tIDX;
			tArgs[7] = 0;
			var PageView = new Div("Div01",0,0,1000,1000);
			PageView.url="Community::Bo_VideoBoardModify.xfdl";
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
			Div02.visible = false;
		}
	  }	
}


function Div02_btn_list_onclick(obj:Button,  e:ClickEventInfo)
{
	Div00.position2.width = this.position.width;
	Div00.grd_list.setFormatColProperty(0,'size',40);
	Div00.grd_list.setFormatColProperty(1,'size',25);
	Div00.grd_list.setFormatColProperty(2,'size',26);
	//Div00.grd_list.setFormatColProperty(3,'size',28);
	//Div00.grd_list.setFormatColProperty(4,'size',28);
	//Div00.grd_list.setFormatColProperty(5,'size',28);
	Div00.grd_list.setFormatColProperty(3,'size',620); //579
	Div00.grd_list.setFormatColProperty(4,'size',50);
	Div00.grd_list.setFormatColProperty(5,'size',60);
	Div00.grd_list.setFormatColProperty(6,'size',80);
	
	Div02.visible = false;
	Div02.QRCODE.visible = false;
	Div02.Board.btn_list.visible = false;
}
