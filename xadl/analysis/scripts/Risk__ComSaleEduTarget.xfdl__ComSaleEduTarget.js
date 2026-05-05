/********************************************************************************
 * Name			: RMSResultF.xfdl
 * Title		: RMS 결과 조회
 * Desc			: RMS 결과 조회
 * 작성자		: JM,Oh
 * 작성일		: 2017.11.27
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = "0000000000"; // 회사전체..코드
  
// 조직변수 1~10개 생성...   
var fv_deptCode01 = "";
var fv_deptCode02 = "";
var fv_deptCode03 = "";
var fv_deptCode04 = "";
var fv_deptCode05 = "";
var fv_deptCode06 = "";
var fv_deptCode07 = "";
var fv_deptCode08 = "";
var fv_deptCode09 = "";
var fv_deptCode10 = "";

var fv_fspGroup = "10.metlife/"
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
// 화면 온로드 이벤트
function fn_onload(obj:Form, e:LoadEventInfo) { 
	gfn_loadForm(obj); 
	
	 //공통코드 설정
	var param = [
				  {code:"IS01", dsName:"ds_IS01",selecttype:"A",targetObj:div_search.Combo01}
				 // , {code:"IS98", dsName:"ds_IS98", targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"특별위촉여부", edit:false}  
				 // , {code:"IS139", dsName:"ds_IS139", targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"계약상태", edit:false}  
				 
		];

		
	//공통코드 가져오기
	gfn_comCode(param);	
	
 
	// 밸리데이션 설정
	Tab00.tabpage1.grd_list.valid = "대상년도|required^협회고유번호|required";
	
	//날짜설정
	var today = Base.date.getDate();
	var fv_LastYearDate = Base.date.addMonth(today, -12);
	var fv_ThisYear = today.substring(0,4);
	var fv_ThisYear = today.substring(0,4);
	div_search.cp_yearCal00.setData(fv_LastYearDate.substring(0,4));
	//버튼권한
	if(gv_orgAuthCode == '00'){
		btn_excel.enable = true;
	}
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
// 조회 호출
function fn_search() {

	if (Tab00.tabindex == 0){
		var ds = ds_list;
		var dsNm = 'ds_list';
	}
	else if (Tab00.tabindex == 1){
		if(gv_orgAuthCode <> '00'){
			alert("조회 불가 화면입니다.");
			return;
		}
		var ds = ds_list2;
		var dsNm = 'ds_list2';
	}
	else if (Tab00.tabindex == 2){
		if(gv_orgAuthCode <> '00'){
			alert("조회 불가 화면입니다.");
			return;
		}
		var ds = ds_list3;
		var dsNm = 'ds_list3';
	}

	var nSawonCd	= comSys.transNullToEmpty(div_search.edt_sawonCD.value);
	var sYear	= comSys.transNullToEmpty(div_search.cp_yearCal00.getData());
	var nDeptCD	= fn_ogranLastVal(); // 선택한 최종조직코드
//  
	ds_input.clearData();
	var nRow = ds_input.addRow();
 
    ds_input.setColumn(nRow,"점포코드",nDeptCD);
    ds_input.setColumn(nRow,"사원코드",nSawonCd);
    ds_input.setColumn(nRow,"대상년도",sYear);
    
	fsp_clear();
	fsp_addSearch(fv_fspGroup+"risk:ComSaleEduTarget_s", false);
	//fsp_addSearch("risk:RiskJisa_Pay_YYMM", false);
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		,  dsNm+"=ds_output"			// outDs 
		, "tabindex="+Tab00.tabindex	// args
		, "fn_afterSearch"
		, true
	);
}

// 저장 호출
function fn_save() {

	if(Tab00.tabindex == 0){
		dsNm = "ds_list";
		ds = ds_list;
		grid = Tab00.tabpage1.grd_list;
	}
	else if(Tab00.tabindex == 1){
		dsNm = "ds_list2";
		ds = ds_list2;
		grid = Tab00.tabpage2.grd_list;
	}
	else {
		return;
	}
	
	if(!comValid.isValid(grid)) return;
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds)){
        comSys.showMsg("I0010","I");
        return;
    }
	if(!comSys.showMsg("C0001", "Q")) return;
	fsp_clear();
	fsp_addSave(
		fv_fspGroup+"risk:ComSaleEduTarget_IU"	// insert
		, fv_fspGroup+"risk:ComSaleEduTarget_IU"	// update
		, fv_fspGroup+"risk:ComSaleEduTarget_D"	// delete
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
		, "ds_input="+dsNm+":U"	// inDs
		, ""						// outDs
		, "tabindex="+Tab00.tabindex		// args
		, "fn_afterSave"
		, false
		, false
		, false
	);

}
//매칭처리
function fn_Match(obj:Button,  e:ClickEventInfo)
{
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list2)){
        comSys.showMsg("I0010","I");
        return;
    }
	if(!comSys.showMsg("C0001", "Q")) return;
	fsp_clear();
	fsp_addSave(
		fv_fspGroup+"risk:ComSaleEduTarget_Match"	// insert
		, fv_fspGroup+"risk:ComSaleEduTarget_Match"	// update
		, ""	// delete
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
		, "ds_input=ds_list2:U"	// inDs
		, ""						// outDs
		, ""		// args
		, "fn_afterSave"
		, false
		, false
		, false
	);
}
// 출력 호출
function fn_print() {
	this.print(false);
}

// 엑셀 다운로드 호출
function fn_excel() {
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(Tab00.tabpage1.grd_list, "", "Sheet1", false);
	}
}
function fn_excel_blank() {
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(grd_list_blank, "", "Sheet1", false);
	}
}
/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
// 조회 콜백
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	
	ds_list.rowposition = -1;
	 
	
}

/**
* 저장 콜백
**/
function fn_afterSave(ErrorCode, ErrorMsg, TrId) {

	if(ErrorCode > -1) {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}


/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/

// 선택된 조직 최종값
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}

	if(sDeptCd == "") {
		sDeptCd = "0000000000";  /// 회사전체...
	}
	
	return sDeptCd;
}
 
