// /********************************************************************************
//  * Name			: FSSOffSiteSurveillancePlannerReport.xfdl
//  * Title			: 상시감시지표 설계사
//  * Desc			: 상시감시지표 설계사
//  * 작성자		: 
//  * 작성일		: 2016.08.19
//  * 변경사항	:  
//  *******************************************************************************/


/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sDate;
var fv_deptLevel = 3;
  
// 로그인 사원정보 가져오기
var fv_CD_DEPT =    comSys.getUserInfo('CD_DEPT');
var fv_NM_DEPT =    comSys.getUserInfo('NM_DEPT');
var fv_NO_EMP  =    comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME = comSys.getUserInfo("NM_KORNAME");
var fv_CD_AUTHORITY = comSys.getUserInfo("CD_AUTHORITY");

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);

	
	//div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	
	//밸리데이션 설정
	//exGrid_list.valid = "DELEGATEMPNO|required^DELEGATEMPNM|required";
    
	//공통코드 설정
// 	var param = [
// 	
// 	          {code:"IS21", dsName:"ds_IS133", selecttype:"B",targetObj:exGrid00, bindcolumn:"점포구분", edit: "false"} // 점포구분 	         
// 	         ,{code:"IS65", dsName:"ds_IS65",  targetObj:exGrid00, bindcolumn:"지사등급", edit: "false"} // 점포평가기준
// 	         ,{code:"IS48", dsName:"ds_IS48", selecttype:"A",targetObj:div_search.cbo_cdZone}
	        // ,{code:"IS26", dsName:"ds_IS26", targetObj:exGrid00, bindcolumn:"YN_CLOSE", edit: "false"} // 마감여부

//			];
		
	//공통코드 가져오기
