/********************************************************************************
 * Name			: ContractImperfectSalesRowData.xfdl
 * Title		: 불완전판매 관리
 * Desc			: 불완전판매 관리
 * 작성자		: 박지영
 * 작성일		: 2020.01.06
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	
	gfn_loadForm(obj);

	// 공통코드 설정
	var param = [
		{code:"IS01", dsName:"ds_IS01", selecttype:"A", targetObj:div_search.cbo_insCd}	// 보험사코드
		,{code:"IS1421", dsName:"ds_IS1421", selecttype:"A", targetObj:div_search.cbo_YN02} //불완전판매사유
		
		,{code:"IS1421", dsName:"ds_IS1421_1",	targetObj:exGrid00, bindcolumn:"불판사유코드"}
		,{code:"IS01", 	 dsName:"ds_IS01_1",	targetObj:exGrid00, bindcolumn:"보험사코드", edit: false}
		,{code:"IS01", 	dsName:"ds_IS01_2",		targetObj:exGrid01, bindcolumn:"보험사코드"} //업로드 그리드
		,{code:"IS1421", dsName:"ds_IS1421_2",	targetObj:exGrid01, bindcolumn:"불판사유코드"}
		,{code:"IS1421", dsName:"ds_excel_cause",targetObj:exGrid02} //불완전판매사유 엑셀 참고용
	];
	
	// 공통코드 가져오기
	gfn_comCode(param);
	
	//밸리데이션 설정
	exGrid00.valid = "불판사유코드|required^보험사코드|required^증권번호|required";
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var yyyy =  today.substring(0,4);
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal.setData([yyyy+"0101", today]);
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
function fn_search() {
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var isCode = comSys.transNullToEmpty(div_search.cbo_insCd.value);//보험사코드
	var insGbn = comSys.transNullToEmpty(div_search.rdo_insGbn.value);//보험사구분
	var sNum	= comSys.transNullToEmpty(div_search.Edit00.value); //증권번호
	var sDate = div_search.cp_periodCal.getData()[0];
	var eDate = div_search.cp_periodCal.getData()[1];
	var sawonCD	= comSys.transNullToEmpty(div_search.edt_SawonCd.value); //관련사원코드
	var isType = comSys.transNullToEmpty(div_search.cbo_bojong.value); //보종  
	var causeCD	= comSys.transNullToEmpty(div_search.cbo_YN02.value); //불완전판매사유
	var matchingYN	= comSys.transNullToEmpty(div_search.cbo_matching.value); //매칭여부

	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "보험사구분", insGbn);
	ds_input.setColumn(0, "보험사코드", isCode);
	ds_input.setColumn(0, "증권번호", sNum);
	ds_input.setColumn(0, "시작일자", sDate);
	ds_input.setColumn(0, "종료일자", eDate);
	ds_input.setColumn(0, "관련사원코드", sawonCD);
	ds_input.setColumn(0, "보종", isType);
	ds_input.setColumn(0, "불판사유코드", causeCD);
	ds_input.setColumn(0, "매칭여부", matchingYN);

	fsp_clear();
	fsp_addSearch("risk:ContractImperfectSalesRowData_s", false);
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
 * 저장 호출
 */
function fn_save() {
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)){
        comSys.showMsg("I0010","I");
        return;
    }
    
    //밸리데이션 체크
	if(!comValid.isValid(exGrid00)) return;

	// 저장 확인 메세지
	if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			"risk:ContractImperfectSalesRowData_i"	 // insert
			, "risk:ContractImperfectSalesRowData_u" // update
			, "risk:ContractImperfectSalesRowData_d" // delete  
			, ""									 // flag column 명
			, ""									 // key sql id
			, 0										 // key 증가 값
			, "" 
			, 0 
			, "N"									// 실행타입
		);
		// 서버 호출
		
		fsp_callService(
			""
			,""
			,"ds_input=ds_list:U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}
}

/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	    
	// 오늘날짜 가져오기
	var objDate = new Date();
	var sDate = objDate.toFormatString("%Y%m%d");

	//기본값 셋팅
	var nRow;
	nRow = ds_list.addRow();
	
	ds_list.setColumn(nRow, "처리일자", sDate);
}


/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	var choice_count = 0;
    for(var i = 0; i < ds_list.getRowCount(); i++){
		if(ds_list.getColumn(i,"CHK") == "1"){	
			choice_count++;
		}
    }
    
    if(choice_count == 0){
		ds_list.enableevent = false;
		ds_list.deleteRow(ds_list.rowposition);
		ds_list.enableevent = true;
			
		return false;
	} 
	else {
	
		for(var i=ds_list.getRowCount(); i>= 0; i--) {
			if(ds_list.getColumn(i,"CHK") == "1"){
				ds_list.deleteRow(i);
			}
		}
	}

	comSys.showMsg(choice_count+"건이 삭제되었습니다. ※저장필수.","Q");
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

	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) {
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
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code)) sDeptCd = aData[i].code;
	}
   
	if(sDeptCd == "") {
		sDeptCd = gv_DeptCode;	/// 회사전체...
	}
   
	return sDeptCd;
}

