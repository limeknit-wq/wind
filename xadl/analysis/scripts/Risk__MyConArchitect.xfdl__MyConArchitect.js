// /********************************************************************************
//  * Name			: ManyArchitect.xfdl
//  * Title			: 자기계약
//  * Desc			:  
//  * 작성자		: 김정기
//  * 작성일		: 2020.04.02
//  * 변경사항	:  
//  *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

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
		{code:"IS106",  dsName:"ds_IS106", selecttype:"A",	inCd:["A01","B05","A02"], targetObj:cbo_bojongCD} // 보종구분
		,{code:"HU279",  dsName:"ds_HU279", selecttype:"A", targetObj:div_search.cbo_reason} // 사유서구분
		,{code:"HU278",  dsName:"ds_HU278", selecttype:"A", targetObj:div_search.cbo_personnel} // 인사유의자등록여부
		,{code:"HU280",  dsName:"ds_HU280", selecttype:"A", targetObj:div_search.cbo_sequence} // 3개월연속여부
		
		,{code:"HU279", dsName:"ds_HU279_2", selecttype:"", targetObj:exGrid00,bindcolumn:"사유서여부",edit:false} // 사유서구분
		,{code:"HU278", dsName:"ds_HU278_2", selecttype:"", targetObj:exGrid00,bindcolumn:"인사유의자등록여부",edit:false} // 인사유의자등록여부
		,{code:"HU280", dsName:"ds_HU280_2", selecttype:"", targetObj:exGrid00,bindcolumn:"연속여부_3개월",edit:false} // 3개월연속여부
		
		,{code:"IS01",  dsName:"ds_IS01_3",  selecttype:"", targetObj:exGrid01,bindcolumn:"보험사코드",edit:false} // 보험사코드
		,{code:"IS139", dsName:"ds_IS139_3", selecttype:"", targetObj:exGrid01,bindcolumn:"계약상태",edit:false} // 계약상태
		

	];
		
	// 공통코드 가져오기
	gfn_comCode(param);

	
    //공통코드 설정
	var param_STR_RELATION = [
		{code:"IS01",dsName:"ds_insure",selecttype:"A",targetObj:cbo_insure, STR_RELATION:"STR_RELATION3"}	// 원수사..생손보포함해서..
	];
	// 공통코드 가져오기.
    gfn_comCode_STR_RELATION(param_STR_RELATION);
    

	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	var bToday = Base.date.addMonth(today, -1);		// 1개월 전
	
	div_search.cp_monthCal.setData([bToday]);
	
	//최종추출년월
	fn_genDate();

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
 * 마스터 조회
 */
function fn_search()
{	
	exGrid00.clear();
	ds_input.clearData();
	ds_list.clearData();
	
	var nRow = ds_input.addRow();
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var baseYear	= div_search.cp_monthCal.getData();
	var sawonCD		= comSys.transNullToEmpty(div_search.edt_SawonCd.value); //사원코드
	var reason		= comSys.transNullToEmpty(div_search.cbo_reason.value); //사유서구분
	var personnel	= comSys.transNullToEmpty(div_search.cbo_personnel.value); //인사유의자등록여부
	var sequence	= comSys.transNullToEmpty(div_search.cbo_sequence.value); //3개월연속여부
		
	ds_input.setColumn(nRow, "조회구분", 			"MST");
	ds_input.setColumn(nRow, "점포코드", 			sCd_Dept);
	ds_input.setColumn(nRow, "기준년월", 			baseYear);
	ds_input.setColumn(nRow, "보험사구분", 			"");
	ds_input.setColumn(nRow, "보험사코드", 			"");
	ds_input.setColumn(nRow, "보종코드",	 		"");
	ds_input.setColumn(nRow, "사원코드",	 		sawonCD);
	ds_input.setColumn(nRow, "사유서구분", 			reason);
	ds_input.setColumn(nRow, "인사유의자등록여부",	personnel);
	ds_input.setColumn(nRow, "3개월연속여부", 		sequence);
	ds_input.setColumn(nRow, "진행상태", 			"");
	
	fsp_clear();
	fsp_addSearch("10.metlife/risk:ManyArchitect_s", false);
	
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
 * 디테일 조회
 */
function fn_search2()
{	
	ds_input2.clearData();
	ds_detail.clearData();
	
	var nRow = ds_input2.addRow();
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var baseYear 	= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "기준년월"));
	var sawonCD	 	= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "모집사원코드")); //사원코드
	var insureGbn	= comSys.transNullToEmpty(Radio02.value); 	//보험사구분
	var insureCD	= comSys.transNullToEmpty(cbo_insure.value); //보험사코드
	var bojongCD	= comSys.transNullToEmpty(cbo_bojongCD.value); //보종코드
		
	ds_input2.setColumn(nRow, "조회구분", 			"DT");
	ds_input2.setColumn(nRow, "점포코드", 			"");
	ds_input2.setColumn(nRow, "기준년월", 			baseYear);
	ds_input2.setColumn(nRow, "보험사구분", 		insureGbn);
	ds_input2.setColumn(nRow, "보험사코드", 		insureCD);
	ds_input2.setColumn(nRow, "보종코드",	 		bojongCD);
	ds_input2.setColumn(nRow, "사원코드",	 		sawonCD);
	ds_input2.setColumn(nRow, "사유서구분", 		"");
	ds_input2.setColumn(nRow, "인사유의자등록여부",	"");
	ds_input2.setColumn(nRow, "3개월연속여부", 		"");
	ds_input2.setColumn(nRow, "진행상태", 			"");
	
	fsp_clear();
	fsp_addSearch("10.metlife/risk:ManyArchitect_s", false);
	
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input2"	// inDs
		,"ds_detail=ds_output"	// outDs
		,""  // args 
		,"fn_afterSearch2"
		,true
		);
}

