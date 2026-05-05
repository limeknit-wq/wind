/********************************************************************************
 * Name			: AffiliateCompanyFire.xfdl
 * Title		: 보험사해촉신청서
 * Desc			: 
 * 작성자		: 김정기
 * 작성일		: 2019-11-21
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode  = '0000000000'; // 회사전체..코드

//==== 행 추가 수정시 제어하기 위한 변수
var bMainUpdate = false; 
var bDetailUpdate = false;

var gv_IsGridCheckAll = 0; // 그리드 전체 체크

// 날짜 변수 설정
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;

// 계약데이터엑셀 내리기 flag
var contFlag = "F";

// 로그인 사원정보 가져오기
var fv_CD_DEPT 		= comSys.getUserInfo('지점');
var fv_NM_DEPT 		= comSys.getUserInfo('지점명');
var fv_NO_EMP     	= gv_userId;				// comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME 	= gv_userName;				// comSys.getUserInfo("NM_KORNAME");
var fv_CD_AUTHORITY = comSys.getUserInfo("직책코드");
var fv_NM_JOBRES 	= comSys.getUserInfo("직책");
var fv_OrgAuthCode	= comSys.getUserInfo('조직권한코드');
//FPS설정
var gv_fspGroup = "10.metlife/"
var gv_fspName = "insaorg:AffiliateCompanyFire"
var FV_DOCU_ROOT = application.services["DocuFileService"].url; //첨부파일경로
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);

	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal_btn.setData([thisMonthFirstDate, today]);
	
	//공통코드 설정
	var param = [
			 {code:"IS01"	, dsName:"ds_IS01"	, selecttype:"A", targetObj:div_search.Combo00} //원수사
			,{code:"HU261"	, dsName:"ds_HU261"	, selecttype:"A", targetObj:div_search.Combo03} //사업단처리상태
			,{code:"HU262"	, dsName:"ds_HU262"	, selecttype:"A", targetObj:div_search.Combo04} //본사처리상테
			,{code:"HU261"	, dsName:"ds_HU261"	, selecttype:"S", targetObj:Combo00} //사업단처리상태
			,{code:"HU262"	, dsName:"ds_HU262"	, selecttype:"S", targetObj:Combo01} //본사처리상테
	        ,{code:"IS01" 	, dsName:"ds_IS01_2"	 			, targetObj:exGrid00,bindcolumn:"보험사코드",edit:false} 
			,{code:"HU201" 	, dsName:"ds_HU201_2"	 			, targetObj:exGrid00,bindcolumn:"사원구분",edit:false}
	        ,{code:"IS01" 	, dsName:"ds_IS01_2"	 			, targetObj:exGrid00,bindcolumn:"해촉대상보험사코드",edit:false}
	        ,{code:"HU261"	, dsName:"ds_HU261_2"				, targetObj:exGrid00,bindcolumn:"사업단_처리상태", edit:false}
 	        ,{code:"HU262"	, dsName:"ds_HU262_2"				, targetObj:exGrid00,bindcolumn:"본사_처리상태", edit:false}
 	        
	        ,{code:"IS01" 	, dsName:"ds_IS01_2"	 			, targetObj:exGrid03,bindcolumn:"보험사코드",edit:false} 
			,{code:"HU201" 	, dsName:"ds_HU201_2"	 			, targetObj:exGrid03,bindcolumn:"사원구분",edit:false}
	        ,{code:"IS01" 	, dsName:"ds_IS01_2"	 			, targetObj:exGrid03,bindcolumn:"해촉대상보험사코드",edit:false}
	        ,{code:"HU261"	, dsName:"ds_HU261_2"				, targetObj:exGrid03,bindcolumn:"사업단_처리상태", edit:false}
 	        ,{code:"HU262"	, dsName:"ds_HU262_2"				, targetObj:exGrid03,bindcolumn:"본사_처리상태", edit:false}
 	        
 	        
 	        ,{code:"IS01" 	, dsName:"ds_IS01_2"	 			, targetObj:exGrid01,bindcolumn:"보험사코드",edit:false} 
			,{code:"HU201" 	, dsName:"ds_HU201_2"	 			, targetObj:exGrid01,bindcolumn:"사원구분",edit:false}
	        ,{code:"IS01" 	, dsName:"ds_IS01_2"	 			, targetObj:exGrid01,bindcolumn:"해촉대상보험사코드",edit:false}
	        ,{code:"HU261"	, dsName:"ds_HU261_2"				, targetObj:exGrid01,bindcolumn:"사업단_처리상태", edit:false}
 	        ,{code:"HU262"	, dsName:"ds_HU262_2"				, targetObj:exGrid01,bindcolumn:"본사_처리상태", edit:false}
 	        ,{code:"IS139"	, dsName:"ds_IS139_2"				, targetObj:exGrid02,bindcolumn:"계약상태", edit:false}
 	        
 	        ,{code:"IS01" 	, dsName:"ds_IS01_2"	 			, targetObj:exGrid00,bindcolumn:"협회등록보험사",edit:false} 
 	        ,{code:"HU203"	, dsName:"ds_HU203_2"				, targetObj:exGrid00,bindcolumn:"협회등록자격", edit:false}
 	        ,{code:"IS01" 	, dsName:"ds_IS01_2"	 			, targetObj:exGrid03,bindcolumn:"협회등록보험사",edit:false} 
 	        ,{code:"HU203"	, dsName:"ds_HU203_2"				, targetObj:exGrid03,bindcolumn:"협회등록자격", edit:false}
 	        
 	        
 	        ,{code:"IS01" 	, dsName:"ds_IS01_2"	 			, targetObj:exGrid01,bindcolumn:"협회등록보험사",edit:false} 
 	        ,{code:"HU203"	, dsName:"ds_HU203_2"				, targetObj:exGrid01,bindcolumn:"협회등록자격", edit:false}
 	        
		];
		 
	//공통코드 가져오기
	gfn_comCode(param);
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	//그리드 버튼 또는 기능 SetCellProperty 설정
	fn_gridSetCellProperty("F", "Body" , 12, "edittype"	 ,	"",	"text"		,"none");		//설계사코드
//	fn_gridSetCellProperty("F", "Body" , 18, "edittype"	 ,	"",	"date"		,"none");		//위촉일자
	//fn_gridSetCellProperty("F", "Body" , 19, "edittype"	 ,	"",	"date"		,"none");		//해촉일자
	//fn_gridSetCellProperty("F", "Body" , 20, "edittype"	 ,	"",	"combo"		,"none");		//변액자격
	fn_gridSetCellProperty("F", "Body" , 14, "edittype"	 ,	"",	"text"		,"none");		//계약건수
	fn_gridSetCellProperty("F", "Body" , 15, "edittype"	 ,	"",	"combo"		,"none");		//전권이관여부
	
 	fn_gridSetCellProperty2();
 	
 	// 상위권한자만 사원검색 허용
	if(parseInt(fv_OrgAuthCode) < 99){
        div_search.btn_FPsc.enable = true;
        div_search.btn_reset.enable = true;
        div_search.edt_SawonNm.enable = true;
        
	} else {
        div_search.btn_FPsc.enable = false;
        div_search.btn_reset.enable = false;
        div_search.edt_SawonNm.enable = false;
	}
 	
//  	btn_03.enable = false;
// 	btn_04.enable = false;
		
	//그리드 0번 체크박스 공백 설정
	exGrid00.setCellProperty( "Head", 0, "text", "expr:0");
	
	// 밸리데이션 설정
	exGrid00.valid = "해촉대상사원명|required^해촉대상보험사코드|required";
	
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	gds_comCode.filter("CL_CODE == 'HU261' || CL_CODE == 'HU262'");
	ds_handl_search.copyData(gds_comCode, true); //조회용
	ds_handl_change.copyData(gds_comCode, true); //상태변경용
	gds_comCode.filter("");
	
	if (gv_orgAuthCode == "00") { //조직권한코드 : 00 : 전체
		ds_handl_search.filter("");
		ds_handl_change.filter("");
		ds_handl_search.insertRow(0);
		ds_handl_search.setColumn(0, "NM_CODE", "- 전체 -");
	} else {
		//ds_handl_search.filter("STR_RELATION1 == '01'");
		ds_handl_change.filter("STR_RELATION1 == '01'");
		ds_handl_search.insertRow(0);
		ds_handl_search.setColumn(0, "NM_CODE", "- 전체 -");
	}
	
	cbo_procState2.index = 0;
	Combo00.index = 0;
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 *  조회 
 */ 
