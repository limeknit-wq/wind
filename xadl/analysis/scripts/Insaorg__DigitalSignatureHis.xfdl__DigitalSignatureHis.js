/********************************************************************************
 * Name			: DigitalSignatureHis.xfdl
 * Title		: 전자서명 이력관리
 * Desc			: 전자서명 이력관리
 * 작성자		: 
 * 작성일		: 2021.05.17
 * 변경사항		: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_deptLevel = 5;

// 날짜 변수 설정
var today, firstDate;
var bToday, b2Today, bFirstDate, bLastDate;
var aToday;
var FV_EMP_ORG_LEVEL = application.gds_userInfo.getColumn(0,"조직권한코드");

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	// 날짜 변수 셋팅
	today			= Base.date.getDate();											// 오늘날짜
	bToday			= Base.date.addMonth(today, -1);								// 1개월 전
	aToday			= Base.date.addMonth(today, 1);									// 1개월 후
	firstDate		= Base.date.getFirstDate(today);								// 오늘날짜의 첫째날
	
	bFirstDate		= Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate		= bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	div_search.cp_periodCal00.setData([firstDate, today]);

	// 	// 상위권한자만 사원검색 허용
	if (parseInt(FV_EMP_ORG_LEVEL) < 99){
        div_search.btn_schSawon.enable = true;
        div_search.btn_initSawon.enable = true;
        div_search.edt_sawon_nm.enable = true;
        
	} else {
        div_search.btn_schSawon.enable = false;
        div_search.btn_initSawon.enable = false;
        div_search.edt_sawon_nm.enable = false;
        div_search.edt_sawon_cd.value = gv_userId;
		div_search.edt_sawon_nm.value = gv_userName;
	}
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/ 
// 조회
function fn_search() {
	ds_input.clearData();
	
	var sDeptCd	= fn_ogranLastVal();
 	var nSDate	= div_search.cp_periodCal00.getData();
 	var sSawonCd = comSys.transNullToEmpty(div_search.edt_sawon_cd.value); //사원코드
 	var sChecked = comSys.transNullToEmpty(div_search.CheckBox00.value); //서명완료여부
 	
 	if(Base.isEmpty(sDeptCd)) sDeptCd = gv_DeptCode;
 	 	
 	var nRow = ds_input.addRow();
 	
 	ds_input.setColumn(nRow, "점포코드",		sDeptCd);
 	ds_input.setColumn(nRow, "서명일자F",	nSDate[0]);
 	ds_input.setColumn(nRow, "서명일자T",	nSDate[1]);
	ds_input.setColumn(nRow, "사원코드",    sSawonCd);
	ds_input.setColumn(nRow, "서명완료여부", sChecked);
	
	fsp_clear();
	fsp_addSearch("insaorg:DigitalSignatureHis_s", true);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""					// args 
		, "fn_afterSearch"
		, false
	);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	var sGrid;							// 그리드명
	var sSheetName	= "Sheet1";			// 시트명
	var sFileName	= "사용인코드현황";	// 파일명
  
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?","Q")) {
		comSys.exportExcel2(exGrid00, sFileName, sSheetName);   
	}
}

/**
 * 출력
 */
function fn_print() {
	this.print(false);
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
    ds_list.rowposition=-1;
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	
}

/**
 * 저장 콜백  - 문자발송
 */
function fn_afterSaveSendSMS(ErrorCode, ErrorMsg) {
    if(ErrorCode != 0 ){
        comSys.showMsg("E0002","E",["저장"]); 
        return;
    }
    
    comSys.showMsg("문자발송이 완료되었습니다.","I",""); 
    fn_search();
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
/**
 * 선택된 조직 최종값
 */
function fn_ogranLastVal() {
	var aData	= div_search.exOrg_dept.getData();
	var sDeptCd	= "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}
   
	if(sDeptCd == "") {
		sDeptCd = "0000000000";	/// 회사전체...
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
// 			nDataset.setColumn(0, nSawonCD, rtn[0]);
// 			nDataset.setColumn(0, nSawonNM, rtn[1]);
			div_search.edt_sawon_cd.value = rtn[0];
			div_search.edt_sawon_nm.value = rtn[1];
		}
    } else {
		div_search.edt_sawon_cd.value = "";
		div_search.edt_sawon_nm.value = "";
    }
}

