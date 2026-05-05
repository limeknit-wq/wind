/********************************************************************************
 * Name			: PayRuleReg.xfdl
 * Title		: 수수료규정등록
 * Desc			: 수수료규정등록
 * 작성자		: 박지영
 * 작성일		: 2020.01.29
 * 변경사항	:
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
var fv_fspName="";

var fv_sCdDept = gv_DeptCode;
var fv_deptLevel = gv_DeptCboCnt;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드
var fv_InsureGbnIdx;

var orgCode = comSys.getUserInfo("직상점포");
var orgAuth = comSys.getUserInfo("조직권한코드");
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);

	//공통코드 설정
	var param = [
			 {code:"IS01", dsName:"ds_insureCode", selecttype:"", targetObj:null} //Tab_보험구분
			,{code:"IS70_1", dsName:"ds_IS70_1", selecttype:"B", targetObj:null} //관리자수수료명
			,{code:"IS70", dsName:"ds_IS70", selecttype:"B", targetObj:null} //지급구분
			,{code:"IS39", dsName:"ds_IS39", selecttype:"B", targetObj:null} //납입방법(납입주기)
			,{code:"IS500", dsName:"ds_IS500", selecttype:"", targetObj:null} //건별예외규정(FP유지규정)
			,{code:"IS500", dsName:"ds_IS500_1", targetObj:Tab00.tpg_maintainRule.exGrid00, bindcolumn:"규정타입" ,edit:"false"}
			,{code:"IS501", dsName:"ds_IS501", selecttype:"", targetObj:null}//건별예외규정(FP환수규정)
			,{code:"IS501", dsName:"ds_IS501_1", targetObj:Tab00.tpg_returnRule.exGrid00, bindcolumn:"규정타입" ,edit:"false"}
			,{code:"IS502", dsName:"ds_IS502", selecttype:"", targetObj:null} //건별예외규정(관리자규정)
		];

	//공통코드 가져오기
	gfn_comCode(param);
	
	// 밸리데이션 설정
	//Tab00.tpg_maintainRule.exGrid00.valid = "구분|required^구분상세|required^항목|required^구입년월|required^상태|required";
	
	fv_today = Base.date.getDate();
	fv_tpgId = Tab00.components[Tab00.tabindex];
	fv_dsObj = ds_jjRateRule;
	fv_InsureGbnIdx = Tab00.tpg_jjRateRule.Div00.Radio00.index;
	fv_workGbn = "조정율";
	
	Tab00.tpg_maintainRule.div_input.Div00.Edit03.value=2;	// 초회/유지수수료 - 일괄적용 - 적용시작회차
	Tab00.tpg_maintainRule.div_input.Div00.Edit04.value=60; // 초회/유지수수료 - 일괄적용 - 적용종료회차
	
	
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	fn_treeSearch("init");
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
  /**
 * 사용자정보 조회
 */
function fn_treeSearch(gbn){
	var sCd_Dept = "";	
	
	// 00:회사, 02:본부, 03:지사 , 04:지점, 05:팀, 99:FP
	switch(gv_orgAuthCode){
		case "00":
			sCd_Dept = '0000000000'; // 선택이 없으면 기본 회사전체코드 넣어주기.
			break;
		case "02":
			sCd_Dept = comSys.getUserInfo("사업단");
			break;
		case "03":
			sCd_Dept = comSys.getUserInfo("본부");
			break;
		case "04":
			sCd_Dept = comSys.getUserInfo("지점");
			break;
		case "05":
			sCd_Dept = comSys.getUserInfo("센터");
			break;
		default:
			sCd_Dept = orgCode; // 직상점포
	}
	
	ds_in_tree.clearData();
	ds_in_tree.addRow();
	ds_in_tree.setColumn(0, "CD_DEPT", sCd_Dept);
	ds_in_tree.setColumn(0, "sGbn",chk_closeYn.value);
  
	fsp_clear();
	fsp_addSearch("insaorg:sel_sawon_tree", false);
		
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_in_tree"	// inDs
		,"ds_tree=ds_output"	// outDs
		,""
		,"fn_afterSearch"
		,false
		,false
		,false
		,"tree"
	);
}

 function fn_prdKindSearch(insGbn){
	fsp_clear();
	fsp_addSearch("pay:PayRuleReg_FF_prdKind", false); 
		
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_prdKind=ds_output"	// outDs
		,"보험사구분="+insGbn
		,""
		,false
		,false
		,false
		,""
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
    
    fn_DataChk();
    
    // 밸리데이션 체크
	if(!comValid.isValid(fv_tpgId.exGrid00)) return;
	
	switch(fv_tpgId.name){
		case "tpg_jjRateRule": //조정율등록
			fv_fspName = "pay:PayRuleReg_i_jjRate_MEGAF"; // gv_fspGroup 삭제
			break;
		case "tpg_maintainRule": //초회/유지수수료
			fv_fspName = "pay:PayRuleReg_i_maintain_MEGAF";  // gv_fspGroup 삭제
			break;
		case "tpg_MngRule": //관리자규정
			fv_fspName = "pay:PayRuleReg_i_Mng_MEGAF";  // gv_fspGroup 삭제
			break;
		case "tpg_returnRule": //환수규정
			fv_fspName = "pay:PayRuleReg_i_return_MEGAF";  // gv_fspGroup 삭제
			break;
	}

    //저장하시겠습니까 질의
    if(comSys.showMsg("수수료규정-저장을 하시겠습니까? ["+fv_tpgId.text+"]","Q"))
    {
		fsp_clear();
		fsp_addSave(
			fv_fspName	// insert
			, fv_fspName	// update
			, ""	// delete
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
			,"ds_input="+fv_dsObj.name+":U"	// inDs
			,""	// outDs
			,""// args 
			,"fn_afterSave"
			,true
		);
	}
}

