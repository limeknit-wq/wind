/********************************************************************************
 * Name			: DocumentMaster.xfdl
 * Title		: 문서수발대장
 * Desc			: 문서수발대장
 * 작성자		: 손혜진
 * 작성일		: 2016.02.11
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 

 var fv_today;
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	//밸리데이션 설정
 	
	Tab00.tpg_regList.exGrid00.valid = "행랑발송일|required^발송사원코드|required^발송형태|required^건수|required^수령구분|required^수령상세|required";

    //공통코드 설정
	var param = [
			 {code:"SY78", dsName:"ds_SY78",selecttype:"A",targetObj:div_search.cbo_chkYn}
			 ,{code:"SY78", dsName:"ds_SY78_t",selecttype:"S",targetObj:Tab00.tpg_docChkList.cbo_chkYn}
			 
			 //문서수발대장
			,{code:"SY76", dsName:"ds_SY76_G",targetObj:Tab00.tpg_regList.exGrid00,bindcolumn:"발송형태",edit:false}
			,{code:"SY77", dsName:"ds_SY77_G",targetObj:Tab00.tpg_regList.exGrid00,bindcolumn:"수령구분",edit:false}
			 
			 //문서수령확인(본사)
 			,{code:"SY78", dsName:"ds_SY78_G",targetObj:Tab00.tpg_docChkList.exGrid00,bindcolumn:"수령여부",edit:false}
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	channel_Gbn();
	
	fv_today = Base.date.getDate();
}  
 
 /**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	ds_SY78_t.deleteRow(1);
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
/**
 * 조회
 */
function fn_search()
{
	var tpgId = Tab00.components[Tab00.tabindex];

	tpgId.exGrid00.clear();
	var outDs = tpgId.exGrid00.binddataset;
	
 	var dateGbn = div_search.cbo_dateGbn.value;
 	var fromTo = div_search.cp_periodCal00.getData();
 	var chkYn = comSys.transNullToEmpty(div_search.cbo_chkYn.value);
	var Dept = fn_ogranLastVal();
	
	
	switch(tpgId.name){
		case "tpg_regList":
			outDs = "ds_regList"
			workGbn = "등록";
			break;
		case "tpg_docChkList":
			outDs = "ds_docChkList"
			workGbn = "승인";
			break;
	}

	ds_input.clearData();
	var nRow = ds_input.addRow();
	ds_input.setColumn(0,"일자구분",dateGbn); 
	ds_input.setColumn(0,"시작일자",fromTo[0]); 
	ds_input.setColumn(0,"종료일자",fromTo[1]); 
	ds_input.setColumn(0,"수령여부",chkYn); 
	ds_input.setColumn(0,"점포코드",Dept);
	ds_input.setColumn(0,"업무구분",workGbn);
	
	fsp_clear();
	fsp_addSearch("insaorg:DocumentMaster_01_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,outDs+"=ds_output"	// outDs
		,"업적년월=202006" // args 
		,"fn_afterSearch"
		,true
		);	
}
/**
 *  사업단 조회
 */
function channel_Gbn()
{
	fsp_clear();
	fsp_addSearch("insaorg:DocumentMaster_Gbn", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_channelGbn=ds_output"	// outDs
		,"" // args 
		,"fn_afterSearchGbn"
		,true
		);
}

/**
 * 저장 호출
 */
