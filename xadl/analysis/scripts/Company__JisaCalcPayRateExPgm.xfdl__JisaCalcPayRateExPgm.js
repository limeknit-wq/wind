/********************************************************************************
 * Name			: JisaCalcPayRateExPgm.xfdl
 * Title		: 지사정산 지급율 예시표
 * Desc			: 지사정산 지급율 예시표
 * 작성자		: S.H.J
 * 작성일		: 2016.07.15
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sBoardTable = "BO_BOARD_PayEx";
 var fv_sBoardId = "PayEx";
 var fv_sBoardIdx = "";
 var fv_boardInfo = "";
 var fv_userAuth = "";
 var fv_viewMode = false;
 var fv_useReply = 0;
 var fv_maxFileSize = 0;
 var fv_maxFileSizeStr = "";
 var fv_useMove = 0;
 var fv_sMenuNm;
 
 var fv_sCD_PROGRAM = ""; // 메뉴코드.
 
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
   
   cp_webEditor00.setViewMode(true);
	
	fn_InsureSearch();


}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회 호출
 */
function fn_search()
{
    cp_webEditor00.setViewMode(true);
    
	var sInsure = comSys.transNullToEmpty(div_search.cbo_insure.value);
	var sDateS = div_search.cp_periodMonthCal00.getData()[0];
	var sDateE = div_search.cp_periodMonthCal00.getData()[1];

	ds_input.setColumn(0,"보험사코드",sInsure);

	fsp_clear();
	
	fsp_addSearch("company:JisaCalcPayRateExPgm_s", false);  //글정보 조회
	
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,"시작년월="+sDateS+" 종료년월="+sDateE	// args 
		,"fn_afterSearch"
		,true
	);    
}


//저장처리
function fn_save()
{
	//데이터셋의 데이터가 없으면 취소
    if(ds_list.rowcount == 0) return;
 
	if(!comValid.isValid(Div00)) return;
	
	var sContent = cp_webEditor00.getData();
	 
	if(sContent == "<P></P>"){
		alert("내용을 입력하세요");
		return;
	}
	
	  //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    { 
    
		ds_list.setColumn(ds_list.rowposition,"내용",sContent);	


		fsp_clear();
		fsp_addSave(
			"company:JisaCalcPayRateExPgm_i"	// insert
			, "company:JisaCalcPayRateExPgm_u"	// update
			, ""	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);

		// 서버 호출 
		this.fsp_callService(
			""
			,""
			,"ds_input=ds_list:U"	// inDs
			,""	// outDs
			,""// args 
			,"fn_afterSave"
			,false
		);
	  
	}
    
}

function fn_new()
{
	if(btn_01.text == "취소"){
		alert("취소 또는 저장 후 추가하세요");
		return false;
	}

	cp_webEditor00.setViewMode(false);
	Div00.enable = true;
	btn_01.visible = false;
 
	ds_list.addRow();
	
}

/**
 * 삭제
 */
function fn_delete()
{
	if(ds_list.rowcount == 0) return;

	  //저장하시겠습니까 질의
    if(comSys.showMsg("삭제하시겠습니까?","Q"))
    {	

		ds_list.enableevent = false;
		ds_list.deleteRow(ds_list.rowposition);
		ds_list.enableevent = true;
		
		cp_webEditor00.setViewMode(true);
		cp_webEditor00.fn_init(true);
   
		fsp_clear();
		fsp_addSave(
			""	// insert
			, ""	// update
			, "company:JisaCalcPayRateExPgm_d"	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);

		// 서버 호출 
		this.fsp_callService(
			""
			,""
			,"ds_input=ds_list:U"	// inDs
			,""	// outDs
			,""// args 
			,"fn_afterSave"
			,false
		);
		  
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
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	
	Div00.enable = false;
	btn_01.text = "편집";
	
	if(ds_list.rowcount !=0){
		btn_01.visible = true;
	}else{
		btn_01.visible = false;
	}
	
}



function fn_afterSave(ErrorCode, ErrorMsg)
{ 
   if(ErrorCode > -1)
   {
		comSys.showMsg("I0004","I");
		Div00.enable = false;
		btn_01.text = "편집";
		fn_search();
		
// 		cp_webEditor00.setViewMode(true);
// 		cp_webEditor00.setData(ds_list.getColumn(ds_list.rowposition,"내용"));
// 		comSys.showMsg("I0004","I");
     
   }
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
 * 보험사 조회
 */

function fn_InsureSearch(){
	
	fsp_clear();
	
	fsp_addSearch("common:Insure_s", false);  
	
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_insure=ds_output"	// outDs
		,"MOD=3"	// args 
		,"fn_search"
		,true
	);    

}

/**
 * 내용불러오기
 */
function fn_detailSearch(){
	
	//cp_webEditor00.setViewMode(true);
	cp_webEditor00.setData(ds_list.getColumn(ds_list.rowposition,"내용"));
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
 /**
 * 수정시 이동제한
 */
function ds_list_canrowposchange(obj:Dataset, e:DSRowPosChangeEventInfo)
{

	var nRowType = ds_list.getRowType(ds_list.rowposition);
	if(nRowType == 2){ 
		alert("저장 또는 삭제 후 이동하세요");
		return false;
	}
	if(btn_01.text == "취소"){
		alert("취소 또는 저장 후 이동하세요");
		return false;
	}
	
}

/**
 * 상세조회
 */
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{		
	var nRowType = ds_list.getRowType(ds_list.rowposition);
	if(nRowType == 2) return;

	cp_webEditor00.setViewMode(true);
		
	cp_webEditor00.fn_init(true);
		
	setTimer(1,200);	

}
 

/**
 * 내용 불러오기 타이머 설정..
 */
function JisaCalcPayRateExPgm_ontimer(obj:Form, e:TimerEventInfo)
{
	if( e.timerid == 1 ){
		var nRowType = ds_list.getRowType(ds_list.rowposition);
	
		if(nRowType != 2){

			fn_detailSearch();
		}
			killTimer(1);
	}
	
	else if(e.timerid == 2){
		cp_webEditor00.setData(ds_list.getColumn(ds_list.rowposition,"내용"));
		
		if(btn_01.text == "편집"){
			Div00.enable = true;
			btn_01.text = "취소";
		}else{
			
			Div00.enable = false;
			btn_01.text = "편집";
		}
		
		killTimer(2);
	}
}

function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	if(btn_01.text == "편집"){
			cp_webEditor00.setViewMode(false);
	}else{
		cp_webEditor00.setViewMode(true);
		cp_webEditor00.fn_init(true);
	}
	setTimer(2,400);
	
}

