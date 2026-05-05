/********************************************************************************
 * Name			: JisaPayContractDetail.xfdl
 * Title		: 매칭관리
 * Desc			: 매칭관리
 * 작성자		: 오종민
 * 작성일		: 2019.03.06
 * 변경사항		: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_Status_CD ="";
var fv_Status_NM ="";

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	//공통코드 설정
	var param = [
		{code:"IS01", dsName:"ds_IS01", targetObj:div_search.cbo_WSS}
	];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	fn_search();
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
 * 조회 호출
 */
function fn_search() {
	fv_Status_CD = div_search.rdo_status.value;
	fv_Status_NM = div_search.rdo_status.text;

	fsp_clear();
	fsp_addSearch("10.metlife/common:JisaPayContractDetail_s", false); 
	// connect the server
	fsp_callService(
		""
		,""
		,""								// inDs
		,"ds_master=ds_output"			// outDs
		,"MOD="			+ "M"
		+ " CL_CODE="	+ fv_Status_CD
		+ " 구분="		+ fv_Status_NM	// args
		,"fn_afterSearch"
		,true
		,false
		,false							// 비동기화
		,"search"
	);
}

/**
 * 저장 호출
 */
function fn_save() {
    // 데이터셋의 데이터가 없으면 취소
    if(ds_master.rowcount == 0) return;
    
    var sFspI, sFspU, sFspD;
    var sProcGbn = "";
    var sDsGbn = "";
    
    //==== 데이터셋 구분해주기
    if(comSys.isDsUpdateChk(ds_master)) {
		comSys.showMsg("분류등록은, 회사 공통코드 => [IS39]납입방법에 등록후 상세정보를 등록하시면됩니다. [전산실문의]","I");
        return;
        
        sProcGbn = "main";
        sDsGbn	= "DT"; // 공통코드 SP
        sFspI	= "company:CommonCode_01_iu";
        sFspU	= "company:CommonCode_01_iu";
        sFspD	= "company:CommonCode_01_d";
    }
    
	if(comSys.isDsUpdateChk(ds_detail)) {
		sProcGbn = "detail";
		sDsGbn	= "";
		sFspI	= "10.metlife/common:JisaPayContractDetail_iu";
        sFspU	= "10.metlife/common:JisaPayContractDetail_iu";
        sFspD	= "10.metlife/common:JisaPayContractDetail_d";
	}
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(Base.isEmpty(sProcGbn)) {
        comSys.showMsg("I0010","I");
        return;
    }
    
	if(!comValid.isValid(exGrid00)) return;
	if(!comValid.isValid(exGrid01)) return;
    
    var sInds = (sProcGbn == "main") ? "ds_input=ds_master:U" : "ds_input=ds_detail:U";    //== 데이터셋 구분해서 넣기
   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			sFspI				// insert
			,sFspU				// update
			,sFspD				// delete
			,""					// flag column 명
			,""					// key sql id
			,0					// key 증가 값
			,"" 
			,0 
			,"N"				// 실행타입
		);
		
		// 서버 호출
		fsp_callService(
			""
			,""
			,sInds				// inDs
			,""					// outDs
			,"gbn=" + sDsGbn	// args 
			,"fn_afterSave"
			,false
		);
	}
}

/**
 * 행추가
 */
function fn_addBtn(obj:Button,  e:ClickEventInfo) {
	fv_Status_CD = div_search.rdo_status.value;
	fv_Status_NM = div_search.rdo_status.text;
	
	var nRow = "";

	if(obj.name == "btn_01") {
		nRow = ds_master.addRow();
		ds_master.setColumn(nRow, "CL_CODE",		fv_Status_CD);
		ds_master.setColumn(nRow, "YN_USE",			1);
		ds_master.setColumn(nRow, "NUM_RELATION2",	0);
		ds_master.setColumn(nRow, "NUM_RELATION1",	0);
	    ds_master.setColumn(nRow, "NUM_RELATION2",	0);
	}
	
	if(obj.name == "btn_03") {
		nRow = ds_detail.addRow();
		var gbnWWS = div_search.cbo_WSS.value;
		var	sCD_CODE = ds_master.getColumn(ds_master.rowposition,"CD_CODE");
		
		ds_detail.setColumn(nRow, "보험사코드",	gbnWWS);
		ds_detail.setColumn(nRow, "계약상태",	sCD_CODE);
		ds_detail.setColumn(nRow, "구분",		fv_Status_NM);
	}
}

/**
 * 행삭제
 */
