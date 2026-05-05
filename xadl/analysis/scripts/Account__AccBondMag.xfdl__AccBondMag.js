/********************************************************************************
 * Name			: AccBondMag.xfdl
 * Title		: 채권압류관리
 * Desc			: 채권압류관리
 * 작성자		: Y.H.Y
 * 작성일		: 2019.04.23
 * 변경사항	: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode  = "0000000001"; // 회사전체..코드

// 날짜 변수 설정
var today

// 폼명
var frmName = "PayRedemptionF";

 //==== 행 추가 수정시 제어하기 위한 변수
 var bMainUpdate = false; 
 var bDetailUpdate = false;
 var bMainUpdateCnt = 0;
 var bDetailUpdateCnt = 0;
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜

	div_search.cp_monthCal00.setData(today);
	
	//밸리데이션 설정
	exGrid00.valid 			= "사원명|required^사건번호|required^압류상태|required^압류구분|required";
	Div00.exGrid01.valid 	= "압류년월|required^압류구분|required";
	
	//공통코드 설정
	var param = [
		{code:"IS1424", dsName:"ds_seizureStatus",selecttype:"A", targetObj:div_search.Combo00} 	// 압류상태
		,{code:"IS1425", dsName:"ds_seizureGbn",selecttype:"A", targetObj:div_search.Combo01} 		// 압류구분
		,{code:"IS1424", dsName:"ds_seizureStatusGrid",selecttype:"S", targetObj:exGrid00} 			// 압류상태ds_list
		,{code:"IS1425", dsName:"ds_seizureGbnGrid",selecttype:"S", targetObj:exGrid00} 			// 압류구분ds_list
		,{code:"IS1425", dsName:"ds_seizureGbnGridDt",selecttype:"S", targetObj:Div00.exGrid01} 	// 압류구분ds_listDetail
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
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
	var sDate = div_search.cp_monthCal00.getData();
	
	sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	
	ds_list.deleteAll();
	ds_listDetail.deleteAll(); 
	
	ds_input.setColumn(0,"점포코드",sCd_Dept);
	ds_input.setColumn(0,"기준년월",sDate);
	
	fsp_clear();
	fsp_addSearch("10.metlife/account:AccBondMag_01_s", false);

	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, "ds_list=ds_output"			// outDs
		, ""// args
		, "fn_afterSearch"
		, true
	);
	
	ds_listDetail.deleteAll();
}

/**
 * 저장 호출
 */
function fn_save() {
	var sProcGbn = "";
    var sDsGbn = "";
    
    //==== 데이터셋 구분해주기
    if(comSys.isDsUpdateChk(ds_list))
    {	
        sProcGbn = "main";
        sDsGbn	= "M";
        
         if(!comValid.isValid(exGrid00)) return;

        
    }
	else if(comSys.isDsUpdateChk(ds_listDetail))
	{	
		sProcGbn = "detail";
		sDsGbn	= "DT";
		
		if(!comValid.isValid(Div00.exGrid01)) return;
		
	}
    
    //밸리데이션 체크
    var sInds = (sProcGbn == "main") ? "ds_input=ds_list:U" : "ds_input=ds_listDetail:U";    //== 데이터셋 구분해서 넣기
   
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(Base.isEmpty(sProcGbn))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }

	// 밸리데이션 체크
	if(!comValid.isValid(exGrid00)) return;
	if(!comValid.isValid(Div00.exGrid01)) return;
	

	// 저장하시겠습니까 질의
	if(comSys.showMsg("C0001", "Q")) {

		fsp_clear();
		fsp_addSave(
			"10.metlife/account:AccBondMag_01_i"	// insert
			, "10.metlife/account:AccBondMag_01_u"	// update
			, "10.metlife/account:AccBondMag_01_d"	// delete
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
			, sInds			// inDs
			, ""							// outDs
			,"gbn="+sDsGbn	// args
			, "fn_afterSave"
			, false
		);
	}
}

/**
 * 삭제 호출
 */
function fn_delete() {
	
}

/**
 * 엑셀 호출
 */