//삭제
function fn_delete()
{	
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(fv_dsObj))
    {
        comSys.showMsg("I0010","I");
        return;
    }
    
    // 밸리데이션 체크
	if(!comValid.isValid(fv_tpgId.exGrid00)) return;
	
	switch(fv_tpgId.name){
		case "tpg_jjRateRule": //조정율등록
			fv_fspName = "pay:PayRuleReg_d_jjRate_MEGAF"; 
			break;
		case "tpg_maintainRule": //초회/유지수수료
			fv_fspName = "pay:PayRuleReg_d_maintain_MEGAF";
			break;
		case "tpg_MngRule": //관리자규정
			fv_fspName = "pay:PayRuleReg_d_Mng_MEGAF";
			break;
		case "tpg_returnRule": //환수규정
			fv_fspName = "pay:PayRuleReg_d_return_MEGAF";
			break;
	}
	
    //저장하시겠습니까 질의
    if(comSys.showMsg("수수료규정-삭제를 하시겠습니까? ["+fv_tpgId.text+"]","Q"))
    {
		
		fsp_clear();
		fsp_addSave(
			""	// insert
			, ""	// update
			, fv_fspName	// delete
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
			,"ds_input="+fv_dsObj.name+":U"	// inDs
			,""	// outDs
			,""// args 
			,"fn_afterDelete"
			,true
		);
	}
}

/**
* 출력
*/
function fn_print()
{
	this. print(false);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	
	if(!comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) return;
	
	comSys.exportExcel2(fv_tpgId.exGrid00, "", fv_tpgId.text,false);   
	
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
		case "tree":
			Div00.grd_tree.treeinitstatus = "collapse,null"; 
			Div00.grd_tree.setTreeStatus(0,true);
			sta_gridListCnt1.text = comSys.getGridRowCntText(ds_tree);
			
			var nIsGgn = ds_insureCode.getColumn(ds_insureCode.rowposition, "STR_RELATION2"); //보험사 구분
			if(nIsGgn == 'L'){
				nIsGgn = "생보";
			} else {
				nIsGgn = "손보";
			}
			
			fn_prdKindSearch(nIsGgn);
		break;
		default:
			sta_gridListCnt.text = comSys.getGridRowCntText(fv_dsObj);
	}
	
	fn_setOrgTree();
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
		fn_DataSelect(fv_dsObj, Tab00.tabindex);
	}
}

/**
 * 삭제 콜백
 */
function fn_afterDelete(ErrorCode, ErrorMsg) 
{
	if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]); 
	} else {
		comSys.showMsg("삭제되었습니다.", "I");
		fn_DataSelect(fv_dsObj, Tab00.tabindex);
	}
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
// Data 조회
function fn_DataSelect(obj:Dataset, nTabIdx) {
	var nCAT, nGBN, nDataset;
	var nCode = ds_insureCode.getColumn(ds_insureCode.rowposition, "CD_CODE"); //보험사 코드
	var nIsGgn = ds_insureCode.getColumn(ds_insureCode.rowposition, "STR_RELATION2"); //보험사 구분
	var sDeptCd = ds_tree.getColumn(ds_tree.rowposition, "사업단");
	
	if(Base.isEmpty(sDeptCd)){
		comSys.showMsg("조직을 선택하세요.", "I");
		return;
	}
	
	if(nIsGgn == 'L'){
		nIsGgn = "생보";
	} else {
		nIsGgn = "손보";
	}
	
	fn_prdKindSearch(nIsGgn);	
	
	switch(nTabIdx) {
		case 0 : // 조정율
			nGBN	= "";
			nCAT	= "환산";
			break;
		case 1 : // 초회&유지수수료
			nGBN	= Tab00.tpg_maintainRule.Radio00.value;  //현재규정(Y), 전체(N)
			nCAT	= "유지";
			break;
		case 2 : // 관리자규정
			nGBN	= "";
			nCAT	= "관리자";
			break;
		case 3 : // 환수규정
			nGBN	= "";
			nCAT	= "환수";
			break;
		default :;
	} // end of switch
	
	ds_input.setColumn(0,"보험사코드",nCode);
	ds_input.setColumn(0,"구분",nCAT);
	ds_input.setColumn(0,"유지구분",nGBN);
	
	fsp_clear();
	fsp_addSearch("pay:PayRuleReg_FF_s", false); // PayRuleReg_FF_s  FSP는 본부, 지사, 지점, 팀으로 되어있음
		
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs 조회조건은 (사업단, 본부, 지점, 센터 ...)
		,fv_dsObj.name+"=ds_output"	// outDs
		,""
		,"fn_afterSearch"
		,false
		,false
		,false
		,""
	);
}



