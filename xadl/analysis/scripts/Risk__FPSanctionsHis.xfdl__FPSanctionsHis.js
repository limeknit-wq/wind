// /********************************************************************************
//  * Name			: 
//  * Title			: 메가 제재등록관리
//  * Desc			: 메가 제재등록관리
//  * 작성자		: J.Y.KANG
//  * 작성일		: 2022.02.24
//  * 변경사항	:  

//  *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = "0000000000"; // 회사전체..코드
  
// 조직변수 1~10개 생성...   
var fv_deptCode01 = "";
var fv_deptCode02 = "";
var fv_deptCode03 = "";
var fv_deptCode04 = "";
var fv_deptCode05 = "";
var fv_deptCode06 = "";
var fv_deptCode07 = "";
var fv_deptCode08 = "";
var fv_deptCode09 = "";
var fv_deptCode10 = "";

// 날짜 변수 설정
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;

// Target
var fv_fspName;
var fv_schDs, fv_schDsTxt;
var fv_cntTxt, fv_outputGrd;
var fv_conGbn;

var fv_NO_EMP      = gv_userId;				 
var fv_NM_KORNAME  = gv_userName;
var fv_OrgAuthCode = comSys.getUserInfo('조직권한코드');
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	trace(gv_orgAuthCode)
	var today = Base.date.getDate();
	//공통코드 설정
	var param = [
				{code:"OG25",	dsName:"ds_org", selecttype:"A", targetObj:div_search.cbo_cdAuthority}	// 조직
				,{code:"RM402", dsName:"ds_RM402",selecttype:"A",targetObj:div_search.cbo_Selection} //선정사유
								
				// bindcolumn 그리드의 어느 컬럼에 innerdataset에 바인딩 할 건지 지정				
				,{code:"RM401",	dsName:"ds_RM401", targetObj:exGrid01, bindcolumn:"진행상태"}	// 진행상태
				,{code:"RM402",	dsName:"ds_RM402_G",targetObj:exGrid01, bindcolumn:"선정사유"}	// 선정사유
				,{code:"RM403",	dsName:"ds_RM403",	targetObj:exGrid01, bindcolumn:"해당제제명"}	// 해당제재명
				,{code:"RM404",	dsName:"ds_RM404",	targetObj:exGrid01, bindcolumn:"결과제재명"}	// 결과제재명
				];

//공용코드 호출
 	gfn_comCode(param);	

} 


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
  /**
 * 조회
 */