function fn_search()
{ 
	var comboValue	= comSys.transNullToEmpty(cbo_procState2.text);
	var findRow		= comSys.transNullToEmpty(ds_handl_search.findRow("NM_CODE", comboValue));
	var handlGbn	= comSys.transNullToEmpty(ds_handl_search.getColumn(findRow, "CL_CODE"));
	var handlValue	= comSys.transNullToEmpty(ds_handl_search.getColumn(findRow, "CD_CODE"));
	
	fn_getList(handlGbn, handlValue);
}

/**
 *  처리상태 조회 
 */ 
function fn_getList(handlGbn, handlValue)
{
	exGrid00.clear();
	ds_input.clearData();
	Combo00.index = 0; //사업단 상태초기화
	Combo01.index = 0; //본사 상태초기화

	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var nRow			= ds_input.addRow();
	var YYMMDDGbn		= comSys.transNullToEmpty(div_search.Combo01.value); //일자구분
	var nSDate			= div_search.cp_periodCal_btn.getData()[0]; //시작일자
	var nEDate			= div_search.cp_periodCal_btn.getData()[1]; //종료일자
	var boheomsaCD		= comSys.transNullToEmpty(div_search.Combo00.value); //보험사코드
	var registrationGbn = comSys.transNullToEmpty(div_search.Combo02.value); //등록구분
	var sawonCD			= comSys.transNullToEmpty(div_search.edt_SawonCd.value); //사원코드
// 	var businessState	= comSys.transNullToEmpty(div_search.Combo03.value); //사업단처리상태
// 	var bonsaState		= comSys.transNullToEmpty(div_search.Combo04.value); //본사처리상태
 	var bonsaState		= comSys.transNullToEmpty(div_search.CheckBox00.value); //본사미처리건 조회
	
	ds_input.setColumn(nRow, "점포코드"			, sCd_Dept);
	ds_input.setColumn(nRow, "일자구분"			, YYMMDDGbn);
	ds_input.setColumn(nRow, "조회시작일자"		, nSDate);
	ds_input.setColumn(nRow, "조회종료일자"		, nEDate);
	ds_input.setColumn(nRow, "보험사코드"		, boheomsaCD);
	ds_input.setColumn(nRow, "등록구분"			, registrationGbn);
	ds_input.setColumn(nRow, "사원코드"			, sawonCD);
// 	ds_input.setColumn(nRow, "사업단처리상태"	, businessState);
 	ds_input.setColumn(nRow, "본사처리상태"		, bonsaState);

	fsp_clear();
	fsp_addSearch(gv_fspGroup+gv_fspName+"_s2", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,"신청상태구분="+handlGbn+" 신청상태="+handlValue// args 
		,"fn_afterSearch"
		,true
	);

}

