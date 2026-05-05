// /********************************************************************************
//  * Name			: StoreClassEvaluation.xfdl
//  * Title			: 점포등급 사정평가 내역 심사지사
//  * Desc			: 점포등급 사정평가 내역 심사지사
//  * 작성자		: 
//  * 작성일		: 2016.05.30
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
	var sYM = new String(div_search.cp_monthCal00.cal_Month.value);
	sYM = sYM.substring(0,6);
	
	ds_input.clearData();
	ds_input.addRow();
	ds_input.setColumn(0, "EVAL_MONTH", sYM);

	//trace('EVAL_MONTH='+sYM);
	//trace(ds_input.saveXML());
	
	fsp_clear();
	fsp_addSearch("insaorg:ScreenDivisionEvaluation_s", true, false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"		// inDs
		,"ds_list=ds_output"		// outDs
		,""							// args 
		,"fn_afterSearch"
		,true
		,false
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
 function fn_GradeUpdate()
{
	if(comSys.showMsg("평가생성 하시겠습니까?","Q"))
    {
		var sYM = new String(div_search.cp_monthCal00.cal_Month.value);
		sYM = sYM.substring(0,6);
			
		ds_input.clearData();
		ds_input.addRow();

		ds_input.setColumn(0, "EVAL_MONTH", sYM);
		ds_input.setColumn(0, "NO_REGIST", gv_userId);
		
		//trace(ds_input.saveXML());
		
		fsp_clear();
		fsp_addMulti("insaorg:ScreenDivisionEvaluation_b", "", 0, "", "N");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input:U"		// inDs
			,""							// outDs
			,""							// args 
			,"fn_afterGradeUpdate"
			,true
		);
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
	//trace(ds_list.saveXML());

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
	
	
}


/**
 * 저장 콜백
 */
//  function fn_afterSave(ErrorCode, ErrorMsg)
//  {
// 
//  }
 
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
    
    fn_search();
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

/**
 * 선택된 조직 최종값
 */


  
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function fn_excel(obj:Button,  e:ClickEventInfo)
{
   var sGrid;  // 그리드명
   var sSheetName = 'Sheet1'; // 시트명
   var sFileName = '점포등급사정_심사지사'; // 파일명
  
   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
   
      comSys.exportExcel2(Tab00.tabpage1.exGrid00, sFileName, sSheetName); 

   }   
}


