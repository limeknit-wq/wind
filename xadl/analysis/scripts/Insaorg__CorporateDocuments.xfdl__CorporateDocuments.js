/********************************************************************************
 * Name			: AffiliateCompanyFire.xfdl
 * Title		: 제휴사해촉신청서
 * Desc			: 
 * 작성자		: 김정기
 * 작성일		: 2019-10-25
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

//로그인 사원정보
var fv_NO_EMP      	= gds_userInfo.getColumn(0,"NO_EMP");
var fv_NM_KORNAME  	= gds_userInfo.getColumn(0,"NM_KORNAME");
var fv_NM_CHAENEOL 	= gds_userInfo.getColumn(0,"사업단명");
var fv_NM_BONBU	 	= gds_userInfo.getColumn(0,"본부명");
var fv_NM_JIJEOM	= gds_userInfo.getColumn(0,"지점명");
var fv_NM_CENTER 	= gds_userInfo.getColumn(0,"센터명");
var fv_NM_TIM 		= gds_userInfo.getColumn(0,"팀명");
var fv_CD_AUTHORITY = comSys.getUserInfo("직책코드");
var fv_NM_JOBRES 	= comSys.getUserInfo("직책");
var fv_OrgAuthCode	= comSys.getUserInfo('조직권한코드');

//FPS설정
var gv_fspGroup = "10.metlife/"
var gv_fspName = "insaorg:CorporateDocuments"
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
	
	div_search.cp_periodCal.setData([thisMonthFirstDate, today]);
	
	//공통코드 설정
	var param = [
			{code:"HU261"	, dsName:"ds_HU261"	, selecttype:"S", targetObj:Combo00} //사업단처리상태
			,{code:"HU262"	, dsName:"ds_HU262"	, selecttype:"S", targetObj:Combo01} //본사처리상테
			,{code:"HU261"	, dsName:"ds_HU261_2"					, targetObj:exGrid00,bindcolumn:"사업단_처리상태", edit:false}
			,{code:"HU262"	, dsName:"ds_HU262_2"					, targetObj:exGrid00,bindcolumn:"본사_처리상태", edit:false}
			,{code:"HU261"	, dsName:"ds_HU261_2"					, targetObj:exGrid01,bindcolumn:"사업단_처리상태", edit:false}
			,{code:"HU262"	, dsName:"ds_HU262_2"					, targetObj:exGrid01,bindcolumn:"본사_처리상태", edit:false}
		];
		 
	//공통코드 가져오기
	gfn_comCode(param);
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	//그리드 버튼 또는 기능 SetCellProperty 설정
	fn_gridSetCellProperty("F", "Body" , 8, "edittype"	 ,	"",	"none"		,"button");	//사원찾기
	fn_gridSetCellProperty("F", "Body" , 9, "edittype"	 ,	"",	"none"		,"masknumber");	//등기부등본
	fn_gridSetCellProperty("F", "Body" , 10, "edittype"	 ,	"",	"none"		,"masknumber");	//법인인감1부
	fn_gridSetCellProperty("F", "Body" , 11, "edittype"	 ,	"",	"none"		,"masknumber");	//법인인감2부
	fn_gridSetCellProperty("F", "Body" , 12, "displaytype",	"",	"normal"	,"button");		//계산
	fn_gridSetCellProperty("F", "Body" , 12, "edittype"	 ,	"",	"none"		,"button");		//계산
	fn_gridSetCellProperty("T", "Body" , 12, "text"	 	 ,	"",	""			,"계산");		//계산	
	fn_gridSetCellProperty("F", "Body" , 13, "edittype"	 ,	"",	"none"		,"text");	//발급용도
	fn_gridSetCellProperty("F", "Body" , 14, "edittype"	 ,	"",	"none"		,"text");	//제출처
	//fn_gridSetCellProperty("F", "Body" , 15, "edittype"	 ,	"",	"none"		,"masknumber");	//금액
	fn_gridSetCellProperty("F", "Body" , 16, "edittype"	 ,	"",	"none"		,"text");	//비고
	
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

	//그리드 0번 체크박스 공백 설정
	exGrid00.setCellProperty( "Head", 0, "text", "expr:0");
	
// 	if(gv_orgAuthCode == '99'){
// 		ds_input.setColumn(ds_input.rowposition, "사원코드", fv_NO_EMP);
// 		ds_input.setColumn(ds_input.rowposition, "사원명", fv_NM_KORNAME);
// 		div_search.btn_FPsc.visible = false;
// 		div_search.btn_reset.visible = false;
// 		
// 	}
	
	// 밸리데이션 설정
	exGrid00.valid = "사원명|required^발급용도|required^제출처|required^서류금액|required";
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
	exGrid00.clear();
	ds_input.clearData();
	Combo00.index = 0; //사업단 상태초기화
	Combo01.index = 0; //본사 상태초기화
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var nRow		= ds_input.addRow();
	var nSDate		= div_search.cp_periodCal.getData()[0]; //시작일자
	var nEDate		= div_search.cp_periodCal.getData()[1]; //종료일자
	var sawonCD		= comSys.transNullToEmpty(div_search.edt_SawonCd.value); //사원코드
	var comboValue	= comSys.transNullToEmpty(cbo_procState2.text);
	var findRow		= comSys.transNullToEmpty(ds_handl_search.findRow("NM_CODE", comboValue));
	var handlGbn	= comSys.transNullToEmpty(ds_handl_search.getColumn(findRow, "CL_CODE"));
	var handlValue	= comSys.transNullToEmpty(ds_handl_search.getColumn(findRow, "CD_CODE"));
	
	ds_input.setColumn(nRow, "점포코드"			, sCd_Dept);
	ds_input.setColumn(nRow, "신청시작일자"		, nSDate);
	ds_input.setColumn(nRow, "신청종료일자"		, nEDate);
	ds_input.setColumn(nRow, "사원코드"			, sawonCD);
	ds_input.setColumn(nRow, "신청상태구분"		, handlGbn);
	ds_input.setColumn(nRow, "신청상태"			, handlValue);

	fsp_clear();
	fsp_addSearch(gv_fspGroup+gv_fspName+"_s", false);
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
	
	// 저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010", "I");
		return;
	}
	
	for(var i = 0; i < ds_list.getRowCount(); i++){
		var money		= ds_list.getColumn(i,"서류금액");
		var bonsaState	= ds_list.getColumn(i,"본사_처리상태");
		var bonsa1		= ds_list.getColumn(i,"본사_등본");
		var bonsa2		= ds_list.getColumn(i,"본사_대표1");
		var bonsa3		= ds_list.getColumn(i,"본사_대표2");
		
		if (money == 0) {
			comSys.showMsg("행추가 된 데이터 중 금액이 '0원'인 사원이 있습니다. [계산]버튼을 이용해 계산 후 저장하셔야 합니다.", "E");
			return;
		}
		
		if (bonsaState == "02" && bonsa1 == 0 && bonsa2 == 0 && bonsa3 == 0) {
			comSys.showMsg("본사승인시 [등본], [대표1], [대표2] 하나라도 입력 하셔야합니다.", "E");
			return;
		}
	}

    // 밸리데이션 체크
	if(!comValid.isValid(exGrid00)) return;
   
    // 저장하시겠습니까 질의
    if(comSys.showMsg("C0001", "Q")) {
		fsp_clear();
		fsp_addSave(
			gv_fspGroup+gv_fspName+"_i"		// insert
			, gv_fspGroup+gv_fspName+"_u"	// update
			, gv_fspGroup+gv_fspName+"_d"	// delete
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
		
    } else if(nActType == "G") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
		
		if(!Base.isEmpty(rtn)) {
			
			nDataset.setColumn(nRow, "채널명"			, rtn[46]);
			nDataset.setColumn(nRow, "본부명"			, rtn[6]);
			nDataset.setColumn(nRow, "팀명"				, rtn[12]);
			nDataset.setColumn(nRow, "신청자사원코드"	, rtn[0]);
			nDataset.setColumn(nRow, "신청자명"			, rtn[1]);
		}
    } else {
		div_search.edt_SawonCd.value = "";
		div_search.edt_SawonNm.value = "";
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
								   +"(comSys.transNullToEmpty(사업단_승인사원코드) != '') ? '"+type+"' : '"+component+"'");
	} else {
		exGrid00.setCellProperty( strBand
								  , nCellIdx
								  , strPropID
								  , "expr:"
								   +"(comSys.transNullToEmpty(사업단_승인사원코드) != '') ? '' : '"+component+"'");
	}
	
}

//그리드 setCellProperty 설정 특이케이스
function fn_gridSetCellProperty2(){
	/*	fn_gridSetCellProperty("F", "Body" , 2, "edittype"	 ,	"",	"none"		,"date");		//신청일자*/
	
	/******사원찾기 버튼 시작******///(특이케이스라 따로 뺴놈)
	exGrid00.setCellProperty( "Body"
							  , 8
							  , "displaytype"
							  , "expr:"
							   +"(comSys.transNullToEmpty(사업단_승인사원코드) == '')"
							   +" ? 'button' : 'normal'");
							   
	exGrid00.setCellProperty( "Body"
							  , 8
							  , "edittype"
							  , "expr:"
							   +"(comSys.transNullToEmpty(사업단_승인사원코드) == '')"
							   +" ? 'button' : 'normal'");
							   
	/******사원찾기 버튼 끝******///

	/******사업단처리상태 콤보 시작******///(특이케이스라 따로 뺴놈)						   
	exGrid00.setCellProperty( "Body"
							  , 17
							  , "edittype"
							  , "expr:"
								+"(gv_orgAuthCode == '00' || gv_orgAuthCode == '01')" //00 : 본사, 01:사업단
								+"&&"
								+"((getRowType(currow) == Dataset.ROWTYPE_NORMAL)" // RowType이 INSERT가 아니면
								+"||"
								+"(getRowType(currow) == Dataset.ROWTYPE_UPDATE))" // RowType이 INSERT가 아니면
// 								+"&&"
// 								+"(comSys.transNullToEmpty(사업단_승인사원코드) == '')"
								+"&&"
								+"(comSys.transNullToEmpty(본사_처리상태) != '02')"
								+" ? 'combo' : 'none'");
	/******사업단처리상태 콤보 끝******///
	
	/******사업단처리상세 콤보 시작******///(특이케이스라 따로 뺴놈)						   
	exGrid00.setCellProperty( "Body"
							  , 18
							  , "edittype"
							  , "expr:"
								+"(gv_orgAuthCode == '00' || gv_orgAuthCode == '01')" //00 : 본사, 01:사업단
								+"&&"
								+"((getRowType(currow) == Dataset.ROWTYPE_NORMAL)" // RowType이 INSERT가 아니면
								+"||"
								+"(getRowType(currow) == Dataset.ROWTYPE_UPDATE))" // RowType이 INSERT가 아니면
// 								+"&&"
// 								+"(comSys.transNullToEmpty(사업단_승인사원코드) == '')"
								+"&&"
								+"(comSys.transNullToEmpty(본사_처리상태) != '02')"
								+" ? 'text' : 'none'");
	/******사업단처리상세 콤보 끝******///
	
	/******본사처리상태 콤보 시작******///(특이케이스라 따로 뺴놈)						   
	exGrid00.setCellProperty( "Body"
							  , 19
							  , "edittype"
							  , "expr:"
							    +"(gv_orgAuthCode == '00')" //00 : 본사, 01:사업단
								+"&&"
								+"((getRowType(currow) == Dataset.ROWTYPE_NORMAL)" // RowType이 INSERT가 아니면
								+"||"
								+"(getRowType(currow) == Dataset.ROWTYPE_UPDATE))" // RowType이 INSERT가 아니면
// 								+"&&"
// 								+"(comSys.transNullToEmpty(사업단_승인사원코드) != '')"
// 								+"&&"
// 								+"(comSys.transNullToEmpty(본사_승인사원코드) == '')"
								+" ? 'combo' : 'none'");
	/******본사처리상태 콤보 끝******///
	
	/******등본 콤보 시작******///(특이케이스라 따로 뺴놈)						   
	exGrid00.setCellProperty( "Body"
							  , 20
							  , "edittype"
							  , "expr:"
								+"(gv_orgAuthCode == '00')" //00 : 본사, 01:사업단
								+"&&"
								+"((getRowType(currow) == Dataset.ROWTYPE_NORMAL)" // RowType이 INSERT가 아니면
								+"||"
								+"(getRowType(currow) == Dataset.ROWTYPE_UPDATE))" // RowType이 INSERT가 아니면
// 								+"&&"
// 								+"(comSys.transNullToEmpty(사업단_승인사원코드) != '')"
// 								+"&&"
// 								+"(comSys.transNullToEmpty(본사_승인사원코드) == '')"
								+" ? 'masknumber' : 'none'");
	/******등본 콤보 끝******///
	
	/******대표1 콤보 시작******///(특이케이스라 따로 뺴놈)						   
	exGrid00.setCellProperty( "Body"
							  , 21
							  , "edittype"
							  , "expr:"
								+"(gv_orgAuthCode == '00')" //00 : 본사, 01:사업단
								+"&&"
								+"((getRowType(currow) == Dataset.ROWTYPE_NORMAL)" // RowType이 INSERT가 아니면
								+"||"
								+"(getRowType(currow) == Dataset.ROWTYPE_UPDATE))" // RowType이 INSERT가 아니면
// 								+"&&"
// 								+"(comSys.transNullToEmpty(사업단_승인사원코드) != '')"
// 								+"&&"
// 								+"(comSys.transNullToEmpty(본사_승인사원코드) == '')"
								+" ? 'masknumber' : 'none'");
	/******대표1 콤보 끝******///
	
	/******대표2 콤보 시작******///(특이케이스라 따로 뺴놈)						   
	exGrid00.setCellProperty( "Body"
							  , 22
							  , "edittype"
							  , "expr:"
								+"(gv_orgAuthCode == '00')" //00 : 본사, 01:사업단
								+"&&"
								+"((getRowType(currow) == Dataset.ROWTYPE_NORMAL)" // RowType이 INSERT가 아니면
								+"||"
								+"(getRowType(currow) == Dataset.ROWTYPE_UPDATE))" // RowType이 INSERT가 아니면
// 								+"&&"
// 								+"(comSys.transNullToEmpty(사업단_승인사원코드) != '')"
// 								+"&&"
// 								+"(comSys.transNullToEmpty(본사_승인사원코드) == '')"
								+" ? 'masknumber' : 'none'");
	/******대표2 콤보 끝******///
	
	/******본사처리상세 콤보 시작******///(특이케이스라 따로 뺴놈)						   
	exGrid00.setCellProperty( "Body"
							  , 23
							  , "edittype"
							  , "expr:"
								+"(gv_orgAuthCode == '00')" //00 : 본사, 01:사업단
								+"&&"
								+"((getRowType(currow) == Dataset.ROWTYPE_NORMAL)" // RowType이 INSERT가 아니면
								+"||"
								+"(getRowType(currow) == Dataset.ROWTYPE_UPDATE))" // RowType이 INSERT가 아니면
// 								+"&&"
// 								+"(comSys.transNullToEmpty(사업단_승인사원코드) != '')"
// 								+"&&"
// 								+"(comSys.transNullToEmpty(본사_승인사원코드) == '')"
								+"? 'text' : 'none'");
	/******본사처리상세 콤보 끝******///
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
		
	fv_sDate = objDate.toFormatString("%Y%m%d");
	
	if (obj.name == "btn_01") {
		
		// 기본값 셋팅
		var nRow = ds_list.addRow();
		ds_list.setColumn(nRow, "신청일자",			fv_sDate);
		ds_list.setColumn(nRow, "사업단명",			fv_NM_CHAENEOL);
		ds_list.setColumn(nRow, "본부명",			fv_NM_BONBU);
		ds_list.setColumn(nRow, "지점명",			fv_NM_JIJEOM);
		ds_list.setColumn(nRow, "신청자사원코드",	fv_NO_EMP);
		ds_list.setColumn(nRow, "신청자명",			fv_NM_KORNAME);
		ds_list.setColumn(nRow, "등기부등본서류",	0);
		ds_list.setColumn(nRow, "법인인감1부서류",	0);
		ds_list.setColumn(nRow, "법인인감2부서류",	0);
		ds_list.setColumn(nRow, "서류금액",			0);
		ds_list.setColumn(nRow, "사업단_처리상태",	"01");
		
	}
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
		
		if (chkYN == 1 && state != "01" ) {
			comSys.showMsg("선택된 사원중에 이미 '본사처리' 된 사원이 있습니다. 삭제가 불가능합니다.", "E");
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
function fn_excel() {
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(exGrid01, "", "Sheet1", false);
	}
}

/**
* 그리드 클릭시
*/
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var cRow = ds_list.rowposition;
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	var state = ds_list.getColumn(cRow, "사업단_처리상태");
	var sum1 = ds_list.getColumn(cRow, "등기부등본서류"); //1000원
	var sum2 = ds_list.getColumn(cRow, "법인인감1부서류"); //1000원
	var sum3 = ds_list.getColumn(cRow, "법인인감2부서류"); //2000원
	var total = 0;
	
	if (Base.isEmpty(tooltip)){
		return;
	}
	
	if (tooltip == "사원찾기" && state != "02") {
		
		fn_schSawon("G", ds_list, "", "");
		
	}
	
	if (tooltip == "계산" && state == "01") {
		
		total =	(sum1+sum2+(sum3 * 2)) * 1000
		
		ds_list.setColumn(cRow, "서류금액", total);
	}		
// 	} else {
// 		comSys.showMsg("사업단처리상태 '신청'이 아니면 불가합니다.", "I");
// 		return;
// 	}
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
				
				if (chkYN == 1 && businessState == "01") {
					comSys.showMsg("선택된 사원중에 사업단처리상태값이 '신청'인 사원이 있습니다.", "E");
					return;
				}
				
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
				}
				return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
			}
		});
	}
}