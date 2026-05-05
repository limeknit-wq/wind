/********************************************************************************
 * Name			: EduCompletionStatus.xfdl
 * Title		: 교육과정이수현황
 * Desc			: 교육과정이수현황
 * 작성자		: 손혜진
 * 작성일		: 2020.05.12
 * 변경사항	:  
	
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_SERVER_URL =  application.services["FSPService"].url;
var FV_DOCU_ROOT = application.services["FSPService"].url; //첨부파일경로
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {

	gfn_loadForm(obj);
	
	// 공통코드 설정
	var param = [
		  {code:"HU252",	dsName:"ds_HU252",	targetObj:exGrid00, bindcolumn:"교육유형",edit: false}		// 교육유형
		, {code:"HU253",	dsName:"ds_HU253",	targetObj:exGrid00, bindcolumn:"교육대상",edit: false}		// 교육대상
		, {code:"HU289",	dsName:"ds_HU289",	targetObj:exGrid01, bindcolumn:"진행상태",edit: false}		// 교육대상
	];
	
	// 공통코드 가져오기
	gfn_comCode(param);
	
	//밸리데이션 설정
	exGrid00.valid = "교육과정명|required^교육유형|required^교육대상|required^교육등록일|required^교육시작일|required^교육종료일|required^교육시간|required";
	exGrid01.valid = "사업단명|required^교육수료인원|required";
	
	//날짜
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	div_search.cp_periodCal_btn00.setData([gv_LastMonth, today]);
	
	//버튼권한
	if(gv_orgAuthCode == '00'){
		btn_Bonsa.visible = true;
	}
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
* 교육일정 리스트 조회
**/
function fn_search() {
	
	exGrid00.clear();
	ds_file.clearData();
	ds_detail.clearData();
	var nDate	= div_search.cp_periodCal_btn00.getData();
	var eduClass = comSys.transNullToEmpty(div_search.edt_eduClass.value);
	var sDateGbn = comSys.transNullToEmpty(div_search.Combo00.value);
	ds_input.clearData();
	ds_input.addRow();
	ds_input.setColumn(0,"시작일자",nDate[0]);
	ds_input.setColumn(0,"종료일자",nDate[1]);
	ds_input.setColumn(0,"교육과정명",eduClass);
	ds_input.setColumn(0,"일자구분",sDateGbn);
	
	fn_dataSearch("일정","ds_list");
}

/**
* 사업단/지점정보 조회
**/
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	var nRow 	 = ds_list.rowposition;
	var nRowtype = ds_list.getRowType(nRow);
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	var nFileNM = ds_list.getColumn(nRow, "파일명");
	if (Base.isEmpty(tooltip)){
		return;
	}
	
	if(tooltip == "파일첨부" /*&& nRowtype == Dataset.ROWTYPE_INSERT */) {
		  
		/* 본사아니면 제외 */
		if(gv_orgAuthCode <> 00 ){
			return;
		}
		
		if(ds_list.getRowType(nRow) == Dataset.ROWTYPE_INSERT){
			alert("정보 등록후 파일등록이 가능합니다.");
			return;
		}
		if(!Base.isEmpty(ds_list.getColumn(ds_list.rowposition,"파일명"))){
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
		trace(objFileList.length);
		
		for(var i = 0; i < objFileList.length; i++) {
			filePath	= objFileList[i].fullpath;
			fileName	= objFileList[i].filename;
			
			if(!Base.isEmpty(fileName)) {
				var vFile_up = new VirtualFile(filePath, VirtualFile.openBinary);
			
				try {
					if(vFile_up) {
                        this.setWaitCursor(true);
						// 직책변경 관련
						var rtn = HttpObject01.upload(FV_DOCU_ROOT+"FILE/fileUpload.jsp?PATH=FILE/RISK/edu&FILE=" + fileName, FileDialog.LOAD, vFile_up, true);
					}
				} catch(ex) {
					trace(" 파일 업로드 오류");
				}
			}
			
			break;
		}
		
	}
	if(tooltip == "파일삭제" ) {
	
		/* 본사아니면 제외 */
		if(gv_orgAuthCode <> 00){
			return;
		}
		if(ds_list.getRowType(e.row) == Dataset.ROWTYPE_INSERT){
			alert("정보 등록후 파일삭제가 가능합니다.");
			return;
		}
		
		//trace(nFileNM)
		if(!Base.isEmpty(nFileNM)) {
			if(comSys.showMsg("교육자료를 삭제하시겠습니까?\n삭제 후에는 복구가 불가능합니다.", "Q")) {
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
			alert("내려받을 교육자료가 없습니다.");
			return;
		}
		file_download(ds_list);
	} //파일다운

}

// 첨부파일 파일 서버에 업로드 후 체크
function HttpObject01_onload(obj:HttpObject, e:HttpObjLoadEventInfo) {
	this.setWaitCursor(false);
	
	if(e.errorcode == 200) { // 업로드 완료
		var nRow = ds_list.rowposition;
		
		ds_list.setColumn(nRow,	"파일명"	,	e.errormsg);
		ds_list.setColumn(nRow,	"파일경로"	,	FV_DOCU_ROOT+"RISK/edu/" + e.errormsg);
		fn_dataSave("일정",'ds_list');
	} else {
		comSys.showMsg("첨부 파일 등록 오류가 발생했습니다.\n" + e.errormsg, "I");
	}
}

/**
* 데이터 조회
**/
function fn_dataSearch(workGbn,outDs) {

	ds_input.setColumn(0,"작업구분",workGbn);
	
	fsp_clear();
	fsp_addSearch("risk:EduCompletionStatus_s", false);
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_in_ecs=ds_input"	// inDs
		, outDs+"=ds_out_ecs"	// outDs
		, ""					// args
		, "fn_afterSearch"
		, false
		, false
		, false
		, workGbn
	);
	
}

