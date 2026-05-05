/********************************************************************************
 * Name			: ContractContinueRatePerV3.xfdl
 * Title		: 점포별 유지율(탐스)
 * Desc			: 점포별 유지율(탐스)
 * 작성자		: JM,Oh
 * 작성일		: 2016.07.22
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
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;

// Target
var fv_fspName = "";
var fv_targetDs, fv_targetDsTxt, fv_targetCntTxt, fv_targetGrd;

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
		{code:"IS01",	dsName:"ds_insure1", selecttype:"", targetObj:""} // 보험사(생보용)
		, {code:"IS01",	dsName:"ds_insure2", selecttype:"", targetObj:""} // 보험사(손보용)
	];
	
	// 공통코드 가져오기
	gfn_comCode(param);
	
	// 보험사정렬
	ds_insure1.updateSortGroup("S:+NO_SORT");
	ds_insure2.updateSortGroup("S:+NO_SORT");
	
	ds_insure1.filter("STR_RELATION2 == 'L'");
	ds_insure2.filter("STR_RELATION2 == 'N'");

	// 동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel;	// 콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;	// 소속상위코드
	div_search.exOrg_dept.exFn_compoClear();			// 조직콤포넌트 초기화
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	// 전역 변수 설정
	fv_fspName = "ContractContinueRatePerV3";
	
	fv_targetDs = ds_list;
	fv_targetDsTxt = "ds_list";
	fv_targetCntTxt = sta_gridListCnt1;
	fv_targetGrd = grd_list;
		
	// 기준년월(달력) 날짜 지정
	div_search.cp_monthCal.setData(bToday);
	
	div_search.cbo_payNum.index = 0;
	div_search.rdo_priceGbn.index = 0;
	div_search.rdo_payGbn.index = 0;
	
	// 동적으로 체크박스 생성
	fn_setChkBox("L");
	fn_setChkBox("N");
    
    // 당월/연체에 따른 회차선택..
    ds_gbn.filter("gbn=='A'"); 
    
    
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
	
	if(Base.isEmpty(div_search.cbo_payNum.value)) {
		comSys.showMsg("회차를 선택해주세요.", "I");
		div_search.cbo_payNum.setFocus();
		return;
	}

	sCd_Dept = fn_ogranLastVal();				// 선택한 최종조직코드
	if(sCd_Dept == "") sCd_Dept = fv_deptCode;	// 선택이 없으면 기본 회사전체코드 넣어주기.
	
	sDate = div_search.cp_monthCal.getData();

	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "기준년월", sDate);

	fsp_clear();
	fsp_addSearch("contract:" + fv_fspName + "_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, fv_targetDsTxt + "=ds_list"	// outDs
		, ""
		, "fn_afterSearch"
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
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
	comSys.exportExcel2(fv_targetGrd, "보유계약_유지율", "Sheet1", false);
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	fv_targetCntTxt.text = comSys.getGridRowCntText(fv_targetDs);
	 
 this.grd_list.setCellProperty("body",10, "subsumtext", "expr:fn_divide(getColumn(currow, '전체_유지료전체'),getColumn(currow, '전체_성립료전체'))");
 this.grd_list.setCellProperty("body",13, "subsumtext", "expr:fn_divide(getColumn(currow, '생보전체_유지료전체'),getColumn(currow, '생보전체_성립료전체'))");
 this.grd_list.setCellProperty("body",16, "subsumtext", "expr:fn_divide(getColumn(currow, '손보전체_유지료전체'),getColumn(currow, '손보전체_성립료전체'))");
 
 this.grd_list.setCellProperty("body",19, "subsumtext", "expr:fn_divide(getColumn(currow, '교보생명_유지료전체'),getColumn(currow, '교보생명_성립료전체'))");
 this.grd_list.setCellProperty("body",22, "subsumtext", "expr:fn_divide(getColumn(currow, '삼성생명_유지료전체'),getColumn(currow, '삼성생명_성립료전체'))");
 this.grd_list.setCellProperty("body",25, "subsumtext", "expr:fn_divide(getColumn(currow, '한화생명_유지료전체'),getColumn(currow, '한화생명_성립료전체'))");
 
 this.grd_list.setCellProperty("body",28, "subsumtext", "expr:fn_divide(getColumn(currow, 'KDB생명_유지료전체'), getColumn(currow, 'KDB생명_성립료전체'))");
 this.grd_list.setCellProperty("body",31, "subsumtext", "expr:fn_divide(getColumn(currow, '동양생명_유지료전체'),getColumn(currow, '동양생명_성립료전체'))"); 
 this.grd_list.setCellProperty("body",34, "subsumtext", "expr:fn_divide(getColumn(currow, '동부생명_유지료전체'),getColumn(currow, '동부생명_성립료전체'))");
 
 this.grd_list.setCellProperty("body",37, "subsumtext", "expr:fn_divide(getColumn(currow, '메트라이프생명_유지료전체'),getColumn(currow, '메트라이프생명_성립료전체'))"); 
 this.grd_list.setCellProperty("body",40, "subsumtext", "expr:fn_divide(getColumn(currow, '농협생명_유지료전체'),getColumn(currow, '농협생명_성립료전체'))");
 this.grd_list.setCellProperty("body",43, "subsumtext", "expr:fn_divide(getColumn(currow, '라이나생명_유지료전체'),getColumn(currow, '라이나생명_성립료전체'))"); 
 
 this.grd_list.setCellProperty("body",46, "subsumtext", "expr:fn_divide(getColumn(currow, '흥국생명_유지료전체'),getColumn(currow, '흥국생명_성립료전체'))");
 this.grd_list.setCellProperty("body",49, "subsumtext", "expr:fn_divide(getColumn(currow, '미래에셋_유지료전체'),getColumn(currow, '미래에셋_성립료전체'))");
 this.grd_list.setCellProperty("body",52, "subsumtext", "expr:fn_divide(getColumn(currow, '신한생명_유지료전체'),getColumn(currow, '신한생명_성립료전체'))");
 
 this.grd_list.setCellProperty("body",55, "subsumtext", "expr:fn_divide(getColumn(currow, 'AIA생명_유지료전체'),getColumn(currow, 'AIA생명_성립료전체'))");
 this.grd_list.setCellProperty("body",58, "subsumtext", "expr:fn_divide(getColumn(currow, '알리안츠생명_유지료전체'),getColumn(currow, '알리안츠생명_성립료전체'))"); 
 this.grd_list.setCellProperty("body",61, "subsumtext", "expr:fn_divide(getColumn(currow, 'DGB생명_유지료전체'),getColumn(currow, 'DGB생명_성립료전체'))");
 
 this.grd_list.setCellProperty("body",64, "subsumtext", "expr:fn_divide(getColumn(currow, 'PCA생명_유지료전체'),getColumn(currow, 'PCA생명_성립료전체'))");
 this.grd_list.setCellProperty("body",67, "subsumtext", "expr:fn_divide(getColumn(currow, '현대라이프_유지료전체'),getColumn(currow, '현대라이프_성립료전체'))"); 
 this.grd_list.setCellProperty("body",70, "subsumtext", "expr:fn_divide(getColumn(currow, 'ING생명_유지료전체'),getColumn(currow, 'ING생명_성립료전체'))");
 
 this.grd_list.setCellProperty("body",73, "subsumtext", "expr:fn_divide(getColumn(currow, 'KB생명_유지료전체'),getColumn(currow, 'KB생명_성립료전체'))");
 
 this.grd_list.setCellProperty("body",76, "subsumtext", "expr:fn_divide(getColumn(currow, '처브라이프_유지료전체'),getColumn(currow, '처브라이프_성립료전체'))");
 
 this.grd_list.setCellProperty("body",79, "subsumtext", "expr:fn_divide(getColumn(currow, 'KB손보_유지료전체'),getColumn(currow, 'KB손보_성립료전체'))");
 this.grd_list.setCellProperty("body",82, "subsumtext", "expr:fn_divide(getColumn(currow, '동부화재_유지료전체'),getColumn(currow, '동부화재_성립료전체'))"); 
 
 this.grd_list.setCellProperty("body",85, "subsumtext", "expr:fn_divide(getColumn(currow, '현대해상_유지료전체'),getColumn(currow, '현대해상_성립료전체'))");
 this.grd_list.setCellProperty("body",88, "subsumtext", "expr:fn_divide(getColumn(currow, '메리츠화재_유지료전체'),getColumn(currow, '메리츠화재_성립료전체'))"); 
 this.grd_list.setCellProperty("body",91, "subsumtext", "expr:fn_divide(getColumn(currow, '흥국화재_유지료전체'),getColumn(currow, '흥국화재_성립료전체'))");
 
 this.grd_list.setCellProperty("body",94, "subsumtext", "expr:fn_divide(getColumn(currow, '삼성화재_유지료전체'),getColumn(currow, '삼성화재_성립료전체'))");
 this.grd_list.setCellProperty("body",97, "subsumtext", "expr:fn_divide(getColumn(currow, 'MG손보_유지료전체'),getColumn(currow, 'MG손보_성립료전체'))");
 this.grd_list.setCellProperty("body",100, "subsumtext", "expr:fn_divide(getColumn(currow, '롯데손보_유지료전체'),getColumn(currow, '롯데손보_성립료전체'))"); 
 
 this.grd_list.setCellProperty("body",103, "subsumtext", "expr:fn_divide(getColumn(currow, '한화손보_유지료전체'),getColumn(currow, '한화손보_성립료전체'))"); 
 this.grd_list.setCellProperty("body",106, "subsumtext", "expr:fn_divide(getColumn(currow, 'AIG손보_유지료전체'),getColumn(currow, 'AIG손보_성립료전체'))");
 this.grd_list.setCellProperty("body",109, "subsumtext", "expr:fn_divide(getColumn(currow, '농협손보_유지료전체'),getColumn(currow, '농협손보_성립료전체'))"); 
 
 
}


function fn_divide( upData , dwData) 
{ 
	  
    //var navg = ((upData / dwData)*100).toFixed(1); 
    
    //trace(upData + ' ' + dwData);
    
    if ( upData == 0 && dwData == 0) {
		return 0;
    } else {
		return ((upData / dwData)*100).toFixed(1); //  Math.round(navg, 1); 
    }

} 

function fn_divide2( nRow , v , scolumn) 
{ 
	var navg = this.ds_list.getCaseAvg("회차구분 == '"+v+"'", scolumn) 
//	trace(navg); 
    var a = (83.35 / 16.67).toFixed(0); 

	return Math.round(navg, 1); 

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


// 체크박스 동적 생성
function fn_setChkBox(gbn) {
	var chkDs, objDiv, objEvent, chkName;
	var topVal		= 0;
	var leftVal		= 0;
	var rightVal	= 0;
	var insureCd, insureTxt;

	if(gbn == "L") {
		chkDs		= ds_insure1;
		objDiv		= div_search.div_life;
		objEvent	= chkLifeEvent;
		chkName		= "Life";
	} else {
		chkDs		= ds_insure2;
		objDiv		= div_search.div_fire;
		objEvent	= chkFireEvent;
		chkName		= "Fire";
	}

	// 동적으로 체크박스 생성 (시작)  ----------------------------------
	// Div00 위치가 변동되면.. 반드시.. left,right,top,bottom 위치값 변경해야 함.
	for(var i = 0; i < chkDs.rowcount; i++) {
		insureCd = chkDs.getColumn(i, "CD_CODE");
		insureTxt = chkDs.getColumn(i, "NM_CODE");
	
		var objChk = new CheckBox();
		
		objChk.init("chk_" + chkName + i, 0, 0, 0, 0);
		objDiv.addChild("chk_" + chkName + i, objChk);
		objChk.show();
		
		objChk.falsevalue = "F";
		objChk.truevalue = String(i);
		objChk.value = String(i);
		objChk.text = insureTxt;
		
		if(i < 10) {
			topVal = 0;
		} else if(i >= 10 && i < 20) {
			topVal = 21;
		} else {
			topVal = 42;
		}
		
		if(i % 10 == 0) {
			leftVal = 0;
			rightVal = 813;
		} else {
			leftVal = leftVal + 88;
			rightVal = rightVal - 88;
		}
		
		// position2 방식으로 위치 재조정
		objChk.position2 = "absolute l:" + leftVal + " r:" + rightVal + " t:" + topVal + " h:21";

		// Add Event
		objChk.onclick.setHandler(objEvent);
	}
	// 동적으로 체크박스 생성 (끝)  ----------------------------------
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 조회 Dataset Onload
function ds_list_onload(obj:Dataset, e:DSLoadEventInfo) {
	sta_gridListCnt1.text = comSys.getGridRowCntText(obj);
}


// 모집인(FP) 검색
function div_search_btn_schRecruitFP_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("사원코드", "사원명");
}

// 모집인(FP) 조회 입력 초기화
function div_search_btn_initRecruitFP_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("사원코드", "사원명");
}


// 유지율 생성
function div_search_btn_createPer_onclick(obj:Button,  e:ClickEventInfo) {
	var createDate = div_search.cp_monthCal.getData();
	var confirmMSG = "";
	
	confirmMSG += createDate.substring(0, 4) + "년 " + createDate.substring(4, 6) + "월 기준 유지율 데이터가 삭제된 후 다시 생성됩니다.";
	confirmMSG += "\n\n유지율 데이터를 생성하시겠습니까?";

	if(comSys.showMsg(confirmMSG, "Q")) {
		fsp_clear();
		fsp_addSingle("contract:ContractContinueRatePerV3_i", "", 0, "N");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input="
			, ""									// outDs
			, "기준년월="			+ createDate
			  + " 등록사원코드="	+ gv_userId		// args 
			, ""
			, false
		);
	}
}

// 생보사 표시 선택
// 보험사 순서가 바뀔 경우 그 순서에 맞춰서 Grid와 해당 숫자 변경해줘야 함
function chkLifeEvent(obj, e) {
	var objIdx = obj.truevalue;
	var objVal = obj.value;
	
	objIdx = objIdx * 3;
	
	if(obj.value == "F") {
		grd_list.setRealColSize(objIdx + 9, 0);
		grd_list.setRealColSize(objIdx + 10, 0);
		grd_list.setRealColSize(objIdx + 11, 0);
	} else {
		grd_list.setRealColSize(objIdx + 9, 90);
		grd_list.setRealColSize(objIdx + 10, 90);
		grd_list.setRealColSize(objIdx + 11, 80);
	}
}

// 손보사 표시 선택
// 보험사 순서가 바뀔 경우 그 순서에 맞춰서 Grid와 해당 숫자 변경해줘야 함
function chkFireEvent(obj, e) {
	var objIdx = obj.truevalue;
	var objVal = obj.value;
	
	objIdx = objIdx * 3;
	
	if(obj.value == "F") {
		grd_list.setRealColSize(objIdx + 75, 0);
		grd_list.setRealColSize(objIdx + 76, 0);
		grd_list.setRealColSize(objIdx + 77, 0);
	} else {
		grd_list.setRealColSize(objIdx + 75, 90);
		grd_list.setRealColSize(objIdx + 76, 90);
		grd_list.setRealColSize(objIdx + 77, 80);
	}
}
function div_search_rdo_payGbn_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	var rdo_val = obj.value; 
	
	ds_gbn.filter("gbn=='"+rdo_val+"'"); // 필터링해서, 당월/연체에 따른 회차가져오기.
	//ds_gbn.addRow(0,"code",'');
	//ds_gbn.addRow(0,"data",'-선택-');
}
