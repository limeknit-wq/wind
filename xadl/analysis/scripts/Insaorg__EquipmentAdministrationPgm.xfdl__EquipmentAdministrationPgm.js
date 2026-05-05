/********************************************************************************
 * Name			: EquipmentAdministrationPgm.xfdl
 * Title		: 자산및비품관리
 * Desc			: 자산및비품관리
 * 작성자		: 손혜진
 * 작성일		: 2019.11.14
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


	//공통코드 설정
	var param = [
			 {code:"IS01", dsName:"ds_IS01", selecttype:"A", targetObj:div_search.cbo_gbnDt} //구분상세
			,{code:"IS01", dsName:"ds_IS01_G", targetObj:exGrid00,bindcolumn:"구분상세"}
			,{code:"HU91", dsName:"ds_HU91_G", targetObj:exGrid00,bindcolumn:"구분상세2"}
			,{code:"SY68", dsName:"ds_SY68", selecttype:"A", targetObj:div_search.cbo_item}  //항목
			,{code:"SY68", dsName:"ds_SY68_G", targetObj:exGrid00,bindcolumn:"항목"}
			,{code:"SY70", dsName:"ds_SY70", selecttype:"A", targetObj:div_search.cbo_state}  //상태
			,{code:"SY70", dsName:"ds_SY70_G", targetObj:exGrid00,bindcolumn:"상태"}
			,{code:"SY69", dsName:"ds_SY69", targetObj:exGrid00,bindcolumn:"사용부서"} 			
		];

	//공통코드 가져오기
	gfn_comCode(param);
	
	// 조회 조건 날짜 셋팅
	var objDate = new Date();
	var NowYear = objDate.getYear(); //올해
	var lastYear = NowYear-1//작년
	var nextYear = NowYear+1//후년	
	var today = Base.date.getDate(); // 오늘
	var typeChange1 = String(lastYear+"0101");
	var typeChange2 = String(lastYear);
	
	div_search.cp_periodMonthCal.setData(["20010101", today]);
	
	// 밸리데이션 설정
	exGrid00.valid = "구분|required^구분상세|required^항목|required^구입년월|required^사용부서|required^상태|required";
	
	fv_today = Base.date.getDate();
	
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	var nRow = ds_IS01.insertRow(1);
	
	ds_IS01.setColumn(nRow,"CD_CODE","본사");
	ds_IS01.setColumn(nRow,"NM_CODE","본사");
	
	var nRow = ds_IS01_G.insertRow(1);
	
	ds_IS01_G.setColumn(nRow,"CD_CODE","본사");
	ds_IS01_G.setColumn(nRow,"NM_CODE","본사");
	
	
	cbo_gbnDt.codecolumn = "CD_CODE";
	cbo_gbnDt.datacolumn = "NM_CODE";
	cbo_gbnDt.innerdataset = "ds_IS01";
	cbo_gbnDt.index = 0;
	
	cbo_item.codecolumn = "CD_CODE";
	cbo_item.datacolumn = "NM_CODE";
	cbo_item.innerdataset = "ds_SY68";
	cbo_item.index = 0;
	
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
	
	var gbn = comSys.transNullToEmpty(div_search.rdo_gbn.value); //구분
	var gbnDt = comSys.transNullToEmpty(div_search.cbo_gbnDt.value); //구분상세
 	var item = comSys.transNullToEmpty(div_search.cbo_item.value); //항목
	var buyYYMM = comSys.transNullToEmpty(div_search.cp_periodMonthCal.getData()); //구입년월
	var state = comSys.transNullToEmpty(div_search.cbo_state.value); //상태
	
	var nRow = ds_input.addRow();
	ds_input.setColumn(0,"구분",gbn);
	ds_input.setColumn(0,"구분상세",gbnDt);
	ds_input.setColumn(0,"항목",item);
	ds_input.setColumn(0,"시작년월",buyYYMM[0]);
	ds_input.setColumn(0,"종료년월",buyYYMM[1]);
	ds_input.setColumn(0,"상태",state);
	
	fsp_clear();
	fsp_addSearch("insaorg:EquipmentAdministrationPgm_s", false);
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
	
// 	trace(ds_list.findRow("구분","보험사"));
// 	trace(ds_list.findRowExpr(" comSys.transNullToEmpty(자산번호) == '' "));
// 	
// 	if(ds_list.findRow("구분","보험사") > -1){
// 		
// 		if(ds_list.findRowExpr(" comSys.transNullToEmpty(자산번호) == '' ") > -1){
// 			alert("구분값이 보험사인 경우 자산번호는 필수 값 입니다.");
// 			return;
// 		}
// 	}
	
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"insaorg:EquipmentAdministrationPgm_i"	// insert
			, "insaorg:EquipmentAdministrationPgm_i"	// update
			, "insaorg:EquipmentAdministrationPgm_d"	// delete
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
	//기본값 셋팅
	var nRow = ds_list.addRow();
	
	ds_list.setColumn(nRow,"구입년월",fv_today.substr(0,6));
	ds_list.setColumn(nRow,"담당사원코드",gv_userId);
	ds_list.setColumn(nRow,"담당사원명",gv_userName);
	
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
* 구분상세 제어
**/
function div_search_rdo_gbn_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{	
	var gbn = e.postvalue;
	var filterStr = " CD_CODE ";
	
	switch(gbn){
		case "본사":
			//filterStr += "==";
			filterStr = "CD_CODE == '본사'"
			break;
		case "보험사":
			//filterStr += "<>";
			filterStr = "CD_CODE <> '본사'"
			break;
		default:
			filterStr = "";
	}
	
	ds_IS01.filter(filterStr);
	div_search.cbo_gbnDt.index = 0;
	
}

function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltipStr = obj.getCellProperty("body",e.col,"tooltiptext");
	
	if(!(tooltipStr == "사용" || tooltipStr == "담당")) return;

	fn_schSawon(tooltipStr);
}


/**
* 사원찾기 / 초기화
*/
function fn_schSawon(colNM) {
	
	var oArgs = {};
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
	
	var nRow = ds_list.rowposition;
    
    ds_list.setColumn(nRow,colNM+"사원코드","");
	ds_list.setColumn(nRow,colNM+"사원명","");
	
	if(!Base.isEmpty(rtn)) {
	
		ds_list.setColumn(nRow,colNM+"사원코드",rtn[0]);
		ds_list.setColumn(nRow,colNM+"사원명",rtn[1]);
		
	}
}

/**
* 구분상세 제어
**/
function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	if(e.columnid <> "구분") return;
	
	ds_list.setColumn(e.row,"구분상세","");
	
	var gbn = e.newvalue;
	var filterStr = " CD_CODE ";
	
	switch(gbn){
		case "본사":
			//filterStr += "==";
			filterStr = "CD_CODE == '본사'"
			break;
		case "보험사":
			//filterStr += "<>";
			filterStr = "CD_CODE <> '본사'"
			break;
		default:
			filterStr = "";
	}
	
	ds_IS01_G.filter(filterStr);
	
}

function cbo_gbnDt_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	if(Base.isEmpty(e.postvalue) || comSys.transNullToEmpty(e.postvalue) == ''){
		ds_list.filter("");
	}else{
		ds_list.filter("구분상세 == '"+e.postvalue+"'");
	}
}

function cbo_item_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	if(Base.isEmpty(e.postvalue) || comSys.transNullToEmpty(e.postvalue) == ''){
		ds_list.filter("");
	}else{
		ds_list.filter("항목 == '"+e.postvalue+"'");
	}
}