/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	    	
	var sBonbuCd = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition, "사업단"));
	
	if(Base.isEmpty(sBonbuCd)){
		comSys.showMsg("조직을 선택하세요.", "I");
		return;
	}
	
	var insCd = ds_insureCode.getColumn(ds_insureCode.rowposition, "CD_CODE"); //보험사 코드
	if(Base.isEmpty(insCd) && !(fv_tpgId.name == 'tpg_MngRule')){
		comSys.showMsg("보험사를 선택하세요.", "I");
		return;
	}
	
	var sJisaCd = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition, "본부"));
	var sJijumCd = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition, "지점"));
	var sTeamCd = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition, "센터"));
	
	var sBonbuNm = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.findRowExpr("점포코드 == '"+sBonbuCd+"' && comSys.transNullToEmpty(사원코드) == ''"), "점포명")); // 사업단명
	var sJisaNm = ""; // 본부명
	var sJijumNm = ""; // 지점명
	var sTeamNm = ""; // 센터명
	
	if(sJisaCd != "") {
		sJisaNm = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.findRowExpr("점포코드 == '"+sJisaCd+"' && comSys.transNullToEmpty(사원코드) == ''"), "점포명")); 
	}
	
	if(sJijumCd != ""){
		sJijumNm = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.findRowExpr("점포코드 == '"+sJijumCd+"' && comSys.transNullToEmpty(사원코드) == ''"), "점포명")); 
	}
	
	if(sTeamCd != ""){
		sTeamNm = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.findRowExpr("점포코드 == '"+sTeamCd+"' && comSys.transNullToEmpty(사원코드) == ''"), "점포명")); 
	}

	switch(fv_tpgId.name){
		case "tpg_jjRateRule": //조정율등록
			fn_ds_jjRateRule_add(sBonbuCd,sJisaCd,sJijumCd,sTeamCd,sBonbuNm,sJisaNm,sJijumNm,sTeamNm);
			break;
		case "tpg_maintainRule": //초회/유지수수료
			fn_ds_maintainRule_add(sBonbuCd,sJisaCd,sJijumCd,sTeamCd,sBonbuNm,sJisaNm,sJijumNm,sTeamNm);
			break;
		case "tpg_MngRule": //관리자규정
			fn_ds_MngRule_add(sBonbuCd,sJisaCd,sJijumCd,sTeamCd,sBonbuNm,sJisaNm,sJijumNm,sTeamNm);
			break;
		case "tpg_returnRule": //환수규정
			fn_ds_returnRule_add(sBonbuCd,sJisaCd,sJijumCd,sTeamCd,sBonbuNm,sJisaNm,sJijumNm,sTeamNm);
			break;
	}

}

/**
* 조정율등록 행추가
**/
function fn_ds_jjRateRule_add(sBonbuCd,sJisaCd,sJijumCd,sTeamCd,sBonbuNm,sJisaNm,sJijumNm,sTeamNm){

	//기본값 셋팅
	var objDs = ds_jjRateRule;
	var nRow = objDs.addRow();
	
	objDs.setColumn(nRow,"사업단",sBonbuCd);
	objDs.setColumn(nRow,"사업단명",sBonbuNm);
	objDs.setColumn(nRow,"본부",sJisaCd);
	objDs.setColumn(nRow,"본부명",sJisaNm);
	objDs.setColumn(nRow,"지점",sJijumCd);
	objDs.setColumn(nRow,"지점명",sJijumNm);
	
	objDs.setColumn(nRow,"보험사구분",ds_insureCode.getColumn(ds_insureCode.rowposition,"STR_RELATION2"));
	objDs.setColumn(nRow,"보험사코드",ds_insureCode.getColumn(ds_insureCode.rowposition,"CD_CODE"));
	objDs.setColumn(nRow,"보험사명",ds_insureCode.getColumn(ds_insureCode.rowposition,"NM_CODE"));
	
	objDs.setColumn(nRow,"시작일자",fv_today.substr(0,6)+"01");
	objDs.setColumn(nRow,"종료일자","99991231");
	objDs.setColumn(nRow,"지급기준","원수환산");
}

