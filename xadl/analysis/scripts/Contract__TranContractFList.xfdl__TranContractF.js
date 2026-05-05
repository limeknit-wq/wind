/********************************************************************************
 * Name			: TranContractFList.xfdl
 * Title		: 수금이관 조회
 * Desc			: 수금이관 조회
 * 작성자		: Y.H.Y
 * 작성일		: 2019.04.22
 * 변경사항	: 
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = '0000000000'; // 회사전체..코드
 
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	//동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드 	
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
  
    // 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜 
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	// 컴포넌트 기본 설정
	div_search.cp_periodCal_btn00.setData([firstDate, today]); 
	
	//공통코드 설정
	var param = [
		{code:"IS194", dsName:"ds_transferGbn",selecttype:"A", targetObj:div_search.Combo02} 		// 수금이관구분
		,{code:"IS195", dsName:"ds_transferReason",selecttype:"A", targetObj:div_search.Combo03} 	// 수금이관사유
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	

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
	exGrid01.clear();
	
	var nRow 	= ds_input.addRow();
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var groupStand		= div_search.Radio00.value;
	var sDate			= div_search.cp_periodCal_btn00.getData()[0];
	var eDate			= div_search.cp_periodCal_btn00.getData()[1];
	var beforSawonCD 	= div_search.edt_sawon_cd00.value;
	var afterSawonCD 	= div_search.edt_sawon_cd.value;
	var escalationGbn	= div_search.Radio01.value;
	var escalationSau	= div_search.Combo03.value;
	
	
	ds_input.setColumn(nRow,"점포코드",				sCd_Dept);
	ds_input.setColumn(nRow,"조직기준",				groupStand);
	ds_input.setColumn(nRow,"이관일자시작",			sDate);
	ds_input.setColumn(nRow,"이관일자종료",			eDate);
	ds_input.setColumn(nRow,"이관보낸수금사원코드",	beforSawonCD);
	ds_input.setColumn(nRow,"이관받은수금사원코드",	afterSawonCD);
	ds_input.setColumn(nRow,"이관구분",				escalationGbn);
	ds_input.setColumn(nRow,"이관사유",				escalationSau);

	fsp_clear();
	fsp_addSearch("10.metlife/contract:TranContractFList_01_s", false);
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
 * 상세조회 콜백
 */

function fn_afterSearchDetail(ErrorCode, ErrorMsg)
{	
	sta_gridListCnt00.text = comSys.getGridRowCntText(ds_detail);
	
}

/**
 * 계약조회 콜백
 */

function fn_afterSearchContract(ErrorCode, ErrorMsg)
{	
	sta_gridListCnt01.text = comSys.getGridRowCntText(ds_list);
	
}
/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
	
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
		fn_search();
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
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      sDeptCd = '0000000000';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
}

/**
* 사원찾기 / 초기화
*/
function fn_schSawon(gbn,objDs:Dataset) {
	
	var oArgs = {};
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
	
    if (gbn == "G") {
		var nRow = objDs.rowposition;
		
		objDs.setColumn(nRow,"사원코드","");
		objDs.setColumn(nRow,"사원명","");
	} else if (gbn == "S1") {
		div_search.edt_sawon_cd00.value = "";
		div_search.edt_sawon_nm00.value = "";
	} else if (gbn == "S2") {
		div_search.edt_sawon_cd.value = "";
		div_search.edt_sawon_nm.value = "";
	}
	
	if(!Base.isEmpty(rtn)) {
		
		if(gbn == "G"){
			objDs.setColumn(nRow,"사원코드",rtn[0]);
			objDs.setColumn(nRow,"사원명",rtn[1]);
		} else if (gbn == "S1") {
			div_search.edt_sawon_cd00.value = rtn[0];
			div_search.edt_sawon_nm00.value = rtn[1];
		} else if (gbn == "S2") {
			div_search.edt_sawon_cd.value = rtn[0];
			div_search.edt_sawon_nm.value = rtn[1];
		}
	}
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 이관받은사번찾기 팝업띄우기 
 */
function div_search_btn_fndsawon00_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("S1",null);
}

/**
 * 이관받은사번찾기 초기화
 */
function div_search_btn_initSawon00_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_sawon_cd00.value = "";
	div_search.edt_sawon_nm00.value = "";
}


/**
 * 이관보낸사번찾기 팝업띄우기 
 */
function div_search_btn_fndsawon_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("S2",null);
}

/**
 * 이관보낸사번찾기 초기화
 */
function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_sawon_cd.value = "";
	div_search.edt_sawon_nm.value = "";
}
