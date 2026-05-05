/********************************************************************************
 * Name			: PayEmpRateF_STD.xfdl
 * Title		: 사원지급율등록(표준)
 * Desc			: 사원지급율등록(표준)
 * 작성자		: JM,Oh
 * 작성일		: 2017.07.21
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출

var fv_OrgAuthCode 	= gv_orgAuthCode; //조직권한코드
var orgCode = comSys.getUserInfo("직상점포");

// 날짜 변수 설정
var today, firstDate;
var bToday, b2Today, bFirstDate, bLastDate;
var aToday;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	
	gfn_loadForm(obj);
	
	div_search.exOrg_dept.exFn_compoClear();
	div_search.exOrg_dept.SetComboCnt = gv_DeptCboCnt; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = gv_DeptCode; //기본조직코드
	
	// 공통코드 설정
	var param = [
			 {code:"IS01", dsName:"ds_IS01", selecttype:"A", targetObj:div_search.cbo_insCd} //구분상세
			,{code:"IS01", dsName:"ds_IS01_G", selecttype:"B", targetObj:exGrid00,bindcolumn:"보험사코드",edit:false}
			,{code:"IS10", dsName:"ds_IS10", selecttype:"A", targetObj:div_search.cbo_rank}
			
		];

	//공통코드 가져오기
	gfn_comCode(param);

	//날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	b2Today = Base.date.addMonth(today, -2);									// 2개월 전

	// 검색 셋팅
	fn_getSysDate();
}  

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
// 	div_input.cbo_goodsGbn.codecolumn = "STR_RELATION1";
// 	div_input.cbo_goodsGbn.datacolumn = "STR_RELATION2";
	ds_IS10.filter("CD_CODE == '' || STR_RELATION4 > '00'");
	fn_treeSearch("init");
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
/**
 * 사용자정보 조회
 */ 
 
function fn_treeSearch(gbn){
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	 
	if (Base.isEmpty(sCd_Dept) || gbn == "init"){ 
		
		// 00:회사, 01:사업단, 02:본부, 03: , 04:지점, 05:센터, 06:팀, 99:FP
		switch(gv_orgAuthCode){
			case "00":
				sCd_Dept = Base.isEmpty(sCd_Dept) ? gv_DeptCode : sCd_Dept; // 선택이 없으면 기본 회사전체코드 넣어주기.
				break;
			case "01":
				sCd_Dept = comSys.getUserInfo("사업단");
				break;
			case "02":
				sCd_Dept = comSys.getUserInfo("본부");
				break;
			case "04":
				sCd_Dept = comSys.getUserInfo("지점");
				break;
			case "05":
				sCd_Dept = comSys.getUserInfo("센터");
				break;
			case "06":
				sCd_Dept = comSys.getUserInfo("팀");
				break;
			default:
				sCd_Dept = orgCode; // 직상점포
		}
	}

	 
	var sYNRetire = chk_tree_YN.value; 
	
	ds_in_tree.clearData();
	ds_in_tree.addRow();
	ds_in_tree.setColumn(0, "CD_DEPT", sCd_Dept);
	ds_in_tree.setColumn(0, "sGbn",sYNRetire);
	
  
	fsp_clear();
	fsp_addSearch("insaorg:sel_sawon_tree", false);
		
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_in_tree"	// inDs
		,"ds_tree=ds_output"	// outDs
		,""
		,"fn_afterSearch"
		,true
		,false
		,false
		,"tree"
	);
  
}

//조회
function fn_search(){

	var sDeptCd	= div_search.exOrg_dept.getData();
	
	if(Base.isEmpty(sDeptCd[0].code)){
		alert("조직을 선택하세요.");
		return;
	}
	
	var noEmp = comSys.transNullToEmpty(div_search.edt_empNo.value);	//사원코드
	
	ds_input.clearData();
	ds_input.addRow();
	ds_input.setColumn(0,"본부코드",sDeptCd[0].code);
	ds_input.setColumn(0,"지사코드",sDeptCd[1].code);
	ds_input.setColumn(0,"지점코드",sDeptCd[2].code);
	ds_input.setColumn(0,"팀코드",sDeptCd[3].code);
	ds_input.setColumn(0,"사원코드",noEmp);
	
	fn_dataSearch();
}

