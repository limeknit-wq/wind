// /********************************************************************************
//  * Name			: BranchHaveOfficeMachineReport.xfdl
//  * Title			: 전산기기 보유 내역
//  * Desc			: 전산기기 보유 내역
//  * 작성자		: 
//  * 작성일		: 2016.05.31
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
//var fv_deptCode  = '0000000001'; // 회사전체..코드
  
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
	var param = [
	
	          {code:"IS21", dsName:"ds_IS133", selecttype:"B",targetObj:exGrid00, bindcolumn:"점포구분", edit: "false"} // 점포구분 	         
	         ,{code:"IS65", dsName:"ds_IS65",  targetObj:exGrid00, bindcolumn:"지사등급", edit: "false"} // 점포평가기준
	         //,{code:"IS01" ,dsName:"ds_IS01",    selecttype:"S",targetObj:div_search.cbo_cdType,bindcolumn:"보험사코드",edit:"false"}  
	        // ,{code:"IS26", dsName:"ds_IS26", targetObj:exGrid00, bindcolumn:"YN_CLOSE", edit: "false"} // 마감여부

		];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	fn_searchISR();
	
	ds_list.keystring = "G:NM_REGION,NM_DIVISION,NM_BRANCH,NM_ISRCORP";		//,S:M01_MANAGE
	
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
	if (Base.isEmpty(sDeptCd)) sDeptCd = ''; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	
	var sISR = div_search.cbo_cdType.value;
	

	if (new String(sISR).valueOf() == "undefined") sISR = '';
	
	ds_input.setColumn(0, "점포코드", sDeptCd);
	ds_input.setColumn(0, "보험사코드", sISR);

	
	//trace('점포코드='+sDeptCd+' 보험사코드='+sISR);

	
	fsp_clear();
	fsp_addSearch("insaorg:BranchHaveOfficeMachineReport_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"    // inDs
		,"ds_list=ds_output"	// outDs
		,""	// args 
		,"fn_afterSearch"
		,true
		);
}

/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	  
		//마감상태체크
	fn_CloseCheck("btn_01");

}


/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{	
	//마감상태체크
	fn_CloseCheck("btn_02");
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

/**
 * 원수사
 */
function fn_searchISR()
{
	fsp_clear();
	fsp_addSearch("insaorg:BranchHaveOfficeMachineMgt_ref", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""    // inDs
		,"ds_isr=ds_output"	// outDs
		,""	// args 
		,"fn_afterSearchISR"
		,true
		);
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
}

/**
 * 저장 콜백
 */

function fn_afterSearchISR(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("ErrorMsg="+ErrorMsg);
    }
    
    var nRow = ds_isr.addRow();
    ds_isr.setColumn(nRow, 'CD_CODE', '');
    ds_isr.setColumn(nRow, 'NM_CODE', '-전체-');
    
    for (var i = ds_isr.getRowCount(); i > 0; i--) {
		 ds_isr.exchangeRow(i, i-1);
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

  
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function fn_excel(obj:Button,  e:ClickEventInfo)
{
   var sGrid;  // 그리드명
   var sSheetName = 'Sheet1'; // 시트명
   var sFileName = '점포현황'; // 파일명
  
   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, sFileName,sSheetName);   
   }   
}


function div_search_onkeydown(obj:Combo, e:KeyEventInfo)
{
	if (e.keycode == '13'){
	      fn_search();
	   }
}

function div_search_onkeydown1(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode == '13'){
	      fn_search();
	   }
}

function div_search_cp_quarterCal00_onclick(obj:cp_quarterCal,  e:ClickEventInfo)
{
	
}
