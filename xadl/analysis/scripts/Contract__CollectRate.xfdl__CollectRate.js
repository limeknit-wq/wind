/********************************************************************************
 * Name			: CollectRate.xfdl
 * Title		: 수금율조회
 * Desc			: 수금율조회
 * 작성자		: JM,Oh
 * 작성일		: 2016.07.04
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = "0000000001"; // 회사전체..코드
  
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

// 날짜 변수 설정
var today, beforeToday, afterToday, thisMonthFirstDate;
var beforeFirstDate, beforeLastDate;

// Target
var fv_fspName = "";
var fv_targetDs, fv_targetDsTxt, fv_targetCntTxt, fv_targetGrd;
var fv_lastSchGbn = "";
var fv_lastSchDs, fv_lastSchDsTxt;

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
		{code:"IS01", dsName:"ds_insure", selecttype:"A", targetObj:div_search.cbo_insure} // 보험사
	];
	
	// 공통코드 가져오기
	gfn_comCode(param);

	// 동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel;	// 콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;	// 소속상위코드
	div_search.exOrg_dept.exFn_compoClear();			// 조직콤포넌트 초기화
	
	// 조회 조건 날짜 셋팅
	today = Base.date.getDate();
	bToday = Base.date.addMonth(today, -1);
	beforeToday = Base.date.addMonth(today, -2);
	afterToday = Base.date.addMonth(today, 1);
	thisMonthFirstDate = Base.date.getFirstDate(today);
	
	// 보험사정렬
	ds_insure.updateSortGroup("S:+NO_SORT");
	
	beforeFirstDate = Base.date.getFirstDate(beforeToday);
	beforeLastDate = beforeFirstDate.substring(0, 6) + Base.date.getLastDayOfMonth(beforeToday);
	
	
	fv_fspName = "CollectRate_sawon";
	
	fv_targetDs = ds_list;
	fv_targetDsTxt = "ds_list";
	fv_targetCntTxt = Tab00.tabpage1.sta_gridListCnt1;
	fv_targetGrd = Tab00.tabpage1.grd_list;
	
	fv_lastSchGbn = "사원별";
	
	fv_lastSchDs = ds_lastDateList;
	fv_lastSchDsTxt = "ds_lastDateList";
	
	
	//div_search.cp_monthCal.setData(beforeToday);
	div_search.cp_monthCal.setData(bToday);
	
	div_search.sta_lastDate.position2 = "absolute l:20 w:85 t:62 h:21";
	div_search.edt_lastDate.position2 = "absolute l:116 w:177 t:62 h:21";
	 
    // FC 인 경우 본인것만 조회
    if(gv_orgAuthCode == "99"){
        div_search.edt_collectFP_cd.value = gv_userId;
        div_search.edt_collectFP_nm.value = gv_userName;
        div_search.edt_collectFP_cd.enable=false;
        div_search.edt_collectFP_nm.enable=false;
        div_search.btn_schCollectFP.enable = false;
        div_search.btn_initCollectFP.enable = false; 
    }
     
    
	// 리스트 화면에서 받아온 아규먼트 정보
	try {
		fv_sCdDept = pv_sCdDept; // 조직변경시..상위조직코드 
	} catch(ex) {}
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
 * 사용자정보 조회
 */ 
function fn_search() {
	var sCd_Dept = "";	
	var sDate = "";

	sCd_Dept = fn_ogranLastVal();				// 선택한 최종조직코드
	if(sCd_Dept == "") sCd_Dept = fv_deptCode;	// 선택이 없으면 기본 회사전체코드 넣어주기.
	
	sDate = div_search.cp_monthCal.getData();

	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "업적년월", sDate);

	fsp_clear();
	fsp_addSearch("contract:" + fv_fspName + "_s", false);
	fsp_addSearch("contract:CollectRate_lastDate_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"							// inDs
		, fv_targetDsTxt + "=ds_list"
		  + " " + fv_lastSchDsTxt + "=ds_listLastDate"	// outDs  ds_lastDateList
		, "조회구분=" + fv_lastSchGbn
		, "fn_afterSearch"
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
	if(Tab00.tabindex == 1) {
		// 저장할(변경또는 추가) 데이터가 없으면 취소
		if(!comSys.isDsUpdateChk(fv_targetDs)) {
			comSys.showMsg("I0010","I");
			return;
		}
	   
		// 저장 확인 메세지
		if(comSys.showMsg("C0001","Q")) {
			fsp_clear();
			fsp_addSave(
				"contract:" + fv_fspName + "_i"		// insert
				, "contract:" + fv_fspName + "_i"	// update
				, ""								// delete
				, ""								// flag column 명
				, ""								// key sql id
				, 0									// key 증가 값
				, "" 
				, 0 
				, "N"								// 실행타입
			);
			// 서버 호출
			
			fsp_callService(
				""
				, ""
				, "ds_input=" + fv_targetDsTxt + ":U"	// inDs
				, ""									// outDs
				, fv_commArg							// args
				, "fn_afterSave"
				, false
			);
		}
	}
}

