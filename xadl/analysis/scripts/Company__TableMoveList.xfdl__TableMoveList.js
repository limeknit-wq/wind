/********************************************************************************
 * Name			: MenuMasterE.xfdl
 * Title		: 프로그램 메뉴 관리
 * Desc			: 프로그램 메뉴 관리
 * 작성자		: 양경호
 * 작성일		: 2016.1.5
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
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	div_search.cbo_ynUse.index=1;
	div_search.cbo_ynUse00.index=0;
	div_search.cbo_ynUse01.index=0;
	div_search.cbo_ynUse02.index=0;
	div_search.cbo_ynUse03.index=0;
	
	//밸리데이션 설정
	//div_detail.edt_cdProgram.valid = "required";
	//div_detail.edt_nmProgram.valid = "required";
	//div_detail.cbo_cdProgramGbn.valid = "required";
	//div_detail.mae_noDisplay.valid = "required";
	//div_detail.edt_noLevel.valid = "required,max:4";
	
	//공통코드 설정
	var param = [
			 {code:"SY13", dsName:"ds_sy13",targetObj:grd_list,bindcolumn:"CD_PROGRAMGBN",edit:"false"}
			,{code:"SY13", dsName:"ds_sy13",targetObj:div_detail.cbo_cdProgramGbn}
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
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
function fn_search()
{
    if(!comValid.isValid(div_search)) return;
    
    //var cdProgramGbn = div_search.cbo_cdParent.value;
    var nmProgram    = div_search.edt_nmProgram.value;
    //var url          = div_search.edt_url.value;
    var ynUse        = div_search.cbo_ynUse.value;
    
    //ds_input.setColumn(0,'cdProgramGbn',cdProgramGbn);
   // ds_input.setColumn(0,'nmProgram',nmProgram);
    //ds_input.setColumn(0,'url',url);
   // ds_input.setColumn(0,'대상여부',ynUse);
	
	fsp_clear();
	fsp_addSearch("company:TableMoveList_s", false);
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
function fn_edit()
{
   alert("수정");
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
    //데이터셋의 데이터가 없으면 취소
    if(ds_list.rowcount == 0) return;
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    //밸리데이션 체크
    //if(!comValid.isValid(div_detail)) return;
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			""	// insert
			, "company:TableMoveList_u"	// update
			, ""	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_list:U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}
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
   
   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(grd_list, "","Sheet1",false);   
   }
}
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
function fn_afterSearchParent(ErrorCode, ErrorMsg)
{
   comSys.dsFilter(ds_cdParent,ds_cdParentSearch,"NO_LEVEL == '1'");

   ds_cdParentSearch.insertRow(0);
   ds_cdParentSearch.setColumn(0,"CD_PROGRAM","");
   ds_cdParentSearch.setColumn(0,"MNU","- 전체 -");
   ds_cdParentSearch.setColumn(0,"NO_LEVEL","1");
   div_search.cbo_cdParent.index = 0;
   
   //div_search.cbo_ynUse.index = 1;
   
   fn_search();
}
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) 
{
     sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	//gfn_showMessage("1","04","","KR",[ds_list.rowcount]);	
	
	 //trace(ds_list.saveXML());
	//comSys.showMsg("I0003","I",[ds_list.rowcount]);
	
	
}

function fn_afterGetBoIdx(ErrorCode, ErrorMsg)  // 메뉴상세 설명용.. 게시판 아이디..
{
    // sta_gridListCnt.text = ds_list.getColumn(ds_list.rowposition,"")
     var iMenuIdx = ds_list.getColumn(ds_list.rowposition,'MENU_IDX');
	 var sMenuNm  = ds_list.getColumn(ds_list.rowposition,'NM_PROGRAM');
	 var iMenuBoIdx = ds_bo_idx.getColumn(0,'MENU_BO_IDX');
	 ds_list.setColumn(ds_list.rowposition,'MENU_BO_IDX',iMenuBoIdx);
	 var bViewMode = true;
	 
      // if(!Base.isEmpty(iMenuBoIdx))
 		// {  		        
	       openMnuMemo(iMenuIdx,sMenuNm,iMenuBoIdx,bViewMode);
	   //  }
	
	//gfn_showMessage("1","04","","KR",[ds_list.rowcount]);	
	
	//trace(ds_list.saveXML());
	//comSys.showMsg("I0003","I",[ds_list.rowcount]);
}
/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
    if(ErrorCode < 0)
    {
        comSys.showMsg("E0002","W",["저장"]);
    }
    else
    {
        comSys.showMsg("I0004","I");
        
        this.close("OK");
    }
}



/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
function openMnuMemo(iMenuIdx,sMenuNm,iMenuBoIdx,bViewMode)
{
 
   // var sBodardTable = fv_boardPreFix+fv_boardId;
    
    bViewMode = (Base.isEmpty(bViewMode)) ? false : bViewMode;
   
    var oArgs = {
             pv_iMenuIdx:iMenuIdx
            ,pv_sMenuNm:sMenuNm
            ,pv_sBoardIdx:iMenuBoIdx
           };
    
   // trace("fv_useReply ==>"+fv_useReply);
    var sOption = (!Base.isEmpty(iMenuIdx)) ? "autosize=false,width=800,height=620" : "";
    
	var rtn = comSys.openPopup("Company::MenuMasterPop.xfdl","MenuPop",oArgs,sOption);	
	
	//fn_search();
}


/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 조회 버튼 클릭 이벤트
 */