function fn_excel() {
	var sGrid;						// 그리드명
	var sSheetName = "Sheet1";		// 시트명
	var sFileName = "채권압류내역";	// 파일명
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(exGrid02, sFileName, sSheetName);   
	}   
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	
	if(ds_list.rowcount > 0){
		// 상세정보 행추가, 삭제 제어
		//Div00.btn_03.enable = true;
		//Div00.btn_04.enable = true;
	}
}

/**
 * 상세조회 콜백
 */
function fn_afterSearchDetail(ErrorCode, ErrorMsg) {
	Div00.sta_gridListCnt.text = comSys.getGridRowCntText(ds_listDetail);
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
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
		sDeptCd = "0000000001";  /// 회사전체...
	}
	
	return sDeptCd;
}

/**
 * 사원찾기 / 초기화
 */
function fn_schSawon(actType, nDataset:Dataset, nCode, nName, nBonbu, nBonbuName, nJijum, nJijumName) {
	var oArgs = "";
	var rtn;
    
    if(actType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nCode, rtn[0]);
			nDataset.setColumn(0, nName, rtn[1]);
		}
    } else if(actType == "GI"){ //grid insert
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(nDataset.rowposition, nCode, rtn[0]);		//사원코드
			nDataset.setColumn(nDataset.rowposition, nName, rtn[1]);		//사원명
			nDataset.setColumn(nDataset.rowposition, nBonbu, rtn[5]);		//본부
			nDataset.setColumn(nDataset.rowposition, nBonbuName, rtn[6]);	//본부명
			nDataset.setColumn(nDataset.rowposition, nJijum, rtn[9]);		//지점
			nDataset.setColumn(nDataset.rowposition, nJijumName, rtn[10]);	//지점명
		}
    } else {
		nDataset.setColumn(0, nCode, "");
		nDataset.setColumn(0, nName, "");
    }
}

/**
 * 상세 조회
 */
function fn_searchDetail() {

	var nRow		= ds_list.rowposition;
	var seizureNo	= comSys.transNullToEmpty(ds_list.getColumn(nRow, "압류일련번호"));
	
	if(nRow > -1) {
		fsp_clear();
		fsp_addSearch("10.metlife/account:AccBondMag_02_s", false);

		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input="			// inDs
			, "ds_listDetail=ds_output"			// outDs
			, "압류일련번호="+seizureNo// args
			, "fn_afterSearchDetail"
			, true
		);
	}
}


/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 사원찾기
function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}


// 리스트 클릭 시
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {

	if(bDetailUpdate == false && bDetailUpdateCnt == 0){
		var empCode = ds_list.getColumn(ds_list.rowposition, "사원코드");
		
		//GRID 사원정보 검색
		if(e.col==5 && (ds_list.getRowType(ds_list.rowposition) == 2)){	
			fn_schSawon("GI", ds_list, "사원코드", "사원명", "본부", "본부명", "지점", "지점명");
		}
		
	}
}

// Dataset position 변경 시
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo) {

	fn_searchDetail();
}

// Dataset 레코드 변경 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

// Dataset 레코드 변경 시
function ds_listDetail_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	Div00.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

//채권압류 내역 행추가
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{

	//상세 수정 안된 상태에서 메인 행추가
	if(!comSys.isDsUpdateChk(ds_listDetail)){//(bDetailUpdate == false && bDetailUpdateCnt == 0){
		if(!comValid.isValid(exGrid00)) return;
		
		var monthDay = div_search.cp_monthCal00.getData(); //기준년월
		
		// 오늘날짜 가져오기
		var objDate = new Date();
			
		fv_sDate = objDate.toFormatString("%Y%m%d");
		
		// 기본값 셋팅
		var nRow = ds_list.addRow();
		ds_list.setColumn(nRow, "CHK", "0");
		ds_list.setColumn(nRow, "접수일자", fv_sDate);
		ds_list.setColumn(nRow, "해제일자", fv_sDate);
		ds_list.setColumn(nRow, "지급일자", fv_sDate);
		ds_list.setColumn(nRow, "기준년월", monthDay.substring(0,6)); // 오늘날짜 셋팅
		bMainUpdate = true;
		bMainUpdateCnt++;
		
		// 상세정보 행추가, 삭제 제어
		//Div00.btn_03.enable = false;
		//Div00.btn_04.enable = false;
		
		
	}else {
		comSys.showMsg("상세수정중 메인 행추가 불가", "I");
		return false;
	}
}

