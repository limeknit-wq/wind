// /********************************************************************************
//  * Name			: PromotionPayList.xfdl
//  * Title			: 프로모션 지급내역
//  * Desc			: 프로모션 지급내역
//  * 작성자		: S.H.J
//  * 작성일		: 2016.06.28
//  * 변경사항	:  
//  *******************************************************************************/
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
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
    
    //Excel2받기 권한설정
	 if (fv_btnYN_excel =='T'){
	     div_search.Button00.visible = true;
	 }
	 else {
	     div_search.Button00.visible = false;
	 }

}  

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 /**
 * 사용자정보 조회
 */ 
 function fn_search()
{	
	var sDeptCd = fn_ogranLastVal(); 
	var sYYMM 	= div_search.cp_monthCal00.getData();
		
		fsp_clear();
		fsp_addSearch("pay:PromotionPayList_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_list=ds_output"	// outDs
			,"업적년월="+sYYMM+" 점포코드="+sDeptCd// args 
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
function fn_afterSearch(ErrorCode, ErrorMsg) 
{	
   sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
  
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

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrid00;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}
