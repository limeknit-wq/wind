/********************************************************************************
 * Name			: PayFpRecommenddation.xfdl
 * Title		: FP추천수당
 * Desc			: FP추천수당
 * 작성자		: B.S.H
 * 작성일		: 2019.03.26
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
	
	//공통코드 생손보 추가 적용가능하게...
    var param_STR_RELATION
    //공통코드 설정
	var param_STR_RELATION = [
		{code:"IS01",dsName:"ds_insure",selecttype:"A",targetObj:div_search.cbo_insure, STR_RELATION:"STR_RELATION3"}	// 원수사..생손보포함해서..
	];
	// 공통코드 가져오기.
    gfn_comCode_STR_RELATION(param_STR_RELATION);
	
	div_search.exOrg_dept.exFn_compoClear();
	div_search.exOrg_dept.SetComboCnt = 5;//gv_DeptCboCnt; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = gv_DeptCode; //기본조직코드	


	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	var nBToday		= Base.date.addMonth(today, -1); //1개월 전
	
	div_search.cp_monthCal01.setData(nBToday);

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
	var nSDate = div_search.cp_monthCal01.getData();
	var sSearchGbn = comSys.transNullToEmpty(div_search.Radio01.value);
	var sInsureGbn = comSys.transNullToEmpty(div_search.Radio00.value);
	var sInsureCD = comSys.transNullToEmpty(div_search.cbo_insure.value);
		
	ds_input.clearData();
	var nRow = ds_input.addRow();
	
 	ds_input.setColumn(0,"마감년월",nSDate);
 	ds_input.setColumn(0,"본부코드",sDeptCd[0].code);
	ds_input.setColumn(0,"지사코드",sDeptCd[1].code);
	ds_input.setColumn(0,"지점코드",sDeptCd[2].code);
	ds_input.setColumn(0,"센터코드",sDeptCd[3].code);	
	ds_input.setColumn(0,"팀코드",sDeptCd[4].code);	
 	// ds_input.setColumn(0,"사원코드",sawonCD); 
 	// ds_input.setColumn(0,"조회구분",sSearchGbn); 
 	ds_input.setColumn(0,"보험사구분",sInsureGbn); 
	ds_input.setColumn(0,"보험사코드",sInsureCD); 
	
	
	if(sSearchGbn == 'M'){ //사업단별
		fsp_clear();
		fsp_addSearch("pay:PayBalanceBnsF_MCB_S", false); // FSP = pay:PayBalanceBnsF_MCB_S
		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_input"	// inDs
			, "ds_list=ds_output"	// outDs
			, "" // args
			, "fn_afterSearch"      // 데이터셋 후처리..
			, true
		);
	}
	else if(sSearchGbn == 'B'){ //보험사별
		fsp_clear();
		fsp_addSearch("pay:PayBalanceBnsF_MCB_S1", false); // FSP = pay:PayBalanceBnsF_MCB_S1
		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_input"	// inDs
			, "ds_list=ds_output"	// outDs
			, "" // args
			, "fn_afterSearch"      // 데이터셋 후처리..
			, true
		);
	}
	
	exGrid00.setFormatColProperty(3, "band", "left");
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
	comSys.exportExcel2(exGrid00, "수입지급대차(표준)", "Sheet1", false); 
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

// ---- Tree Start ---------//
function exGrid00_cantreestatuschange(obj:Grid, e:GridTreeStatusEventInfo)
{
	this.treeStatus = 1;
}

function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var objDs = this[obj.binddataset];
	var saCode = '';
	 
	if (this.treeStatus == 1) 
	{
		this.treeStatus = 0;
		return;
	} 
	var childRow = obj.getTreeChildRow(objDs.rowposition, 0, true);

	// 자식 노드가 존재할 경우
	if (childRow >= 0) 
	{
		var gridRow = obj.getTreeRow(objDs.rowposition);
		if (obj.isTreeCollapsedRow(childRow, true)) 
		{
			obj.setTreeStatus(gridRow, true);
						
		}
		else 
		{
			obj.setTreeStatus(gridRow, false);
			
		}
	}

	this.treeStatus = 0; 
}

//트리 접었다 펴기
function btn2_onclick(obj:Button,  e:ClickEventInfo)
{
	exGrid00.treeinitstatus = "collapse,all";
}

function btn1_onclick(obj:Button,  e:ClickEventInfo)
{
	exGrid00.treeinitstatus = "expand,all";
}

//---  Tree End -------------// 

function searchRadio_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if (obj.value =="M") {
		ds_list.clearData();
		exGrid00.formatid = "사업단";
	}
	if (obj.value =="B") {
		ds_list.clearData();
		exGrid00.formatid = "보험사";
	}
}
