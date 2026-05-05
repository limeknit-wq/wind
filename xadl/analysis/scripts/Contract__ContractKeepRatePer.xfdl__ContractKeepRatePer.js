/********************************************************************************
 * Name			: ContractKeepRatePer.xfdl
 * Title		: 유지율(응당,확정)
 * Desc			: 유지율(응당,확정)
 * 작성자		: JM,Oh
 * 작성일		: 2019.04.18
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드
  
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

// 날짜 변수 설정
var today, bToday, aToday, firstDate;
var bFirstDate, bLastDate;

// 로그인한 사원코드, 사원명
var fv_NO_EMP      = gv_userId;
var fv_NM_KORNAME  = gv_userName;

// 조직권한코드
var fv_OrgAuthCode = comSys.getUserInfo("조직권한코드");

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);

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
	
	// 기준년월(달력) 날짜 지정
	div_search.cp_monthCal.setData(bToday);
	
	
// 	// 공통코드 설정
// 	var param = [
// 		{code:"HU212", dsName:"ds_jobGbn", selecttype:"A", targetObj:div_search.cbo_jobGbn} // 재직구분
// 	];
// 		
// 	// 공통코드 가져오기
// 	gfn_comCode(param);

	
	 //공통코드 생손보 추가 적용가능하게...
    var param_STR_RELATION
    //공통코드 설정
	var param_STR_RELATION = [
		{code:"IS01",dsName:"ds_insure",selecttype:"A",targetObj:div_search.cbo_insure, STR_RELATION:"STR_RELATION3"}	// 원수사..생손보포함해서..
	];
	// 공통코드 가져오기.
    gfn_comCode_STR_RELATION(param_STR_RELATION);
    
    
	
// 	ds_jobGbn.filter("CD_CODE == '' || CD_CODE == '101' || CD_CODE == '103' || CD_CODE == '104' || CD_CODE == '105'");
// 	
// 	// 기존 인트라 재직구분대로 정렬
// 	ds_jobGbn.updateSortGroup("S:+STR_RELATION5");
	
	// 설계사 권한일 때 FP 조건에 강제 셋팅
	if(fv_OrgAuthCode == "99") {
		div_search.edt_SawonCd.value = fv_NO_EMP;
		div_search.edt_SawonNm.value = fv_NM_KORNAME;
// 		div_search.btn_schRecruitFP.visible = false;
// 		div_search.btn_initRecruitFP.visible = false;
	}
	
	
	//fn_MSG(); // 확정유지율관련...멘트..
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
// function fn_MSG() {  
// 
// 	ds_list.clearData();
// 	ds_conTerm.clearData();
// 
// 	fsp_clear();
// 	fsp_addSearch("10.metlife/contract:ContractKeepRatePer_s2", false); 
// 	// connect the server 
// 	fsp_callService(
// 		""
// 		,""
// 		,""		// inDs
// 		,"ds_MSG=ds_output_msg" 
// 		,""
// 		,""
// 		,true
// 	);
// }

/**
 * 사용자정보 조회
 */ 
