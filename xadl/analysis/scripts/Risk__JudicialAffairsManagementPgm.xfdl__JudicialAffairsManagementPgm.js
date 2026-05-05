// /********************************************************************************
//  * Name			: JudicialAffairsManagementPgm.xfdl
//  * Title			: 법무관리 등록,조회
//  * Desc			: 법무관리 등록,조회
//  * 작성자		: 박지영
//  * 작성일		: 2019.12.11
//  * 변경사항		:  
//	
//  *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

var FV_DOCU_ROOT = application.services["FSPService"].url; //첨부파일경로
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	//공통코드 설정
	var param = [
			
			 {code:"HU101", dsName:"ds_HU101", selecttype:"A", targetObj:div_search.cbo_gbn} // 사건구분
			 ,{code:"HU103", dsName:"ds_HU103", selecttype:"A", targetObj:div_search.cbo_state} // 처리결과
			 
			, {code:"HU101", dsName:"ds_HU101_1", targetObj:exGrid00 ,bindcolumn:"사건구분"} 
			, {code:"HU102", dsName:"ds_HU102", targetObj:exGrid00 ,bindcolumn:"대상자와관계"} 
			, {code:"HU103", dsName:"ds_HU103_1", targetObj:exGrid00 ,bindcolumn:"진행상태"} 
			, {code:"HU104", dsName:"ds_HU104", targetObj:exGrid00 ,bindcolumn:"검색기준", edit:false} 
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	
	//밸리데이션 설정
	//exGrid00.valid = "수신자명|required";
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경

	//그리드 버튼 또는 기능 SetCellProperty 설정
	fn_gridSetCellProperty("F", "Body" 	, 3	, "edittype"	,	""	,	"none"		,"button");	//사원찾기버튼
	fn_gridSetCellProperty("F", "Body" 	, 6	, "edittype"	,	""	,	"none"		,"text");	//사건번호
	fn_gridSetCellProperty("F", "Body" 	, 7	, "edittype"	,	""	,	"none"		,"text");	//채권자
	fn_gridSetCellProperty("F", "Body" 	, 8	, "edittype"	,	""	,	"none"		,"text");	//채무자
	fn_gridSetCellProperty("F", "Body" 	, 9	, "edittype"	,	""	,	"none"		,"button");	//채무자찾기버튼
	fn_gridSetCellProperty("F", "Body" 	,10	, "edittype"	,	""	,	"none"		,"text");	//내용
	fn_gridSetCellProperty("F", "Body" 	,11	, "edittype"	,	""	,	"none"		,"date");	//압류일
	fn_gridSetCellProperty("F", "Body" 	,12	, "edittype"	,	""	,	"none"		,"date");	//압류해제일
	fn_gridSetCellProperty("F", "Body" 	,13	, "edittype"	,	""	,	"none"		,"text");	//구분
	fn_gridSetCellProperty("F", "Body" 	,14	, "edittype"	,	""	,	"none"		,"text");	//발신처
	fn_gridSetCellProperty("F", "Body" 	,15	, "edittype"	,	""	,	"none"		,"masknumber");	//금액
	
 	fn_gridSetCellProperty("F", "Body" 	,17	, "edittype"	,	""	,	"none"		,"button");	//첨부파일_등록버튼
 	fn_gridSetCellProperty("F", "Body" 	,17	, "displaytype"	,	""	,	"normal"	,"button");	//첨부파일_등록버튼
 	fn_gridSetCellProperty("F", "Body" 	,17	, "text"		,	""	,	''			,'등록');	//첨부파일_등록버튼
 	
 	fn_gridSetCellProperty("F", "Body" 	,19	, "edittype"	,	""	,	"none"		,"button");	//첨부파일_삭제버튼
 	fn_gridSetCellProperty("F", "Body" 	,19	, "displaytype"	,	""	,	"normal"	,"button");	//첨부파일_삭제버튼
 	fn_gridSetCellProperty("F", "Body" 	,19	, "text"		,	""	,	''			,'삭제');	//첨부파일_삭제버튼
 	
	fn_gridSetCellProperty("F", "Body" 	,20	, "edittype"	,	""	,	"none"		,"text");	//비고 .....사업단도 수정 할 수 있게
	
	fn_gridSetCellProperty2(); //첨부파일 다운버튼 클릭시
	

	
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
 * 조회
 */
function fn_search()
{
	//ds_input.clearData();
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	//var nRow	= ds_input.addRow();
	var sDateS	= div_search.cp_periodCal.getData()[0];
	var sDateE	= div_search.cp_periodCal.getData()[1];
	var sawonCD	= comSys.transNullToEmpty(div_search.edt_SawonCd.value); //사원코드
	var	cType	= comSys.transNullToEmpty(div_search.Combo00.value);	 //콤보박스(사건번호,채무자,채권자)
	var	inputType	= comSys.transNullToEmpty(div_search.edt_gbn.value); //입력조건
	
	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "시작일자", sDateS);
	ds_input.setColumn(0, "종료일자", sDateE);
	ds_input.setColumn(0, "사원코드", sawonCD);	
	ds_input.setColumn(0, "조건"	 , cType);
	ds_input.setColumn(0, "입력조건", inputType);


	fsp_clear();
	fsp_addSearch("risk:JudicialAffairsManagementPgm_s", false);
	
	// connect the server  
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""						// args 
//		,"점포코드="+sDeptCd+" 시작일자="+sDateS+" 종료일자="+sDateE// args 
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
    if(!comSys.isDsUpdateChk(ds_list)){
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
			  "risk:JudicialAffairsManagementPgm_iu"	// insert
			, "risk:JudicialAffairsManagementPgm_iu"	// update
			, "risk:JudicialAffairsManagementPgm_d"	// delete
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

/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	    
 // 오늘날짜 가져오기
	var objDate = new Date();
	
	var sDate = objDate.toFormatString("%Y%m%d");

	//기본값 셋팅
	var nRow; 
	nRow = ds_list.addRow();
		
	ds_list.setColumn(nRow,"접수일",sDate);
}

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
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
      comSys.exportExcel2(exGrid01, "","Sheet1",false);   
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
    if(ErrorCode > -1)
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
		ds_list.setColumn(nRow,	"첨부파일", "");
		ds_list.setColumn(nRow,	"파일경로", "");
		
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
* 사원찾기 / 초기화
*/
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		if(!Base.isEmpty(rtn)) {
			div_search.edt_SawonCd.value = rtn[0];
			div_search.edt_SawonNm.value = rtn[1];
		} else {
			div_search.edt_SawonCd.value = "";
			div_search.edt_SawonNm.value = "";
		}   
		
    } else if(nActType == "G") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
		
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(nRow, "수신자"	, rtn[0]);
			nDataset.setColumn(nRow, "수신자명"	, rtn[1]);
			nDataset.setColumn(nRow, "사업단코드"	, rtn[45]);
			nDataset.setColumn(nRow, "사업단명"	, rtn[46]);
		}
    } else if(nActType == "G1") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
		
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(nRow, "채무자"	, rtn[1]);
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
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
 