function fn_search()
{	
	
	var sDeptCd   = fn_ogranLastVal(); //선택한 최종조직코드
	if (Base.isEmpty(sDeptCd)) sDeptCd = '0000000001'; // 선택이 없으면 기본 회사전체코드 넣어주기	
	
//   var swCode 	= comSys.transNullToEmpty(div_search.edt_sawon_cd.value); //관련사원코드
     var yMonth 		= div_search.cp_monthCal00.getData(); //기준년월
//   var formToDt =  div_search.cp_periodCal00.getData(); //등록일
     var yCal		= div_search.cp_yearCal00.getData(); // 재심위년도
 	 var yNum		= comSys.transNullToEmpty(div_search.edt_insureNum03.value); // 재심위회차
// 	 var sReason		= comSys.transNullToEmpty(div_search.cbo_Selection.value); //선정사유
 	
//   var progress01 	= comSys.transNullToEmpty(div_search.CheckBox06.value); //진행상태_등록
//   var progress02 	= comSys.transNullToEmpty(div_search.CheckBox07.value); //진행상태_소명
//   var progress03 	= comSys.transNullToEmpty(div_search.CheckBox08.value); //진행상태_검토
//   var progress04 	= comSys.transNullToEmpty(div_search.CheckBox09.value); //진행상태_확정
//  
//   var result01 	= comSys.transNullToEmpty(div_search.CheckBox03.value); //결과_주의
//   var result02 	= comSys.transNullToEmpty(div_search.CheckBox00.value); //결과_경고
//   var result03 	= comSys.transNullToEmpty(div_search.CheckBox01.value); //결과_정지
//   var result04 	= comSys.transNullToEmpty(div_search.CheckBox02.value); //결과_해촉
//   var result05 	= comSys.transNullToEmpty(div_search.CheckBox04.value); //결과_과태료
 	

 	ds_input.clearData();
	var nRow = ds_input.addRow();
	
	ds_input.setColumn(nRow,"작업구분","일정");
	ds_input.setColumn(nRow,"조직",sDeptCd);
// 	ds_input.setColumn(nRow,"관련임직원",swCode);
 	ds_input.setColumn(nRow,"기준년월",yMonth);
// 	ds_input.setColumn(nRow,"등록시작일",formToDt[0]);
// 	ds_input.setColumn(nRow,"등록종료일",formToDt[1]);
	ds_input.setColumn(nRow,"기준년도",yCal);
	ds_input.setColumn(nRow,"심의회차",yNum);
//	ds_input.setColumn(nRow,"선정사유",sReason);
	
// 	ds_input.setColumn(nRow,"진행상태_등록",progress01);
// 	ds_input.setColumn(nRow,"진행상태_소명",progress02);
// 	ds_input.setColumn(nRow,"진행상태_검토",progress03);
// 	ds_input.setColumn(nRow,"진행상태_완료",progress04);
// 	
// 	ds_input.setColumn(nRow,"결과_주의",result01);
// 	ds_input.setColumn(nRow,"결과_경고",result02);
// 	ds_input.setColumn(nRow,"결과_정지",result03);
// 	ds_input.setColumn(nRow,"결과_해촉",result04);
// 	ds_input.setColumn(nRow,"결과_과태료",result05);
	

/*
 * 호출 로직
 */

fsp_clear();
	fsp_addSearch(gv_fspGroup+"P_RISK_FPSanctionsHis_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs   fsp inputDataset = xp inputdataset
		,"ds_list=ds_output"	// outDs xp outputDataset = fsp outputDataset
		,""		// args 
		,"fn_afterSearch" //callback 함수
		,false 	// isErrorNotCall Default : false (콜백함수 실행안함 여부)
// 		,false 	// isNotShow Default : false (Waiting Dialog 표시안함 여부)
// 		,false 	// isSync Default : false (동기식 처리여부)
// 		,"" 	// TrId 서비스 요청 아이디
		);
}

/**
* 저장
**/
function fn_save() {
	
	var workGbn = "일정";
	var inDs = "ds_list";
	
	
    if(comSys.isDsUpdateChk(ds_list)) { //심의위의일정
 		
 		// 밸리데이션 체크
		if(!comValid.isValid(exGrid00)) return;
        
        workGbn = "일정";
        inDs = "ds_list";
    }else if(comSys.isDsUpdateChk(ds_detail)) { //심의대상자
 		
 		// 밸리데이션 체크
		if(!comValid.isValid(exGrid01)) return;
		
		workGbn = "대상";
        inDs = "ds_detail";
        
     }else{
 		comSys.showMsg("I0010", "I"); //처리할 정보가 없습니다.
        return;
    }
	
	// 저장하시겠습니까?
	if(!comSys.showMsg("C0001", "Q")) return;
    
	fn_dataSave(workGbn,inDs);
}

/**
* 데이터 저장
**/
function fn_dataSave(workGbn,inDs) {

	fsp_clear();
	fsp_addSave(
		  gv_fspGroup+"P_RISK_FPSanctionsHis_i"	// insert
		, gv_fspGroup+"P_RISK_FPSanctionsHis_u"	// update
		, gv_fspGroup+"P_RISK_FPSanctionsHis_d"	// delete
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
		, "ds_input="+inDs+":U"		// inDs
		, ""						// outDs
		, "작업구분="+workGbn		// args
		, "fn_afterSave"
		, false
		, false
		, false
		, workGbn
	);
}


function fn_excel() {
	
	if(!comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) return;
	
	comSys.exportExcel2(exGrid00, "", "제재심의위원일정리스트", false);
	
	alert("다운로드가 완료 되었습니다!");
	
}

function btn_excelDt_onclick(obj:Button,  e:ClickEventInfo)
{
	if(!comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) return;
	
	comSys.exportExcel2(exGrid01, "", "제재심의대상리스트", false);
	
	alert("다운로드가 완료 되었습니다!");
}

