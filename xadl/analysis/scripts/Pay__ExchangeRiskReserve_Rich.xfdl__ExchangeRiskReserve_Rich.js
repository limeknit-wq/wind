/********************************************************************************
 * Name			: ExchangeRiskReserve_Rich.xfdl 
 * Title		: 위험예치준비금(리치)
 * Desc			: 위험예치준비금(리치)
 * 작성자		: 강슬기
 * 작성일		: 2021.06.17
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
	include "lib::comLib.xjs";

var FV_USER_LEVEL_ORG = comSys.getUserInfo("조직권한코드");
var FV_USER_LEVEL = comSys.getUserInfo("직책코드");
var FV_EMP_CODE = comSys.getUserInfo("사원코드");
var FV_EMP_NAME = comSys.getUserInfo("사원명");
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	// 조직권한으로
	if(FV_USER_LEVEL_ORG == "99"){
        div_search.btn_fndsawon.visible = false;
        div_search.btn_initSawon.visible = false;
        div_search.edt_empNo.value = FV_EMP_CODE;
        div_search.edt_empNm.value = FV_EMP_NAME;
	}
	
	// 직책으로
	if(FV_USER_LEVEL == "F01" || FV_USER_LEVEL == "F02"){
        div_search.btn_fndsawon.visible = false;
        div_search.btn_initSawon.visible = false;
        div_search.edt_empNo.value = FV_EMP_CODE;
        div_search.edt_empNm.value = FV_EMP_NAME;
	}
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
	ds_list.clearData();
	ds_detail.clearData();
	ds_all.clearData();
	
	var nRow = ds_input.addRow();
	var	sDate = comSys.transNullToEmpty(div_search.cp_periodCal.getData());
	var deptCd	= div_search.exOrg_dept.getData();
	var noEmp = comSys.transNullToEmpty(div_search.edt_empNo.value);		//사원코드
	var outDs = "";
	
	if(comSys.transNullToEmpty(deptCd[0].code) == ""){
        comSys.showMsg("사업단을 선택해주세요.","E","");
        return;
	} // End of if
	
	switch(Tab00.tabindex) {
		case 0 : 
			if(sDate[0] <> sDate[1]){
				comSys.showMsg("사원별 위험예치준비금은 한달치만 조회가 가능합니다.","I");
			return;
			}
			ds_input.setColumn(nRow,"조회구분","E");
			outDs = "ds_list";
		break;		
		case 1 : 
			ds_input.setColumn(nRow,"조회구분",'A');
			outDs = "ds_all";
		break;
	}

	ds_input.setColumn(nRow,"사업단코드" , deptCd[0].code); // 사업단
	ds_input.setColumn(nRow,"본부코드"	  , deptCd[1].code); // 본부
	ds_input.setColumn(nRow,"지점코드"	  , deptCd[2].code); // 지점
	ds_input.setColumn(nRow,"센터코드"   , deptCd[3].code); // 센터
	ds_input.setColumn(nRow,"팀코드" 	  , deptCd[4].code); // 팀
	ds_input.setColumn(nRow,"시작년월"   , sDate[0]);
	ds_input.setColumn(nRow,"종료년월"   , sDate[1]);
	ds_input.setColumn(nRow,"사원코드"   , noEmp);
	
	fsp_clear();
	fsp_addSearch("pay:ExchangeRiskReserve_Rich_s", false); 
	// connect the server 
	fsp_callService(
					 ""
					,""
					,"ds_input=ds_input"	// inDs
					, outDs+"=ds_output"	// outDs
					,""	// args 
					,"fn_afterSearch" //---- 콜백
					,false
					);	
}

/**
 * 엑셀 다운로드 호출
 */
 function fn_excel() 
 {
	if(!comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) return;
	switch(Tab00.tabindex) {
		case 0 : 
			comSys.ExportMultSheet("위험예치준비금(리치)", "Tab00.tpg_emp.exGrid00::사원별 위험예치준비금::TITLE1,Tab00.tpg_emp.exGrid01::상세내역::TITLE2");
		break;
		case 1 : 
			comSys.exportExcel2(Tab00.tpg_empAll.exGrid00, "","전체 위험예치준비금",false);
		break;
	}
}


/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch()
{
	switch(Tab00.tabindex) {
		case 0 :  // -----------------  조회건수 표시
			Tab00.tpg_emp.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
			Tab00.tpg_emp.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_detail);
			break;
		case 1 : 
			Tab00.tpg_empAll.sta_gridListCnt.text = comSys.getGridRowCntText(ds_all);
			break;
	}	
}
/*===============================================================================
* 5.사용자 FUNCTION 영역 
*=============================================================================*/

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 사원조회 
 */
function btn_fndsawon_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl","sawonList_p01", oArgs);
	
	if(Base.isEmpty(rtn)) return;
	
	div_search.edt_empNo.value = rtn[0];
	div_search.edt_empNm.value = rtn[1];
}

/**
 * 사원 찾기 초기화
 */
function btn_initSawon_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_empNo.value = '';
	div_search.edt_empNm.value = '';
}

/**
 * 상세내역 조회
 */
function Tab00_tpg_emp_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var nRow = ds_list.getColumn(ds_list.rowposition,"사원코드");
	
	ds_input.setColumn(0,"조회구분","DT");
	ds_input.setColumn(0,"사원코드",nRow);

	fsp_clear();
	fsp_addSearch("pay:ExchangeRiskReserve_Rich_s", false);  
	// connect the server 
	
	fsp_callService("",""
					,"ds_input=ds_input"	// inDs
					,"ds_detail=ds_output"	// outDs
					,""	// args 
					,"fn_afterSearch" //---- 콜백
					,false
					);	
}
