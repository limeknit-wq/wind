/********************************************************************************
 * Name			: IAAGoodHisPgm.xfdl
 * Title		: 보험상품비교
 * Desc			: 보험상품비교
 * 작성자		: 임준용
 * 작성일		: 2017.12.19
 * 변경사항	:  
	
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var strMsgSpace = "    ";
var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = '0000000001'; // 회사전체..코드

// 전역변수 -----------------------------------------------------------------------
var FV_MSG_SPC = "";

var FV_TO_DAY = Base.date.getDate()(); // 당일
var FV_S_DAY  = Base.date.getDate()(); // 당월01

var FV_SAWON_LEVEL = gds_userInfo.getColumn(0,'권한코드');
var FV_BONBU_CODE  = gds_userInfo.getColumn(0,'본부');
var FV_BONBU_NAME  = gds_userInfo.getColumn(0,'본부명');
var FV_JISA_CODE   = gds_userInfo.getColumn(0,'지사');
var FV_JISA_NAME   = gds_userInfo.getColumn(0,'지사명');
var FV_JIJUM_CODE  = gds_userInfo.getColumn(0,'지점');
var FV_JIJUM_NAME  = gds_userInfo.getColumn(0,'지점명');
var FV_TEAM_CODE   = gds_userInfo.getColumn(0,'팀');
var FV_TEAM_NAME   = gds_userInfo.getColumn(0,'팀명');
var FV_EMP_CODE    = gds_userInfo.getColumn(0,'사원코드');
var FV_EMP_NAME    = gds_userInfo.getColumn(0,'사원명');

var fv_Today, fv_FToday, fv_LToday;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
function fn_onload(obj:Form, e:LoadEventInfo) {
    gfn_loadForm(obj);
    
    // FC 인 경우 본인것만 조회
    if(gv_orgAuthCode == "99") {
        div_top.edt_empCode.value	= FV_EMP_CODE;
        div_top.edt_empName.value	= FV_EMP_NAME;
        div_top.btn_fndsawon.enable	= false;
        div_top.btn_clearEmp.enable	= false;
    }
    
	// 공통코드 설정
	var param = [
		{code:"IS01", dsName:"ds_insu", selecttype:"A", targetObj:div_top.cmb_insu} // 원수사..생손보포함해서..
	];
	
	gfn_comCode(param);
	
	fv_Today	= Base.date.getDate();
	fv_FToday	= Base.date.getFirstDate(fv_Today);
	fv_LToday	= fv_Today.substring(0, 6) + Base.date.getLastDayOfMonth(fv_Today);
	
	div_top.cp_sDate.setData([fv_FToday, fv_Today]);
}
 
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회
 */
function fn_search(obj:Button,  e:ClickEventInfo){
    fn_selectFSP("search","ds_list");
}

/**
 * 신규
 */
function fn_new(obj:Button,  e:ClickEventInfo){
    fn_btn_open_popup_onclick(obj,e);
}

/**
 * 엑셀다운로드
 */
function fn_excel(obj:Button,  e:ClickEventInfo){
	fn_excelDown("확인서출력_"+FV_TO_DAY, div_main.grd_list);
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg, trId) {
	if(ErrorCode < 0) {
        return;
	}
	
	var Gbn = div_top.Radio00.value;  // 통계분류, 구분..
	
	div_main.grd_list.createFormat(ds_list);
	
	 for(var j=0; j < ds_list.colcount;j++){
	    
	   // div_main.grd_list.setCellProperty("Body",j,"size",100);
	    if (Gbn == '30'){ // 상품별일때..
	       if(j==1)
	         div_main.grd_list.setFormatColProperty(j, "size", 500); // 상품명은 크게...  
	       else   
	        div_main.grd_list.setFormatColProperty(j, "size", 120);  
	    }
	    else {
	     div_main.grd_list.setFormatColProperty(j, "size", 150); 
	    }
	    
	 }
	 
	 ds_list.rowposition=-1;
	 sta_gridListCnt1.text = comSys.getGridRowCntText(ds_list);
}

// 확인서 팝업 콜백
function fn_popCallback(popId, state) {
    if(state == "update") {
        fn_search();
    }
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
/**
  * 파라미터로 사용할 데이터셋 데이터 정의
  * @param dsName {String} 파라미터를 정의할 대상 데이터셋
  * @param key {String} 파라미터명
  * @param value {String} 파라미터값
  * @param type {String} 데이터타입 - Dataset 데이터타입 참조, 기본타입=STRING
  * @param init {boolean} 데이터셋 초기화여부 - true:초기화,false:초기화안함(기본값)
  
  * ex1) fn_createParamDS("ds_input","시작일자","20170801","",true);
  * ex2) fn_createParamDS("ds_input","종료일자","99991231","",false);
  * ex3) fn_createParamDS("ds_input","회차",1,"INT",false);
*/
function fn_createParamDS(dsName, key, value, type, init) {
    var ds = this[dsName];
    var dataType = comSys.transNullToEmpty(type);
    
    dataType = (dataType == "") ? "STRING" : dataType.toUpperCase();
    
    if(init) {
        ds.clear();
    }
    
    ds.updateColID(ds.addColumn("TMP_COL", dataType), key);
    
    if(ds.rowcount <= 0) {
        ds.addRow();
    }
    
    ds.setColumn(0, key, value);
    
    ds.updatecontrol = false;
	ds.setRowType(0, Dataset.ROWTYPE_INSERT);
	ds.updatecontrol = true;
}

// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal() {
    var aData = div_top.exOrg_dept.getData();
    var sDeptCd = "";

    for(var i=0; i<aData.length; i++) {
        if(!Base.isEmpty(aData[i].code)) {
            sDeptCd = aData[i].code;
        } // End of if
    } // End of for
    
    if(Base.isEmpty(sDeptCd)) {
        sDeptCd = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
    }
    
    return sDeptCd;
}