/**
* 초회/유지수수료 행추가
**/
function fn_ds_maintainRule_add(sBonbuCd,sJisaCd,sJijumCd,sTeamCd,sBonbuNm,sJisaNm,sJijumNm,sTeamNm){ // 파라미터 (사업단, 본부, 지점, 팀)코드
	//기본값 셋팅
	var objDs = ds_maintainRule;
	var nRow = objDs.addRow();
	
	objDs.setColumn(nRow,"사업단",sBonbuCd);
	objDs.setColumn(nRow,"사업단명",sBonbuNm);
	objDs.setColumn(nRow,"본부",sJisaCd);
	objDs.setColumn(nRow,"본부명",sJisaNm);
	objDs.setColumn(nRow,"지점",sJijumCd);
	objDs.setColumn(nRow,"지점명",sJijumNm);
	objDs.setColumn(nRow,"센터",sTeamCd);
	objDs.setColumn(nRow,"센터명",sTeamNm);
	objDs.setColumn(nRow,"사원코드",ds_tree.getColumn(ds_tree.rowposition,"사원코드"));
	objDs.setColumn(nRow,"사원명",ds_tree.getColumn(ds_tree.rowposition,"사원명"));
	
	objDs.setColumn(nRow,"보험사구분",ds_insureCode.getColumn(ds_insureCode.rowposition,"STR_RELATION2"));
	objDs.setColumn(nRow,"보험사코드",ds_insureCode.getColumn(ds_insureCode.rowposition,"CD_CODE"));
	objDs.setColumn(nRow,"보험사명",ds_insureCode.getColumn(ds_insureCode.rowposition,"NM_CODE"));

	objDs.setColumn(nRow,"시작일자",fv_today.substr(0,6)+"01");
	objDs.setColumn(nRow,"종료일자","99991231");
	objDs.setColumn(nRow,"초회수수료율",0);
	objDs.setColumn(nRow,"총지급율",0);
	objDs.setColumn(nRow,"지급기준","수입수수료");
	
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
	objDs.setColumn(nRow,"지급율37",0);
	objDs.setColumn(nRow,"지급율38",0);
	objDs.setColumn(nRow,"지급율39",0);
	objDs.setColumn(nRow,"지급율40",0);
	objDs.setColumn(nRow,"지급율41",0);
	objDs.setColumn(nRow,"지급율42",0);
	objDs.setColumn(nRow,"지급율43",0);
	objDs.setColumn(nRow,"지급율44",0);
	objDs.setColumn(nRow,"지급율45",0);
	objDs.setColumn(nRow,"지급율46",0);
	objDs.setColumn(nRow,"지급율47",0);
	objDs.setColumn(nRow,"지급율48",0);
	objDs.setColumn(nRow,"지급율49",0);
	objDs.setColumn(nRow,"지급율50",0);
	objDs.setColumn(nRow,"지급율51",0);
	objDs.setColumn(nRow,"지급율52",0);
	objDs.setColumn(nRow,"지급율53",0);
	objDs.setColumn(nRow,"지급율54",0);
	objDs.setColumn(nRow,"지급율55",0);
	objDs.setColumn(nRow,"지급율56",0);
	objDs.setColumn(nRow,"지급율57",0);
	objDs.setColumn(nRow,"지급율58",0);
	objDs.setColumn(nRow,"지급율59",0);
	objDs.setColumn(nRow,"지급율60",0);
}

/**
* 관리자규정 행추가
**/
function fn_ds_MngRule_add(sBonbuCd,sJisaCd,sJijumCd,sTeamCd,sBonbuNm,sJisaNm,sJijumNm,sTeamNm){

	//기본값 셋팅
	var objDs = ds_MngRule;
	var nRow = objDs.addRow();
	
	objDs.setColumn(nRow,"사업단",sBonbuCd);
	objDs.setColumn(nRow,"사업단명",sBonbuNm);
	objDs.setColumn(nRow,"본부",sJisaCd);
	objDs.setColumn(nRow,"본부명",sJisaNm);
	objDs.setColumn(nRow,"지점",sJijumCd);
	objDs.setColumn(nRow,"지점명",sJijumNm);
	
	objDs.setColumn(nRow,"보험사구분",ds_insureCode.getColumn(ds_insureCode.rowposition,"STR_RELATION2"));
	objDs.setColumn(nRow,"보험사코드",ds_insureCode.getColumn(ds_insureCode.rowposition,"CD_CODE"));
	objDs.setColumn(nRow,"보험사명",ds_insureCode.getColumn(ds_insureCode.rowposition,"NM_CODE"));
	
	objDs.setColumn(nRow,"시작일자",fv_today.substr(0,6)+"01");
	objDs.setColumn(nRow,"종료일자","99991231");
	objDs.setColumn(nRow,"시작구간",0);
	objDs.setColumn(nRow,"종료구간",0);
	objDs.setColumn(nRow,"수수료율",0);
	objDs.setColumn(nRow,"추가수수료율",0);
	
	objDs.setColumn(nRow,"수수료명", "오버라이드");
	objDs.setColumn(nRow, "지급구분", "원수환산")
}

