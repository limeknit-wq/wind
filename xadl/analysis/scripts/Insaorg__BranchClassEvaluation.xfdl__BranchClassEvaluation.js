// /********************************************************************************
//  * Name			: StoreClassEvaluation.xfdl
//  * Title			: 점포등급 사정평가 내역 (지점단위)
//  * Desc			: 점포등급 사정평가 내역 (지점단위)
//  * 작성자		: 
//  * 작성일		: 2016.05.27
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

	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	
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
	var sDeptCd   = fn_ogranLastVal(); 
	if (Base.isEmpty(sDeptCd)) sDeptCd = '';
	
	
	var sYear 	= div_search.cp_quarterCal00.cal_FromDay.getYear();
	var sQuart  = div_search.cp_quarterCal00.msk_quarter.value;
	var sTabIdx = Tab00.tabindex;
	
	ds_input.clearData();
	ds_input.addRow();
	ds_input.setColumn(0, "점포코드", sDeptCd);
	ds_input.setColumn(0, "평가년도", sYear);
	ds_input.setColumn(0, "분기", sQuart);
	ds_input.setColumn(0, "탭", sTabIdx);
	
	//trace('점포코드='+sDeptCd+' 평가년도='+sYear+' 분기='+sQuart+' 탭='+sTabIdx);
	//trace(ds_input.saveXML());
	
	if (sTabIdx == '0')
	{

		fsp_clear();
		fsp_addSearch("insaorg:BranchClassEvaluation_s1", false);
		fsp_addSearch("insaorg:BranchClassEvaluation_s2", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"		// inDs
			,"ds_list=ds_output"		// outDs
			+" ds_list01=ds_output01 "	//  
			,""							// args 
			,"fn_afterSearch"
			,true
			);
	}
	else if (sTabIdx == '1')
	{
		
		fsp_clear();
		fsp_addSearch("insaorg:BranchClassEvaluation_s1", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"		// inDs
			,"ds_listYear=ds_output"	// outDs
			,""							// args 
			,"fn_afterSearchYear"
			,true
			);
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
	
	if(!comSys.isDsUpdateChk(ds_list))
	{
		comSys.showMsg("I0010","I");        
        return;
    }
    
	if(comSys.showMsg("C0001","Q"))
	{		

		fsp_clear();
		fsp_addSave(
			  ""   									// insert
			, "insaorg:BranchClassEvaluation_u"	    // update
			, "insaorg:BranchClassEvaluation_d" 	// delete
			, ""									// flag column 명
			, ""									// key sql id
			, 0										// key 증가 값
			, "" 
			, 0 
			, "N"									// 실행타입 //프로시저는 N:normal
		);
		// 서버 호출 		
		fsp_callService(
			""
			,""
			,"ds_input=ds_list:U"					// inDs
			,""										// outDs
			,"MOD=U NO_REGIST="+gv_userId			// args 
			,"fn_afterSave"
			,false
		);
	}
}

