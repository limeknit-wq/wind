/********************************************************************************
 * Name			: SawonCertF.xfdl
 * Title		: FC인사양식
 * Desc			: 
 * 작성자		: 박지영
 * 작성일		: 2020.03.11
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var FV_DOCU_ROOT = application.services["FSPService"].url; //첨부파일경로
var fv_viewMode = true;
var fv_bigo_before = "";
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);

	//라디오버튼
	fn_mkRadio();
	
	cp_multiFileUpDown_newFP_file00.fn_init();
	fn_webEditor();
}  


/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
    
}
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
//생보 가져오기
function fn_genDate(){
	fsp_clear();
	fsp_addSearch("insaorg:SawonCertF_code_s1", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_insureCode=ds_output"	// outDs
		, ""
		, ""
		, true
	);
}

//손보 가져오기
function fn_genDate2(){
	fsp_clear();
	fsp_addSearch("insaorg:ExtUpSayoungF_s2", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_insureCode00=ds_output"	// outDs
		, ""
		, ""
		, true
	);
}

//당사양식 가져오기
function fn_genDate3(){
	fsp_clear();
	fsp_addSearch("insaorg:SawonCertF_code_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_insureCode01=ds_output"	// outDs
		, ""
		, ""
		, true
	);
}

//첨부파일 목록 조회 (버튼 클릭에 따라)
function fn_getFiles(FPID) //보험사코드
{
	fsp_clear();
	fsp_addSearch("insaorg:SawonCertF_rdo_S1", false); 
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_file=ds_output"	// outDs
		,"isCode="+FPID // args 
		,"fn_afterSearch"
		,true
	);
}

               
//첨부파일 저장
function fn_save_file(rdoVal){
// 	if (Base.isEmpty(ds_file.getColID(7))){
// 		ds_file.addColumn("NOEMP", "string");
// 		ds_file.setColumn(ds_file.rowposition, "NOEMP", pv_sEmpCd);
// 	}
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
 	if(!comSys.isDsUpdateChk(ds_file))
 	{
 		comSys.showMsg("I0010","I");
 		return;
 	}

	//저장하시겠습니까 질의
	if(comSys.showMsg("C0001","Q"))
	{			
		if(comSys.isDsUpdateChk(ds_file)){
			var sSaCode = rdoVal;
			var sGbnCode = "Insa/FCinsa";
			var sRegSaCode = gds_userInfo.getColumn(0,"NO_EMP");
			
			fnc_Upload(sSaCode, sGbnCode,sRegSaCode);
		}
	}
}

//메모조회
function fn_memo(rdoVal)
{
	fsp_clear();
	fsp_addSearch("insaorg:SawonCertF_s", false);
	
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,"보험사코드="+rdoVal  // args 
		,"fn_afterSearch_memo"
		,true
	);
}


//메모저장
function fn_save(obj:Button,  e:ClickEventInfo)
{
	if(ds_list.rowposition < 0){
		alert("선택된 양식이 없습니다.");
		return;
	}

	if(fv_viewMode){
		alert("편집상태에서 저장이 가능합니다.");
		return;
	}
	
	var bigo = Div_webEditor.cp_webEditor00.getData();
	
	bigo = bigo.replace("<P></P>","");
	bigo = bigo.replace("<P>&nbsp;</P>","");
	
	if( bigo == fv_bigo_before && (Base.isEmpty(bigo) || bigo == "<P></P>" || bigo == "<P></P><P></P>")){
		alert("입력된 내용이 없습니다.");
		return;
	}
	
    var rdoVal;

	if(rdoSangBo.value != ""){
		rdoVal=rdoSangBo.value;
	} else if(rdoSonBo.value != ""){
		rdoVal=rdoSonBo.value;
	} else if(rdo_format.value != ""){
		rdoVal=rdo_format.value;
	}
	
	ds_list.setColumn(0, "보험사코드", rdoVal);
	ds_list.setColumn(0, "비고", bigo);
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)){
        comSys.showMsg("I0010","I");
        return;
    }
	
	// 저장 확인 메세지
	if(!comSys.showMsg("C0001","Q")) return;

	fsp_clear();
	fsp_addSave(
		"insaorg:SawonCertF_iu"	 // insert
		, "insaorg:SawonCertF_iu" // update
		, "" // delete 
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
		,"fn_afterSave"
		,false
	);
}

/**
* 에디트 편집
**/
function btn_05_onclick(obj:Button,  e:ClickEventInfo)
{
	fv_viewMode = !fv_viewMode;
	
	fn_webEditor();
	
}
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg)
{	 
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_file);
}