/**
* 환수규정
**/
function fn_ds_returnRule_add(sBonbuCd,sJisaCd,sJijumCd,sTeamCd,sBonbuNm,sJisaNm,sJijumNm,sTeamNm){
	//기본값 셋팅
	var objDs = ds_returnRule;
	var nRow = objDs.addRow();
	
	var sInsureCD = "";
	
	if(ds_insureCode.getColumn(ds_insureCode.rowposition,"STR_RELATION2") == 'L'){
		sInsureCD = "생보";
	} else {
		sInsureCD = "손보";
	}

	objDs.setColumn(nRow,"사업단",sBonbuCd);
	objDs.setColumn(nRow,"사업단명",sBonbuNm);
	objDs.setColumn(nRow,"본부",sJisaCd);
	objDs.setColumn(nRow,"본부명",sJisaNm);
	objDs.setColumn(nRow,"지점",sJijumCd);
	objDs.setColumn(nRow,"지점명",sJijumNm);
	objDs.setColumn(nRow,"센터",sTeamCd);
	objDs.setColumn(nRow,"센터명",sTeamNm);
	
	objDs.setColumn(nRow,"보험사구분",sInsureCD);
	objDs.setColumn(nRow,"보험사코드",ds_insureCode.getColumn(ds_insureCode.rowposition,"CD_CODE"));
	objDs.setColumn(nRow,"보험사명",ds_insureCode.getColumn(ds_insureCode.rowposition,"NM_CODE"));
	
	objDs.setColumn(nRow,"시작일자",fv_today.substr(0,6)+"01");
	objDs.setColumn(nRow,"종료일자","99991231");
	objDs.setColumn(nRow, "지급구분","원수환산");
	
	objDs.setColumn(nRow,"환수율1",0);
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
	objDs.setColumn(nRow,"환수율25",0);
	objDs.setColumn(nRow,"승환율",0);
}                       

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{	
	if(fv_dsObj.getRowType(fv_dsObj.rowposition) == 2) { //2: insert
		if(comSys.showMsg("저장하지 않은 행입니다. 삭제하시겠습니까?","Q")){
			fv_dsObj.enableevent = false;
			fv_dsObj.deleteRow(fv_dsObj.rowposition);
			fv_dsObj.enableevent = true;
			
			return;
		}	
	} else {
		fv_dsObj.enableevent = false;
		fv_dsObj.deleteRow(fv_dsObj.rowposition);
		fv_dsObj.enableevent = true;
	}
	
	
	fn_delete();
}

// 보험사 Grid 클릭
function fn_InsuCdOnClick(obj:Dataset, nTabIdx) {
	obj.clearData();
	fn_DataSelect(obj, nTabIdx);
	
}

/**
 * 규정타입적용 값에 따른 데이터 및 컴퍼넌트 설정, [유지규정,환수규정]
 * @param obj {CheckBox Object} 규정타입적용 체크박스
*/
function fn_setR_TypeControl(obj:CheckBox){
	var bonbuCd = fv_dsObj.getColumn(fv_dsObj.rowposition,"사업단");
    if(obj.value == "Y"){
        switch(obj.name){
            case "chk_rTypeKeep" : // 유지규정 - 유지규정타입
//                 ds_maintainRule.setColumn(ds_maintainRule.rowposition,"본부","");
//                 ds_maintainRule.setColumn(ds_maintainRule.rowposition,"본부명","");
//                 ds_maintainRule.setColumn(ds_maintainRule.rowposition,"지점","");
//                 ds_maintainRule.setColumn(ds_maintainRule.rowposition,"지점명","");
//                 ds_maintainRule.setColumn(ds_maintainRule.rowposition,"센터","");
//                 ds_maintainRule.setColumn(ds_maintainRule.rowposition,"센터명","");
                Tab00.tpg_maintainRule.div_input.cbo_returnGbn.enable = true;
                ds_IS500.filter("STR_RELATION1=='"+bonbuCd+"'"); //규정타입 필터
                break;
            case "chk_rTypeReturn" : // 환수규정 - 환수규정타입
//                 ds_returnRule.setColumn(ds_returnRule.rowposition,"본부","");
//                 ds_returnRule.setColumn(ds_returnRule.rowposition,"본부명","");
//                 ds_returnRule.setColumn(ds_returnRule.rowposition,"지점","");
//                 ds_returnRule.setColumn(ds_returnRule.rowposition,"지점명","");
                Tab00.tpg_returnRule.div_input.cbo_returnGbn.enable = true;
                ds_IS501.filter("STR_RELATION1=='"+bonbuCd+"'"); //규정타입 필터
                break;
            default :
                break;
        } // End of switch
	}else{
        switch(obj.name){
            case "chk_rTypeKeep" : // 유지규정 - 유지규정타입
                Tab00.tpg_maintainRule.div_input.cbo_returnGbn.enable = false;
                ds_IS500.filter("");
                break;
            case "chk_rTypeReturn" : // 환수규정 - 환수규정타입
                Tab00.tpg_returnRule.div_input.cbo_returnGbn.enable = false;
                ds_IS501.filter("");
                break;
            default :
                break;
        } // End of switch
	} // End of if-else
}


