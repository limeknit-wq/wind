/********************************************************************************
 * Name			: QualifiedFpReg.xfdl
 * Title		: 유자격자신청관리
 * Desc			: 유자격자신청관리
 * 작성자		: 김진영
 * 작성일		: 2019.11.14
 * 변경사항	:
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출

 // 오늘날짜 가져오기
var objDate = new Date(); 
 
var fv_sDate;
var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode  = '0000000000'; // 회사전체..코드
  
// 로그인 사원정보 가져오기
var fv_NO_EMP      			= gv_userId;	 // comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME  			= gv_userName;	 // comSys.getUserInfo("NM_KORNAME");
var fv_NM_SAWONGBN 			= gds_userInfo.getColumn(0,"사원구분");
var fv_OrgAuthCode 			= gv_orgAuthCode;//권한코드
var fv_CD_RESPONSIBILITIES	= gds_userInfo.getColumn(0,"CD_AUTHORITY");
var fv_retirement			= gds_userInfo.getColumn(0,"퇴직여부");

// 날짜 변수 설정
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;

// fv_OrgAuthCode == FP = 99, OM = 05, 본사 = 00
// fv_CD_RESPONSIBILITIES == 임원 = 00001, OM = 00024, admin = 00002
//var programID = gds_openMenu.getColumn(gds_openMenu.rowposition, "CD_PROGRAM");
var programID = parent.pv_menuId;
var FV_EMP_ORG_LEVEL = application.gds_userInfo.getColumn(0,"조직권한코드");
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
			//{code:"SY06", dsName:"ds_type",  selecttype:"A", inCd:["C102","C105"] ,targetObj:div_search.cbo_sGbn} //증명서종류
			{code:"HU263", dsName:"ds_HU263",  selecttype:"A" ,targetObj:div_search.cbo_sGbn} //유자격신청구분
			,{code:"HU264", dsName:"ds_HU264",  selecttype:"A", targetObj:div_search.cbo_sOption} // 신청항목
			
			
			,{code:"HU263", dsName:"ds_HU263_2", targetObj:exGrid00,bindcolumn:"신청구분",edit:false} //유자격신청구분
			,{code:"HU264", dsName:"ds_HU264_2",targetObj:exGrid00,bindcolumn:"신청항목",edit:false} // 신청항목
			,{code:"IS01", dsName:"ds_IS01", targetObj:exGrid00,bindcolumn:"신청보험사",edit:false} //신청보험사코드
			
			,{code:"HU263", dsName:"ds_HU263_2", targetObj:exGrid01,bindcolumn:"신청구분",edit:false} //유자격신청구분
			,{code:"HU264", dsName:"ds_HU264_2",targetObj:exGrid01,bindcolumn:"신청항목",edit:false} // 신청항목
			,{code:"IS01", dsName:"ds_IS01", targetObj:exGrid01,bindcolumn:"신청보험사",edit:false} //신청보험사코드
			
			
			,{code:"SY06", dsName:"ds_type2", inCd:["C102","C105","C107"] , targetObj:exGrid00,bindcolumn:"증명서종류",edit:false} //증명서종류
			,{code:"SY35", dsName:"ds_SY35_2", inCd:["00","04"], targetObj:exGrid00,bindcolumn:"신청및승인상태",edit:false} //신청및승인상태
		]; 
	//공통코드 가져오기
	gfn_comCode(param);

// 	//밸리데이션 설정
// 	div_detail01.Div00.Edit01.valid = "required";
//     div_detail01.Div00.Combo00.valid = "required";
//     div_detail01.Div00.Edit05.valid = "required";
//     div_detail01.Div00.Edit06.valid = "required";

	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
    
    // 권한, 조직권한 가져오기.
	fnc_getComboData();
	
    // 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal00.setData([thisMonthFirstDate, today]);
	
	// 상위권한자만 사원검색 허용
	if(parseInt(FV_EMP_ORG_LEVEL) < 99){
        div_search.btn_FPsc.enable = true;
        div_search.btn_reset.enable = true;
        div_search.edt_FPnm.enable = true;
        
	}else{
        div_search.btn_FPsc.enable = false;
        div_search.btn_reset.enable = false;
        div_search.edt_FPnm.enable = false;
	}
	

	if(programID == "MN0101025") {//MyPage오픈시
		trace(1);
		div_search.edt_FPcd.value = fv_NO_EMP;
		div_search.edt_FPnm.value = fv_NM_KORNAME;
		div_search.btn_FPsc.enable = false;
		div_search.btn_reset.enable = false;		
	}
	
	// 상위권한자만 사원검색 허용
	if(parseInt(FV_EMP_ORG_LEVEL) < 99){
        div_search.btn_FPsc.enable = true;
        div_search.btn_reset.enable = true;
	}else{
        div_search.btn_FPsc.enable = false;
        div_search.btn_reset.enable = false;
	}

	//FP일경우 신청인fp 고정
	if(fv_OrgAuthCode == "99"){
		div_search.edt_FPcd.value = fv_NO_EMP;
		div_search.edt_FPnm.value = fv_NM_KORNAME;
		div_search.btn_FPsc.enable = false;
		div_search.btn_reset.enable = false;
// 		div_detail01.Div00.btn_FPsc.visible = false;
// 		
// 		div_detail01.Div00.Combo00.value = 'C105';
	}
	
	// 밸리데이션 설정
	exGrid00.valid = "협회반영일|required^조회가능일|required^협회구분|required^신청보험사|required";
	
}



/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
 /**
 * 조회
 */
