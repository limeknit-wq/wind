/********************************************************************************
 * Name			: ContractCheckStatus.xfdl
 * Title		: 상품비교 확인서 접수현황
 * Desc			: 상품비교 확인서 접수현황
 * 작성자		: 서정배
 * 작성일		: 2017.04.17
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode  = "0000000001"; // 회사전체..코드
  
// 조직변수 1~10개 생성...   
var fv_deptCode01 = "";
var fv_deptCode02 = "";
var fv_deptCode03 = "";
var fv_deptCode04 = "";
var fv_deptCode05 = "";
var fv_deptCode06 = "";
var fv_deptCode07 = "";
var fv_deptCode08 = "";
var fv_deptCode09 = "";
var fv_deptCode10 = "";

// 날짜 변수 설정
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;

// Target
var fv_fspName;
var fv_schDs, fv_schDsTxt;
var fv_cntTxt, fv_outputGrd;
var fv_conGbn;

var fv_NO_EMP      = gv_userId;				 
var fv_NM_KORNAME  = gv_userName;
var fv_OrgAuthCode = comSys.getUserInfo('조직권한코드');
  
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	//공통코드 설정
	var param = [
		{code:"OG25",	dsName:"ds_org",			selecttype:"A", targetObj:div_search.cbo_cdAuthority}	// 조직
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	//계약일자 설정
	div_search.cp_periodConDate.setData(["20170401",today]); 
  
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
	//fn_search();
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 20170417 s
 * 사용자정보 조회
 */ 
function fn_search() {
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	ds_input.setColumn(0, "SHOP_CD", sCd_Dept);
	
	ds_input.setColumn(0, "CON_SDATE", div_search.cp_periodConDate.getData()[0]); // FROM_DATE 담기
	ds_input.setColumn(0, "CON_EDATE", div_search.cp_periodConDate.getData()[1]); // TO_DATE 담기
   
	fsp_clear();
	fsp_addSearch("contract:ContractCheckStatus_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, "ds_list=ds_output"	// outDs
		, ""
		, "fn_afterSearch"
		, true
	);
}

/**
 * 신규 호출
 */
function fn_new() {
}

/**
 * 출력 호출
 */
function fn_print() {
	this.print(false);
}

/**
 * 엑셀 호출
 */
function fn_excel() {

	//comSys.exportExcel(fv_outputGrd, fv_conGbn + "_보유계약리스트", "Sheet1", false);
	
	var GridNam;
	var sheetNam;
	var tabGbn = Tab00.tabindex;
	
	if (tabGbn == 0){
	    GridNam = Tab00.tabpage1.exGrid00;
	}
	if (tabGbn == 1){
	    GridNam = Tab00.tabpage2.exGrid00;
	}
	if (tabGbn == 2){
	    GridNam = Tab00.tabpage3.exGrid00;
	}
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel2(GridNam, "","Sheet1",false);   
    }
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 20170417 s
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	fn_setFilter(div_search.Radio00.index);
}
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
// 콤보에서 선택된 조직 맨 마지막값가져오기.
// 20170417 s
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}
	
	return sDeptCd;
}