/**
 * 전자서명관련 문자보내기
*/
function fn_sendSMS(gbn){
    if(!comSys.showMsg("문자를 발송하시겠습니까?","Q","")){
        return;
    } // End of if
    
    ds_input_sms.clearData();
    ds_input_sms.addRow();
    ds_input_sms.setColumn(0,"TX_SEQ_NO",ds_list.getColumn(ds_list.rowposition,"TX_SEQ_NO"));
        
    switch(gbn){
        case "전자서명" : 
            ds_input_sms.setColumn(0,"발송구분","전자서명");
            break;
        case "필수첨부파일" : 
            ds_input_sms.setColumn(0,"발송구분","필수첨부파일");
            break;
        default :
            trace("error");
            return;
    } // End of switch
    
    fsp_clear();
    fsp_addSave(
          "insaorg:certSignOLD_SMS_i"	// insert
        , ""	// update
        , "" // delete
        , ""	// flag column 명
        , ""	// key sql id
        , 0	// key 증가 값
        , "" 
        , 0 
        , "N"	// 실행타입 //프로시저는 N:normal
    );
    
    // 서버 호출 
    fsp_callService(
        ""
        ,""
        ,"ds_input=ds_input_sms:U" 	// inDs
        ,""	// outDs
        ,""	// args 
        ,"fn_afterSaveSendSMS"
        ,false
    );	
}
 
/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 사원 찾기
function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
} 

function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip		= obj.tooltiptext;
	
	if (ckeycode == 13) {
// 		trace("sCd_Dept =="+sCd_Dept);
// 		trace("e.fromreferenceobject.text == "+e.fromreferenceobject.text);
// 		trace("obj == "+obj.name);
// 		trace("this == "+this.name);
// 		trace("Tab00.tabindex == "+Tab00.tabindex);
// 		trace("tooltip == "+tooltip);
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
					div_search.edt_sawon_cd.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
					div_search.edt_sawon_nm.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
					fn_search();
				}
				return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
			}
		});
	}
}


function div_search_Button03_onclick(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
        gfn_excel_down_csv("전자서명 이력관리("+Base.date.getDate()+")",ds_list);
	}
}


function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltiptext = obj.getCellProperty("body",e.col,"tooltiptext");
	
// 	if(tooltiptext == "출력하기"){
//         var signYn = ds_list.getColumn(ds_list.rowposition, "전자서명_완료여부");
//         
//         if(signYn <> "Y") return;
// 	
//         var oArgs = { pv_sEmpCd: ds_list.getColumn(ds_list.rowposition, "사원코드") 
// 					 ,popJrfName:""
// 					 ,popArgs:""
// 					 ,popTitle:"위촉계약서 출력"
// 					 ,popDataList:null
// 					 ,popCnt:0 //여러건 출력아니면 : 0
// 					};
//         var rtn;
// 	
//         rtn = comSys.openPopup("Insaorg::FpNewDocumentPop_p02.xfdl", "FpNewDocumentPop_p02", oArgs);
//         
//         return;
// 	} // End of if
	
	if(tooltiptext == "전자서명문자"){
        fn_sendSMS("전자서명");
        return;
	}
	
	if(tooltiptext == "필수첨부파일문자"){
        fn_sendSMS("필수첨부파일");
        return;
	}
	
	if(tooltiptext == "계약서생성"){
        var p = new Array();
        p.push("empCode="+ds_list.getColumn(ds_list.rowposition,"사원코드"));
        p.push("orgCode="+ds_list.getColumn(ds_list.rowposition,"사업단코드"));

        system.execBrowser("http://sign.megafn.com/view/jsp/cert/cert_dti_view_direact.jsp?"+p.join("&"));
	
        return;
	}
}