/**
 * 대상자생성 
 */
function div_search_btn_05_onclick(obj:Button,  e:ClickEventInfo)
{
	var baseYear	= div_search.cp_monthCal.getData();// 기준년월
	var YY			= baseYear.substring(0,4);
	var MM			= baseYear.substring(5,7);
	
	if(comSys.showMsg("기준년월 : "+YY+"년 "+MM+"월로 자기계약건을 추출하시겟습니까?"
					 +"\n\n※주의 : 확인 선택 시 '기준년월' 기준으로 데이터 삭제 후 재생성 됩니다.", "Q")) {
				
// 		ds_list.enableevent=false;
// 		ds_list.clearData()
// 		ds_list.enableevent=true;
	  
		fsp_clear();
		fsp_addSearch("10.metlife/risk:ManyArchitect_generating", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_list=ds_output"	// outDs
			,"기준년월="+baseYear
			,"fn_afterGenerating"
			,true
		);
	}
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
			"" // insert
			, "10.metlife/risk:ManyArchitect_u" // update
			, "" // delete 
			, "" // flag column 명
			, "" // key sql id
			, 0	 // key 증가 값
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
			comSys.exportExcel2(exGrid02, "","Sheet1",false);   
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
/**
 * 마스터조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{	
	fn_search2();
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

/**
 * 디테일조회 콜백
 */

function fn_afterSearch2(ErrorCode, ErrorMsg)
{	
	sta_gridListCnt2.text = comSys.getGridRowCntText(ds_detail);
}

/**
 * 대상자생서 콜백
 */
function fn_afterGenerating(ErrorCode, ErrorMsg) 
{	
	fn_search();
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

function fn_afterGenDate(ErrorCode,ErrorMsg)
{
	var lastMonth = ds_genDate.getColumn(0,"최종추출년월");
	
	if(!Base.isEmpty(lastMonth)){
		div_search.cp_monthCal.setData(lastMonth);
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
			
			div_search.edt_SawonCd.value = rtn[0];
			div_search.edt_SawonNm.value = rtn[1];
		}
    } else {
			div_search.edt_SawonCd.value = "";
			div_search.edt_SawonNm.value = "";
    }
}


//최종생성년월 가져오기
function fn_genDate(){
	fsp_clear();
	fsp_addSearch("risk:ManyArchitect_list_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_genDate=ds_output"	// outDs
		, ""
		, "fn_afterGenDate"
		, true
	);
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
		
		cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_insure.filter("STR_RELATION2 == 'L'");	//생보만 필터
		cbo_insure.value = "ISR100";		//생보라디오 선택시 "생보전체"
		
	} else if (obj.value == "N") {
		
		cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_insure.filter("STR_RELATION2 == 'N'");	//생보만 필터
		cbo_insure.value = "ISR200";		//생보라디오 선택시 "생보전체"
		
	} else {
		cbo_insure.enable = false;	//보험사명 콤보 비활성화
		ds_insure.filter("");					//필터제거
		cbo_insure.value = "";		//공백설정 "전체"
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
		
		cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_insure.filter("STR_RELATION2 == 'L'");	//생보만 필터
		cbo_insure.value = "ISR100";		//생보라디오 선택시 "생보전체"
		
	} else if (obj.value == "N") {
		
		cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_insure.filter("STR_RELATION2 == 'N'");	//생보만 필터
		cbo_insure.value = "ISR200";		//생보라디오 선택시 "생보전체"
		
	} else {
		cbo_insure.enable = false;	//보험사명 콤보 비활성화
		ds_insure.filter("");					//필터제거
		cbo_insure.value = "";		//공백설정 "전체"
 	}
}

/**
* 그리드 클릭시
*/
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltip	= obj.getCellProperty("body",e.col,"tooltiptext");
	
	if (!(tooltip == "선택" || tooltip == "3개월연속여부" || tooltip == "인사유의자등록여부" || tooltip == "사유서제출여부")) {
		fn_search2();
	}
}

/**
* 디테일 조회버튼
*/
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_search2();
}

/**
* 조회조건 사원명 입력후 엔터이벤트
*/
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
* 인사유의자등록 버튼
*/
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)){
        comSys.showMsg("I0010","I");
        return;
    }
    
	// 저장 확인 메세지
	if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			"" // insert
			, "10.metlife/risk:" // update
			, "" // delete 
			, "" // flag column 명
			, "" // key sql id
			, 0	 // key 증가 값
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
* 최종생성년월
**/ 
function ds_genDate_onvaluechanged(obj:Dataset,  e:DSColChangeEventInfo)
{	
	var YYMM = ds_genDate.getColumn(0,"최종추출년월");
	if(!Base.isEmpty(YYMM)){
		var YY = YYMM.substring(0,4);
		var MM = YYMM.substring(4,6);
		
		div_search.sta_FP03.text = "최종추출년월 : "+YY+"년 "+MM+"월";
	}
}