function div_search_btn_Search_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_search();
}

function grd_List_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
    var sTestVal = ds_list.getColumn(e.row,"계약코드");
    
    var oArgs = {pv_testData:sTestVal};
    
	gfn_openMenu("4010002",oArgs);
}

function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_list.rowcount == 0) return;
	
	if(!comValid.isValid(div_detail)) return;
	
	var nRow = ds_list.rowposition+1;
	var noLevel = ds_list.getColumn(ds_list.rowposition,"NO_LEVEL");
	ds_list.insertRow(nRow);
	ds_list.setColumn(nRow,"NO_LEVEL",noLevel);
	ds_list.setColumn(nRow,"YN_USE","0");
	ds_list.setColumn(nRow,"REG_NOEMP",gv_userId);
	
	ds_list.rowposition = nRow;
	
}

function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
    //if(ds_list.rowcount == 0) return;
	
	if(!comValid.isValid(div_detail)) return;
	
	var nRow = ds_list.addRow();
	
	ds_list.rowposition = nRow;	
}

function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
    if(ds_list.rowcount == 0) return;
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
	
}

function grd_list_oncellclick(obj:Grid, e:GridClickEventInfo)
{ 
    obj.setCellProperty("Body",0,"edittype","tree");
}

function grd_list_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	if(e.cell == 0)
	{
	    obj.setCellProperty("Body",0,"edittype","normal");
	    obj.showEditor(true);
	}
}

function ds_list_canrowposchange(obj:Dataset, e:DSRowPosChangeEventInfo)
{
     
     if(!comValid.isValid(div_detail)) return false;	
}

function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
    //var sMenuBold = obj.getColumn(obj.rowposition,"MENU_BOLD");
    
	if(obj.getRowType(e.newrow) == Dataset.ROWTYPE_INSERT) // 입력모드...
	{
	    //div_detail.edt_cdProgram.enable = true;
	}
	else 
	{
	   // div_detail.edt_cdProgram.enable = false;
	   var iSEQNO = obj.getColumn(obj.rowposition,"일련번호");
	   fnc_getDetail(iSEQNO); // 필드정보가져오기
	    
	}
}

function fnc_getDetail(iSEQNO) { // (신)테이블필드
   
	fsp_clear();
	fsp_addSearch("company:TableMoveList_detail_s1",			false);
	//fsp_addSearch("company:TableMoveList_detail_s2", 	false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""	// inDs
		, "ds_old=ds_output1"
		  //+ " ds_new=ds_output2"	// outDs
		, "iSEQNO="+iSEQNO
		, "fn_afterDetail"
		, true
	);
}

function fn_afterDetail(ErrorCode, ErrorMsg) 
{ 
    var iSEQNO = ds_list.getColumn(ds_list.rowposition,"일련번호"); 
    fsp_clear();
	fsp_addSearch("company:TableMoveList_detail_s2",			false);
	//fsp_addSearch("company:TableMoveList_detail_s2", 	false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""	// inDs
		, "ds_new=ds_output2"
		  //+ " ds_new=ds_output2"	// outDs
		, "iSEQNO="+iSEQNO
		, "fn_afterDetailCnt"
		, true
	); 
}

function fn_afterDetailCnt(ErrorCode, ErrorMsg) 
{
     div_detail.sta_gridListCnt.text = comSys.getGridRowCntText(ds_old);
     div_detail.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_new);
     
}
function Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if(obj.value=='1'){
	   grd_list.treeinitstatus= "expand,all"; 
	} // 접기
	else {
	   grd_list.treeinitstatus= "collapse,all";
	   grd_list.setTreeStatus(0,true);
	}
}

function btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	if (ds_list.rowcount == 0)
        {
            alert("복사할 행이 없습니다.")
            return;
        }	
    var rRow = ds_list.rowposition;  // 현재위치  
	var nRow = rRow + 1;		     // 복사할위치
        ds_list.insertRow(nRow);	
	    ds_list.copyRow(nRow,ds_list,rRow);     
	    ds_list.rowposition = nRow;   
}