function fn_search()
{
	ds_input.clearData();
	var nRow = ds_input.addRow();
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var sDateGbn = div_search.Combo00.value;
		
	var sDateS = div_search.cp_periodCal00.getData()[0];
	var sDateE = div_search.cp_periodCal00.getData()[1];
 	var sFPcd = comSys.transNullToEmpty(div_search.edt_FPcd.value);
	var gbnType = comSys.transNullToEmpty(div_search.cbo_sGbn.value);
	var sOption = comSys.transNullToEmpty(div_search.cbo_sOption.value);
	var sIssue = comSys.transNullToEmpty(div_search.cbo_issue.value);
	var sCheck = comSys.transNullToEmpty(div_search.CheckBox00.value);
	
	//trace(sCheck);
	
	ds_input.setColumn(nRow,"점포코드",sCd_Dept);
	ds_input.setColumn(nRow,"사원코드",sFPcd);
	ds_input.setColumn(nRow,"일자구분",sDateGbn);
	ds_input.setColumn(nRow,"신청시작일",sDateS);
	ds_input.setColumn(nRow,"신청종료일",sDateE);
	ds_input.setColumn(nRow,"신청구분",gbnType);
	ds_input.setColumn(nRow,"신청항목",sOption);
	ds_input.setColumn(nRow,"협회",sIssue);
	ds_input.setColumn(nRow,"우편발송여부",sCheck);
	
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:QualifiedFpReg_s", false);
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
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    // 밸리데이션 체크
	if(!comValid.isValid(exGrid00)) return;
	
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"10.metlife/insaorg:QualifiedFpReg_iu"	// insert
			, "10.metlife/insaorg:QualifiedFpReg_iu"	// update
			, "10.metlife/insaorg:QualifiedFpReg_d"	// delete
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
* 출력시 저장
*/
 function fn_afterPrint(){
 
	fsp_clear();
	fsp_addSave(
		""	// insert
		, "10.metlife/insaorg:CertificateIssuePgm_NEW_u2"	// update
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
		,"ds_input=ds_list:U"	// inDs
		,""	// outDs
		,""// args 
		,"fn_afterSave"
		,false
	)
}

/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	    	
	// 오늘날짜 가져오기
	var objDate = new Date();
	
	fv_sDate = objDate.toFormatString("%Y%m%d");

	//기본값 셋팅
	var nRow; 
		nRow = ds_list.addRow();
	ds_list.setColumn(nRow,"신청일자", fv_sDate);
		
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

	comSys.showMsg(choice_count+"건이 삭제되었습니다. 저장을 꼭 해주세요.","Q");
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

// 권한, 조직권한 가져오기.
function fnc_getComboData(){

    fsp_clear();
	fsp_addSearch("insaorg:AuthChange_01_s", false); 
	fsp_addSearch("insaorg:AuthChange_02_s", false);  
	// connect the server 
	
	fsp_callService("",""
					,""	// inDs
					,"ds_syAuth=ds_output"	// 권한 콤보
					 +" ds_orgAuth=ds_output2" // 조직권한 콤보  
					,"구분=s1 구분2=s2"	// args  
					,"" //---- 콜백
					,true);
						
     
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
// // // // //     if(ErrorCode > -1)
// // // // //     {
// // // // // 		fv_delete = 'F';
// // // // //         comSys.showMsg("I0004","I");
// // // // //      
// // // // //         fn_search();
// // // // //         
// // // // //     }
	if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]); 
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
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

