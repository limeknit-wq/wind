/********************************************************************************
 * Name			: 
 * Title		: 현장점검이력관리
 * Desc			: 
 * 작성자		: J.Y.KANG
 * 작성일		: 2022.01.04
 * 변경사항	:  
 *******************************************************************************/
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

var FV_DOCU_ROOT = application.services["FSPService"].url; //첨부파일경로

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo){
	gfn_loadForm(obj);
	
	//공통코드 설정
	var param = [
				{code:"OG25",	dsName:"ds_org", selecttype:"A", targetObj:div_search.cbo_cdAuthority}	// 조직
				,{code:"RM412", dsName:"ds_RM412",selecttype:"A",targetObj:div_search.cbo_TestType} //검사종류
				,{code:"RM413", dsName:"ds_RM413",selecttype:"A",targetObj:div_search.cbo_TestAgency} //검사기관
				
				// bindcolumn 그리드의 어느 컬럼에 innerdataset에 바인딩 할 건지 지정				
				,{code:"RM412",	dsName:"ds_RM412_G",targetObj:exGrid00, bindcolumn:"검사종류"}	// 검사종류
				,{code:"RM413",	dsName:"ds_RM413_G",targetObj:exGrid00, bindcolumn:"검사기관"}	// 검사기관
				,{code:"RM411",	dsName:"ds_RM411",	targetObj:exGrid00, bindcolumn:"진행상태"}	// 진행상태
				,{code:"RM414",	dsName:"ds_RM414",	targetObj:exGrid00, bindcolumn:"대상단위"}	// 대상단위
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
function fn_search(){ 

	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.

	var formToDt =  div_search.cp_periodMonthCal00.getData(); //등록년월
	var swCode = comSys.transNullToEmpty(div_search.edt_sawon_cd.value); //관련사원코드
	var testType = comSys.transNullToEmpty(div_search.cbo_TestType.value);  //검사종류
	var testAgency = comSys.transNullToEmpty(div_search.cbo_TestAgency.value); //검사기관
	var progress01 = comSys.transNullToEmpty(div_search.CheckBox00.value); //진행상태_검사중
	var progress02 = comSys.transNullToEmpty(div_search.CheckBox02.value); //진행상태_검사완료
	var progress03 = comSys.transNullToEmpty(div_search.CheckBox01.value); //진행상태_개선요구
	
	
 	ds_input.clearData();
	var nRow = ds_input.addRow();
	
	ds_input.setColumn(nRow,"점포코드",sCd_Dept);
	ds_input.setColumn(nRow,"시작일자",formToDt[0]);
	ds_input.setColumn(nRow,"종료일자",formToDt[1]);
	ds_input.setColumn(nRow,"관련사원코드",swCode);
	ds_input.setColumn(nRow,"검사종류",testType);
	ds_input.setColumn(nRow,"검사기관",testAgency);
	ds_input.setColumn(nRow,"진행상태_검사중",progress01);
	ds_input.setColumn(nRow,"진행상태_검사완료",progress02);
	ds_input.setColumn(nRow,"진행상태_개선요구",progress03);
	

/*
 * 호출 로직
 */
	fsp_clear();
	fsp_addSearch(gv_fspGroup+"P_RiskContractCheckListRank_s", false);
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
*저장
*/

function fn_save(obj:Button,  e:ClickEventInfo)
{
		//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");
        return;
    }
    
    //밸리데이션 체크
   
   if(!comValid.isValid(exGrid00)) return;
  
    //저장하시겠습니까 질의
    if(!comSys.showMsg("C0001","Q")) return;
    {
		 
		fn_dataSave("저장");
	}
}


function fn_dataSave(workGbn){
	
	fsp_clear();
	fsp_addSave(
		  gv_fspGroup+"P_RiskContractCheckListRank_iu"	// insert
		, gv_fspGroup+"P_RiskContractCheckListRank_iu"	// update
		, gv_fspGroup+"P_RiskContractCheckListRank_d" // delete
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
		,""	  // outDs
		,""    	// args 
		,"fn_afterSave"
		,false
		,false
		,false
		,workGbn
	);
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/


/*
*조회콜백
*/

function fn_afterSearch(ErrorCode, ErrorMsg,Trid){
	if(ErrorCode <>0){
		comSys.showMsg("E0002","E",["조회"]);
		return;
	}
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list); //조회건수 표시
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

// 요청서류 파일 삭제 처리 콜백
function fn_callback_fileDel2(strSvcId, ErrorCode, ErrorMsg) {
	var nRow = ds_list.rowposition;

	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "E", [ErrorMsg]);
	} else {
		ds_list.setColumn(ds_list.rowposition, "서류첨부명",'');
		ds_list.setColumn(ds_list.rowposition, "서류첨부경로",'');
		
		fn_dataSave("서류첨부삭제");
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
		
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);

		if(!Base.isEmpty(rtn)) {
			var nRow = nDataset.rowposition;
			nDataset.setColumn(nRow, "대상_사업단", rtn[45]);
			nDataset.setColumn(nRow, "대상_사업단명", rtn[46]);
			nDataset.setColumn(nRow, "대상_본부", rtn[5]);
			nDataset.setColumn(nRow, "대상_본부명", rtn[6]);
			nDataset.setColumn(nRow, "대상_지점", rtn[9]);
			nDataset.setColumn(nRow, "대상_지점명", rtn[10]);
			nDataset.setColumn(nRow, "사원코드", rtn[0]);
			nDataset.setColumn(nRow, "사원명",	rtn[1]);
			nDataset.setColumn(nRow, "위촉일자",	rtn[19]);
			nDataset.setColumn(nRow, "해촉일자",	rtn[20]);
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
	fn_schSawon("I", ds_input, "관련사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "관련사원코드", "사원명");
} 

/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	    
 	var nRow; 
		nRow = ds_list.addRow();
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

function fn_excel(obj:Button,  e:ClickEventInfo)
{
 	if(!comSys.showMsg(" 엑셀 다운로드 작업을 진행하시겠습니까?","Q"))return;
 	
 	comSys.exportExcel2(exGrid00, "","현장점검이력관리("+today+")",false);   
}


function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var colIdx = obj.getBindCellIndex("body","대상_지점명");
	
// 	alert("선택한 col==> "+e.col);
// 	alert("지점이 바인딩된 col==> "+colIdx)
// 	
	if(e.cell == colIdx+1 ){
		//alert("실행됏다");	
		var oArgs;
		var rtn = comSys.openPopup("Insaorg::OrgList_p02.xfdl", "OrgList_p02", oArgs);
		
		if(!Base.isEmpty(rtn)) {
			ds_list.setColumn(ds_list.rowposition, "대상_사업단", rtn[0]);
			ds_list.setColumn(ds_list.rowposition, "대상_사업단명", rtn[1]);
			ds_list.setColumn(ds_list.rowposition, "대상_본부", rtn[2]);
			ds_list.setColumn(ds_list.rowposition, "대상_본부명", rtn[3]);
			ds_list.setColumn(ds_list.rowposition, "대상_지점", rtn[4]);
			ds_list.setColumn(ds_list.rowposition, "대상_지점명", rtn[5]);

		}
		return;
	}
	
	colIdx = obj.getBindCellIndex("body","사원코드");
	
	if(e.cell == colIdx+1 ){
		//alert("실행됏다");	
		fn_schSawon("G", ds_list);
		return;
	}
	
	var tooltiptxt = obj.getCellProperty("body",e.col,"tooltiptext");


	if(tooltiptxt == "파일첨부" && gv_orgAuthCode == '00'){
		
		if(ds_list.getRowType(e.row) == Dataset.ROWTYPE_INSERT){
			alert("정보 등록후 파일등록이 가능합니다.");
			return;
		}
		if(!Base.isEmpty(ds_list.getColumn(ds_list.rowposition,"서류첨부명"))){
			alert("기등록 파일 삭제 후 재첨부하세요.");
			return;
		}
		
		if(!comSys.showMsg("서류첨부를 하시겠습니까?","Q")) return;

		var objFileList	= PdfFileDialog.open("File Upload", FileDialog.MULTILOAD, "%MYDOCUMENT%");
		var filePath	= "";
		var fileName	= "";
		
		// 파일 첨부를 취소한 경우
		if(Base.isEmpty(objFileList)) {
			return;
		}
		
		for(var i = 0; i < objFileList.length; i++) {
			filePath	= objFileList[i].fullpath;
			fileName	= objFileList[i].filename;
			
			if(!Base.isEmpty(fileName)) {
				var vFile_up = new VirtualFile(filePath, VirtualFile.openBinary);
			
				try {
					if(vFile_up) {
                        this.setWaitCursor(true);
						
						var rtn = HttpObject01.upload(FV_DOCU_ROOT+"FILE/fileUpload.jsp?PATH=FILE/RISK/checkList&FILE=" + fileName, FileDialog.LOAD, vFile_up, true);
					}
				} catch(ex) {
					trace(" 파일 업로드 오류");
					 this.setWaitCursor(false);
				}
			}
			
			break;
		}
		return;
	}
	
	var nFileNM = ds_list.getColumn(ds_list.rowposition,"서류첨부명");
	
	if(tooltiptxt == "파일삭제" && gv_orgAuthCode == '00') {
	
	
		if(ds_list.getRowType(e.row) == Dataset.ROWTYPE_INSERT){
			alert("정보 등록후 파일삭제가 가능합니다.");
			return;
		}
		
		//trace(nFileNM)
		if(!Base.isEmpty(nFileNM)) {
			if(comSys.showMsg("자료를 삭제하시겠습니까?\n삭제 후에는 복구가 불가능합니다.", "Q")) {
				transaction("fileDel"
					, FV_DOCU_ROOT+"FILE/fileDelete.jsp?PATH=FILE/RISK/checkList" + nFileNM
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
	
	if(tooltiptxt == "파일다운" ) {
	
		
		if (Base.isEmpty(nFileNM)){
			alert("내려받을 자료가 없습니다.");
			return
		}
		file_download(ds_list);
	} //파일다운

}

// 첨부파일 파일 서버에 업로드 후 체크
function HttpObject01_onload(obj:HttpObject, e:HttpObjLoadEventInfo) {
	this.setWaitCursor(false);
	
	if(e.errorcode == 200) { // 업로드 완료
		var nRow = ds_list.rowposition;
		
		ds_list.setColumn(nRow,	"서류첨부명"	,	e.errormsg);
		ds_list.setColumn(nRow,	"서류첨부경로",	FV_DOCU_ROOT+"FILE/RISK/checkList/" + e.errormsg);
		fn_dataSave("서류첨부");
	} else {
		comSys.showMsg("첨부 파일 등록 오류가 발생했습니다.\n" + e.errormsg, "I");
	}
}


//파일다운로드
function file_download(ds){

	
	var fileNm = ds.getColumn(ds.rowposition, "서류첨부명");
	var fileDownloadPath = comSys.fileDialog("SAVE", "", fileNm);
	if(!Base.isEmpty(fileDownloadPath)) {
		
		var fileCont;
		var fileNm,fileURL;
		var vfile;
		var sFilePath;
		var arr = new Array(); //여러개의 VirtualFile을 담기 위한 배열 생성
		var vFile_down = new VirtualFile();
		var strUrl;
		var folderNm; //폴더경로
		
		if (ds == ds_list){
			folderNm = "RISK/checkList/"
		}
		
		var strText = encodeURI(fileNm);
		sFilePath = fileDownloadPath;// + "\\" + fileNm;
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