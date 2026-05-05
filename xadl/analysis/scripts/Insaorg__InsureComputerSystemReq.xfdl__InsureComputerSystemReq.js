/********************************************************************************
 * Name			: InsureComputerSystemReq.xfdl
 * Title		: 보험사전산신청
 * Desc			: 보험사전산신청
 * 작성자		: 박지영
 * 작성일		: 2020.02.27
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드
 
 // 로그인 사원정보 가져오기
var fv_CD_DEPT =    comSys.getUserInfo('지점'); 
 var fv_OrgAuthCode = comSys.getUserInfo('조직권한코드');
 
 var FV_DOCU_ROOT = application.services["FSPService"].url; //첨부파일경로
 var fv_today = Base.date.getDate();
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
	div_search.exOrg_dept.SetDeptCode = gv_DeptCode; //기본조직코드
	
	  //공통코드 설정
	var param = [
			  {code:"HU91", dsName:"ds_HU91",selecttype:"A",targetObj:div_search.cbo_state} //요청형태
			 ,{code:"HU91", dsName:"ds_HU91_2",targetObj:exGrid00,bindcolumn:"요청형태", edit:false}
			 ,{code:"IS01", dsName:"ds_IS01",targetObj:exGrid00,bindcolumn:"보험사코드", edit:false}
			 ,{code:"SY68", dsName:"ds_SY68_G", targetObj:exGrid00,bindcolumn:"항목", edit:false}		 
		];
		
			
	//공통코드 가져오기
	gfn_comCode(param);	
	
	
		// 조회 조건 날짜 셋팅
	var thisMonthFirstDate = Base.date.getFirstDate(fv_today);
	
	div_search.cp_periodCal.setData([thisMonthFirstDate, fv_today]);
	
	ds_HU91.filter("CD_CODE=='' || CD_CODE == '0' || CD_CODE == '1' || CD_CODE == '2' || CD_CODE == '3' || CD_CODE == '4'"); //요청형태
	ds_HU91_2.filter("CD_CODE == '0' || CD_CODE == '1' || CD_CODE == '2' || CD_CODE == '3' || CD_CODE == '4'"); 
	ds_SY68_G.filter("CD_CODE == 'A' || CD_CODE =='B' || CD_CODE =='G' || CD_CODE =='H' || CD_CODE =='I'"); //전산장비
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
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var sState = comSys.transNullToEmpty(div_search.cbo_state.value);
	var sDateS	= div_search.cp_periodCal.getData()[0];
	var sDateE	= div_search.cp_periodCal.getData()[1];
	
	ds_input.setColumn(0,"점포코드",sCd_Dept); // CD_DEPT 담기
	ds_input.setColumn(0,"요청형태",sState);
	ds_input.setColumn(0,"시작일자",sDateS);
	ds_input.setColumn(0,"종료일자",sDateE);

	fsp_clear();
	fsp_addCSVSearch("insaorg:InsureComputerSystemReq2_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,"MOD=S"	// args 
		,"fn_afterSearch"
		,true
	);   	 
}


/**
 * 삭제
 */
function fn_delete(obj:Button,  e:ClickEventInfo)
{
	if(ds_list.rowcount == 0) return;
	
	
	
	var nRow = ds_list.rowposition;
	var SendYN = ds_list.getColumn(nRow, "본사승인상태")
        
	if (SendYN == "승인완료"){
		alert("승인완료된 건은 삭제할 수 없습니다.");
		return;
	}
	
	var fileNm = comSys.transNullToEmpty(ds_list.getColumn(nRow,"첨부파일명"));
	if(!Base.isEmpty(fileNm)){
		alert("기존 첨부파일 삭제 후 진행하세요.");
		return;
	}
	
	ds_list.enableevent = false;
	ds_list.deleteRow(nRow);
	ds_list.enableevent = true;
}

/**
 * 저장 호출
 */
