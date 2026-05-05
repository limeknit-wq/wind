/********************************************************************************
 * Name			: UsesignetIedgerPgm.xfdl
 * Title		: 사용인감대장(본사,사업단)
 * Desc			: 사용인감대장(본사,사업단)
 * 작성자		: 손혜진
 * 작성일		: 2019.11.15
 * 변경사항		:
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_today; //현재일자
var fv_deptCode  = gv_DeptCode; // 회사전체..코드
var fv_menuId = parent.pv_menuId; //메뉴id
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	//div_search.exOrg_dept.SetComboCnt = gv_DeptCboCnt; //콤보갯수변경
	div_search.exOrg_dept.SetComboCnt = 3; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = gv_DeptCode; //기본조직코드

	//공통코드 설정
	var param = [
			 {code:"SY71", dsName:"ds_SY71_G", targetObj:Tab00.tpg_reg.exGrid00,bindcolumn:"제출처구분"}
			,{code:"SY72", dsName:"ds_SY72_G", targetObj:Tab00.tpg_reg.exGrid00,bindcolumn:"항목"}
	]

	//공통코드 가져오기
	gfn_comCode(param);
   
	// 밸리데이션 설정
	Tab00.tpg_reg.exGrid00.valid = "사용일자|required^사원코드|required^제출처구분|required^항목|required^처리상태|required";
	
	fv_today = Base.date.getDate(); //현재일자
	
	var today01 = fv_today.substr(0,6)+'01';
	
	div_search.cp_periodCal00.setData([today01,fv_today]);
	
	if(gv_orgAuthCode == "00"){
		div_search.rdo_gbn.value = "본사";
		div_search.rdo_gbn.enable = true;
	}else{
		div_search.rdo_gbn.value = "사업단";
		div_search.rdo_gbn.enable = false;
	}
	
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
	var tpgId = Tab00.components[Tab00.tabindex];

	tpgId.exGrid00.clear();
	var outDs = tpgId.exGrid00.binddataset;

	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode;
 	var fromDt = comSys.transNullToEmpty(div_search.cp_periodCal00.getData()); //구입년월
 	var noEmp = comSys.transNullToEmpty(div_search.edt_noEmp.value); //사원코드
	var state = comSys.transNullToEmpty(div_search.cbo_state.value); //상태
	var regGbn = div_search.rdo_gbn.value;
	
	ds_input.clearData();
	var nRow = ds_input.addRow();
	ds_input.setColumn(nRow,"등록구분",regGbn);
	ds_input.setColumn(nRow,"점포코드",sCd_Dept);
	ds_input.setColumn(nRow,"시작일자",fromDt[0]);
	ds_input.setColumn(nRow,"종료일자",fromDt[1]);
	ds_input.setColumn(nRow,"사원코드",noEmp);
	ds_input.setColumn(nRow,"처리상태",state);
	                       
	
	fsp_clear();
	fsp_addSearch("insaorg:UsesignetIedgerPgm_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,outDs+"=ds_output"	// outDs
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
	var tpgId = Tab00.components[Tab00.tabindex];
	var inDs = tpgId.exGrid00.binddataset;
	

    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(this.objects[inDs]))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    var workGbn = "";
    if(tpgId.name == "tpg_reg"){
		workGbn = "신청";
		// 밸리데이션 체크
		if(!comValid.isValid(tpgId.exGrid00)) return;
	}else{
		workGbn = "승인";
	}
	
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"insaorg:UsesignetIedgerPgm_i"	// insert
			, "insaorg:UsesignetIedgerPgm_u"	// update
			, "insaorg:UsesignetIedgerPgm_d"	// delete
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
			,"ds_input="+inDs+":U"	// inDs
			,""	// outDs
			,"업무구분="+workGbn// args 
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
	var nRow = ds_reg.addRow();
	var regGbn = div_search.rdo_gbn.value;
	ds_reg.setColumn(nRow,"등록구분",regGbn);
	ds_reg.setColumn(nRow,"사용일자",fv_today);
	ds_reg.setColumn(nRow,"처리상태","신청");
	ds_reg.setColumn(nRow,"사원코드",gv_userId);
	ds_reg.setColumn(nRow,"사원명",gv_userName);
}

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{	
	ds_reg.enableevent = false;
	ds_reg.deleteRow(ds_reg.rowposition);
	ds_reg.enableevent = true;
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
	var tpgId = Tab00.components[Tab00.tabindex];
	var objDs = this.objects[tpgId.exGrid00.binddataset];
	
	tpgId.sta_gridListCnt.text = comSys.getGridRowCntText(objDs);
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
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
* 승인정보저장
**/
function div_search_btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	var fRow = -1;
	
	fRow = ds_ok.findRowExpr("처리상태 == '승인' && 체크 == '1'");
	
	if(fRow > -1){
		alert("이미 승인된 건이 존재합니다. 확인 후 처리하세요.");
		return;
	}
	
	var chkYn = Tab00.tpg_ok.cbo_state.value;
	
	if(Base.isEmpty(chkYn) || chkYn == "신청"){
		alert("적용할 처리상태를 선택하세요.");
		return;
	}
	
	fRow = ds_ok.findRow("체크","1");
	
	if(fRow < 0){
		alert("적용할 데이터를 선택하세요.");
		return;
	}
	
	if(!comSys.showMsg(chkYn+" 상태로 일괄 적용 하시겠습니까?","Q")) return;
	
	for(var i=0;i<ds_ok.rowcount;i++){
		if(ds_ok.getColumn(i,"체크") == "1"){
			ds_ok.setColumn(i,"처리상태",chkYn);
			ds_ok.setColumn(i,"처리사원코드",gv_userId);
			//ds_ok.setColumn(i,"처리사원명",gv_userName);
			
			if(chkYn == "승인"){
				ds_ok.setColumn(i,"처리일자",fv_today);
			}else{
				ds_ok.setColumn(i,"처리일자","");
			}
			
		}
		
	}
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

function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltipStr = obj.getCellProperty("body",e.col,"tooltiptext");
	
	if(tooltipStr <> "사원") return;

	fn_schSawon("G",ds_reg);
}


/**
* 사원찾기 / 초기화
*/
function fn_schSawon(gbn,objDs:Dataset) {
	
	var oArgs = {};
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
	
    if(gbn == "G"){
		var nRow = objDs.rowposition;
		
		objDs.setColumn(nRow,"사원코드","");
		objDs.setColumn(nRow,"사원명","");
	}else{
		div_search.edt_noEmp.value = "";
		div_search.edt_nmEmp.value = "";
	}
	
	if(!Base.isEmpty(rtn)) {
	
		if(gbn == "G"){
			objDs.setColumn(nRow,"사원코드",rtn[0]);
			objDs.setColumn(nRow,"사원명",rtn[1]);
		}else{
			div_search.edt_noEmp.value = rtn[0];
			div_search.edt_nmEmp.value = rtn[1];
		}
		
	}
}

function div_search_btn_empSch_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("S",null);
}

function div_search_btn_empReset_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_noEmp.value = "";
	div_search.edt_nmEmp.value = "";
}

function Tab00_canchange(obj:Tab, e:TabIndexChangeEventInfo)
{
	var tpgId = obj.components[e.postindex];
	if (tpgId.name == "tpg_ok" && !(gv_orgAuthCode == "00" || gv_orgAuthCode == "01")) {
		alert("승인 권한이 없습니다.");
		return;
	}
}