/**
 *  선택한 해촉사원 계약조회 
 */ 
function fn_contractSearch(boheomsaCD, result)
{ 
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	fsp_clear();
	fsp_addSearch(gv_fspGroup+gv_fspName+"_contract_s2", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_excel2=ds_output"	// outDs
		,"점포코드="+sCd_Dept+" 보험사코드="+boheomsaCD+" 사원코드="+result
		,"fn_afterSearch2"
		,true   //isErrorNotCall
		,false  //isNotShow
		,true  //isSync
		,""  //서비스요청 ID
	);
}

/**
 *  저장
 */
function fn_save(obj:Button,  e:ClickEventInfo) {
	
	// 저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010", "I");
		return;
	}

	var fRow = ds_list.findRowExpr("본사_처리상태 == '02' && 해촉예정일 == ''");

	if(fRow > -1){
		comSys.showMsg("본사승인건 중에 해촉예정일이 입력 되지않은건이 존재합니다. 확인해주세요", "E");
		return;
	}
	
	
	var sGbn		= "";
	for(var i = 0; i < ds_list.rowcount; i++){
	
		sGbn		= ds_list.getColumn(i,"등록구분");
		if(sGbn == "02" && ds_list.getRowType(i) == Dataset.ROWTYPE_INSERT){
			comSys.showMsg("수금 건은 별도 확인이 필요합니다.", "I");
			break;
		}
	}
	 
	
    // 밸리데이션 체크
	if(!comValid.isValid(exGrid00)) return;
   
    // 저장하시겠습니까 질의
    if(comSys.showMsg("C0001", "Q")) {
		fsp_clear();
		fsp_addSave(
			gv_fspGroup+gv_fspName+"_i2"	// insert
			, gv_fspGroup+gv_fspName+"_u2"	// update
			, gv_fspGroup+gv_fspName+"_d2"	// delete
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

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg,TrId) 
{
	contFlag = "T";
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);

}

/**
 * 조회 콜백
 */
function fn_afterSearch2(ErrorCode, ErrorMsg) 
{
	// 로딩 커서 실행
	
	this.setWaitCursor(true, true);
	
	if(fv_NO_EMP == 'M000030'){
		comSys.exportExcel2(exGrid01, "", "보험사해촉신청", false);
		comSys.exportExcel2(exGrid02, "", "수금이관계약목록", false);
	}else{
		comSys.ExportMultSheet("보험사해촉신청"	, "exGrid01::해촉대상자::TITLE1,exGrid02::수금이관계약목록::TITLE2"); //Sheet1 여러개일 때
	}
	// 로딩 커서 종료
	this.setWaitCursor(false, true);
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
		fn_search("","");
	}
}

// /**
//  * 조회 콜백
//  */
// function fn_afterboheomsa_change(ErrorCode, ErrorMsg) 
// {
// 	var cRow				= ds_list.rowposition;
// 	var cRow_oheomsa		= ds_boheomsaChange.rowposition;
// 	var sawonCD				= ds_boheomsaChange.getColumn(cRow_oheomsa, "사원코드");
// 	var boheomsaCD			= ds_boheomsaChange.getColumn(cRow_oheomsa, "보험사코드");
// 	var userCD				= ds_boheomsaChange.getColumn(cRow_oheomsa, "사용인코드");
// 	var wichogDate			= ds_boheomsaChange.getColumn(cRow_oheomsa, "위촉일자");
// 	var haechogDate			= ds_boheomsaChange.getColumn(cRow_oheomsa, "해촉일자");
// 	var fluidYN				= ds_boheomsaChange.getColumn(cRow_oheomsa, "변액자격");
// 	var associationBoheomsa = ds_boheomsaChange.getColumn(cRow_oheomsa, "협회등록보험사");
// 	var associationYN		= ds_boheomsaChange.getColumn(cRow_oheomsa, "협회등록자격");
// 	var contCut				= ds_boheomsaChange.getColumn(cRow_oheomsa, "계약건수");
// 	
// 	ds_list.setColumn(cRow, "협회등록보험사"				, associationBoheomsa);
// 	ds_list.setColumn(cRow, "협회등록자격"					, associationYN);
// 	ds_list.setColumn(cRow, "해촉대상설계사코드"			, userCD);
// 	ds_list.setColumn(cRow, "설계사코드위촉일자"			, wichogDate);
// 	ds_list.setColumn(cRow, "설계사코드해촉일자"			, haechogDate);
// 	ds_list.setColumn(cRow, "변액자격"						, fluidYN);
// 	ds_list.setColumn(cRow, "보험사수금이관대상자_계약건수"	, contCut);
// }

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
		
    } else if(nActType == "G1") {
		
		var oArgs = {
			pv_InsuranceCD:nDataset.getColumn(nRow, "해촉대상보험사코드")
		};
		
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
		
		if(!Base.isEmpty(rtn)) {
			
			nDataset.setColumn(nRow, "사업단명"			, rtn[46]);
			nDataset.setColumn(nRow, "본부명"			, rtn[6]);
			nDataset.setColumn(nRow, "지점명"			, rtn[10]);
			nDataset.setColumn(nRow, "해촉대상사원코드"	, rtn[0]);
			nDataset.setColumn(nRow, "해촉대상사원명"	, rtn[1]);
			nDataset.setColumn(nRow, "사원구분"			, rtn[40]);
			nDataset.setColumn(nRow, "직급명"			, rtn[4]);
			nDataset.setColumn(nRow, "주민번호"			, rtn[18]);
			nDataset.setColumn(nRow, "최종퇴사일"		, rtn[20]);
			
			nDataset.setColumn(nRow, "협회등록보험사"	, rtn[50]);
			nDataset.setColumn(nRow, "협회등록자격"		, rtn[52]);
			nDataset.setColumn(nRow, "변액자격"			, rtn[60]);
		}
		
    } else if(nActType == "G2") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
		
		if(!Base.isEmpty(rtn)) {
			
			nDataset.setColumn(nRow, "사업단명"			, rtn[46]);
			nDataset.setColumn(nRow, "본부명"			, rtn[6]);
			nDataset.setColumn(nRow, "지점명"			, rtn[10]);
			nDataset.setColumn(nRow, "해촉대상사원코드"	, rtn[0]);
			nDataset.setColumn(nRow, "해촉대상사원명"	, rtn[1]);
			nDataset.setColumn(nRow, "사원구분"			, rtn[40]);
			nDataset.setColumn(nRow, "직급명"			, rtn[4]);
			nDataset.setColumn(nRow, "주민번호"			, rtn[18]);
			nDataset.setColumn(nRow, "최종퇴사일"		, rtn[20]);
		}
		
    } else {
		div_search.edt_SawonCd.value = "";
		div_search.edt_SawonNm.value = "";
    }
}

