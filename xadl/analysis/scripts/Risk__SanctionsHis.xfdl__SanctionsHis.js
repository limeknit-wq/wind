/********************************************************************************
 * Name			: SanctionsHis.xfdl
 * Title		: 기관제재등록관리
 * Desc			: 기관제재등록관리
 * 작성자		: 박지영
 * 작성일		: 2021.04.19
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드 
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
		 {code:"MRM201", dsName:"ds_MRM201", selecttype:"A", targetObj:div_search.cbo_YN02} //사유분류
		,{code:"MRM202", dsName:"ds_MRM202"} //제재구분
		,{code:"HU202", dsName:"ds_HU202",	selecttype:"A", targetObj:div_search.cbo_matching00} //재직구분
		
		,{code:"MRM201", dsName:"ds_MRM201_1",	targetObj:exGrid00, bindcolumn:"사유분류"}
		,{code:"MRM202", dsName:"ds_MRM202_1",	targetObj:exGrid00, bindcolumn:"제재구분"}
		,{code:"HU202", dsName:"ds_HU202_1",	targetObj:exGrid00, bindcolumn:"재직구분", edit:false}
		
		,{code:"MRM201", dsName:"ds_excel_cause00",targetObj:exGrid02} //사유분류 엑셀 참고용
		,{code:"MRM202", dsName:"ds_excel_cause01",targetObj:exGrid02} //제재구분 엑셀 참고용
	];
	
	// 공통코드 가져오기
	gfn_comCode(param);
	
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var yymm =  today.substring(0,6);
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal.setData([yymm+"01", today]);
	
	reception(); //접수처 조회
	fn_setChkBox(); //체크박스 생성(제재구분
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
function fn_search() {
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var sDate = div_search.cp_periodCal.getData()[0];
	var eDate = div_search.cp_periodCal.getData()[1];
	var sawonCD	= comSys.transNullToEmpty(div_search.edt_SawonCd.value); //관련사원코드
	var isType = comSys.transNullToEmpty(div_search.cbo_matching00.value); //재직여부
	var causeCD	= comSys.transNullToEmpty(div_search.cbo_insCd.value); //접수처
	var sayuBig	= comSys.transNullToEmpty(div_search.cbo_YN02.value); //사유
	var ItemGBN = ItemDtlCHECK();

	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "시작일자", sDate);
	ds_input.setColumn(0, "종료일자", eDate);
	ds_input.setColumn(0, "관련사원코드", sawonCD);
	ds_input.setColumn(0, "재직여부", isType);
	ds_input.setColumn(0, "접수처", causeCD);
	ds_input.setColumn(0, "제재구분", ItemGBN);
	ds_input.setColumn(0, "사유분류", sayuBig);

	fsp_clear();
	fsp_addSearch("risk:SanctionsHis_s", false);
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
    
    //밸리데이션 체크
	if(!comValid.isValid(exGrid00)) return;

	// 저장 확인 메세지
	if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			"risk:SanctionsHis_i"	 // insert
			, "risk:SanctionsHis_u" // update
			, "risk:SanctionsHis_d" // delete  
			, ""									 // flag column 명
			, ""									 // key sql id
			, 0										 // key 증가 값
			, "" 
			, 0 
			, "N"									// 실행타입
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
	
	ds_list.setColumn(nRow, "접수일자", sDate);
}


/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	var choice_count = 0;
    for(var i = 0; i < ds_list.getRowCount(); i++){
		if(ds_list.getColumn(i,"CHK") == "1"){	
			choice_count++;
		}
    }
    
    if(choice_count == 0){
		ds_list.enableevent = false;
		ds_list.deleteRow(ds_list.rowposition);
		ds_list.enableevent = true;
			
		return false;
	} 
	else {
	
		for(var i=ds_list.getRowCount(); i>= 0; i--) {
			if(ds_list.getColumn(i,"CHK") == "1"){
				ds_list.deleteRow(i);
			}
		}
	}

	comSys.showMsg(choice_count+"건이 삭제되었습니다. ※저장필수.","Q");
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
		comSys.exportExcel2(exGrid00, "","Sheet1",false);   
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

function fn_afterReception(ErrorCode, ErrorMsg) 
{
	if(ErrorCode > -1) 
	{
        ds_receGbn01.copyData(ds_receGbn);
        ds_excel_cause.copyData(ds_receGbn);
        ds_receGbn.insertRow(0);
        ds_receGbn.setColumn(0,"NM_CODE","- 전체 -");
        div_search.cbo_insCd.index = 0;
    }
}
/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
/**
 * 선택된 조직 최종값
 */
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code)) sDeptCd = aData[i].code;
	}
   
	if(sDeptCd == "") {
		sDeptCd = gv_DeptCode;	/// 회사전체...
	}
   
	return sDeptCd;
}

/**
* 사원찾기 / 초기화
*/
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
    if(Base.isEmpty(rtn)) return;
    
    switch(nActType){
		case "S":
			div_search.edt_SawonCd.value = rtn[0];
			div_search.edt_SawonNm.value = rtn[1];
			break;
		case "G":
			nDataset.setColumn(nDataset.rowposition,nSawonCD,rtn[0]);
			nDataset.setColumn(nDataset.rowposition,nSawonNM,rtn[1]);
			nDataset.setColumn(nDataset.rowposition,"사업단",rtn[46]);
			nDataset.setColumn(nDataset.rowposition,"본부",rtn[6]);
			nDataset.setColumn(nDataset.rowposition,"지점",rtn[10]);
			nDataset.setColumn(nDataset.rowposition,"위촉일",rtn[26]);
			nDataset.setColumn(nDataset.rowposition,"해촉일",rtn[44]);
			nDataset.setColumn(nDataset.rowposition,"재직구분",rtn[22]);
			break;
    }       
    
}

