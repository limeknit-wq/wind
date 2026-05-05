/********************************************************************************
 * Name			: CarEstimateGrpList.xfdl
 * Title		: 자동차 비교견적조회
 * Desc			: 자동차 비교견적조회
 * 작성자		: 임준용
 * 작성일		: 2018.06.04
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var gPATH_CAR = "FSPService::Car/"+gv_DB+"/";

var strMsgSpace = "    ";
var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = '0000000001'; // 회사전체..코드

var today = Base.date.getDate(); // 오늘
var preDay = Base.date.addMonth(today, -1); // 1개월 전
var nxtYear = Base.date.addMonth(today, 12); // 1년전

var gv_sawon_level = gds_userInfo.getColumn(0,'권한코드');
var gv_bonbu_code  = gds_userInfo.getColumn(0,'본부');
var gv_bonbu_name  = gds_userInfo.getColumn(0,'본부명');
var gv_jisa_code   = gds_userInfo.getColumn(0,'지사');
var gv_jisa_name   = gds_userInfo.getColumn(0,'지사명');
var gv_jijum_code  = gds_userInfo.getColumn(0,'지점');
var gv_jijum_name  = gds_userInfo.getColumn(0,'지점명');
var gv_EmpCode     = gds_userInfo.getColumn(0,'사원코드');
var gv_EmpName     = gds_userInfo.getColumn(0,'사원명');
var gv_orgLevelCode = gds_userInfo.getColumn(0,'조직권한코드');

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/

function form_load(obj:Form, e:LoadEventInfo)
{
    gfn_loadForm(obj); // 필수
    
    var strConvertLevel = gv_sawon_level.toUpperCase();
    
    if(strConvertLevel == "FP" || strConvertLevel == "개인"){
        strConvertLevel = "FC";
    }
    
    // FC 인 경우 본인것만 조회
    if(strConvertLevel == "FC" || gv_orgLevelCode >= "99"){
        div_search.edt_empCode.value = gv_EmpCode;
        div_search.edt_empName.value = gv_EmpName;
        div_search.btn_fndsawon.enable = false;
        div_search.btn_clearEmp.enable = false;
    }
    
    try{
        fn_select("searchComCode", "ds_insuType");
    }catch(error){}
    
    div_search.cmb_filter.value = "피보험자명";
    div_search.edt_filter.enable = true;
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/

// 비교견적리스트 조회
function fn_search(){
	fn_select("searchList", "ds_list");
}

// 엑셀다운로드
function fn_excel(){
	fn_excelDown("자동차비교견적리스트", grd_list);
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/

// transaction callback
function fn_callback(strSvcID, nErrorCode, strErrorMag){
    if(nErrorCode < 0){
        alert(strMsgSpace+"조회실패:"+strErrorMag);
        return;
    }
    
    switch(strSvcID){
        case "searchComCode" : // 공용코드 조회
            // 이륜차,영업용 삭제
            ds_insuType.deleteRow(0);
            ds_insuType.deleteRow(0);
            ds_insuType.deleteRow(0);
            
            ds_insuType.insertRow(0);
            ds_insuType.setColumn(0, "상세코드", "");
            ds_insuType.setColumn(0, "상세명칭", "전체");
            div_search.cmb_bohumKind.index = 0;
            break;
        case "searchList" :
            grd_list.binddataset = ds_list; // 그리드 속도계선을 위해 바인딩해제 - 해제된 바인딩 제설정
            break;
        default :
            break;
    } // End of switch
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

// 조회
function fn_select(strSvcId, strDsName){
    var strUrl = gPATH_CAR + "select_carEstimate_split.jsp";
    var strUrlParam = ""; // jsp requst param
    var strInputDsList = ""; // input data
    var strOutputDsList = strDsName+"=ds_out"; // output data
    var strValueList = ""; // transaction param
    var strCallbackName = "fn_callback"; // callback
    var bAsync = true; // 동기화 여부 - true : 비동기화, false : 동기화
    
    var div = div_search;
    var strStartDate = comSys.transNullToEmpty(div.cp_sDate.getData()[0]); // 시작일자
    var strEndDate = comSys.transNullToEmpty(div.cp_sDate.getData()[1]); // 종료일자
    var strBohumKind = comSys.transNullToEmpty(div.cmb_bohumKind.value); // 보험종목
    var strFilter1 = comSys.transNullToEmpty(div.cmb_filter.value); // 조회조건1
    var strFilter2 = comSys.transNullToEmpty(div.edt_filter.value); // 조회조건2
    var strSuEmpCode = comSys.transNullToEmpty(div.edt_empCode.value); // 수금사원코드
    
    // 검색조건 1이 없는 경우 검색조건 2 무시
    if(strFilter1 == ""){
        strFilter2 = "";
    }
    
    switch(strSvcId){
        case "searchComCode" : 
            strUrl = gPATH_CAR+"select_carComCode.jsp";
            strValueList = "gbn=comCode masterCode=00019";
            break;
        case "searchList" : // 견적리스트 - 대용량 데이터 조회를 위한 FirstRow 방식 사용
            var strJCode = fn_ogranLastVal(); // 점포코드
            
            var firstcount = 100;
            var nextcount = 1000;
            var totalcount = 1000000;
            
            // FirstRow
            ds_list.firefirstcount = firstcount;
            ds_list.firenextcount = nextcount;
            
            strValueList = "First="+firstcount
                            +" Next="+nextcount
                            +" Count="+totalcount;
        
            strUrlParam = "gbn=listReq"
                          +"&startDate="+strStartDate
                          +"&endDate="+strEndDate
                          +"&empCode="+gv_EmpCode
                          +"&suEmpCode="+strSuEmpCode
                          +"&bohumKind="+strBohumKind
                          +"&filter1="+strFilter1
                          +"&filter2="+strFilter2
                          +"&jCode="+strJCode;
            grd_list.binddataset = null; // 그리드 속도계선을 위해 바인딩해제
            break;
        default : return;
    } // End of switch
                  
    if(strUrlParam == ""){
        strUrl = strUrl+"?cmpNam="+gv_DB;
    }else{
        strUrl = strUrl+"?"+strUrlParam+"&cmpNam="+gv_DB;
    }
    
    transaction(strSvcId, strUrl, strInputDsList, strOutputDsList, strValueList, strCallbackName, bAsync);
}

// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal(){
    var aData = div_search.exOrg_dept.getData();
    var sDeptCd = "";

    for(var i=0; i<aData.length; i++){
        if(!Base.isEmpty(aData[i].code)){
            sDeptCd = aData[i].code;
        } // End of if
    } // End of for
    
    if(Base.isEmpty(sDeptCd)){
        sDeptCd = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
    }
    
    return sDeptCd;
}

function fn_excelDown(jeName, gridNam) {
	//ExportItem 삭제 방법1
	var nCnt = ExportObject.clear();

    //trace("gridNam ==>"+gridNam.getCurFormatString());
	ExportObject.exporttype = ExportTypes.EXCEL;
	
	var sheetName = jeName;
	//var sheetName = "테스트";
	
	var fileName = jeName + ".xlsx";
	
	ExportObject.activepagename = sheetName;	
	ExportObject.exportfilename = fileName;
	ExportObject.exportopenmode = "overwrite";
	
	var ret = ExportObject.addExportItem(ExportItemTypes.GRID, gridNam, sheetName+"!A1", "allband");
	//ExportObject.addExportItem(ExportItemTypes.GRID, gridNam, sheetName + "!A1", "allband", "allrecord", "suppress", "none", "background", "font", "both");
	
	ExportObject.exporteventtype = "itemrecord";
	ExportObject.exportuitype = "exportprogress";
	ExportObject.exportmessageprocess = "%d 항목을 출력중입니다. %d/%d";

	ExportObject.export();
}

/*===============================================================================
* 6.사용자 EVENT 영역
*=============================================================================*/

