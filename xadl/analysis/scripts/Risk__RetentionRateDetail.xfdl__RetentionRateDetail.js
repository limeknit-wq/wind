// /********************************************************************************
//  * Name			: RetentionRateDetail.xfdl
//  * Title			: 유지율상세
//  * Desc			:  
//  * 작성자		: 박지영
//  * 작성일		: 2021.04.15
//  * 변경사항	:  
//  *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드


// 날짜 변수 설정
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;

// 날짜 변수 설정
var today, bToday, aToday, firstDate;
var bFirstDate, bLastDate;
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	// 공통코드 설정
	var param = [
		{code:"IS106", dsName:"ds_IS106", selecttype:"A",	inCd:["A01","A02","B05"], targetObj:div_search.cbo_bojongCD} // 보종구분
	];
		
	// 공통코드 가져오기
	gfn_comCode(param);

	
    //공통코드 설정
	var param_STR_RELATION = [
		{code:"IS01",dsName:"ds_insure",selecttype:"A",targetObj:div_search.cbo_insure, STR_RELATION:"STR_RELATION3"}	// 원수사..생손보포함해서..
	];
	// 공통코드 가져오기.
    gfn_comCode_STR_RELATION(param_STR_RELATION);
    
    
    // 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
    div_search.cp_monthCal00.setData(bToday);

	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	

	ds_list.rowposition = -1;
}  

 /**
 * 공통코드 후처리
 */
function fn_afterOnload()
{

}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
/**
 * 조회
 */
function fn_search()
{	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var sDateS	= div_search.cp_monthCal00.getData();
	var sawonCD	= comSys.transNullToEmpty(div_search.edt_SawonCd.value); //사원코드
	var sInsure	= div_search.cbo_insure.value; //보험사
	var sInsaResOK = comSys.transNullToEmpty(div_search.cbo_reason00.value); //
	
	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "산출년월", sDateS);
	ds_input.setColumn(0, "사원코드", sawonCD);
	ds_input.setColumn(0, "보험사코드",   sInsure);
	//ds_input.setColumn(0, "고액여부", sInsaResOK);
	
	fsp_clear();

	fsp_addSearch("risk:RetentionRateDetail_s", false);
	
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""  // args 
		,"fn_afterSearch"
		,true
		);
}


/**
 * 저장 호출
 */
function fn_save() {
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)){
        comSys.showMsg("I0010","I");
        return;
    }
    
	// 저장 확인 메세지
	if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			"risk:RetentionRateDetail_i"	 // insert
			, "risk:RetentionRateDetail_u" // update
			, "risk:RetentionRateDetail_d" // delete 
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);
		// 서버 호출
		
		fsp_callService(
			""
			,""
			,"ds_input=ds_list:U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}
}



/**
 * 엑셀 다운로드 호출
 */
function fn_excel(obj:Button,  e:ClickEventInfo) {
 

	if (obj.name == "BTN_EXCEL") {
		
		if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
			comSys.exportExcel2(exGrid00, "","Sheet1",false);   
		}
		
	} else {
		if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
			comSys.exportExcel2(exGrid01, "","Sheet1",false);   
		}
	}
	
}

 /**
 * 출력
 */

function fn_print()
{
	this. print(false);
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

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
	if(ErrorCode > -1) {
        comSys.showMsg("I0004","I");
        fn_search();
    }
}

function fn_afterSearch_det(ErrorCode, ErrorMsg)
{	

	
	sta_gridListCnt2.text = comSys.getGridRowCntText(ds_detail); //상세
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

	for(var i=0; i<aData.length; i++) {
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


 // 조회기준 변경 시
 function div_search_rdo_caseGbn_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
 	fn_setFilter(obj.index);
 }


// 조직명포함(엑셀다운용) 클릭 시
function div_search_CheckBox00_onclick(obj:CheckBox,  e:ClickEventInfo) {
    fnc_SupChk();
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
			ds_list.filterstr = "순서4 <= 4";
		    break;
		    	
		case 4 :
			ds_list.filterstr = "순서4 <= 5";
		    break;
		        	
		case 5 :
			ds_list.filterstr = "순서4 <= 1000";
			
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


//(클릭시)상세 조회
function fn_searchDetail() {	
	var nDate = div_search.cp_monthCal00.getData();
	var nRow = ds_list.rowposition;
	/*
	fsp_clear();
	fsp_addSearch("risk:RetentionRateDetail_s_det", false);
			
	// connect the server  
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_detail=ds_output"	// outDs
		,"" 
		,"fn_afterSearch_det"
		,true
	);
	
	*/
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

// 사원 찾기
function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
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

function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) 
		sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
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

/**
* 조회조건 보험사구분 설정
*/
function div_search_Radio02_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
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

function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	fn_searchDetail();
}

function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	fn_searchDetail();
}
 

