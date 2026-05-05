/********************************************************************************
 * Name			: StoreLeaseManagement.xfdl
 * Title		: 점포임차관리
 * Desc			: 점포임차관리
 * 작성자		: 김진영
 * 작성일		: 
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

var FV_DOCU_ROOT = application.services["FSPService"].url; //첨부파일경로

 //==== 행 추가 수정시 제어하기 위한 변수
 var bMainUpdate = false; 
 var bDetailUpdate = false;
  
  
  var today = Base.date.getDate().toString();
  
  var gv_IsGridCheckAll = 0; // 그리드 전체 체크
  
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);	
	
// 	//공통코드 설정
// 	var param = [
// 	       
// 		];
// 		 
// 	//공통코드 가져오기
// 	gfn_comCode(param);	
	
	//밸리데이션 설정
	Tab00.tabpage1.exGrid00.valid = "지점명|required^건물명|required^계약시작일|required^계약종료일|required";
	
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal.setData([thisMonthFirstDate, today]);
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
 * 사용자정보 조회
 */ 
function fn_search()
{ 
    var TabGbn = Tab00.tabindex;
    
    ds_input.clearData();
	var nRow = ds_input.addRow();
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var sDateS	= div_search.cp_periodCal.getData()[0];
	var sDateE	= div_search.cp_periodCal.getData()[1];
	
	ds_input.setColumn(nRow, "점포코드", sCd_Dept);
	ds_input.setColumn(nRow, "시작일자", sDateS);
	ds_input.setColumn(nRow, "종료일자", sDateE);
	    
    switch(TabGbn) {
		case "0" : //임차관리
			fsp_clear();
			fsp_addSearch("10.metlife/insaorg:StoreLeaseManagement_s", false);
			// connect the server 
			fsp_callService(
				""
				,""
				,"ds_input=ds_input"    // inDs
				,"ds_list=ds_output"	// outDs
				,""	// args 
				,"fn_afterSearch"
				,true
				);
			break;
	 	
		case "1" :  //통계(본사만)
			fsp_clear();
			fsp_addSearch("insaorg:StoreLeaseManagement_s1", false);
			// connect the server 
			fsp_callService(
				""
				,""
				,"ds_input=ds_input"    // inDs
				,"ds_list_tab=ds_output"	// outDs
				,""	// args 
				,"fn_afterSearch2"
				,true
				);
			break;
	}
			
	
}


/**
 * 저장 호출
 */
function fn_save()
{	
	var TabGbn = Tab00.tabindex;

	switch(TabGbn) {
		case "0" : //임차관리
			 //저장할(변경또는 추가) 데이터가 없으면 취소
			if(!comSys.isDsUpdateChk(ds_list))
			{
				comSys.showMsg("I0010","I");
				return;
			}
			
			if(!comValid.isValid(Tab00.tabpage1.exGrid00)) return;
			
			//저장하시겠습니까 질의
			if(comSys.showMsg("C0001","Q"))
			{
				fsp_clear();
				fsp_addSave(
					"10.metlife/insaorg:StoreLeaseManagement_iu"	// insert
					, "10.metlife/insaorg:StoreLeaseManagement_iu"	// update
					, "10.metlife/insaorg:StoreLeaseManagement_d"	// delete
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
			} // 질의 끝
			break;
	 	
		case "1" :  //통계(본사만)
			//저장할(변경또는 추가) 데이터가 없으면 취소
			if(!comSys.isDsUpdateChk(ds_list_tab))
			{
				comSys.showMsg("I0010","I");
				return;
			}
			
			//저장하시겠습니까 질의
			if(comSys.showMsg("C0001","Q"))
			{
				fsp_clear();
				fsp_addSave(
					""	// insert
					, "insaorg:StoreLeaseManagement_u"	// update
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
					,"ds_input=ds_list_tab:U"	// inDs
					,""	// outDs
					,""	// args 
					,"fn_afterSave"
					,false
				);		
			} // 질의 끝
			break;
	}
}

/**
* 엑셀
**/

function fn_excel(obj:Button,  e:ClickEventInfo)
{
	var TabGbn = Tab00.tabindex;
		    
    switch(TabGbn) {
		case "0" : //임차관리
			if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
			  comSys.exportExcel2(Tab00.tabpage1.exGrid01, "","Sheet1",false);   
		   }
			break;
	 	
		case "1" :  //통계(본사만)
			if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
			  comSys.exportExcel2(Tab00.tabpage2.exGrid00, "","Sheet1",false);   
		   }
			break;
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
	Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

function fn_afterSearch2(ErrorCode, ErrorMsg) 
{
	Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list_tab);
}


