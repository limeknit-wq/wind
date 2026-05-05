/********************************************************************************
 * Name			: ShareStatusF.xfdl
 * Title		: 쉐어 현황
 * Desc			: 쉐어 현황
 * 작성자		: 
 * 작성일		: 2018.11.26
 * 변경사항	:
 * 수정자 		: 김진영
	
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs";

var fv_sCdDept = "";
var fv_deptLevel = 1;  // 조직갯수...
var fv_deptCode  = '0000000000'; // 회사전체..코드

  // 로그인한 사용자 관련 정보 가져오기
var gv_level_code	= gv_orgAuthCode; //권한
var gv_EmpCode		= gv_userId; //사원코드
var gv_EmpName		= gv_userName; //사원명
var gv_bonbu_code	= gv_DeptCode //점포코드(?)

// 로그인 사원정보 가져오기
// var fv_CD_DEPT =   ds_gds_UserInfo.getColumn(0, "지점코드"); 
// var fv_NM_DEPT =   ds_gds_UserInfo.getColumn(0, "지점명");
// var fv_CD_JISA =   ds_gds_UserInfo.getColumn(0, "지사코드");

var fv_NO_EMP      = gv_EmpCode;
var fv_NM_KORNAME  = gv_EmpName;

var fv_OrgAuthCode = gv_level_code;

var fv_key = ''; //gv_key;
 


// 승인권한
var sRight; 

var fv_Edit="F";
var fv_YN = "F"; //확인여부
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/

/**
 * 화면 온로드 이벤트
 */

function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	fsp_init();
//	ds_gds_UserInfo.copyData(gds_UserInfo);
    // 조직(지점) 불러오기
//	gf_fnc_getDivOrg(div_search);
    //gf_fnc_getOrg();
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
* 쉐어현황조회
**/
function fn_search(){
	ds_list.clearData();
	ds_input.clearData();
	
	var sDeptCode = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sDeptCode == "") sDeptCode = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
		
	var sSawonCd = gv_EmpCode;
	var nRow = ds_input.addRow();
	
	ds_input.setColumn(nRow,"점포코드",sDeptCode);
	ds_input.setColumn(nRow, "사원코드", sSawonCd);
	
	fsp_clear();
	fsp_addSearch("10.metlife/contract:ShareStatusF_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""// args 
		,"fn_afterSearch"
		,true
		);
	
}


  
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
function fn_afterSearch() {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	ds_list.rowposition = -1;
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
 * 선택된 조직 최종값
 */
  //조직코드
function fn_ogranLastVal(){
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      sDeptCd = gv_DeptCode;  /// 회사전체..
   }
   return sDeptCd;
}


// function fn_excel_down(jeName,gridNam){
// 	//ExportItem 삭제 방법1
// 	var nCnt = ExportObject00.clear();
// 
// 	ExportObject00.exporttype = ExportTypes.EXCEL;
// 	
// 	var sheetName = jeName;
// 	//var sheetName = "테스트";
// 	
// 	var fileName = jeName+".xlsx";
// 	
// 	ExportObject00.activepagename = sheetName;	
// 	ExportObject00.exportfilename = fileName;
// 	
// 	ExportObject00.exportopenmode = "overwrite";
// 	var ret = ExportObject00.addExportItem(ExportItemTypes.GRID,  gridNam, sheetName+"!A1" );
// 	ExportObject00.exporteventtype = "itemrecord";
// 	ExportObject00.exportuitype = "exportprogress";
// 	ExportObject00.exportmessageprocess = "%d 항목을 출력중입니다. %d/%d";
// 
// 	ExportObject00.export();
// }
 /*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/


//엑셀 다운
function fn_excel(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(' ' + "엑셀Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(ex_Grid00, "", "쉐어(공유)현황", false);   
	}
}
// function btn_dwnExcel_onclick(obj:Button,  e:ClickEventInfo)
// {
// 	fn_excel_down("쉐어(공유)현황",div_main.Grid00);
// }
