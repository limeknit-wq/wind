/********************************************************************************
 * Name			: PayJisaDetail_02F.xfdl
 * Title		: 지급수수료설계사별현황
 * Desc			: 지급수수료설계사별현황
 * 작성자		: 손혜진
 * 작성일		: 2020.04.07
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {

	gfn_loadForm(obj);
	
	div_search.cp_monthCal_btn00.setData(gv_LastMonth);
	
	Tab00.tpg_pymntCmsnRow.exGrid00.formatid = "증번";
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
	
	var workGbn = "환산";
	var goodsGbn = div_search.rdo_Gbn.value;
	
	if(gv_org1 == "0000000767"){ //사업단코드
		workGbn = "수입";
		goodsGbn = "장기";
	}
	
	var tpgId = Tab00.components[Tab00.tabindex];
	var objDs = this.objects[tpgId.exGrid00.binddataset];
	if(tpgId == "tpg_incmCmsnCN"){ // 일반/자동차 수입수수료
		workGbn = "자동차";
		goodsGbn = "";
	}
	
	ds_input.clearData();
	ds_input.addRow();
	ds_input.setColumn(0,"업무구분",workGbn);
	ds_input.setColumn(0,"업적년월",div_search.cp_monthCal_btn00.getData());
	ds_input.setColumn(0,"사업단코드",gv_org1);
	ds_input.setColumn(0,"상품구분",goodsGbn);

	fsp_clear();
	fsp_addSearch("pay:PayJisaDetail_02F_s", false);
	// connect the server 
	fsp_callService(
		  ""
		, ""
		, "ds_input=ds_input"	// inDs
		, objDs.name+"=ds_output"	// outDs
		, ""  		            // args
		, "fn_afterSearch"      // 데이터셋 후처리..
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
	
}

/**
 * 삭제 호출
 */
function fn_delete() {
	
}

/**
 * 엑셀 호출
 */
function fn_excel() {
	var flieNM = form.titletext;
	comSys.exportExcel2(exGrid00, flieNM, flieNM, false); 
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {

	var tpgId = Tab00.components[Tab00.tabindex];
	var objDs = this.objects[tpgId.exGrid00.binddataset];
	sta_gridListCnt.text = comSys.getGridRowCntText(objDs);
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/

//구분값 변경이 그리드 포맷 변경
function div_search_rdo_Gbn_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	Tab00.tpg_pymntCmsnRow.exGrid00.formatid = e.postvalue;
}

//탭 변경시 구분 visible 처리
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	var tpgId = obj.components[e.postindex];

	if(tpgId.name == "tpg_incmCmsnCN"){ //일반/자동차 수입수수료
		div_search.rdo_Gbn.visible = false;
		div_search.sta_cdAuthority00.visible = false;
	}else{
		div_search.rdo_Gbn.visible = true;
		div_search.sta_cdAuthority00.visible = true;
	}
}
