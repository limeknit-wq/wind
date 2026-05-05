/********************************************************************************
 * Name			: AuthorityRequestPgm.xfdl
 * Title		: 사업단 권한신청
 * Desc			: 
 * 작성자		: 손혜진
 * 작성일		: 2020.05.22
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_today;
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	div_search.exOrg_dept.SetComboCnt = 5;//gv_DeptCboCnt; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = gv_DeptCode; //기본조직코드
	
	//공통코드 설정
	var param = [
			 {code:"HU286"	, dsName:"ds_HU286"	  , selecttype:"A", targetObj:div_search.cbo_state} //승인상태
			,{code:"HU286"	, dsName:"ds_HU286_S" , selecttype:"S", targetObj:cbo_stateSave} 		//승인상태 - 저장
			,{code:"HU286"	, dsName:"ds_HU286_G" , targetObj:exGrid00,bindcolumn:"승인상태", edit:false}
			,{code:"OG25"	, dsName:"ds_OG25" 	  , targetObj:exGrid00,bindcolumn:"변경조직권한코드", edit:false}
		];
		 
	//공통코드 가져오기
	gfn_comCode(param);
	
	// 조회 조건 날짜 셋팅
	fv_today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(fv_today);
	
	div_search.cp_periodCal.setData([thisMonthFirstDate, fv_today]);
	
	// 밸리데이션 설정
	exGrid00.valid = "요청사원명|required^대상사원명|required^변경조직권한코드|required^변경권한코드|required";
	
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	fnc_getComboData();
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
// 권한, 조직권한 가져오기.
function fnc_getComboData(){

    fsp_clear();
	fsp_addSearch("insaorg:AuthChange_01_s", false);  
	// connect the server 
	
	fsp_callService("",""
					,""	// inDs
					,"ds_syAuth=ds_output"	// 권한 콤보
					,"구분=s1"	// args  
					,"fn_afterGetCombo" //---- 콜백
					,true);
						
     
} 

// 권한, 조직권한 가져오기 콜백
function fn_afterGetCombo(ErrorCode, ErrorMsg){
	if(ErrorCode > -1)
    {
        //comSys.showMsg("I0004","I");
        ds_syAuth.filter("권한코드 <> '00005'");	         
       
    }
    else {
        comSys.showMsg("에러 발생","E");
        return false;
    }
}
 
/**
 *  조회 
 */ 
function fn_search()
{ 
	exGrid00.clear();
	ds_input.clearData();
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	
	if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = gv_DeptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var nRow		= ds_input.addRow();
	var fromToDt	= div_search.cp_periodCal.getData();
	var sawonCD		= comSys.transNullToEmpty(div_search.edt_SawonCd.value); //사원코드
	var state		= comSys.transNullToEmpty(div_search.cbo_state.value);
	
	
	ds_input.setColumn(nRow, "점포코드"	, sCd_Dept);
	ds_input.setColumn(nRow, "시작일자"	, fromToDt[0]);
	ds_input.setColumn(nRow, "종료일자"	, fromToDt[1]);
	ds_input.setColumn(nRow, "사원코드"	, sawonCD);
	ds_input.setColumn(nRow, "승인상태"	, state);

	fsp_clear();
	fsp_addSearch("insaorg:AuthorityRequestPgm_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""
		,"fn_afterSearch"
		,true
	);
}

/**
 *  저장
 */
function fn_save(obj:Button,  e:ClickEventInfo) {
	
	if(ds_list.findRow("체크",1) > -1){
		alert("선택된 건이 있습니다. 체크해제 후 저장 하세요.");
		return;
	}
	
	// 저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010", "I");
		return;
	}

    // 밸리데이션 체크
	if(!comValid.isValid(exGrid00)) return;
	
	var fRow = ds_list.findRowExpr("조직권한코드 == 변경조직권한코드 && 권한코드 == 변경권한코드 && getRowType(currow) <> Dataset.ROWTYPE_NORMAL");
	
	if(fRow > -1){
		alert("기존 권한과 동일한 사원이 있습니다.");
		ds_list.rowposition = fRow;
		return;
	}
   
    // 저장하시겠습니까 질의
    if(comSys.showMsg("C0001", "Q")) {
		fsp_clear();
		fsp_addSave(
			"insaorg:AuthorityRequestPgm_i"		// insert
			, "insaorg:AuthorityRequestPgm_i"	// update
			, "insaorg:AuthorityRequestPgm_d"	// delete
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
			, "ds_input=ds_list:U"	// inDs
			, ""	// outDs
			, ""	// args
			, "fn_afterSave"
			, false
		);
	}
}

// 행추가
function btn_add_onclick(obj:Button,  e:ClickEventInfo)
{
	var nRow = ds_list.addRow();
	
	ds_list.setColumn(nRow,"신청일자",fv_today);
	ds_list.setColumn(nRow,"승인상태","신청");
	ds_list.setColumn(nRow,"등록사원코드",gv_userId);
	ds_list.setColumn(nRow,"등록사원명",gv_userName);
	ds_list.setColumn(nRow,"조직권한명","");
	ds_list.setColumn(nRow,"권한명","");
}

// 행삭제
function btn_delete_onclick(obj:Button,  e:ClickEventInfo) {
		
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
}