/**
* 저장
**/
function fn_save() {
	
	var workGbn = "일정";
	var inDs = "ds_list";
	
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(comSys.isDsUpdateChk(ds_list)) { //교육일정
 		
 		// 밸리데이션 체크
		if(!comValid.isValid(exGrid00)) return;
        
        workGbn = "일정";
        inDs = "ds_list";
    }else if(comSys.isDsUpdateChk(ds_detail)) { //교육결과
 		
 		// 밸리데이션 체크
		if(!comValid.isValid(exGrid01)) return;
        
        workGbn = "결과";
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
		"risk:EduCompletionStatus_i"	// insert
		, "risk:EduCompletionStatus_u"	// update
		, "risk:EduCompletionStatus_d"	// delete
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
		, "ds_in_ecs="+inDs+":U"	// inDs
		, ""						// outDs
		, "작업구분="+workGbn		// args
		, "fn_afterSave"
		, false
		, false
		, false
		, workGbn
	);
}


function fn_dataSave_cnt() {  // 교육결과의 재적인원 수정하기.
    
     // 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_detail)) { //교육결과 
    
 		comSys.showMsg("I0010", "I"); //처리할 정보가 없습니다.
        return;
    }
	
	// 저장하시겠습니까?
	if(!comSys.showMsg("재적인원을 수정 하시겠습니까?", "Q")) return;
	
	// 교육번호, 점포코드, 재적인원
	fsp_clear();
	fsp_addSave(
		  ""	// insert
		, "risk:EduCompletionStatus_cnt_u"	// update
		, ""	// delete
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
		, "ds_in_ecs2=ds_detail:U"	// inDs
		, ""						// outDs
		, "작업구분=u"	            // args
		, "fn_afterSave_cnt"
		, false
		, false
		, false
		, "1"
	);
}

/**
* 출력
**/ 
function fn_print() {
	this.print(false);
}

/**
* 엑셀 다운로드
**/ 
function fn_excel() {
	
	if(!comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) return;
	
	comSys.exportExcel2(exGrid00, "", "Sheet1", false);
	
}