/**
 * 현재규정 복사 팝업
 */
function fn_openEmpPop() {
	var oArgs = {
		 pv_sSEQ	   : comSys.transNullToEmpty(ds_maintainRule.getColumn(ds_maintainRule.rowposition,"SEQ"))
		,pv_sBonbuCode : comSys.transNullToEmpty(ds_maintainRule.getColumn(ds_maintainRule.rowposition, "사업단"))
		,pv_sBonbuName : comSys.transNullToEmpty(ds_maintainRule.getColumn(ds_maintainRule.rowposition, "사업단명"))
		,pv_sJisaCode  : comSys.transNullToEmpty(ds_maintainRule.getColumn(ds_maintainRule.rowposition, "본부"))
		,pv_sJisaName  : comSys.transNullToEmpty(ds_maintainRule.getColumn(ds_maintainRule.rowposition, "본부명"))
		,pv_sJijumCode : comSys.transNullToEmpty(ds_maintainRule.getColumn(ds_maintainRule.rowposition, "지점"))
		,pv_sJijumName : comSys.transNullToEmpty(ds_maintainRule.getColumn(ds_maintainRule.rowposition, "지점명"))
		,pv_sTeamCode  : comSys.transNullToEmpty(ds_maintainRule.getColumn(ds_maintainRule.rowposition, "센터"))
		,pv_sTeamName  : comSys.transNullToEmpty(ds_maintainRule.getColumn(ds_maintainRule.rowposition, "센터명"))
		,pv_sSawonCode : comSys.transNullToEmpty(ds_maintainRule.getColumn(ds_maintainRule.rowposition, "사원코드"))
		,pv_sSawonName : comSys.transNullToEmpty(ds_maintainRule.getColumn(ds_maintainRule.rowposition, "사원명"))
		,pv_insureCD : comSys.transNullToEmpty(ds_insureCode.getColumn(ds_insureCode.rowposition, "CD_CODE"))
	}; 
	
	return comSys.openPopup("Pay::PayRuleReg_popup_FF.xfdl", "PayRuleReg_popup_FF", oArgs);
}




// 저장 전 확인사항
function fn_DataChk() {
	if(comSys.transNullToEmpty(fv_dsObj.getColumn(fv_dsObj.rowposition,"사업단")) == "") {
		comSys.showMsg("규정 등록 영업조직을 선택하세요.", "I");
		return false; 
	}
	
	switch(fv_tpgId.name){
		case "tpg_jjRateRule": //조정율등록
			if(Tab00.tpg_jjRateRule.div_input.msk_fcFirstRate.value == "0") {
				comSys.showMsg("1차년도 조정율 입력값이 0 입니다.", "I");
				return false;     
			}
			
			if(comSys.transNullToEmpty(Tab00.tpg_jjRateRule.div_input.cbo_maintainPaidGbn.value) == "") {
				comSys.showMsg("조정기준 항목을 선택하세요.", "I");
				return false;     
			}
			break;
		case "tpg_maintainRule": //초회/유지수수료
			if(Tab00.tpg_maintainRule.div_input.cbo_maintainPaidGbn.value == "") {
				comSys.showMsg("지급 기준을 선택하세요.", "I");
				return false;
			}
			/*
			if(Tab00.tpg_maintainRule.div_input.msk_fcFirstRate.value == "0") {
				comSys.showMsg("초회 지급수수료율 입력값이 0 입니다.", "I");
				return false;
			}
			*/
			break;
		case "tpg_MngRule": //관리자규정
			if(comSys.transNullToEmpty(Tab00.tpg_MngRule.div_input.msk_fcFirstRate.value) == "") {
				comSys.showMsg("관리자 수수료 지급율 입력값이 0 입니다.","I");
				return false;     
			}
			break;
		case "tpg_returnRule": //환수규정
			break;
	}	
	return true;
}


