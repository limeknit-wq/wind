/********************************************************************************
 * Name			: PayEmpRateF.xfdl
 * Title		: 사원지급율등록(A)
 * Desc			: 사원지급율등록(A)
 * 작성자		: 손혜진
 * 작성일		: 2020.03.17
 * 변경사항		:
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
	gfn_loadForm(obj);
	
	div_search.exOrg_dept.SetComboCnt = gv_DeptCboCnt; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = gv_DeptCode; //기본조직코드
	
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
	exGrid00.clear();
	ds_list.clearData();
	
	var sDeptCd	= div_search.exOrg_dept.getData();
	
	if(Base.isEmpty(sDeptCd[0].code)){
		alert("조직을 선택하세요.");
		return;
	}
	
	var retireYn = comSys.transNullToEmpty(div_search.rdo_retireYn.value);
	var empNo = comSys.transNullToEmpty(div_search.edt_empNo.value);
	
	ds_input.clearData();
	var nRow = ds_input.addRow();
	ds_input.setColumn(0,"사업단코드",sDeptCd[0].code);  
	ds_input.setColumn(0,"본부코드",sDeptCd[1].code);   
	ds_input.setColumn(0,"지점코드",sDeptCd[2].code);   
	ds_input.setColumn(0,"센터코드",sDeptCd[3].code);    
	ds_input.setColumn(0,"재직구분",retireYn);
	ds_input.setColumn(0,"사원코드",empNo);
	
	fsp_clear();
	fsp_addSearch("pay:PayEmpRateF_s", false);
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
			"pay:PayEmpRateF_i"	// insert
			, "pay:PayEmpRateF_i"	// update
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
* 사원찾기
**/
function div_search_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
	
	if(Base.isEmpty(rtn)) return;

	div_search.edt_empNo.value = rtn[0];
	div_search.edt_empNm.value = rtn[1];
}