/**
 * 신규 호출
 */
function fn_new() {
}

/**
 * 출력 호출
 */
function fn_print() {
	this.print(false);
}

/**
 * 엑셀 호출
 */
function fn_excel() {
	comSys.exportExcel2(fv_targetGrd, "수금율", "Sheet1", false);
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	if(Tab00.tabindex == 0) {
		fn_setFilter(div_search.rdo_caseGbn.index);
		
		// 최종작업일자 할당
	if(ds_lastDateList.rowcount > 0) {
		for(var i = 0; i < ds_lastDateList.rowcount; i++) {
			var getTxt = "";
		
			for(var j = 0; j < Tab00.tabpage1.grd_list.getCellCount("head"); j++) {
				getTxt = Tab00.tabpage1.grd_list.getCellProperty("head", j, "text");
				
				if(ds_lastDateList.getColumn(i, "보험사명") == getTxt) {
					if(ds_lastDateList.getColumn(i, "최종작업일자") <> "") {
						Tab00.tabpage1.grd_list.setCellProperty("head", j, "text", ds_lastDateList.getColumn(i, "보험사명") + "\n" + ds_lastDateList.getColumn(i, "최종작업일자"))
					} else {
						Tab00.tabpage1.grd_list.setCellProperty("head", j, "text", ds_lastDateList.getColumn(i, "보험사명"))
					}
				}
			}
		}
	}
	}
}

// 조직 선택 Callback
function fn_ogranEvent() {
	var aData = div_search.exOrg_dept.getData();

	var sDsColIdPx = "CD_DEPT";
	var sDsCplId;
	var sColIdx = "";
	
	for(var i = 0; i < fv_deptLevel; i++) {
		sColIdx = (i < 10) ? "0" + (i + 1) : (i + 1);
		sDsCplId = sDsColIdPx + sColIdx;
		ds_input.setColumn(0, sDsCplId, aData[i].code);
	}
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}
	
	return sDeptCd;
}


// 사원조회 팝업
function fnc_searchSawon(inputCD, inputNM) {
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
    ds_input.setColumn(ds_input.rowposition, inputCD, rtn[0]);
	ds_input.setColumn(ds_input.rowposition, inputNM, rtn[1]);
}

// 사원조회 입력창 초기화
function fn_initSawon(inputCD, inputNM) {
	ds_input.setColumn(ds_input.rowposition, inputCD, "");
	ds_input.setColumn(ds_input.rowposition, inputNM, "");
}


// 조회기준 Set
function schFilter(rdoIdx) {
	if(!Base.isEmpty(fv_targetDs)) {
		if(rdoIdx == 0) fv_targetDs.filterstr = "순서4=='1' || 순서4=='0'";
		if(rdoIdx == 1) fv_targetDs.filterstr = "순서4=='2' || 순서4=='0'";
		if(rdoIdx == 2) fv_targetDs.filterstr = "순서4=='3' || 순서4=='0'";
		if(rdoIdx == 3) fv_targetDs.filterstr = "순서4=='4' || 순서4=='0'";
		if(rdoIdx == 4) fv_targetDs.filterstr = "";
	}
}