// 조회
function fn_selectFSP(trId, dsName) {
    var inList = "ds_input=ds_input"; // 서버에 전송할 데이터셋 리스트
    var outList = dsName+"=ds_output"; // 서버에서 받아올 데이터셋 리스트
    var args = ""; // fsp args
    var callbackName = "fn_afterSearch"; // callback
    var async = false; // 동기화 여부 - true:동기, false:비동기
    
    fsp_clear();
    
    switch(trId) {
        case "search" : // 조회
            fn_createParamDS("ds_input","시작일자",div_top.cp_sDate.getData()[0],"",true);
            fn_createParamDS("ds_input","종료일자",div_top.cp_sDate.getData()[1],"",false);
            fn_createParamDS("ds_input","점포코드",fn_ogranLastVal(),"",false); 
            fn_createParamDS("ds_input","통계구분",comSys.transNullToEmpty(div_top.Radio00.value),"10",false);
            
            fsp_addSearch("company:IAAGoodLogPgm_s",false);
            break;
        default :
            return;
    } // End of switch
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, inList // inDs
		, outList  // outDs
		, args // args 
		, callbackName // callback
		, true
		, false
		, async // 동기/비동기 여부
		, trId // callback 구분
	);
}

// 엑셀다운로드
function fn_excelDown(jeName, gridNam) {
	//ExportItem 삭제 방법1
	var exportObject = new ExportObject();
    var nCnt = exportObject.clear();

    //trace("gridNam ==>"+gridNam.getCurFormatString());
	exportObject.exporttype = ExportTypes.EXCEL;
	
	var sheetName = jeName;
	//var sheetName = "테스트";
	
	var fileName = jeName + ".xlsx";
	
	exportObject.activepagename = sheetName;	
	exportObject.exportfilename = fileName;
	exportObject.exportopenmode = "overwrite";
	
	var ret = exportObject.addExportItem(ExportItemTypes.GRID, gridNam, sheetName+"!A1", "allband");
	//ExportObject.addExportItem(ExportItemTypes.GRID, gridNam, sheetName + "!A1", "allband", "allrecord", "suppress", "none", "background", "font", "both");
	
	exportObject.exporteventtype = "itemrecord";
	exportObject.exportuitype = "exportprogress";
	exportObject.exportmessageprocess = "%d 항목을 출력중입니다. %d/%d";

	exportObject.export();
}

/*===============================================================================
 * 6.사용자 EVENT 영역
 *=============================================================================*/
// 팝업열기
function fn_btn_open_popup_onclick(obj:Button,  e:ClickEventInfo) {
    var service		= "Contract";		// 호출할 폼의 상대경로
    var formName	= "";				// 팝업화면
    var popupParam	= {popupId : ""};	// 팝업 파라미터
    
    switch(obj.name) {
        case "btn_fndsawon" : // 사원 찾가 - 검색조건
            popupParam.popupId = "fndsawon";
            service = "Insaorg";
            formName = "SawonList_p01";
            break;
        default : return;
    } // End of switch
    
    var rtn = comSys.openPopup(
		service + "::" + formName + ".xfdl"
		, popupParam.popupId
		, popupParam
	);
              
    // 값이 없는 경우
    if(Base.isEmpty(rtn)) {
        return;
    }

    // 후처리
    switch(popupParam.popupId) {
        case "fndsawon" : // 수금사원 찾가 - 검색조건
			div_top.edt_empCode.value = rtn[0];
			div_top.edt_empName.value = rtn[1];
			break;
    } // End of switch
}

/*===============================================================================
* 7.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
// 사원코드 초기화
function div_top_btn_clearEmp_onclick(obj:Button,  e:ClickEventInfo) {
	div_top.edt_empCode.value = "";
	div_top.edt_empName.value = "";
}

// 보험상품비교 확인서 작성 팝업
function div_top_Button00_onclick(obj:Button,  e:ClickEventInfo) {
	var oArgs	= "";
	oArgs		= {pvNum : 0};
	
	var rtn		= comSys.openPopup("Company::IAAGoodAdd_p01.xfdl", "IAAGoodAdd_p01", oArgs);
}

// 보험상품비교 이력 상세 팝업
function div_main_grd_list_oncelldblclick(obj:Grid, e:GridClickEventInfo) {
	var oArgs	= "";
	oArgs		= {pvNum : ds_list.getColumn(ds_list.rowposition, "일련번호")};
	
	var rtn		= comSys.openPopup("Company::IAAGoodAdd_p01.xfdl", "IAAGoodAdd_p01", oArgs);
}

function div_top_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	fn_selectFSP("search","ds_list");
}
