/********************************************************************************
 * Name			: PremiumSaupList.xfdl
 * Title		: FC소득신고업로드
 * Desc			: FC소득신고업로드
 * 작성자		: 박지영
 * 작성일		: 2020.03.09
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드
var fv_excelUploadCk = 0;


/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);

	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	 
	// 공통코드 설정
// 	var param = [	
// 		{code:"IS10", dsName:"ds_IS10", selecttype:"A", targetObj:div_search.cbo_type01} // 직책코드
// 	];
		
	// 공통코드 가져오기
	//gfn_comCode(param);
	
	// 밸리데이션 설정
	//exGrid00.valid = "사원명|required";
	
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var Jan = today.substr(0,4)+"0101";
	// 기본일자설정, 해당년도의 01월 ~ 당월까지
	div_search.cp_periodMonthCal.setData([Jan,today]);
		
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
 * 조회
 */
function fn_search() { 
	ds_list.clearData();
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var sDateS	= div_search.cp_periodMonthCal.getData()[0];
	var sDateE	= div_search.cp_periodMonthCal.getData()[1];
    var sawonCD	= comSys.transNullToEmpty(div_search.edt_SawonCd.value); //사원코드

	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "시작년월", sDateS);
	ds_input.setColumn(0, "종료년월", sDateE);
	ds_input.setColumn(0, "사원코드", sawonCD);
	
	fsp_clear();
	fsp_addSearch("pay:PremiumSaupList_s1", false);
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""					// args 
		, "fn_afterSearch"
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010", "I"); 
		return;
	}
	

	if(fv_excelUploadCk == 0)
	{
		fn_save01();
	}
	else{
		
		var min_d = ds_list.getMin("귀속년월");
		var max_d = ds_list.getMax("귀속년월");
		
		div_search.cp_periodMonthCal.setData([min_d+"01",max_d+"01"]);	
		
		ds_input.clearData();
		ds_input.addRow();
		ds_input.setColumn(0,"시작년월",min_d);
		ds_input.setColumn(0,"종료년월",max_d);
		
		fsp_clear();
		fsp_addSearch("pay:PremiumSaupList_c1", false);
		
		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_input"	// inDs
			, "ds_chk=ds_output"	// outDs
			, ""					// args 
			, "fn_afterSearchCHK"
			, true
		);
	}
}


//삭제
function btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	var sDateS	= div_search.cp_periodMonthCal.getData()[0];
	var sDateE	= div_search.cp_periodMonthCal.getData()[1];
    
    if(ds_list.rowcount <= 0){
        comSys.showMsg("삭제할 데이터가 존재하지 않습니다.","I");
        return;
	}
	
    if(comSys.showMsg("해당 귀속년월("+sDateS+" ~ "+sDateE+")데이터를 삭제하시겠습니까?", "Q")) {
		fsp_clear();		
		fsp_addSingle(
				"pay:PremiumSaupList_d1" //sqlId
				, ""// keySqlName
				, ""// keyIncrement
				, ""// callbackSql
				, "N" //execType
		);
		// 서버 호출
		fsp_callService(
			""
			, ""
			, ""		// inDs
			, ""						// outDs
			, "시작년월="+sDateS+
				" 종료년월="+sDateE		// args 
			, "fn_afterDelete"
			, false
		);
	}
}

 /**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		var index = exGrid00.getBindCellIndex("body","귀속년월");
		exGrid00.setCellProperty("body",index,"mask","");
		comSys.exportExcel2(exGrid00, "","Sheet1",false);   
		exGrid00.setCellProperty("body",index,"mask","####-##");
   }
}

function fn_save01() {
	var sDateS	= div_search.cp_periodMonthCal.getData()[0];
	var sDateE	= div_search.cp_periodMonthCal.getData()[1];
	
	// 저장하시겠습니까 질의
    if(comSys.showMsg("C0001", "Q")) {
		fsp_clear();
		fsp_addSave(
			"pay:PremiumSaupList_i1"			// insert
			, "pay:PremiumSaupList_list_u"		// update
			, "insaorg:PremiumSaupList_list_d" 		// delete
			, ""							// flag column 명
			, ""							// key sql id
			, 0								// key 증가 값
			, "" 
			, 0 
			, "N"							// 실행타입
		);
		// 서버 호출
		
		fsp_callService(
			""
			, ""
			, "ds_input=ds_list:U"			// inDs
			, ""							// outDs
			, "시작년월="+sDateS+
				" 종료년월="+sDateE// args 
			, "fn_afterSave"
			, false
		);
	}
}
/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

function fn_afterSearchCHK(ErrorCode, ErrorMsg) {
	
	
	if(ds_chk.getColumn(0,"건수") > 0 && fv_excelUploadCk == 1){
		var sDateS	= div_search.cp_periodMonthCal.getData()[0];
		var sDateE	= div_search.cp_periodMonthCal.getData()[1];
        fv_excelUploadCk = 0;
        
		alert("해당 귀속년월("+sDateS+" ~ "+sDateE+") 데이터가 존재합니다.");
	}
            
	fn_save01();
}

/**
 * 삭제 콜백
 */
