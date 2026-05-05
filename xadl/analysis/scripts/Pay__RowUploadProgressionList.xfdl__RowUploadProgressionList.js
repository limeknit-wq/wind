/********************************************************************************
 * Name			: RowUploadProgressionList.xfdl
 * Title		: 건별 업로드 진행상태
 * Desc			: 건별 업로드 진행상태
 * 작성자		: S.H.J
 * 작성일		: 2016.11.17
 * 변경사항	: 2016.12.28 S.H.J 항목변경 (화면 변경시 Pay::CloseMasterPgm_p0_PayUploading.xfdl - 건별 업로드 작업상태도 변경할것)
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
	
	//공통코드 설정
	var param = [ 	        
 	        
 	       {code:"IS118", dsName:"ds_IS118" ,targetObj:exGrid00 ,bindcolumn:"건별마감",edit:false}
 	      ,{code:"IS26", dsName:"ds_IS26" ,targetObj:exGrid00 ,bindcolumn:"수수료정산",edit:false}
 
		];
		
	//공통코드 가져오기
	gfn_comCode(param);
 
	// 기본적으로 전월 셋팅.//////////////////////
    div_search_p1.cp_monthCal00.setData(gv_LastMonth);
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
 
		var	sDate = div_search_p1.cp_monthCal00.getData();
		//var sInsu = div_search_p1.Combo00.value;
// 		
// 		ds_input.setColumn(0,"구분",'s');
// 		ds_input.setColumn(0,"업적년월",sDate);
		//ds_input.setColumn(0,"보험사코드",sInsu);
		 
		fsp_clear();
		fsp_addSearch("company:CloseMasterPgm_p0_PayUploading_s", false);
		// connect the server 
		
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_list=ds_out_payupload"	// outDs
			,"구분=s 업적년월="+sDate // args 
			,"fn_afterSearch"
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
 
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

/**
 * 선택된 조직 최종값
 */
 function fn_ogranLastVal()
{
   var aData = div_search_p1.exOrgan_p1.getData();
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

function fn_excel(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, "","Sheet1",false);   
   }
}
