/********************************************************************************
 * Name			: LongShortManySalesReport.xfdl
 * Title		: 집중관리_고액계약유지
 * Desc			: 
 * 작성자		: 박지영
 * 작성일		: 2020.01.07
 * 변경사항	:
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

var FV_DOCU_ROOT = application.services["FSPService"].url; //첨부파일경로
var fv_oac = gv_orgAuthCode;
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	// 공통코드 설정
	var param = [
		{code:"IS01", dsName:"ds_IS01", 	selecttype:"A", targetObj:div_search.cbo_YN00}	// 보험사코드
		,{code:"RM200", dsName:"ds_RM200", 	selecttype:"A", targetObj:div_search.cbo_YN01}	// 진행상태
		
		,{code:"RM201", dsName:"ds_RM201",	targetObj:Grid00, bindcolumn:"자동추출결과", edit:false}
		,{code:"RM200", dsName:"ds_RM200_1",targetObj:Grid00, bindcolumn:"진행상태", edit:false}
		,{code:"IS01", dsName:"ds_IS01_1",	targetObj:Grid00, bindcolumn:"보험사코드" , edit:false}
		,{code:"IS01", dsName:"ds_IS01_2",	targetObj:Grid01, bindcolumn:"보험사코드" , edit:false}
		,{code:"RM200", dsName:"ds_RM200_2",targetObj:Grid01, bindcolumn:"진행상태", edit:false}
		
	];
	
	// 공통코드 가져오기
	gfn_comCode(param);
	ds_RM200.insertRow(0);
	ds_RM200.setColumn(0,"NM_CODE",'- 본사승인제외 -');
	ds_RM200.setColumn(0,"CD_CODE",'99');
	div_search.cbo_YN01.index = 0;
	
	
	//그리드 버튼 또는 기능 SetCellProperty 설정	
//  	fn_gridSetCellProperty("F", "Body" 	,5	, "edittype"	,	""	,	"none"		,"button");	//첨부파일_등록버튼
//  	fn_gridSetCellProperty("F", "Body" 	,5	, "displaytype"	,	""	,	"normal"	,"button");	//첨부파일_등록버튼
//  	fn_gridSetCellProperty("F", "Body" 	,5	, "text"		,	""	,	''			,'등록');	//첨부파일_등록버튼
//  	
//  	fn_gridSetCellProperty("F", "Body" 	,6	, "edittype"	,	""	,	"none"		,"button");	//첨부파일_다운버튼
//  	fn_gridSetCellProperty("F", "Body" 	,6	, "displaytype"	,	""	,	"normal"	,"button");	//첨부파일_다운버튼
//  	fn_gridSetCellProperty("F", "Body" 	,6	, "text"		,	""	,	''			,'다운');	//첨부파일_다운버튼
//  	
//  	fn_gridSetCellProperty("F", "Body" 	,7	, "edittype"	,	""	,	"none"		,"button");	//첨부파일_삭제버튼
//  	fn_gridSetCellProperty("F", "Body" 	,7	, "displaytype"	,	""	,	"normal"	,"button");	//첨부파일_삭제버튼
//  	fn_gridSetCellProperty("F", "Body" 	,7	, "text"		,	""	,	''			,'삭제');	//첨부파일_삭제버튼
	
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	var bToday = Base.date.addMonth(today, -1);
		
	div_search.cp_monthCal02.setData([bToday]);
	//div_search.cp_periodMonthCal_btn00.setData([bToday, bToday]);
	div_search.cp_periodMonthCal_btn00.setData([bToday, bToday]);
	//최종추출년월
	fn_genDate();
	
	if (gv_orgAuthCode == "04"){ //지점
		ds_RM200_1.filter("CD_CODE == '01' || CD_CODE == '02'"); //지점처리, 사업단처리
 	} else if (gv_orgAuthCode == "01"){ //사업단
		ds_RM200_1.filter("CD_CODE == '02' || CD_CODE == '01'"); //사업단처리, 지점처리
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
 * 조회
 */