//	gfn_comCode(param);	
	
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
	var sQuart  = div_search.cp_quarterCal00.msk_quarter.value;
	var iQuart = parseInt(sQuart);
	
	Tab00.tabpage1.exGrid00.setCellProperty( "Head", 20, "text", (iQuart + (iQuart-1)*2) + "월");
	Tab00.tabpage1.exGrid00.setCellProperty( "Head", 21, "text", (iQuart + (iQuart-1)*2) + 1 + "월");
	Tab00.tabpage1.exGrid00.setCellProperty( "Head", 22, "text", (iQuart + (iQuart-1)*2) + 2 + "월");
	
	Tab00.tabpage1.exGrid00.setCellProperty( "Head", 24, "text", (iQuart + (iQuart-1)*2) + "월");
	Tab00.tabpage1.exGrid00.setCellProperty( "Head", 25, "text", (iQuart + (iQuart-1)*2) + 1 + "월");
	Tab00.tabpage1.exGrid00.setCellProperty( "Head", 26, "text", (iQuart + (iQuart-1)*2) + 2 + "월");
	
	if ((iQuart + (iQuart-1)*2) - 1 == 0){
		Tab00.tabpage1.exGrid00.setCellProperty( "Head", 28, "text", "12월");
	}
	else{
		Tab00.tabpage1.exGrid00.setCellProperty( "Head", 28, "text", (iQuart + (iQuart-1)*2) - 1 + "월");
	}
	Tab00.tabpage1.exGrid00.setCellProperty( "Head", 29, "text", (iQuart + (iQuart-1)*2) + "월");
	Tab00.tabpage1.exGrid00.setCellProperty( "Head", 30, "text", (iQuart + (iQuart-1)*2) + 1 + "월");
	
	Tab00.tabpage1.exGrid00.setCellProperty( "Head", 32, "text", (iQuart + (iQuart-1)*2) + "월");
	Tab00.tabpage1.exGrid00.setCellProperty( "Head", 33, "text", (iQuart + (iQuart-1)*2) + 1 + "월");
	Tab00.tabpage1.exGrid00.setCellProperty( "Head", 34, "text", (iQuart + (iQuart-1)*2) + 2 + "월");
	
	Tab00.tabpage1.exGrid00.setCellProperty( "Head", 36, "text", "전년 " + (iQuart + (iQuart-1)*2) + "월");
	Tab00.tabpage1.exGrid00.setCellProperty( "Head", 37, "text", "전년 " + (iQuart + (iQuart-1)*2) + 1 + "월");
	Tab00.tabpage1.exGrid00.setCellProperty( "Head", 38, "text", "전년 " + (iQuart + (iQuart-1)*2) + 2 + "월");
	
	Tab00.tabpage1.exGrid00.setCellProperty( "Head", 40, "text", (iQuart + (iQuart-1)*2) + "월");
	Tab00.tabpage1.exGrid00.setCellProperty( "Head", 41, "text", (iQuart + (iQuart-1)*2) + 1 + "월");
	Tab00.tabpage1.exGrid00.setCellProperty( "Head", 42, "text", (iQuart + (iQuart-1)*2) + 2 + "월");
 	
	
	//var sDeptCd   = fn_ogranLastVal(); 
	//if (Base.isEmpty(sDeptCd)) sDeptCd = '';
	
	var sYear 	= div_search.cp_quarterCal00.cal_FromDay.getYear();
	var sTabIdx = Tab00.tabindex+1;
	
	ds_input1.clearData();
	ds_input1.addRow();
	ds_input1.setColumn(0, "년도", sYear);
	ds_input1.setColumn(0, "분기", sQuart);
	ds_input1.setColumn(0, "탭", sTabIdx);
	
	//trace(ds_input1.saveXML());
	
	if (sTabIdx == '1')
	{

		fsp_clear();
		fsp_addSearch("company:FSSOffSiteSurveillancePlannerReport_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input1"		// inDs
			,"ds_list=ds_output"		// outDs
			,""							// args 
			,"fn_afterSearch"
			,true
			);
	}
	else if (sTabIdx == '2')
	{
		
	}
		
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
 * 자료생성
 */
 function fn_Generate()
{
	//질의
    if(comSys.showMsg("분기별 자료를 생성 하시겠습니까?","Q"))
    {
		var sYear 	= div_search.cp_quarterCal00.cal_FromDay.getYear();
		var sQuart  = div_search.cp_quarterCal00.msk_quarter.value;
			
		ds_input.clearData();
		ds_input.addRow();

		ds_input.setColumn(0, "평가년도", sYear);
		ds_input.setColumn(0, "분기", sQuart);
		ds_input.setColumn(0, "등록사원코드", gv_userId);
		
		//trace(ds_input.saveXML());
				
		fsp_clear();
		fsp_addMulti("company:FSSOffSiteSurveillancePlannerReport_batch", "", 0, "", "B");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input:U"		// inDs
			,""							// outDs
			,""							// args 
			,"fn_afterGenerate"
			,false
			,false
			,false
			,""
		)
	}
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{	 
	var sYear 	= div_search.cp_quarterCal00.cal_FromDay.getYear();
	var sQuart  = div_search.cp_quarterCal00.msk_quarter.value;
	var iQuart = parseInt(sQuart);
	var sTabIdx = Tab00.tabindex;
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("ErrorMsg="+ErrorMsg);
    }
    
	if (ds_list.getRowCount() == 0)
	{
		comSys.showMsg("I0011","I",["결과"]);
		return;
	}
	
	//trace(ds_list.saveXML());
	//trace(ds_list01.saveXML());
}


/**
 * 저장 콜백
 */
 function fn_afterSave(ErrorCode, ErrorMsg)
 {

 }
 
/**
 * 자료생성  콜백
 */
function fn_afterGenerate(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["자료생성"]);   
        trace("자료생성 ErrorMsg="+ErrorMsg);
    }
    else
    {
		comSys.showMsg("자료 생성 완료","");
		
		fn_search();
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
      //sDeptCd = '0000000001';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 
 
 function fn_onkeydown(obj:Form, e:KeyEventInfo)
{
	if (e.keycode == '120'){		//F9

	   }
}

  
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function fn_excel(obj:Button,  e:ClickEventInfo)
{
   var sGrid;  // 그리드명
   var sSheetName = 'Sheet1'; // 시트명
   var sFileName = '상시감시지표_설계사'; // 파일명
  
   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
   
      comSys.exportExcel2(Tab00.tabpage1.exGrid00, sFileName, sSheetName); 

   }   
}