function fn_afterSearch_memo(ErrorCode, ErrorMsg)
{	 
	if(ds_list.rowcount < 1){
		ds_list.addRow();
	}
	
	fv_viewMode = true;
	fn_webEditor();
}


/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
	var rdoVal;
	if(ErrorCode > -1) 
	{
		if(rdoSangBo.value != ""){
			rdoVal=rdoSangBo.value;
		} else if(rdoSonBo.value != ""){
			rdoVal=rdoSonBo.value;
		} else if(rdo_format.value != ""){
			rdoVal=rdo_format.value;
		}
		
        comSys.showMsg("I0004","I");
        fn_memo(rdoVal);
    }
}

function fn_callback2( svcID, nCD , sMSG)
{
 	if (nCD < 0 )
	{
		alert("실패");
		return;
	}
	 
	if (svcID == "Del")
	{
		
		//ds_file.load(true,false);
		for(var i=ds_file.rowcount-1; i > -1; i--) {		
			sChk = ds_file.getColumn(i,"CHK");

			if(sChk == "1") {		
				ds_file.enableevent = false;	 
				ds_file.deleteRow(i);		
			    ds_file.enableevent = true;
			}			
		}
		
		alert(sMSG);  	
	}
		
	if (svcID == "Del_All")  // 글전체삭제시....
	{
		// alert(sMSG);
		alert("  삭제 되었습니다."); // 게시판 글만 저장시...			  
	}
 }
 

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
* webEditor 생성
**/
function fn_webEditor()
{
	var DivID = Div_webEditor.removeChild("cp_webEditor00");
	if (DivID) { DivID.destroy(); }
	var PageView = new Div("cp_webEditor00",0,0,552,280);
	PageView.url="composite::cp_webEditor.xfdl";
	Div_webEditor.addChild("cp_webEditor00",PageView);
	PageView.show();
	PageView.positiontype = "position2";
	PageView.position2.left = 0;
	PageView.position2.top = 0;
	PageView.position2.bottom = 0;
	PageView.position2.right = 0;
	PageView.sendToBack();
	PageView.visible = true;
	
	Div_webEditor.cp_webEditor00.setViewMode(fv_viewMode);
	var bigo = comSys.transNullToEmpty(ds_list.getColumn(0,"비고"));
	Div_webEditor.cp_webEditor00.setData(bigo);
	fv_bigo_before = bigo;
}

function fn_mkRadio(){
	fn_genDate();
 	fn_genDate2();
 	fn_genDate3();
}

function get_rdoData(rdoVal)
{
	ds_file.clearData();
	fn_getFiles(rdoVal);
}

/**
* 파일삭제
**/
function fileDelete(sType) {
	
	var nCnt = ds_file.getCaseCount("CHK == '1'");
	var sChk;
	
	if(nCnt == 0) {
		comSys.showMsg("I0010","I");
		return;
    }
    
// 	transaction("Del"
// 				, FV_DOCU_ROOT+"FILE/multi_filedelete_FCinsa.jsp"
// 				, "input=ds_file" //in
// 				, ""			  //out
// 				, ""			  //트랜잭션을 위한 인자값
// 				, "fn_callback2"); // 콜백
				
	transaction("Del"
				, "FSPService::FILE/multi_filedelete_FCinsa.jsp"
				, "input=ds_file" //in
				, ""			  //out
				, ""			  //트랜잭션을 위한 인자값
				, "fn_callback2"); // 콜백
	
}


/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
//라디오 버튼 클릭 될 때 마다 변경
function rdoSangBo_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	rdoSonBo.value = "";
	rdo_format.value = "";
	
	var rdoVal = obj.value;  	
	// 클릭한 보험사 서류가져오기..
	get_rdoData(rdoVal);
	fn_memo(rdoVal);
	Static00.text = "( "+obj.text+" )";
}