function grd_tree_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	
	if(e.clickitem != "treebutton")
    {
		var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"사업단"));
		var dept1 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"본부"));
		var dept2 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"지점"));
		var dept3 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"센터"));
		//var dept4 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"팀"));
		var noEmp = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"사원코드"));
		
		ds_input.clearData();
		ds_input.addRow();
		ds_input.setColumn(0,"본부코드",dept0);
		ds_input.setColumn(0,"지사코드",dept1);
		ds_input.setColumn(0,"지점코드",dept2);
		ds_input.setColumn(0,"팀코드",dept3);
		ds_input.setColumn(0,"사원코드",noEmp);
		
		fn_dataSearch();
	}
	
	
}

  
//데이터 조회
function fn_dataSearch(){
	
	var schGbn = comSys.transNullToEmpty(div_search.rdo_schGbn.value); 	//조회구분
	var insGbn = comSys.transNullToEmpty(div_search.rdo_insGbn.value); 	//보험사구분
	var insCd = comSys.transNullToEmpty(div_search.cbo_insCd.value); //보험사코드
	
	var bjCd = comSys.transNullToEmpty(div_search.cbo_bojong.value);	//보종
	var rankCd = comSys.transNullToEmpty(div_search.cbo_rank.value); // 직책코드
		
	ds_input.setColumn(0,"조회구분",schGbn);
	ds_input.setColumn(0,"보험사구분",insGbn);
	ds_input.setColumn(0,"보종",bjCd);
	ds_input.setColumn(0,"직급코드",rankCd);
	ds_input.setColumn(0,"보험사코드",insCd);
	
	fsp_clear();
	fsp_addSearch("pay:PayEmpRateF_STD_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""	// args
		, "fn_afterSearch"
		, true
	);
 }
 
// 저장
function fn_save(obj:Button,  e:ClickEventInfo) {
	//24일 18시 이후에 수정저장못하도록설정
	var day =ds_date.getColumn(ds_date.rowposition,"시스템일자");
	var sDay = day.substring(8, 10);
	var time = day.substring(11, 13);
	
	if (fv_OrgAuthCode!=00) {
		// if (sDay>=24 && time>=18){
		if (sDay>=26 && time>=18){
			return;
		}
	}
	// 저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010","I");
		return;
	}
    
	// 밸리데이션 체크
    if(!comValid.isValid(exGrid00)) return;
   
	// 저장 확인 메세지
    if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			"pay:PayEmpRateF_STD_i"			// insert
			, "pay:PayEmpRateF_STD_i"		// update
			, ""							// delete
			, ""							// flag column 명
			, ""							// key sql id
			, 0								// key 증가 값
			, "" 
			, 0 
			, "N"							// 실행타입
		);
		// 서버 호출
		
		fsp_callService(
			""
			, ""
			, "ds_input=ds_list:U"			// inDs
			, ""							// outDs
			, ""							// args
			, "fn_afterSave"
			, false
		);
	}
}
 
function fn_excel(){

	if(!comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) return;
	
	comSys.exportExcel2(exGrid00, "","Sheet1",false);   

}
/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg, TrId) {
	
	if(TrId == "tree"){
		grd_tree.treeinitstatus = "collapse,null"; 
		grd_tree.setTreeStatus(0,true);
		sta_gridListCnt1.text = comSys.getGridRowCntText(ds_tree);
	}else{
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	}
	
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode < 0) {
		comSys.showMsg("규정저장에 실패했습니다.", "W", ["저장"]);
	} else {
		comSys.showMsg("규정저장에 성공했습니다.", "I");
		fn_dataSearch();
	}
}

/**
 * 규정복사 콜백
 */
function fn_afterCopy(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("규정복사에 실패했습니다.", "W", ["삭제"]);
	} else {
		comSys.showMsg("규정복사에 성공했습니다.", "I");
		div_ruleCopy.visible = false;
		fn_dataSearch();
	}
}

/**
 * 규정전체삭제 콜백
 */
function fn_afterAllDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["삭제"]);
	} else {
		comSys.showMsg("일괄 삭제되었습니다.", "I");
		fn_dataSearch();
	}
}