/**
* 사원찾기 / 초기화
*/
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    //trace(obj);
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
// 			nDataset.setColumn(0, nSawonCD, rtn[0]);
// 			nDataset.setColumn(0, nSawonNM, rtn[1]);
			div_search.edt_FPcd.value = rtn[0];
			div_search.edt_FPnm.value = rtn[1];
		}
    } else if(nActType == "G") {
		
		oArgs = {pv_sNoEmp:fv_NO_EMP, pv_sNoEmpNm:fv_NM_KORNAME, pv_sCdDept:fv_OrgAuthCode};
		
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
    
		if(!Base.isEmpty(rtn)) {
		
			nDataset.setColumn(nRow,"사원코드",rtn[0]);
			nDataset.setColumn(nRow,"사원명",rtn[1]);
			//nDataset.setColumn(nRow,"발급대상직책",rtn[13]);
			
// 			
 			nDataset.setColumn(nRow,"사업단명",rtn[46]);
			nDataset.setColumn(nRow,"본부명",rtn[6]);
			nDataset.setColumn(nRow,"지점명",rtn[10]);
			nDataset.setColumn(nRow,"주민번호",rtn[18]);
			nDataset.setColumn(nRow,"변경전_협회지점코드",rtn[47]);
			nDataset.setColumn(nRow,"변경전_협회지점명",rtn[48]);
			
			
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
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
* 그리드 클릭시
**/ 
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	if (Base.isEmpty(tooltip)){
		return;
	}
	if(tooltip == "사원찾기") {
		fn_schSawon("G", ds_list, "사원코드", "사원명");
	}
	else if (tooltip = "변경후협회"){
	
		var oArgs = {pv_sEmpCd: ds_list.getColumn(ds_list.rowposition, "사원코드"),pv_sDeptCD:"" };
		var rtn;

		rtn = comSys.openPopup("Insaorg::QualifiedFpReg_p01.xfdl", "QualifiedFpReg_p01", oArgs);
		
		if(!Base.isEmpty(rtn)){
			ds_list.setColumn(ds_list.rowposition, "변경후_협회지점명", rtn[3]);
			ds_list.setColumn(ds_list.rowposition, "변경후_협회지점코드", rtn[2]);
		}

	}
}

// 값변경 되면
function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	if (e.columnid == "발급대상사번") {
		ds_list.setColumn(ds_list.rowposition, "증명서종류","");
	}
	
	if (e.columnid == "협회구분") {
		if (e.newvalue == '02'){
			ds_IS01.filter("STR_RELATION2 == 'N'");
		} else if (e.newvalue == '01'){
			ds_IS01.filter("STR_RELATION2 == 'L'");
		} else {
			ds_IS01.filter("");
		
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
* 우편발송일 일괄변경
**/
function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var sData  = cp_dayCal00.getData(); //변경할 상태값
	
	
	var ds = ds_list;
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
		comSys.showMsg("처리상태를 반영할 데이터를 선택하십시오.","E",["오류"]);
		return false;
    }
    for (var i=0; i<choice_count; i++) {
		trace(ds.getColumn(i,"우편발송일"));
		if(!Base.isEmpty(ds.getColumn(i,"우편발송일"))){
			comSys.showMsg("선택한 데이터 중 우편발송일이 존재하는 것이 있습니다. 확인해주세요.","E",["오류"]);
			return;
		}
    }
    
    for (var i=0; i<ds.getRowCount(); i++) {
		
		if(ds.getColumn(i,"CHK") == "1"){
			
			ds.setColumn(i, "우편발송일", sData);
		}  
	}
	
	
	comSys.showMsg(choice_count+"건의 처리상태가 변경되었습니다. 저장해야 완전히 반영됩니다.","I");
}

function div_search_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	if(e.postvalue == '01'){
		div_search.CheckBox00.enable = true;	
	} else {
		div_search.CheckBox00.enable = false;
	
	}
}

function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip		= obj.tooltiptext;
	
	if (ckeycode == 13) {
// 		trace("sCd_Dept =="+sCd_Dept);
// 		trace("e.fromreferenceobject.text == "+e.fromreferenceobject.text);
// 		trace("obj == "+obj.name);
// 		trace("this == "+this.name);
// 		trace("Tab00.tabindex == "+Tab00.tabindex);
// 		trace("tooltip == "+tooltip);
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
					div_search.edt_FPcd.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
					div_search.edt_FPnm.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
					fn_search();
				}
				return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
			}
		});
	}

}