/**
 * 저장 콜백  
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
 
    if(ErrorCode < 0)
    {
        comSys.showMsg("E0002","W",["저장"]);
    }
    else
    {
        comSys.showMsg("I0004","I");
        fn_search();
    }
}

// 첨부파일 파일 삭제 처리 콜백
function fn_callback_fileDel2(strSvcId, ErrorCode, ErrorMsg) {
	var nRow = ds_list.rowposition;

	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "E", [ErrorMsg]);
	} else {
		ds_list.setColumn(nRow,	"첨부파일명", "");
		ds_list.setColumn(nRow,	"첨부파일경로", "");
		
		fn_save();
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
      sDeptCd = gv_DeptCode;  /// 회사전체...
   }
   return sDeptCd;
}


/**
 * 파일다운로드 - 단일
 * @param filepath {String} 파일경로
 * @param filename {String} 파일명
 * @param callback {Function} 파일 업로드 후 실핼될 콜백함수 객체
 
 * ex ) fn_downSingleFile("파일경로","파일명",function(errorCode,errorMsg,rtn){ trace(rtn) });
*/

function fn_downSingleFile(filepath,filename,callback){
    var fd = new FileDialog();
    var target = fd.open("File Download", FileDialog.SAVE, "%MYDOCUMENT%", filename);
    var httpObject = null; // 파일 다운로드 객체
    var fn = callback;
    
    // 파일 첨부를 취소한 경우
    if(Base.isEmpty(target)) {
        return;
    }
    
    httpObject = new HttpObject();
    
    // 온로드 이벤트 등록
    httpObject.onload.addHandler(function(obj,e){
        this.setWaitCursor(false);

        try{
            if(e.errorcode == 0){
                fn(
                    e.errorcode
                    ,e.errormsg
                    ,{
                        filePath : filepath
                        ,fileName : filename
                    }
                );
            }else{
                fn(e.errorcode,e.errormsg,null);
            } // End of if
        }catch(error){
            fn(e.errorcode,e.errormsg,null);
        }
        
        httpObject = null;
        target = null;
        fd = null;
        fn = null;
    });
    
    this.setWaitCursor(true);

    try{
        httpObject.download(
            encodeURI(filepath+filename)
            ,target
            ,true
        );
    }catch(error){
        // trace("실패");
        this.setWaitCursor(false);
        
        httpObject = null;
        target = null;
        fd = null;
        fn = null;
    }
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
* 행추가
**/
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	//기본값 셋팅
	var nRow; 
		nRow = ds_list.addRow();
	ds_list.setColumn(nRow, "대출유무", "N");
}


// 행삭제..
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
}