// 엑셀 다운로드 호출
function fn_excel() {
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(exGrid00, "", "Sheet1", false);
	}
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
function fn_afterSave(ErrorCode, ErrorMsg, trId)
{
	if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]); 
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal()
{
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   return sDeptCd;
}

/**
* 사원찾기 / 초기화
*/
function fn_schSawon(nActType, nDataset:Dataset) {
	
	var oArgs;
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
	
	if(Base.isEmpty(rtn)) return;
	
	if(nActType == "S"){
	
		div_search.edt_SawonCd.value = rtn[0];
		div_search.edt_SawonNm.value = rtn[1];
		return;
	}
	
	nDataset.enableevent = false;
	var nRow = nDataset.rowposition;
	nDataset.setColumn(nRow, nActType+"사원코드"	, rtn[0]);
	nDataset.setColumn(nRow, nActType+"사원명"		, rtn[1]);
	nDataset.setColumn(nRow, nActType+"사원직책"	, rtn[4]);
	
	if(nActType == "대상"){
		
		nDataset.setColumn(nRow, "사업단명"		, rtn[46]);
		nDataset.setColumn(nRow, "본부명"		, rtn[6]);
		nDataset.setColumn(nRow, "지점명"		, rtn[10]);
		nDataset.setColumn(nRow, "센터명"		, rtn[62]);
		nDataset.setColumn(nRow, "팀명"			, rtn[12]);
		nDataset.setColumn(nRow, "조직권한코드"	, rtn[42]);
		nDataset.setColumn(nRow, "조직권한명"	, rtn[64]);
		nDataset.setColumn(nRow, "권한코드"		, rtn[34]);
		nDataset.setColumn(nRow, "권한명"		, rtn[35]);
		
		nDataset.setColumn(nRow, "변경조직권한코드"	, rtn[42]);
		nDataset.setColumn(nRow, "변경권한코드"		, rtn[34]);
		
	}
	nDataset.enableevent = true;
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

/**
* 본사승인
**/
function btn_state_onclick(obj:Button,  e:ClickEventInfo)
{
	var fRow = ds_list.findRow("체크",1);
	
	if(fRow < 0){
		alert("선택된 건이 없습니다.");
		return;
	}
	
	fRow = ds_list.findRowExpr("체크 == 1 && 승인상태 <> '신청'");
	
	if(fRow > -1){
		alert("이미 승인이 완료된 건이 존재합니다.");
		ds_list.rowposition = fRow;
		return;
	}
	
	var st = cbo_stateSave.value;
	if(!(st == '승인' || st == '반려')){
		alert("승인상태를 선택하세요.");
		return;
	}
		
	if(!comSys.showMsg("선택된 건을 "+st+" 하시겠습니까?", "Q")) return;

	ds_list.filter("체크 == 1 && 승인상태 == '신청'");
	ds_in_ok.copyData(ds_list,true);
	ds_list.filter("");
	
	fsp_addMulti("insaorg:AuthorityRequestPgm_ok", "", 0, "", "N");
	
	// 서버 호출
	fsp_callService(
		""
		, ""
		, "ds_input=ds_in_ok"	// inDs
		, ""	// outDs
		, "승인상태i="+st	// args
		, "fn_afterSave"
		, false
	);
		

}




// 사원 찾기
function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("S", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo) {

	div_search.edt_SawonCd.value = "";
	div_search.edt_SawonNm.value = "";
	
}   

/**
* 사원찾기
**/
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	if(ds_list.getRowType(e.row) <> Dataset.ROWTYPE_INSERT) return;
	
	var tooltiptext = obj.getCellProperty("body",e.cell,"tooltiptext");
	
	switch(tooltiptext){
		case "신청사원":
			fn_schSawon("대상", ds_list);
			break;
		case "요청사원":
			fn_schSawon("요청", ds_list);
			break;
	}
	
}

/**
* 권한레벨, 권한명 필터
**/
function exGrid00_ondropdown(obj:Grid, e:GridEditEventInfo)
{
	//신청권한레벨 팝업발생시 전체권한이 아니면 전체 선택 불가
	var colIdx = obj.getBindCellIndex("body","변경조직권한코드"); 
	if(colIdx == e.cell && gv_orgAuthCode <> '00'){
		
		ds_OG25.filter("CD_CODE <> '00'");
	}
	
	//신청권한명 팝업발생시 신청권한레벨에 따라 항목 필터
	colIdx = obj.getBindCellIndex("body","변경권한코드"); 
	if(colIdx == e.cell){
		var orgAuth = ds_list.getColumn(e.row,"변경조직권한코드"); 
		
		ds_syAuth.filter("권한분류 == '"+orgAuth+"'");
	}
	
}

/**
* 권한명 필터해제
**/
function exGrid00_oncloseup(obj:Grid, e:GridEditEventInfo)
{

	var colIdx = obj.getBindCellIndex("body","변경조직권한코드"); //신청권한레벨 선택 끝나면 필터 초기화
	if(colIdx <> e.cell){
		ds_OG25.filter("");
		return;
	}
	
	colIdx = obj.getBindCellIndex("body","변경권한코드"); //신청권한명 선택 끝나면 필터 초기화
	if(colIdx <> e.cell){
		ds_syAuth.filter("");
		return;
	}
}


/**
* 신청권한레벨 변경시 신청 권한명 리셋
**/
function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	if(e.columnid <> "변경조직권한코드") return;
	
	ds_list.setColumn(e.row,"변경권한코드",""); //신청 권한명

}
