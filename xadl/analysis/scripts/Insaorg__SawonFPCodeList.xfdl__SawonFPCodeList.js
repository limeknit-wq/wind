/********************************************************************************
 * Name			: SawonFPCodeList.xfdl
 * Title		: 사용인코드현황
 * Desc			: 사용인코드현황
 * 작성자		: 
 * 작성일		: 2017.09.26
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
	
	//div_search.cp_periodCal.setData(["20000101", today]);
	
	ds_input.setColumn(0, "코드구분", "");
	ds_input.setColumn(0, "위해촉구분", "");
	
	// 위촉일자 일시적으로 모두 숨김
	/*for(var i = 4; i < 72; i++) {
		if(i % 2 != 0) {
			exGrid00.setRealColSize(i, 0);
		}
	}*/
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
 	//var nSDate	= div_search.cp_periodCal.getData();
 	//var nDGbn = comSys.transNullToEmpty(div_search.cmb_dayType.value);
 	//var nWGbn = comSys.transNullToEmpty(div_search.Combo00.value); //위해촉구분
 	var sSawonCd = comSys.transNullToEmpty(div_search.edt_sawon_cd.value); //사원코드
	var sSaCd = comSys.transNullToEmpty(div_search.edt_FPcd.value);
 	var scodeGbn = comSys.transNullToEmpty(div_search.rdo_codeGbn.value); //코드구분
 	
 	if(Base.isEmpty(sDeptCd)) sDeptCd = "";
 	 	
 	var nRow = ds_input.addRow();
 	
 	ds_input.setColumn(nRow, "점포코드",		sDeptCd);
// 	ds_input.setColumn(nRow, "위촉시작일자",	nSDate[0]);
// 	ds_input.setColumn(nRow, "위촉종료일자",	nSDate[1]);
//	ds_input.setColumn(nRow, "일자구분", nDGbn);
	//ds_input.setColumn(nRow, "위해촉구분", nWGbn);
	ds_input.setColumn(nRow, "사원코드", sSawonCd);
	ds_input.setColumn(nRow, "사용인코드", sSaCd);
	ds_input.setColumn(nRow, "코드구분", scodeGbn);
	
	
	fsp_clear();
	fsp_addSearch("insaorg:SawonFPCodeList_s", true);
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
        gfn_excel_down_csv("사용인코드사원별리스트("+Base.date.getDate()+")",ds_list);
	}
}
