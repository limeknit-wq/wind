/********************************************************************************
 * Name			: RiskDeposResrvDeb.xfdl
 * Title		: 위험예치준비금 대차
 * Desc			: 
 * 작성자		: 김민정
 * 작성일		: 2021.06.21
 * 변경사항	:  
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
	
}  
	
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
*조회
**/
function fn_search()
{	
	var DeposRnd = comSys.transNullToEmpty(div_search.edt_DeposRnd.value);
	if(toNumber(DeposRnd,0) < 1)
	{
		alert("회차를 입력해주세요.");
		return;
	} 
	
	var monthCal00 = comSys.transNullToEmpty(div_search.cp_monthCal00.value);
	var empCd = comSys.transNullToEmpty(div_search.edt_empCd.value);
	var yymm = div_search.cp_monthCal00.getData();
	
	ds_input.clearData(); //데이터 셋 초기화
	var nRow = ds_input.addRow(); //행추가
	ds_input.setColumn(nRow,"예치시작월",yymm); //지정 칼럼 값 변경
	ds_input.setColumn(nRow,"사원코드",empCd);
	ds_input.setColumn(nRow,"예치회차",DeposRnd);
	
	fsp_clear();
	fsp_addSearch("77.mega_test/sample:RiskDeposResrvDeb_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs   fsp inputDataset = xp inputdataset
		,"ds_list=ds_output"	// outDs xp outputDataset = fsp outputDataset
		,""		// args 
		,"fn_afterSearch" //callback 함수
		,false 	// isErrorNotCall Default : false (콜백함수 실행안함 여부)
// 		,false 	// isNotShow Default : false (Waiting Dialog 표시안함 여부)
// 		,false 	// isSync Default : false (동기식 처리여부)
// 		,"" 	// TrId 서비스 요청 아이디
		);

}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
* 조회 콜백
**/

function fn_afterSearch(ErrorCode, ErrorMsg, TrId) {

	if(ErrorCode <> 0) {
		comSys.showMsg("E0002", "E", ["조회"]);
		return;
	}
	
}

/**
* 저장  콜백
**/

function fn_afterSave(ErrorCode, ErrorMsg, TrId) {

	if(ErrorCode <> 0) {
		comSys.showMsg("E0002", "E", ["저장"]); //저장 오류
		return;
	}
	
	comSys.showMsg("I0004", "I"); //저장을 완료했습니다.
	fn_search();
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/


/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

/**
* 사원 찾기
**/
function div_search_btn_fndEmp_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl","sawonList_p01", oArgs);
 //팝업 호출
    
    if(Base.isEmpty(rtn)) return;
    
	div_search.edt_empCd.value = rtn[0]; //사원코드
	div_search.edt_empNm.value = rtn[1]; //사원명
}

/**
* 사원 찾기 초기화
**/
function div_search_btn_empInit_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_empCd.value = ""; //사원코드
	div_search.edt_empNm.value = ""; //사원명
}