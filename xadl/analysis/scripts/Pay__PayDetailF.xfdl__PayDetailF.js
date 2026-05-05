/********************************************************************************
 * Name			: PayDetailF.xfdl
 * Title		: 지급상세내역
 * Desc			: 지금상세내역
 * 작성자		: 박지영
 * 작성일		: 2020.02.20
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

// Target Dataset 및 Grid, Callback 함수 설정
var fv_Dataset, fv_Grid;

// 날짜 변수 설정
var today, firstDate;
var bToday, b2Today, bFirstDate, bLastDate;
var aToday;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	//공통코드 설정
	var param = [ 	        
		{code:"IS01", dsName:"ds_insure", selecttype:"A", targetObj:div_search.cbo_insure} // 보험사(검색영역)
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
		
    // 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	var bToday = Base.date.addMonth(today, -1);	
	
	div_search.cp_periodCal.setData([thisMonthFirstDate, today]);
	
	div_search.exOrg_dept.exFn_compoClear();
	div_search.exOrg_dept.SetComboCnt = 5;//gv_DeptCboCnt; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = gv_DeptCode; //기본조직코드	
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
	var sDeptCd	= div_search.exOrg_dept.getData();
	var sawonCD	= comSys.transNullToEmpty(div_search.edt_SawonCd.value);
	var sDateS = div_search.cp_periodCal.getData()[0];
	var sDateE = div_search.cp_periodCal.getData()[1];
	var payname = comSys.transNullToEmpty(div_search.cbo_YN02.value);
	var sNum = comSys.transNullToEmpty(div_search.Edit01.value);
	var insGbn 	 = comSys.transNullToEmpty(div_search.rdo_insGbn.value);
	var insureCD = comSys.transNullToEmpty(div_search.cbo_insure.value);
	
	ds_input.setColumn(0,"시작일자",sDateS);
	ds_input.setColumn(0,"종료일자",sDateE);
 	ds_input.setColumn(0,"본부명",sDeptCd[0].code);
	ds_input.setColumn(0,"지사명",sDeptCd[1].code);
	ds_input.setColumn(0,"지점명",sDeptCd[2].code);
	ds_input.setColumn(0,"센터명",sDeptCd[3].code);
	ds_input.setColumn(0,"팀명",sDeptCd[4].code);
 	ds_input.setColumn(0,"사원코드",sawonCD);
 	ds_input.setColumn(0,"수수료명",payname);
 	ds_input.setColumn(0,"증권번호",sNum);
 	// 2025.11.07 유정목 : 나진화 부장 요청, 보험사 추가
 	ds_input.setColumn(0,"보험사구분",insGbn);
	ds_input.setColumn(0,"보험사코드",insureCD);
 		
	fsp_clear();
	fsp_addSearch("pay:PayDetailF_S", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""                    // args
		, "fn_afterSearch"      // 데이터셋 후처리..
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
	
}

/**
 * 삭제 호출
 */
function fn_delete() {
	
}

/**
 * 엑셀 호출
 */
function fn_excel() {
	comSys.exportExcel2(exGrid00, "지급상세내역", "Sheet1", false); 
}


function fn_csv(obj:Button,  e:ClickEventInfo)
{
	if(!comSys.showMsg(" CSV 내려받기 작업을 진행하시겠습니까?","Q")) return;
	var sheetName = form.titletext;
	gfn_excel_down_csv(sheetName,ds_list);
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
			div_search.edt_SawonCd.value = rtn[0];
			div_search.edt_SawonNm.value = rtn[1];
		} else {
			div_search.edt_SawonCd.value = "";
			div_search.edt_SawonNm.value = "";
		} 
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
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
 * 보험사구분 변경 이벤트
 */
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	var rdoVal = obj.value; 
	if(rdoVal == ""){
		ds_insure.filter(""); 
	}else{
		ds_insure.filter("STR_RELATION2 == '"+rdoVal+"'" ); 
	}
}
