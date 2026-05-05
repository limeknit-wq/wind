/********************************************************************************
 * Name			: CustomerSMS_Search.xfdl
 * Title		: 문자발송 내역
 * Desc			: 
 * 작성자		: Y.H.Y
 * 작성일		: 2019.06.13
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

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
     //fn_search();
}

var empCode = "";//발신사원코드(전체조회 화면으로서 "" 로 선언)
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 사용자정보 조회
 */ 
function fn_search()
{ 
    var sendDateS = div_search.cp_periodCal_btn00.getData()[0];//발송일자시작
	var sendDateE = div_search.cp_periodCal_btn00.getData()[1];//발송일자종료
	var searchGbn = div_search.Combo01.value;//발송인내용구분
	var searchContent = div_search.edt_pNamePhone.value;//발송인내용
	
    ds_input.setColumn(0, "발송일자시작",sendDateS);
    ds_input.setColumn(0, "발송일자종료",sendDateE);
    ds_input.setColumn(0, "발송인내용구분",searchGbn);
    ds_input.setColumn(0, "발송인내용",searchContent);
	
	//문자발송 결과 처리.(SMS:90BYTE까지, LMS:2000BYTE까지)
	transaction("msgResult"
	, "FSPService::Jsp/msgSendResult.jsp?empCode="+empCode+"&sendDateS="+sendDateS+"&sendDateE="+sendDateE
	, "" //inDs
	, "" //outDs
	, "in_var2=2"
	, "fn_afterSendResult"
	, true  //true(비동기식) [false : 동기식]
	, 0
	, false);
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
 * 조회 콜백
 */
function fn_afterSendResult() 
{
	fsp_clear();
	fsp_addSearch("10.metlife/company:CustomerSMS_Search_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		//,"ds_group=ds_output_1 ds_customer=ds_output_2"	// outDs
		,"ds_list=ds_output"	// outDs 
		,""	// args 
		,"fn_afterSearch"
		,true
		,false
		,true
		,''
	); 
}
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/


/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/



function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	
	if(e.col == 4){	//메시지 클릭시 상세팝업 호출
		
		var msg 	= ds_list.getColumn(ds_list.rowposition, "메시지");	//메시지
			
		var oArgs = {
				pv_msg				: msg
		};
		
		var rtn = comSys.openPopup("Company::CustomerSMS_Search_p01.xfdl", "CustomerSMS_Search_p01", oArgs);
	}else if(e.col >= 5 && e.col <= 8) {//전체,대기,성공,실패 클릭시 상세팝업 호출
		var reqCode = ds_list.getColumn(ds_list.rowposition, "고객사발송요청코드");//고객사발송요청코드
		var empCode	= ds_list.getColumn(ds_list.rowposition, "발신사원코드");//발신사원코드
		var resultGbn = "";
		
		if(e.col == 5) resultGbn = "A";//전체(전송건수)
		else if(e.col == 6) resultGbn = "W";//대기(대기건수)
		else if(e.col == 7) resultGbn = "S";//성공(성공건수)
		else if(e.col == 8) resultGbn = "F";//실패(실패건수)
		
		var oArgs = {
				pv_resultGbn			: resultGbn
				,pv_reqCode				: reqCode
				,pv_empCode				: empCode
		};
		
		var rtn = comSys.openPopup("Company::CustomerSMS_Search_p02.xfdl", "CustomerSMS_Search_p02", oArgs);
	}
}

//메시지 내용 가로로 보이게 처리.
function fn_msgConvert(nRow)
{
	var msg = ds_list.getColumn(nRow, "메시지");
	var msgConvert = msg.replace(/(\\n|\\r\\n)/g," ");
	
	return msgConvert;
}