function btn_excelDt_onclick(obj:Button,  e:ClickEventInfo)
{
	if(obj.name == 'btn_excelBlank'){
		var fileDownloadPath = "";
		var fileNm = '교육결과보고서_양식.pdf';
		fileDownloadPath = comSys.fileDialog("SAVE", "", fileNm);
		
		if(!Base.isEmpty(fileDownloadPath)) {
			
			var arr = new Array(); //여러개의 VirtualFile을 담기 위한 배열 생성
			var vFile_down = new VirtualFile();
		   
			vFile_down.open(fileDownloadPath , VirtualFile.openWrite );

			var rtn = HttpObject00.download(fv_SERVER_URL+"FILE/filedown_path.jsp?path=EduResult&file="+fileNm,vFile_down,false); 		 
			vFile_down.close();
			 
			if(!rtn){
				alert("다운로드중 오류 발생");
				// trace(strUrl);
				return false;
			}

			alert("다운로드가 완료 되었습니다!");
		}
	}
	else if (obj.name == 'btn_excelDtUP'){
		if(!comSys.showMsg("대상자 업로드 양식을 다운로드하시겠습니까?", "Q")) return;
	
		comSys.exportExcel2(exGrid02, "", "Sheet1", false);
	}
	else if (obj.name == 'btn_excelDtUP2'){ //대상자업로드
		fnc_exUpload();
	}
	else {
		if(!comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) return;
	
		comSys.exportExcel2(exGrid01, "", "Sheet1", false);
	}
}

// Excel Upload 함수
function fnc_exUpload() {
	ds_excelUP.deleteAll();
	ds_excelUP.clearData();
	ds_detail.deleteAll();
	ds_detail.clearData();

	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);

    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, "ds_excelUP", 1, 1, 0,3] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    if(bSucc > -1) {
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_excelUP);
		var sEduNm = ds_list.getColumn(ds_list.rowposition, '교육과정명');
		var sEduNb = ds_list.getColumn(ds_list.rowposition, '교육번호');
 		for(var i = 0; i < ds_excelUP.rowcount; i++) {
 			var nRow = ds_detail.addRow(); //ds_list에 생성
 			ds_detail.copyRow(nRow, ds_excelUP, i);
 		}
		for(var i = 0; i < ds_detail.rowcount; i++) {
 			ds_detail.setColumn(i,"교육과정명",sEduNm);
 			ds_detail.setColumn(i,"진행상태",'01');
 			ds_detail.setColumn(i,"교육번호",sEduNb);
 		}
		
	}
	
	this.setWaitCursor(false, true);
}
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
* 조회 콜백
**/ 
function fn_afterSearch(ErrorCode, ErrorMsg, TrId) {
	
	if(TrId == "일정"){
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	}else{
		sta_gridListCnt00.text = comSys.getGridRowCntText(ds_detail);
	}

}

/**
* 저장 콜백
**/
function fn_afterSave(ErrorCode, ErrorMsg, TrId) {

	if(ErrorCode > -1) {
		comSys.showMsg("I0004", "I");
		
		var outDs = (TrId == "일정" ? 'ds_list':'ds_detail');

		fn_dataSearch(TrId,outDs);
	}
}

function fn_afterSave_cnt(ErrorCode, ErrorMsg) {

	if(ErrorCode > -1) {
		comSys.showMsg("I0004", "I"); 
	}
	else {
	    comSys.showMsg("E0002", "E", [ErrorMsg]);
	}
}
// 요청서류 파일 삭제 처리 콜백
function fn_callback_fileDel2(strSvcId, ErrorCode, ErrorMsg) {
	var nRow = ds_list.rowposition;

	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "E", [ErrorMsg]);
	} else {
		ds_list.setColumn(ds_list.rowposition, "파일명",'');
		ds_list.setColumn(ds_list.rowposition, "파일경로",'');
		
		fn_dataSave("일정",'ds_list');
	}
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
* 선택된 조직 최종값
**/
function fn_ogranLastVal() {

	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}

	if(sDeptCd == "") {
		sDeptCd = gv_DeptCode;  /// 회사전체...
	}
	
	return sDeptCd;
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
* 교육일정 리스트 행추가
**/
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_detail.clearData();
	var nRow = ds_list.addRow();
}

/**
* 교육일정 리스트 행삭제
**/
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_detail.rowcount > 0){
		alert("사업단/지점 정보에 데이터가 있습니다. 정보 삭제 후 진행하세요.");
		return;
	}
	
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
}