/**
 * 규정삭제 콜백
 */
function fn_afterDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("규정삭제를 실패했습니다.", "W", ["삭제"]);
	} else {
		comSys.showMsg("규정삭제를 성공했습니다.", "I");
		fn_dataSearch();
	}
}

//날짜에 따른 셋팅(24일 이후 수정금지) --20180223수정
function fn_afterDateSearch(ErrorCode, ErrorMsg) {
	
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["조회"]);
			
		if (fv_OrgAuthCode!=00) {
			btn_basicSet.enable =false; //기초설정
			btn_ruleCopy.enable =false; //규정복사
			btn_allDel.enable =false;	//규정전체삭제
			dv_Edit.btn_setTime.enable=false;	//적용
			exGrid00.setCellProperty("body", 0, "displaytype", "none"); //grid
		}
				
	} else {
						//본사제외한 지급율수정공지
// 		if (fv_OrgAuthCode!=00) {
// 			//comSys.showMsg("지급율 수정은 '매월 1~20일'까지 가능합니다", "I");
// 			alert("지급율 수정은 '매월 24일 오후6시이전'까지 가능합니다.");
// 		}
// 		var day =ds_date.getColumn(ds_date.rowposition,"시스템일자");
// 		
// 		var sDay = day.substring(8, 10);
// 		var time = day.substring(11, 13);
// 
// 		if (fv_OrgAuthCode!=00) {
// 			if (sDay>=24 && time>=18 ){
// 				btn_basicSet.enable =false; //기초설정
// 				btn_ruleCopy.enable =false; //규정복사
// 				btn_allDel.enable =false;	//규정전체삭제
// 				dv_Edit.btn_setTime.enable=false;	//적용
// 				exGrid00.setCellProperty("body", 0, "displaytype", "none"); //grid
// 			}
// 		}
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
//    var sDeptCd = "";
// 
//    for(var i=0; i<aData.length; i++)
//    {
//         if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
//    }
//    
//    return sDeptCd;
  } 

/**
 * 사원찾기 / 초기화
 */
function fn_schSawon(actType, inputDs:Dataset, inputCD, inputNM) {
	var oArgs = "";
	var rtn;
    
    if(actType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			div_search.edt_empNo.value = rtn[0];
			div_search.edt_empNm.value = rtn[1];
			
		}
    } else {
		div_search.edt_empNo.value = "";
		div_search.edt_empNm.value = "";
    }
}

//DB시스템일자가져오기
function fn_getSysDate() {
	
	fsp_clear();
	fsp_addSearch("pay:GetToday", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""	// inDs
		, "ds_date=ds_out_today"	// outDs
		, ""	// args
		, "fn_afterDateSearch"
		, true
	);

}
/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/


// 엑셀
function div_search_btn_excel_onclick(obj:Button,  e:ClickEventInfo) {
	var sGrid;								// 그리드명
	var sSheetName = "Sheet1";				// 시트명
	var sFileName = "사원지급율(표준)내역";	// 파일명
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(exGrid00, sFileName, sSheetName);
	}
}


/**
* 사원찾기
**/
function div_search_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
	if(!Base.isEmpty(rtn)) {
		div_search.edt_empNo.value = rtn[0];
		div_search.edt_empNm.value = rtn[1];
	}
}

// 사원 초기화
function div_search_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	div_search.edt_empNo.value = "";
	div_search.edt_empNm.value = "";
}


// 기초설정 - 창 열기
function btn_basicSet_onclick(obj:Button,  e:ClickEventInfo) {

	var oArgs = ""; 
	             
	var rtn = comSys.openPopup("Pay::PayEmpRateF_STD_p01.xfdl", "PayEmpRateF_STD_p01", oArgs);
}


// 규정복사 - 창 열기
function btn_ruleCopy_onclick(obj:Button,  e:ClickEventInfo) {
	
	var oArgs = "";
	var rtn = comSys.openPopup("Pay::PayEmpRateF_STD_p02.xfdl", "PayEmpRateF_STD_p02", oArgs);
}

