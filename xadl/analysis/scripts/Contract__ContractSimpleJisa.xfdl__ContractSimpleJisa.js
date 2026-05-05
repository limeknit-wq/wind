/********************************************************************************
 * Name			: ContractSimpleJisa.xfdl
 * Title		: 사업단 신계약 간편등록
 * Desc			: 사업단 신계약 간편등록
 * 작성자		: K.J.G
 * 작성일		: 2020.02.14
 * 변경사항		: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

// 날짜 변수 설정
var today, firstDate, lastDate;
var bToday, bFirstDate, bLastDate;
var aToday;

// 계약업로드에 사용되는 전역변수 설정
// Tabpage 1 용 변수
var fv_fspName, fv_fspName_del, fv_fspName_app;
var fv_targetDs, fv_targetDsTxt, fv_outputGrd;
var fv_callBackfnc, fv_callBackfnc_del, fv_callBackfnc_app;

// Tabpage 2 용 변수
var fv_fspSchName;
var fv_schDs, fv_schDsTxt;

var fv_arg;

var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = '0000000000'; // 회사전체..코드

// DB에 분할 업로드를 위한 전역변수 설정
var fv_iDatsetCnt_org	= 0;
var fv_iDatsetCnt		= 0;
var fv_iRowDisplayCnt	= 0;
var fv_iProcCnt			= 1000;	// DB에 한번에 올리는 처리건수

// 보종 매칭 여부
var BJMatchDone = false;

// 공통으로 사용되는 전역변수 선언
var commArg;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);

    var param = [
		{code:"IS01",	dsName:"ds_insure",			targetObj:""}
		,{code:"IS01",	dsName:"ds_IS01_2",  		targetObj:exGrid_longNewCon,	bindcolumn:"보험사코드",edit:true}
		,{code:"IS39",	dsName:"ds_IS39_2",  		targetObj:exGrid_longNewCon,	bindcolumn:"납입방법",edit:true}
		,{code:"IS62",	dsName:"ds_IS62_2",  		targetObj:exGrid_longNewCon,	bindcolumn:"수금방법",edit:true}
		,{code:"IS139",	dsName:"ds_IS139_2",  		targetObj:exGrid_longNewCon,	bindcolumn:"계약상태",edit:true}
	]
	
	// 공통코드 가져오기
	gfn_comCode(param);
	
// 	//공통코드 생손보 추가 적용가능하게...
//     var param_STR_RELATION
//     //공통코드 설정
// 	var param_STR_RELATION = [
// 		{code:"IS01",dsName:"ds_insure",selecttype:"A",targetObj:div_search.cbo_insure, STR_RELATION:"STR_RELATION3"}	// 원수사..생손보포함해서..	
// 	];
// 	// 공통코드 가져오기.
//     gfn_comCode_STR_RELATION(param_STR_RELATION);
    
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	lastDate = today.substring(0, 6) + Base.date.getLastDayOfMonth(today);		// 오늘날짜 기준 마지막날
	
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	aToday = Base.date.addMonth(today, 1);										// 1개월 후

	// TAB - 업로드통계조회 작얼일자짜 셋팅
	div_search.cp_periodConDate.setData([firstDate, today]);
	
	// 그리드 Validation 체크
 	exGrid_longNewCon.valid		= "모집사원명|required^수금사원명|required^계약자|required^보험사코드|required^상품명|required^증권번호|required^계약일자|required";
// 	Tab00.tabpage1.exGrid_basicNewCon.valid		= "보험사명|required^증권번호|required^사원코드|required^보종|required";
	
	// 공통으로 사용되는 전역 변수 설정
	commArg = "등록사원코드=" + gv_userId;
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 /**
  * 조회
  */