/**
* 사업단/지점 정보 행추가
**/
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	var eduNo = ds_list.getColumn(ds_list.rowposition,"교육번호");
	
	if(Base.isEmpty(eduNo)){
		alert("교육일정을 선택하세요.");
		return;
	}
	
	var eduNM = ds_list.getColumn(ds_list.rowposition,"교육과정명");
	
	var nRow = ds_detail.addRow();
	ds_detail.setColumn(nRow,"교육번호",eduNo);
	ds_detail.setColumn(nRow,"교육과정명",eduNM);
	ds_detail.setColumn(nRow,"진행상태",'01');

	var orgNM1 = comSys.getUserInfo("사업단명");
	var orgNM2 = comSys.getUserInfo("본부명");
	var orgNM3 = comSys.getUserInfo("지점명");
	
	// 01:사업단,02:본부,03:지점
	if(gv_orgAuthCode == '01'){
		ds_detail.setColumn(nRow,"점포코드",gv_org1);
		ds_detail.setColumn(nRow,"사업단명",orgNM1);
	}
	
	if(gv_orgAuthCode == '02'){
		ds_detail.setColumn(nRow,"점포코드",gv_org2);
		ds_detail.setColumn(nRow,"사업단명",orgNM1);
		ds_detail.setColumn(nRow,"본부명",orgNM2);
	}
	
	if(gv_orgAuthCode == '03'){
		ds_detail.setColumn(nRow,"점포코드",gv_org3);
		ds_detail.setColumn(nRow,"사업단명",orgNM2);
		ds_detail.setColumn(nRow,"본부명",orgNM2);
		ds_detail.setColumn(nRow,"지점명",orgNM3);
	}

}

/**
* 사업단/지점 정보 행삭제
**/
function btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	
	var choice_count = 0;
    for(var i = 0; i < ds_detail.getRowCount(); i++){
		
		if(ds_detail.getColumn(i,"CHK") == "1"){	
			if(!Base.isEmpty(ds_detail.getColumn(i,"파일명"))){
				alert("첨부파일이 남아있는 데이터가 있습니다. 첨부파일 삭제 후 진행하세요.");
				return;
			}
			choice_count++;
		}
		
    }
    
    if(choice_count == 0){
		ds_detail.enableevent = false;
		ds_detail.deleteRow(ds_detail.rowposition);
		ds_detail.enableevent = true;
			
		return false;
	} 
	else {
	
		for(var i=ds_detail.getRowCount(); i>= 0; i--) {
			if(ds_detail.getColumn(i,"CHK") == "1"){
				ds_detail.deleteRow(i);
			}
		}
		//for문
	}

    comSys.showMsg(choice_count+"건이 삭제되었습니다. 저장해야 완전히 반영됩니다.","Q");
	
}

// 사원찾기 / 초기화
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nSawonCD, rtn[0]);
			nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    } 
    else if(nActType == 'G'){
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(nDataset.rowposition, nSawonCD, rtn[0]);
			nDataset.setColumn(nDataset.rowposition, nSawonNM, rtn[1]);
			nDataset.setColumn(nDataset.rowposition, '사업단명', rtn[46]);
			nDataset.setColumn(nDataset.rowposition, '본부명', rtn[6]);
			nDataset.setColumn(nDataset.rowposition, '지점명', rtn[10]);
			nDataset.setColumn(nDataset.rowposition, '재직구분명', rtn[22]);
		}
    }
    else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