function reception(){
	fsp_clear();
	fsp_addSearch("risk:SanctionsHis_rece_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""	// inDs
		, "ds_receGbn=ds_output"	// outDs
		, ""
		, "fn_afterReception"
		, true
	);
}
/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 사원 찾기
function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("S", ds_input, "", "");
}

// 사원 초기화
function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo) {
	div_search.edt_SawonCd.value = "";
	div_search.edt_SawonNm.value = "";
}

// 관련사원 찾기
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltiptext = obj.getCellProperty("body",e.cell,"tooltiptext");
	if(tooltiptext == "사원찾기"){
		fn_schSawon("G", ds_list, "사원코드", "사원명");
		return;
	}
}

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_exUpload(ds_excel_up);
}

/**
* 엑셀양식 다운
**/
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.ExportMultSheet("기관제재관리_양식", "exGrid01::업로드폼::TITLE1, exGrid02::(참고)접수처::TITLE2, exGrid05::(참고)사유분류::TITLE2, exGrid04::(참고)제재구분::TITLE2"); //Sheet1
}

// Excel Upload 함수
function fnc_exUpload(upObj:Dataset) {
	
	ds_list.clearData();
	ds_list.deleteAll();
	
	upObj.clearData();
	upObj.deleteAll();
	 
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
    
    if(upObj.rowcount > 0) {
  		fn_excelMatch();
  	}
    this.setWaitCursor(false, true);
}


/**
 * 엑셀 매칭
 */
function fn_excelMatch(){
	for (var i=0; i<ds_excel_up.getRowCount(); i++) {
		ds_list.addRow();
		
		var nRow = ds_excel_cause.findRow( "NM_CODE", ds_excel_up.getColumn(i,"접수처") );
        ds_list.setColumn(i,"접수처"  ,ds_excel_cause.getColumn(nRow,"CD_CODE"));
        
        ds_list.setColumn(i,"접수일자"  ,ds_excel_up.getColumn(i,"접수일자"));
        ds_list.setColumn(i,"사원코드"  ,ds_excel_up.getColumn(i,"사원코드"));
	
        var nRow = ds_MRM201.findRow( "NM_CODE", ds_excel_up.getColumn(i,"사유분류") );
        ds_list.setColumn(i,"사유분류"  ,ds_MRM201.getColumn(nRow,"CD_CODE")); 

        ds_list.setColumn(i,"상세사유"  ,ds_excel_up.getColumn(i,"상세사유"));
        
        var nRow = ds_MRM202.findRow( "NM_CODE", ds_excel_up.getColumn(i,"제재구분") );
        ds_list.setColumn(i,"제재구분"  ,ds_MRM202.getColumn(nRow,"CD_CODE")); 
        
        ds_list.setColumn(i,"제재상세구분"  ,ds_excel_up.getColumn(i,"제재상세구분"));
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


// 체크박스 동적 생성
function fn_setChkBox(gbn) {
	var chkDs, objDiv, chkName;
	var topVal		= 0;
	var leftVal		= 0;
	var rightVal	= 0;
	var chkCd, chkTxt;
	var preChkleft = 0;
	
	chkDs		= ds_MRM202;
	objDiv		= div_search.Div00;

	// 동적으로 체크박스 생성 (시작)  ----------------------------------
	// Div00 위치가 변동되면.. 반드시.. left,right,top,bottom 위치값 변경해야 함.
	 for(var i = 0; i < chkDs.rowcount; i++) {
		chkCd = chkDs.getColumn(i, "CD_CODE");
		chkTxt = chkDs.getColumn(i, "NM_CODE");
	
		var objChk = new CheckBox();
		
		objChk.init("chk_" + i, 50, 50, 50, 50);
				
		objChk.falsevalue = false;
		objChk.truevalue = true;
		objChk.positiontype = "position2";
		objChk.value = true;
		objChk.text = chkTxt;
		
		objDiv.addChild("chk_" + i, objChk);
		objChk.show();
	
		var length = chkTxt.length;
		
		if(length < 3 ) {
			widthVal = 60;
		} else if (length < 6) {
			widthVal = 90;
		} else {
			widthVal = 140;
		}
		
		// position2 방식으로 위치 재조정
		if( i == 0 ) {
			leftVal = 0;
			objChk.position2 = "absolute l:" + leftVal + " w:" + widthVal + " t:0 h:21";
		} else if (i == 1) {
			leftVal = parseInt(preChkwidth)+5;
			objChk.position2 = "absolute l:" + leftVal + " w:" + widthVal + " t:0 h:21";
		} else {
			leftVal = parseInt(preChkleft)+parseInt(preChkwidth)+5;
			objChk.position2 = "absolute l:" + leftVal + " w:" + widthVal + " t:0 h:21";
		}
		
		preChkleft = objChk.position2.left;
		preChkwidth = objChk.position2.width;
	}
	// 동적으로 체크박스 생성 (끝)  ----------------------------------
	
}

//계약상태상세구분값
function ItemDtlCHECK(){
    var ItemDtlGBN = new Array();
    
    for(var i=0; i<div_search.Div00.components.length; i++) {
		var check = div_search.Div00.components["chk_"+i];
		var checkCD = ds_MRM202.lookup("NM_CODE",check.text,"CD_CODE");
		
		if(check.value == true) {
			ItemDtlGBN.push(checkCD);
		}	
	}
	
    return ItemDtlGBN.join(",");
}


function fn_copyPaste_onkeydown(obj:exGrid, e:KeyEventInfo)
{
	if( e.ctrlKey && e.keycode == 67 ){
		gfn_CopyToClipboard(obj,"100");
	}
	else if( e.ctrlKey && e.keycode == 86 ){	
		gfn_CopyToClipboard(obj,"200");
	}

}