// 사원검색팝업
function fn_btn_open_popup_onclick(obj:Button,  e:ClickEventInfo)
{
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl","findSawon",null);
    
    // 값이 없는 경우
    if(Base.isEmpty(rtn)) {
        return;
    }
    
    // 후처리
    div_search.edt_empCode.value = rtn[0]; 
    div_search.edt_empName.value = rtn[1]; 
}

// 관리사원 입력값 초기화
function fn_clearEmp_onclick(obj:Button,  e:ClickEventInfo)
{
	var div = div_search;
	
    div.edt_empCode.value = "";
    div.edt_empName.value = "";
}

/*===============================================================================
* 7.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

// 엔터키 조회
function div_search_edt_filter_onkeydown(obj:Edit, e:KeyEventInfo)
{
    if(e.keycode == 13){
        fn_select("searchList", "ds_list");
    }
}

// 조직으로 조회
function grd_sawon_oncellclick(obj:Grid, e:GridClickEventInfo)
{
    var objDs = this[obj.binddataset];
	
	var nRow = e.row; // this row
	
	var nLvl = objDs.getColumn(nRow, "레벨");	 //this row의 레벨을 가져옴
    var strSawonCode = objDs.getColumn(nRow, "사원코드");
	var childRow = obj.getTreeChildRow(objDs.rowposition, 0, true);
 
	if(childRow >= 0) {
		var gridRow = obj.getTreeRow(objDs.rowposition);

		if(obj.isTreeCollapsedRow(childRow, true)) {
			obj.setTreeStatus(gridRow, true);
		} else {
			obj.setTreeStatus(gridRow, false);
		} //end of if~else
	} //end of if

	fn_select("searchList", "ds_list");
}

// 상세팝업
function grd_list_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var type = obj.getCellProperty("body",e.cell,"displaytype");
	var bindDs = this[obj.binddataset];
	var state = comSys.transNullToEmpty(bindDs.getColumn(e.row,"상태"));
	
	var nRow = bindDs.rowposition;
	var objPopParam = null; // 팝업파라미터
	var rtn = null; // 팝업
	
	if(type != "button"){
        return false;
	}
	
	if(!(state == "신청" || state == "완료")){
        return false;
	}
	
	objPopParam = {
            strPopupId: "CarEstimateF"
    }; // 팝업 파라미터
	
	switch(state){
        case "신청" :
            objPopParam.popType = "M_REQ";
            objPopParam.popInsuKind = comSys.transNullToEmpty(bindDs.getColumn(nRow,"보험종목"));
            objPopParam.popInsuerd = comSys.transNullToEmpty(bindDs.getColumn(nRow,"피보험자명"));
            objPopParam.popInsuerdNo = comSys.transNullToEmpty(bindDs.getColumn(nRow,"피보험자번호"));
            objPopParam.popCarNumber = comSys.transNullToEmpty(bindDs.getColumn(nRow,"차량번호"));
            objPopParam.popStartDate = comSys.transNullToEmpty(bindDs.getColumn(nRow,"보험시작일자"));
            objPopParam.popEndDate = comSys.transNullToEmpty(bindDs.getColumn(nRow,"보험종료일자"));
            objPopParam.popReqEmpCode = comSys.transNullToEmpty(bindDs.getColumn(nRow,"신청사원코드"));
            objPopParam.popReqEmpName = comSys.transNullToEmpty(bindDs.getColumn(nRow,"신청사원명"));
            objPopParam.popReqSeq = comSys.transNullToEmpty(bindDs.getColumn(nRow,"신청번호"));
            break;
        case "완료" :
            objPopParam.popType = "M_UPDATE";
            objPopParam.popCarNumber = comSys.transNullToEmpty(bindDs.getColumn(nRow,"차량번호"));
            objPopParam.popEstDate = comSys.transNullToEmpty(bindDs.getColumn(nRow,"비교견적일자"));
            objPopParam.popEstNumber = comSys.transNullToEmpty(bindDs.getColumn(nRow,"비교견적번호"));
            break;
        default : 
            return false;
	}
	
	rtn = comSys.openPopup(
        "Car::popCarEstimateUpdateF.xfdl"
        ,objPopParam.strPopupId
        ,objPopParam
    );
}

// 검색조건 1 변경 시
function div_search_cmb_filter_canitemchange(obj:Combo, e:ItemChangeEventInfo)
{
	var strVal = e.postvalue;
	
	if(strVal == ""){
        div_search.edt_filter.enable = false;
        return;
	}else{
        div_search.edt_filter.enable = true;
	} // End of if-else
	
	switch(strVal){
        case "설계사원코드" : // 설계사원코드 선택 시 사원검색 팝업 호출
            div_search.btn_fndsawon3.click();
            break;
        default :
            break;
	} // End of switch
}