// 사원사용인코드조회 팝업
function fn_schBoheomsaCd(nDataset:Dataset, boheomsaCd, workGbn) {

	var oArgs = {
		pv_boheomsaCd:boheomsaCd
	};
	
	var rtn		= comSys.openPopup("Insaorg::SawonList_p03.xfdl", "SawonList_p03", oArgs);
	
// 	trace("수금이관자 변액자격 == "+rtn[60]);
// 	trace("해촉대상자 변액자격 == "+nDataset.getColumn(nDataset.rowposition, "변액자격"));
	
// 	if (workGbn == "수금이관자" && rtn[60] == "N" && rtn[60] != nDataset.getColumn(nDataset.rowposition, "변액자격")) {
// 		comSys.showMsg("퇴사사원에 변액자격과  생보수금인 변액자격이 다릅니다.\n\n다시입력해주세요.","E");
// 		return;
// 	}
 	if (workGbn == "수금이관자" && rtn[60] == "N" && rtn[60] != nDataset.getColumn(nDataset.rowposition, "변액자격")) {
 		comSys.showMsg("변경전 후 수금인의 변액자격이 상이합니다.\n\n업무에 참고해주세요.","E");
 	}

	if(!Base.isEmpty(rtn)) {
		var nRow = nDataset.rowposition;
		switch(workGbn){
			case "해촉사원":
				nDataset.setColumn(nRow, "사업단명"			, rtn[46]);
				nDataset.setColumn(nRow, "본부명"			, rtn[6]);
				nDataset.setColumn(nRow, "지점명"			, rtn[10]);
				nDataset.setColumn(nRow, "해촉대상사원코드"	, rtn[0]);
				nDataset.setColumn(nRow, "해촉대상사원명"	, rtn[1]);
				nDataset.setColumn(nRow, "사원구분"			, rtn[40]);
				nDataset.setColumn(nRow, "직급명"			, rtn[4]);
				nDataset.setColumn(nRow, "주민번호"			, rtn[18]);
				nDataset.setColumn(nRow, "최종퇴사일"		, rtn[20]);
				
				nDataset.setColumn(nRow, "협회등록보험사"	, rtn[50]);
				nDataset.setColumn(nRow, "협회등록자격"		, rtn[52]);
				nDataset.setColumn(nRow, "변액자격"			, rtn[60]);
				nDataset.setColumn(nRow, "해촉대상사용인코드", 	rtn[38]);
				break;
			case "수금이관자":
				nDataset.setColumn(nRow, "보험사수금이관대상자_사원코드",		rtn[0]);
				nDataset.setColumn(nRow, "보험사수금이관대상자_사원명", 		rtn[1]);
				nDataset.setColumn(nRow, "보험사수금이관대상자_사용인코드", 	rtn[38]);
				nDataset.setColumn(nRow, "보험사수금이관대상자_변액자격", 		rtn[60]);
				break;
		}
	}
}

/**
 * 그리드 setCellProperty 설정
 * @uniqueness	{string} 특이사항
 * @strBand 	{string} 설정하고자 하는 셀의 영역입니다.'Head'/'Body'/'Summ'('Summary')를 지정합니다.
 * @nCellIdx	{number} 설정하고자 하는 셀의 인덱스입니다.
 * @strPropID	{string} 설정하고자 하는 셀의 속성명입니다.
 * @varValue	{string} 설정할 속성값입니다.
 * @type		{string} none OR normal
 * @component	{string} button,combo 등등....
 */
//
function fn_gridSetCellProperty(uniqueness,strBand,nCellIdx,strPropID,varValue,type,component){

	if (uniqueness == "F") {
		exGrid00.setCellProperty( strBand
								  , nCellIdx
								  , strPropID
								  , "expr:"
								   +"(comSys.transNullToEmpty(사업단_처리상태) == '01')"
								   +"&&"
								   +"(comSys.transNullToEmpty(등록구분) == '02')"
								   +"? '"+type+"' : '"+component+"'");
	} else {
		exGrid00.setCellProperty( strBand
								  , nCellIdx
								  , strPropID
								  , "expr:"
								   +"(comSys.transNullToEmpty(사업단_처리상태) == '01')"
								   +"&&"
								   +"(comSys.transNullToEmpty(등록구분) == '02')"
								   +"? '"+component+"' : ''");
	}
}

