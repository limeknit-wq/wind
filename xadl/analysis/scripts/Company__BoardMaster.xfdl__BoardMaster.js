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
 
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	//밸리데이션 설정
// 	div_detail.edt_cdProgram.valid = "required";
// 	div_detail.edt_nmProgram.valid = "required";
// 	div_detail.cbo_cdProgramGbn.valid = "required";
// 	div_detail.mae_noDisplay.valid = "required";
// 	div_detail.edt_noLevel.valid = "required,max:4";
// 	
	//공통코드 설정
	//var param = [
	//		 {code:"SY00", dsName:"ds_syAuth"}
	//	];
		
	//공통코드 가져오기
	//gfn_comCode(param);
		
    // 사업단 가져오기.
	fn_getDept();
	// 권한콤보셋팅
	fnc_getComboData();	
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
    ds_syAuth.addColumn("CHK","string");
    fn_search();
}
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
function fn_getDept(){
   // 사업단 가져오기..    
	fsp_clear();
	fsp_addSearch("2.mega/account:AccElctrTaxin_orgCombo", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""	// inDs
		, "ds_bonbuCd=ds_out_bonbu"				// outDs
		, ""	// args
		, ""
		, false
		);
}
/**
 * 조회 호출
 */
function fn_search()
{
    if(!comValid.isValid(div_search)) return;
    
	fsp_clear();
	fsp_addSearch("company:BoardMaster_01_s", false);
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
			  "company:BoardMaster_01_i"	// insert
			, "company:BoardMaster_01_u"	// update
			, "company:BoardMaster_01_d" // delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입 //프로시저는 N:normal
		);
		// 서버 호출 
		
		
		fsp_callService(
			""
			,""
			,"ds_input=ds_list:U" 	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}
	
	
    
    
    
    
    
    /*
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		
		if(ds_list.getRowType(ds_list.rowposition) == Dataset.ROWTYPE_INSERT)
		{
		    fsp_addSingle("company:BoardMaster_01_i", "", 0, "");
		}
		else
		{
		    fsp_addSingle("company:BoardMaster_01_u", "", 0, "");
		}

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
	*/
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
function fn_afterSearch(ErrorCode, ErrorMsg) 
{
     sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
     
     fn_setDefault(0);
	//gfn_showMessage("1","04","","KR",[ds_list.rowcount]);	
	
	//comSys.showMsg("I0003","I",[ds_list.rowcount]);
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
       // fn_search();
    }
}



/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
function fn_convertAuth(sVal)
{
    if(Base.isEmpty(sVal)) return "";
    var aAuthList = sVal.split(",");
    var sConvertAuthList = "";
    var sAuthName = "";
    for(var i=0; i<aAuthList.length; i++)
    {
       sAuthName = ds_syAuth.lookup("권한코드",aAuthList[i],"권한명");
       
       if(!Base.isEmpty(sAuthName))
       {
           sConvertAuthList += (Base.isEmpty(sConvertAuthList)) ? sAuthName : ","+sAuthName;
       }
    }
    
    return sConvertAuthList;
    //ds_syAuth
}

function fn_setDefault(nRow)
{
    var aTargetColId = ["VIEWLEVEL","WRITELEVEL","DELETELEVEL","REPLYLEVEL","NOTICEWRITELEVEL"];
    var oTarget = [div_detail.edt_viewAuth,div_detail.edt_writeAuth,div_detail.edt_deleteAuth,div_detail.edt_replyAuth,div_detail.edt_noticeAuth];
    
    var sAuthCodeList = "";
    var sAuthNmList = "";
    for(var i=0; i<aTargetColId.length; i++)
    {
        sCodeList = ds_list.getColumn(nRow,aTargetColId[i]);
        
        sAuthNmList = fn_convertAuth(sCodeList);
        
        oTarget[i].value = sAuthNmList;
    }
    
    
}
// 권한, 조직권한 가져오기.
function fnc_getComboData(){
    
   
    fsp_clear();
	fsp_addSearch("insaorg:AuthChange_01_s", false);  
	// connect the server 
	
	fsp_callService("",""
					,""	// inDs
					,"ds_syAuth=ds_output"	// 권한 콤보  
					,"구분=s1"	// args  
					,"fn_afterOnload" //---- 콜백
					,true);
						
     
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
	var nRowType = ds_list.getRowType(ds_list.rowposition);
	
	if(nRowType == Dataset.ROWTYPE_INSERT ||nRowType == Dataset.ROWTYPE_UPDATE)
	{
	    comSys.showMsg("수정중인 자료가 있습니다.");
	    return;
	}
	//if(!comValid.isValid(div_detail)) return;
	
	var nRow = ds_list.addRow();
	
	ds_list.rowposition = nRow;	
	
	ds_list.setColumn(nRow,"NOTICENUM",3);
	ds_list.setColumn(nRow,"SUBJECTLIMIT",20);
	ds_list.setColumn(nRow,"PAGESIZE",30);
	ds_list.setColumn(nRow,"FILEMAXLIMIT","10485760");
	ds_list.setColumn(nRow,"FILEMAXNUM","5");
}