/**
* 지점 찾기
**/
function exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo){

	var toolTiptext = exGrid01.getCellProperty("body",e.cell,"tooltiptext");
	var nFileNM = ds_detail.getColumn(ds_detail.rowposition, "파일명");
	
	
	if(toolTiptext == "파일다운" ) {
		if (Base.isEmpty(nFileNM)){
			return;
		}
		file_download(ds_detail);
	} //파일다운
	if(toolTiptext == "지점찾기"){
	
		if(ds_detail.getRowType(e.row) <> Dataset.ROWTYPE_INSERT) return;
		
		var oArgs = {};    
		var rtn = comSys.openPopup("Insaorg::OrgList_p01.xfdl", "OrgList_2", oArgs);	
				   
		if(!Base.isEmpty(rtn)) {
		
			if(!Base.isEmpty(rtn[15])){
				alert("지점까지만 선택 가능합니다.");
				return;
			}
			
			ds_detail.setColumn(e.row, "점포코드",	rtn[0]);        
			ds_detail.setColumn(e.row, "사업단명",	rtn[12]);
			ds_detail.setColumn(e.row, "본부명",	rtn[13]);
			ds_detail.setColumn(e.row, "지점명",	rtn[14]);
		}
		return;
	}
	if(toolTiptext == "사원찾기"){
		
		if(ds_detail.getRowType(e.row) <> Dataset.ROWTYPE_INSERT) return;
	
		fn_schSawon('G',ds_detail,'사원코드','사원명')
	}
	
	if(toolTiptext == "파일첨부"){
		//사업단...승인/검토시 첨부불가
		if(gv_orgAuthCode <> '00' && gv_orgAuthCode <> '01' && gv_orgAuthCode <> '02' && gv_orgAuthCode <> '04' && ds_detail.getColumn(e.row, "진행상태") <> '01'){
		//	trace(ds_detail.getColumn(e.row, "진행상태"))
			return;
		}
		if(ds_detail.getRowType(e.row) == Dataset.ROWTYPE_INSERT){
			alert("정보 등록후 파일첨부가 가능합니다.");
			return;
		}
		
		if(!Base.isEmpty(ds_detail.getColumn(ds_detail.rowposition,"파일명"))){
			alert("기등록 파일 삭제 후 재첨부하세요.");
			return;
		}
		
		var fopendlg = new FileDialog;
		var vFile_up = fopendlg.open("file upload",FileDialog.LOAD,"%MYDOCUMENT%");

		if(vFile_up)
		{	
			var rtn = HttpObject00.upload(fv_SERVER_URL+"FILE/fileUpload_path.jsp?PATH=FILE/EduResult",FileDialog.LOAD,vFile_up,true);
			trace("파일 업로드:" + rtn );
		}
		
		return;
	}
	
	if(toolTiptext == "파일삭제"){
	
		if(ds_detail.getColumn(e.row, "진행상태") <> '01' && gv_orgAuthCode <> '00'){
			return;
		}
		if(ds_detail.getRowType(e.row) == Dataset.ROWTYPE_INSERT){
			alert("정보 등록후 파일삭제가 가능합니다.");
			return;
		}
		
		if(Base.isEmpty(ds_detail.getColumn(ds_detail.rowposition,"파일명"))) return;
		
		if(!comSys.showMsg("파일을 삭제하시겠습니까?","Q")) return;
	
		ds_file.clearData();
		
		var nRow = ds_file.addRow();
		ds_file.copyRow(nRow,ds_detail,ds_detail.rowposition);
		// transaction("del_upload_file" , fv_SERVER_URL+"FILE/fileDelete_eduResult.jsp", "input=ds_file", "", "", "fn_callback_del");
		transaction("del_upload_file" , "FSPService::FILE/fileDelete_eduResult.jsp", "input=ds_file", "", "", "fn_callback_del");
		return;
	}
	
	
}

//결과보고서업로드
function HttpObject00_onload(obj:HttpObject, e:HttpObjLoadEventInfo)
{

	if( e.errorcode == 200 ) //업로드 완료
	{

		ds_detail.setColumn(ds_detail.rowposition,"파일명",e.errormsg);
		if(!comSys.showMsg("저장하시겠습니까?","Q")) {
			alert("파일명 등록을 위해 데이터 수정 후 반드시 저장해주세요."); 
			return;
		}		
		fn_dataSave("결과","ds_detail");
	}
}

/**
* 삭제 콜백
**/
function fn_callback_del(strSvcId, nErrorCode, strErrorMsg)
{
	if( strSvcId == "del_upload_file" )
	{
		if( nErrorCode < 0 )
			alert("삭제 실패 : " + strErrorMsg);
		else {
			alert("파일삭제 완료!!!" ); 
			fn_dataSearch("결과","ds_detail");
        }    
	}
}	



function div_search_edt_eduClass_onkeyup(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode <> 13) return;
	
	fn_search();
}



