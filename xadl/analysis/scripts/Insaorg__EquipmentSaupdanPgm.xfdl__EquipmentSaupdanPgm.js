/********************************************************************************
 * Name			: EquipmentAdministrationPgm.xfdl
 * Title		: 자산및비품관리_사업단
 * Desc			: 자산및비품관리_사업단
 * 작성자		: 박지영
 * 작성일		: 2020.02.24
 * 변경사항		: 
 
 2020.05.29 손혜진 수정 : 본사전산신청 여부 체크 및 필수값 체크 로직 변경
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

// 날짜 변수 설정
var fv_today;

var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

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
			{code:"HU91", dsName:"ds_HU91_G", targetObj:exGrid00,bindcolumn:"구분상세2"}
			,{code:"SY68", dsName:"ds_SY68", selecttype:"A", targetObj:div_search.cbo_item}  //항목
			,{code:"HU91", dsName:"ds_HU91_G2", selecttype:"A", targetObj:div_search.cbo_gbnDt2}  //구분상세2
			,{code:"SY70", dsName:"ds_SY70_G2", selecttype:"A", targetObj:div_search.cbo_state}  //상태
			,{code:"SY68", dsName:"ds_SY68_G", targetObj:exGrid00,bindcolumn:"항목"}
			,{code:"SY70", dsName:"ds_SY70_G", targetObj:exGrid00,bindcolumn:"상태"}		
				
			,{code:"HU91", dsName:"ds_HU91_G1", targetObj:exGrid01,bindcolumn:"구분상세2"}
			,{code:"SY70", dsName:"ds_SY70_G1", targetObj:exGrid01,bindcolumn:"상태"}
			,{code:"SY68", dsName:"ds_SY68_G1", targetObj:exGrid01,bindcolumn:"항목"}
		];

	//공통코드 가져오기
	gfn_comCode(param);
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	// 조회 조건 날짜 셋팅
	var objDate = new Date();
	var NowYear = objDate.getYear(); //올해
	var lastYear = NowYear-1//작년
	var nextYear = NowYear+1//후년	
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	var typeChange1 = String(lastYear+"0101");
	var typeChange2 = String(lastYear);
	
//	div_search.cp_periodCal.setData([thisMonthFirstDate, today]);
	//div_search.cp_periodCal.setData(["20010101", today]);
	
	// 밸리데이션 설정
	exGrid00.valid = "구분|required^구분상세|required^구분상세2|required^항목|required^구입년월|required^상태|required";
	
	fv_today = Base.date.getDate();	
	
	div_search.cbo_gbnDt.enable = false;
	div_search.cbo_gbnDt2.enable = false;
	if (gv_orgAuthCode <> '00' && gv_orgAuthCode <> '01'){ //본사아니면
		exGrid00.formatid = 'underOrg';
    }
	
	
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	fn_orgSearch();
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

	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var gbn = comSys.transNullToEmpty(div_search.rdo_gbn.value); //구분
	var gbnDt = comSys.transNullToEmpty(div_search.cbo_gbnDt.value); //구분상세
	var gbnDt2 = comSys.transNullToEmpty(div_search.cbo_gbnDt2.value); //구분상세2
 	var item = comSys.transNullToEmpty(div_search.cbo_item.value); //항목
//  	var sDateS	= div_search.cp_periodCal.getData()[0];
// 	var sDateE	= div_search.cp_periodCal.getData()[1];
 	var sNum = comSys.transNullToEmpty(div_search.edt_num.value); //자산번호
 	var sState = comSys.transNullToEmpty(div_search.cbo_state.value); //상태
	
	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0,"구분",gbn);
	ds_input.setColumn(0,"구분상세",gbnDt);
	ds_input.setColumn(0,"구분상세2",gbnDt2);
 	ds_input.setColumn(0,"항목",item);
// 	ds_input.setColumn(0,"시작일자",sDateS);
// 	ds_input.setColumn(0,"종료일자",sDateE);
	ds_input.setColumn(0,"자산번호",sNum);
	ds_input.setColumn(0,"상태",sState);
	
	fsp_clear();
	fsp_addSearch("insaorg:EquipmentSaupdanPgm_s", false);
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

	var fRow = ds_list.findRowExpr(" 상태 == '사용중' && Base.isEmpty(사용사원코드) ");
		
	if(fRow > -1){
		comSys.showMsg("상태가 사용중일 경우 사용담당자는 필수값 입니다.","I");
		ds_list.rowposition = fRow;
		return;
	}
	
	fRow = ds_list.findRowExpr(" 구분 == '보험사' && (Base.isEmpty(요청담당자) || Base.isEmpty(요청담당자전화번호) || Base.isEmpty(요청주소_기본)) ");
		
	if(fRow > -1){
		comSys.showMsg("구분이 보험사일 경우 요청담당자와 전화번호, 기본주소는 필수값 입니다.","I");
		ds_list.rowposition = fRow;
		return;
	}
	
	fRow = ds_list.findRowExpr("구분 == '보험사' && 구분상세2 == '1' && Base.isEmpty(변경주소_기본)");
	
	if(fRow > -1){
		comSys.showMsg("구분이 보험사이고, 구분상세2가 이전일 경우 변경주소는 필수값 입니다.","I");
		ds_list.rowposition = fRow;
		return;
	}

    //저장하시겠습니까 질의
    if(!comSys.showMsg("C0001","Q")) return;
 
	fsp_clear();
	fsp_addSave(
		"insaorg:EquipmentSaupdanPgm_i"	// insert
		, "insaorg:EquipmentSaupdanPgm_u"	// update
		, "insaorg:EquipmentSaupdanPgm_d"	// delete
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


/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	    	
	//기본값 셋팅
	var nRow = ds_list.addRow();
	
	if(ds_list.getColumn(nRow,"구분") == "사업단" && gv_orgAuthCode <> '00'){	
		ds_list.setColumn(nRow, "구분", "사업단");
		ds_list.setColumn(nRow, "구분상세",gv_org1);
	}
	
	ds_list.setColumn(nRow,"구입년월",fv_today.substr(0,6));
	ds_list.setColumn(nRow,"담당사원코드",gv_userId);
	ds_list.setColumn(nRow,"담당사원명",gv_userName);	
}

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{	
	if(ds_list.rowcount == 0) return;
	
	var nRow = ds_list.rowposition;
	var SendYN = ds_list.getColumn(nRow, "본사승인상태")
        
	if (SendYN == "승인완료"){
		alert("승인완료된 건은 삭제할 수 없습니다.");
		return;
	}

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

function fn_afterSave2(ErrorCode, ErrorMsg) 
{
	if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]); 
	} else {
		comSys.showMsg("보험사 전산신청이 완료되었습니다.\n\n"
			+"보험사전산신청 메뉴에서 공문첨부 및 작성 완료되어야 정상접수 됩니다.\n\n"
			+"보험사 전산을 신규로 수령하신 경우 자산번호 기재 및 상태값을 사용중으로\n\n"
			+"변경해주시기 바랍니다.", "I");
		fn_search();
	}
}

function fn_afterSearch_gbnDt(ErrorCode, ErrorMsg) 
{
	ds_gbnDt2.copyData(ds_gbnDt);
	
	ds_gbnDt.insertRow(0);	
	ds_gbnDt.setColumn(0,'코드','');
	ds_gbnDt.setColumn(0,'명칭','-전체-');
	ds_gbnDt.setColumn(0,'구분','');
	
	div_search.cbo_gbnDt.index = 0;
}


	
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
 * 선택된 조직 최종값
 */
