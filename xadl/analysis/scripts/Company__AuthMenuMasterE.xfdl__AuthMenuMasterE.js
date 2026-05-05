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
	
	//밸리데이션 설정
	div_detail.edt_cdProgram.valid = "required";
	div_detail.edt_nmProgram.valid = "required";
	div_detail.cbo_cdProgramGbn.valid = "required";
	div_detail.mae_noDisplay.valid = "required";
	div_detail.edt_noLevel.valid = "required,max:4";
	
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
	fsp_clear();
	fsp_addSearch("company:MenuMasterE_01_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_cdParent=ds_output"	// outDs
		,""	// args 
		,"fn_afterSearchParent"
		,true
	);     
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
    
    var cdProgramGbn = div_search.cbo_cdParent.value;
    var nmProgram    = div_search.edt_nmProgram.value;
    var url          = div_search.edt_url.value;
    var ynUse        = div_search.cbo_ynUse.value;
    
    ds_input.setColumn(0,'cdProgramGbn',cdProgramGbn);
    ds_input.setColumn(0,'nmProgram',nmProgram);
    ds_input.setColumn(0,'url',url);
    ds_input.setColumn(0,'ynUse',ynUse);

	
	fsp_clear();
	fsp_addSearch("company:MenuMasterE_02_s", false);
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
    if(!comValid.isValid(div_detail)) return;
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"company:MenuMasterE_02_i"	// insert
			, "company:MenuMasterE_02_u"	// update
			, "company:MenuMasterE_02_d"	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "B"	// 실행타입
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
   
   div_search.cbo_ynUse.index = 1;
   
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

function ds_list_canrowposchange(obj:Dataset, e:DSRowPosChangeEventInfo) {
	if(!comValid.isValid(div_detail)) return false;	
}

function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo) {
	var sMenuBold = obj.getColumn(obj.rowposition,"MENU_BOLD");
    var sMenuGbn  = obj.getColumn(obj.rowposition,"CD_PROGRAMGBN");
    
    if(sMenuBold == "1") {
		div_detail.Edit00.enable = true;
	} else {
		div_detail.Edit00.enable = false;
	}
    
	if(obj.getRowType(e.newrow) == Dataset.ROWTYPE_INSERT) {
		// div_detail.edt_cdProgram.enable = true;
		div_detail.edt_cdProgram.readonly = false;
	} else {
		// div_detail.edt_cdProgram.enable = false;
		div_detail.edt_cdProgram.readonly = true;
	}
/*	
	if (sMenuGbn !='F'){
	    Button01.enable=true;
	}
	else {
	    Button01.enable=false;
	}*/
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
    var sOption = "autosize=false,width=328,height=288";
	var oArgs = {};
	var rtn = comSys.openPopup("Mypage::Color_Picker.xfdl", "main_schedule", oArgs, sOption);
	div_detail.Edit00.value=rtn;
}


function div_detail_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
    var mCode = ds_list.getColumn(ds_list.rowposition,"CD_PROGRAM");
    var mName = ds_list.getColumn(ds_list.rowposition,"NM_PROGRAM");
    
    
	fn_schSawon("I", ds_input, mCode, mName);  // 메뉴 개별 사용자 검색
	
}
function fn_schSawon(nActType, nDataset:Dataset, mCode, mName) { 

	var var_name = new Array();
	var idx =0;
	
	for(var i =5; i<ds_list.getColCount()-9;i++)
	{
		if(i ==6 || i ==7 || i ==8) continue;
		
		var_name[idx] = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition,ds_list.getColID(i)));
		idx++;
	}
	
	var oArgs = {     pv_mCode: mCode
					 ,pv_mName:mName
					 ,pv_value:var_name
					};	
	var	rtn = comSys.openPopup("Company::MenuSawonList_p01.xfdl", "MenuSawonList_p01", oArgs);
    
		//if(!Base.isEmpty(rtn)) {
		//	div_search.edt_sawon_cd.value = rtn[0];
		//	div_search.edt_sawon_nm.value = rtn[1];
			//nDataset.setColumn(0, nSawonCD, rtn[0]);
			//nDataset.setColumn(0, nSawonNM, rtn[1]);
	 
}