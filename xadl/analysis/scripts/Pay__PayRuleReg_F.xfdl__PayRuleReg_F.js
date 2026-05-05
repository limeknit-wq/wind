/********************************************************************************
 * Name			: PayRuleReg_F.xfdl
 * Title		: 수수료규정등록(F)
 * Desc			: 수수료규정등록(F)
 * 작성자		: 손혜진
 * 작성일		: 2020.02.18
 * 변경사항		:
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

// 날짜 변수 설정
var fv_today;
var fv_tpgId; // 탭페이지
var fv_workGbn = ""; //탭구분
var fv_dsObj; // 데이터셋
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	div_search.exOrg_dept.SetComboCnt = gv_DeptCboCnt; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = gv_DeptCode; //기본조직코드

	//공통코드 설정
	var param = [
			 {code:"IS01", dsName:"ds_IS01", selecttype:"S", targetObj:div_search.cbo_insCd} //구분상세
			,{code:"IS01", dsName:"ds_IS01_G", targetObj:Tab00.tpg_maintainRule.exGrid00,bindcolumn:"보험사코드"}
			,{code:"IS39", dsName:"ds_IS39", selecttype:"B", targetObj:null} //납입방법
			,{code:"IS15_1", dsName:"ds_IS15_1", selecttype:"B", targetObj:null} //상품구분
			,{code:"IS70", dsName:"ds_IS70", selecttype:"B", targetObj:null} //지급구분
			,{code:"IS70_1", dsName:"ds_IS70_1", selecttype:"B", targetObj:null} //관리자수수료명
			,{code:"IS10", dsName:"ds_IS10", selecttype:"B", targetObj:Tab00.tpg_MngRule.div_input.cbo_rankCd} //직급코드
			,{code:"IS70_2", dsName:"ds_IS70_2", selecttype:"B", targetObj:null} //성과수수료명
			,{code:"IS894", dsName:"ds_IS894", selecttype:"B", targetObj:Tab00.tpg_maintainRule.div_input.cbo_payRank} //수수료직급
			
		];

	//공통코드 가져오기
	gfn_comCode(param);
	
	// 밸리데이션 설정
	Tab00.tpg_maintainRule.exGrid00.valid = "구분|required^구분상세|required^항목|required^구입년월|required^상태|required";
	
	fv_today = Base.date.getDate();
	fv_tpgId = Tab00.components[Tab00.tabindex];
	fv_workGbn = "환산";
	fv_dsObj = ds_jjRateRule;
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	ds_IS10.filter("CD_CODE == '' || STR_RELATION4 > '00'");
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
 /**
 * 조회
 */
function fn_search()
{
	fv_tpgId.exGrid00.clear();
	fv_dsObj.clearData();
	
	var sDeptCd	= div_search.exOrg_dept.getData();
	
	if(Base.isEmpty(sDeptCd[0].code)){
		alert("조직을 선택하세요.");
		return;
	}
	
	var insCd = comSys.transNullToEmpty(div_search.cbo_insCd.value); //보험사코드
	if(Base.isEmpty(insCd) && !(fv_workGbn == '관리자' || fv_workGbn == "성과")){
		alert("보험사를 선택하세요.");
		return;
	}
	
 	var schGbn = comSys.transNullToEmpty(div_search.rdo_schGbn.value); //조회구분
	
	ds_input.clearData();
	var nRow = ds_input.addRow();
	ds_input.setColumn(0,"구분",fv_workGbn);
	ds_input.setColumn(0,"사업단코드",sDeptCd[0].code);
	ds_input.setColumn(0,"본부코드",sDeptCd[1].code);
	ds_input.setColumn(0,"지점코드",sDeptCd[2].code);
	ds_input.setColumn(0,"보험사코드",insCd);
	ds_input.setColumn(0,"유지구분","");
	ds_input.setColumn(0,"수수료직급","");
	
	fsp_clear();
	fsp_addSearch("pay:PayRuleReg_F_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,fv_dsObj.name+"=ds_output"	// outDs
		,""// args 
		,"fn_afterSearch"
		,true
		);
}

/**
 * 저장 호출
 */
function fn_save()
{	
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(fv_dsObj))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    // 밸리데이션 체
	if(!comValid.isValid(fv_tpgId.exGrid00)) return;
	
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"pay:PayRuleReg_F_i"	// insert
			, "pay:PayRuleReg_F_i"	// update
			, "pay:PayRuleReg_F_d"	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0		// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);
		
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input="+fv_dsObj.name+":U"	// inDs
			,""	// outDs
			,"업무구분="+fv_workGbn// args 
			,"fn_afterSave"
			,true
		);
	}
}


