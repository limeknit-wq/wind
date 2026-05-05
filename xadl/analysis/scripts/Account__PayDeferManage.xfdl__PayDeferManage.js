/********************************************************************************
 * Name			: PayDeferManage.xfdl
 * Title		: 보류자관리
 * Desc			: 보류자관리
 * 작성자		: 박지영
 * 작성일		: 2020.03.27
 * 변경사항		: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	// 공통코드 설정
	var param = [
		{code:"IS632", dsName:"ds_deferGbn", selecttype:"A", targetObj:div_search.cbo_deferGbn}
		,{code:"IS632", dsName:"ds_deferGbn2", selecttype:"S", targetObj:exGrid00, bindcolumn:"보류구분"}
		
		,{code:"IS632", dsName:"ds_deferGbn2", selecttype:"S", targetObj:exGrid01, bindcolumn:"보류구분"}
	];
		
	// 공통코드 가져오기
	gfn_comCode(param);
	
	// 그리드 Validation 체크
	exGrid00.valid = "사원코드|required^보류구분|required^보류시작일|required^보류종료일|required";
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	var bToday = Base.date.addMonth(today, -1);
	
	div_search.cp_monthCal02.setData(bToday);
	
	// 콤보갯수변경
    div_search.exOrg_dept.SetComboCnt = fv_deptLevel;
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
	var nDeptCD = fn_ogranLastVal(); // 선택한 최종조직코드
	
	fsp_clear();
	fsp_addSearch("account:PayDeferManage_s", false);
	
	var nSDate		= div_search.cp_monthCal02.getData();
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var sawonCD	= comSys.transNullToEmpty(div_search.edt_SawonCd.value); //사원코드
	var nBoryu = comSys.transNullToEmpty(div_search.cbo_deferGbn.value); //보류여부
	
	ds_input.setColumn(0, "점포코드",sCd_Dept);	
 	ds_input.setColumn(0, "기준년월",nSDate);
	ds_input.setColumn(0, "사원코드", sawonCD);
	ds_input.setColumn(0, "보류구분", nBoryu);
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""					// args
		, "fn_afterSearch"
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010","I"); 
		return;
	}
    
	// 밸리데이션 체크
	if(!comValid.isValid(exGrid00)) return;

    // 저장하시겠습니까 질의
	if(comSys.showMsg("C0001","Q")) {	
		fsp_clear();
		fsp_addSave(
			"account:PayDeferManage_i"		// insert
			, "account:PayDeferManage_i"	// update
			, "account:PayDeferManage_d"	// delete
			, ""							// flag column 명
			, ""							// key sql id
			, 0								// key 증가 값
			, "" 
			, 0 
			, "N"							// 실행타입 //프로시저는 N:normal
		);
		
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_list:U" 			// inDs
			, ""							// outDs
			, ""	// args 
			, "fn_afterSave"
			, false
		);
	}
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
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > -1) {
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
function fn_ogranLastVal(){
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      sDeptCd = gv_DeptCode;  /// 회사전체..
   }
   return sDeptCd;
}


/**
* 사원찾기 / 초기화
*/
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		if(!Base.isEmpty(rtn)) {
			div_search.edt_SawonCd.value = rtn[0];
			div_search.edt_SawonNm.value = rtn[1];
		} else {
			div_search.edt_SawonCd.value = "";
			div_search.edt_SawonNm.value = "";
		}  
		
    } else if(nActType == "G") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
		
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(nRow, "사원코드", rtn[0]);
			nDataset.setColumn(nRow, "사원명"	, rtn[1]);
			nDataset.setColumn(nRow, "사업단명", rtn[46]);
			nDataset.setColumn(nRow, "본부명"	, rtn[6]); 
			nDataset.setColumn(nRow, "지점명"	, rtn[10]); 
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 사원 찾기
function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}

// 행추가
function btn_add_onclick(obj:Button,  e:ClickEventInfo) {
	var nRow = ds_list.addRow();
	
	ds_list.setColumn(nRow, "보류구분",		"");
	ds_list.setColumn(nRow, "보류시작일",	Base.date.getDate());
	ds_list.setColumn(nRow, "보류종료일",	"99991231");
	ds_list.setColumn(nRow, "보류여부",		"T");
}

// 행삭제
function btn_del_onclick(obj:Button,  e:ClickEventInfo) {
	ds_list.deleteRow(ds_list.rowposition);
}

/**
 * 그리드내 사번찾기 버튼클릭시 
 */
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo){
	var tooltip		= obj.getCellProperty("body",e.col,"tooltiptext");
	
	if (Base.isEmpty(tooltip)){
		return;
	}
	
	if (tooltip == "사원찾기") {
		fn_schSawon("G", ds_list, "", "");
	}
}

function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) 
		sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip    = obj.tooltiptext;
	
	if (ckeycode == 13) {
		gfn_getListPopEmp({
			jumpoCode:sCd_Dept // 점포코드
			,empName:e.fromreferenceobject.text // 사원명(선택입력)
			,empCode:"" // 사원코드(선택입력)
			,posObj:obj // 팝업이 출력될 기준 위치를 설정할 컴퍼넌트
			,formObj:this // 팝업이 생성될 Form
			// ,width: 300 // 팝업크기 - 가로(선택입력)
			// ,height: 200 // 팝업크기 - 세로(선택입력)
			,callbackFn:function(ds){ // 콜백함수, 파라미터로 사원정보 데이터셋 리턴
				if(comSys.transNullToEmpty(ds.getColumn(0,"사원코드")) != ""){
					div_search.edt_SawonCd.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
					div_search.edt_SawonNm.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
				}
				return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
			}
		});
	}
}