function fn_search() {

	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	
	var sDate		= div_search.cp_periodConDate.getData()[0];
	var eDate		= div_search.cp_periodConDate.getData()[1];
	
	ds_input.setColumn(0, "점포코드",		sCd_Dept);
	ds_input.setColumn(0, "계약시작일자",		sDate);
	ds_input.setColumn(0, "계약종료일자",		eDate);

	fsp_clear();
	fsp_addSearch("10.metlife/contract:ContractSimpleJisa_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_longNewCon=ds_output"	// outDs
		, ""					// args
		, "fn_afterSearch"
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {

	// 저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_longNewCon)) {
		comSys.showMsg("I0010","I");
		return;
	}
	
	if(!comValid.isValid(exGrid_longNewCon)) return;
	
	// 저장하시겠습니까 질의
	if(comSys.showMsg("C0001", "Q")) {
		fsp_clear();
		fsp_addSave(
			"10.metlife/contract:ContractSimpleJisa_i"		// insert
			, "10.metlife/contract:ContractSimpleJisa_i"	// update
			, ""									// delete
			, ""									// flag column 명
			, ""									// key sql id
			, 0										// key 증가 값
			, "" 
			, 0 
			, "N"									// 실행타입
		);
		// 서버 호출
		
		fsp_callService(
			""
			, ""
			, "ds_input=ds_longNewCon:U"		// inDs
			, ""								// outDs
			, ""								// args 
			, "fn_afterSave"
			, false
		);
	}
}

/**
 * 출력
 */
function fn_print() {
	this.print(false);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?","Q")){
		comSys.exportExcel2(grd_conNewLongList, "", "Sheet1", false);
		return;
	}	
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/* Tabpage 2 영역 시작 */
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_longNewCon);
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {

	if(ErrorCode <> 0) { // 실패
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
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
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}
   
	if(sDeptCd == "") {
		sDeptCd = gv_DeptCode;  /// 회사전체...
	}
	
	return sDeptCd;
}

/**
* 사원찾기 / 초기화
*/
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		if(!Base.isEmpty(rtn)) {
			div_search.edt_SawonCd.value = rtn[0];
			div_search.edt_SawonNm.value = rtn[1];
		} else {
			div_search.edt_SawonCd.value = "";
			div_search.edt_SawonNm.value = "";
		}   
		
    } else if(nActType == "contSawon") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
		
		if(!Base.isEmpty(rtn)) {
			
			nDataset.setColumn(nRow, "모집사원코드"	, rtn[0]);
			nDataset.setColumn(nRow, "모집사원명"	, rtn[1]);
			nDataset.setColumn(nRow, "수금사원코드"	, rtn[0]);
			nDataset.setColumn(nRow, "수금사원명"	, rtn[1]);
			exGrid_longNewCon.setFocus(); 
			exGrid_longNewCon.setCellPos(6);
			exGrid_longNewCon.showEditor(true);
		}
		
    } else if(nActType == "sugeumSawon") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
		
		if(!Base.isEmpty(rtn)) {
			
			nDataset.setColumn(nRow, "수금사원코드"	, rtn[0]);
			nDataset.setColumn(nRow, "수금사원명"	, rtn[1]);
			exGrid_longNewCon.setFocus(); 
			exGrid_longNewCon.setCellPos(6);
			exGrid_longNewCon.showEditor(true);
		}
		
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

