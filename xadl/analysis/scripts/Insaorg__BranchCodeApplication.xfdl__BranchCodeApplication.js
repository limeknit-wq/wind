/********************************************************************************
 * Name			: InsureCommunicationNetwork.xfdl
 * Title		: 원수사 점포코드/원수사 담당자
 * Desc			: 원수사 점포코드/원수사 담당자
 * 작성자		: S.H.J
 * 작성일		: 2016.06.10
 * 변경사항	:  
	
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_deptLevel = 3;

var fv_orgAuthCode = gv_orgAuthCode;
var today;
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
			{code:"IS01", dsName:"ds_IS01", selecttype:"A", targetObj:div_search.cbo_insure}
		, {code:"HU262", dsName:"ds_HU262_2",selecttype:"S", targetObj:Combo00} // 본사처리상태
		,	{code:"IS20", dsName:"ds_IS20", targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"지역코드", edit:false} // 지역코드
		,	{code:"IS20", dsName:"ds_IS20", targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"지역코드", edit:false} // 지역코드
		,	{code:"IS01", dsName:"ds_IS01_2", targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"보험사코드", edit:false} // 보험사코드
		, {code:"HU262", dsName:"ds_HU262", targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"본사처리상태", edit:false} // 본사처리상태
 
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
 
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	// 그리드,점포리스트 콤보 셋팅가져오기
    //fnc_getDept(); 
    
    ds_IS01.updateSortGroup("S:+NO_SORT");	
    
    fn_ExcelData();
    
    //보험사코드
    fn_InsureSearch();
    
    //Excel2 다운 권한설정
    if (fv_btnYN_excel =='T'){
		div_search.Button00.visible = true;
	}
	else {
		div_search.Button00.visible = false;
	}
	today 	= Base.date.getDate();
	div_search.cp_periodCal_btn00.setData(["20000101", today]);
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{

}

/**
 * 보험사 코드 불러오기
 */
function fn_InsureSearch(){
	fsp_clear();
	fsp_addSearch("common:Insure_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_insureCD=ds_output"	// outDs
		,"MOD=A"// args 
		,""
		,true
		);
}
/**
*
**/

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
 /**
 * 조회
 */
function fn_search()
{
	var sDeptCd = fn_ogranLastVal();
	var	sGbn = comSys.transNullToEmpty(div_search.cbo_sGbn.value);
	var	sInsureCd = comSys.transNullToEmpty(div_search.cbo_insure.value);
	var	sCheck = comSys.transNullToEmpty(div_search.cbo_check.value);
	var	sDate = comSys.transNullToEmpty(div_search.cp_periodCal_btn00.getData()[0]);
	var	eDate = comSys.transNullToEmpty(div_search.cp_periodCal_btn00.getData()[1]);
	var	sDateGbn = comSys.transNullToEmpty(div_search.cbo_dateGbn.value);
	
// 	ds_list.clearData();
// 	ds_list2.clearData();
	ds_input.clearData();
	var nRow = ds_input.addRow();
	ds_input.setColumn(nRow,"점포코드",sDeptCd);
	ds_input.setColumn(nRow,"신청구분",sGbn);
	ds_input.setColumn(nRow,"보험사코드",sInsureCd);
	ds_input.setColumn(nRow,"본사미처리건",sCheck);
	ds_input.setColumn(nRow,"조회시작일",sDate);
	ds_input.setColumn(nRow,"조회종료일",eDate);
	ds_input.setColumn(nRow,"일자구분",sDateGbn);
	
	switch(Tab00.tabindex) {
		case 0 : 
			ds_input.setColumn(nRow,"화면구분",'01');
			var ds = "ds_list";
		break;
		
		case 1 : 
			ds_input.setColumn(nRow,"화면구분",'02');
			var ds = "ds_list2";
		break;
	
	}
	
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:BranchCodeApplication_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		, ds+"=ds_output"	// outDs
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

    if(Tab00.tabindex == 0){
    
		alert("소속별조회 탭에서는 저장이 불가합니다.");
		return;
    }
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list2))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    //밸리데이션 체크
   
	if(!comValid.isValid(Tab00.tabpage2.exGrid00)) return;
   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		var sNo = ds_list2.getColumn(ds_list2.rowposition,"상세일련번호");
		fsp_clear();
		fsp_addSave(
					  ""   									// insert
					, "10.metlife/insaorg:BranchCodeApplication_p01_iu2"	// update
					, "" 	    							// delete
					, ""									// flag column 명
					, ""									// key sql id
					, 0										// key 증가 값
					, "" 
					, 0 
					, "N"									// 실행타입 //프로시저는 N:normal
				);
		// 서버 호출 
		fsp_callService(
					""
					,""
					,"ds_input_detail=ds_list2:U"		// inDs
					,""							// outDs
					,""						// args 
					,"fn_afterSave"
					,false
					,false
					,true
					,""
				);
	}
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

	switch(Tab00.tabindex) {
		case 0 : 
			var grid = Tab00.tabpage1.exGrid01;
			var ds = ds_list;
			var ds_excel = ds_list_excel;
		break;
		
		case 1 : 
			var grid = Tab00.tabpage2.exGrid01;
			var ds = ds_list2;
			var ds_excel = ds_list2_excel;
		break;
	} 
	ds_excel.clearData();
	for(var i=0; i<ds.rowcount; i++)
	{
		if(ds.getColumn(i,"CHK") == 1){
			var nRow = ds_excel.addRow();
			ds_excel.copyRow(nRow, ds, i);
		}
	}
	if (ds_excel.rowcount < 1){
		comSys.showMsg("선택된 데이터가 없습니다.","I");
		return;
	}
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel2(grid, "","Sheet1",false);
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

	switch(Tab00.tabindex) {
		case 0 : 
			
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
		break;
		
		case 1 : 
			
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_list2);
		break;
	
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
        
       // div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
        fn_search();
    }
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