//채권압류 내역 행삭제
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	//상세 수정 안된 상태에서 메인 행삭제
	if(!comSys.isDsUpdateChk(ds_listDetail)){
		ds_list.enableevent = false;
		ds_list.deleteRow(ds_list.rowposition);
		ds_list.enableevent = true;
		bMainUpdateCnt--;
		
		if(ds_list.rowcount == 0){
			// 상세정보 행추가, 삭제 제어
			//Div00.btn_03.enable = false;
			//Div00.btn_04.enable = false;
			
			//ds_listDetail.deleteAll();
			return false;
		}
		
		if(ds_list.rowcount > 0 && ds_list.getRowType(ds_list.rowposition) == "1"){
			// 상세정보 행추가, 삭제 제어
			//Div00.btn_03.enable = true;
			//Div00.btn_04.enable = true;
		}else{
			// 상세정보 행추가, 삭제 제어
			//Div00.btn_03.enable = false;
			//Div00.btn_04.enable = false;
		}
	}else {
		comSys.showMsg("상세수정중 메인 행삭제 불가", "I");
		return false;
	}
}

//상세 행추가
function Div00_btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	if(!comSys.isDsUpdateChk(ds_list)){
		bDetailUpdate = true;
		bDetailUpdateCnt++;
		
		var monthDay = div_search.cp_monthCal00.getData(); //기준년월
		var seizureNo = ds_listDetail.getColumn(ds_listDetail.rowposition, "압류일련번호");
		var bonbu = ds_listDetail.getColumn(ds_listDetail.rowposition, "압류일련번호");
			
		// 오늘날짜 가져오기
		var objDate = new Date();
			
		fv_sDate = objDate.toFormatString("%Y%m%d");

		// 기본값 셋팅
		var nRow = ds_listDetail.addRow();
		ds_listDetail.setColumn(nRow, "처리일자", fv_sDate);
		ds_listDetail.setColumn(nRow, "압류년월", monthDay.substring(0,6)); // 오늘날짜 셋팅
		ds_listDetail.setColumn(nRow, "압류일련번호", ds_list.getColumn(ds_list.rowposition, "압류일련번호"));
		ds_listDetail.setColumn(nRow, "본부", ds_list.getColumn(ds_list.rowposition, "본부"));
		ds_listDetail.setColumn(nRow, "본부명", ds_list.getColumn(ds_list.rowposition, "본부명"));
		ds_listDetail.setColumn(nRow, "지점", ds_list.getColumn(ds_list.rowposition, "지점"));
		ds_listDetail.setColumn(nRow, "지점명", ds_list.getColumn(ds_list.rowposition, "지점명"));
		ds_listDetail.setColumn(nRow, "사원코드", ds_list.getColumn(ds_list.rowposition, "사원코드"));
		ds_listDetail.setColumn(nRow, "사원명", ds_list.getColumn(ds_list.rowposition, "사원명"));
		bMainUpdate = true;
	}else {
		comSys.showMsg("메인수정중 상세 행추가 불가", "I");
		return false;
	}

}

function Div00_btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	if(!comSys.isDsUpdateChk(ds_list)){
		bDetailUpdate = false;
		if(ds_listDetail.rowcount > 0){
			bDetailUpdateCnt--;
			ds_listDetail.deleteRow(ds_listDetail.rowposition);
		}else {
			bDetailUpdateCnt = 0;
		}
	}else {
		comSys.showMsg("메인수정중 상세 행삭제 불가", "I");
		return false;
	}
	
}

/**
 * 상세 행 추가or 수정시 제어
 */
function ds_list_canrowposchange(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	if(comSys.isDsUpdateChk(ds_listDetail)==true){ 
		comSys.showMsg("상세 수정중 메인으로 이동 불가", "I");
		return false;
	}
	
}

/**
 * 메인 행 추가 or 수정시 제어
 */
function ds_listDetail_canrowposchange(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	if(comSys.isDsUpdateChk(ds_list)==true){ 
		comSys.showMsg("메인수정중 상세로 이동 불가", "I");
		return false;
	}
}


function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	
}