function fn_search() {
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
		
	var nSawonCd	= div_search.edt_SawonCd.value;
	var nDate		= div_search.cp_monthCal.getData();
	var sInsure		= div_search.cbo_insure.value; //보험사
	var	sInsaResOK	= div_search.cbo_YN00.value; //인사유의자등록

	ds_input.setColumn(0, "점포코드", 	sCd_Dept);
	ds_input.setColumn(0, "사원코드", 	nSawonCd);
	ds_input.setColumn(0, "산출년월", 	nDate);
	ds_input.setColumn(0, "보험사코드",	sInsure);
	ds_input.setColumn(0, "인사유의자등록여부",	sInsaResOK);
	
	//fn_setGridConTerm("INIT");
	ds_list.clearData();
	ds_conTerm.clearData();

	fsp_clear();
	fsp_addSearch("10.metlife/contract:ContractKeepRatePer_s", false);
	fsp_addSearch("10.metlife/contract:ContractKeepRatePer_term_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"		// inDs
		,"ds_list=ds_output"
		+ " ds_conTerm=ds_output2"	// outDs
		,""
		,"fn_afterSearch"
		,true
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
	comSys.exportExcel2(grd_list, "유지율(확정)", "Sheet1", false);
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
// 조회 콜백
function fn_afterSearch(ErrorCode, ErrorMsg) {
	//sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	//fn_setGridConTerm("SET");
	
	fn_setFilter(div_search.rdo_caseGbn.index);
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
/**
 * 선택된 조직 최종값
 */
function fn_ogranLastVal(){
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      sDeptCd = gv_DeptCode;  /// 회사전체..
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
			nDataset.setColumn(0, nSawonCD, rtn[0]);
			nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}


// 조직명포함(엑셀다운용) 클릭 시
function fnc_SupChk() {
	var tSupChk = div_search.CheckBox00.value; // suppress 사용여부, 체크...엑셀받는용.
	
	for(var i = 0; i < ds_list.rowcount; i++) {
		ds_list.setColumn(i,"sup_사업단",tSupChk);
		ds_list.setColumn(i,"sup_본부",tSupChk);
		ds_list.setColumn(i,"sup_지점",tSupChk);
	}

	
}

// 조회기준 Filter Set
function fn_setFilter(nIdx) {

	fnc_SupChk(); // suppress 사용여부 체크...

	switch(nIdx) {
		case 0 :
			ds_list.filterstr = "순서4 <= 1";
			
			/*
			grd_list.setFormatColProperty(0, "size", 90);
			grd_list.setFormatColProperty(1, "size", 0);
			grd_list.setFormatColProperty(2, "size", 0);
			grd_list.setFormatColProperty(3, "size", 0);
			grd_list.setFormatColProperty(4, "size", 0);
			*/
			break;
			
		case 1 :
			ds_list.filterstr = "순서4 <= 2";
			
			/*
			grd_list.setFormatColProperty(0, "size", 90);
			grd_list.setFormatColProperty(1, "size", 150);
			grd_list.setFormatColProperty(2, "size", 0);
			grd_list.setFormatColProperty(3, "size", 0);
			grd_list.setFormatColProperty(4, "size", 0);
			*/
			break;
			
		case 2 :
			ds_list.filterstr = "순서4 <= 3";
			
			/*
			grd_list.setFormatColProperty(0, "size", 90);
			grd_list.setFormatColProperty(1, "size", 150);
			grd_list.setFormatColProperty(2, "size", 100);
			grd_list.setFormatColProperty(3, "size", 0);
			grd_list.setFormatColProperty(4, "size", 0);
			*/
			break;
			
		case 3 :
			ds_list.filterstr = "순서4 <= 10";
			
			/*
			grd_list.setFormatColProperty(0, "size", 90);
			grd_list.setFormatColProperty(1, "size", 150);
			grd_list.setFormatColProperty(2, "size", 100);
			grd_list.setFormatColProperty(3, "size", 80);
			grd_list.setFormatColProperty(4, "size", 80);
			*/
			break;
	}
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}


/* ???
// Grid 검색한 산출년월 및 월마감기준에 따라 대상계약월 표시
function fn_setGridConTerm(nGbn) {
	if(nGbn == "SET") {
		// Grid에 산출년월 기준으로 계약대상월 표시 2019.08.02 김정기 - 헤드 컬럼이 밀려서 컬럼숫자 변경함
		for(var i = 40; i <= 72; i++) {
			if(i == 40) {
				grd_list.setCellProperty("head", i, "text", ds_conTerm.getColumn(ds_conTerm.findRow("유지구분", "2~6"), "계약기간"));
			}
			
			if(i == 41) {
				grd_list.setCellProperty("head", i, "text", ds_conTerm.getColumn(ds_conTerm.findRow("유지구분", "2~13"), "계약기간"));
			}
			
			if(i == 42) {
				grd_list.setCellProperty("head", i, "text", ds_conTerm.getColumn(ds_conTerm.findRow("유지구분", "7~13"), "계약기간"));
			}
			
			if(i == 43) {
				grd_list.setCellProperty("head", i, "text", ds_conTerm.getColumn(ds_conTerm.findRow("유지구분", "2~25"), "계약기간"));
			}
			
			if(i == 44) {
				grd_list.setCellProperty("head", i, "text", ds_conTerm.getColumn(ds_conTerm.findRow("유지구분", "2~25IQA"), "계약기간"));
			}
		
			if(i >= 45 && i <= 68) {
				grd_list.setCellProperty("head", i, "text", ds_conTerm.getColumn(ds_conTerm.findRow("유지구분", i - 43), "계약기간"));
			}
			
			if(i == 69) {
				grd_list.setCellProperty("head", i, "text", ds_conTerm.getColumn(ds_conTerm.findRow("유지구분", "35"), "계약기간"));
			}
			
			if(i == 70) {
				grd_list.setCellProperty("head", i, "text", ds_conTerm.getColumn(ds_conTerm.findRow("유지구분", "37"), "계약기간"));
			}
			
			if(i == 71) {
				grd_list.setCellProperty("head", i, "text", ds_conTerm.getColumn(ds_conTerm.findRow("유지구분", "49"), "계약기간"));
			}
			
			if(i == 72) {
				grd_list.setCellProperty("head", i, "text", ds_conTerm.getColumn(ds_conTerm.findRow("유지구분", "61"), "계약기간"));
			}
		}
	} else {
		for(var i = 40; i <= 72; i++) {
			grd_list.setCellProperty("head", i, "text", "");
		}
	}
}
*/

// 유지율 상세 조회
function fn_viewDetail(nEndGbn, nDate, nOrgCd, nSawonCd, nInsureCd, nSTerm, nETerm) {
	var oArgs	= {
		pv_EndGbn	: nEndGbn
		,pv_Date	: nDate
		,pv_OrgCd	: nOrgCd
		,pv_SawonCd	: nSawonCd
		,pv_InsureCd : nInsureCd
		,pv_STerm	: nSTerm
		,pv_ETerm	: nETerm
	};
	
	var rtn		= comSys.openPopup("Contract::ContractKeepRatePer_p01.xfdl", "ContractKeepRatePer_p01", oArgs);
}


/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 조회 Dataset 상태 변경 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}


// 사원 찾기
function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}


// 조회기준 변경 시
function div_search_rdo_caseGbn_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fn_setFilter(obj.index);
}