/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	    	
	var sDeptCd	= div_search.exOrg_dept.getData();
	
	if(Base.isEmpty(sDeptCd[0].code)){
		alert("조직을 선택하세요.");
		return;
	}
	
	var insCd = comSys.transNullToEmpty(div_search.cbo_insCd.value); //보험사코드
	if(Base.isEmpty(insCd) && !(fv_workGbn == '관리자' || fv_workGbn == "성과")){
		alert("보험사를 선택하세요.");
		return;
	}
	
	switch(fv_tpgId.name){
		case "tpg_jjRateRule": //조정율등록
			fn_ds_jjRateRule_add(sDeptCd,insCd);
			break;
		case "tpg_maintainRule": //초회/유지수수료
			fn_ds_maintainRule_add(sDeptCd,insCd);
			break;
		case "tpg_MngRule":
			fn_ds_MngRule_add(sDeptCd,insCd);
			break;
		case "tpg_returnRule": //환수규정
			fn_ds_returnRule_add(sDeptCd,insCd);
			break;
		case "tpg_rsltRule": //성과수수료
			fn_ds_rsltRule_add(sDeptCd,insCd);
			break;
	}
	
	if(fv_workGbn == '환산' || fv_workGbn == "유지" || fv_workGbn == '환수'){
		fn_comboSearch(); // 상품구분
	}

}

/**
* 조정율등록 행추가
**/
function fn_ds_jjRateRule_add(sDeptCd,insCd){

	//기본값 셋팅
	var objDs = ds_jjRateRule;
	var nRow = objDs.addRow();
	
	objDs.setColumn(nRow,"본부",sDeptCd[0].code);
	objDs.setColumn(nRow,"지사",sDeptCd[1].code);
	objDs.setColumn(nRow,"지점",sDeptCd[2].code);
	objDs.setColumn(nRow,"보험사코드",insCd);
	
	objDs.setColumn(nRow,"시작일자",fv_today.substr(0,6)+"01");
	objDs.setColumn(nRow,"종료일자","99991231");
	
	objDs.setColumn(nRow,"조정율",0);
	objDs.setColumn(nRow,"조정율2",0);
	objDs.setColumn(nRow,"조정율3",0);
}

/**
* 초회/유지수수료 행추가
**/
function fn_ds_maintainRule_add(sDeptCd,insCd){
	//기본값 셋팅
	var objDs = ds_maintainRule;
	var nRow = objDs.addRow();
	
	objDs.setColumn(nRow,"본부",sDeptCd[0].code);
	objDs.setColumn(nRow,"지사",sDeptCd[1].code);
	objDs.setColumn(nRow,"지점",sDeptCd[2].code);
	objDs.setColumn(nRow,"보험사코드",insCd);
	
	objDs.setColumn(nRow,"시작일자",fv_today.substr(0,6)+"01");
	objDs.setColumn(nRow,"종료일자","99991231");
	
	objDs.setColumn(nRow,"초회수수료율",0);
	objDs.setColumn(nRow,"총지급율",0);
	objDs.setColumn(nRow,"총지급회차",0);
	objDs.setColumn(nRow,"선지급월",0);
	objDs.setColumn(nRow,"연체",0);
	objDs.setColumn(nRow,"수금이관",0);
	
	objDs.setColumn(nRow,"지급율01",0);
	objDs.setColumn(nRow,"지급율02",0);
	objDs.setColumn(nRow,"지급율03",0);
	objDs.setColumn(nRow,"지급율04",0);
	objDs.setColumn(nRow,"지급율05",0);
	objDs.setColumn(nRow,"지급율06",0);
	objDs.setColumn(nRow,"지급율07",0);
	objDs.setColumn(nRow,"지급율08",0);
	objDs.setColumn(nRow,"지급율09",0);
	objDs.setColumn(nRow,"지급율10",0);
	objDs.setColumn(nRow,"지급율11",0);
	objDs.setColumn(nRow,"지급율14",0);
	objDs.setColumn(nRow,"지급율15",0);
	objDs.setColumn(nRow,"지급율16",0);
	objDs.setColumn(nRow,"지급율17",0);
	objDs.setColumn(nRow,"지급율18",0);
	objDs.setColumn(nRow,"지급율19",0);
	objDs.setColumn(nRow,"지급율12",0);
	objDs.setColumn(nRow,"지급율13",0);
	objDs.setColumn(nRow,"지급율20",0);
	objDs.setColumn(nRow,"지급율21",0);
	objDs.setColumn(nRow,"지급율22",0);
	objDs.setColumn(nRow,"지급율23",0);
	objDs.setColumn(nRow,"지급율24",0);
	objDs.setColumn(nRow,"지급율25",0);
	objDs.setColumn(nRow,"지급율26",0);
	objDs.setColumn(nRow,"지급율27",0);
	objDs.setColumn(nRow,"지급율28",0);
	objDs.setColumn(nRow,"지급율29",0);
	objDs.setColumn(nRow,"지급율30",0);
	objDs.setColumn(nRow,"지급율31",0);
	objDs.setColumn(nRow,"지급율32",0);
	objDs.setColumn(nRow,"지급율33",0);
	objDs.setColumn(nRow,"지급율34",0);
	objDs.setColumn(nRow,"지급율35",0);
	objDs.setColumn(nRow,"지급율36",0);
}

