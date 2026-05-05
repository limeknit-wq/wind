/********************************************************************************
 * Name			: IndividualRightsMag.xfdl
 * Title		: 개별권한관리(CM,OM)
 * Desc			: 
 * 작성자		: 김정기
 * 작성일		: 2019-05-05
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
 var fv_deptLevel = 5;
 var fv_deptCode  = '0000000000'; // 회사전체..코드
 
 // 날짜 변수 설정
 var today, firstDate;
 var bToday, bFirstDate, bLastDate;
 var aToday;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	fnc_getComboData();//권한, 조직권한 가져오기.
	
	// 밸리데이션 설정
	exGrid00.valid = "사원명|required^신청일자|required^활동상태구분|required";
	exGrid01.valid = "사원명|required^신청일자|required^활동상태구분|required";
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	//fn_search();
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 *  마스터조회 
 */ 
function fn_search()
{ 
	/*ds_list.enableevent = false;*/
	exGrid00.clear();
	ds_detail.clearData();
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var sawonCd		  = comSys.transNullToEmpty(div_search.edt_FPcd.value); //사원코드
	
	ds_input.setColumn(0, "구분"		, "MST");
	ds_input.setColumn(0, "점포코드"	, sCd_Dept);
	ds_input.setColumn(0, "사원코드"	, sawonCd);

	fsp_clear();
	fsp_addSearch("10.metlife/company:IndividualRightsMag_s", false);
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
 *  관리조직 조회 
 */ 
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	exGrid01.clear();
	ds_detail.clearData();
	
	var sawonCD = ds_list.getColumn(ds_list.rowposition,"사원코드");
	
	fsp_clear();
	fsp_addSearch("10.metlife/company:IndividualRightsMag_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""						// inDs
		,"ds_detail=ds_output"	// outDs
		,"구분=DT 사원코드="+sawonCD
		,""
		,true
	);
}

/**
 *  저장
 */
function fn_save() {
   
    // 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_detail)) {
		comSys.showMsg("I0010", "I");
        return;
    }
    
    // 밸리데이션 체크
	if(!comValid.isValid(exGrid00)) return;
	if(!comValid.isValid(exGrid01)) return;
   
    // 저장하시겠습니까 질의
    if(comSys.showMsg("C0001", "Q")) {
		fsp_clear();
		fsp_addSave(
			"10.metlife/company:IndividualRightsMag_i"		// insert
			, "10.metlife/company:IndividualRightsMag_u"	// update
			, ""											// delete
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
			, "ds_input=ds_detail:U"			// inDs
			, ""							// outDs
			, ""	// args
			, "fn_afterSave"
			, false
		);
	}
}

// 마스터 행삭제
function btn_02_onclick(obj:Button,  e:ClickEventInfo) {

	if(ds_list.rowposition == -1 ){
		alert("삭제할 사원을 선택하세요.");
		return;
	}
	
	var rowType = ds_list.getRowType(ds_list.rowposition);
	
	var sMsg = (rowType == Dataset.ROWTYPE_INSERT ? '라인삭제' : '데이터삭제');
	
    if(comSys.showMsg(sMsg+"를 일괄삭제 하시겠습니까?","Q"))
    {
    	ds_list.deleteRow(ds_list.rowposition);	//행삭제
    	
		if(rowType == Dataset.ROWTYPE_INSERT) return; // rowType이 Normal 상태면 저장 호출X
		
		fsp_clear();
		fsp_addSave(
			""	// insert
			, ""	// update
			, "10.metlife/company:IndividualRightsMag_d"	// delete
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
			,"ds_input=ds_list:U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterDelete"
			,false
		); 
	}
}

// 디테일 행삭제
function btn_04_onclick(obj:Button,  e:ClickEventInfo) {

	var rowType = ds_detail.getRowType(ds_detail.rowposition);
	
	var sMsg = (rowType == Dataset.ROWTYPE_INSERT ? '라인삭제' : '데이터삭제');
	
	//저장하시겠습니까?
    if(comSys.showMsg(sMsg+"하시겠습니까?","Q"))
    {
    	ds_detail.deleteRow(ds_detail.rowposition);	//행삭제
    	
		if(rowType == Dataset.ROWTYPE_INSERT) return; // rowType이 Normal 상태면 저장 호출X
		
		fsp_clear();
		fsp_addSave(
			""	// insert
			, ""	// update
			, "10.metlife/company:IndividualRightsMag_dt"	// delete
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
			,"ds_input_dt=ds_detail:U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterDelete"
			,false
		);
	}
}