// 유지율 상세 조회
function fn_viewDetail(nEndGbn, nDate, nOrgCd, nSawonCd, nInsureCd, nSTerm, nETerm) {

	ds_in_detail.setColumn(0, "구분",			nEndGbn);
	ds_in_detail.setColumn(0, "산출년도",		nDate);
	ds_in_detail.setColumn(0, "점포코드",		nOrgCd);
	ds_in_detail.setColumn(0, "모집사원코드",	nSawonCd);
	ds_in_detail.setColumn(0, "보험사코드",	    nInsureCd);
	ds_in_detail.setColumn(0, "시작회차",	    nSTerm);
	ds_in_detail.setColumn(0, "종료회차",	    nETerm);
   
	//ds_list.clearData();
	
	fsp_clear();
	fsp_addSearch("risk:ContractKeepRatePer_p01_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_in_detail"	// inDs
		,"ds_detail=ds_output"	// outDs
		,""
		,"fn_afterSearch_det"
		,true
	);
}


// 해당 유지율 클릭 시
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	var nCol = e.col;
	
	trace(nCol);
	if(nCol >= 9 && nCol % 2 == 1) {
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
				nSTerm	= 7;
				nETerm	= 7;
				break;
				
			case 11 :
				nSTerm	= 6;
				nETerm	= 6;
				break;
				
			case 13 :
				nSTerm	= 5;
				nETerm	= 5;
				break;
				
			case 15 :
				nSTerm	= 4;
				nETerm	= 4;
				break;
				
			case 17 :
				nSTerm	= 3;
				nETerm	= 3;
				break;
				
			case 19 :
				nSTerm	= 2;
				nETerm	= 2;
				break;
				
			case 21 :
				nSTerm	= 13;
				nETerm	= 13;
				break;
				
			case 23 :
				nSTerm	= 12;
				nETerm	= 12;
				break;
				
			case 25 :
				nSTerm	= 11;
				nETerm	= 11;
				break;
				
			case 27 :
				nSTerm	= 10;
				nETerm	= 10;
				break;
				
			case 29 :
				nSTerm	= 9;
				nETerm	= 9;
				break;
				
			case 31 :
				nSTerm	= 8;
				nETerm	= 8;
				break;
				
			case 33 :
				nSTerm	= 19;
				nETerm	= 19;
				break;
				
			case 35 :
				nSTerm	= 18;
				nETerm	= 18;
				break;
				
			case 37 :
				nSTerm	= 17;
				nETerm	= 17;
				break;
				
			case 39 :
				nSTerm	= 16;
				nETerm	= 16;
				break;
								
			case 41 :
				nSTerm	= 15;
				nETerm	= 15;
				break;
												
			case 43 :
				nSTerm	= 14;
				nETerm	= 14;
				break;
																
			case 45 :
				nSTerm	= 25;
				nETerm	= 25;
				break;
																				
			case 47 :
				nSTerm	= 24;
				nETerm	= 24;
				break;
																								
			case 49 :
				nSTerm	= 23;
				nETerm	= 23;
				break;
				
			case 51 :
				nSTerm	= 22;
				nETerm	= 22;
				break;

			case 53 :
				nSTerm	= 21;
				nETerm	= 21;
				break;
												
			case 55 :
				nSTerm	= 20;
				nETerm	= 20;
				break;
																
			case 57 :
				nSTerm	= 36;
				nETerm	= 36;
				break;
																				
			case 59 :
				nSTerm	= 35;
				nETerm	= 35;
				break;
																								
			case 61 :
				nSTerm	= 34;
				nETerm	= 34;
				break;
				
			case 63 :
				nSTerm	= 33;
				nETerm	= 33;
				break;

			case 65 :
				nSTerm	= 32;
				nETerm	= 32;
				break;
												
			case 67 :
				nSTerm	= 31;
				nETerm	= 31;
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

// 조직명포함(엑셀다운용) 클릭 시
function fnc_SupChk() {

	var tSupChk = div_search.CheckBox00.value; // suppress 사용여부, 체크...엑셀받는용.
	
	for(var i = 0; i < ds_list.rowcount; i++) {
		ds_list.setColumn(i,"sup_사업단",tSupChk);
		ds_list.setColumn(i,"sup_본부",tSupChk);
		ds_list.setColumn(i,"sup_지점",tSupChk);
		ds_list.setColumn(i,"sup_센터",tSupChk);
		ds_list.setColumn(i,"sup_팀",tSupChk); 
		
	}

	
}