// 규정전체삭제
function btn_allDel_onclick(obj:Button,  e:ClickEventInfo) {
	sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	
	var orgData = div_search.exOrg_dept.getData();
	
	var strBonbuName = orgData[0].data;
	var strJisaName = orgData[1].data;
	var strJijumName = orgData[2].data;
	var strTeamName = orgData[3].data;
	
	strJisaName = (strJisaName == "" || strJisaName == "전체") ? "" : " - " + strJisaName;
	strJijumName = (strJijumName == "" || strJijumName == "전체") ? "" : " - " + strJijumName;
	strTeamName = (strTeamName == "" || strTeamName == "전체") ? "" : " - " + strTeamName;
	
	if(ds_list.rowcount == 0) {
		comSys.showMsg("삭제할 데이터가 존재하지 않습니다.", "W");
        return;
    }

	if(comSys.showMsg("선택하신 조직[" + strBonbuName + strJisaName + strJijumName + strTeamName + "]의 전체 규정을 삭제하시겠습니까?", "Q")) {
		fsp_clear();
		fsp_addSingle("pay:PayEmpRateF_STD_ad", "", 0, "N");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input="			// inDs
			, ""					// outDs
			, "점포코드=" + sCd_Dept	// args
			, "fn_afterAllDelete"
			, false
		);
	}
}


// 규정삭제
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {

	var aStatus = exGrid00.getCellProperty("body", 0, "displaytype");
	
	if (aStatus=="none") {
		return;
	}	
	
// 	var day =ds_date.getColumn(ds_date.rowposition,"시스템일자");
// 	var sDay = day.substring(6, 8);
// 	if (fv_OrgAuthCode!=00) {
// 		if (sDay>=21) {
// 				return;
// 		}
// 	}	
	
	if(e.col == 0) {
		
		var nRow			= ds_list.rowposition;
		
        var seq				= ds_list.getColumn(nRow, "SEQ");
        var strStartDate	= ds_list.getColumn(nRow, "시작일자");
        var strEndDate		= ds_list.getColumn(nRow, "종료일자");
        var strInsuType		= ds_list.getColumn(nRow, "보험사구분");
        var strItemType		= ds_list.getColumn(nRow, "상품보종");
        var strEmpCode		= ds_list.getColumn(nRow, "사원코드");
        
		strStartDate		= strStartDate.substring(0, 4) + "-" + strStartDate.substring(4, 6) + "-" + strStartDate.substring(6, 8);
		strEndDate			= strEndDate.substring(0, 4) + "-" + strEndDate.substring(4, 6) + "-" + strEndDate.substring(6, 8);
        
        var strMsg = "선택하신 규정[사원코드 : " + strEmpCode;
        strMsg += ", 적용기간 : " + strStartDate + "~" + strEndDate;
        strMsg += ", 보험사구분 : " + strInsuType + "]을 삭제하시겠습니까?";
        
        if(comSys.showMsg(strMsg, "Q")) {
			fsp_clear();
			fsp_addSingle("pay:PayEmpRateF_STD_d", "", 0, "N");
			// 서버 호출 
			fsp_callService(
				""
				, ""
				, "ds_input="	// inDs
				, ""			// outDs
				, "SEQ=" + seq	// args
				, "fn_afterDelete"
				, false
			);
        }
    }
}


// 리스트 데이터셋 변경 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

//선택된 항목에 회차별 지급율 설정
function btn_setTime_onclick(obj:Button,  e:ClickEventInfo)
{
	var vStd = dv_Edit.edt_start.value;
	var vEnd = dv_Edit.edt_end.value;
	var nRow = ds_list.rowposition;
	var tStd = '';
	var tEnd = '';
	var tBind = '';
	var vValue = dv_Edit.edt_Value.value;
	var vAll = dv_Edit.cb_All.isChecked();
	

	// 숫자가 아닌경우 리턴
	if ( isNaN(vValue) ) {
		dv_Edit.edt_Value.setFocus();
		return;
	}

	if ( nRow < 0 ) return;
	
	if ( vEnd == '')
	{
		dv_Edit.edt_end.setFocus();
		return;
	}
	if ( vStd == '')
	{
		dv_Edit.edt_start.setFocus();
		return;
	}
	if ( vValue == '')
	{
		dv_Edit.edt_Value.setFocus();
		return;
	}
	
	if ( vAll == true )
	{
		for ( var j = 0; j < ds_list.rowcount; j++ )
		{
			for ( var i = parseInt(vStd); i <= parseInt(vEnd); i++ )
			{		
				if (i < 10)	{	
					tStd = '0'+i;
				} else {
					tStd = i;
				}
				
				tBind = '지급율'+tStd;
				
				ds_list.setColumn(j,tBind,vValue);	
				
			}
		}
		
	} else if ( vAll == false )	{
		for ( var i = parseInt(vStd); i <= parseInt(vEnd); i++ )
		{		
			if (i < 10)	{	
				tStd = '0'+i;
			} else {
				tStd = i;
			}
			
			tBind = '지급율'+tStd;
			
			ds_list.setColumn(nRow,tBind,vValue);	
			
		}
	}
	
}