//그리드 setCellProperty 설정 특이케이스
function fn_gridSetCellProperty2(){
	
	/******해촉사원코드 사원찾기 버튼 시작******///(특이케이스라 따로 뺴놈)
	exGrid00.setCellProperty( "Body"
							  , 8
							  , "displaytype"
							  , "expr:"
							   +"(comSys.transNullToEmpty(사업단_처리상태) == '01')"
							   +"&&"
							   +"(comSys.transNullToEmpty(등록구분) != '01')"
							   +" ? 'button' : 'normal'");
	exGrid00.setCellProperty( "Body"
							  , 8
							  , "edittype"
							  , "expr:"
								+"(comSys.transNullToEmpty(사업단_처리상태) == '01')"
								+"&&"
							    +"(comSys.transNullToEmpty(등록구분) != '01')"
								+" ? 'button' : 'none'");
	/******해촉사원코드 사원찾기 버튼 끝******///
	
	/******보험사코드 콤보 시작******///(특이케이스라 따로 뺴놈)						   
	exGrid00.setCellProperty( "Body"
							  , 11
							  , "edittype"
							  , "expr:"
								+"(comSys.transNullToEmpty(사업단_처리상태) == '01')"
								+"&&"
							    +"(comSys.transNullToEmpty(해촉대상사원코드) != '')"
							    +"&&"
								+"(comSys.transNullToEmpty(등록구분) != '01')"
								+" ? 'combo' : 'none'");
	/******보험사코드 콤보 끝******///
	
	/******전권이관여부 콤보 시작******///
	exGrid00.setCellProperty( "Body"
							  , 15
							  , "edittype"
							  , "expr:"
								+"(comSys.transNullToEmpty(사업단_처리상태) == '01')"
								+"&&"
							    +"(comSys.transNullToEmpty(등록구분) != '01')"
								+" ? 'combo' : 'none'");
	/******전권이관여부 콤보끝******///

	/******수금이관자 사원찾기 버튼 시작******///(특이케이스라 따로 뺴놈)
	exGrid00.setCellProperty( "Body"
							  , 18
							  , "displaytype"
							  , "expr:"
							   +"(comSys.transNullToEmpty(사업단_처리상태) == '01')"
							   +"&&"
							   +"(comSys.transNullToEmpty(등록구분) != '01')"
// 							   +"&&"
// 							   +"(comSys.transNullToEmpty(해촉대상사원코드) != '')"
// 							   +"&&"
// 							   +"(comSys.transNullToEmpty(해촉대상보험사코드) != '')"
							   +" ? 'button' : 'normal'");
							   
	exGrid00.setCellProperty( "Body"
							  , 18
							  , "edittype"
							  , "expr:"
								+"(comSys.transNullToEmpty(사업단_처리상태) == '01')"
								+"&&"
								+"(comSys.transNullToEmpty(등록구분) != '01')"
// 								+"&&"
// 							    +"(comSys.transNullToEmpty(해촉대상사원코드) != '')"
// 							    +"&&"
// 							    +"(comSys.transNullToEmpty(해촉대상보험사코드) != '')"
							    +" ? 'button' : 'none'");
							   
	/******수금이관자 사원찾기 버튼 끝******///
	
	/******사업단처리상태 콤보 시작******///(특이케이스라 따로 뺴놈)						   
	exGrid00.setCellProperty( "Body"
							  , 26
							  , "edittype"
							  , "expr:"
								+"(gv_orgAuthCode == '00' || gv_orgAuthCode == '01')" //00 : 본사, 01:사업단
								+"&&"
								+"((getRowType(currow) == Dataset.ROWTYPE_NORMAL)" // RowType이 INSERT가 아니면
								+"||"
								+"(getRowType(currow) == Dataset.ROWTYPE_UPDATE))" // RowType이 INSERT가 아니면
// 								+"&&"
// 								+"(comSys.transNullToEmpty(사업단_처리상태일자) == '')"	
								+"&&"
								+"(comSys.transNullToEmpty(본사_처리상태) == '')"
								+" ? 'combo' : 'none'");
	/******사업단처리상태 콤보 끝******///
	
	/******사업단처리내용 시작******///(특이케이스라 따로 뺴놈)						   
	exGrid00.setCellProperty( "Body"
							  , 27
							  , "edittype"
							  , "expr:"
								+"(gv_orgAuthCode == '00' || gv_orgAuthCode == '01')" //00 : 본사, 01:사업단
								+"&&"
								+"((getRowType(currow) == Dataset.ROWTYPE_NORMAL)" // RowType이 INSERT가 아니면
								+"||"
								+"(getRowType(currow) == Dataset.ROWTYPE_UPDATE))" // RowType이 INSERT가 아니면
// 								+"&&"
// 								+"(comSys.transNullToEmpty(사업단_처리상태일자) == '')"	
								+"&&"
								+"(comSys.transNullToEmpty(본사_처리상태) == '')"
								+" ? 'text' : 'none'");
	/******사업단처리내용  끝******///
	
	/******본사처리상태 콤보 시작******///(특이케이스라 따로 뺴놈)						   
	exGrid00.setCellProperty( "Body"
							  , 28
							  , "edittype"
							  , "expr:"
								+"(gv_orgAuthCode == '00')" //00 : 본사, 01:사업단
								+"&&"
								+"((getRowType(currow) == Dataset.ROWTYPE_NORMAL)" // RowType이 INSERT가 아니면
								+"||"
								+"(getRowType(currow) == Dataset.ROWTYPE_UPDATE))" // RowType이 INSERT가 아니면
// 								+"&&"
// 								+"(comSys.transNullToEmpty(사업단_처리상태일자) != '')"
// 								+"&&"
// 								+"(comSys.transNullToEmpty(본사_처리상태일자) == '')"
								+" ? 'combo' : 'none'");
	/******본사처리상태 콤보 끝******///
	
	/******본사처리내용 시작******///(특이케이스라 따로 뺴놈)						   
	exGrid00.setCellProperty( "Body"
							  , 29
							  , "edittype"
							  , "expr:"
								+"(gv_orgAuthCode == '00')" //00 : 본사, 01:사업단
								+"&&"
								+"((getRowType(currow) == Dataset.ROWTYPE_NORMAL)" // RowType이 INSERT가 아니면
								+"||"
								+"(getRowType(currow) == Dataset.ROWTYPE_UPDATE))" // RowType이 INSERT가 아니면
// 								+"&&"
// 								+"(comSys.transNullToEmpty(사업단_처리상태일자) != '')"
// 								+"&&"
// 								+"(comSys.transNullToEmpty(본사_처리상태일자) == '')"
								+" ? 'text' : 'none'");
	/******본사처리내용 끝******///
	
	/******해촉예정일 콤보 시작******///(특이케이스라 따로 뺴놈)						   
	exGrid00.setCellProperty( "Body"
							  , 30
							  , "edittype"
							  , "expr:"
								+"(gv_orgAuthCode == '00' || gv_orgAuthCode == '01')" //00 : 본사, 01:사업단
								+"&&"
								+"((getRowType(currow) == Dataset.ROWTYPE_NORMAL)" // RowType이 INSERT가 아니면
								+"||"
								+"(getRowType(currow) == Dataset.ROWTYPE_UPDATE))" // RowType이 INSERT가 아니면
								+"&&"
								+"(comSys.transNullToEmpty(본사_처리상태) == '' || gv_orgAuthCode == '00')"
								+" ? 'date' : 'none'");
	/******해촉예정일 콤보 끝******///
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

// 행추가
function btn_add_onclick(obj:Button,  e:ClickEventInfo)
{
	// 오늘날짜 가져오기
	var objDate = new Date();
	var endDate = div_search.cp_periodCal_btn.getData()[1];
	var	InsuranceCD = div_search.Combo00.value;
	
	fv_sDate = objDate.toFormatString("%Y%m%d");
	
	if (InsuranceCD == "") {
		comSys.showMsg("조회조건에 보험사를 선택 후 행추가 하셔야합니다.", "W");
		div_search.Combo00.setFocus();
		return;
	}
	// 기본값 셋팅
	var nRow = ds_list.addRow();
 	ds_list.setColumn(nRow, "신청일자", fv_sDate);
 	ds_list.setColumn(nRow, "등록구분", "02");
 	ds_list.setColumn(nRow, "사업단_처리상태", "01");
 	ds_list.setColumn(nRow, "해촉대상보험사코드", InsuranceCD);
}

// 행삭제
function btn_delete_onclick(obj:Button,  e:ClickEventInfo) {

	var chkYN = 0;
	var state = "";
	var charterMonth = "";
	
	if (ds_list.getCaseCount("선택 == '1'") == 0) {
			comSys.showMsg("선택된 항목이 없습니다.", "W");
			return;
		}
		
	for (var i = ds_list.rowcount-1; i >= 0; i--) {
		state 		 = ds_list.getColumn(i,"사업단_처리상태");
		chkYN 		 = ds_list.getColumn(i,"선택");
		
		if (chkYN == 1 && state == "02" ) {
			comSys.showMsg("선택된 사원중에 이미 '본사처리' 된 사원이 있습니다. 삭제가 불가능합니다.", "E");
// 			if(chkYN == 1 && state != "02"){
// 				ds_list.setColumn(i, "선택", "");
// 			}//end of if 
			return;
		}
	}	
	
	for (var i = ds_list.rowcount-1; i >= 0; i--) {	
		
		if(ds_list.getColumn(i, "선택") == "1"){
			ds_list.deleteRow(i);
		}//end of if 
	}
}

// 엑셀 다운로드 호출
function fn_excel(obj:Button,  e:ClickEventInfo) {

	if (obj.name == "BTN_EXCEL") {
		if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
			comSys.exportExcel2(exGrid03, "", "Sheet1", false);
		}
	}
	
	if (obj.name == "btn_05") {
		
		var boheomsaCD = comSys.transNullToEmpty(div_search.Combo00.value);
		
		if (contFlag == "F") {
			comSys.showMsg("보험사를 선택 후 조회한뒤 계약데이터 Excel을 내려받아야 합니다.", "E");
			return;
		}
		
		if (boheomsaCD == "") {
			comSys.showMsg("보험사를 선택 후 조회한뒤 계약데이터 Excel을 내려받아야 합니다.", "E");
			return;
		}
		
		if (ds_list.rowcount == 0) {
			comSys.showMsg("조회된 데이터가 없습니다.", "E");
			return;
		}
		
		if (ds_list.getCaseCount("선택 == '1'") <= 0) {
			comSys.showMsg("선택된 사원이 없습니다.", "E");
			return;
		}
		
		if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
			
			ds_excel1.clearData();
			ds_excel2.clearData();
			
			//선택된 해촉사원 필터해서 복사
			ds_list.filter("선택 == '1'");
			ds_excel1.copyData(ds_list, true);
			ds_list.filter("");
			
			var	cRow		= ds_list.rowposition;
			var cntrCd 		= "";
			var chk_Yn 		= "";
			var chk_cntrCd 	= "";
			var chkPay		= 0;
			
			for(var i = 0; i < ds_list.getRowCount(); i++){
				//체크값 담고
				chk_Yn = ds_list.getColumn(i,"선택");
				chkPay = ds_list.getColumn(i,"보험사수금이관대상자_계약건수");
				//체크가 되면
				if (chk_Yn == 1 ) {//&& chkPay > 0){           
					cntrCd = ds_list.getColumn(i,"해촉대상사원코드");
					
					if (chk_cntrCd == ""){
						
						chk_cntrCd = cntrCd;
						arg_chk = cntrCd+",";
						
					} else {
						
						chk_cntrCd = chk_cntrCd + ","+cntrCd
						
					}   
				}
			}	
			trace("chk_cntrCd == "+chk_cntrCd);
/*			result = result.substring(0,result.length-1);		*/
			
			//trace("chk_cntrCd == "+chk_cntrCd);
			
			
			//선택된 해촉사원 계약조회
			fn_contractSearch(boheomsaCD, chk_cntrCd);
		}
	}
}