function fn_save()
{	
	var tpgId = Tab00.components[Tab00.tabindex];
	var inDs = tpgId.exGrid00.binddataset;
	var workGbn = tpgId.tooltiptext;
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(this.objects[inDs]))
	{
		comSys.showMsg("I0010","I"); 
		return;
	}	
    
    if(tpgId.name == "tpg_regList"){
		//밸리데이션 체크
		if(!comValid.isValid(tpgId.exGrid00)) return;

		var fRow = ds_regList.findRowExpr("getRowType(currow) <> Dataset.ROWTYPE_NORMAL && 수령구분 == '사업단' && Base.isEmpty(수령사업단)");
 	
		if(fRow > -1){
			comSys.showMsg("수령구분이 사업단일 경우 사업단을 입력해주시기 바랍니다.","W");
			ds_regList.rowposition = fRow;
			return;
		}
		
		fRow = ds_regList.findRowExpr("getRowType(currow) <> Dataset.ROWTYPE_NORMAL && 수령구분 == '지점' && Base.isEmpty(수령지점)");
		
		if(fRow > -1){
			comSys.showMsg("수령구분이 지점일 경우 지점을 입력해주시기 바랍니다.","W");
			ds_regList.rowposition = fRow;
			return;
		}
	}else{
		var fRow = ds_docChkList.findRowExpr("체크 == '1' && 수령여부 == 이전_수령여부 && 수령일자 == 이전_수령일자 && 확인비고 == 이전_확인비고 && 확인사원코드 == 이전_확인사원코드");
		
		if(fRow > -1){
			comSys.showMsg("변경 데이터가 없습니다.\r확인후 진행해 주시기 바랍니다.","W");
			ds_docChkList.rowposition = fRow;
			return;
		}
	}
	
    //저장하시겠습니까 질의
    if(!comSys.showMsg("C0001","Q")) return;
		
	fsp_clear();
	fsp_addSave(
		  "insaorg:DocumentMaster_01_i"	// insert
		, "insaorg:DocumentMaster_01_u"	// update
		, "insaorg:DocumentMaster_01_d" // delete
		, ""	// flag column 명
		, ""	// key sql id
		, 0	// key 증가 값
		, "" 
		, 0 
		, "N"	// 실행타입 //프로시저는 N:normal
	);
	// 서버 호출 
	
	
	fsp_callService(
		""
		,""
		,"ds_input="+inDs+":U" 	// inDs
		,""	// outDs
		,"업무구분="+workGbn	// args 
		,"fn_afterSave"
		,false
	);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {

	if(!comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) return;
	
	var tpgId = Tab00.components[Tab00.tabindex];
	comSys.exportExcel2(tpgId.exGrid00, "","Sheet1",false);   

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
	var outDs = "";
	
	var tpgId = Tab00.components[Tab00.tabindex];
	if (tpgId.name == "tpg_regList") {
	
		outDs = ds_regList;

	}else{
		outDs = ds_docChkList;
	}

	tpgId.sta_gridListCnt.text = comSys.getGridRowCntText(outDs);
}

/**
 * 사업단 조회 콜백
 */
function fn_afterSearchGbn(ErrorCode, ErrorMsg)
{
	 if(ErrorCode > 0)
    {
        comSys.showMsg("E0001","W");
    }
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


/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

// 선택된 조직 최종값
function fn_ogranLastVal() {
	var aData	= div_search.exOrg_dept.getData();
	var sDeptCd	= "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}
   
	if(sDeptCd == "") {
		sDeptCd = "0000000000";  /// 회사전체...
	}
	
	return sDeptCd;
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	    
 
	var nRow = ds_regList.addRow();
	
	ds_regList.setColumn(nRow,"행랑발송일",fv_today);
	ds_regList.setColumn(nRow,"발송사원코드",gv_userId);
	ds_regList.setColumn(nRow,"발송사원명",gv_userName);
	ds_regList.setColumn(nRow,"발송건수",1);
 
}



/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_regList.enableevent = false;
	ds_regList.deleteRow(ds_regList.rowposition);
	ds_regList.enableevent = true;

}


/**
 * 탭별 그리드내 사번찾기 버튼클릭시 
 */
function fn_grd_cellclick(obj:Grid, e:GridClickEventInfo)
{	
	var tooltipStr = obj.getCellProperty("body",e.col,"tooltiptext");
	var Gbn_level = ds_regList.getColumn(ds_regList.rowposition,"수령구분");
	var Receive_reg = ds_regList.getColumn(ds_regList.rowposition,"수령여부");
	var Receive_doc = ds_docChkList.getColumn(ds_docChkList.rowposition,"수령여부");
	
	if(Receive_reg != "수령완료" && tooltipStr == "발송"){
		var objDs = this.objects[obj.binddataset];
		
		fn_schSawon(objDs, tooltipStr);
		
	}else if( Receive_doc != "수령완료" && tooltipStr == "확인" ){
		var objDs = this.objects[obj.binddataset];
		
		fn_schSawon(objDs, tooltipStr);
	}else if( Receive_reg != "수령완료" && tooltipStr == "조직" && (Gbn_level == "사업단" || Gbn_level== "지점")){
		var oArgs = {};    
		var rtn = comSys.openPopup("Insaorg::OrgList_p01.xfdl", "OrgList_2", oArgs);	
				   
		if(!Base.isEmpty(rtn)) {
		
			if(Gbn_level == "사업단" &&!Base.isEmpty(rtn[13])){ // rtn[13]: 본부명
				comSys.showMsg("사업단까지만 선택 가능합니다.","W");
				return;
			}
		
			if(Gbn_level == "지점" &&!Base.isEmpty(rtn[15])){ //rtn[15]: 센터명
				comSys.showMsg("지점까지만 선택 가능합니다.","W");
				return;
			}
			
			if(Gbn_level == "지점" &&Base.isEmpty(rtn[14])){ // rtn[14]: 지점명
				comSys.showMsg("지점까지 선택 해주시기바랍니다.","W");
				return;
			}
			
			ds_regList.setColumn(ds_regList.rowposition, "수령점포코드", rtn[0]);        
			ds_regList.setColumn(ds_regList.rowposition, "수령사업단",	 rtn[12]);
			ds_regList.setColumn(ds_regList.rowposition, "수령본부",	 rtn[13]);
			ds_regList.setColumn(ds_regList.rowposition, "수령지점",	 rtn[14]);
		}
		return;
	}
	
}