// 상품조회
function fn_schPrdName(nActType, nInsure, nDataset:Dataset, nPrdNM, nPrdKnd) {
	var oArgs, rtn;
	
	oArgs = {
		pv_sObjNM		: nInsure
		, pv_sInsureCD	: ""
		, pv_sInsureNM	: ""
	};

	if(nActType == "I") {
		rtn = comSys.openPopup("com::ProductList_p02.xfdl", "ProductList_p02", oArgs);
		
		if(!Base.isEmpty(rtn)) {
			
			nDataset.setColumn(nDataset.rowposition, nPrdKnd, rtn[0]);
			nDataset.setColumn(nDataset.rowposition, nPrdNM, rtn[1]);
			nDataset.setColumn(nDataset.rowposition, "보종코드", rtn[2]);
			nDataset.setColumn(nDataset.rowposition, "보종상세", rtn[4]);
			nDataset.setColumn(nDataset.rowposition, "상품종류", rtn[5]);
			
			exGrid_longNewCon.setFocus(); 
			exGrid_longNewCon.setCellPos(16);
			exGrid_longNewCon.showEditor(true);
		}
    } else {
		nDataset.setColumn(nDataset.rowposition, nPrdNM, "");
		nDataset.setColumn(nDataset.rowposition, nPrdKnd, "");
    }
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/ 
/* Tabpage 1 영역 시작 */
// 행추가
function Tab00_tabpage1_btn_add_onclick(obj:Button,  e:ClickEventInfo) {
	
	var nRow = ds_longNewCon.addRow();
// 	ds_longNewCon.setColumn(nRow, "작업일자", nDate);
// 	ds_longNewCon.setColumn(nRow, "사업단", BusinessCD);
	ds_longNewCon.setColumn(nRow, "계약상태", "C01");
	ds_longNewCon.setColumn(nRow, "계약일자", today);
	ds_longNewCon.setColumn(nRow, "보험시작일자", today);
	ds_longNewCon.setColumn(nRow, "납입방법", "월납");
	ds_longNewCon.setColumn(nRow, "수금방법", "자동이체");
	exGrid_longNewCon.setFocus(); 
	exGrid_longNewCon.setCellPos(0);
	exGrid_longNewCon.showEditor(true);
}

// 행삭제
function Tab00_tabpage1_btn_del_onclick(obj:Button,  e:ClickEventInfo) {
	
	var rowType		= ds_longNewCon.getRowType(ds_longNewCon.rowposition);
	
	if (rowType == Dataset.ROWTYPE_INSERT) {
		ds_longNewCon.deleteRow(ds_longNewCon.rowposition);
	} else {
		comSys.showMsg("삭제 할 수 없습니다.","E");
		return;
	}	
}

//사원검색 그리드 엔터키 입력시 검색(퀵뷰)
function Tab00_tabpage1_exGrid_longNewCon_onkeydown(obj:exGrid, e:KeyEventInfo)
{
	var n 			= e.keycode;
	var nameComp	= obj;
	var tooltip		= obj.getCellProperty("body",obj.getCellPos(),"tooltiptext");
	var rowType		= ds_longNewCon.getRowType(ds_longNewCon.rowposition);
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	if( e.ctrlKey && e.keycode == 67 ){
		gfn_CopyToClipboard(obj,"100");
	}
	else if( e.ctrlKey && e.keycode == 86 ){	
		gfn_CopyToClipboard(obj,"200");
	}

	if (n == 13 && rowType == Dataset.ROWTYPE_INSERT && (tooltip == "계약사원" || tooltip == "수금사원")) {
		
		if (tooltip == "계약사원") { 
			ds_longNewCon.setColumn(ds_longNewCon.rowposition,"모집사원코드","");
		}
		if (tooltip == "수금사원") {
			ds_longNewCon.setColumn(ds_longNewCon.rowposition,"수금사원코드","");
		}
			
		gfn_getListPopEmp({
			jumpoCode:sCd_Dept // 점포코드
			,empName:e.fromreferenceobject.text // 사원명(선택입력)
			,empCode:"" // 사원코드(선택입력)
			,posObj:obj // 팝업이 출력될 기준 위치를 설정할 컴퍼넌트
			,formObj:this // 팝업이 생성될 Form
			// ,width: 300 // 팝업크기 - 가로(선택입력)
			// ,height: 200 // 팝업크기 - 세로(선택입력)
			,callbackFn:function(ds){ // 콜백함수, 파라미터로 사원정보 데이터셋 리턴
				if (tooltip == "계약사원") {  
					if(comSys.transNullToEmpty(ds.getColumn(0,"사원코드")) != ""){
						ds_longNewCon.setColumn(ds_longNewCon.rowposition, "모집사원명", comSys.transNullToEmpty(ds.getColumn(0,"사원명")));
						ds_longNewCon.setColumn(ds_longNewCon.rowposition, "모집사원코드", comSys.transNullToEmpty(ds.getColumn(0,"사원코드")));
						ds_longNewCon.setColumn(ds_longNewCon.rowposition, "수금사원명", comSys.transNullToEmpty(ds.getColumn(0,"사원명")));
						ds_longNewCon.setColumn(ds_longNewCon.rowposition, "수금사원코드", comSys.transNullToEmpty(ds.getColumn(0,"사원코드")));
						exGrid_longNewCon.setFocus(); 
						exGrid_longNewCon.setCellPos(6);
						exGrid_longNewCon.showEditor(true);
					}
						return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
				} 
				
				if (tooltip == "수금사원") {  
					if(comSys.transNullToEmpty(ds.getColumn(0,"사원코드")) != ""){
						ds_longNewCon.setColumn(ds_longNewCon.rowposition, "수금사원명", comSys.transNullToEmpty(ds.getColumn(0,"사원명")));
						ds_longNewCon.setColumn(ds_longNewCon.rowposition, "수금사원코드", comSys.transNullToEmpty(ds.getColumn(0,"사원코드")));
						exGrid_longNewCon.setFocus(); 
						exGrid_longNewCon.setCellPos(6);
						exGrid_longNewCon.showEditor(true);
					}
						return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
				}
			}
		});
	}
	
	if (n == 13  && tooltip == "상품명버튼" && rowType == Dataset.ROWTYPE_INSERT) {
		
		var nRow	= ds_longNewCon.rowposition;
		var nSawon	= "";
		var nInsure	= "";
		
		var fRow = ds_IS01_2.findRow("CD_CODE", ds_longNewCon.getColumn(nRow, "보험사코드"));
		var fRowGetCol = comSys.transNullToEmpty(ds_IS01_2.getColumn(fRow, "NM_CODE"));
		
		if (fRowGetCol == "") {
			comSys.showMsg("보험사 입력후에 가능합니다.", "I");
			return;
		}
		
		fn_schPrdName("I", fRowGetCol, ds_longNewCon, "상품명", "상품코드");
	}

	if (n == 13 && tooltip == "계약자명") {	
		fn_moveNext(13, 7);
	}
	if (n == 13 && tooltip == "계약자생년월일") {
		fn_moveNext(13, 8);
	}
	if (n == 13 && tooltip == "계약자휴대폰") {
		fn_moveNext(13, 9);
	}
	if (n == 13 && tooltip == "신상정보동일") {
		fn_moveNext(13, 10);
	}
	if (n == 13 && tooltip == "피보험자명") {
		fn_moveNext(13, 11);
	}
	if (n == 13 && tooltip == "피보험자생년월일") {
		fn_moveNext(13, 12);
	}
	if (n == 13 && tooltip == "피보험자휴대폰") {
		fn_moveNext(13, 13);
	}
	if (n == 13 && tooltip == "보험사") {
		fn_moveNext(13, 15);
	}
	if (n == 13 && tooltip == "증권번호") {
		fn_moveNext(13, 17);
	}
	if (n == 13 && tooltip == "계약일자") {
		fn_moveNext(13, 18);
	}
	if (n == 13 && tooltip == "보험시작일자") {
		fn_moveNext(13, 19);
	}
	if (n == 13 && tooltip == "보험종료일자") {
		fn_moveNext(13, 20);
	}
	if (n == 13 && tooltip == "납입보험료") {
		fn_moveNext(13, 21);
	}
	if (n == 13 && tooltip == "환산보험료") {
		fn_moveNext(13, 22);
	}
	if (n == 13 && tooltip == "납입방법") {
		fn_moveNext(13, 23);
	}
	if (n == 13 && tooltip == "수금방법") {
		fn_moveNext(13, 24);
	}
	if (n == 13 && tooltip == "수납일") {
		fn_moveNext(13, 25);
	}
	if (n == 13 && tooltip == "년납") {
		fn_moveNext(13, 26);
	}
	if (n == 13 && tooltip == "세납") {
		fn_moveNext(13, 27);
	}
	if (n == 13 && tooltip == "계약상태") {
		fn_moveNext(13, 28);
	}
	if (n == 13 && tooltip == "비고") {
		if(comSys.showMsg("입력을 완료하였습니다. 행추가를 더 하시겠습니까?", "Q")) {
			var nRow = ds_longNewCon.addRow();
			ds_longNewCon.setColumn(nRow, "계약상태", "C01");
			ds_longNewCon.setColumn(nRow, "계약일자", today);
			ds_longNewCon.setColumn(nRow, "보험시작일자", today);
			exGrid_longNewCon.setFocus(); 
			exGrid_longNewCon.setCellPos(0);
			exGrid_longNewCon.showEditor(true);
		}
	}
}

//엔터시 함수
function fn_moveNext(nEvent, nNextObj) {
	
	if (nEvent == 13) {
		
		exGrid_longNewCon.setFocus(); 
		exGrid_longNewCon.setCellPos(nNextObj);
		exGrid_longNewCon.showEditor(true);
		
	}
}

//상품명 검색
function Tab00_tabpage1_exGrid_longNewCon_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltip	= obj.getCellProperty("body",e.col,"tooltiptext");
	var rowType	= ds_longNewCon.getRowType(ds_longNewCon.rowposition);

	if (tooltip == "상품명버튼" && rowType == Dataset.ROWTYPE_INSERT) {
		
		var nRow	= ds_longNewCon.rowposition;
		var nSawon	= "";
		var nInsure	= "";
		
		var fRow = ds_IS01_2.findRow("CD_CODE", ds_longNewCon.getColumn(nRow, "보험사코드"));
		var fRowGetCol = comSys.transNullToEmpty(ds_IS01_2.getColumn(fRow, "NM_CODE"));
		
		if (fRowGetCol == "") {
			comSys.showMsg("보험사 입력후에 가능합니다.", "I");
			exGrid_longNewCon.setFocus(); 
			exGrid_longNewCon.setCellPos(13);
			exGrid_longNewCon.showEditor(true);
			return;
		}
		
		fn_schPrdName("I", fRowGetCol, ds_longNewCon, "상품명", "상품코드");
	}
	
	if (tooltip == "계약사원버튼" && rowType == Dataset.ROWTYPE_INSERT) {
		fn_schSawon("contSawon", ds_longNewCon, "", "");
	}
	
	if (tooltip == "수금사원버튼" && rowType == Dataset.ROWTYPE_INSERT) {
		fn_schSawon("sugeumSawon", ds_longNewCon, "", "");
	}
}