// 조직 트리 설정
function fn_setOrgTree() {
	var RowPos		= ds_tree.rowposition;
	var bonbuCode	= comSys.transNullToEmpty(ds_tree.getColumn(RowPos, "사업단"));
	
	var bonbuName = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.findRowExpr("점포코드 == '"+bonbuCode+"' && comSys.transNullToEmpty(사원코드) == ''"), "점포명")); // 사업단명

	if(bonbuCode == "") return;
	
	var sJisaCd	= comSys.transNullToEmpty(ds_tree.getColumn(RowPos, "본부"));
	var sJijumCd	= comSys.transNullToEmpty(ds_tree.getColumn(RowPos, "지점"));
	var sTeamCd	= comSys.transNullToEmpty(ds_tree.getColumn(RowPos, "센터"));
	
	var jisaName = "";
	var jijumName = "";
	var teamName = "";
	
	if(sJisaCd != "") {
		jisaName = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.findRowExpr("점포코드 == '"+sJisaCd+"' && comSys.transNullToEmpty(사원코드) == ''"), "점포명")); 
	}
	
	if(sJijumCd != ""){
		jijumName = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.findRowExpr("점포코드 == '"+sJijumCd+"' && comSys.transNullToEmpty(사원코드) == ''"), "점포명")); 
	}
	
	if(sTeamCd != ""){
		teamName = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.findRowExpr("점포코드 == '"+sTeamCd+"' && comSys.transNullToEmpty(사원코드) == ''"), "점포명")); 
	}
	
	var strOrgName	= "";
	
	if(bonbuName != "") {
		strOrgName	= bonbuName;
		
		if(jisaName != "") {
			strOrgName	= strOrgName + ">" + jisaName;
		}
		
		if(jijumName != "") {
			strOrgName	= strOrgName + ">" + jijumName;
		}
		
		if(teamName != "") {
			strOrgName	= strOrgName + ">" + teamName;
		}
	}
	
	orgName.value	= strOrgName;
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
//트리 클릭시
 function grd_tree_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var RowPos = ds_tree.rowposition;
	
	if(e.clickitem != "treebutton")
    { 	//사업단,본부,지점,센터,팀
   
		var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"사업단")); 
		var dept1 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"본부"));
		var dept2 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"지점")); 
		var dept3 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"센터")); 
		var noEmp = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"사원코드")); //사원코드
	
		ds_input.clearData();
		ds_input.addRow();
		ds_input.setColumn(0,"사업단코드",dept0);
		ds_input.setColumn(0,"본부코드",dept1);
		ds_input.setColumn(0,"지점코드",dept2);
		ds_input.setColumn(0,"센터코드"  ,dept3);
		ds_input.setColumn(0,"사원코드",noEmp);
		
		// 관리자규정, 성과수수료 조직별 조회
		switch(fv_tpgId.name) {
			case "tpg_jjRateRule": // 조정율등록 - 조회
				fn_DataSelect(fv_dsObj, Tab00.tabindex);
				break;
			case "tpg_maintainRule" : // 초회/유지수수료 - 조회
				fn_DataSelect(fv_dsObj, Tab00.tabindex);
				break;
			case "tpg_MngRule" : // 관리자규정 - 조회
				fn_DataSelect(fv_dsObj, Tab00.tabindex);
				break;
			case "tpg_returnRule" : // 환수규정 - 조회
				fn_DataSelect(fv_dsObj, Tab00.tabindex);
				break;
			default :
				break;
		}
	}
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
* 탭 이동시
**/
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	fv_tpgId = obj.components[e.postindex];
	
	switch(fv_tpgId.name){
		case "tpg_jjRateRule":
			fv_workGbn = "조정율"; // 기존값: "환산"
			fv_dsObj = ds_jjRateRule;
			Tab00.tpg_jjRateRule.Div00.Radio00.index = fv_InsureGbnIdx;
			fn_DataSelect(fv_dsObj,obj.tabindex);
		break;
		case "tpg_maintainRule":
			fv_workGbn = "초회/유지수수료"; // 기존값: "유지"
			fv_dsObj 	= ds_maintainRule;
			Tab00.tpg_maintainRule.Div00.Radio00.index = fv_InsureGbnIdx;
			fn_DataSelect(fv_dsObj,obj.tabindex);
		break;
		case "tpg_MngRule":
			fv_workGbn = "관리자";
			fv_dsObj 	= ds_MngRule;
			Tab00.tpg_MngRule.Div00.Radio00.index = fv_InsureGbnIdx;
			fn_DataSelect(fv_dsObj,obj.tabindex);
		break;
		case "tpg_returnRule":
			fv_workGbn = "환수";
			fv_dsObj 	= ds_returnRule;
			Tab00.tpg_returnRule.Div00.Radio00.index = fv_InsureGbnIdx;
			fn_DataSelect(fv_dsObj,obj.tabindex);
		break;
	}
}


// 보험사 구분 선택
function Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fv_InsureGbnIdx = obj.index;
	var objVal = obj.value;
	var filterVal;
	
	if(objVal == "생보"){
		objVal = 'L';
	} else if (objVal == "손보"){
		objVal = 'N';
	}
	
	if(objVal <> "") {
		filterVal = "STR_RELATION2 == '"+obj.value + "'";
	} else {
		filterVal = "";
	}
	
	ds_insureCode.filter(filterVal);
}