/**
 * 평가 업데이트
 */
 function fn_GradeUpdate()
{
	if(comSys.showMsg("평가생성 하시겠습니까?","Q"))
    {
		var sYear 	= div_search.cp_quarterCal00.cal_FromDay.getYear();
		var sQuart  = div_search.cp_quarterCal00.msk_quarter.value;
		var recStat1 = div_search.Combo00.value;
		var recStat2 = div_search.Combo01.value;
		var recStat3 = div_search.Combo02.value;
			
			
		ds_input.clearData();
		ds_input.addRow();

		ds_input.setColumn(0, "평가년도", sYear);
		ds_input.setColumn(0, "분기", sQuart);
		ds_input.setColumn(0, "RECEIVE_STS1", recStat1);
		ds_input.setColumn(0, "RECEIVE_STS2", recStat2);
		ds_input.setColumn(0, "RECEIVE_STS3", recStat3);
		ds_input.setColumn(0, "NO_REGIST", gv_userId);
		
		//trace(ds_input.saveXML());
		
				
		fsp_clear();
		fsp_addMulti("insaorg:BranchClassEvaluation_b", "", 0, "", "N");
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
	else
	{
		for(var i=0; i<18; i += 3)
		{
			Tab00.tabpage1.exGrid00.setCellProperty( "Head", 31 + i, "text", (iQuart + (iQuart-1)*2) + "월");
			Tab00.tabpage1.exGrid00.setCellProperty( "Head", 31 + i + 1, "text", (iQuart + (iQuart-1)*2) + 1 + "월");
			Tab00.tabpage1.exGrid00.setCellProperty( "Head", 31 + i + 2, "text", (iQuart + (iQuart-1)*2) + 2 + "월");
			
			Tab00.tabpage1.exGrid01.setCellProperty( "Head", 31 + i, "text", (iQuart + (iQuart-1)*2) + "월");
			Tab00.tabpage1.exGrid01.setCellProperty( "Head", 31 + i + 1, "text", (iQuart + (iQuart-1)*2) + 1 + "월");
			Tab00.tabpage1.exGrid01.setCellProperty( "Head", 31 + i + 2, "text", (iQuart + (iQuart-1)*2) + 2 + "월");
		}
		Tab00.tabpage1.exGrid00.setCellProperty( "Head", 50, "text", (iQuart + (iQuart-1)*2) + "월");
		Tab00.tabpage1.exGrid00.setCellProperty( "Head", 51, "text", (iQuart + (iQuart-1)*2) + 1 + "월");
		Tab00.tabpage1.exGrid00.setCellProperty( "Head", 52, "text", (iQuart + (iQuart-1)*2) + 2 + "월");
							
		Tab00.tabpage1.exGrid01.setCellProperty( "Head", 50, "text", (iQuart + (iQuart-1)*2) + "월");
		Tab00.tabpage1.exGrid01.setCellProperty( "Head", 51, "text", (iQuart + (iQuart-1)*2) + 1 + "월");
		Tab00.tabpage1.exGrid01.setCellProperty( "Head", 52, "text", (iQuart + (iQuart-1)*2) + 2 + "월");	
	}
	
	//trace(ds_list.saveXML());
	//trace(ds_list01.saveXML());
}

function fn_afterSearchYear(ErrorCode, ErrorMsg)
{	 
	
	var sYear 	= div_search.cp_quarterCal00.cal_FromDay.getYear();
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("ErrorMsg="+ErrorMsg);
    }
    
    if (ds_listYear.getRowCount() == 0)
	{
		comSys.showMsg("I0011","I",["결과"]);
		return;
	}
	else
	{
		Tab00.tabpage2.exGrid00.setCellProperty( "Head", 7, "text", "분기별 점포등급("+sYear+"년)");
		Tab00.tabpage2.exGrid00.setCellProperty( "Head", 8, "text", "재적 분기별 평균("+sYear+"년)");
		Tab00.tabpage2.exGrid00.setCellProperty( "Head", 9, "text", "유실적 분기별 평균("+sYear+"년)");
		Tab00.tabpage2.exGrid00.setCellProperty( "Head", 10, "text", "월납P 분기별 평균("+sYear+"년)");
		Tab00.tabpage2.exGrid00.setCellProperty( "Head", 11, "text", "총수수료 분기별 평균("+sYear+"년)");
		Tab00.tabpage2.exGrid00.setCellProperty( "Head", 12, "text", "13회차 유지율 분기별 평균("+sYear+"년)");
	}
	
	//trace(ds_listYear.saveXML());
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
   var sFileName = '점포등급사정평가내역'; // 파일명
  
   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
   
      comSys.exportExcel2(Tab00.tabpage1.exGrid00, sFileName, sSheetName); 

   }   
}


function Tab00_tabpage1_exGrid00_onhscroll(obj:Grid, e:ScrollEventInfo)
{
		Tab00.tabpage1.exGrid01.hscrollbar.pos = Tab00.tabpage1.exGrid00.hscrollbar.pos;
}


function div_search_btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	var sQuart  = div_search.cp_quarterCal00.msk_quarter.value;
	
	switch (sQuart) 
	{
		case "1":				
			div_search.Static00.text = "1월:정산 2월:정산 3월:정산";
			break;
		case "2":				
			div_search.Static00.text = "4월:정산 5월:정산 6월:정산";
			break;
		case "3":				
			div_search.Static00.text = "7월:정산 8월:정산 9월:정산";
			break;
		case "4":				
			div_search.Static00.text = "10월:정산 11월:정산 12월:정산";
			break;
	}
}

//값이 있으면 날짜형식, 없으면 기본
function gf_IsEmpty(inVal) 
{ 
	switch (inVal) 
	{
		case "1":				
			return "1월 :";
			break;
		case "2":				
			return "4월 :";
			break;
		case "3":				
			return "7월 :";
			break;
		case "4":				
			return "10월 :";
			break;
	}
}

function gf_IsEmpty1(inVal) 
{ 
	switch (inVal) 
	{
		case "1":				
			return "2월 :";
			break;
		case "2":				
			return "5월 :";
			break;
		case "3":				
			return "8월 :";
			break;
		case "4":				
			return "11월 :";
			break;
	}
}

function gf_IsEmpty2(inVal) 
{ 
	switch (inVal) 
	{
		case "1":				
			return "3월 :";
			break;
		case "2":				
			return "6월 :";
			break;
		case "3":				
			return "9월 :";
			break;
		case "4":				
			return "12월 :";
			break;
	}
}