function div_detail_MENU_MEMO_onclick(obj:Button,  e:ClickEventInfo)
{
    /// 메뉴코드..
	var sCD_PROGRAM = ds_list.getColumn(ds_list.rowposition,'CD_PROGRAM');  // div_detail.edt_cdProgram.value; 
	var iMenuIdx = ds_list.getColumn(ds_list.rowposition,'MENU_IDX');
	var sMenuNm  = ds_list.getColumn(ds_list.rowposition,'NM_PROGRAM');
	var iMenuBoIdx = ds_list.getColumn(ds_list.rowposition,'MENU_BO_IDX');
    var bViewMode = true;
    var bIsAdmin = false;
    
    if (Base.isEmpty(iMenuBoIdx)) {
			fsp_clear();
			fsp_addSearch("company:MenuMasterE_03_s", false);
			// connect the server 
			fsp_callService(
				""
				,""
				,""	// inDs
				,"ds_bo_idx=ds_output"	// outDs
				,"CD_PROGRAM="+sCD_PROGRAM	// args 
				,"fn_afterGetBoIdx"
				,true
			);    
	 }
	 else {		        
	       openMnuMemo(iMenuIdx,sMenuNm,iMenuBoIdx,bViewMode);	   
	 } 
 		 
}

function div_detail_CheckBox00_onclick(obj:CheckBox,  e:ClickEventInfo)
{
	if (obj.value == '0'){
	   div_detail.Edit00.value="";
	   div_detail.Edit00.enable=false;
	}   
	else {	   
	   div_detail.Edit00.enable=true;
	}
}

function div_detail_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
      //데이터셋의 데이터가 없으면 취소
    if(ds_new.rowcount == 0) return;
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_new))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    //밸리데이션 체크
    //if(!comValid.isValid(div_detail)) return;
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			""	// insert
			, "company:TableMoveList_detail_u"	// update
			, ""	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_new:U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSaveDtl"
			,false
		);
	}
}
function fn_afterSaveDtl(ErrorCode, ErrorMsg) 
{
    if(ErrorCode < 0)
    {
        comSys.showMsg("E0002","W",["저장"]);
    }
    else
    {
        comSys.showMsg("I0004","I");
        
        this.close("OK");
    }
}
function Button00_onclick(obj:Button,  e:ClickEventInfo)
{ 
	
	if(comSys.showMsg(" 테이블별 [건수 집계]를 일괄로 진행하시겠습니까? ","Q"))
    {
	 
		fsp_clear();
		fsp_addSingle("company:TableMoveList_CountSum", "", 0, "", "");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input =ds_input"			// inDs
			,""								// outDs
			,"" // 
			,"fn_afterCalc"
			,false
			);
    }
}

function fn_afterCalc(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg(" 테이블 [건수집계] 완료되었습니다.","I"); 
        fn_search();
        return;
       
    }
    else {
        comSys.showMsg(" 테이블 [건수집계]가 실패하였습니다. 전산실에 문의하세요.","E"); 
        return;
    }
    

}
function div_detail_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
    var iSEQNO = ds_list.getColumn(ds_list.rowposition,"일련번호");
     
	if(comSys.showMsg(" 해당테이블의 [numeric필드 sum]를 집계 진행하시겠습니까? ","Q"))
    {
 	 
		fsp_clear();
		fsp_addSingle("company:TableMoveList_CalcSum", "", 0, "", "");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""			// inDs
			,""								// outDs
			,"이관테이블일련번호="+iSEQNO // 
			,"fn_afterCalcSum"
			,false
			);
    }
}
function fn_afterCalcSum(ErrorCode, ErrorMsg) 
{
    var iSEQNO = ds_list.getColumn(ds_list.rowposition,"일련번호");
    if(ErrorCode > -1)
    {
        comSys.showMsg(" 테이블 [sum집계] 완료되었습니다.","I"); 
        
	    fnc_getDetail(iSEQNO); // 필드정보가져오기
        return;
       
    }
    else {
        comSys.showMsg(" 테이블 [sum집계]가 실패하였습니다. 전산실에 문의하세요.","E"); 
        return;
    }
     
}


function Button01_onclick(obj:Button,  e:ClickEventInfo)
{ 
     
	if(comSys.showMsg(" 전체테이블의 [numeric필드 sum]를 집계 진행하시겠습니까? ","Q"))
    {
 	 
		fsp_clear();
		fsp_addSingle("company:TableMoveList_CalcSum", "", 0, "", "");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""			// inDs
			,""								// outDs
			,"이관테이블일련번호=0" // 
			,"fn_afterCalcSum"
			,false
			);
    }
}
