/********************************************************************************
 * Name			: Report_06.xfdl
 * Title		: 정기보고서_13차월 설계사 정착율
 * Desc			: 
 * 작성자		: 박지영
 * 작성일		: 2020.10.15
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
	
	
	//최종추출년월
	fn_genDate();
	
	// 조회 조건 날짜 셋팅
	var sYear 	= div_search.cp_quarterCal00.cal_FromDay.getYear(); //년도
	var sQuart = div_search.cp_quarterCal00.msk_quarter.value;
	div_search.cp_quarterCal00.msk_quarter.value = sQuart - 1
	fv_sLvar = sYear;
	
	if(sQuart - 1 == 1){
		fv_sDate = fv_sLvar + '0101';
		fv_sLvar += '0331';
	}else if(sQuart - 1 == 2){
		fv_sDate = fv_sLvar + '0401';
		fv_sLvar += '0630';
	}else if(sQuart - 1 == 3){
		fv_sDate = fv_sLvar + '0701';
		fv_sLvar += '0930';	//0990;
	}else{
		fv_sLvar = sYear - 1;
		fv_sDate = fv_sLvar + '1001';
		fv_sLvar += '1231';
	}
	div_search.cp_quarterCal00.cal_FromDay.value = fv_sDate;
	div_search.cp_quarterCal00.cal_ToDay.value = fv_sLvar;
}


/**
 * 공통코드 후처리
 */
function fn_afterOnload() {

}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
/**
 * 조회
 */
function fn_search()
{
	var sYear 	= div_search.cp_quarterCal00.cal_FromDay.getYear(); //년도
	var sQuart  = div_search.cp_quarterCal00.msk_quarter.value; //분기
	
	ds_input.clearData();
	var nRow = ds_input.addRow();
	
	ds_input.setColumn(nRow, "기준년도", sYear);
	ds_input.setColumn(nRow, "기준분기", sQuart);

	fsp_clear();
	fsp_addSearch("risk:Report_06_S", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""
		, "fn_afterSearch"
		, true
	);
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) {
		comSys.exportExcel2(Grid00, "","Sheet1",false);   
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
	sta_gridListCnt00.text = comSys.getGridRowCntText(ds_list);
}


//추출 콜백
function fn_afterSearch2(ErrorCode, ErrorMsg) 
{
   if(ErrorCode <> 0 ){
        comSys.showMsg("E0002","E",["생성"]); 
   } else {
		comSys.showMsg("보고서 현황이 추출되었습니다.", "A");
		fn_genDate();
        fn_search();  
   } 
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

//최종생성년월 가져오기
function fn_genDate(){
	fsp_clear();
	fsp_addSearch("risk:Report_06_G", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_genDate=ds_output"	// outDs
		, ""
		, ""
		, true
	);
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
//추출버튼
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var sYear 	= div_search.cp_quarterCal00.cal_FromDay.getYear(); //년도
	var sQuart  = div_search.cp_quarterCal00.msk_quarter.value; //분기
	
	
	if(comSys.showMsg("기준년월 : "+sYear+"년 "+sQuart+"분기로 법인보험대리점 현황을 추출하시겠습니까?"
						 +"\n\n※주의 : 확인 선택 시 "+sYear+"년 "+sQuart+"분기를 기준으로 데이터 삭제 후 재생성됩니다.", "Q")){
		ds_input.clearData();
		var nRow = ds_input.addRow();
		
		ds_input.setColumn(nRow, "기준년도", sYear);
		ds_input.setColumn(nRow, "기준분기", sQuart);
	  
		fsp_clear();
		fsp_addSearch("risk:Report_06_M", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"    // inDs
			,"ds_list=ds_output"	// outDs
			,""	// args 
			,"fn_afterSearch2"
			,true
		); 		 
	}
}

/**
* 최종생성년월
**/ 
function ds_genDate_onvaluechanged(obj:Dataset,  e:DSColChangeEventInfo)
{	
	var sYear = ds_genDate.getColumn(0,"최종년도");
	var sQuart = ds_genDate.getColumn(0,"최종분기");
	
	div_search.sta_FP03.text = "최종추출 : "+sYear+"년 "+sQuart+"분기";
}
