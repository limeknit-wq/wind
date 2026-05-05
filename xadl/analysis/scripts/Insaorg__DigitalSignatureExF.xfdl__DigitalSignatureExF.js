/********************************************************************************
 * Name			: DigitalSignatureExF.xfdl
 * Title		: 전자서명 예외사원
 * Desc			: 전자서명 예외사원
 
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
	var dept = fn_ogranLastVal();
 	var sDate	= div_search.cp_periodCal00.getData();
 	var empCode = comSys.transNullToEmpty(div_search.edt_sawon_cd.value); //사원코드
 	
 	if(Base.isEmpty(dept)) dept = gv_DeptCode;

 	ds_input.clearData();
 	ds_input.addRow();
 	ds_input.setColumn(0,"점포코드", dept);
 	ds_input.setColumn(0,"시작일자", sDate[0]);
 	ds_input.setColumn(0,"종료일자", sDate[1]);
	ds_input.setColumn(0,"사원코드", empCode);
	
	fsp_clear();
	fsp_addSearch("insaorg:DigitalSignatureExF_s", true);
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
 * 저장
*/
function fn_save(){
    if(!comSys.isDsUpdateChk(ds_list)){
        comSys.showMsg("I0010","E","");
        return;
    }

    if(!comSys.showMsg("C0001","Q","")){
        return;
    } // End of if

    fsp_clear();
    fsp_addSave(
        "insaorg:DigitalSignatureExF_i"	// insert
        , ""	// update
        , "insaorg:DigitalSignatureExF_d" // delete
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
        ,"ds_input=ds_list:U" 	// inDs
        ,""	// outDs
        ,"" // args
        ,"fn_afterSave"
        ,false
    );		
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	if(!comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?","Q")) {
		return;
	}
	
	comSys.exportExcel2(grd_list, "Sheet1", "사용인코드현황");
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
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
    if(ErrorCode < 0){
        return;
    } // End of if
    
    comSys.showMsg("I0004","I","");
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
 * 사원조회팝업
*/
function fn_openEmpSearch(){
    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", null);

    return [rtn[0],rtn[1]]; // 사원코드,사원명
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 사원 찾기
function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo) {
	var rtn = fn_openEmpSearch();
	
	if(Base.isEmpty(rtn)){
       return; 
    }
    
    div_search.edt_sawon_cd.value = rtn[0];
    div_search.edt_sawon_nm.value = rtn[1];
}

// 사원 초기화
function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo) {
	div_search.edt_sawon_cd.value = "";
    div_search.edt_sawon_nm.value = "";
} 

function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip		= obj.tooltiptext;
	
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
					div_search.edt_sawon_cd.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
					div_search.edt_sawon_nm.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
					fn_search();
				}
				return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
			}
		});
	}
}

function grd_list_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltiptext = obj.getCellProperty("body",e.col,"tooltiptext");
	var editType = obj.getCurEditType(); // 선택된 셀의 edittype

	if(tooltiptext == "사원찾기" && editType == "button"){
        var rtn = fn_openEmpSearch();
        
        if(Base.isEmpty(rtn)){
            return false;
        } // End of if
    
        ds_list.setColumn(e.row,"사원코드",rtn[0]);
        ds_list.setColumn(e.row,"사원명",rtn[1]);
	} // End of if
}

// 행추가
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
    ds_list.addRow();
}

// // 행삭제
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_list.rowcount == 0){
        comSys.showMsg("I0039","E",["삭제할"]);
        return;
	}
	
	if(!comSys.showMsg("C0005","Q",["행을"])){
        return;
	}
	
	ds_list.deleteRow(ds_list.rowposition);
}
