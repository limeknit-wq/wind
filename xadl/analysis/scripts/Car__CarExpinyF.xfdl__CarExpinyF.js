/********************************************************************************
 * Name			: CarExpinyF.xfdl
 * Title		: 자동차 만기리스트
 * Desc			: 자동차 - 만기리스트
 * 작성자		: 임준용
 * 작성일		: 2017.09.11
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
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

var gv_sawon_level = gds_userInfo.getColumn(0,'권한코드');
var gv_bonbu_code  = gds_userInfo.getColumn(0,'사업단');
var gv_bonbu_name  = gds_userInfo.getColumn(0,'사업단명');
var gv_jisa_code   = gds_userInfo.getColumn(0,'본부');
var gv_jisa_name   = gds_userInfo.getColumn(0,'본부명');
var gv_jijum_code  = gds_userInfo.getColumn(0,'지점');
var gv_jijum_name  = gds_userInfo.getColumn(0,'지점명');
var gv_EmpCode     = gds_userInfo.getColumn(0,'사원코드');
var gv_EmpName     = gds_userInfo.getColumn(0,'사원명');
var gv_orgLevelCode = gds_userInfo.getColumn(0,'조직권한코드');

var fv_OrgAuthCode = comSys.getUserInfo('조직권한코드');

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
 function form_onload(obj:Form, e:LoadEventInfo)
{	
	gfn_loadForm(obj);
	
	var strConvertLevel = gv_sawon_level.toUpperCase();
    
    if(strConvertLevel == "FP" || strConvertLevel == "개인"){
        strConvertLevel = "FC";
    }
    
    // 2025.11.06 유정목 : 강현미 팀장 요청, [지점/센터(팀)/팀/FC] CSV 다운로드 제한 요청
	trace("조직권한코드 : " + Number(fv_OrgAuthCode));
	
	if(Number(fv_OrgAuthCode) > 2) {
		div_search.btn_CSV.visible = false; // CSV   버튼 숨김 처리
	} // End of if
    
    // FC 인 경우 본인것만 조회
    if(strConvertLevel == "FC" || gv_orgLevelCode >= "99"){
        div_search.edt_empCode.value = gv_EmpCode;
        div_search.edt_empName.value = gv_EmpName;
        div_search.btn_fndsawon.enable = false;
        div_search.btn_clearEmp.enable = false;
    } // End of if
}
 
 /*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/

/**
 * 조회
*/
function fn_search(){
    fn_select("searchList","ds_list");
}

function fn_excel(){
	fn_excelDown("자동차만기현황", grd_list);
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/

// transaction callback
function fn_callback(strSvcID, nErrorCode, strErrorMag){
    if("searchList" == strSvcID){
        if(0 < nErrorCode){
            alert(strMsgSpace+"조회실패 : "+strErrorMag);
            return;
        }
        
        grd_list.binddataset = ds_list;
    }
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

// 조회
function fn_select(strSvcId, strDsName){
    var strUrl = gPATH_CAR+"select_carExpiny_split.jsp";
    var strUrlParam = ""; // jsp requst param
    var strInputDsList = ""; // input data
    var strOutputDsList = strDsName+"=ds_out"; // output data
    var strValueList = ""; // transaction param
    var strCallbackName = "fn_callback"; // callback
    var bAsync = true; // 동기화 여부 - true : 비동기화, false : 동기화
    
    var jCd = fn_ogranLastVal(); // 점포코드
    var sawonCd = comSys.transNullToEmpty(div_search.edt_empCode.value); //수금사원코드
    
    var strFilter1 = comSys.transNullToEmpty(div_search.cmb_filter.value); // 조회조건1
    var strFilter2 = comSys.transNullToEmpty(div_search.edt_filter.value); // 조회조건2

    // 검색조건 1이 없는 경우 검색조건 2 무시
    if(strFilter1 == ""){
        strFilter2 = "";
    }
    
    switch(strSvcId){
        case "searchList": // 리스트 조회
            var firstcount = 100;
            var nextcount = 1000;
            var totalcount = 1000000;
            
            // FirstRow
            ds_list.firefirstcount = firstcount;
            ds_list.firenextcount = nextcount;
            
            strValueList = "First="+firstcount
                            +" Next="+nextcount
                            +" Count="+totalcount;
        
            strUrlParam = "jCd="+jCd
                            +"&sawonCd="+sawonCd
                            +"&empCd="+gv_EmpCode
                            +"&filter1="+strFilter1
                            +"&filter2="+strFilter2
                            +"&month="+div_search.rdo_searchMonth.value;
                  
            grd_list.binddataset = null;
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

// 사원 검색 팝업
// strId : 팝업 callback Id
function fn_openSawonPopup(){
    var rtn = comSys.openPopup(
                    "Insaorg::SawonList_p01.xfdl"
                    ,"fndsawon"
                    ,null
              );
              
    // 값이 없는 경우
    if(Base.isEmpty(rtn)) {
        return;
    }

    // 후처리
    div_search.edt_empCode.value = rtn[0]; 
    div_search.edt_empName.value = rtn[1]; 
}

// 엑셀다운로드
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

/*===============================================================================
* 7.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

// 리스트 조회 - 검색조건 엔터
function div_search_edt_filter_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13){
        fn_search();
	}
}

function Grid01_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var nCurRow = 0;
	var treeStatus = 0; 
	var objDs = this[obj.binddataset];
 	var nSx = 29;
	var nEx = 45;
	var nRow = e.row; // this row
	var nLvl = objDs.getColumn(nRow, "레벨");	 //this row의 레벨을 가져옴
    var strSawonCode = objDs.getColumn(nRow, "사원코드");
	var childRow = obj.getTreeChildRow(objDs.rowposition, 0, true);	
	
	if (strSawonCode != ''){
	} else {
	} //end of if~else
	
    var objDs = this[obj.binddataset];
	if (this.treeStatus == 1) 
	{
		this.treeStatus = 0;
		return;
	} 
	//var childRow = obj.getTreeChildRow(objDs.rowposition, 0, true);

	// 자식 노드가 존재할 경우
	if (childRow >= 0) 
	{
		var gridRow = obj.getTreeRow(objDs.rowposition);
		if (obj.isTreeCollapsedRow(childRow, true)) 
		{
			obj.setTreeStatus(gridRow, true);
		}
		else 
		{
			obj.setTreeStatus(gridRow, false);
		}
	}
	this.treeStatus = 0; 
}

// 수금사원 초기화
function div_search_btn_clearEmp_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_empCode.value = "";
	div_search.edt_empName.value = "";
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

// 상세팝업
function grd_list_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
    fds_list.filter("currow == "+ds_list.rowposition+"");
    var oArgs = {popDs:fds_list};
    
    var rtn = comSys.openPopup(
                    "Car::popCarContractUpdateF.xfdl"
                    ,"popCarContractUpdateF"
                    ,oArgs
              );
}

function fn_csv(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
		var ds = ds_list;
		var formTitle = form.titletext;
		gfn_excel_down_csv(formTitle,ds);
	}
}