function fn_ogranLastVal(){
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      sDeptCd = gv_DeptCode;  /// 회사전체...
   }
   return sDeptCd;
}

 /**
 * 조직 조회
 */
function fn_orgSearch() {
	
	fsp_clear();
	fsp_addSearch("insaorg:EquipmentSaupdanPgm_orgCombo", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""	// inDs
		, "ds_gbnDt=ds_out_gbnDt"				// outDs
		, ""		// args
		, "fn_afterSearch_gbnDt"
		, false
	);
}

function fn_findAddr(colNM)
{
    var oArgs = {};
    var sAddPost;
    var sAddress;
    var sAddressDetail;
    var nRow = ds_list.rowposition;
    
    var rtn = comSys.openPopup("com::comAddrPopup.xfdl", "popup1", oArgs);
    
    if(!Base.isEmpty(rtn)) {
		sAddPost = rtn.zipNo;
		sAddress = rtn.roadAddrPart1;
		sAddressDetail = rtn.addrDetail;
		sRoadAddrPart2 = rtn.roadAddrPart2;
	    
		if(!(Base.isEmpty(colNM))){
			ds_list.setColumn(nRow, colNM+"주소_우편번호", sAddPost);
			ds_list.setColumn(nRow, colNM+"주소_기본", sAddress);
			ds_list.setColumn(nRow, colNM+"주소_상세", sAddressDetail+" "+sRoadAddrPart2);
		} 		
	}
}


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
* 사원찾기 / 초기화
*/
function fn_schSawon(colNM) {
	
	var oArgs = {};
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
	
	var nRow = ds_list.rowposition;
     	
	if(!Base.isEmpty(rtn)) {
		if(!(Base.isEmpty(colNM))){
			ds_list.setColumn(nRow,colNM+"사원코드",rtn[0]);
			ds_list.setColumn(nRow,colNM+"사원명",rtn[1]);
			ds_list.setColumn(nRow,colNM+"본부명",rtn[6]);
			ds_list.setColumn(nRow,colNM+"지점명",rtn[10]);
			ds_list.setColumn(nRow,colNM+"사업단",rtn[45]);
		} 
		else {
			ds_list.setColumn(nRow,"요청담당자",rtn[1]);
			ds_list.setColumn(nRow,"요청담당자사원코드",rtn[0]);
		}
		
	}
}

