// /********************************************************************************
//  * Name			: FPInComeCalcPgmValidation.xfdl
//  * Title			: FP수수료 산출(본사) - 검증
//  * Desc			: FP수수료 산출(본사) - 검증
//  * 작성자		: 
//  * 작성일		: 2016.07.28
//  * 변경사항	:  
//  *******************************************************************************/

/**

**/


/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sDate;
var fv_deptLevel = 3;
var gv_IsGridCheckAll = 0; // 그리드 전체 체크
  
// 로그인 사원정보 가져오기
//var fv_CD_DEPT =    comSys.getUserInfo('CD_DEPT');
//var fv_NM_DEPT =    comSys.getUserInfo('NM_DEPT');
//var fv_NO_EMP  =    comSys.getUserInfo('NO_EMP');
//var fv_NM_KORNAME = comSys.getUserInfo("NM_KORNAME");
//var fv_CD_AUTHORITY = comSys.getUserInfo("CD_AUTHORITY");

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);

	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	
	//밸리데이션 설정
	//exGrid_list.valid = "DELEGATEMPNO|required^DELEGATEMPNM|required";
    
	//공통코드 설정
	var param = [
	
	          {code:"IS01", dsName:"ds_IS01", targetObj:Div00.exGrid00, bindcolumn:"ISRCORPCD", edit: "false"} //
	         ,{code:"IS01", dsName:"ds_cdGbn", selecttype:"A", targetObj:div_search.Combo00} // 보험사...
 	         ,{code:"IS71", dsName:"ds_IS71",  targetObj:Div00.exGrid00, bindcolumn:"ACCITEMCODE", edit: "false"} // 
 	         ,{code:"IS73", dsName:"ds_IS73", targetObj:Div00.exGrid00, bindcolumn:"LONGSHORT_GB", edit: "false"}
 	         ,{code:"IS74", dsName:"ds_IS74", targetObj:Div00.exGrid00, bindcolumn:"CONTRACT_GB", edit: "false"} // 

			];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	ds_cdGbn.filter("STR_RELATION2 == 'L'");	
	ds_cdGbn.updateSortGroup("S:+NO_SORT");
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
		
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
 * 조회
 */
function fn_search()
{ 
	//var sDeptCd = fn_ogranLastVal(); 
	var sYYMM 	= div_search.cp_monthCal00.getData();
	var sNO_EMP = div_search.Edit01.value;
	var sCONTACTNO = div_search.Edit00.value;
	var sISRCORPCD = div_search.Combo00.value;
	var sPAIDTIMEs = div_search.edt_Time_s.value;
	var sPAIDTIMEe = div_search.edt_Time_e.value;
	var sSType = div_search.Radio01.value;
	var sDeptCd   = fn_ogranLastVal(); 
	if (Base.isEmpty(sDeptCd)) sDeptCd = '';
		
	if (new String(sNO_EMP).valueOf() == "undefined") sNO_EMP = '';
	if (new String(sCONTACTNO).valueOf() == "undefined") sCONTACTNO = '';
	if (new String(sISRCORPCD).valueOf() == "undefined") sISRCORPCD = '';
	
	
	//trace(sDeptCd + '  ' + sYYMM);
	ds_input.setColumn(0, "업적년월", sYYMM);
	ds_input.setColumn(0, "사원코드", sNO_EMP);
	ds_input.setColumn(0, "점포코드", sDeptCd);
	ds_input.setColumn(0, "증권번호", sCONTACTNO);
	ds_input.setColumn(0, "보험사코드", sISRCORPCD);
	ds_input.setColumn(0, "회차s", sPAIDTIMEs);
	ds_input.setColumn(0, "회차e", sPAIDTIMEe);
	ds_input.setColumn(0, "조회구분", sSType);
	
	//trace(ds_input.saveXML());
		
				
		fsp_clear();
		fsp_addSearch("pay:FPInComeCalcPgm_valid1", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_tams=ds_output1"	// outDs
			,""						// args 
			,"fn_afterSearch"
			,true
			);
}



 /**
 * 출력
 */

function fn_print()
{
	this. print(false);
}


/**
 * 저장 호출
 */
function fn_save()
{
	
}

/**
 * 평가 업데이트
 */

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{	 
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("ErrorMsg="+ErrorMsg);
    }
    
	if (ds_tams.getRowCount() == 0)
	{
		comSys.showMsg("I0011","I",["결과"]);
		return;
	}
	
	Div00.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tams);
	//trace(ds_list.saveXML());
	//trace(ds_list01.saveXML());
}


/**
 * 저장 콜백
 */
 function fn_afterSave(ErrorCode, ErrorMsg)
 {
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]);   
        trace("ErrorMsg="+ErrorMsg);
    }
    else
    {
		comSys.showMsg("I0004","I",["저장"]);
    }
 }
 
/**
 * 평가생성  콜백
 */
function fn_afterGradeUpdate(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["평가생성"]);   
        trace("평가생성 ErrorMsg="+ErrorMsg);
    }
    else
    {
		comSys.showMsg("I0004","I",["평가생성"]);
    }
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

/**
 * 선택된 조직 최종값
 */
 function fn_ogranLastVal()
{
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      sDeptCd = '';  /// 회사전체...0000000001
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 
 
 function fn_onkeydown(obj:Form, e:KeyEventInfo)
{
	if (e.keycode == '120'){		//F9
	      fn_save();
	   }
}

  
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function fn_excel(obj:Button,  e:ClickEventInfo)
{
   var sGrid;  // 그리드명
   var sSheetName = 'Sheet1'; // 시트명
   var sFileName = 'FP수수료검증'; // 파일명
  
   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
   
      comSys.exportExcel2(Div00.exGrid00, sFileName, sSheetName); 

   }   
}


function Tab00_tabpage1_exGrid00_onhscroll(obj:Grid, e:ScrollEventInfo)
{
		Div00.exGrid01.hscrollbar.pos = Div00.exGrid00.hscrollbar.pos;
}


function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	
	var rdoVal = obj.value;
	
	if ( rdoVal == 'C')
	{
		div_search.Combo00.enable = false;
		ds_cdGbn.filter("CD_CODE==''"); 
		div_search.Combo00.index = 0;
	}
	else
	{
		div_search.Combo00.enable = true;
		ds_cdGbn.filter("STR_RELATION2 == '"+rdoVal+"'" ); 
		//st_STitle.text = "FP수수료 검증 - 보험사: " + div_search.Combo00.value;
	}
}