/**
* 그리드 클릭시
*/
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltip			= obj.getCellProperty("body",e.col,"tooltiptext");
	var sawonCd			= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "해촉대상사원코드"));
	var boheomsaCd		= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "해촉대상보험사코드"));
	var deunglogGbn 	= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "등록구분"));
	var businessState 	= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "사업단_처리상태"));
	var bonsaState 		= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "본사_처리상태"));
	
	if (Base.isEmpty(tooltip)){
		return;
	}
	
	if ((tooltip == "해촉사원" || tooltip == "수금이관자") && deunglogGbn != "01" && businessState == "01") {
		
		if (boheomsaCd == "") {
			comSys.showMsg("해촉대상 보험사를 입력해주세요.", "E");
			exGrid00.setFocus(); 
			exGrid00.setCellPos(11);
			exGrid00.showEditor(true);
			return;
		}
		
		if (tooltip == "수금이관자" && sawonCd == "") {
			comSys.showMsg("해촉자대상을 입력해주세요.", "E");
			exGrid00.setFocus(); 
			exGrid00.setCellPos(9);
			exGrid00.showEditor(true);
			return;
		}
		
		
		fn_schBoheomsaCd(ds_list, boheomsaCd, tooltip);
		
	}
	
}

// /**
// * 리스트에 값이 변경된 후에
// */
// function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
// {
// 
// 	//보험사명 값이 변경되면 협회정보 해촉자정보 가져오기
// 	if (e.columnid == "해촉대상보험사코드") {
// 			
// 		var cRow		= ds_list.rowposition;	
// 		var sawonCD		= ds_list.getColumn(cRow, "해촉대상사원코드");
// 		var boheomsaCD	= ds_list.getColumn(cRow, "해촉대상보험사코드");
// 			
// 		fsp_clear();
// 		fsp_addSearch(gv_fspGroup+gv_fspName+"_boheomsa_change_s2", false);
// 		// connect the server 
// 		fsp_callService(
// 			""
// 			,""
// 			,""	// inDs
// 			,"ds_boheomsaChange=ds_output"	// outDs
// 			,"사원코드="+sawonCD+" 보험사코드="+boheomsaCD
// 			,"fn_afterboheomsa_change"
// 			,true
// 		);	
// 	}
// 	
// 
// }

