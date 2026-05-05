/********************************************************************************
 * Name			: ContractFluctuateBonsaReport.xfdl
 * Title		: 점포별 년간 업적 현황 (본사&접수)
 * Desc			: 점포별 년간 업적 현황 (본사&접수)
 * 작성자		: S.H.J
 * 작성일		: 2016.11.08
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
	 
}  
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
/**
 * 조회
 */
function fn_search()
{
 
	var sDeptCd = fn_ogranLastVal();
	var sYYYY = div_search.cp_yearCal00.getData();
	
	ds_input_CFB.setColumn(0,"점포코드",sDeptCd);
	ds_input_CFB.setColumn(0,"업적년도",sYYYY);
	ds_input_CFB.setColumn(0,"gbn",pv_menuId);
	 
	fsp_clear();
	//fsp_addMulti("statics:ContractFluctuateBonsaReport_s", "", 0, "", "N");
	fsp_addSearch("statics:ContractFluctuateBonsaReport_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input_CFB=ds_input_CFB"	// inDs
		,"ds_list=ds_output_CFB"	// outDs
		,""// args 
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
 * 엑셀 다운로드 호출
 */
function fn_excel() {


if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, "","Sheet1",false);   
   }

}
 

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg, TrId)
{
     var sRdo = div_search.Radio00.value;
	
	div_search_Radio00_onitemchanged(sRdo);
  
}
 
 
/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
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
      sDeptCd = '0000000001';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
   
 } 



function fn_Batch()
{
 
    
	var sYYYY = div_search.cp_yearCal00.getData();
	
	//저장하시겠습니까 질의
    if(comSys.showMsg("'"+sYYYY+"' 해당년도의 자료가 존재하면 기 등록자료를 삭제하고 생성합니다.\n\n생성하시겠습니까?","Q"))
    {
		fsp_clear();
		fsp_addSingle("statics:ContractFluctuateBonsaReport_batch", "", 0, "", "B");
		
		// 서버 호출 
		fsp_callService(
			 ""
			,""
			,""	// inDs
			,""	// outDs
			,"BASE_YEAR="+sYYYY+" gbn="+pv_menuId// args 
			,"fn_afterSave"
			,false
		);
	}
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 조회기준 
 */
 
function div_search_Radio00_onitemchanged(sRdo)
{
	var sRdo = div_search.Radio00.value;
	
	if(sRdo=='3'){ //열기	   
	    ds_list.filter("");
	} 
	else if (sRdo=='2') {	   
	   ds_list.filter("레벨 < 3");	   
	}
	else {	   
	   ds_list.filter("레벨 < 2");	   
	}
	
    sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}
 