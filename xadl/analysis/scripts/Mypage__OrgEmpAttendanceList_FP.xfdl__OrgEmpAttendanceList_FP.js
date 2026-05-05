/********************************************************************************
 * Name			: OrgEmpAttendanceList_FP.xfdl
 * Title		: 조직 사원별 출석리스트 FP
 * Desc			: 조직 사원별 출석리스트 FP
 * 작성자		: S.H.J
 * 작성일		: 2016.12.14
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

	div_search.edt_FPcd.value = gv_userId;
	div_search.edt_FPnm.value = gv_userName;

}
 
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
 /**
 * 조회
 */
function fn_search()
{
	var sDate = div_search.cp_yearCal00.getData();
	var sNoEmp = comSys.transNullToEmpty(div_search.edt_FPcd.value);
	
		ds_input_EAL.setColumn(0,"조회년도",sDate);
		ds_input_EAL.setColumn(0,"사원코드",sNoEmp);

		fsp_clear();
		fsp_addSearch("mypage:OrgEmpAttendanceList_FP", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input_fp=ds_input_EAL"	// inDs
			,"ds_list=ds_output_fp"	// outDs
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

function fn_afterSearch(ErrorCode, ErrorMsg)
{	
 
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);

}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

  
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
 