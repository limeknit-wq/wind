/********************************************************************************
 * Name			: 사용인감관리.xfdl
 * Title		: UsesignetPgm
 * Desc			: UsesignetPgm
 * 작성자		: 손혜진
 * 작성일		: 2019.11.15
 * 변경사항		:
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

// 날짜 변수 설정
var fv_today;

var fv_regGbn = ""; //본사,사업단
var fv_deptCode  = gv_DeptCode; // 회사전체..코드
var fv_SERVER_URL =  application.services["FSPService"].url;
var fv_fileUploadURL = fv_SERVER_URL+"FILE/fileUpload_path.jsp?PATH=FILE/Ingam";
var fv_fileDelURL = fv_SERVER_URL+"FILE/fileDelete_ingam.jsp";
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
			 {code:"SY74", dsName:"ds_SY74", targetObj:div_reg.cbo_type} //인감종류
			,{code:"SY74", dsName:"ds_SY74_G", targetObj:exGrid00,bindcolumn:"인감종류"}
			,{code:"SY75", dsName:"ds_SY75", targetObj:div_reg.cbo_singo} //신고처
			,{code:"SY75", dsName:"ds_SY75_G", targetObj:exGrid00,bindcolumn:"신고처"}
		];

	//공통코드 가져오기
	gfn_comCode(param);

   
	// 밸리데이션 설정
	div_reg.edt_noEmp.valid = "required";		//관리담당자
	div_reg.cal_regDate.valid = "required";		//등록일자
	div_reg.cbo_type.valid = "required";		//인감종류
	div_reg.cbo_singo.valid = "required";		//신고처
	
	fv_today = Base.date.getDate();

	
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
 
 /**
 * 조회
 */
function fn_search()
{
	exGrid00.clear();
	ds_reg.clearData();
	
	div_reg.FileUpload001.deleteItem(0); // 삭제 
	div_reg.FileUpload001.appendItem(); // 추가(빈값) 
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode;
 	var noEmp = comSys.transNullToEmpty(div_search.edt_noEmp.value); //사원코드
	
	var nRow = ds_input.addRow();
	ds_input.setColumn(nRow,"점포코드",sCd_Dept);
	ds_input.setColumn(nRow,"사원코드",noEmp);
	
	fsp_clear();
	fsp_addSearch("insaorg:UsesignetPgm_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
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
    if(!comSys.isDsUpdateChk(ds_list) && !comSys.isDsUpdateChk(ds_reg))
    {
        comSys.showMsg("I0010","I");
        return;
    }
    
    if(ds_reg.rowcount > 0){
		
		if(Base.isEmpty(ds_reg.getColumn(0,"사원코드"))){
			alert("사원코드를 입력하세요.");
			return;
		}
		
		// 밸리데이션 체
		if(!comValid.isValid(div_reg)) return;
		
		if(ds_reg.getColumn(0,"용도_은행") == 0 && ds_reg.getColumn(0,"용도_인사") == 0 && ds_reg.getColumn(0,"용도_계약") == 0
		  && ds_reg.getColumn(0,"용도_대내") == 0 && ds_reg.getColumn(0,"용도_지배인") == 0){
		  
		  alert("용도 1개이상 선택하세요.");
		  return;
		}
		
		if(ds_reg.getColumn(0,"폐기일자") == "Y" && comSys.transNullToEmpty(ds_reg.getColumn(0,"폐기사유")) == ""){
			alert("폐기의 경우 폐기사유는 필수 값입니다.");
			return;
		}
		
		if(div_reg.FileUpload001.getValue(0) == "미등록"){
			alert("파일을 추가하세요.");
			return;
		}
		
		//저장하시겠습니까 질의
		if(!comSys.showMsg("C0001","Q")) return;
		
		var bSucc = div_reg.FileUpload001.upload(fv_fileUploadURL);
		
    }else{
		
		//저장하시겠습니까 질의
		if(!comSys.showMsg("C0001","Q")) return;
		
		fsp_clear();
		fsp_addSave(
			"insaorg:UsesignetPgm_i"	// insert
			, "insaorg:UsesignetPgm_i"	// update
			, "insaorg:UsesignetPgm_d"	// delete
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
			,""// args 
			,"fn_afterSave"
			,false
		);
	}
}


/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	
	if(ds_reg.rowcount <> 0){
		if(!comSys.showMsg("현재 입력중인 데이터가 있습니다. 확인시 입력이 초기화됩니다.","Q")) return;
    }
    
    ds_reg.clearData();
	div_reg.FileUpload001.deleteItem(0); // 삭제 
	div_reg.FileUpload001.appendItem(); // 추가(빈값) 
    
	//기본값 셋팅
	var nRow = ds_reg.addRow();
	
	ds_reg.setColumn(nRow,"등록일자",fv_today);
	ds_reg.setColumn(nRow,"동의서제출","Y");
	ds_reg.setColumn(nRow,"인감파일명","미등록");
	ds_reg.setColumn(nRow,"신고처","본사");
	
	ds_reg.setColumn(nRow,"용도_은행",0);
	ds_reg.setColumn(nRow,"용도_인사",0);
	ds_reg.setColumn(nRow,"용도_계약",0);
	ds_reg.setColumn(nRow,"용도_대내",0);
	ds_reg.setColumn(nRow,"용도_지배인",0);
	                         
	
}

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{	
	div_reg.FileUpload001.deleteItem(0); // 삭제 
	div_reg.FileUpload001.appendItem(); // 추가(빈값) 
	
	ds_reg.enableevent = false;
	ds_reg.deleteRow(ds_list.rowposition);
	ds_reg.enableevent = true;
	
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

	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		
		var sPath = system.convertRealPath("%MYDOCUMENT%");	
		var sheetName = "사용인감관리";
		var objExport = new ExportObject();
		var FileDialog_excel = new FileDialog; 
		var sFilter = "Excel 통합문서 (*.xlsx)|*.xlsx|Excel 97 - 2003 통합문서 (*.xls)|*.xls"; 
		FileDialog_excel.filter = sFilter; 
		FileDialog_excel.defaultextension = true; 
		
		var objVFile = FileDialog_excel.open("파일저장", FileDialog.SAVE,sPath,sheetName); 
		if( objVFile == undefined ) return; 
		
		var fileName = objVFile.filename;
		
		objExport.exporttype = ExportTypes.EXCEL;
			
		objExport.activepagename = sheetName;	
		objExport.exportfilename = fileName;
		
		objExport.exportopenmode = "overwrite";
		var ret = objExport.addExportItem(ExportItemTypes.GRID, exGrid00, sheetName+"!A1","","","","","image");
		objExport.export();
		objExport.clear();
		objExport = null;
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
function fn_afterSave(ErrorCode, ErrorMsg) 
{

	if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]); 
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