function fn_delBtn(obj:Button,  e:ClickEventInfo) {
	if(obj.name == "btn_02") {
		//데이터셋의 데이터가 없으면 취소
		if(ds_detail.rowcount != 0) {
			alert("상세에 데이터가 있습니다.");
			return;
		}
		
		ds_master.enableevent = false;
		ds_master.deleteRow(ds_master.rowposition);
		ds_master.enableevent = true;
	}   
	
	if(obj.name == "btn_04") {
		ds_detail.enableevent = false;
		ds_detail.deleteRow(ds_detail.rowposition);
		ds_detail.enableevent = true;
	}
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg, TrId) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["조회"]);
	} else {
		switch(TrId) {
			case "search" :
// 				var nCode = ds_master.getColumn(ds_master.rowposition, "CD_CODE");
// 				fn_searchConDetail(nCode);
				break;
			
			case "searchDetail" :
				sta_gridListCnt.text = comSys.getGridRowCntText(ds_detail);
				break;
				
			case "searchContractStatus" :
				fn_ContDetailStatus();
				break;
			case "searchContractStatus2" :
				exGrid01.setFocus();
				ds_conStateDetail.rowposition=-1;
				break;
				
		}
	}
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > -1) {
		comSys.showMsg("I0004","I");
		fn_search();
    }
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
// // 상세상태 콤보 가져오기
// function fn_searchConDetail(nCode) {
// 	ds_conStateDetail.clearData();
// 
// 	fsp_clear();
// 	fsp_addSearch("10.metlife/common:JisaPayContractDetail_conStateDetail_s", false);
// 	// connect the server
// 	fsp_callService(
// 		""
// 		,""
// 		,""						// inDs
// 		,"ds_detail=ds_output"	// outDs
// 		,"계약상태2=" + nCode	// args 							
// 		,"fn_afterSearch"
// 		,true
// 		,false
// 		,false					// 비동기화
// 		,"searchConStateDetail"
// 	);
// }

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 보험사코드 콤보값 변경 시
function div_search_cbo_WSS_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	ds_detail.enableevent = false;
	ds_detail.deleteAll();
	ds_detail.enableevent = true;
	fn_search();
}

// 구분 값 변경 시
function div_search_rdo_status_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fn_search();
}
 
// 상세조회하기
function ds_master_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo) {
	if(obj.getRowType(e.row) == Dataset.ROWTYPE_INSERT) return;
    
	var gbnWWS = div_search.cbo_WSS.value;
	var gbnCD = ds_master.getColumn(ds_master.rowposition, "CD_CODE");
	var detailGbnCD = ds_master.getColumn(ds_master.rowposition, "CD_CODE");
		detailGbnCD	= "IS139_"+detailGbnCD
	fv_Status_CD = div_search.rdo_status.value;
	fv_Status_NM = div_search.rdo_status.text;
	
	ds_detail.clearData();
	
	fsp_clear();
	fsp_addSearch("10.metlife/common:JisaPayContractDetail_s", false);
	//fsp_addSearch("10.metlife/common:JisaPayContractDetail_conStateDetail_s", false); 
	// connect the server
	fsp_callService(
		""									// actionName
		,""									// cmdName
		,""									// inData
		,"ds_detail=ds_output"
	//	+ " ds_conStateDetail=ds_output2"	// outData
		,"MOD="			+ "DT"
		+ " 구분="		+ fv_Status_NM
		+ " 원수사="	+ gbnWWS
		+ " 계약상태="	+ gbnCD				
		//+ " 계약상태2="	+ detailGbnCD	// args 	
		,"fn_afterSearch"					// callBackFnc
		,true								// isErrorNotCall
		,false								// isNotShow(로딩바)
		,false								// isSync true : 동기 , false : 비동기
		,"searchContractStatus"
	);
}

function fn_ContDetailStatus()
{
	ds_conStateDetail.clearData();
	
	var detailGbnCD = ds_master.getColumn(ds_master.rowposition, "CD_CODE");
	detailGbnCD	= "IS139_"+detailGbnCD

	fsp_clear();
	fsp_addSearch("10.metlife/common:JisaPayContractDetail_conStateDetail_com_s", false);
	
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"									// inDs
		,"ds_conStateDetail=ds_output2"		// outDs
		,"계악상태2="+detailGbnCD			// args 	
		,"fn_afterSearch"					// 콜백
		,true
		,false
		,true								// 동기화
		,"searchContractStatus2"
	);
}

function ds_conStateDetail_onload(obj:Dataset, e:DSLoadEventInfo)
{
	obj.rowposition=-1;
}