function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
    if(ds_list.rowcount == 0) return;
    
   // if(ds_list.getRowType(ds_list.rowposition) == Dataset.ROWTYPE_INSERT)
   // {
 	    ds_list.enableevent = false;
 	    ds_list.deleteRow(ds_list.rowposition);
 	    ds_list.enableevent = true;
 	//}
//  	else
//  	{
//  	    comSys.showMsg("행추가로 추가된 행만 삭제할수 있습니다.","w");
//  	}
// 	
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
    var nRowType = ds_list.getRowType(e.oldrow);
	if(nRowType == Dataset.ROWTYPE_INSERT ||nRowType == Dataset.ROWTYPE_UPDATE)
	{
	    comSys.showMsg("수정중인 자료가 있습니다.");
	    return false;
	}
}

function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	fn_setDefault(e.newrow);
	 
}

function div_detail_btn_authPop_onclick(obj:Button,  e:ClickEventInfo)
{

    var sCodeList = "";
    var sTagetColId;
    var oTagetEdit;
    switch(obj.name)
    {
       case "btn_03" : sTagetColId = "VIEWLEVEL"; oTagetEdit = div_detail.edt_viewAuth; break;
       case "btn_04" : sTagetColId = "WRITELEVEL"; oTagetEdit = div_detail.edt_writeAuth; break;
       case "btn_05" : sTagetColId = "DELETELEVEL"; oTagetEdit = div_detail.edt_deleteAuth; break;
       case "btn_06" : sTagetColId = "REPLYLEVEL"; oTagetEdit = div_detail.edt_replyAuth; break;
       case "btn_07" : sTagetColId = "NOTICEWRITELEVEL"; oTagetEdit = div_detail.edt_noticeAuth; break;
    }

    sCodeList = ds_list.getColumn(ds_list.rowposition,sTagetColId);
    trace(sCodeList);
    var oArgs = {pv_authList:sCodeList};
    
    var rtn = comSys.openPopup("Company::BoardMaster_p01.xfdl", "BoardMaster_p01", oArgs);	
    
    if(!Base.isEmpty(rtn))
    {
        ds_list.setColumn(ds_list.rowposition,sTagetColId,rtn[0]);
        oTagetEdit.value = rtn[1];
    }
}

function div_detail_btn_08_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = {pv_sNoEmp:ds_list.getColumn(ds_list.rowposition,"ADMIN_ID"),pv_sNoEmpNm:ds_list.getColumn(ds_list.rowposition,"ADMIN_NM")};    
    var rtn = comSys.openPopup("Company::BoardMaster_p02.xfdl", "BoardMaster_p02", oArgs);	
    
    if(!Base.isEmpty(rtn))
    {
        ds_list.setColumn(ds_list.rowposition,"ADMIN_ID",rtn[0]);
        div_detail.edt_adminAuth.value = rtn[1];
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
	    ds_list.setColumn(nRow,"BOARD_ID","");
	    ds_list.rowposition = nRow;   
}

function div_search_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{  
    var cb01 = comSys.transNullToEmpty(obj.value);
     //trace(cb01);
        ds_list.filterstr = 'DEPTCODE =='+cb01;
    
	 sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}
