/********************************************************************************
 * Name			: PayRedemptionRuleReg_STD.xfdl
 * Title		: 환수규정등록(표준)
 * Desc			: 환수규정등록(표준)
 * 작성자		: 손혜진
 * 작성일		: 2020.02.06
 * 변경사항		:
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

// 날짜 변수 설정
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
	
	div_search.exOrg_dept.SetComboCnt = gv_DeptCboCnt; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = gv_DeptCode; //기본조직코드

	//공통코드 설정
	var param = [
			 {code:"IS01", dsName:"ds_IS01", selecttype:"S", targetObj:div_search.cbo_insCd} //구분상세
			,{code:"IS01", dsName:"ds_IS01_G", targetObj:exGrid00 , bindcolumn:"보험사코드"}
			,{code:"IS39", dsName:"ds_IS39", selecttype:"B", targetObj:div_input.cbo_paymentCycle} //납입방법
			,{code:"IS23", dsName:"ds_IS23", selecttype:"B", targetObj:div_input.cbo_goodsGbn} //상품구분
			
		];

	//공통코드 가져오기
	gfn_comCode(param);
	
	// 밸리데이션 설정
	exGrid00.valid = "구분|required^구분상세|required^항목|required^구입년월|required^상태|required";
	
	fv_today = Base.date.getDate();
	
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	div_input.cbo_goodsGbn.codecolumn = "STR_RELATION1";
	div_input.cbo_goodsGbn.datacolumn = "STR_RELATION2";
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
 /**
 * 조회
 */
function fn_search()
{
	exGrid00.clear();
	ds_list.clearData();
	
	var sDeptCd	= div_search.exOrg_dept.getData();
	
	if(Base.isEmpty(sDeptCd[0].code)){
		alert("조직을 선택하세요.");
		return;
	}
	
	var insCd = comSys.transNullToEmpty(div_search.cbo_insCd.value); //보험사코드
	if(Base.isEmpty(insCd)){
		alert("보험사를 선택하세요.");
		return;
	}
	
	ds_input.clearData();
	var nRow = ds_input.addRow();
	ds_input.setColumn(0,"구분","환수_표준");
	ds_input.setColumn(0,"사업단코드",sDeptCd[0].code);
	ds_input.setColumn(0,"본부코드",sDeptCd[1].code);
	ds_input.setColumn(0,"지점코드",sDeptCd[2].code);
	ds_input.setColumn(0,"보험사코드",insCd);
	ds_input.setColumn(0,"유지구분","");
	ds_input.setColumn(0,"수수료직급","");
	
	fsp_clear();
	fsp_addSearch("pay:PayRedemptionRuleReg_STD_s", false);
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
    
    // 밸리데이션 체
	if(!comValid.isValid(exGrid00)) return;
	
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"pay:PayRedemptionRuleReg_STD_i"	// insert
			, "pay:PayRedemptionRuleReg_STD_i"	// update
			, "pay:PayRedemptionRuleReg_STD_d"	// delete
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
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	    	
	var sDeptCd	= div_search.exOrg_dept.getData();
	
	if(Base.isEmpty(sDeptCd[0].code)){
		alert("조직을 선택하세요.");
		return;
	}
	
	var insCd = comSys.transNullToEmpty(div_search.cbo_insCd.value); //보험사코드
	if(Base.isEmpty(insCd)){
		alert("보험사를 선택하세요.");
		return;
	}
	
	//기본값 셋팅
	var nRow = ds_list.addRow();
	
	ds_list.setColumn(nRow,"본부",sDeptCd[0].code);
	ds_list.setColumn(nRow,"지사",sDeptCd[1].code);
	ds_list.setColumn(nRow,"지점",sDeptCd[2].code);
	ds_list.setColumn(nRow,"보험사코드",insCd);
	
	ds_list.setColumn(nRow,"시작일자",fv_today.substr(0,6));
	ds_list.setColumn(nRow,"종료일자","999912");
	
	ds_list.setColumn(nRow,"환수율2",0);
	ds_list.setColumn(nRow,"환수율3",0);
	ds_list.setColumn(nRow,"환수율4",0);
	ds_list.setColumn(nRow,"환수율5",0);
	ds_list.setColumn(nRow,"환수율6",0);
	ds_list.setColumn(nRow,"환수율7",0);
	ds_list.setColumn(nRow,"환수율8",0);
	ds_list.setColumn(nRow,"환수율9",0);
	ds_list.setColumn(nRow,"환수율10",0);
	ds_list.setColumn(nRow,"환수율11",0);
	ds_list.setColumn(nRow,"환수율14",0);
	ds_list.setColumn(nRow,"환수율15",0);
	ds_list.setColumn(nRow,"환수율16",0);
	ds_list.setColumn(nRow,"환수율17",0);
	ds_list.setColumn(nRow,"환수율18",0);
	ds_list.setColumn(nRow,"환수율19",0);
	ds_list.setColumn(nRow,"환수율12",0);
	ds_list.setColumn(nRow,"환수율13",0);
	ds_list.setColumn(nRow,"환수율20",0);
	ds_list.setColumn(nRow,"환수율21",0);
	ds_list.setColumn(nRow,"환수율22",0);
	ds_list.setColumn(nRow,"환수율23",0);
	ds_list.setColumn(nRow,"환수율24",0);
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
 * 행복사
 */
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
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
	
	//상품구분 필터
	var insCd = div_search.cbo_insCd.value;
	ds_IS23.filter("STR_RELATION7 == '"+insCd+"'");
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{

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

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
* 복사하기
**/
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
* 일괄입력
**/
function div_input_btn_batchReg_onclick(obj:Button,  e:ClickEventInfo)
{
	var startNo = toNumber(div_input.msk_start.value,0);
	var endNo 	= toNumber(div_input.msk_end.value,0);
	
	if(startNo < 1 || endNo > 60){
		alert("회차적용은 1~60 회차까지입니다.");
		return;
	}
	
	var rateReg = div_input.msk_rate.value; //적용율
	
	if (Base.isEmpty(rateReg)){
		alert("적용율을 입력하세요 !");
		return;
	}

	var colNm = "";
	for(var i=startNo; i <= endNo; i++){
		
		if (i < 10) {
			colNm = '0' + i;
		} else {
			colNm = i;
		}
		
		ds_list.setColumn(ds_list.rowposition,"지급율"+colNm, rateReg);
		
	}
}


/**
* FC초회
**/
function div_input_btn_fcFirstSet_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_firstSetPop("FC");
}

/**
* 관리자초회
**/
function div_input_btn_mngFirstSet_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_firstSetPop("관리자");
}

/**
* 초회설정 팝업
**/
function fn_firstSetPop(regGbn){
	
	
	var seq = toNumber(ds_list.getColumn(ds_list.rowposition,"SEQ"),0);
	
	if(seq == 0){
		alert("규정등록 후 초회설정이 가능합니다.");
		return;
	}
	
	var oArgs = { pv_insCd : ds_list.getColumn(ds_list.rowposition,"보험사코드")
	             ,pv_YYMM : ds_list.getColumn(ds_list.rowposition,"시작일자")
	             ,pv_bonbuCd : ds_list.getColumn(ds_list.rowposition,"본부코드")
	             ,pv_goodsGbn : ds_list.getColumn(ds_list.rowposition,"상품구분")
	             ,pv_regGbn : regGbn
	             ,pv_seq : ds_list.getColumn(ds_list.rowposition,"SEQ")
				};          
				
	var rtn = comSys.openPopup("Pay::PayRulePgmStandard_p01.xfdl", "PayRulePgmStandard_p01", oArgs);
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