// 사원찾기 / 초기화
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			div_search.edt_sawonNM.value = rtn[1];
			div_search.edt_sawonCD.value = rtn[0];
		}
    } 
    else if(nActType == "G") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		nDataset.setColumn(nDataset.rowposition, nSawonCD, rtn[0]);
		nDataset.setColumn(nDataset.rowposition, nSawonNM, rtn[1]);     
		nDataset.setColumn(nDataset.rowposition, '사업단명', rtn[46]);
		nDataset.setColumn(nDataset.rowposition, '본부명', rtn[6]);
		nDataset.setColumn(nDataset.rowposition, '지점명', rtn[10]);
		nDataset.setColumn(nDataset.rowposition, '센터명', rtn[62]);
		nDataset.setColumn(nDataset.rowposition, '팀명', rtn[12]);
		nDataset.setColumn(nDataset.rowposition, '협회고유번호', rtn[65]);
    }
    else if(nActType == "M") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		nDataset.setColumn(nDataset.rowposition, nSawonCD, rtn[0]);
		nDataset.setColumn(nDataset.rowposition, nSawonNM, rtn[1]);
		var sOriginalNB = nDataset.getColumn(nDataset.rowposition,"최초협회고유번호");
		if (rtn[65] <> sOriginalNB){
			if(!Base.isEmpty(rtn[65])){
// 				if(comSys.showMsg("기존에 업로드된 협회고유번호와 사원정보의 협회고유번호가 다릅니다. 덮어씌우시겠습니까?\n"
// 				+"주의 : 사원정보에는 반영되지 않습니다.", "Q")){
				if(comSys.showMsg("기존에 업로드된 협회고유번호와 사원정보의 협회고유번호가 다릅니다. 덮어씌우시겠습니까?", "Q")){
					nDataset.setColumn(nDataset.rowposition, '협회고유번호', rtn[65]);
				};
			}
			else if(Base.isEmpty(rtn[65])){
				comSys.showMsg("사원정보에 등록된 고유번호가 없습니다.", "E");
				nDataset.setColumn(nDataset.rowposition, '협회고유번호', sOriginalNB);
				
			}
			
			
		}
    }
    else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// add/ del
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.addRow();
}

/**
* 사업단/지점 정보 행삭제
**/
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	if(Tab00.tabindex == 0){
		var ds = ds_list;
	}
	else if(Tab00.tabindex == 1){
		var ds = ds_list2;
	}
	var choice_count = 0;
    for(var i = 0; i < ds.getRowCount(); i++){
		
		if(ds.getColumn(i,"CHK") == "1"){	
			
			choice_count++;
		}
		
    }
    
    if(choice_count == 0){
		ds.enableevent = false;
		ds.deleteRow(ds.rowposition);
		ds.enableevent = true;
			
		return false;
	} 
	else {
	
		for(var i=ds.getRowCount(); i>= 0; i--) {
			if(ds.getColumn(i,"CHK") == "1"){
				ds.deleteRow(i);
			}
		}
		//for문
	}

    comSys.showMsg(choice_count+"건이 삭제되었습니다. 저장해야 완전히 반영됩니다.","I");
}


// 사원 찾기
function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}

//엑셀업로드
function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	
	ds_list.deleteAll();
	ds_list.clearData();
	ds_list_up.deleteAll();
	ds_list_up.clearData();
	//ds_se_upload.updatecontrol = false;
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    //this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, ds_list_up.name, 1, 1, 0, 3] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
	Tab00.tabpage1.grd_list.redraw(true);	 
	ds_list_up.enableevent = true;
	//ds_list.copyData(ds_list_excelUp);
	for (var i=0; i<ds_list_up.getRowCount(); i++) {
		var nRow=ds_list.addRow();
		ds_list.copyRow(i,ds_list_up,nRow);
	}   
// 	
// 	
	
    //this.setWaitCursor(false, true);
    sta_gridListCnt.text = comSys.getGridRowCntText(ds_list_up);
}


function grd_list_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	if (Tab00.tabindex == 0){
		var toolTiptext = Tab00.tabpage1.grd_list.getCellProperty("body",e.cell,"tooltiptext");
	}
	if (Tab00.tabindex == 1){
		var toolTiptext = Tab00.tabpage2.grd_list.getCellProperty("body",e.cell,"tooltiptext");
	}
	if(toolTiptext == "사원찾기"){
		fn_schSawon("G", ds_list, "사원코드", "사원명");
	}
	if(toolTiptext == "매칭"){
		fn_schSawon("M", ds_list2, "사원코드", "사원명");
	}
	
}


//탭변경시
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	if(e.postindex == 0){
	
		btn_02.visible= true;
		btn_03.visible= true;
	}
	if(e.postindex == 1){
	
		btn_02.visible= false;
		btn_03.visible= true;
	}
	if(e.postindex == 2){
	
		btn_02.visible= false;
		btn_03.visible= false;
	}
}