/**
 * 계약데이터 엑셀 내려받기
 */
function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var	cRow		= ds_list.rowposition;
	var Chk			= ds_list.getColumn(cRow, "선택");
	var ChkSawon	= ""//ds_list.getColumn(cRow, "해촉대상사원코드");
	var result			= ""
			
	for (var i=0; i<ds_list.getCaseCount("선택 == '1'"); i++) {
		ChkSawon	= ds_list.getColumn(i, "해촉대상사원코드");
		result 		= result+ChkSawon+","
				
	}
	
	result = result.substring(0,result.length-1);
	
}

/**
 * 일광승인 이벤트
 */
function btn_state_onclick(obj:Button,  e:ClickEventInfo)
{
	var today 				= Base.date.getDate();
	var businessState 		= comSys.transNullToEmpty(Combo00.value);
	var bonsaState 			= comSys.transNullToEmpty(Combo01.value);
	var businessStateText 	= comSys.transNullToEmpty(Combo00.text);
	var bonsaStateText 		= comSys.transNullToEmpty(Combo01.text);
	var haechogDate			= comSys.transNullToEmpty(Calendar00.value);
	
	if(ds_list.rowcount == 0) {
		comSys.showMsg("조회 된 항목이 없습니다.", "I");
		return;
	}
	
	if (ds_list.getCaseCount("선택 == 1") == 0) {
		comSys.showMsg("선택 된 항목이 없습니다.", "I");
		return;
	}
	
	if (obj.name == "btn_11"){ //사업단승인
		
		if (businessState == "") {
			comSys.showMsg("변경할 사업단 처리상태값을 선택해주세요.", "I");
			Combo00.setFocus();
			return;
		}		
		
		if(comSys.showMsg("선택된 [ "+ds_list.getCaseCount("선택 == 1")+ " 건 ]을 '"+businessStateText+"' 처리 하시겠습니까?\n\n※상태변경 후 '저장' 필수!!","Q")) {	
			
			var chkYN = 0;
			var state = "";
			
			for(var i = 0; i < ds_list.getRowCount(); i++){
				state = ds_list.getColumn(i,"본사_처리상태");
				chkYN = ds_list.getColumn(i,"선택");
				
				if (chkYN == 1 && state != "" ) {
					comSys.showMsg("선택된 사원중에 이미 '본사처리' 된 사원이 있습니다.", "E");
					return;
				}
			}
			
			
			for(var i = 0; i < ds_list.getRowCount(); i++){
				state = ds_list.getColumn(i,"사업단_처리상태");
				chkYN = ds_list.getColumn(i,"선택");
				
				if(chkYN == 1){
					ds_list.setColumn(i,"사업단_처리상태", businessState);
				}//end of if 
			}
		}
	} 
	
	if (obj.name == "btn_12"){ //본사승인
		
		if (bonsaState == "") {
			bonsaStateText = "본사처리상태값 초기화";
		}
		
		if(comSys.showMsg("선택된 [ "+ds_list.getCaseCount("선택 == 1")+ " 건 ]을 '"+bonsaStateText+"' 처리 하시겠습니까?\n\n※상태변경 후 '저장' 필수!!","Q")) {	
			
			var chkYN = 0;
			var state = "";
			
			for(var i = 0; i < ds_list.getRowCount(); i++){
				businessState = ds_list.getColumn(i,"사업단_처리상태");
				
				state = ds_list.getColumn(i,"본사_처리상태");
				chkYN = ds_list.getColumn(i,"선택");
				
// 				if (chkYN == 1 && businessState == "01") {
// 					comSys.showMsg("선택된 사원중에 사업단처리상태값이 '신청'인 사원이 있습니다.", "E");
// 					return;
// 				}
				
// 				if (chkYN == 1 && state == "02" ) {
// 					comSys.showMsg("선택된 사원중에 이미 '본사승인'처리 된 사원이 있습니다.", "E");
// 					return;
// 				}
			}
			
			for(var i = 0; i < ds_list.getRowCount(); i++){
				businessState = ds_list.getColumn(i,"사업단_처리상태");
				
				state = ds_list.getColumn(i,"본사_처리상태");
				chkYN = ds_list.getColumn(i,"선택");
				
				if (chkYN == 1) {
					ds_list.setColumn(i,"본사_처리상태", bonsaState);
				}
			}
		}
	}
	
	if (obj.name == "btn_13"){ //해촉예정일 반영
		
		if (haechogDate == "") {
			comSys.showMsg("변경할 해촉예정일을 입력해주세요.", "I");
			Calendar00.setFocus();
			return;
		}
		
		if(comSys.showMsg("[ "+ds_list.getCaseCount("선택 == 1")+ " 건]을 해촉예정일을 입력 하시겠습니까?\n\n※값변경 후 '저장' 필수!!","Q")) {	
			
			var chkYN = 0;
			var state = "";
			var rowType;
			
			for(var i = 0; i < ds_list.getRowCount(); i++){
				
				businessState = ds_list.getColumn(i,"사업단_처리상태");
				businessStateSawonCD = ds_list.getColumn(i,"사업단_승인사원코드");
				state = ds_list.getColumn(i,"본사_처리상태");
				chkYN = ds_list.getColumn(i,"선택");
				rowType = ds_list.getRowType(i);
				
// 				if (chkYN == 1 && (businessState == "02" || state == "02")) {
// 					comSys.showMsg("선택된 사원중에 '사업단승인' 또는 '본사승인' 된 사원이 있습니다.", "E");
// 					return;
// 				}
				
				if (chkYN == 1 && state == "02") {
					comSys.showMsg("선택된 사원중에 '본사승인'시 해촉예정일이 수정 불가합니다.", "E");
					return;
				}
			}
			
			for(var i = 0; i < ds_list.getRowCount(); i++){
				businessState = ds_list.getColumn(i,"사업단_처리상태");
				businessStateSawonCD = ds_list.getColumn(i,"사업단_승인사원코드");
				state = ds_list.getColumn(i,"본사_처리상태");
				chkYN = ds_list.getColumn(i,"선택");
				
				if (chkYN == 1) {
					ds_list.setColumn(i,"해촉예정일", haechogDate);
				}
			}
		}
	}
}

