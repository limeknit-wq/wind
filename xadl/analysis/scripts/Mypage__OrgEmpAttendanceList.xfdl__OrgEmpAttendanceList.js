/********************************************************************************
 * Name			: OrgEmpAttendanceList.xfdl
 * Title		: 조직 사원별 출석리스트
 * Desc			: 조직 사원별 출석리스트
 * 작성자		: S.H.J
 * 작성일		: 2016.11.14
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
	
	if(gv_orgAuthCode == "99"){ //조직권한코드
		div_search.edt_FPcd.value = gv_userId;
		div_search.edt_FPnm.value = gv_userName;
		div_search.btn_reset.visible = false;
		div_search.btn_FPsc.visible = false;
	
	}
 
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
	var sDate = div_search.cp_monthCal00.getData();
	var sNoEmp = comSys.transNullToEmpty(div_search.edt_FPcd.value);
	
		ds_input_EAL.setColumn(0,"점포코드",sDeptCd);
		ds_input_EAL.setColumn(0,"조회년월",sDate);
		ds_input_EAL.setColumn(0,"사원코드",sNoEmp);

		fsp_clear();
		fsp_addSearch("mypage:OrgEmpAttendanceList_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input_EAL=ds_input_EAL"	// inDs
			,"ds_lastDay=ds_output_EAL_1 ds_list=ds_output_EAL_2"	// outDs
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
	
	var sLastDay = ds_lastDay.getColumn(0,"마지막일자");
	
	var sGridCol = exGrid00.getFormatColCount();
	
	// 20170132 s 일자체크 부족으로 무조건 31일로 나오던 부분을 수정
	if(sLastDay == "31"){
		if(exGrid00.getFormatColCount() == 35){
			exGrid00.appendContentsCol();
			exGrid00.setCellProperty( "head", 35,"text", "29일" );
			exGrid00.setCellProperty( "body", 35,"text", "bind:29일" );
			exGrid00.setCellProperty( "body", 35,"displaytype", "checkbox" );
			exGrid00.setCellProperty( "body", 35,"align", "center" );
		}
		if(exGrid00.getFormatColCount() == 36){
			exGrid00.appendContentsCol();
			exGrid00.setCellProperty( "head", 36,"text", "30일" );
			exGrid00.setCellProperty( "body", 36,"text", "bind:30일" );
			exGrid00.setCellProperty( "body", 36,"displaytype", "checkbox" );
			exGrid00.setCellProperty( "body", 36,"align", "center" );
		}
		if(exGrid00.getFormatColCount() == 37){
			exGrid00.appendContentsCol();
			exGrid00.setCellProperty( "head", 37,"text", "31일" );
			exGrid00.setCellProperty( "body", 37,"text", "bind:31일" );
			exGrid00.setCellProperty( "body", 37,"displaytype", "checkbox" );
			exGrid00.setCellProperty( "body", 37,"align", "center" );
		}
	} else if(sLastDay == "30"){
		if(exGrid00.getFormatColCount() == 35){
			exGrid00.appendContentsCol();
			exGrid00.setCellProperty( "head", 35,"text", "29일" );
			exGrid00.setCellProperty( "body", 35,"text", "bind:29일" );
			exGrid00.setCellProperty( "body", 35,"displaytype", "checkbox" );
			exGrid00.setCellProperty( "body", 35,"align", "center" );
		}
		if(exGrid00.getFormatColCount() == 36){
			exGrid00.appendContentsCol();
			exGrid00.setCellProperty( "head", 36,"text", "30일" );
			exGrid00.setCellProperty( "body", 36,"text", "bind:30일" );
			exGrid00.setCellProperty( "body", 36,"displaytype", "checkbox" );
			exGrid00.setCellProperty( "body", 36,"align", "center" );
		}
		if(exGrid00.getFormatColCount() == 38) exGrid00.deleteContentsCol(37);
	} else if(sLastDay == "29"){
		if(exGrid00.getFormatColCount() == 36){
			exGrid00.appendContentsCol();
			exGrid00.setCellProperty( "head", 36,"text", "30일" );
			exGrid00.setCellProperty( "body", 36,"text", "bind:30일" );
			exGrid00.setCellProperty( "body", 36,"displaytype", "checkbox" );
			exGrid00.setCellProperty( "body", 36,"align", "center" );
		}
		if(exGrid00.getFormatColCount() == 38) exGrid00.deleteContentsCol(37);
		if(exGrid00.getFormatColCount() == 37) exGrid00.deleteContentsCol(36);
	} else if(sLastDay == "28"){
		if(exGrid00.getFormatColCount() == 38) exGrid00.deleteContentsCol(37);
		if(exGrid00.getFormatColCount() == 37) exGrid00.deleteContentsCol(36);
		if(exGrid00.getFormatColCount() == 36) exGrid00.deleteContentsCol(35);
	}
	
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


/**
 * 사원찾기 팝업창
 */
function fn_sawonSearch(){


	var oArgs = "" 

    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	

			if(!Base.isEmpty(rtn))
			{	
 
				div_search.edt_FPcd.value = rtn[0];
				div_search.edt_FPnm.value = rtn[1];
				
				 
			} 
 
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
 
function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_FPcd.value = "";
	div_search.edt_FPnm.value = "";
}
 