function rdoSonBo_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	rdoSangBo.value = "";
	rdo_format.value = "";
	
	var rdoVal = obj.value; 
	get_rdoData(rdoVal);
	fn_memo(rdoVal);
	Static00.text = "( "+obj.text+" )";
}

function rdo_format_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{	
	rdoSangBo.value = "";
	rdoSonBo.value = "";
	
	var rdoVal = obj.value; 
	get_rdoData(rdoVal);
	fn_memo(rdoVal);
	Static00.text = "( "+obj.text+" )";
}


//파일첨부
function btn_addFile2_onclick(obj:Button,  e:ClickEventInfo)
{ 
	cp_multiFileUpDown_newFP_file00.fileInfoSet();
}

//파일삭제
function btn_delFile_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_file.findRow("CHK",1) < 0){
		alert("선택된 파일이 없습니다.");
		return;
	}

	if(comSys.showMsg(" 체크된 첨부파일이 바로(완전히) 삭제됩니다. 삭제하시겠습니까?","Q")){ 
		fileDelete("D");
	}
}

//저장버튼 클릭
function btn_save_onclick(obj:Button,  e:ClickEventInfo)
{
	var rdoVal;
	var codeGbn;
	if(ds_file.rowcount < 1){
		comSys.showMsg("업로드 된 서류가 없습니다. 저장시 서류업로드 필수","I");
		return;
	}

	if(rdoSangBo.value != ""){
		rdoVal=rdoSangBo.value;
	} else if(rdoSonBo.value != ""){
		rdoVal=rdoSonBo.value;
	} else if(rdo_format.value != ""){
		rdoVal=rdo_format.value;
	}
	fn_save_file(rdoVal);
}




//================ 파일 업로드 시작 =====================
/**
 * 신규로 파일업로드가 발생하는지 여부 체크
**/
function fn_chkFileUpload()
{
    var nCnt = 0;
    var bRtn = false;
    for(var i=0; i<ds_file.rowcount; i++)
    {
        if(ds_file.getRowType(i) == Dataset.ROWTYPE_INSERT)
        {
            nCnt++;
        }
    }
    
    bRtn = (nCnt > 0) ? true : false;
    
    return bRtn;
}

function fnc_Upload(saCode,gbnCode,regSaCode){ //보험사코드, 코드분류, 등록사원코드, 코드구분(보험사/당사양식)
	var arrVFile = null; //초기화
	arrVFile = new Array();
	var objVirtualFile;  
	var strFileNm;	
	var cnt = 0;
	
	if (ds_file.rowcount ==0 ){ 	        
		alert(" 저장할 파일이 없습니다."); 	
		
		return; 
	}
	
	if(ds_file.rowcount > 0 && ds_file.getCaseCount("CHK==true")<1){
		alert("파일 선택이 되지 않았습니다.");
		return; 
	}
	
	var objHttpObject = new HttpObject();
	objHttpObject.onload.setHandler(gfn_httpObject_onload);
	
	for(var i=0; i<ds_file.rowcount; i++)
	{
		if( ds_file.getColumn(i,"CHK") == true) { 
			var nRowType = ds_file.getRowType(i);
			//trace("RowType==>"+nRowType);
			if (nRowType > 1){  // 추가되거나 수정된건만...
				objVirtualFile = new VirtualFile(); 
				strFileNm = ds_file.getColumn(i,"FILE_URL")
			
				//파일의 경로가 "내문서" 폴더인지를 체크하여 분기 처리함. 
				if( strFileNm.indexOf(system.convertRealPath("%DOCUMENT%"))) {
					fn_MoveFile(strFileNm); //내문서 경로가 아닌 경우 파일을 내문서내의 temp로 폴더로 복사함.
					strFileNm = system.convertRealPath("%DOCUMENT%")+"temp\\"+ fn_getFileName(strFileNm);
				}			

			objVirtualFile.open(strFileNm, VirtualFile.openRead| VirtualFile.openBinary);
			arrVFile[cnt] = objVirtualFile; //VirtualFile을 배열에 저장함. 
			cnt++;
			
			}	
		}
	}
	
	if(cnt > 50 ) {
     alert("      최대 업로드 갯수는 50개 입니다.!");
     return false;
    }
    
	ProgressBar00.visible=true;
	ProgressBar00.pos = 0;
	
	objHttpObject.onstatus.setHandler(gfn_objHttpObject_onstatus);
	
	
	if(arrVFile.length > 0 ) {
		var strPath = gbnCode;
		var strUrl = FV_DOCU_ROOT+"FILE/multi_fileupload.jsp?cmpNam="+gv_DB
						+"&saCode="+saCode+"&gbnCode="+gbnCode+"&regSaCode="+regSaCode;
		var rtn = objHttpObject.upload(strUrl,FileDialog.LOAD, arrVFile,true);
	    
	    trace("rtn:"+rtn+ " " + strUrl);
	}
	else {
	     return;
	}
	for(var j=0; j<arrVFile.length; j++){	
		arrVFile[j].close(); //VirtualFile을 close처리
	}	
}