// 사원 초기화
function div_search_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	div_search.edt_empNo.value = "";
	div_search.edt_empNm.value = "";
}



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
* 설정 팝업
**/
function fn_rankSetPop(obj:Button, e:ClickEventInfo){
	
	var empNo = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition,"사원코드"));
	
	if(Base.isEmpty(empNo)){
		alert("사원을 선택하세요.");
		return;
	}
	
	var tableNm = "";
	var colNm 	= "지급율";
	
	switch(obj.name){
		case "btn_schLF": // 생보초회등급
		case "btn_schNF": // 손보초회등급
			tableNm = "수수료등급";
			break;
		case "btn_schLM": // 생보유지등급
		case "btn_schNM": // 손보유지등급
			tableNm = "유지등급";
			break;
		case "btn_schNR": // 일반등급
			tableNm = "일반등급";
			break;
		case "btn_schCR": //자동차등급
			tableNm = "자동차등급";
			break;
		case "btn_schSR": //수수료적립율
			tableNm = "적립등급";
			colNm 	= "적립율";
			break;
			
	}
	
	var oArgs = { pv_tableNm : tableNm
	             ,pv_colNm : colNm
				};          
				
	var rtn = comSys.openPopup("Pay::PayEmpRateF_p01.xfdl", "PayEmpRateF_p01", oArgs);
	
	if(!Base.isEmpty(rtn)) {
		
		var cRow = ds_list.rowposition;
		switch(obj.name){
			case "btn_schLF": // 생보초회등급
				ds_list.setColumn(cRow,"수수료등급",gfn_decodeURI(rtn["등급"]));
				ds_list.setColumn(cRow,"수수료등급명",gfn_decodeURI(rtn["등급명"]));
				ds_list.setColumn(cRow,"수수료지급기준",gfn_decodeURI(rtn["지급기준"]));
				ds_list.setColumn(cRow,"수수료지급율",gfn_decodeURI(rtn["지급율"]));
				break;
			case "btn_schLM": // 생보유지등급
				ds_list.setColumn(cRow,"유지등급",gfn_decodeURI(rtn["등급"]));
				ds_list.setColumn(cRow,"유지등급명",gfn_decodeURI(rtn["등급명"]));
				ds_list.setColumn(cRow,"유지지급기준",gfn_decodeURI(rtn["지급기준"]));
				ds_list.setColumn(cRow,"유지지급율",gfn_decodeURI(rtn["지급율"]));
				break;
			case "btn_schNF": // 손보초회등급
				ds_list.setColumn(cRow,"손보등급",gfn_decodeURI(rtn["등급"]));
				ds_list.setColumn(cRow,"손보등급명",gfn_decodeURI(rtn["등급명"]));
				ds_list.setColumn(cRow,"손보지급율",gfn_decodeURI(rtn["지급율"]));
				ds_list.setColumn(cRow,"손보지급기준",gfn_decodeURI(rtn["지급기준"]));
				break;
			case "btn_schNM": // 손보유지등급
				ds_list.setColumn(cRow,"손보유지등급",gfn_decodeURI(rtn["등급"]));
				ds_list.setColumn(cRow,"손보유지등급명",gfn_decodeURI(rtn["등급명"]));
				ds_list.setColumn(cRow,"손보유지지급기준",gfn_decodeURI(rtn["지급기준"]));
				ds_list.setColumn(cRow,"손보유지지급율",gfn_decodeURI(rtn["지급율"]));
				break;                
			case "btn_schNR": // 일반등급
				ds_list.setColumn(cRow,"일반등급",gfn_decodeURI(rtn["등급"]));
				ds_list.setColumn(cRow,"일반등급명",gfn_decodeURI(rtn["등급명"]));
				ds_list.setColumn(cRow,"일반지급기준",gfn_decodeURI(rtn["지급기준"]));
				ds_list.setColumn(cRow,"일반지급율",gfn_decodeURI(rtn["지급율"]));
				break;
			case "btn_schCR": //자동차등급
				ds_list.setColumn(cRow,"자동차등급",gfn_decodeURI(rtn["등급"]));
				ds_list.setColumn(cRow,"자동차등급명",gfn_decodeURI(rtn["등급명"]));
				ds_list.setColumn(cRow,"자동차지급기준",gfn_decodeURI(rtn["지급기준"]));
				ds_list.setColumn(cRow,"자동차지급율",gfn_decodeURI(rtn["지급율"]));
				break;
			case "btn_schSR": //수수료적립율
				ds_list.setColumn(cRow,"적립등급",gfn_decodeURI(rtn["등급"]));
				ds_list.setColumn(cRow,"적립등급명",gfn_decodeURI(rtn["등급명"]));
				ds_list.setColumn(cRow,"적립기준",gfn_decodeURI(rtn["지급기준"]));
				ds_list.setColumn(cRow,"적립율",gfn_decodeURI(rtn["지급율"]));
				break;
			
		}
		
		
	}
	
}

/**
* 설정 초기화
**/
function fn_initRnkBtn(obj:Button, e:ClickEventInfo){
	
	
	var cRow = ds_list.rowposition;
	var colNm = "";
	var colNm2 = "지급율";
	var colNm3 = "지급기준";
	switch(obj.name){
		case "btn_initLF": // 생보초회등급
			colNm = "수수료";
			colNm2 = colNm+colNm2;
			colNm3 = colNm+colNm3;
			break;
		case "btn_initLM": // 생보유지등급
			colNm = "유지";
			colNm2 = colNm+colNm2;
			colNm3 = colNm+colNm3;
			break;
		case "btn_initNF": // 손보초회등급
			colNm = "손보";
			colNm2 = colNm+colNm2;
			colNm3 = colNm+colNm3;
			break;
		case "btn_initNM": // 손보유지등급
			colNm = "손보유지";
			colNm2 = colNm+colNm2;
			colNm3 = colNm+colNm3;
			break;                
		case "btn_initNR": // 일반등급
			colNm = "일반";
			colNm2 = colNm+colNm2;
			colNm3 = colNm+colNm3;
			break;
		case "btn_initCR": //자동차등급
			colNm = "자동차";
			colNm2 = colNm+colNm2;
			colNm3 = colNm+colNm3;
			break;
		case "btn_initSR": //수수료적립율
			colNm = "적립";
			colNm2 = "적립율";
			colNm3 = "적립기준";
			break;
		
	}
	
	ds_list.setColumn(cRow,colNm+"등급","");
	ds_list.setColumn(cRow,colNm+"등급명","");
	ds_list.setColumn(cRow,colNm2,"");
	ds_list.setColumn(cRow,colNm3,"");
}