// 조직명포함(엑셀다운용) 클릭 시
function div_search_CheckBox00_onclick(obj:CheckBox,  e:ClickEventInfo) {
    fnc_SupChk();
}


// 해당 유지율 클릭 시
function grd_list_oncellclick(obj:Grid, e:GridClickEventInfo) {
	var nCol = e.col;
	
	if(nCol >= 9 && nCol % 3 == 0) {
		var nRow		= ds_list.rowposition;
		var nEndGbn		= "A"; // A: 유지율_확정, B: 유지율_고액
		var nDate		= ds_list.getColumn(nRow, "산출년월");
		var nOrgCd		= "";
		var nInsureCd	= ds_list.getColumn(nRow, "보험사코드");
		var nSawonCd	= ds_list.getColumn(nRow, "사원코드");	
		var nBonbuCd	= ds_list.getColumn(nRow, "사업단");
		var nJijumCd	= ds_list.getColumn(nRow, "본부");
		var nTeamCd		= ds_list.getColumn(nRow, "지점");
		var nSTerm		= "";
		var nETerm		= "";
		
		if(!Base.isEmpty(nBonbuCd)
			&& Base.isEmpty(nJijumCd)
			&& Base.isEmpty(nTeamCd)
		) {
			nOrgCd = nBonbuCd;
		} else if(!Base.isEmpty(nBonbuCd)
			&& !Base.isEmpty(nJijumCd)
			&& Base.isEmpty(nTeamCd)
		) {
			nOrgCd = nJijumCd;
		} else if(!Base.isEmpty(nBonbuCd)
			&& !Base.isEmpty(nJijumCd)
			&& !Base.isEmpty(nTeamCd)
		) {
			nOrgCd = nTeamCd;
		}
		
		switch(nCol) {
			case 9 :
				nSTerm	= 2;
				nETerm	= 2;
				break;
				
			case 12 :
				nSTerm	= 4;
				nETerm	= 4;
				break;
				
			case 15 :
				nSTerm	= 7;
				nETerm	= 7;
				break;
				
			case 18 :
				nSTerm	= 13;
				nETerm	= 13;
				break;
				
			case 21 :
				nSTerm	= 14;
				nETerm	= 14;
				break;
				
			case 24 :
				nSTerm	= 18;
				nETerm	= 18;
				break;
				
			case 27 :
				nSTerm	= 19;
				nETerm	= 19;
				break;
				
			case 30 :
				nSTerm	= 24;
				nETerm	= 24;
				break;
				
			case 33 :
				nSTerm	= 25;
				nETerm	= 25;
				break;
				
			case 39 :
				nSTerm	= 2;
				nETerm	= 6;
				break;
				
			case 42 :
				nSTerm	= 2;
				nETerm	= 13;
				break;
				
			case 45 :
				nSTerm	= 2;
				nETerm	= 19;
				break;
				
			case 48 :
				nSTerm	= 2;
				nETerm	= 25;
				break;
		}
		
		// 설계사로 접속했을 때.. 전체는 상세 조회 불가하게 설정
		if(gv_orgAuthCode == "99" && Base.isEmpty(nOrgCd)) {
			return;
		}
		if(gv_orgAuthCode !="00" && ds_list.rowposition == '0'){
			return;
		}
		
		fn_viewDetail(nEndGbn, nDate, nOrgCd, nSawonCd, nInsureCd, nSTerm, nETerm);
	}
}