// 조회기준 Filter Set
function fn_setFilter(idx) {
	switch(idx) {
		case 0 :
			fv_targetDs.filterstr = "순서4 <= 1";
			
			fv_targetGrd.setFormatColProperty(0, "size", 84);
			fv_targetGrd.setFormatColProperty(1, "size", 0);
			fv_targetGrd.setFormatColProperty(2, "size", 0);
			fv_targetGrd.setFormatColProperty(3, "size", 0);
			fv_targetGrd.setFormatColProperty(4, "size", 0);
			fv_targetGrd.setFormatColProperty(5, "size", 0);
			//fv_targetGrd.setFormatColProperty(6, "size", 0);
			break;
		
		case 1 :
			fv_targetDs.filterstr = "순서4 <= 2";
			
			fv_targetGrd.setFormatColProperty(0, "size", 84);
			fv_targetGrd.setFormatColProperty(1, "size", 103);
			fv_targetGrd.setFormatColProperty(2, "size", 0);
			fv_targetGrd.setFormatColProperty(3, "size", 0);
			fv_targetGrd.setFormatColProperty(4, "size", 0);
			fv_targetGrd.setFormatColProperty(5, "size", 0);
			//fv_targetGrd.setFormatColProperty(6, "size", 0);
			break;
			
		case 2 :
			fv_targetDs.filterstr = "순서4 <= 3";
			
			fv_targetGrd.setFormatColProperty(0, "size", 84);
			fv_targetGrd.setFormatColProperty(1, "size", 103);
			fv_targetGrd.setFormatColProperty(2, "size", 153);
			fv_targetGrd.setFormatColProperty(3, "size", 0);
			fv_targetGrd.setFormatColProperty(4, "size", 0);
			fv_targetGrd.setFormatColProperty(5, "size", 0);
			//fv_targetGrd.setFormatColProperty(6, "size", 0);
			break;
			
		case 3 :
			fv_targetDs.filterstr = "순서4 <= 4";
			
			fv_targetGrd.setFormatColProperty(0, "size", 84);
			fv_targetGrd.setFormatColProperty(1, "size", 103);
			fv_targetGrd.setFormatColProperty(2, "size", 153);
			fv_targetGrd.setFormatColProperty(3, "size", 76);
			fv_targetGrd.setFormatColProperty(4, "size", 0);
			fv_targetGrd.setFormatColProperty(5, "size", 0);
			//fv_targetGrd.setFormatColProperty(6, "size", 0);
			break;
			
		default :
			fv_targetDs.filterstr = "";
			
			fv_targetGrd.setFormatColProperty(0, "size", 84);
			fv_targetGrd.setFormatColProperty(1, "size", 103);
			fv_targetGrd.setFormatColProperty(2, "size", 153);
			fv_targetGrd.setFormatColProperty(3, "size", 76);
			fv_targetGrd.setFormatColProperty(4, "size", 80);
			fv_targetGrd.setFormatColProperty(5, "size", 80);
			//fv_targetGrd.setFormatColProperty(6, "size", 80);
			break;
	}
	
	fv_targetCntTxt.text = comSys.getGridRowCntText(fv_targetDs);
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 조회 Dataset Onload
function ds_list_onload(obj:Dataset, e:DSLoadEventInfo) {
	var rdoIdx = div_search.rdo_caseGbn.index;

	schFilter(rdoIdx);

	Tab00.tabpage1.sta_gridListCnt1.text = comSys.getGridRowCntText(obj);
}

// 조회 Dataset Onload
function ds_list2_onload(obj:Dataset, e:DSLoadEventInfo) {
	Tab00.tabpage2.sta_gridListCnt1.text = comSys.getGridRowCntText(obj);
}


// 모집인(FP) 검색
function div_search_btn_schRecruitFP_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("사원코드", "사원명");
}

// 모집인(FP) 조회 입력 초기화
function div_search_btn_initCollectFP_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("사원코드", "사원명");
}


// 탭 변경
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
	if(obj.tabindex == 0) {
		fv_fspName = "CollectRate_sawon";
	
		fv_targetDs = ds_list;
		fv_targetDsTxt = "ds_list";
		fv_targetCntTxt = Tab00.tabpage1.sta_gridListCnt1;
		fv_targetGrd = Tab00.tabpage1.grd_list;
		
		fv_lastSchGbn = "사원별";
		
		fv_lastSchDs = ds_lastDateList;
		fv_lastSchDsTxt = "ds_lastDateList";
		
		div_search.sta_caseGbn.visible = true;
		div_search.rdo_caseGbn.visible = true;
		
		div_search.sta_lastDate.visible = false;
		div_search.edt_lastDate.visible = false;
	} else {
		fv_fspName = "CollectRate_contactno";
	
		fv_targetDs = ds_list2;
		fv_targetDsTxt = "ds_list2";
		fv_targetCntTxt = Tab00.tabpage2.sta_gridListCnt1;
		fv_targetGrd = Tab00.tabpage2.grd_list;
		
		fv_lastSchGbn = "증권별";
		
		fv_lastSchDs = ds_lastDate;
		fv_lastSchDsTxt = "ds_lastDate";
		
		div_search.sta_caseGbn.visible = false;
		div_search.rdo_caseGbn.visible = false;
		
		div_search.sta_lastDate.visible = true;
		div_search.edt_lastDate.visible = true;
	}
}


// 조회기준 선택 시
function div_search_rdo_caseGbn_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fn_setFilter(obj.index);
}

function div_search_rdo_caseGbn_onitemclick(obj:Radio, e:RadioMouseEventInfo) {
	fn_setFilter(obj.index);
}