/**
* 관리자규정 행추가
**/
function fn_ds_MngRule_add(sDeptCd,insCd){

	//기본값 셋팅
	var objDs = ds_MngRule;
	var nRow = objDs.addRow();
	
	objDs.setColumn(nRow,"본부",sDeptCd[0].code);
	objDs.setColumn(nRow,"지사",sDeptCd[1].code);
	objDs.setColumn(nRow,"지점",sDeptCd[2].code);
	
	objDs.setColumn(nRow,"시작일자",fv_today.substr(0,6)+"01");
	objDs.setColumn(nRow,"종료일자","99991231");
	
	objDs.setColumn(nRow,"시작구간",0);
	objDs.setColumn(nRow,"종료구간",0);
	objDs.setColumn(nRow,"수수료율",0);
}

/**
* 환수규정
**/
function fn_ds_returnRule_add(sDeptCd,insCd){
	//기본값 셋팅
	var objDs = ds_returnRule;
	var nRow = objDs.addRow();
	
	objDs.setColumn(nRow,"본부",sDeptCd[0].code);
	objDs.setColumn(nRow,"지사",sDeptCd[1].code);
	objDs.setColumn(nRow,"지점",sDeptCd[2].code);
	objDs.setColumn(nRow,"보험사코드",insCd);
	
	objDs.setColumn(nRow,"시작일자",fv_today.substr(0,6)+"01");
	objDs.setColumn(nRow,"종료일자","99991231");
	
	objDs.setColumn(nRow,"환수율2",0);
	objDs.setColumn(nRow,"환수율3",0);
	objDs.setColumn(nRow,"환수율4",0);
	objDs.setColumn(nRow,"환수율5",0);
	objDs.setColumn(nRow,"환수율6",0);
	objDs.setColumn(nRow,"환수율7",0);
	objDs.setColumn(nRow,"환수율8",0);
	objDs.setColumn(nRow,"환수율9",0);
	objDs.setColumn(nRow,"환수율10",0);
	objDs.setColumn(nRow,"환수율11",0);
	objDs.setColumn(nRow,"환수율14",0);
	objDs.setColumn(nRow,"환수율15",0);
	objDs.setColumn(nRow,"환수율16",0);
	objDs.setColumn(nRow,"환수율17",0);
	objDs.setColumn(nRow,"환수율18",0);
	objDs.setColumn(nRow,"환수율19",0);
	objDs.setColumn(nRow,"환수율12",0);
	objDs.setColumn(nRow,"환수율13",0);
	objDs.setColumn(nRow,"환수율20",0);
	objDs.setColumn(nRow,"환수율21",0);
	objDs.setColumn(nRow,"환수율22",0);
	objDs.setColumn(nRow,"환수율23",0);
	objDs.setColumn(nRow,"환수율24",0);
}                       

/**
* 성과수수료 행추가
**/
function fn_ds_rsltRule_add(sDeptCd,insCd){

	//기본값 셋팅
	var objDs = ds_rsltRule;
	var nRow = objDs.addRow();
	
	objDs.setColumn(nRow,"본부",sDeptCd[0].code);
	objDs.setColumn(nRow,"지사",sDeptCd[1].code);
	objDs.setColumn(nRow,"지점",sDeptCd[2].code);
	
	objDs.setColumn(nRow,"시작일자",fv_today.substr(0,6)+"01");
	objDs.setColumn(nRow,"종료일자","99991231");
	objDs.setColumn(nRow,"시작구간",0);
	objDs.setColumn(nRow,"종료구간",0);
	objDs.setColumn(nRow,"수수료율",0);
}

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{	
	fv_dsObj.enableevent = false;
	fv_dsObj.deleteRow(fv_dsObj.rowposition);
	fv_dsObj.enableevent = true;
}