//
function fn_gridSetCellProperty(uniqueness,strBand,nCellIdx,strPropID,varValue,type,component){
	if (uniqueness == "F") {
		exGrid00.setCellProperty( strBand
								  , nCellIdx
								  , strPropID
								  , "expr:"
								   +"(gv_orgAuthCode != '00')"
								   +"? '"+type+"' : '"+component+"'");
	} else {
		exGrid00.setCellProperty( strBand
								  , nCellIdx
								  , strPropID
								  , "expr:"
								   +"(gv_orgAuthCode != '00')"
								   +"? '' : '"+component+"'");
	}
}


//그리드 setCellProperty 설정 특이케이스
function fn_gridSetCellProperty2(){

	///*****첨부파일 다운******///
	exGrid00.setCellProperty( "Body"
							  , 18
							  , "displaytype"
							  , "expr:"
								+"(gv_orgAuthCode == '00' || gv_orgAuthCode == '01')" //00 : 본사, 01:사업단
								+"&&"
								+"getRowType(currow) == Dataset.ROWTYPE_NORMAL" //rowtype가 normal일때 버튼, 아니면 막기
								+" ? 'button' : 'normal'");
								
	exGrid00.setCellProperty( "Body"
							  , 18
							  , "edittype"
							  , "expr:"
								+"(gv_orgAuthCode == '00' || gv_orgAuthCode == '01')" //00 : 본사, 01:사업단
								+"&&"
								+"getRowType(currow) == Dataset.ROWTYPE_NORMAL"
								+"? 'button' : 'none'");
								
	exGrid00.setCellProperty( "Body"
							  , 18
							  , "text"
							  , "expr:"
								+"(gv_orgAuthCode == '00' || gv_orgAuthCode == '01')" //00 : 본사, 01:사업단
								+"&&"
								+"getRowType(currow) == Dataset.ROWTYPE_NORMAL"
								+"? '다운' : ''");
								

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

 /**
 * 사번찾기 팝업띄우기 
 */
function fnc_grd_btn_click(){
	ds_info.setColumn(0,"사원코드","");
	ds_info.setColumn(0,"사원명","");
	fn_sawonSearch(ds_info);
}

/**
 * 그리드내 사번찾기 버튼클릭시 
 */
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo){

	var cRow		= ds_list.rowposition;
	var choiceRow	= ds_list.getRowType(cRow);
	var tooltip		= obj.getCellProperty("body",e.col,"tooltiptext");
	
	if (Base.isEmpty(tooltip)){
		return;
	}
	
	if (tooltip == "사원찾기" && gv_orgAuthCode == "00") {
		fn_schSawon("G", ds_list, "", "");
	}
	
	if (tooltip == "채무자" && gv_orgAuthCode == "00") {
		fn_schSawon("G1", ds_list, "", "");
	}

	// 첨부파일클릭시
	if(tooltip == "업로드" && gv_orgAuthCode == "00"){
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
					var rtn = HttpObject00.upload(FV_DOCU_ROOT+"FILE/fileUpload_50mb.jsp?PATH=FILE/Insa/JudicialAffairs&FILE=" + fileName, FileDialog.LOAD, vFile_up, true);
					comSys.showMsg("첨부파일을 올린 후 '저장'을 꼭 하시기 바랍니다.", "I");
				}
			} catch(ex) {
				this.setWaitCursor(false);
				trace("첨부파일 업로드 오류");
			}
		}
	}
	
	if(tooltip == "다운로드" && choiceRow == Dataset.ROWTYPE_NORMAL){	
		var nRow	= ds_list.rowposition;
		var nFileNM = ds_list.getColumn(nRow, "첨부파일");

		if(Base.isEmpty(nFileNM)){
			comSys.showMsg("첨부 파일이 없습니다.", "I");
			return;
		}
		fn_downSingleFile(
             //FV_DOCU_ROOT+"FILE/fileDownload.jsp?PATH=FILE/Insa/JudicialAffairs&FILE="
             FV_DOCU_ROOT+"FILE/fileDownload.jsp?file=Insa/JudicialAffairs/"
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
	
	if(tooltip == "첨부삭제" && gv_orgAuthCode == "00"){
		var nRow	= ds_list.rowposition;
		var nFileNM = ds_list.getColumn(nRow, "첨부파일");
		
		if(!Base.isEmpty(nFileNM)) {
			if(comSys.showMsg(" 첨부 파일을 삭제하시겠습니까?\n\n ※삭제 후에는 복구가 불가능합니다.", "Q")) {
				transaction("fileDel"
					, FV_DOCU_ROOT+"FILE/fileDelete.jsp?PATH=FILE/Insa/JudicialAffairs&FILE=" + nFileNM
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
		
		ds_list.setColumn(nRow,	"첨부파일"	,	e.errormsg);
		ds_list.setColumn(nRow,	"파일경로"	,	FV_DOCU_ROOT+"FILE/Insa/JudicialAffairs/" + e.errormsg);
	} else {
		comSys.showMsg("첨부 파일 등록이 실패되었습니다.\n" + e.errormsg, "I");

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