/**
 * 선택된 조직 최종값
 */
 function fn_ogranLastVal()
{
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      sDeptCd = '0000000000';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 
 
/**
 * Excel Upload 함수
 */ 
function fnc_exUpload(upObj:Dataset) {
	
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
		ds_list.updatecontrol = false;
		//fv_saveBtn.enable = true;
		fn_excelMatching();
	}
    
    this.setWaitCursor(false, true);
    
}


/**
 * 엑셀 콜백
 */
function fn_excelMatching()
{	
	var sInsure ="";
	
	for (var i=0; i<ds_list.getRowCount(); i++) {
	
	 sInsure = comSys.transNullToEmpty(ds_list.getColumn(i,"보험사코드"));
		
		if(!Base.isEmpty(sInsure)){

			ds_list.setRowType(i,Dataset.ROWTYPE_INSERT);
			
			ds_insureInfo.filter( "보험사명 == '" + ds_list.getColumn(i,"보험사코드") + "'" );
			
			ds_list.setColumn(i,"보험사코드",ds_insureInfo.getColumn(0,"보험사코드"));
                   
		}
	}
	
	ds_list.updatecontrol = true;
 
}



/**
 * 엑셀 매칭 데이터
 */ 
function fn_ExcelData(){
	
 
	fsp_clear();
	fsp_addSearch("insaorg:InsureCommunicationNetwork_excel", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_insureInfo=ds_output2"	// outDs
		,""// args 
		,""
		,true   //isErrorNotCall
 
	);
	
	
}

// 그리드,점포리스트 콤보 셋팅가져오기


function fnc_getDept(){
	
	
	var today = Base.date.getDate();
	
	ds_inputExcel.setColumn(0, "점포코드", '0000000001');
	ds_inputExcel.setColumn(0, "직할여부", '');
	ds_inputExcel.setColumn(0, "지역", '');
	ds_inputExcel.setColumn(0, "주소", '');
	ds_inputExcel.setColumn(0, "기준년월",  today.substring(0,6));
	ds_inputExcel.setColumn(0, "점포명", '');
   
	fsp_clear();
	fsp_addSearch("insaorg:InsureCommunicationNetwork_s2", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_inputExcel"    // inDs
		,"ds_DeptList=ds_output"	// outDs
		,""	// args 
		,""
		,true
		);
	
 
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

/**
 * 그리드 보험사 콤보 선택시 제어
 */
function exGrid00_ondropdown(obj:Grid, e:GridEditEventInfo)
{
	if(e.col == 4){
		ds_insureCD.filter("YN_USE == 'T'");
	}
}

function exGrid00_oncloseup(obj:Grid, e:GridEditEventInfo)
{
	if(e.col == 4){
		ds_insureCD.filter("");
	}
}

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrid00;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}