//상품보종선택시 div 적용여부 바꾸기 
function fn_BojongChange()
{
	var gbn = ds_maintainRule.getColumn(ds_maintainRule.rowposition,"상품구분");
	
	if (gbn == "자동차"){
		Tab00.tpg_maintainRule.div_input.Div00.visible = false;
		Tab00.tpg_maintainRule.div_input.Div01.visible = true;
		
		Tab00.tpg_maintainRule.div_input.Div01.position2 ="absolute l:0 r:0 t:141 b:4"; 
	} else {
		Tab00.tpg_maintainRule.div_input.Div00.visible = true;
		Tab00.tpg_maintainRule.div_input.Div01.visible = false;
		
		Tab00.tpg_maintainRule.div_input.Div00.position2 ="absolute l:0 r:0 t:141 b:4"; 
	}
}

// // 초회/유지수수료 - 규정타입 Filter
function ds_maintainRule_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	fn_BojongChange();
}

function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{	
	var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"사업단"));
	
	if(dept0 == ""){
		comSys.showMsg("조직을 선택해 주세요","I");
		return;
	}
	
	fn_InsuCdOnClick(fv_dsObj, Tab00.tabindex);
}

// 지급율 일괄적용
function Tab00_tpg_maintainRule_div_input_btn_goodsPop_onclick(obj:Button,  e:ClickEventInfo)
{
	var rate2dalls = comSys.transNullToEmpty(Tab00.tpg_maintainRule.div_input.Div00.Edit03.value); // 적용시작회차
	var rate2dalle = comSys.transNullToEmpty(Tab00.tpg_maintainRule.div_input.Div00.Edit04.value); // 적용종료회차
	var rate2dallp = comSys.transNullToEmpty(Tab00.tpg_maintainRule.div_input.Div00.Edit05.value); // 적용지급율
	
	if(ds_maintainRule.rowposition == -1){
        comSys.showMsg("입력할 규정을 생성해주세요.","I");
        return;
	}
	
	if(rate2dalls < 1 || rate2dalls > 60 || rate2dalle < 1 || rate2dalle > 60){
        comSys.showMsg("적용회차는 1~60까지 입력가능합니다.","I");
        return;
	}
	
	if(rate2dalls > rate2dalle){
        comSys.showMsg("회차입력이 잘못되었습니다. [시작회차 <= 종료회차]","I");
        return;
	}
	
	if(rate2dallp == ""){
        rate2dallp = null;
	}
	
	//  지급규정 설정
	for(var i = rate2dalls; i <= rate2dalle; i++){
        var colName = null;
        
        if(i < 10){
            colName = "지급율0"+i;
        }else{
            colName = "지급율"+i;
        }
        
        ds_maintainRule.setColumn(ds_maintainRule.rowposition,colName,rate2dallp);
	}
}

// 규정타입적용 체크박스 클릭 시, [유지규정,환수규정]
function fn_rType_onclick(obj:CheckBox,  e:ClickEventInfo)
{
	fn_setR_TypeControl(obj);
}
// 규정타입적용 체크박스 값 변경 시, [유지규정,환수규정]
function fn_rType_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	fn_setR_TypeControl(obj);
}


// 규정복사 팝업창 오픈
function Tab00_tpg_maintainRule_btn_goodsPop_onclick(obj:Button,  e:ClickEventInfo)
{	
	if(comSys.transNullToEmpty(ds_maintainRule.getColumn(ds_maintainRule.rowposition,"SEQ")) == "") {
		comSys.showMsg("복사할 규정을 먼저 저장해주세요.","I");
		return false;
	}
	
	// Tab00.tpg_maintainRule.Radio00.value == "Y" (현재규정) 또는 "N" (전체)
	fn_openEmpPop();
			
}

// 폐쇄 해촉자 포함 -> P_조직사원트리  '0000000855','T' T=퇴직자여부 포함
function Div00_CheckBox00_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	fn_treeSearch("init");
}

// 엑셀 다운로드 지급율
function Tab00_tpg_maintainRule_div_input_btn_exDown2_onclick(obj:Button,  e:ClickEventInfo)
{

	if(!comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) return;
	
	comSys.exportExcel2(exGrid01, "", "초회유지수수료지급율",false);
	
	   
//  	// exGrid01
//  	if(comSys.showMsg("엑셀 다운로드 작업을 진행하시겠습니까?", "Q")){
//  		// comSys.ExportMultSheet("초회유지수수료[지급율]", "exGrid01::Sheet1::TITLE1");
// 		comSys.exportExcel2(exGrid01, "", "초회유지수수료[지급율]", false);
// 		comSys.exportExcel2(exGrid01, "", "초회유지수수료[지급율]", false);
// 	}
}