function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	if (ds_list.rowcount == 0){
        comSys.showMsg("조회된 데이터가 없습니다.","E",["오류"]);
        return false;
    }
    
    var choice_count = ds_list.getCaseCount(" CHK == '1' && 구분 == '보험사'");

    if(choice_count == 0){
		comSys.showMsg("처리상태를 반영할 데이터를 선택하십시오.","E",["오류"]);
		return false;
    }
    
    var fRow = ds_list.findRowExpr("CHK == '1' && comSys.transNullToEmpty(보험사전산신청일자) <> ''");  
     
	if( fRow > -1){
		comSys.showMsg("이미 신청완료된 건이 있습니다.","E",["오류"]);
		return false;
	}
	
	if(!comSys.showMsg(choice_count+"건의 보험사 전산신청을 하시겠습니까?", "Q")) return;
	
	ds_list.filter("CHK == '1' && 구분 == '보험사'");
	ds_in_list.copyData(ds_list,true);
	ds_list.filter("");
	
	fsp_clear();
	fsp_addMulti("insaorg:EquipmentSaupdanPgm_a", "", 0, "", "N");

	// 서버 호출 
	fsp_callService(
		""
		,""
		,"ds_input=ds_in_list"	// inDs
		,""	// outDs
		,""// args 
		,"fn_afterSave2"
		,false
	);


}

function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltipStr = obj.getCellProperty("body",e.col,"tooltiptext");
	var nRow = ds_list.rowposition;
	var RowType = ds_list.getRowType(nRow);
	
	
	if(tooltipStr == "사용" || tooltipStr == "담당") {
		fn_schSawon(tooltipStr);
	}
	else if (tooltipStr == "담당자" && ds_list.getColumn(nRow, "구분") =="보험사"){
		fn_schSawon();
	}
	if (tooltipStr =="요청" && ds_list.getColumn(nRow, "구분") =="보험사"){
	
		fn_findAddr(tooltipStr);
	}
	
	if(tooltipStr =="변경" && ds_list.getColumn(nRow, "구분") =="보험사" && ds_list.getColumn(nRow, "구분상세2")=="1"){
		
		fn_findAddr(tooltipStr);

	} else if(tooltipStr =="변경" && ds_list.getColumn(nRow, "구분") =="보험사") {
		comSys.showMsg("보험사 전산신청시 이전하는 경우만 변경주소 입력이 가능합니다", "I");
	}
}




/**
* 구분상세 제어 (조회조건)
**/
function div_search_rdo_gbn_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{	
	var gbn = e.postvalue;
	
	switch(gbn){
		case "사업단":
			//같은사업단으로 고정(사업단로그인시)
			if(gv_orgAuthCode == '01'){
				ds_gbnDt.filter("코드=='"+gv_org1+"'");
			}else {
				ds_gbnDt.filter("구분 =='B' || 구분 ==''");
			}
			ds_SY68.filter("");
			div_search.cbo_gbnDt.enable = true;
			div_search.cbo_gbnDt2.enable = true;
			
			//구분상세2
			ds_HU91_G2.filter("STR_RELATION1 == 'T' || CD_CODE ==''");
			
			break;
		case "보험사":
			ds_gbnDt.filter("구분 =='A' || 구분 ==''");
			ds_SY68.filter("CD_CODE == '' || CD_CODE == 'A' || CD_CODE =='B' || CD_CODE =='G' || CD_CODE =='H' || CD_CODE =='I'");
			div_search.cbo_gbnDt.enable = true;
			div_search.cbo_gbnDt2.enable = true;
			
			//구분상세2
			ds_HU91_G2.filter("STR_RELATION2 == 'T' || CD_CODE ==''");
			
			break;
		default:
			ds_gbnDt.filter("");
			ds_SY68.filter("");
			ds_HU91_G2.filter("");
			div_search.cbo_gbnDt.enable = false;
			div_search.cbo_gbnDt2.enable = false;
			ds_HU91_G.filter("");
			break;
	}
	div_search.cbo_gbnDt.index = 0;
	div_search.cbo_item.index = 0;
}