/**
* 저장 콜백
*/
function fn_callback_db(ErrorCode, ErrorMsg, TrId)
{
	if( TrId == "save_upload" )
	{
		if( ErrorCode < 0 )
			alert("업로드 실패","사용인감등록","error");
		else {
			confirm("     저장 완료!!!","사용인감등록","default" ); 
			fn_search();
        }    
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
			fn_search();
        }    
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
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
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
* 그리드 사원찾기
*/
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltipStr = obj.getCellProperty("body",e.col,"tooltiptext");
	
	if(tooltipStr == "사원"){
		
		fn_schSawon("G",ds_list);
		return;
	}
	
	if(tooltipStr == "인감등록"){
		fn_ignetReg(e.row);
	}
}

/**
* 사원찾기 / 초기화
*/
function fn_schSawon(objDiv:Div) {
	
	var oArgs = {};
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
	

	objDiv.edt_noEmp.value = "";
	objDiv.edt_nmEmp.value = "";
	
	if(Base.isEmpty(rtn)) return;
	
	objDiv.edt_noEmp.value = rtn[0];
	objDiv.edt_nmEmp.value = rtn[1];
	
}

/**
* 조회조건 - 사원찾기버튼
**/
function div_search_btn_empSch_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon(div_search);
}

/**
* 사원 초기화
**/
function fn_empReset(obj:Button,  e:ClickEventInfo)
{
	obj.value = "";
	obj.value = "";
}

/**
* 입력 - 사원찾기버튼
**/
function Div00_btn_empSch_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_reg.rowcount == 0){
		alert("행추가버튼 클릭 후 진행 하세요.");
		return;
	}
	fn_schSawon(div_reg);
}

/**
* 파일추가
**/
function Div01_FileUpload001_onfindclick(obj:FileUpload,  e:FileUploadItemEventInfo)
{
	if(ds_reg.rowcount == 0){
		alert("행추가버튼 클릭 후 파일 추가 하세요.");
		return false;
	}
}

/**
* db 저장
**/
function Div01_FileUpload00_onload(obj:FileUpload,  e:FileUploadLoadEventInfo)
{
	if( e.datasets == null )
	{
		alert("업로드 실패");
// 		trace(e.errorcode);
// 		trace(e.errormsg);
		div_reg.FileUpload001.deleteItem(0); // 삭제 
		div_reg.FileUpload001.appendItem(); // 추가(빈값) 
		return false;
		
	} else {
		//alert("업로드 성공");
		//trace(e.datasets[0].saveXML());
		
		//업로드 성공 후 받은 데이터셋에서 해당 파일의 파일명을 데이터셋에 저장.
		//ds_uploadresult.setColumn(0,"fileName",e.datasets[0].getColumn(0,"fileName"));
		//Ds_Del.setColumn(0,"FileNm",e.datasets[0].getColumn(0,"fileName"));
		
		// 업로드 내용 디비에 저장처리..
		var fname = e.datasets[0].getColumn(0,"fileName");
		var fsize = e.datasets[0].getColumn(0,"fileSize");
		var ftype = e.datasets[0].getColumn(0,"fileType");
		
		ds_reg.setColumn(0,"인감파일명",fname);

		fn_dataSave("I","save_upload");
		
	}	
}

/**
* 파일정보 db저장
**/
function fn_dataSave(gbn,trId){
	
	fsp_clear();
 	fsp_addMulti("insaorg:UsesignetPgm_i", "", 0,"", 0, "N");

	// 서버 호출 
	fsp_callService(
		""
		,""
		,"ds_input=ds_reg:U" 	// inDs
		,""	// outDs
		,"" // args 
		,"fn_callback_db"
		,false
		,false
		,false
		,trId
	);
}

/**
* 파일삭제
**/
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_delFile.clearData();
	
	var mngNo = ds_list.getColumn(ds_list.rowposition,"관리번호");
	if(!comSys.showMsg("관리번호: "+mngNo+"의 데이터 및 파일을 삭제하시겠습니까?","Q")) return;
	
	var nRow = ds_delFile.addRow();
	ds_delFile.copyRow(nRow,ds_list,ds_list.rowposition);
	ds_delFile.setColumn(nRow,"체크","1");
	
	ds_list.updatecontrol = false;
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
	ds_list.updatecontrol = true;
	
	transaction("del_upload_file" , fv_fileDelURL, "input=ds_delFile", "", "", "fn_callback_del");
}