function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	if(ds_list.getRowType(e.newrow) == Dataset.ROWTYPE_INSERT){
		return;
	}
	
	var nDeptCD	= fn_ogranLastVal(); // 선택한 최종조직코드
	var eduNo = ds_list.getColumn(e.newrow,"교육번호");
	var gbn = ds_list.getColumn(e.newrow,"교육대상");
	
	ds_input.setColumn(0,"점포코드",nDeptCD);
	ds_input.setColumn(0,"교육번호",eduNo);
	
	exGrid01.clear();
	ds_file.clearData();
	
	if(gbn <> '01'){
		exGrid01.formatid = 'personal';
		btn_down.enable = false;
	} else {
	
		exGrid01.formatid = 'default';
		btn_down.enable = true;
	}
	
	if(gbn == '04'){
		if(gv_orgAuthCode == '00'){
			btn_excelDtUP.visible = true;
			btn_excelDtUP2.visible = true;
		}
	}//대상자시 엑셀업로드 활성화
	else {
	
		btn_excelDtUP.visible = false;
		btn_excelDtUP2.visible = false;
	
	}
	fn_dataSearch("결과","ds_detail");
}
/**
* 파일 다운로드
**/
function exGrid01_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var toolTiptext = exGrid01.getCellProperty("body",e.cell,"tooltiptext");
	var nFileNM = ds_detail.getColumn(ds_detail.rowposition, "파일명");
	if (toolTiptext == '파일열기'){
		
		if(Base.isEmpty(nFileNM)){	
			return;
		}
		system.execBrowser(FV_DOCU_ROOT+"FILE/EduResult/" + nFileNM);
	}
	
}
function exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{	
	
	var toolTiptext = obj.getCellProperty("body",e.cell,"tooltiptext");
	var nFileNM = ds_list.getColumn(ds_detail.rowposition, "파일명");
	if (toolTiptext == '파일열기'){
		
		if(Base.isEmpty(nFileNM)){	
			return;
		}
		system.execBrowser(FV_DOCU_ROOT+"FILE/RISK/edu/" + nFileNM);
	}
}

function file_download(ds){

	
	var fileNm = ds.getColumn(ds.rowposition, "파일명");
	fv_fileDownloadPath = comSys.fileDialog("SAVE", "", fileNm);
	if(!Base.isEmpty(fv_fileDownloadPath)) {
		
		var fileCont;
		var fileNm,fileURL;
		var vfile;
		var sFilePath;
		var arr = new Array(); //여러개의 VirtualFile을 담기 위한 배열 생성
		var vFile_down = new VirtualFile();
		var strUrl;
		var folderNm; //폴더경로
		
		if (ds == ds_list){
			folderNm = "RISK/edu/"
		}
		else {
			folderNm = "EduResult/"
		}
		
		var strText = encodeURI(fileNm);
		sFilePath = fv_fileDownloadPath;// + "\\" + fileNm;
		//trace("sFilePath==>"+sFilePath);
		vFile_down.open(sFilePath , VirtualFile.openWrite );
		strUrl = FV_DOCU_ROOT+"FILE/fileDownload.jsp?file="+folderNm+ strText;
		 
		var rtn = HttpObject00.download(strUrl,vFile_down,false); 		 
		vFile_down.close();
		trace("rtn="+rtn);
		if(!rtn){
			alert("다운로드중 오류 발생");
			trace(strUrl);
			return false; 
		}
		else {
			alert("파일을 성공적으로 다운로드했습니다.");
		}
	}
}

// 보고서 일괄 다운로드
function btn_making_onclick(obj:Button,  e:ClickEventInfo)
{
	//ds_result.clearData();
	ds_file.clearData();
	if(ds_detail.rowcount == 0) {
		comSys.showMsg("조회된 항목이 없습니다.", "E");
		return;
	}
	if (ds_detail.getCaseCount("CHK == 1") <= 0) {
		comSys.showMsg("선택된 데이터가 없습니다.", "E");
		return;
	}
	fn_docu_download();
	
}


function fn_docu_download(){

	for (var i=0; i<ds_detail.getRowCount(); i++) {
		if (ds_detail.getColumn(i, "CHK") == 1){
			
			ds_input.clearData();
			
			var nDeptCD = comSys.transNullToEmpty(ds_detail.getColumn(i, "점포코드"));
			var sEduCd = comSys.transNullToEmpty(ds_detail.getColumn(i, "교육번호"));
			var nRow = ds_input.addRow();
			ds_input.setColumn(nRow ,"점포코드", nDeptCD);
			ds_input.setColumn(nRow ,"교육번호", sEduCd);
			
			fsp_clear();
			fsp_addSearch("10.metlife/risk:EduCompletionStatus_download_s", false);
			// connect the server 
			fsp_callService(
				""
				,""
				,"ds_input=ds_input"    // inDs
				,"ds_filelist=ds_output"	// outDs
				,""	// args 
				,"fn_afterDocuSearch"
				,true
				,false
				,true //비동기화
				,"" //TrId
				);
			
		}//CHK ==1
		
	} //for문종료
	fileListDownload("file");
	
}