function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var cRow		= ds_list.rowposition;
	var choiceRow	= ds_list.getRowType(cRow);
	var tooltip		= obj.getCellProperty("body",e.col,"tooltiptext");
	
	if (Base.isEmpty(tooltip)){
		return;
	}
	
	////지점검색
	if(tooltip == '지점검색' && choiceRow == 2) { //choiceRow == 2 < 추가된 행
		var oArgs = {pv_sCdDept:fv_sCdDept, pv_positionGbn:""};    
		var rtn;
		rtn = comSys.openPopup("Insaorg::OrgList_p04.xfdl", "OrgList_p04", oArgs);
    
		if(!Base.isEmpty(rtn)){
			ds_list.setColumn(ds_list.rowposition,"점포코드",rtn[11]);
			ds_list.setColumn(ds_list.rowposition,"사업단명",rtn[1]);
			ds_list.setColumn(ds_list.rowposition,"본부명",rtn[3]);
			ds_list.setColumn(ds_list.rowposition,"지점명",rtn[5]);
			ds_list.setColumn(ds_list.rowposition,"지점장명",rtn[9]); //협회등록 지점장명
			ds_list.setColumn(ds_list.rowposition,"주소",rtn[10]);
		}
  }
  
  // 첨부파일클릭시
	if(tooltip == "업로드" ){
		var fopendlg = new FileDialog;
		var objFileList	= fopendlg.open("File Upload", FileDialog.LOAD);
		
		var fileName = objFileList.filename;
		var filePath= objFileList.fullpath;
			
		// 파일 첨부를 취소한 경우
		if(Base.isEmpty(objFileList)) {
			return;
		}
		
		if(!Base.isEmpty(fileName)) {
			var vFile_up = new VirtualFile(filePath, VirtualFile.openBinary);
			
			try {
				if(vFile_up) { //파일이 서버에 올라감
					this.setWaitCursor(true);
					var rtn = HttpObject00.upload(FV_DOCU_ROOT+"FILE/fileUpload.jsp?PATH=FILE/Insa/StoreLease&FILE=" + fileName, FileDialog.LOAD, vFile_up, true);
					comSys.showMsg("첨부파일을 올린 후 '저장'을 꼭 하시기 바랍니다.", "I");
				}
			} catch(ex) {
				this.setWaitCursor(false);
				trace("첨부파일 업로드 오류");
			}
		}
	}
	
	if(tooltip == "다운로드"){	
		var nRow	= ds_list.rowposition;
		var nFileNM = ds_list.getColumn(nRow, "첨부파일명");

		if(Base.isEmpty(nFileNM)){
			comSys.showMsg("첨부 파일이 없습니다.", "I");
			return;
		}
		fn_downSingleFile(
             //FV_DOCU_ROOT+"FILE/fileDownload.jsp?PATH=FILE/Insa/JudicialAffairs&FILE="
             FV_DOCU_ROOT+"FILE/fileDownload.jsp?file=Insa/StoreLease/"
            ,nFileNM
            ,function(errorCode,errorMsg,rtn){ // 콜백
				//alert(errorCode);
                if(rtn == null){
                    comSys.showMsg("다운로드 실패["+errorCode+"] : "+errorMsg,"E",null);
                    return;
                }
				comSys.showMsg("다운로드 완료","I",null);
                
            }
            
        ); // 파일다운로드
        
	}
	
	if(tooltip == "첨부삭제"){
		var nRow	= ds_list.rowposition;
		var nFileNM = ds_list.getColumn(nRow, "첨부파일명");
		
		if(!Base.isEmpty(nFileNM)) {
			if(comSys.showMsg(" 첨부 파일을 삭제하시겠습니까?\n\n ※삭제 후에는 복구가 불가능합니다.", "Q")) {
				transaction("fileDel"
					, FV_DOCU_ROOT+"FILE/fileDelete.jsp?PATH=FILE/Insa/StoreLease&FILE=" + nFileNM
					, "" //in
					, "out_ds=output" //out
					, "in_var2=2" //트랜잭션을 위한 인자값
					, "fn_callback_fileDel2" //결과 돌려줄 함수이름
					, true
					, 0
					, false);
			}
		} else {
			comSys.showMsg("삭제할 파일이 없습니다.", "I");
		}
	}
  
}
// 첨부파일 파일 서버에 업로드 후 체크
function HttpObject00_onload(obj:HttpObject, e:HttpObjLoadEventInfo) {
	this.setWaitCursor(false);
	if(e.errorcode == 200) { // 업로드 완료
		var nRow = ds_list.rowposition;
		ds_list.setColumn(nRow,	"첨부파일명"	,	e.errormsg);
		ds_list.setColumn(nRow,	"첨부파일경로",	FV_DOCU_ROOT+"FILE/Insa/StoreLease/" + e.errormsg);
	} else {
		comSys.showMsg("첨부 파일 등록이 실패되었습니다.\n" + e.errormsg, "I");

	}
}

function Tab00_onchange(obj:Tab, e:TabIndexChangeEventInfo)
{	
	if(gv_orgAuthCode != '00' && Tab00.tabindex=="0"){
		return false;
	}
}