/**
* 출력
*/
function fn_print()
{
	this.print(false);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {

	if(!comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) return;
	
	comSys.exportExcel2(fv_tpgId.exGrid00, "",fv_tpgId.text,false);   
	
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg, TrId)
{	
	switch(TrId){
		case "IS15_2":
			ds_IS15_2.insertRow(0);
			ds_IS15_2.setColumn(0,"NM_CODE","");
			break;
		default:
			fn_comboSearch(); //상품구분 조회
			sta_gridListCnt.text = comSys.getGridRowCntText(fv_dsObj);
	}
	
	
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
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
 /**
 * 상세구분 콤보 조회
 */
function fn_comboSearch()
{
	var deptCd = div_search.exOrg_dept.getData();
	var insGbn = ds_IS01.getColumn(ds_IS01.findRow("CD_CODE",div_search.cbo_insCd.value),"STR_RELATION2"); //ds_list.
	
	switch(insGbn){
		case "L":
			insGbn = "생보"
			break;
		case "N":
			insGbn = "손보"
			break;	
	}
// 	
// 	trace(deptCd[0].code);
// 	trace(insGbn);
// 	trace(fv_workGbn);
// 	
	fsp_clear();
	fsp_addSearch("pay:PayRuleReg_F_IS15_2", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_IS15_2=ds_out"	// outDs
		,"본부코드="+deptCd[0].code+" 생손보구분="+insGbn+" 구분="+fv_workGbn // args 
		,"fn_afterSearch"
		,false
		,false
		,false
		,"IS15_2"
		);
}

/**
 * 상품선택 팝업
 * @param insuCode 보험사코드
 * @param insuName 보험명
 * @return 선택한 상품정보
*/
function fn_gearchProduct(insuCode,insuName) {
	var p = {
        pv_sObjCD:insuCode
        ,pv_sObjNM:insuName
        ,pv_sInsureCD:""
        ,pv_sInsureNM:""
    }; // 파라미터
	
	// var rtn = comSys.openPopup("com::ProductList_p01.xfdl","ProductList_p01",p);
	var rtn = comSys.openPopup("com::ProductList_p02.xfdl", "ProductList_p01", p);
    
    if(Base.isEmpty(rtn)){
        return null;
    } // End of if
    
    return [
        rtn[1] // 상품명
        ,rtn[0] // 상품코드
    ];
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

// 상품조회
function Tab00_tpg_maintainRule_div_input_btn_goodsPop_onclick(obj:Button,  e:ClickEventInfo)
{
	var insuCode = comSys.transNullToEmpty(fv_dsObj.getColumn(fv_dsObj.rowposition,"보험사코드"));
	var insuName = div_search.cbo_insCd.text;
	var pop = null;
	
	if(insuCode == ""){
        comSys.showMsg("보험사를 선택해주세요.","E",null);
        return;
	} // End of if
	
	pop = fn_gearchProduct(insuCode,insuName);
	
	if(!Base.isEmpty(pop)){

        
        fv_dsObj.setColumn(fv_dsObj.rowposition,"상품명",pop[0]);
        fv_dsObj.setColumn(fv_dsObj.rowposition,"상품코드",pop[3]);
	} // End of if
}

/**
* 복사하기
**/
function fn_copyPaste_onkeydown(obj:exGrid, e:KeyEventInfo)
{
	if( e.ctrlKey && e.keycode == 67 ){
		gfn_CopyToClipboard(obj,"100");
	}
	else if( e.ctrlKey && e.keycode == 86 ){	
		gfn_CopyToClipboard(obj,"200");
	}
}

/**
* 보험사구분 필터
**/
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if(e.postvalue == ""){
		ds_IS01.filter("");
	}else{
		ds_IS01.filter("STR_RELATION2 == '"+e.postvalue+"'");
	}
}

/**
* 탭 이동시
**/
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	fv_tpgId = obj.components[e.postindex];
	
	switch(fv_tpgId.name){
		case "tpg_jjRateRule":
			fv_workGbn = "환산"; //조정율등록
			fv_dsObj = ds_jjRateRule;
		break;
		case "tpg_maintainRule":
			fv_workGbn = "유지"; //초회/유지수수료
			fv_dsObj 	= ds_maintainRule;
		break;
		case "tpg_MngRule":
			fv_workGbn = "관리자"; // 관리자규정
			fv_dsObj 	= ds_MngRule;
		break;
		case "tpg_returnRule":
			fv_workGbn = "환수"; //환수규정
			fv_dsObj 	= ds_returnRule;
		break;
		case "tpg_rsltRule":
			fv_workGbn = "성과"; //성과수수료
			fv_dsObj 	= ds_rsltRule;
		break;
	}
}

/**
* 조회구분 제어
**/
function div_search_rdo_schGbn_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	
	if(e.postvalue == "현재규정"){
		fv_dsObj.filter(" 시작일자 <= '"+fv_today+"' && 종료일자 >= '"+fv_today+"' ");
	}else{
		fv_dsObj.filter("");
	}
}

function stc_00_onclick(obj:Static,  e:ClickEventInfo)
{
	
}