// 파일업로드후 처리...
function gfn_httpObject_onload(obj:HttpObject, e:HttpObjLoadEventInfo) 
{
	trace("onload >> " + e.errorcode + "/"+ e.errormsg ); 	
	var rdoVal;
	
	if(e.errorcode == 200 || e.errorcode == 0) {		
		ProgressBar00.pos = 100;
	} 
		
	if( e.errorcode == 0 ) //업로드 완료
	{
		alert(" 저장 되었습니다."); // 게시판 글만 저장시..
		ProgressBar00.visible=false;
		
		if(rdoSangBo.value != ""){
			rdoVal=rdoSangBo.value;
		} else if(rdoSonBo.value != ""){
			rdoVal=rdoSonBo.value;
		} else if(rdo_format.value != ""){
			rdoVal=rdo_format.value;
		}
		fn_getFiles(rdoVal);
		
		return false; 
		
	}
	if( e.errorcode == 500 ) //업로드 실패...
	{
		alert("   파일 업로드를 완료하지 못했습니다.! ");
		return false;
	}
	if( e.errorcode < 0) //업로드 실패...
	{
		alert("   체크된 파일 중 이미 저장된 파일이 있습니다. ");	
		ProgressBar00.visible=false;
		return false;
	}
	if( e.errormsg == "Success_dwn" ) //다운로드 완료
	{
		alert("download success ");
	}
}


//파일 옮기기 (내문서가 아닐 경우 temp 폴더로 옮김)
function fn_MoveFile(filenm)
{
	fn_ChkFolder();
	
	var DownObj;
	var objExt = new ExtCommon;
	DownObj = objExt.readFile(system.convertRealPath(filenm), "OBJ");
	objExt.writeFile(system.convertRealPath("%DOCUMENT%")+"\\temp\\"+ fn_getFileName(filenm), DownObj);			
}

//내문서경로에 temp폴더 존재여부 체크하여 생성함
function fn_ChkFolder()
{
	var bChk = VirtualFile.isExist(system.convertRealPath("%DOCUMENT%")+"temp\\");	
	if( !bChk )	
		VirtualFile.createDirectory(system.convertRealPath("%DOCUMENT%")+"temp\\",true);
}

//파일명 구하기
function fn_getFileName(strPath){
	var i_idx = strPath.lastIndexOf('\\') + 1;
	var strFileName = "";
	
	if (i_idx > 0) 
		strFileName = strPath.substr(i_idx);

	return strFileName;
}


function gfn_objHttpObject_onstatus(obj:HttpObject, e:HttpObjStatusEventInfo)
{ 
	ProgressBar00.pos = e.status;
	updateWindow();
}

/**
 * 파일다운로드 버튼 이벤트
 */
function btn_downFile_onclick(obj:Button,  e:ClickEventInfo)
{
	// cp_multiFileUpDown_newFP_file00.fileDownload("file");
	cp_multiFileUpDown_newFP_file00.fileDownloadDirect("file");
}

///////  파일 업로드 END ///////////////////////////////////////////////////////////////////////////

