/********************************************************************************
 * Name			: MainImageManage.xfdl
 * Title		: 메인이미지관리
 * Desc			: 메인이미지관리
 * 작성자		: 박지영
 * 작성일		: 2020.01.31
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var rdoVal1; 
var rdoVal2; 
var gv_prcNo='';  // 전역 : 매칭정보..일련번호
var gv_rowNo;     // 전역 : 작업 RowNumber 

var gv_EmpCode     = gds_userInfo.getColumn(0,'사원명');

var fV_SERVER_URL 	=  application.services["FSPService"].url;
var fv_fileURL		= fV_SERVER_URL+"FILE/Upload/test_insafile/"; 
var fv_fileDelURL 	= fV_SERVER_URL+"FILE/Upload/filedelete_images.jsp?cmpNam="+gv_DB
var fv_today = Base.date.getDate();// gds_date.getColumn(0,"현재일자");
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	fn_search();
} 

/**
 * 조회
 */
function fn_search()
{	
	fsp_clear();
	fsp_addSearch("10.metlife/company:MainImageManage_s",  false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_list=ds_output" //outDs
		,""
		,"fn_afterSearch"
		,false
	);
}


/**
* 신규
**/
function fn_new()
{
	var nRow = ds_list.addRow();
	ds_list.setColumn(nRow,"게시시작일자",fv_today);
	ds_list.setColumn(nRow,"게시종료일자","99991231");
	ds_list.setColumn(nRow,"순서",0);
	Static02.background = "";
	
	ds_list00.clearData();
	ds_list00.addRow();
}

/**
* 삭제
**/
function fn_delete(obj:Button,  e:ClickEventInfo)
{
	if(ds_list00.rowcount == 0){ 
		alert("삭제할 서류를 선택하세요.");
		return;
	}
	var rowType = ds_list.getRowType(ds_list.rowposition);
	
	if(rowType == Dataset.ROWTYPE_INSERT){
		ds_list.deleteRow(ds_list.rowposition);	//행삭제
		return;
	}
	
	if(!comSys.showMsg("C0002","Q")) return;
	
	fn_dataSave("D","save_del");

}

/**
* 저장
**/
function fn_save(){

    if(!Div00.edt_Cnm_sawon02.value){
       alert("제목을 입력하세요 !");
       Div00.edt_fname.setFocus();
       return false;
    }
     
    if(!Div00.FileUpload001.value){
       alert("    업로드할 파일을 입력하세요 !");
       Div00.FileUpload00.setFocus();
       return false;
    } 
    
    if(!comSys.showMsg("C0001","Q")) return;
    
    var strPath = "FILE/Images/MainImg";
    
    // 여기서는 업로드만 처리...  
    var strUrl = fV_SERVER_URL+"FILE/fileUpload.jsp?PATH="+strPath;
    trace(strUrl);
	var bSucc = Div00.FileUpload001.upload(strUrl);
	
}
function fn_dataSave(gbn,trId){
	
	if (gbn == 'D'){
		
		transaction("del_upload_file" , fv_fileDelURL, "input=ds_list00", "", "", "fn_callback_del_db");
	
	}
	else if (gbn == 'IU'){
		fsp_clear();
		fsp_addMulti("10.metlife/company:MainImageManage_iud", "", 0,"", 0, "N");

		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_list00" 	// inDs
			,""	// outDs
			,"구분=IU"	// args 
			,"fn_callback_db"
			,false
			,false
			,false
			,trId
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
	//Div01.FileUpload001.init();
	
}

/**
* 저장 콜백
*/
function fn_callback_db( nErrorCode, strErrorMsg,strSvcId)
{
	if( strSvcId == "save_upload" )
	{
		if( nErrorCode < 0 )
			alert("     업로드 실패 : " + strErrorMsg,"메인이미지","error");
		else {
			confirm("     저장 완료!!!","메인이미지","default" ); 
			fn_search();
			
			//ds_conList.load(true, false);
            //ds_conAll.load(true, false);
        }    
	}
	if( strSvcId == "save_del" )
	{
		if( nErrorCode < 0 )
			alert("     삭제 실패 : " + strErrorMsg,"메인이미지","error");
		else {
			
 			confirm("     삭제 완료!!!","메인이미지","default" ); 
 			fn_search();
            //ds_conAll.load(true, false);
        }    
	}
 }

/**
* 삭제 콜백
**/
function fn_callback_del_db(strSvcId, nErrorCode, strErrorMsg)
{
  
	if( strSvcId == "del_upload_file" )
	{
		if( nErrorCode < 0 )
			alert("     삭제 실패 : " + strErrorMsg);
		else {
			alert("     메인홍보화면 이미지 삭제 완료" ); 
			fn_search();
			Static02.background = "";
        }    
	}
	
	
}	

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/*
* 이미지 불러오기
**/
function fn_imgPathSearch(cRow)
{	

	var imgF = ds_list00.getColumn(cRow,"이미지경로");

	if(Base.isEmpty(imgF)){
		
		Static02.background = "";
		return;
	}
	
	Static02.background = "URL("+fV_SERVER_URL+imgF+") no-repeat center middle";
	
}

 
function fn_selectImg(obj:Grid, e:GridClickEventInfo)
{
	var objDs = objects[obj.binddataset];
	
	ds_list00.clearData();
	ds_list00.addRow();
	ds_list00.copyRow(0,objDs,e.row);
	
	if(e.oldrow == e.row) return;
}

function Div01_FileUpload001_onfindclick(obj:FileUpload,  e:FileUploadItemEventInfo)
{
	if(ds_list00.rowcount == 0){
		alert("신규버튼 클릭 후 이미지를 추가하세요.");
		return false;
	}
}

function Div01_FileUpload001_onitemchanged(obj:FileUpload,  e:FileUploadItemChangeEventInfo)
{
	
}

function Div01_FileUpload00_onload(obj:FileUpload,  e:FileUploadLoadEventInfo)
{
	if( e.datasets == null )
	{
		alert("     업로드 실패");
		Div00.FileUpload001.init();
		return false;
		
	} else {
				
		// 업로드 내용 디비에 저장처리..
		var fname = e.datasets[0].getColumn(0,"fileName");
		var fsize = e.datasets[0].getColumn(0,"fileSize");
		var ftype = e.datasets[0].getColumn(0,"fileType");
		
		var sTitle	= Div00.edt_Cnm_sawon02.value;
		var sOrder	= Div00.mae_03.value;
		var sDate	= Div00.Cal_sDate.value;
		var eDate  	= Div00.Cal_eDate.value; 
		var sText	= Div00.Edit00.value;
		var ImgUrl	= "FILE/Images/MainImg/"+fname;		
		
		ds_list00.setColumn(0,"제목",sTitle);
		ds_list00.setColumn(0,"순서",sOrder);
		ds_list00.setColumn(0,"게시시작일자",sDate);
		ds_list00.setColumn(0,"게시종료일자",eDate);
		ds_list00.setColumn(0,"이미지경로",ImgUrl);
		ds_list00.setColumn(0,"비고", sText);
		ds_list00.setColumn(0,"파일명",fname);
		ds_list00.setColumn(0,"파일사이즈",fsize);
		
		fn_dataSave("IU","save_upload");
	    
	}
}




function ds_list00_onvaluechanged(obj:Dataset,  e:DSColChangeEventInfo)
{
	fn_imgPathSearch(0);

}

function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
		
	ds_list00.clearData();
	ds_list00.addRow();
	ds_list00.copyRow(0,obj,e.row);
	
	if(e.oldrow == e.row) return;
}