//조회조건 사원명 엔터시 사원검색
function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip		= obj.tooltiptext;
	
	if (ckeycode == 13) {
// 		trace("sCd_Dept =="+sCd_Dept);
// 		trace("e.fromreferenceobject.text == "+e.fromreferenceobject.text);
// 		trace("obj == "+obj.name);
// 		trace("this == "+this.name);
// 		trace("Tab00.tabindex == "+Tab00.tabindex);
// 		trace("tooltip == "+tooltip);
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
					fn_search();
				}
				return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
			}
		});
	}
}

/**
 * 디테일조회 클릭시
 */
function btn_07_onclick(obj:Button,  e:ClickEventInfo)
{
	var comboValue	= comSys.transNullToEmpty(cbo_procState2.text);
	var findRow		= comSys.transNullToEmpty(ds_handl_search.findRow("NM_CODE", comboValue));
	var handlGbn	= comSys.transNullToEmpty(ds_handl_search.getColumn(findRow, "CL_CODE"));
	var handlValue	= comSys.transNullToEmpty(ds_handl_search.getColumn(findRow, "CD_CODE"));
	
	fn_getList(handlGbn, handlValue);
}


function exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltip			= obj.getCellProperty("body",e.col,"tooltiptext");
	var sawonCd			= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "해촉대상사원코드"));
	var boheomsaCd		= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "해촉대상보험사코드"));
	var contractCount	= comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "보험사수금이관대상자_계약건수"));
	
	if (Base.isEmpty(tooltip)){
		return;
	}
	
	if(tooltip == "계약건수" && contractCount != 0) {
			
		var oArgs = {
				pv_empCode				: sawonCd			//해촉사원코드
				,pv_boheomsaCd			: boheomsaCd		//보험사코드
		};
		
		var rtn = comSys.openPopup("Insaorg::ContractList_popup1.xfdl", "ContractList_popup1", oArgs);
		
	}

}

function div_search_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	contFlag = "F";
}


function div_search_CheckBox00_onclick(obj:CheckBox,  e:ClickEventInfo)
{
	
}