/**
* 조회조건 보험사구분 설정
*/
function Tab00_tabpage2_div_search_Radio02_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if (obj.value == "L") {
		
		ds_insureCode00.filter("STR_RELATION2 == 'L'");	//생보만 필터
		ds_insureCode00.deleteRow(ds_insureCode00.findRow("CD_CODE", "ISR100" ));
		
	} else { // if (obj.value == "N")
		
		ds_insureCode00.filter("STR_RELATION2 == 'N'");	//생보만 필터
		ds_insureCode00.deleteRow(ds_insureCode00.findRow("CD_CODE", "ISR200" ));
		
	}
}

function ds_longNewCon_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	if (e.columnid == "신상정보동일") {
		
		if (obj.getColumn(obj.rowposition, "신상정보동일") == 1) {
			obj.setColumn(obj.rowposition, "피보험자"			, obj.getColumn(obj.rowposition, "계약자"));
			obj.setColumn(obj.rowposition, "피보험자_생년월일"	, obj.getColumn(obj.rowposition, "계약자_생년월일"));
			obj.setColumn(obj.rowposition, "피보험자_휴대폰"	, obj.getColumn(obj.rowposition, "계약자_휴대폰"));
			exGrid_longNewCon.setFocus(); 
			exGrid_longNewCon.setCellPos(13);
			exGrid_longNewCon.showEditor(true);
		} else {
			obj.setColumn(obj.rowposition, "피보험자"			, "");
			obj.setColumn(obj.rowposition, "피보험자_생년월일"	, "");
			obj.setColumn(obj.rowposition, "피보험자_휴대폰"	, "");
			exGrid_longNewCon.setFocus(); 
			exGrid_longNewCon.setCellPos(10);
			exGrid_longNewCon.showEditor(true);
		}
	}
	
	
}
