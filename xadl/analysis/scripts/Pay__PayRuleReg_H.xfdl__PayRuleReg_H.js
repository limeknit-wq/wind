/********************************************************************************
 * Name			: PayRuleReg_H.xfdl
 * Title		: 수수료규정(수입기준)
 * Desc			: 수수료규정(수입기준)
 * 작성자		: 손혜진
 * 작성일		: 2020.03.17
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
// 날짜 변수 설정
var today, firstDate;
var bToday, b2Today, bFirstDate, bLastDate;
var aToday;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	
	gfn_loadForm(obj);
	
	div_search.exOrg_dept.SetComboCnt = gv_DeptCboCnt; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = gv_DeptCode; //기본조직코드
	
	//날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	b2Today = Base.date.addMonth(today, -2);									// 2개월 전
	
}  

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
function fn_excel(){

	if(!comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) return;
	
	comSys.exportExcel2(exGrid00, "","Sheet1",false);   

}


/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {

	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode < 0) {
		comSys.showMsg("규정저장에 실패했습니다.", "W", ["저장"]);
	} else {
		comSys.showMsg("규정저장에 성공했습니다.", "I");
		fn_dataSearch("저장");
	}
}

/**
 * 규정삭제 콜백
 */
function fn_afterDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("규정삭제를 실패했습니다.", "W", ["삭제"]);
	} else {
		comSys.showMsg("규정삭제를 성공했습니다.", "I");
		fn_dataSearch("저장");
	}
}
/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/

/**
 * 사원찾기 / 초기화
 */
function fn_schSawon(actType, inputDs:Dataset, inputCD, inputNM) {
	var oArgs = "";
	var rtn;
    
    if(actType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			div_search.edt_empNo.value = rtn[0];
			div_search.edt_empNm.value = rtn[1];
			
		}
    } else {
		div_search.edt_empNo.value = "";
		div_search.edt_empNm.value = "";
    }
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
 
 function fn_search()
 {
	fn_dataSearch("조회");
 }
 
 //조회
 function fn_dataSearch(gbn)
 {
	
	var sDeptCd	= div_search.exOrg_dept.getData();
	
	if(Base.isEmpty(sDeptCd[0].code) && gbn == "조회"){
		alert("조직을 선택하세요.");
		return;
	}
	
	var schGbn = comSys.transNullToEmpty(div_search.rdo_schGbn.value); 	//조회구분
	var noEmp = comSys.transNullToEmpty(div_search.edt_empNo.value);	//사원코드
		
	ds_input.clearData();
	var nRow = ds_input.addRow();
	ds_input.setColumn(0,"조회기준"	, schGbn);
	ds_input.setColumn(0,"본부코드"	, sDeptCd[0].code);
	ds_input.setColumn(0,"지사코드"	, sDeptCd[1].code);
	ds_input.setColumn(0,"지점코드"	, sDeptCd[2].code);
	ds_input.setColumn(0,"팀코드"	, sDeptCd[3].code);
	ds_input.setColumn(0,"사원코드"	, noEmp);
	
	fsp_clear();
	fsp_addSearch("pay:PayRuleReg_H_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""	// args
		, "fn_afterSearch"
		, true
	);
 }
 
// 저장
function fn_save(obj:Button,  e:ClickEventInfo) {

	// 저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010","I");
		return;
	}
    
	// 밸리데이션 체크
    if(!comValid.isValid(exGrid00)) return;
   
	// 저장 확인 메세지
    if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			"pay:PayRuleReg_H_id"			// insert
			, "pay:PayRuleReg_H_id"		// update
			, ""							// delete
			, ""							// flag column 명
			, ""							// key sql id
			, 0								// key 증가 값
			, "" 
			, 0 
			, "N"							// 실행타입
		);
		// 서버 호출
		
		fsp_callService(
			""
			, ""
			, "ds_input=ds_list:U"			// inDs
			, ""							// outDs
			, "작업구분=I"							// args
			, "fn_afterSave"
			, false
		);
	}
}

// 엑셀
function div_search_btn_excel_onclick(obj:Button,  e:ClickEventInfo) {
	var sGrid;								// 그리드명
	var sSheetName = "Sheet1";				// 시트명
	var sFileName = "사원지급율(표준)내역";	// 파일명
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(exGrid00, sFileName, sSheetName);
	}
}


/**
* 사원찾기
**/
function div_search_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
	if(!Base.isEmpty(rtn)) {
		div_search.edt_empNo.value = rtn[0];
		div_search.edt_empNm.value = rtn[1];
	}
}

// 사원 초기화
function div_search_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	div_search.edt_empNo.value = "";
	div_search.edt_empNm.value = "";
}


// 기초설정 - 창 열기
function btn_basicSet_onclick(obj:Button,  e:ClickEventInfo) {

	var oArgs = ""; 
	             
	var rtn = comSys.openPopup("Pay::PayRuleReg_H_p01.xfdl", "PayRuleReg_H_p01", oArgs);
}


// 규정복사 - 창 열기
function btn_ruleCopy_onclick(obj:Button,  e:ClickEventInfo) {
	
	var oArgs = "";
	var rtn = comSys.openPopup("Pay::PayRuleReg_H_p02.xfdl", "PayRuleReg_H_p02", oArgs);
}

// 규정삭제
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {

	if(e.col == 0) {
		
		var nRow			= ds_list.rowposition;
        var strStartDate	= ds_list.getColumn(nRow, "시작일자");
        var strEndDate		= ds_list.getColumn(nRow, "종료일자");
        var strEmpCode		= ds_list.getColumn(nRow, "사원코드");
        
		strStartDate		= strStartDate.substring(0, 4) + "-" + strStartDate.substring(4, 6);
		strEndDate			= strEndDate.substring(0, 4) + "-" + strEndDate.substring(4, 6);
        
        var strMsg = "선택하신 규정[사원코드 : " + strEmpCode;
        strMsg += ", 적용기간 : " + strStartDate + "~" + strEndDate+"]을 삭제하시겠습니까?";
        
        if(comSys.showMsg(strMsg, "Q")) {
			
			ds_in_del.clearData();
			
			var nRow = ds_in_del.addRow();
			
			ds_in_del.copyRow(nRow,ds_list,ds_list.rowposition);
			ds_in_del.setColumn(nRow,"작업구분","D");
		
			fsp_clear();
			fsp_addMulti("pay:PayRuleReg_H_id", "", 0, "", "N");
			// 서버 호출 
			fsp_callService(
				""
				, ""
				, "ds_input=ds_in_del:U"	// inDs
				, ""			// outDs
				, ""	// args
				, "fn_afterDelete"
				, false
			);
        }
    }
}


// 리스트 데이터셋 변경 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