function fn_search()
{
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var sDate = div_search.cp_periodMonthCal_btn00.getData()[0];
	var eDate = div_search.cp_periodMonthCal_btn00.getData()[1];
	
	var sDateStand = div_search.cp_monthCal02.getData(); //기준일
	var state = comSys.transNullToEmpty(div_search.cbo_YN01.value); //진행상태
	var sawonCD = comSys.transNullToEmpty(div_search.edt_SawonCd.value); //관련임직원
	var sConResOK = comSys.transNullToEmpty(div_search.cbo_YN05.value); //관심계약 등록여부
	var sInsaResOK = comSys.transNullToEmpty(div_search.cbo_YN06.value); //인사유의자 등록여부
	var isCode = comSys.transNullToEmpty(div_search.cbo_YN00.value); //보험사
	var sNum = comSys.transNullToEmpty(div_search.Edit01.value); //증권번호
	var sExplanatory = comSys.transNullToEmpty(div_search.cbo_YN03.value); //사유서
	var sContract = comSys.transNullToEmpty(div_search.cbo_YN02.value); //사업자 자기계약
	var sPenalty = comSys.transNullToEmpty(div_search.cbo_YN04.value); //패널티
	
	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "기준년월", sDateStand);
	ds_input.setColumn(0, "시작일자", sDate);
	ds_input.setColumn(0, "종료일자", eDate);
	ds_input.setColumn(0, "진행상태", state);
	ds_input.setColumn(0, "관련사원코드", sawonCD);
	ds_input.setColumn(0, "관심계약여부", sConResOK);
	ds_input.setColumn(0, "인사유의자여부", sInsaResOK);
	ds_input.setColumn(0, "보험사코드", isCode);
	ds_input.setColumn(0, "증권번호", sNum);
	ds_input.setColumn(0, "사유서파일명", sExplanatory);
	ds_input.setColumn(0, "자기계약여부", sContract);
	ds_input.setColumn(0, "패널티", sPenalty);

	fsp_clear();
	fsp_addSearch("risk:LongShortManySalesReport_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""
		, "fn_afterSearch"
		, true
	);
}
 
 
/**
 * 저장 호출
 */
function fn_save() {
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)){
        comSys.showMsg("I0010","I");
        return;
    }
    
	// 저장 확인 메세지
	if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			""	 // insert
			, "risk:LongShortManySalesReport_u" // update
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
}

function fn_save_approval(gbn) {
	
    //trace(gbn)
	// 저장 확인 메세지
	fsp_clear();
	fsp_addSave(
		"risk:LongShortManySalesReport_a"	 // insert
		, "risk:LongShortManySalesReport_a" // update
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
		,"ds_input=ds_list_copy:A"	// inDs
		,""	// outDs
		,"승인구분="+gbn	// args 
		,"fn_afterSave2"
		,false
	);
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
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) {
		comSys.exportExcel2(Grid01, "","Sheet1",false);   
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
	sta_gridListCnt00.text = comSys.getGridRowCntText(ds_list);
}
function fn_afterGenDate(ErrorCode,ErrorMsg)
{
	var lastMonth = ds_genDate.getColumn(0,"최종추출년월");
	
	if(!Base.isEmpty(lastMonth)){
		div_search.cp_monthCal02.setData(lastMonth);
		div_search.cp_periodMonthCal_btn00.setData([lastMonth+'01', lastMonth+'01']);
	}
	

}
/**
 * 저장 콜백
 */
function fn_afterSave2(ErrorCode, ErrorMsg) 
{
	if(ErrorCode > -1) 
	{
        comSys.showMsg("I0004","I");
        ds_list_copy.clearData();
        fn_search();
    }
}

function fn_afterSave(ErrorCode, ErrorMsg) 
{
	if(ErrorCode > -1) 
	{
        comSys.showMsg("I0004","I");
        ds_list_copy.clearData();
        fn_search();
    }
}

//고액미유지건 추출 콜백
function fn_afterSearch2(ErrorCode, ErrorMsg) 
{
   if(ErrorCode <> 0 ){
        comSys.showMsg("E0002","E",["생성"]); 
   } else {
		comSys.showMsg("고액미유지건이 추출되었습니다.", "A");
		fn_genDate();
        fn_search();  
   } 
}