/**
*  제재심의대상리스트 소명서_첨부,삭제/결과통지서_다운로드
**/
function exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo) {
	var nRow 	 = ds_detail.rowposition;
	var nRowtype = ds_detail.getRowType(nRow);
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	var nFileNM = ds_detail.getColumn(nRow, "첨부");
	if (Base.isEmpty(tooltip)){
		return;
	}
	
	if(tooltip == "파일첨부" /*&& nRowtype == Dataset.ROWTYPE_INSERT */) {
		
		/* 본사아니면 제외 */
		if(gv_orgAuthCode <> 00){
			return;
		}
		
		if(ds_detail.getRowType(nRow) == Dataset.ROWTYPE_INSERT){
			alert("정보 등록후 파일등록이 가능합니다.");
			return;
		}
		if(!Base.isEmpty(ds_detail.getColumn(ds_detail.rowposition,"삭제"))){
			alert("기등록 파일 삭제 후 재첨부하세요.");
			return;
		}
		
		var objFileList	= PdfFileDialog.open("File Upload", FileDialog.MULTILOAD, "%MYDOCUMENT%");
		var filePath	= "";
		var fileName	= "";
			
			// 파일 첨부를 취소한 경우
		if(Base.isEmpty(objFileList)) {
			return;
	}
	
	if(tooltip == "파일삭제" ) {
	
		/* 본사아니면 제외 */
		if(gv_orgAuthCode <> 00){
			return;
		}
		if(ds_detail.getRowType(e.row) == Dataset.ROWTYPE_INSERT){
			alert("정보 등록후 파일삭제가 가능합니다.");
			return;
		}
		
		//trace(nFileNM)
		if(!Base.isEmpty(nFileNM)) {
			if(comSys.showMsg("소명서를 삭제하시겠습니까?\n삭제 후에는 복구가 불가능합니다.", "Q")) {
				transaction("fileDel"
					, FV_DOCU_ROOT+"FILE/fileDelete.jsp?PATH=FILE/RISK/edu&FILE=" + nFileNM
					, ""
					, "out_ds=output"
					, "in_var2=2"
					, "fn_callback_fileDel2"
					, true
					, 0
					, false);
			}
		} else {
			comSys.showMsg("삭제할 파일이 없습니다.", "I");
		}
		
	} // 파일삭제
	
	if(tooltip == "파일다운" ) {
		if (Base.isEmpty(nFileNM)){
			alert("내려받을 결과통지서가 없습니다.");
			return;
		}
		file_download(ds_detail);
	} //파일다운

}
}

// 
// /*===============================================================================
// * 4.CALLBACK 콜백 처리부분
// *=============================================================================*/

/*
*조회콜백
*/

function fn_afterSearch(ErrorCode, ErrorMsg,Trid){
	if(ErrorCode <>0){
		comSys.showMsg("E0002","E",["조회"]);
		return;
	}
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list); //조회건수 표시
	sta_gridListCnt00.text = comSys.getGridRowCntText(ds_detail); //조회건수 표시
}



/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg,TrId) 
{

	if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]);  //저장오류
	} else {
		comSys.showMsg(TrId+"이(가) 완료되었습니다.", "I");  //저장이 완료되었습니다.
		fn_search(); //재조회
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
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM, nSchGbn) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
    
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nSawonCD, rtn[0]);
			nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    } else if(nActType == "G") {
		if (nSchGbn == "SchSet") {
			
			oArgs = {pv_sNmEmp:ds_list.getColumn(ds_list.rowposition, "사원명")};
		}
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
    
		if(!Base.isEmpty(rtn)) {
			trace(rtn);
			nDataset.setColumn(nRow, "사업단명", rtn[46]);
			nDataset.setColumn(nRow, "본부명", rtn[6]);
			nDataset.setColumn(nRow, "지점명", rtn[8]);
			nDataset.setColumn(nRow, "사원코드", rtn[0]);
			nDataset.setColumn(nRow, "사원명",	rtn[1]);
			nDataset.setColumn(nRow, "위촉일자",	rtn[19]);
			nDataset.setColumn(nRow, "해촉일자",	rtn[44]);
			nDataset.setColumn(nRow, "재직구분명",	rtn[22]);
			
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
function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo) {
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
	if(Base.isEmpty(rtn))return;	
	
	div_search.edt_sawon_cd.value = rtn[0];
	div_search.edt_sawon_nm.value = rtn[1];
	
	
}

// 사원 초기화
function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo) {
	div_search.edt_sawon_cd.value = "";
	div_search.edt_sawon_nm.value = "";
} 


