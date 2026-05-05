// /********************************************************************************
//  * Name			: BuildingRentView.xfdl
//  * Title			: 점포임차현황
//  * Desc			: 점포임차현황
//  * 작성자		: 
//  * 작성일		: 2016.05.20
//  * 변경사항	:  
//  *******************************************************************************/


/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 var fv_deptLevel = 4;
 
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
	//grd_list.valid = "RCV_DATE|required^DOC_CONTENT|required";
	
    div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
   
   //공통코드 설정
	var param = [
 	        { code:"IS01", dsName:"ds_cdGbn",  selecttype:"A",targetObj:div_search.cbo_Insure
 	        //, code:"IS01", dsName:"ds_cdGbn_list",  selecttype:"B",targetObj:div_search.cbo_Insure
 	         } // 보험사
 	      
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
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
 
 //조회
function fn_search()
{
 	var sDeptCd   = fn_ogranLastVal(); 
	//if (Base.isEmpty(sDeptCd)) sDeptCd = '';
	
	//trace(sDeptCd);
		
	var sInsure = div_search.cbo_Insure.value;
		
	if(sInsure == '- 전체 -') sInsure = '';
	
	var sIssueMonth = new String(div_search.cp_monthCal00.cal_Month.value);
	sIssueMonth = sIssueMonth.substring(0,6);
	
	if (new String(sInsure).valueOf() == "undefined") sInsure = '';
	//if (new String(sDeptCd).valueOf() == "undefined") sDeptCd = '';
		
	//ds_input.addRow();
	ds_input.setColumn(0, "점포코드", sDeptCd);
	ds_input.setColumn(0, "보험사코드", sInsure);
	ds_input.setColumn(0, "업적년월", sIssueMonth);
	
	//trace('점포코드='+sDeptCd+' 보험사코드='+sInsure+' 업적년월='+sIssueMonth);
	//trace(ds_input.saveXML());
	
	fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_lease_view", true);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"    // inDs
		,"ds_leaseview=ds_output"	// outDs
		,"점포코드="+sDeptCd+" 보험사코드="+sInsure	// args 
		,"fn_afterSearch"
		,false
		);   	 
}



/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
 
   var sGrid;  // 그리드명
   var sSheetName = 'Sheet1'; // 시트명
   var sFileName = '점포임차현황'; // 파일명
  
   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, sFileName,sSheetName);   
   }

}

 /**
 * 출력
 */

function fn_print()
{
	this. print(false);
}
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{
	//trace(ds_leaseview.saveXML());
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("Search ErrorMsg="+ErrorMsg);
    }
    
    if(div_search.Radio00.index == 0) ds_leaseview.filterstr="ROW_LEVEL=='1'";
	if(div_search.Radio00.index == 1) ds_leaseview.filterstr="ROW_LEVEL=='2' || ROW_LEVEL=='1'";
	if(div_search.Radio00.index == 2) ds_leaseview.filterstr="ROW_LEVEL=='3' || ROW_LEVEL=='2' || ROW_LEVEL=='1'";
	if(div_search.Radio00.index == 3) ds_leaseview.filterstr="ROW_LEVEL=='4' || ROW_LEVEL=='3' || ROW_LEVEL=='2' || ROW_LEVEL=='1'";  
	if(div_search.Radio00.index == 4) ds_leaseview.filterstr="ROW_LEVEL=='5' || ROW_LEVEL=='4' || ROW_LEVEL=='3' || ROW_LEVEL=='2' || ROW_LEVEL=='1'";
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_leaseview);      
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
      sDeptCd = '0000000001';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 
 
 
 
 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if(obj.index == 0) ds_leaseview.filterstr="ROW_LEVEL=='1'";
	if(obj.index == 1) ds_leaseview.filterstr="ROW_LEVEL=='2' || ROW_LEVEL=='1'";
	if(obj.index == 2) ds_leaseview.filterstr="ROW_LEVEL=='3' || ROW_LEVEL=='2' || ROW_LEVEL=='1'";
	if(obj.index == 3) ds_leaseview.filterstr="ROW_LEVEL=='4' || ROW_LEVEL=='3' || ROW_LEVEL=='2' || ROW_LEVEL=='1'";  
	if(obj.index == 4) ds_leaseview.filterstr="ROW_LEVEL=='5' || ROW_LEVEL=='4' || ROW_LEVEL=='3' || ROW_LEVEL=='2' || ROW_LEVEL=='1'";
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_leaseview);
    
}
