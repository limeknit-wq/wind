/********************************************************************************
 * Name			: PayTissueOilyAA.xfdl
 * Title		: Mentor 조직육성 AA
 * Desc			: Mentor 조직육성 AA
 * 작성자		: B.S.H
 * 작성일		: 2019.03.25
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	var param = [
 	        {code:"HU202", dsName:"HU202", targetObj:exGrid01, bindcolumn: "재직구분", edit: false} 
		];
		
	//공통코드 가져오기
	 gfn_comCode(param);

	//공통코드 생손보 추가 적용가능하게...
    var param_STR_RELATION
    //공통코드 설정
	var param_STR_RELATION = [
		{code:"IS01",dsName:"ds_insure",selecttype:"A",targetObj:div_search.cbo_insure, STR_RELATION:"STR_RELATION3"}	// 원수사..생손보포함해서..
	];
	// 공통코드 가져오기.
    gfn_comCode_STR_RELATION(param_STR_RELATION);
	
    // 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	var bToday = Base.date.addMonth(today, -1);	
	
	div_search.cp_periodMonthCal.setData([bToday, bToday]);
	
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
	
	if(Base.isEmpty(sDeptCd[0].code)){
		alert("조직을 선택하세요.");
		return;
	}
	
	var sawonCD	= comSys.transNullToEmpty(div_search.edt_SawonCd.value);
	var sDateS = div_search.cp_periodMonthCal.getData()[0];
	var sDateE = div_search.cp_periodMonthCal.getData()[1];
	var sDiffGbn = comSys.transNullToEmpty(div_search.CheckBox00.value);
	var sNum = comSys.transNullToEmpty(div_search.Edit01.value);
	var sInsureGbn = comSys.transNullToEmpty(div_search.Radio00.value);
	var sInsureCD = comSys.transNullToEmpty(div_search.cbo_insure.value);
	var sContGbn = comSys.transNullToEmpty(div_search.Radio01.value);
	
	ds_input.setColumn(0,"본부코드",sDeptCd[0].code);
	ds_input.setColumn(0,"지사코드",sDeptCd[1].code);
	ds_input.setColumn(0,"지점코드",sDeptCd[2].code);
	ds_input.setColumn(0,"센터코드",sDeptCd[3].code);	
	ds_input.setColumn(0,"팀코드",sDeptCd[4].code);	
 	ds_input.setColumn(0,"사원코드",sawonCD);
	ds_input.setColumn(0,"시작일자",sDateS);
	ds_input.setColumn(0,"종료일자",sDateE);
	ds_input.setColumn(0,"퇴직자여부",sDiffGbn);
	ds_input.setColumn(0,"증권번호",sNum);
	ds_input.setColumn(0,"제휴사구분",sInsureGbn); //보험사구분
	ds_input.setColumn(0,"제휴사",sInsureCD); //보험사코드
	ds_input.setColumn(0,"계약구분",sContGbn);

	fsp_clear();
	fsp_addSearch("pay:PayDetailBnsF_STD_S", false);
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

//상세조회
function fnc_getDetail() {	
	var nRow = ds_list.rowposition;
	var sInsureCD = ds_list.getColumn(nRow,"보험사코드");
	var sNum = ds_list.getColumn(nRow,"증권번호");
	var sawonCD = ds_list.getColumn(nRow,"사원코드");
	
	fsp_clear();
	fsp_addSearch("pay:PayDetailBnsF_STD_SD", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""	// inDs
		, "ds_listDetail=ds_output"	// outDs
		, "보험사코드="+sInsureCD+ // args
		 " 증권번호="+sNum+
		 " 사원코드="+sawonCD           
		, "fn_afterSearch2"      // 데이터셋 후처리..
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
	comSys.exportExcel2(exGrid00, "지급상세내역(표준)", "Sheet1", false); 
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

function fn_afterSearch2(ErrorCode, ErrorMsg) {
	sta_gridListCnt00.text = comSys.getGridRowCntText(ds_listDetail);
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
* 조회조건 보험사구분 설정
*/
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if (obj.value == "생보") {
		
		div_search.cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_insure.filter("STR_RELATION2 == 'L'");	//생보만 필터
		div_search.cbo_insure.value = "ISR100";		//생보라디오 선택시 "생보전체"
		
	} else if (obj.value == "손보") {
		
		div_search.cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_insure.filter("STR_RELATION2 == 'N'");	//생보만 필터
		div_search.cbo_insure.value = "ISR200";		//생보라디오 선택시 "생보전체"
		
	} else {
		div_search.cbo_insure.enable = false;	//보험사명 콤보 비활성화
		ds_insure.filter("");					//필터제거
		div_search.cbo_insure.value = "";		//공백설정 "전체"
 	}
	
}

function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(exGrid01, "지급상세내역(표준)_상세내역", "Sheet1", false); 
}

function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{	
	fnc_getDetail();
}

//상세탭 필터링
function div_search_rdo_caseGbn_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if(obj.value == "전체"){		
		ds_listDetail.filter("");
	
	}else{	
		ds_listDetail.filter("수수료구분=='"+ obj.value +"'");
	}
}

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