// 첨부파일 파일 삭제 처리 콜백
function fn_callback_fileDel2(strSvcId, ErrorCode, ErrorMsg) {
	var nRow = ds_list.rowposition;

	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "E", [ErrorMsg]);
	} else {
		ds_list.setColumn(nRow,	"사유서파일명", "");
		ds_list.setColumn(nRow,	"사유서경로", "");
		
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
      sDeptCd = gv_DeptCode;  /// 회사전체..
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
			nDataset.setColumn(nRow, "사원코드"	, rtn[0]);
			nDataset.setColumn(nRow, "사원명"	, rtn[1]);
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}


//최종생성년월 가져오기
function fn_genDate(){
	fsp_clear();
	fsp_addSearch("risk:LongShortManySalesReport_list_s", false); //10.metlife/insaorg:EvalGenDate_s
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_genDate=ds_output"	// outDs
		, ""
		, "fn_afterGenDate"
		, true
	);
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
 
function fn_gridSetCellProperty(uniqueness,strBand,nCellIdx,strPropID,varValue,type,component){
	if (uniqueness == "F") {
		Grid00.setCellProperty( strBand
								  , nCellIdx
								  , strPropID
								  , "expr:"
								   +"!(gv_orgAuthCode == '00' || gv_orgAuthCode =='01') "
								   +"? '"+type+"' : '"+component+"'");
	} else {
		Grid00.setCellProperty( strBand
								  , nCellIdx
								  , strPropID
								  , "expr:"
								   +"!(gv_orgAuthCode == '00' || gv_orgAuthCode =='01')"
								   +"? '' : '"+component+"'");
	}
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

// 사원 찾기
function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "관련사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "관련사원코드", "사원명");
}

 /**
 * 사번찾기 팝업띄우기 
 */
function fnc_grd_btn_click(){
	ds_info.setColumn(0,"사원코드","");
	ds_info.setColumn(0,"사원명","");
	fn_sawonSearch(ds_info);
}

//추출버튼
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var scheduledDate = div_search.cp_monthCal02.getData(); //기준년월
	var YY = scheduledDate.substring(0,4);
	var MM = scheduledDate.substring(4,6);
	
	if(comSys.showMsg("기준년월 : "+YY+"년 "+MM+"월로 고액미유지건을 추출하시겠습니까?"
						 +"\n\n※주의 : 확인 선택 시 "+YY+"년 "+MM+"월을 기준으로 데이터 삭제 후 재생성됩니다.", "Q")){
		var sDate = div_search.cp_monthCal02.getData();
		ds_input.clearData();
		var nRow = ds_input.addRow();
		
		ds_input.setColumn(nRow, "기준년월", sDate);
	  
		fsp_clear();
		fsp_addSearch("risk:LongShortManySalesReport_M", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"    // inDs
			,"ds_list=ds_output"	// outDs
			,""	// args 
			,"fn_afterSearch2"
			,true
		); 		 
	}
}

/**
* 최종생성년월
**/ 
function ds_genDate_onvaluechanged(obj:Dataset,  e:DSColChangeEventInfo)
{	
	var YYMM = ds_genDate.getColumn(0,"최종추출년월");
	if(!Base.isEmpty(YYMM)){
		var YY = YYMM.substring(0,4);
		var MM = YYMM.substring(4,6);
		
		div_search.sta_FP03.text = "최종추출년월 : "+YY+"년 "+MM+"월";
	}
}

//사유서 다운
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	var nFileNM = "준법감시-고액계약미유지사유서(메가넷표준양식)_2020.02.02.docx";
	
	if(Base.isEmpty(nFileNM)){
		comSys.showMsg("첨부 파일이 없습니다.", "I");
		return;
	}
	fn_downSingleFile(
         FV_DOCU_ROOT+"FILE/fileDownload.jsp?file=RISK/comm/"
         ,nFileNM
         ,function(errorCode,errorMsg,rtn){ // 콜백
			if(rtn == null){
				comSys.showMsg("다운로드 실패["+errorCode+"] : "+errorMsg,"E",null);
                return;
            }
			comSys.showMsg("다운로드 완료","I",null);   
           }
           
    ); // 파일다운로드
}