function edt_end_onkillfocus(obj:Edit, e:KillFocusEventInfo)
{
	var vStd = parseInt(dv_Edit.edt_start.text);
	var vEnd = parseInt(dv_Edit.edt_end.text);
	
	if (vEnd == '') return;
	
	if (vEnd < 1 )	dv_Edit.edt_end.value = '1';
	
	if (vEnd > 60 )	dv_Edit.edt_end.value = '60';
	
	if (vEnd < vStd) dv_Edit.edt_end.value = dv_Edit.edt_start.value;
}

function edt_start_onkillfocus(obj:Edit, e:KillFocusEventInfo)
{
	var vStd = dv_Edit.edt_start.text;
	var vEnd = dv_Edit.edt_end.text;
	
	if (vStd == '') return;
	
	if (vStd < 1 )	dv_Edit.edt_start.value = '1';
	
	if (vStd > 60 )	dv_Edit.edt_start.value = '60';
	
	if (vEnd < vStd) dv_Edit.edt_end.value = dv_Edit.edt_start.value;
}


/**
* 보험사구분 제어
**/
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if(Base.isEmpty(e.postvalue)){
		ds_IS01.filter("");
	}else{
		ds_IS01.filter(" CD_CODE == '' || STR_RELATION2 == '"+e.postvalue+"'");
	}
}

/**
* 조직트리 폐쇄,해촉자 포함
**/
function CheckBox00_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	fn_treeSearch();
}

