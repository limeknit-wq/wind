/********************************************************************************
 * Name			: FPSuretyInsuranceList.xfdl
 * Title		: FP입보현황
 * Desc			: FP입보현황
 * 작성자		: S.H.J
 * 작성일		: 2016.06.28
 * 변경사항	: 2016.10.06 입사년차 추가.. 
				  2016.10.31 연령대 추가..
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	div_search.cp_periodConDate.setData(["19000101", today]);
	
	gfn_loadForm(obj);
}  

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 /**
 * 사용자정보 조회
 */ 
 function fn_search()
{	
	var sRdo = div_search.rdo_gbn.value;
	var sGbn = div_search.cbo_YYYY.value;
 
	var sDeptCd = fn_ogranLastVal(); 
	var sYYMM 	= div_search.cp_monthCal00.getData();
	
	var sRegStart = div_search.cp_periodConDate.getData()[0];
	var sRegEnd = div_search.cp_periodConDate.getData()[1];
	var sRetireYN = comSys.transNullToEmpty(div_search.CheckBox00.value);
	
	fsp_clear();
	fsp_addSearch("insaorg:FPSuretyInsuranceList_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_list=ds_output"// outDs
		,"점포코드="+sDeptCd+" 조회년월="+sYYMM+" 구분값="+sGbn+" 등록시작일="+sRegStart+" 등록종료일="+sRegEnd+" 재직구분="+sRetireYN// args 
		,"fn_afterSearch"
		,true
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

	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, "FP입보현황","FP입보현황",false);   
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
	if(gv_orgAuthCode != '00'){
		ds_list.enableevent = false;
		ds_list.deleteRow(0);
		ds_list.enableevent = true;
	}
	
   sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
   
   var sRdo = div_search.rdo_gbn.value;
	
	div_search_rdo_gbn_onitemchanged(sRdo);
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
      sDeptCd = '0000000001';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 
 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

 
function div_search_rdo_gbn_onitemchanged(sRdo)
{
    var sRdo = div_search.rdo_gbn.value;
    
    trace(sRdo);

	if (sRdo == 1){ //본부
		ds_list.filter("레벨 < 2");
		//div_search.sta_YYYY.visible = false;
		//div_search.cbo_YYYY.visible = false;
	//}else if (sRdo == 2){//지사
	//	ds_list.filter("레벨 < 3");
		//div_search.sta_YYYY.visible = false;
		//div_search.cbo_YYYY.visible = false;
	}else if (sRdo == 3){//지점
		ds_list.filter("레벨 <= 3");
// 		div_search.sta_YYYY.visible = false;
// 		div_search.cbo_YYYY.visible = false;
	}else if (sRdo == 4){//팀
		ds_list.filter("레벨 <= 4");
		//div_search.sta_YYYY.visible = false;
		//div_search.cbo_YYYY.visible = false;
	}else{//fp
		ds_list.filter("");
		//div_search.sta_YYYY.visible = true;
		//div_search.cbo_YYYY.visible = true;
	}
	
	 
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	
    
}
/*
function div_search_chk_gubun_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	var sChk = div_search.chk_gubun.value;
	if(sChk == true){
		div_search.sta_ynRetire.text = "협회등록";
		div_search.cp_monthCal00.visible = false;
		div_search.chk_gubun.position2 = "absolute l:308 w:91 t:36 h:21";
		div_search.cp_periodConDate.visible = true;
	} else {
		div_search.sta_ynRetire.text = "조회년월";
		div_search.cp_monthCal00.visible = true;
		div_search.chk_gubun.position2 = "absolute l:188 w:91 t:36 h:21";
		div_search.cp_periodConDate.visible = false;
	}
}
*/
 