// 조회기준 Filter Set
function fn_setFilter(idx) {
	switch(idx) {
		case 0 :
			ds_list.filterstr = "순서4 <= 1";
			
// 			ds_list.setFormatColProperty(1, "size", 50);
// 			ds_list.setFormatColProperty(2, "size", 0);
// 			ds_list.setFormatColProperty(3, "size", 0);
// 			ds_list.setFormatColProperty(4, "size", 0);
			break;
		
		case 1 :
			ds_list.filterstr = "순서4 <= 2";
			
// 			ds_list.setFormatColProperty(1, "size", 50);
// 			ds_list.setFormatColProperty(2, "size", 50);
// 			ds_list.setFormatColProperty(3, "size", 0);
// 			ds_list.setFormatColProperty(4, "size", 0);
			break;
			
		case 2 :
			ds_list.filterstr = "순서4 <= 3";
			
// 			ds_list.setFormatColProperty(1, "size", 50);
// 			ds_list.setFormatColProperty(2, "size", 50);
// 			ds_list.setFormatColProperty(3, "size", 50);
// 			ds_list.setFormatColProperty(4, "size", 0);
			break;
	}
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
function grd_copy_paste_onkeydown(obj:exGrid, e:KeyEventInfo)
{
	//복사(Ctrl + C), 붙여넣기(Ctrl + V) 키입력처리 공통함수 호출
	utlf_grdCopy_Paste(obj, e);
}


/**
* Grid/Excel간 Copy & Paste
* @param : obj	- Grid Object
* @param e		- Event Info
* @return : N/A
* @example : utlf_grdCopy_Paste(obj, e)
*/
function utlf_grdCopy_Paste(obj, e) {
	
	if(e.ctrlKey){
		if(e.keycode == 67){
			//Grid Binddataset
			var strGrdDsNm = obj.binddataset;
			
			var v_clip = "";
			var strSeperate = "	";
			for (var i=obj.selectstartrow;i<=obj.selectendrow;i++) {
				for (var j=obj.selectstartcol;j<=obj.selectendcol;j++) {
					if (j < obj.selectendcol) {
						v_clip += obj.getCellValue(i,j) + strSeperate;						
					} else {
						v_clip += obj.getCellValue(i,j);
					}
				}
				if (i < obj.selectendrow) {
					v_clip += "\r\n";
				}
			}
			v_clip += "\r\n";
			system.clearClipboard();
			system.setClipboard("CF_UNICODETEXT",v_clip);	
		}else if(e.keycode == 86){
			var bAddrow = true;
			if (!utlf_IsNull(utlf_grdCopy_Paste.arguments[2])) {
				bAddrow = utlf_grdCopy_Paste.arguments[2];
			}
			//Grid Binddataset
			var strGrdDsNm = obj.binddataset;
			//cell count
			var nGrdCellCnt = obj.getCellCount("body");
			//cell position
			var nGrdCellPos = obj.getCellPos();			
			//row position
			var nRowPos = eval(strGrdDsNm).rowposition;
			//arrText2 index
			var k = 0;
			//Dataset rowcount
			var nDsRowCnt = eval(strGrdDsNm).getRowCount();		

			
			var t_clip = system.getClipboard("CF_UNICODETEXT");
			var strText = new String(t_clip);
			var arrText = new Array();
			var arrText2 = new Array();
			arrText = strText.split("\r\n");
			if (nDsRowCnt < (arrText.length + nRowPos -1)) {
				if (bAddrow) {
					
				} else {
					return false;
				}			
			}			
			//복사한 Row만큼
			for (var i=0;i<arrText.length;i++) {
				if (utlf_IsNull(arrText[i])) {
					return;
				}
				arrText2 = arrText[i].split("	");

				//기존 dataset갯수보다 많은 경우
				if ( nDsRowCnt <= nRowPos) {
					var nAddrow = eval(strGrdDsNm).addRow();
				}
				
				var nLoopCnt = (nGrdCellPos + arrText2.length);
				if (nLoopCnt > nGrdCellCnt) {
					nLoopCnt = nGrdCellCnt;
				}
				//Dataset setcolumn
				for (var j=nGrdCellPos;j<nLoopCnt;j++) {	
					obj.setCellPos(j);
					obj.showEditor(true);
					obj.setEditText(arrText2[k]);
					k++;
					obj.showEditor(false);
				}				
				nRowPos++;
				eval(strGrdDsNm).rowposition = nRowPos;
				k = 0;
			}
			return true;
		}
	}
}

/**
* Null에 해당하는 값 체크.
* @param : sValue - Null 확인 밗
* @return : true/false
* @example : utlf_IsNull(sValue);
*/
function utlf_IsNull(sValue)
{
	if( new String(sValue).valueOf() == "undefined") 
		return true;
	if( sValue == null )
		return true;
	if( ("x"+sValue == "xNaN") && ( new String(sValue.length).valueOf() == "undefined" ) )
		return true;
	if( sValue.length == 0 )
		return true;
	return false;
}


// 조회기준 선택
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fn_setFilter(obj.index);
}

function div_search_Radio00_onitemclick(obj:Radio, e:RadioMouseEventInfo) {
	fn_setFilter(obj.index);
}