/**
* 조회조건 보험사구분 설정
*/
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if (obj.value == "L") {
		
		div_search.cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_insure.filter("STR_RELATION2 == 'L'");	//생보만 필터
		div_search.cbo_insure.value = "ISR100";		//생보라디오 선택시 "생보전체"
		
	} else if (obj.value == "N") {
		
		div_search.cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_insure.filter("STR_RELATION2 == 'N'");	//생보만 필터
		div_search.cbo_insure.value = "ISR200";		//생보라디오 선택시 "생보전체"
		
	} else {
		div_search.cbo_insure.enable = false;	//보험사명 콤보 비활성화
		ds_insure.filter("");					//필터제거
		div_search.cbo_insure.value = "";		//공백설정 "전체"
 	}
	
}

//조회조건 사원명 엔터시 사원검색
function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
  var ckeycode = e.keycode;
  var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
  if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
  var tooltip    = obj.tooltiptext;
  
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
          div_search.edt_SawonCd.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
          div_search.edt_SawonNm.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
        }
        return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
      }
    });
  }
}


//csv 다운
function div_search_Button03_onclick(obj:Button,  e:ClickEventInfo)
{
	//var   today		= Base.date.getDate();				// 오늘날짜
	var fileNm = form.titletext;
	
	if (fv_OrgAuthCode != "00") {
		if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
			
			ds_list_csv.copyData(ds_list);
			ds_list_csv.updatecontrol = false;
			ds_list_csv.updatecontrol = true;
			gfn_excel_down_csv(fileNm+"("+today+")",ds_list_csv);
			ds_list_csv.clearData();
		}
	} else {
		if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
			
			gfn_excel_down_csv(fileNm+"("+today+")",ds_list);
		}
	}
}