/**
* 사원찾기 / 초기화
*/
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
    if(Base.isEmpty(rtn)) return;
    
    switch(nActType){
		case "S":
			div_search.edt_SawonCd.value = rtn[0];
			div_search.edt_SawonNm.value = rtn[1];
			break;
		case "G":
			nDataset.setColumn(nDataset.rowposition,nSawonCD,rtn[0]);
			nDataset.setColumn(nDataset.rowposition,nSawonNM,rtn[1]);
			break;
    }       
    
}


/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/

// 사원 찾기
function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("S", ds_input, "", "");
}

// 사원 초기화
function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo) {
	div_search.edt_SawonCd.value = "";
	div_search.edt_SawonNm.value = "";
}

// 관련사원 찾기
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltiptext = obj.getCellProperty("body",e.cell,"tooltiptext");
	if(tooltiptext == "사원찾기"){
		fn_schSawon("G", ds_list, "관련사원코드", "사원명");
		return;
	}
	
	if(tooltiptext == "증번찾기"){
		fn_schConNumber(ds_list);
		return;
	}
}

//증권번호 찾기 팝업
function fn_schConNumber(nDataset:Dataset) {
	var oArgs = "";
	var rtn = comSys.openPopup("Risk::VOCHistoryPgm_NEW_p01.xfdl", "VOCHistoryPgm_NEW_p01", oArgs);
	
	if(!Base.isEmpty(rtn)) {
 		nDataset.setColumn(nDataset.rowposition, "증권번호", gfn_decodeURI(rtn["증권번호"]));
 		nDataset.setColumn(nDataset.rowposition, "보험사코드", gfn_decodeURI(rtn["보험사코드"]));
	}
}


function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_exUpload(ds_excel_up);
}

/**
* 엑셀양식 다운
**/
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.ExportMultSheet("불완전판매관리_양식", "exGrid01::업로드폼::TITLE1, exGrid02::(참고)불완전판매사유::TITLE2"); //Sheet1
}

// Excel Upload 함수
function fnc_exUpload(upObj:Dataset) {
	
	ds_list.clearData();
	ds_list.deleteAll();
	
	upObj.clearData();
	upObj.deleteAll();
	 
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
    
    if(upObj.rowcount > 0) {
  		fn_excelMatch();
  	}
    this.setWaitCursor(false, true);
}


/**
 * 엑셀 매칭
 */
function fn_excelMatch(){
	for (var i=0; i<ds_excel_up.getRowCount(); i++) {
		ds_list.addRow();
		
		var nRow = ds_IS1421_2.findRow( "NM_CODE", ds_excel_up.getColumn(i,"불판사유코드") );
        ds_list.setColumn(i,"불판사유코드"  ,ds_IS1421_2.getColumn(nRow,"CD_CODE"));
        
        // 2024.11.05 추가
        var applyDate = ds_excel_up.getColumn(i,"처리일자").replace(" ", "").replace("-", "");
        ds_list.setColumn(i,"처리일자", applyDate);
	
        var nRow = ds_IS01_2.findRow( "NM_CODE", ds_excel_up.getColumn(i,"보험사코드") );
        ds_list.setColumn(i,"보험사코드"  ,ds_IS01_2.getColumn(nRow,"CD_CODE")); 

        ds_list.setColumn(i,"증권번호"  ,ds_excel_up.getColumn(i,"증권번호"));
	}
}

function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) 
		sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip    = obj.tooltiptext;
	  
	if (ckeycode == 13) {
		gfn_getListPopEmp({
			jumpoCode:sCd_Dept // 점포코드
			,empName:e.fromreferenceobject.text // 사원명(선택입력)
			,empCode:"" // 사원코드(선택입력)
			,posObj:obj // 팝업이 출력될 기준 위치를 설정할 컴퍼넌트
			,formObj:this // 팝업이 생성될 Form
			// ,width: 300 // 팝업크기 - 가로(선택입력)
			// ,height: 200 // 팝업크기 - 세로(선택입력)
			,callbackFn:function(ds){ // 콜백함수, 파라미터로 사원정보 데이터셋 리턴
				if(comSys.transNullToEmpty(ds.getColumn(0,"사원코드")) != ""){
					div_search.edt_SawonCd.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
					div_search.edt_SawonNm.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
				}
				return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
			}
		});
	}
}

/**
* 보험사 구분 필터
**/
function div_search_rdo_insGbn_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if(Base.isEmpty(e.postvalue)){
		ds_IS01.filter("");
	}else{
		ds_IS01.filter("comSys.transNullToEmpty(CL_CODE) == '' || STR_RELATION2 == '"+e.postvalue+"'");
	}
}