function fn_afterDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode > -1) {				
		comSys.showMsg("삭제처리가 완료되었습니다.", "I");
		fn_search();
    }
}



/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
    if(ErrorCode > -1) {
        
		comSys.showMsg("성공적으로 저장되었습니다.", "I");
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


// Excel Upload 함수
function fnc_exUpload(upObj:Dataset) {
	
	ds_list.clearData();
	ds_list.deleteAll();
	
	upObj.clearData();
	upObj.deleteAll();
	 
	fv_excelUploadCk = 1;
	 
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    if(Base.isEmpty(sPath))
    {
		return-1;
    }
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
    
    if(upObj.rowcount > 0) {
  		fn_excelMatch();
  	}
    this.setWaitCursor(false, true);    
}


/**
 * 엑셀 매칭
 */
function fn_excelMatch(){
	
	for(var i = 0; i < ds_excel.rowcount; i++) {
		ds_list.addRow();	
		ds_list.setColumn(i , "사원코드",		comSys.transNullToEmpty(ds_excel.getColumn(i, "사원코드")));
		ds_list.setColumn(i , "사원명",		comSys.transNullToEmpty(ds_excel.getColumn(i, "사원명")));
		
		var repl = comSys.transNullToEmpty(ds_excel.getColumn(i, "귀속년월"));
		
		repl = repl.replace(".","");
		repl = repl.replace("/","");
		repl = repl.replace("-","");
		
		ds_list.setColumn(i , "귀속년월", repl);
		ds_list.setColumn(i , "지급년월일",	comSys.transNullToEmpty(ds_excel.getColumn(i, "지급년월일")));
		ds_list.setColumn(i , "주민등록번호",	comSys.transNullToEmpty(ds_excel.getColumn(i, "주민등록번호")));
		ds_list.setColumn(i , "지급총액",		comSys.transNullToEmpty(ds_excel.getColumn(i, "지급총액")));
		ds_list.setColumn(i , "소득세",		comSys.transNullToEmpty(ds_excel.getColumn(i, "소득세")));
		ds_list.setColumn(i , "지방소득세",	comSys.transNullToEmpty(ds_excel.getColumn(i, "지방소득세")));
		ds_list.setColumn(i , "세액계",		comSys.transNullToEmpty(ds_excel.getColumn(i, "세액계")));
		ds_list.setColumn(i , "외국인구분",	comSys.transNullToEmpty(ds_excel.getColumn(i, "외국인구분")));
	} // end of for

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

// 엑셀자료 업로드
function btn_uploadExcel_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_exUpload(ds_excel);
}

function btn_downExcel_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.ExportMultSheet("FC소득신고업로드_양식", "exGrid01::업로드폼::TITLE1"); //Sheet1
}

//사원코드 미매칭
function div_search_btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.clearData();
	
	var sDateS	= div_search.cp_periodMonthCal.getData()[0];
	var sDateE	= div_search.cp_periodMonthCal.getData()[1];

	ds_input.setColumn(0, "시작년월", sDateS);
	ds_input.setColumn(0, "종료년월", sDateE);
	
	fsp_clear();
	fsp_addSearch("pay:PremiumSaupList_nemp", false);
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""					// args 
		, "fn_afterSearch"
		, true
	);    
}

//주민번호 미매칭
function div_search_btn_Nmatch_onclick(obj:Button,  e:ClickEventInfo)
{
		ds_list.clearData();
	
	var sDateS	= div_search.cp_periodMonthCal.getData()[0];
	var sDateE	= div_search.cp_periodMonthCal.getData()[1];

	ds_input.setColumn(0, "시작년월", sDateS);
	ds_input.setColumn(0, "종료년월", sDateE);
	
	fsp_clear();
	fsp_addSearch("insaorg:PremiumSaupList_nbirth", false);
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""					// args 
		, "fn_afterSearch"
		, true
	);    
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

function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
		var row = ds_list.addRow();
		ds_list.rowposition = row;
}

function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
		ds_list.deleteRow(ds_list.rowposition);
}