/**
* 신규사원추가
**/
function btn_add_onclick(obj:Button,  e:ClickEventInfo)
{

	var noEmp = ds_tree.getColumn(ds_tree.rowposition,"사원코드");
	
	if(Base.isEmpty(noEmp)){
		alert("왼쪽 리스트에서 지급율을 추가할 사원을 선택하세요.");
		return;
	}
	
	var nmEmp = ds_tree.getColumn(ds_tree.rowposition,"사원명");
	var org1 = ds_tree.getColumn(ds_tree.rowposition,"사업단");
	var nRow = ds_list.addRow();
	
	ds_list.setColumn(nRow,"본부코드",org1); // 사업단코드만 저장
	ds_list.setColumn(nRow,"본부명","");
	ds_list.setColumn(nRow,"지사코드","");
	ds_list.setColumn(nRow,"지사명","");
	ds_list.setColumn(nRow,"지점코드","");
	ds_list.setColumn(nRow,"지점명","");
	ds_list.setColumn(nRow,"사원코드",noEmp);
	ds_list.setColumn(nRow,"사원명",nmEmp);

	
	ds_list.setColumn(nRow,"납입시작",0);
	ds_list.setColumn(nRow,"납입종료",0);
	ds_list.setColumn(nRow,"총지급회차" ,0);
	ds_list.setColumn(nRow,"총지급율",0);
	ds_list.setColumn(nRow,"선지급월",0);
	ds_list.setColumn(nRow,"연체",0);
	ds_list.setColumn(nRow,"수금이관" ,0);
	ds_list.setColumn(nRow,"적립율" ,0);
	ds_list.setColumn(nRow,"지급율01" ,0);
	ds_list.setColumn(nRow,"지급율02" ,0);
	ds_list.setColumn(nRow,"지급율03" ,0);
	ds_list.setColumn(nRow,"지급율04" ,0);
	ds_list.setColumn(nRow,"지급율05" ,0);
	ds_list.setColumn(nRow,"지급율06" ,0);
	ds_list.setColumn(nRow,"지급율07" ,0);
	ds_list.setColumn(nRow,"지급율08" ,0);
	ds_list.setColumn(nRow,"지급율09" ,0);
	ds_list.setColumn(nRow,"지급율10" ,0);
	ds_list.setColumn(nRow,"지급율11" ,0);
	ds_list.setColumn(nRow,"지급율12" ,0);
	ds_list.setColumn(nRow,"지급율13" ,0);
	ds_list.setColumn(nRow,"지급율14" ,0);
	ds_list.setColumn(nRow,"지급율15" ,0);
	ds_list.setColumn(nRow,"지급율16" ,0);
	ds_list.setColumn(nRow,"지급율17" ,0);
	ds_list.setColumn(nRow,"지급율18" ,0);
	ds_list.setColumn(nRow,"지급율19" ,0);
	ds_list.setColumn(nRow,"지급율20" ,0);
	ds_list.setColumn(nRow,"지급율21" ,0);
	ds_list.setColumn(nRow,"지급율22" ,0);
	ds_list.setColumn(nRow,"지급율23" ,0);
	ds_list.setColumn(nRow,"지급율24" ,0);
	ds_list.setColumn(nRow,"지급율25" ,0);
	ds_list.setColumn(nRow,"지급율26" ,0);
	ds_list.setColumn(nRow,"지급율27" ,0);
	ds_list.setColumn(nRow,"지급율28" ,0);
	ds_list.setColumn(nRow,"지급율29" ,0);
	ds_list.setColumn(nRow,"지급율30" ,0);
	ds_list.setColumn(nRow,"지급율31" ,0);
	ds_list.setColumn(nRow,"지급율32" ,0);
	ds_list.setColumn(nRow,"지급율33" ,0);
	ds_list.setColumn(nRow,"지급율34" ,0);
	ds_list.setColumn(nRow,"지급율35" ,0);
	ds_list.setColumn(nRow,"지급율36" ,0);
	ds_list.setColumn(nRow,"지급율37" ,0);
	ds_list.setColumn(nRow,"지급율38" ,0);
	ds_list.setColumn(nRow,"지급율39" ,0);
	ds_list.setColumn(nRow,"지급율40" ,0);
	ds_list.setColumn(nRow,"지급율41" ,0);
	ds_list.setColumn(nRow,"지급율42" ,0);
	ds_list.setColumn(nRow,"지급율43" ,0);
	ds_list.setColumn(nRow,"지급율44" ,0);
	ds_list.setColumn(nRow,"지급율45" ,0);
	ds_list.setColumn(nRow,"지급율46" ,0);
	ds_list.setColumn(nRow,"지급율47" ,0);
	ds_list.setColumn(nRow,"지급율48" ,0);
	ds_list.setColumn(nRow,"지급율49" ,0);
	ds_list.setColumn(nRow,"지급율50" ,0);
	ds_list.setColumn(nRow,"지급율51" ,0);
	ds_list.setColumn(nRow,"지급율52" ,0);
	ds_list.setColumn(nRow,"지급율53" ,0);
	ds_list.setColumn(nRow,"지급율54" ,0);
	ds_list.setColumn(nRow,"지급율55" ,0);
	ds_list.setColumn(nRow,"지급율56" ,0);
	ds_list.setColumn(nRow,"지급율57" ,0);
	ds_list.setColumn(nRow,"지급율58" ,0);
	ds_list.setColumn(nRow,"지급율59" ,0);
	ds_list.setColumn(nRow,"지급율60" ,0);
	
}

/**
* 신규사원추가
**/
function btn_copy_onclick(obj:Button,  e:ClickEventInfo)
{
	if (ds_list.rowcount == 0)
        {
            alert("복사할 행이 없습니다.")
            return;
        }	
    var rRow = ds_list.rowposition;  	// 현재위치  
	var nRow = ds_list.rowposition+1;	// 복사할위치
        ds_list.insertRow(nRow);	
	    ds_list.copyRow(nRow,ds_list,rRow);     
	    ds_list.rowposition = nRow;  
	     
	ds_list.setColumn(nRow,"SEQ","");
}