function fn_afterDocuSearch(){
	
	for (var i=0; i<ds_filelist.getRowCount(); i++) {
		var nRow=ds_file.addRow();
		ds_file.copyRow(nRow, ds_filelist,i);
	}	
}

/*
   파일다운로드 
*/
function fileListDownload(oArgs) {

	//var nCnt = ds_file.getCaseCount("CHK == '1'");
	var sChk;
	//var fileGbn = ds_result.getColumn(0, "구분");
    
	if(ds_file.rowcount == 1) {
		var fileNm = ds_file.getColumn(ds_file.rowposition, "파일명");
		fv_fileDownloadPath = comSys.fileDialog("SAVE", "", fileNm);
	} else {
		fv_fileDownloadPath = comSys.fileDialog("FOLDER", "");
	}
	
	if(!Base.isEmpty(fv_fileDownloadPath)) {
	
		if(oArgs == "file")
		{
			//trace(ds_fileInput.saveXML());
			
			var fileCont;
			var fileNm,fileURL;
			var vfile;
			var sFilePath;
            var arr = new Array(); //여러개의 VirtualFile을 담기 위한 배열 생성
            var vFile_down = new VirtualFile();
            var strUrl;
            
			if(ds_file.rowcount == 1) { 
			
				fileNm  = ds_file.getColumn(ds_file.rowposition, "파일명");
				
				//file_view(fileURL,fileNm);
				var strText = encodeURI(fileNm);
				sFilePath = fv_fileDownloadPath;// + "\\" + fileNm;
				//trace("sFilePath==>"+sFilePath);
				vFile_down.open(sFilePath , VirtualFile.openWrite );
				strUrl = FV_DOCU_ROOT+"FILE/fileDownload.jsp?file=EduResult/"+ strText;
				 
				var rtn = HttpObject02.download(strUrl,vFile_down,false); 		 
				vFile_down.close();
				trace("rtn="+rtn);
				if(!rtn){
					alert("다운로드중 오류 발생");
					trace(strUrl);
					return false; 
				}
		
			} else {
				for(var j=0; j<ds_file.rowcount; j++) {   /// 먼제 배열에 파일 생성...
				
					fileNm  = ds_file.getColumn(j, "파일명");
					
					sFilePath = fv_fileDownloadPath + "\\" + fileNm;
					//trace("sFilePath==>"+sFilePath);
					vFile_down.open(sFilePath , VirtualFile.openWrite );
					var strText = encodeURI(fileNm);
					strUrl = FV_DOCU_ROOT+"FILE/fileDownload.jsp?file=EduResult/"+strText;
					
					 var rtn = HttpObject02.download(strUrl,vFile_down,false); 		 
					 trace("rtn="+rtn);
					 if(!rtn){
					     alert("다운로드중 오류 발생");
					     trace(strUrl);
					     return false;
					 }
					 vFile_down.close();
									
				}
			}	

			 
			trace(strUrl)
			comSys.showMsg("I0124","I"); //다운로드완료

		}
		
	}
}
// 첨부파일 파일 다운로드 후 체크
function HttpObject02_onload(obj:HttpObject, e:HttpObjLoadEventInfo)
{
	ds_input.clearData();
	ds_input.addRow();
}


//본사일괄승인
function btn_Bonsa_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_detail.rowcount == 0) {
		comSys.showMsg("조회된 항목이 없습니다.", "E");
		return;
	}
	if (ds_detail.getCaseCount("CHK == 1") <= 0) {
		comSys.showMsg("선택된 데이터가 없습니다.", "E");
		return;
	}
	
	for (var i=0; i<ds_detail.getRowCount(); i++) {
		if (ds_detail.getColumn(i, "CHK") == 1){
			ds_detail.setColumn(i, "진행상태", '03');
		}//CHK ==1
		
	} //for문종료
	
	fn_save();
}

function ds_detail_cancolumnchange(obj:Dataset, e:DSColChangeEventInfo)
{
	var today2 = Base.date.getDate();
	if(e.columnid == '교육완료일'){
		if(e.newvalue > today2){
			alert("현재보다 이후로 교육완료일을 저장할 수 없습니다.");
			return false;
		}
	
	}
}

function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_dataSave_cnt();
}