/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	    
	var nRow; 
		nRow = ds_list.addRow();
}

function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{	    
	var nRow; 
		nRow = ds_detail.addRow();
	
	var seq = ds_list.getColumn(ds_list.rowposition,"심의위일련번호");
		ds_detail.setColumn(nRow,"심의위일련번호",seq);
		
	var cnt = ds_list.getColumn(ds_list.rowposition,"심의회차");
		ds_detail.setColumn(nRow,"심의회차",cnt);
}


/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg("삭제하시겠습니까? 저장하지 않으면 서버에는 반영되지 않습니다.", "Q")) { 
		ds_list.enableevent = false;
		ds_list.deleteRow(ds_list.rowposition);
		ds_list.enableevent = true;  
  }
	
}
function btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg("삭제하시겠습니까? 저장하지 않으면 서버에는 반영되지 않습니다.", "Q")) { 
		ds_detail.enableevent = false;
		ds_detail.deleteRow(ds_detail.rowposition);
		ds_detail.enableevent = true;  
  }
	
}


/**
* 대상자조회
**/
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var seq   = ds_list.getColumn(ds_list.rowposition,"심의위일련번호");

 	ds_input.clearData();
	var nRow = ds_input.addRow();
	
	ds_input.setColumn(nRow,"작업구분","대상");
	ds_input.setColumn(nRow,"심의위일련번호",seq);

	//호출 로직
	fsp_clear();
	fsp_addSearch(gv_fspGroup+"P_RISK_FPSanctionsHis_s", false);
		// connect the server 
	fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs   fsp inputDataset = xp inputdataset
			,"ds_detail=ds_output"	// outDs xp outputDataset = fsp outputDataset
			,""		// args 
			,"fn_afterSearch" //callback 함수
			,false 	// isErrorNotCall Default : false (콜백함수 실행안함 여부)
	// 		,false 	// isNotShow Default : false (Waiting Dialog 표시안함 여부)
	// 		,false 	// isSync Default : false (동기식 처리여부)
	// 		,"" 	// TrId 서비스 요청 아이디
		);
}
/**
* 대상자조회 팝업열기
**/

function exGrid01_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var vSNum	=  ds_detail.getColumn(e.row, "대상자일련번호");  //대상자조회 팝업열기
	openNewMemberPop(vSNum);    
	 
}

// 대상자리스트 팝업창
function openNewMemberPop(vSNum) {  // 일련번호...를 넘겨서, 신규여부 판단.
   // trace(vSNum);
	var oArgs = {pv_vSNum:vSNum};
	//trace(oArgs);
	var rtn = comSys.openPopup("Risk::FPSanctionsHis_p01.xfdl","FPSanctionsHis_p01", oArgs);
	
	
	if(Base.isEmpty(rtn)) { //성공		
		fn_search();
	}
}
    
function exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo)
{

	var colIdx = obj.getBindCellIndex("body","대상사원코드");

	if(e.cell == colIdx+1 ){
		
		var oArgs = "";
		var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		if(Base.isEmpty(rtn))return;
		
			var nRow = ds_detail.rowposition;
			
			ds_detail.setColumn(nRow, "사업단명", 		rtn[46]);
			ds_detail.setColumn(nRow, "본부명", 		rtn[6]);
			ds_detail.setColumn(nRow, "지점명", 		rtn[8]);
			ds_detail.setColumn(nRow, "대상사원코드", rtn[0]);
			ds_detail.setColumn(nRow, "사원명",		rtn[1]);
			ds_detail.setColumn(nRow, "입사일자",		rtn[19]);
			ds_detail.setColumn(nRow, "퇴직일자",		rtn[20]);
			ds_detail.setColumn(nRow, "재직구분명",	rtn[22]);
		
	}
}