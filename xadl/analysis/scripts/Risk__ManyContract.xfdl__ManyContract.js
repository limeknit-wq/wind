// /********************************************************************************
//  * Name			: ManyContract.xfdl
//  * Title			: 계약다건
//  * Desc			:  
//  * 작성자		: 박지영
//  * 작성일		: 2021.02.17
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
		{code:"HU278",  dsName:"ds_HU278", selecttype:"A", targetObj:div_search.cbo_YN00} // 인사유의자등록여부
	];
		
	// 공통코드 가져오기
	gfn_comCode(param);

	
    //공통코드 설정
	var param_STR_RELATION = [
		{code:"IS01",dsName:"ds_insure",selecttype:"A",targetObj:div_search.cbo_insure, STR_RELATION:"STR_RELATION3"}	// 원수사..생손보포함해서..
	];
	// 공통코드 가져오기.
    gfn_comCode_STR_RELATION(param_STR_RELATION);
    

	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경

	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	var bToday = Base.date.addMonth(today, -1);
	
	div_search.cp_monthCal00.setData(bToday);
	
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
 * 조회
 */
function fn_search()
{	
	exGrid00.clear();
	ds_input.clearData();
	ds_list.clearData();
	
	var nRow = ds_input.addRow();
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var baseYear	= div_search.cp_monthCal00.getData();
	var sawonCD		= comSys.transNullToEmpty(div_search.edt_SawonCd.value); //사원코드
	var personnel	= comSys.transNullToEmpty(div_search.cbo_YN06.value); //인사유의자등록여부
	var sInsure		= div_search.cbo_insure.value; //보험사
	
	ds_input.setColumn(nRow, "점포코드", sCd_Dept);
	ds_input.setColumn(nRow, "기준년월", baseYear);
	ds_input.setColumn(nRow, "사원코드", sawonCD);
	ds_input.setColumn(nRow, "보험사코드", sInsure);
	ds_input.setColumn(nRow, "인사유의자등록여부", personnel);
	
	fsp_clear();
	fsp_addSearch("risk:ManyContract_s", false);
	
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
			"" // insert
			, "risk:ManyContract_u" // update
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
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel2(exGrid01, "","Sheet1",false);   
	}
}

 /**
 * 출력
 */

function fn_print()
{
	this. print(false);
}


//최종생성년월 가져오기
function fn_genDate(){
	fsp_clear();
	fsp_addSearch("risk:ManyContract_s2", false); 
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
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg)
{	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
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
	div_search.cp_monthCal00.setData(lastMonth);
}

//계약다건 추출 콜백
function fn_afterSearch2(ErrorCode, ErrorMsg) 
{
   if(ErrorCode <> 0 ){
        comSys.showMsg("E0002","E",["생성"]); 
   } else {
		comSys.showMsg("계약다건자료가 추출되었습니다.", "A");
		fn_genDate();
        fn_search();  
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

/**
* 계약다건자료 추출 버튼
*/
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var scheduledDate = div_search.cp_monthCal00.getData(); //기준년월
	var YY = scheduledDate.substring(0,4);
	var MM = scheduledDate.substring(4,6);
	
	if(comSys.showMsg("기준년월 : "+YY+"년 "+MM+"월로 [계약다건자료]건을 추출하시겠습니까?"
						 +"\n\n※주의 : 확인 선택 시 "+YY+"년 "+MM+"월을 기준으로 데이터 삭제 후 재생성됩니다.", "Q")){
		var sDate = div_search.cp_monthCal00.getData();
		ds_input.clearData();
		var nRow = ds_input.addRow();
		
		ds_input.setColumn(nRow, "기준년월", sDate);
	  
		fsp_clear();    
		fsp_addSearch("risk:ManyContract_m", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"    // inDs
			,"ds_list=ds_output"	// outDs
			,""	// args 
			,"fn_afterSearch2"
			,true
		); 		 
	}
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
	if (ds_list.rowcount == 0){
        comSys.showMsg("조회된 데이터가 없습니다.","E",["오류"]);
        return false;
    }
    
    var choice_count = 0;
    for(var i = 0; i < ds_list.getRowCount(); i++){
		if(ds_list.getColumn(i,"CHK") == "1"){
			choice_count++;
		}
    }
    
    if(choice_count == 0){
		comSys.showMsg("처리상태를 반영할 데이터를 선택하십시오.","E",["오류"]);
		return false;
    }
	
	fn_save();
}

function ds_genDate_onvaluechanged(obj:Dataset,  e:DSColChangeEventInfo)
{	
	var YYMM =  ds_genDate.getColumn(0,"최종추출년월");
	var YY = YYMM.substring(0,4);
	var MM = YYMM.substring(4,6);
	
	div_search.sta_FP03.text = "최종추출년월 : "+YY+"년 "+MM+"월";
}




function exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	
	if(Base.isEmpty(tooltip)){
		return;
	}
	
	var sEmpNo = ds_list.getColumn(ds_list.rowposition,"사원코드");
	var sGbn = tooltip;
	var sMonth = ds_input.getColumn(ds_input.rowposition,"기준년월");
	
	var oArgs = {pv_sEmpNo:sEmpNo,pv_sMonth:sMonth, pv_sGbn:sGbn};
	var rtn = comSys.openPopup("Risk::ContractListByFp_p01.xfdl", "ContractListByFp_p01", oArgs);
	
	
	if(Base.isEmpty(rtn)) { //성공		
		fn_search();
	}
}