/**
* 사원찾기 / 초기화
*/
function fn_schSawon(objDs:Dataset,colNM) {
	
	var oArgs = {};
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
	
	var nRow = objDs.rowposition;
    
    objDs.setColumn(nRow,colNM+"사원코드","");
	objDs.setColumn(nRow,colNM+"사원명","");
	
	if(!Base.isEmpty(rtn)) {
	
		objDs.setColumn(nRow,colNM+"사원코드",rtn[0]);
		objDs.setColumn(nRow,colNM+"사원명",rtn[1]);

	}
}

/**
* 수령확인
**/
function ds_docChkList_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	if(e.columnid <> "수령여부") return;
	
	if(e.newvalue == "수령완료"){
		obj.setColumn(e.row,"수령일자",fv_today);
		obj.setColumn(e.row,"확인사원코드",gv_userId);
		obj.setColumn(e.row,"확인사원명",gv_userName);
	}else if(e.newvalue == "신청"){
		obj.setColumn(e.row,"수령일자","");
		obj.setColumn(e.row,"확인사원코드","");
		obj.setColumn(e.row,"확인사원명","");
	}else{
		obj.setColumn(e.row,"수령일자","");
		obj.setColumn(e.row,"확인사원코드",gv_userId);
		obj.setColumn(e.row,"확인사원명",gv_userName);
	}
	
	// 수령여부 값 변경시 자동 체크   
	var oldYN = obj.getColumn(e.row,"이전_수령여부");
	if(e.newvalue != oldYN){
		obj.setColumn(e.row,"체크",1);
	}else{
		obj.setColumn(e.row,"체크",0);
	}
	
}


/**
* 수령여부 일괄 적용
**/
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var fRow = -1;
	
	fRow = ds_docChkList.findRowExpr("수령여부 == '수령완료' && 체크 == '1'");
	
	if(fRow > -1){
		alert("이미 수령완료된 문서가 존재합니다. 수령여부 재조회 후 처리하세요.");
		return;
	}
	
	var chkYn = Tab00.tpg_docChkList.cbo_chkYn.value;
	
	if(Base.isEmpty(chkYn) || chkYn == "신청"){
		alert("적용할 수령상태를 선택하세요.");
		return;
	}
	
	fRow = ds_docChkList.findRow("체크","1");
	
	if(fRow < 0){
		alert("적용할 문서를 선택하세요.");
		return;
	}
	
	if(!comSys.showMsg(chkYn+" 상태로 일괄 적용 하시겠습니까?","Q")) return;
	
	for(var i=0;i<ds_docChkList.rowcount;i++){
		if(ds_docChkList.getColumn(i,"체크") == "1"){
			ds_docChkList.setColumn(i,"수령여부",chkYn);
			ds_docChkList.setColumn(i,"확인사원코드",gv_userId);
			ds_docChkList.setColumn(i,"확인사원명",gv_userName);
			
			if(chkYn == "수령완료"){
				ds_docChkList.setColumn(i,"수령일자",fv_today);
			}else{
				ds_docChkList.setColumn(i,"수령일자","");
			}
			
		}
		
	}
}


//복사하기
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
* 문서수령확인(본서) 권한 제어
**/
function Tab00_canchange(obj:Tab, e:TabIndexChangeEventInfo)
{
	var tpgId = obj.components[e.postindex];
	if (tpgId.name == "tpg_docChkList" && !(gv_AuthCode == '00001' || gv_AuthCode == '00005' || gv_AuthCode == '00010' 
	    || gv_AuthCode == '00011' || gv_AuthCode == '00040' || gv_AuthCode == '00041')) {
		alert("본사/사업단/지점 권한입니다.");
		return false;
	}
}

/**
* 수령구분 제어
**/
function ds_regList_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	if(e.columnid <> "수령구분") return;
	
	if(e.newvalue == "본사"){
		ds_regList.setColumn(e.row,"수령점포코드","0000000005");
	}else{
		ds_regList.setColumn(e.row,"수령점포코드","");
	}
}