/**
* 구분상세 제어 (그리드)
**/
function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	var nRow = ds_list.rowposition;
	if(e.columnid == "구분"){		
		var gbn = e.newvalue;
		
		switch(gbn){
			case "사업단":
// 				ds_HU91_G.filter("CD_CODE == '0' || CD_CODE == '1' || CD_CODE == '2'"
// 									+"|| CD_CODE == '5' || CD_CODE == '6' || CD_CODE == '7'"); //구분상세2
				ds_HU91_G.filter("STR_RELATION1 == 'T'"); //구분상세2
				ds_SY68_G.filter(""); //항목
				ds_SY70_G.filter("CD_CODE=='사용중' || CD_CODE == '미사용'"); //상태
				
				if(gv_orgAuthCode == '01'){
					ds_list.setColumn(nRow, "구분상세", gv_org1);
				} else {
					ds_gbnDt2.filter("구분 =='B'"); //구분상세 (사업단명)
					ds_list.setColumn(nRow, "구분상세", "");
				}
				ds_list.setColumn(nRow, "구분상세2", "");
				ds_list.setColumn(nRow, "항목", "");
				ds_list.setColumn(nRow, "상태", "");
				
				if(gv_orgAuthCode <> '00'){	
					ds_list.setColumn(nRow, "구분", "사업단");
					ds_list.setColumn(nRow, "구분상세",gv_org1);
				}
	
				break;
				
			case "보험사":
// 				ds_HU91_G.filter("CD_CODE == '0' || CD_CODE == '1' || CD_CODE == '2'"
// 									+"|| CD_CODE == '3' || CD_CODE == '4'"); //구분상세2
				ds_HU91_G.filter("STR_RELATION2 == 'T'"); //구분상세2
				ds_gbnDt2.filter("구분 =='A'"); //구분상세 (보험사명)
				ds_SY70_G.filter("CD_CODE=='사용중' || CD_CODE == '미사용' || CD_CODE == '신청중'"); //상태
				ds_SY68_G.filter("CD_CODE == 'A' || CD_CODE =='B' || CD_CODE =='G' || CD_CODE =='H' || CD_CODE =='I'"); //항목
				
				
				ds_list.setColumn(nRow, "구분상세", "");
				ds_list.setColumn(nRow, "구분상세2", "");
				ds_list.setColumn(nRow, "항목", "");
				ds_list.setColumn(nRow, "상태", "");
				break;
		}
	}

	
	//폐기, 분실, 기타 -> 미사용
	if(e.columnid == "구분상세2" && ds_list.getColumn(nRow, "구분")=="사업단"){
		if(ds_list.getColumn(nRow, "구분상세2")=="5" || ds_list.getColumn(nRow, "구분상세2")=="6" 
			|| ds_list.getColumn(nRow, "구분상세2")=="7"){
			ds_list.setColumn(nRow, "상태", "미사용");
		}
		else{
			ds_list.setColumn(nRow, "상태", "사용중");
		}
	}
}


function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	var sGbn = obj.getColumn(e.newrow, "구분");
	if(sGbn == '사업단'){
// 		ds_HU91_G.filter("CD_CODE == '0' || CD_CODE == '1' || CD_CODE == '2'"
// 								+"|| CD_CODE == '5' || CD_CODE == '6' || CD_CODE == '7'"); //구분상세2

		ds_HU91_G.filter("STR_RELATION1 == 'T'"); //구분상세2
		ds_gbnDt2.filter("구분 =='B'"); //구분상세1
		ds_SY68_G.filter(""); //항목
		ds_SY70_G.filter("CD_CODE=='사용중' || CD_CODE == '미사용'"); //상태
	} 
	else {
// 		ds_HU91_G.filter("CD_CODE == '0' || CD_CODE == '1' || CD_CODE == '2'"
// 								+"|| CD_CODE == '3' || CD_CODE == '4'"); //구분상세2
		
		ds_HU91_G.filter("STR_RELATION2 == 'T'"); //구분상세2
		ds_gbnDt2.filter("구분 =='A'"); //구분상세1
		ds_SY70_G.filter("CD_CODE=='사용중' || CD_CODE == '미사용' || CD_CODE == '신청중'"); //상태
		ds_SY68_G.filter("CD_CODE == 'A' || CD_CODE =='B' || CD_CODE =='G' || CD_CODE =='H' || CD_CODE =='I'"); //항목
	
	}
}

function stc_01_onclick(obj:Static,  e:ClickEventInfo)
{
	
}