function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	
	var oArgs = {pv_sOrgCd: ''};
	var rtn;

	rtn = comSys.openPopup("Insaorg::BranchCodeApplication_p01.xfdl", "BranchCodeApplication_p01", oArgs);

}

function exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var oArgs = {pv_sOrgCd: ds_list.getColumn(ds_list.rowposition, "점포코드")};
	var rtn;

	rtn = comSys.openPopup("Insaorg::BranchCodeApplication_p01.xfdl", "BranchCodeApplication_p01", oArgs);
}

/** 
* tab 변경후
**/
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{

	if (e.postindex == 0){
		div_search.cbo_insure.index = 0;
		div_search.cbo_insure.enable = false;
		Combo00.visible = false;
		btn_check.visible = false;
		btn_date.visible = false;
		Calendar00.visible = false;
	} else {
	
		div_search.cbo_insure.enable = true;
		Combo00.visible = true;
		btn_check.visible = true;
		btn_date.visible = true;
		Calendar00.visible = true;
	}
}


/**
* 처리상태 일괄반영
**/
function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var sData  = Combo00.value; //변경할 상태값
	var sText  = '처리상태'; //텍스트

	var ds = ds_list2;

	
	if (ds.rowcount == 0){
        comSys.showMsg("조회된 데이터가 없습니다.","E",["오류"]);
        return false;
    }
    
    var choice_count = 0;
    for(var i = 0; i < ds.getRowCount(); i++){
		if(ds.getColumn(i,"CHK") == "1"){	
			choice_count++;
		}
    }
    if(choice_count == 0){
		comSys.showMsg(sText+"를 반영할 데이터를 선택하십시오.","E",["오류"]);
		return false;
    }
    if(Tab00.tabindex <> 3){
		for (var i=0; i<ds.getRowCount(); i++) {
			if(ds.getColumn(i,"CHK") == "1"){
				ds.setColumn(i, "본사처리상태", sData);
			}  
		}
	}
	comSys.showMsg(choice_count+"건의 처리상태가 변경되었습니다. 저장해야 완전히 반영됩니다.","I");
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
function btn_state_onclick(obj:Button,  e:ClickEventInfo)
{
	var sDate = Calendar00.value;
	if (Base.isEmpty(sDate)) {
		comSys.showMsg("변경할 해촉예정일을 입력해주세요.", "I");
		Calendar00.setFocus();
		return;
	}
	if (ds_list2.getCaseCount("CHK == 1") < 1){
		comSys.showMsg("변경할 데이터를 선택하세요.", "I");
		return;
	}
	if(comSys.showMsg("[ "+ds_list2.getCaseCount("CHK == 1")+ " 건]을 해촉예정일을 입력 하시겠습니까?\n\n※값변경 후 '저장' 필수!!","Q")) {
		var chkYN = 0;
		var state = "";
		var rowType;
		
		for(var i = 0; i < ds_list2.getRowCount(); i++){
				
			state = ds_list2.getColumn(i,"본사처리상태");
			chkYN = ds_list2.getColumn(i,"CHK");
			rowType = ds_list2.getRowType(i);
			if (chkYN == 1 && state == "02") {
				comSys.showMsg("선택된 사원 중에 '본사승인'된 사원이 있습니다.", "E");
				return;
			}
		} //for
		for(var i = 0; i < ds_list2.getRowCount(); i++){
				
			state = ds_list2.getColumn(i,"본사처리상태");
			chkYN = ds_list2.getColumn(i,"CHK");
			rowType = ds_list2.getRowType(i);
			if (chkYN == 1) {
				ds_list2.setColumn(i,"본사처리완료예정일", sDate );
			}
		} //for
		

	
	}
}