function Grid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var cRow		= ds_list.rowposition;
	var choiceRow	= ds_list.getRowType(cRow);
	var tooltip		= obj.getCellProperty("body",e.col,"tooltiptext");
	var sState		= ds_list.getColumn(ds_list.rowposition, '진행상태');
	
	if (Base.isEmpty(tooltip)){
		return;
	}
	
	if (tooltip == "사원찾기") {
		if(gv_orgAuthCode == "00") {
			fn_schSawon("G", ds_list, "", "");
		}
	}

	// 첨부파일클릭시
	if(tooltip == "업로드"){
		trace(gv_orgAuthCode+" "+sState)
		if(
			(gv_orgAuthCode == "00") || (sState == '01') ||
			(gv_orgAuthCode == "01" && sState <> '03' && sState <> '04')
		){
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
						var rtn = HttpObject00.upload(FV_DOCU_ROOT+"FILE/fileUpload.jsp?PATH=FILE/RISK/highcontract&FILE=" + fileName, FileDialog.LOAD, vFile_up, true);
						comSys.showMsg("첨부파일을 올린 후 '저장'을 꼭 하시기 바랍니다.", "I");
					}
				} catch(ex) {
					this.setWaitCursor(false);
					trace("첨부파일 업로드 오류");
				}
			}
		}
	}
	
 	if(tooltip == "다운로드"){	
 		if(gv_orgAuthCode == "00" || gv_orgAuthCode =="01"){
 			var nRow	= ds_list.rowposition;
 			var nFileNM = ds_list.getColumn(nRow, "사유서파일명");
 
 			if(Base.isEmpty(nFileNM)){
 				comSys.showMsg("첨부 파일이 없습니다.", "I");
 				return;
 			}
 			fn_downSingleFile(
 				 FV_DOCU_ROOT+"FILE/fileDownload.jsp?file=RISK/highcontract/"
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
 	}
	
	
	
	if(tooltip == "첨부삭제"){
	 if(
			(gv_orgAuthCode == "00") || (sState == '01') ||
			(gv_orgAuthCode == "01" && sState <> '03' && sState <> '04')
		){
			var nRow	= ds_list.rowposition;
			var nFileNM = ds_list.getColumn(nRow, "사유서파일명");
			
			if(!Base.isEmpty(nFileNM)) {
				if(comSys.showMsg(" 첨부 파일을 삭제하시겠습니까?\n\n ※삭제 후에는 복구가 불가능합니다.", "Q")) {
					transaction("fileDel"
						, FV_DOCU_ROOT+"FILE/fileDelete.jsp?PATH=FILE/RISK/highcontract&FILE=" + nFileNM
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
}



function Grid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var cRow		= ds_list.rowposition;
	var choiceRow	= ds_list.getRowType(cRow);
	var tooltip		= obj.getCellProperty("body",e.col,"tooltiptext");
	
	if (Base.isEmpty(tooltip)){
		return;
	}
	if(tooltip == "파일열기"){	
		if(gv_orgAuthCode == "00" || gv_orgAuthCode =="01"){
			var nRow	= ds_list.rowposition;
			var nFileNM = ds_list.getColumn(nRow, "사유서파일명");

			if(Base.isEmpty(nFileNM)){
				comSys.showMsg("첨부 파일이 없습니다.", "I");
				return;
			}
			
	
			system.execBrowser(FV_DOCU_ROOT+"FILE/RISK/highcontract/" + nFileNM);	
		}
	}
}

// 첨부파일 파일 서버에 업로드 후 체크
function HttpObject00_onload(obj:HttpObject, e:HttpObjLoadEventInfo) {
	this.setWaitCursor(false);
	if(e.errorcode == 200) { // 업로드 완료
		var nRow = ds_list.rowposition;
		
		ds_list.setColumn(nRow,	"사유서파일명",	e.errormsg);
		ds_list.setColumn(nRow,	"사유서경로"	,	FV_DOCU_ROOT+"FILE/RISK/highcontract/" + e.errormsg);
		//사유서 업로드 시 진행상태를 '사업단처리'로 변경
		//ds_list.setColumn(nRow, "진행상태", "02");
	} else {
		comSys.showMsg("첨부 파일 등록에 실패하였습니다.\n" + e.errormsg, "I");

	}
}

// 첨부파일 파일 다운로드 후 체크
function HttpObject01_onload(obj:HttpObject, e:HttpObjLoadEventInfo)
{
	ds_input.clearData();
	ds_input.addRow();
}



function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	if (ds_list.rowcount == 0){
        comSys.showMsg("조회된 데이터가 없습니다.","E",["오류"]);
        return false;
    }
    
    var choice_count = 0;
    for(var i = 0; i < ds_list.getRowCount(); i++){
		if(ds_list.getColumn(i,"CHK") == "1"){	
			choice_count++;
		}
    }
    if(choice_count == 0){
		comSys.showMsg("처리상태를 반영할 데이터를 선택하십시오.","E",["오류"]);
		return false;
    }
    
    if(obj.name == 'btn_06')	//사업단 승인
	{
		for(var i=0; i<ds_list.getRowCount(); i++) {
			if(ds_list.getColumn(i,"CHK") == "1"){
				if(ds_list.getColumn(i, "진행상태") != '02'){ //02 = 사업단처리
					comSys.showMsg("진행상태가 사업단 처리가 아닙니다.","E",["오류"]);
					return false;
				}
			}
		}
		// 첨부파일 저장여부
		for(var i=0; i<ds_list.getRowCount(); i++) {
			if(ds_list.getColumn(i,"CHK") == "1"){
				if(comSys.transNullToEmpty(ds_list.getColumn(i, "사유서파일명")) == ''){ // 첨부파일 여부...
					comSys.showMsg("첨부 파일을 먼저 저장하시고 처리하세요!.","E",["오류"]);
					return false;
				}
			}
		}
		
		var ApprGbn = '01' // 승인구분 : 사업단
		
	} else {	//본사승인
	
		for(var i=0; i<ds_list.getRowCount(); i++) {
			if(ds_list.getColumn(i,"CHK") == "1"){
				if(ds_list.getColumn(i, "진행상태") != '03'){ //03 = 본사검토
					comSys.showMsg("진행상태가 본사검토가 아닙니다.","E",["오류"]);
					return false;
				}
			}
		}
		
		var ApprGbn = '02' // 승인구분 : 본사
	}
	
	for(var i=0; i<ds_list.getRowCount(); i++) {
		if(ds_list.getColumn(i,"CHK") == "1"){
			var cRow = ds_list_copy.addRow();
			ds_list_copy.copyRow(cRow, ds_list,i);
		}
	}
    
	
	if(comSys.showMsg(choice_count+"건을 승인하시겠습니까?","Q")){
		fn_save_approval(ApprGbn);
	}
}

function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) 
		sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip    = obj.tooltiptext;
	  
	if (ckeycode == 13) {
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
/**
* 기준년월 바꾸면 소멸월도 기준년월과 동일하게 변경되도록 --- 20200925
**/
function div_search_cp_monthCal02_onlbuttonup(obj:cp_monthCal, e:MouseEventInfo)
{
	var newMonth = div_search.cp_monthCal02.getData();
	div_search.cp_periodMonthCal_btn00.setData([newMonth+'01', newMonth+'01']);
}


/**
* 사유서 일괄 다운로드 버튼
**/
function btn_making_onclick(obj:Button,  e:ClickEventInfo)
{	
	ds_result.clearData();
	
	if(ds_list.rowcount == 0) {
		comSys.showMsg("조회된 항목이 없습니다.", "E");
		return;
	}
	if (ds_list.getCaseCount("CHK == 1") <= 0) {
		comSys.showMsg("선택된 계약건이 없습니다.", "E");
		return;
	}
	fn_docu_download();
	 
	
}


function fn_docu_download(){
// 	var copy = ds_list2.copyData(ds_list, true);
// 	ds_list2.filter("CHK == 1");
	
	

	for (var i=0; i<ds_list.getRowCount(); i++) {
		if (ds_list.getColumn(i, "CHK") == 1){
			
			ds_input.clearData();
			
			var sFpCd = comSys.transNullToEmpty(ds_list.getColumn(i, "사원코드"));
			var sInsureCd = comSys.transNullToEmpty(ds_list.getColumn(i, "보험사코드"));
			var sMonth = comSys.transNullToEmpty(ds_list.getColumn(i, "기준년월"));
			var stext = comSys.transNullToEmpty(ds_list.getColumn(i, "증권번호"));
			
			var nRow = ds_input.addRow();
			ds_input.setColumn(nRow ,"관련사원코드", sFpCd);
			ds_input.setColumn(nRow ,"보험사코드", sInsureCd);
			ds_input.setColumn(nRow ,"기준년월", sMonth);
			ds_input.setColumn(nRow ,"증권번호", stext);
			
			fsp_clear();
			fsp_addSearch("10.metlife/risk:LongShortManySalesReport_download_s", false);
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
	
	fileDownload("file");
	
}

function fn_afterDocuSearch(){
	for (var i=0; i<ds_filelist.getRowCount(); i++) {
		var nRow=ds_result.addRow();
		ds_result.copyRow(nRow, ds_filelist,i);
		
	}	
}


/*
   파일다운로드 
*/
function fileDownload(oArgs) {

	//var nCnt = ds_file.getCaseCount("CHK == '1'");
	var sChk;
	//var fileGbn = ds_result.getColumn(0, "구분");
    
	if(ds_result.rowcount == 1) {
		var fileNm = ds_result.getColumn(ds_result.rowposition, "사유서파일명");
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
            
			if(ds_result.rowcount == 1) { 
			
				fileNm  = ds_result.getColumn(ds_result.rowposition, "사유서파일명");
				fileURL = ds_result.getColumn(ds_result.rowposition, "사유서경로");
				
				if(Base.isEmpty(fileNm)){
					alert("다운로드할 사유서 파일이 없습니다.");
					return;
				}
				//file_view(fileURL,fileNm);
				var strText = encodeURI(fileNm);
				sFilePath = fv_fileDownloadPath;// + "\\" + fileNm;
				//trace("sFilePath==>"+sFilePath);
				vFile_down.open(sFilePath , VirtualFile.openWrite );
				
				strUrl = FV_DOCU_ROOT+"FILE/fileDownload.jsp?file=RISK/highcontract/"+ strText;
				
				var rtn = HttpObject01.download(strUrl,vFile_down,false); 		 
				vFile_down.close();
				trace("rtn="+rtn);
				if(!rtn){
					alert("다운로드중 오류 발생\n");
					trace(strUrl);
					return false; 
				}
		
			} else {
				for(var j=0; j<ds_result.rowcount; j++) {   /// 먼제 배열에 파일 생성...
				
					fileNm  = ds_result.getColumn(j, "사유서파일명");
					fileURL = ds_result.getColumn(j, "사유서경로");
					
					if(!Base.isEmpty(fileNm)){
						sFilePath = fv_fileDownloadPath + "\\" + fileNm;
						//trace("sFilePath==>"+sFilePath);
						vFile_down.open(sFilePath , VirtualFile.openWrite );
						var strText = encodeURI(fileNm);
						strUrl = FV_DOCU_ROOT+"FILE/fileDownload.jsp?file=RISK/highcontract/"+strText;
						
						var rtn = HttpObject01.download(strUrl,vFile_down,false); 		 
						trace("rtn="+rtn);
						if(!rtn){
						 alert("다운로드중 오류 발생\n"+"파일명 : "+fileNm);
						 trace(strUrl);
						 return false;
						}
						vFile_down.close();
					} 
					else {
					
						trace("빈값");
					}
					
									
				}
			}	

			 
			
			comSys.showMsg("I0124","I"); //다운로드완료

		}
		
	}
}