// 권한, 조직권한 가져오기.
function fnc_getComboData(){

    fsp_clear();
	fsp_addSearch("insaorg:AuthChange_01_s", false); 
	fsp_addSearch("insaorg:AuthChange_02_s", false);  
	// connect the server 
	
	fsp_callService("",""
					,""	// inDs
					,"ds_syAuth=ds_output"	// 권한 콤보
					 +" ds_orgAuth=ds_output2" // 조직권한 콤보  
					,"구분=s1 구분2=s2"	// args  
					,"" //---- 콜백
					,true);
						
     
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) 
{
// 	ds_list.rowposition = -1;
// 	ds_list.enableevent = true;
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

/**
 * 삭제 콜백
 */
function fn_afterDelete(ErrorCode, ErrorMsg, TrId){
	
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["삭제"]);
	} else {
		comSys.showMsg("I0005", "I");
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
			nDataset.setColumn(0, nSawonCD, rtn[0]);
			nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    } else if(nActType == "G") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
    
		if(!Base.isEmpty(rtn)) {
		    nDataset.setColumn(nRow, "소속",	     rtn[14]);			
			nDataset.setColumn(nRow, "사업단",		 rtn[45]);
			nDataset.setColumn(nRow, "사업단명",	 rtn[46]);
			
			nDataset.setColumn(nRow, "본부",		 rtn[5]);
			nDataset.setColumn(nRow, "본부명",	     rtn[6]);
			
			nDataset.setColumn(nRow, "지점",		 rtn[9]);
			nDataset.setColumn(nRow, "지점명",	     rtn[10]);
			
			//nDataset.setColumn(nRow, "센터명",		rtn[62]);
			//nDataset.setColumn(nRow, "팀명",		rtn[12]);
			
			//nDataset.setColumn(nRow, "직책구분",	rtn[34]);
			nDataset.setColumn(nRow, "권한코드",	rtn[34]);
			nDataset.setColumn(nRow, "사원코드",	rtn[0]);
			nDataset.setColumn(nRow, "사원명",		rtn[1]);
			nDataset.setColumn(nRow, "조직권한코드",rtn[42]);
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

/**
* 조직조회 팝업
*/
function fnc_searchOrg() {

    var nNowGbn  = ds_list.getColumn(ds_list.rowposition,"조직권한코드"); // 현재 조직권한.
    var nSaupDan = ds_list.getColumn(ds_list.rowposition,"사업단"); // 소속사업단.
    var nOrg2    = ds_list.getColumn(ds_list.rowposition,"본부"); // 소속 본부.
    var nOrg4    = ds_list.getColumn(ds_list.rowposition,"지점"); // 소속 지점.
    var nOrg5    = ds_list.getColumn(ds_list.rowposition,"센터"); // 소속 센터.
    
	var oArgs = {pv_sCdDept:fv_sCdDept, pv_positionGbn:"MT"};  
	
	var rtn = comSys.openPopup("Insaorg::OrgList_p05.xfdl", "OrgList_p05", oArgs);
     
     
	if(!Base.isEmpty(rtn)) {
		 
     
		if(!Base.isEmpty(rtn)){
			
			if (nSaupDan != rtn[0]) // 기본소속 사업단과, 선택한 사업단이 틀릴경우 오류메시지...
			{
			   
			    alert(" 기본소속 사업단내에서 , 멀티 조직권한을 가질수 있습니다! (사업단 선택을 다시 하세요)");
			    return;
			    
			}
			if (rtn[2] == "" ) // 최소한 본부까지는 선택해야함. 오류메시지...
			{
			   
			    alert("  최소 본부까지는 선택해야 , 멀티 조직권한을 가질수 있습니다! (본부까지 선택을 다시 하세요)");
			    return;
			    
			}
			
			if (nNowGbn == '04')  // 지점레벨...멀티 추가
			{ 
			  
			   if (nOrg2 != rtn[2]) // 기본소속 본부와, 선택한 본부가 틀릴경우 오류메시지...
			    {			   
			      alert(" 기본소속 본부내에서 , 멀티 조직권한을 가질수 있습니다! (사업단-본부를 다시 선택 하세요)");
			      return;			    
			     }
			}
			if (nNowGbn == '05')  // 센터레벨...멀티 추가
			{
			   if (nOrg4 != rtn[4]) // 기본소속 지점와, 선택한 지점이 틀릴경우 오류메시지...
			    {			   
			      alert(" 기본소속 지점내에서 , 멀티 조직권한을 가질수 있습니다! (사업단-본부-지점를 다시 선택 하세요)");
			      return;			    
			     }
			}
			if (nNowGbn == '06')  // 팀레벨...멀티 추가
			{
			   if (nOrg5 != rtn[6]) // 기본소속 지점와, 선택한 지점이 틀릴경우 오류메시지...
			    {			   
			      alert(" 기본소속 센터내에서 , 멀티 조직권한을 가질수 있습니다! (사업단-본부-지점-센터를 다시 선택 하세요)");
			      return;			    
			     }
			}
			
			//ds_detail.setColumn(ds_detail.rowposition, "사업단",   rtn[0]);
			//ds_detail.setColumn(ds_detail.rowposition, "사업단명", rtn[1]);
			ds_detail.setColumn(ds_detail.rowposition, "본부",	   rtn[2]);
			ds_detail.setColumn(ds_detail.rowposition, "본부명",   rtn[3]);
			ds_detail.setColumn(ds_detail.rowposition, "지점",	   rtn[4]);
			ds_detail.setColumn(ds_detail.rowposition, "지점명",   rtn[5]);
			
			ds_detail.setColumn(ds_detail.rowposition, "센터",	   rtn[6]);
			ds_detail.setColumn(ds_detail.rowposition, "센터명",   rtn[7]);
			ds_detail.setColumn(ds_detail.rowposition, "팀",	   rtn[8]);
			ds_detail.setColumn(ds_detail.rowposition, "팀명",     rtn[9]);
		}		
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

// 행추가
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	// 기본값 셋팅
	var nRow = ds_list.addRow();
}

// 행추가
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	if (ds_list.rowposition == -1) {
		comSys.showMsg("선택된 사원이 없습니다.", "I");
		return;
	}
	
	
	// 기본값 셋팅
	var listRow = ds_list.rowposition;
	var nRow = ds_detail.addRow();
	var sawonCD = ds_list.getColumn(listRow,"사원코드");
	var positionCD = ds_list.getColumn(listRow,"직책구분");
	var DeptRCD    = ds_list.getColumn(listRow,"조직권한코드");
	var objDate = new Date();// 오늘날짜 가져오기
	
	fv_sDate = objDate.toFormatString("%Y%m%d");
	
	ds_detail.setColumn(nRow, "사원코드", sawonCD);
	ds_detail.setColumn(nRow, "직책구분", positionCD);
	ds_detail.setColumn(nRow, "조직권한코드", DeptRCD);
	
	ds_detail.setColumn(nRow, "사업단",   ds_list.getColumn(listRow,"사업단"));
	ds_detail.setColumn(nRow, "사업단명", ds_list.getColumn(listRow,"사업단명"));
	
	ds_detail.setColumn(nRow, "시작년월", fv_sDate.substring(0,6));
	ds_detail.setColumn(nRow, "종료년월", "999912");
}

// 마스터 그리드 버튼 클릭 시
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	
	var nRow				 = ds_list.rowposition;
	var choiceRow 			 = ds_list.getRowType(nRow);

	if(e.col == 2 && choiceRow == Dataset.ROWTYPE_INSERT) {
		fn_schSawon("G", ds_list, "", "");
	}
}

// 디테일 그리드 버튼 클릭 시
function exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	if (e.col == 5) {
		fnc_searchOrg(); // 조직찾기
	}// end of if
}

// 엑셀 다운로드 호출
function fn_excel1() {
	
	if(comSys.showMsg("사원목록 엑셀Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(exGrid00, "", "Sheet1", false);
	}
}

// 엑셀 다운로드 호출
function fn_excel2()
{
	if(comSys.showMsg("관리조직 엑셀Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(exGrid01, "", "Sheet1", false);
	}
}