function fn_save()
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
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"insaorg:InsureComputerSystemReq2_i"	// insert
			, "insaorg:InsureComputerSystemReq2_u"	// update
			, "insaorg:InsureComputerSystemReq2_d"	// delete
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
			,"작업구분=U"	// args 
			,"fn_afterSave"
			,false
		);
	}
}

//행추가
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	var nRow = ds_list.addRow();
	ds_list.setColumn(nRow,"신청일자",fv_today);
	
}



/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid01, "","Sheet1",false);   
   }
}

 /**
 * 출력
 */

function fn_print()
{
	this. print(false);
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
function fn_afterSave(ErrorCode, ErrorMsg, TrId) 
{
    if(ErrorCode > -1)
    {
		if(TrId == "file_I"){
			comSys.showMsg("file 등록이 완료되었습니다.","I");    
		}else if(TrId == "file_D"){
			comSys.showMsg("file 삭제가 완료되었습니다.","I");    
		}else{
			comSys.showMsg("I0004","I");    
        }
        
		fn_search();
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
 * 주소찾기 팝업
 */
function fn_addressPop(colNm)
{
    var oArgs = {};
    var sAddPost;
    var sAddress;
    var sAddressDetail;
    var nRow = ds_list.rowposition;
    
    var rtn = comSys.openPopup("com::comAddrPopup.xfdl", "popup1", oArgs);
    
    if(!Base.isEmpty(rtn)) {
		sAddPost = rtn.zipNo;
		sAddress = rtn.roadAddrPart1;
		sAddressDetail = rtn.addrDetail;
		sRoadAddrPart2 = rtn.roadAddrPart2;
	    
		if(!(Base.isEmpty(colNm))){
			ds_list.setColumn(nRow, colNm+"주소_우편번호", sAddPost);
			ds_list.setColumn(nRow, colNm+"주소_기본", sAddress);
			ds_list.setColumn(nRow, colNm+"주소_상세", sAddressDetail+" "+sRoadAddrPart2);
		} 		
	}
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
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltipStr = obj.getCellProperty("body",e.col,"tooltiptext");
	var okYn = ds_list.getColumn(e.row,"승인상태");
	
	if(okYn == '승인완료' && tooltipStr <> '다운' && (tooltipStr == "업로드" || tooltipStr == "삭제")){
		alert("승인완료건은 수정이 불가합니다.");
		return;
	}
	
	if (tooltipStr =="요청" || tooltipStr =="변경"){
		fn_addressPop(tooltipStr);
		return;
	}
	
	var rowType = ds_list.getRowType(e.row);
	if(rowType == Dataset.ROWTYPE_INSERT && (tooltipStr == "업로드" || tooltipStr == "삭제" || tooltipStr == "다운")){
		alert("신규 건은 저장 후 가능합니다.");
		return;
	}

	// 첨부파일클릭시
	if(tooltipStr == "업로드"){
		
		var fileNm = comSys.transNullToEmpty(ds_list.getColumn(e.row,"첨부파일명"));
		if(!Base.isEmpty(fileNm)){
			alert("기존 첨부파일 삭제 후 등록하세요.");
			return;
		}
		
		alert("파일 첨부시 바로 등록 됩니다.");
		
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
					var rtn = HttpObject00.upload(FV_DOCU_ROOT+"FILE/fileUpload.jsp?PATH=FILE/Insa/InsureComputer&FILE=" + fileName, FileDialog.LOAD, vFile_up, true);
				}
			} catch(ex) {
				this.setWaitCursor(false);
				trace("첨부파일 업로드 오류");
			}
		}
	}
	
	if(tooltipStr == "다운"){	
		var nRow	= ds_list.rowposition;
		var nFileNM = ds_list.getColumn(nRow, "첨부파일명");

		if(Base.isEmpty(nFileNM)){
			comSys.showMsg("첨부 파일이 없습니다.", "I");
			return;
		}
		
		fn_downSingleFile(
             FV_DOCU_ROOT+"FILE/fileDownload.jsp?file=Insa/InsureComputer/"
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
	
	if(tooltipStr == "삭제" && gv_orgAuthCode == "00"){
	
		var nRow	= ds_list.rowposition;
		var nFileNM = ds_list.getColumn(nRow, "첨부파일명");
		
		if(!Base.isEmpty(nFileNM)) {
			if(comSys.showMsg(" 첨부 파일을 삭제하시겠습니까?\n\n ※삭제 후에는 복구가 불가능합니다.", "Q")) {
				transaction("fileDel"
					, FV_DOCU_ROOT+"FILE/fileDelete.jsp?PATH=FILE/Insa/InsureComputer&FILE=" + nFileNM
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

// 첨부파일 파일 삭제 처리 콜백
function fn_callback_fileDel2(strSvcId, ErrorCode, ErrorMsg) {
	var nRow = ds_list.rowposition;

	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "E", [ErrorMsg]);
	} else {
		var cRow = ds_list.rowposition;
		
		ds_in_file.clearData();
		var nRow = ds_in_file.addRow();
		
		ds_in_file.copyRow(nRow,ds_list,cRow);
		ds_in_file.setColumn(nRow, "첨부파일명", "");
		ds_in_file.setColumn(nRow, "첨부파일경로", "");
		
		fn_fileSave("file_D");
	}
}

// 첨부파일 파일 서버에 업로드 후 체크
function HttpObject00_onload(obj:HttpObject, e:HttpObjLoadEventInfo) {
	this.setWaitCursor(false);
	if(e.errorcode == 200) { // 업로드 완료
		var cRow = ds_list.rowposition;
		
		ds_in_file.clearData();
		var nRow = ds_in_file.addRow();
		
		ds_in_file.copyRow(nRow,ds_list,cRow);
		ds_in_file.setColumn(nRow,	"첨부파일명"	,	e.errormsg);
		ds_in_file.setColumn(nRow,	"첨부파일경로"	,	FV_DOCU_ROOT+"FILE/Insa/InsureComputer/" + e.errormsg);
		
		fn_fileSave("file_I");
		
	} else {
		comSys.showMsg("첨부 파일 등록이 실패되었습니다.\n" + e.errormsg, "I");

	}
}

//파일 업로드 및 삭제후 파일 데이터 저장
function fn_fileSave(workGbn){
	
	fsp_clear();
	fsp_addMulti("insaorg:InsureComputerSystemReq2_file", "", 0, "", "N");

	fsp_callService(
		""
		,""
		,"ds_in_file=ds_in_file:U"	// inDs
		,""	// outDs
		,""	// args 
		,"fn_afterSave"
		,false
		,false
		,false
		,workGbn
	);
}


//승인일자 기본값 세팅
function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	if(e.columnid <> '승인상태') return; 
	
	if(e.oldvalue == '승인대기'){
		ds_list.setColumn(e.row,"승인일자",fv_today);
	}
	
	if(e.newvalue == '승인대기'){
		ds_list.setColumn(e.row,"승인일자","");
	}
	
}

function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var choice_count = ds_list.getCaseCount(" CHK == '1'");

    if(choice_count == 0){
		comSys.showMsg("승인상태를 반영할 데이터를 선택하십시오.","E",["오류"]);
		return false;
    }
    
    var fRow = ds_list.findRowExpr("CHK == '1' && 승인상태 == '승인완료'");  
     
	if( fRow > -1){
		comSys.showMsg("이미 승인완료된 건이 있습니다.","E",["오류"]);
		return false;
	}
	
	if(!comSys.showMsg("선택한 건들을 승인하시겠습니까?","Q")) return;
	
	ds_list.filter("CHK == '1'");
	ds_in_ok.copyData(ds_list,true);
	ds_list.filter("");
	
	fsp_clear();
	fsp_addMulti("insaorg:InsureComputerSystemReq2_u", "", 0, "", "N");

	fsp_callService(
		""
		,""
		,"ds_input=ds_in_ok"	// inDs
		,""	// outDs
		,"작업구분=승인"	// args 
		,"fn_afterSave"
		, false
	);
}
