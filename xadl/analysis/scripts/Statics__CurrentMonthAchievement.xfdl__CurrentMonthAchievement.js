/********************************************************************************
 * Name			: ContractContinueRatePer.xfdl
 * Title		: 지점단위별 유지율(본사용)
 * Desc			: 지점단위별 유지율(본사용)
 * 작성자		: JM,Oh
 * 작성일		: 2016.07.13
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

// 날짜 변수 설정
var today, bToday, aToday, firstDate;
var bFirstDate, bLastDate;

// Target
var fv_fspName = "";
var fv_targetDs, fv_targetDsTxt, fv_targetCntTxt, fv_targetGrd;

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
		{code:"IS01",	dsName:"ds_insure1", selecttype:"", targetObj:""} // 보험사(생보용)
		, {code:"IS01",	dsName:"ds_insure2", selecttype:"", targetObj:""} // 보험사(손보용)
	];
	
	// 공통코드 가져오기
	gfn_comCode(param);
	
	// 보험사정렬
	ds_insure1.updateSortGroup("S:+NO_SORT");
	ds_insure2.updateSortGroup("S:+NO_SORT");
	
	ds_insure1.filter("STR_RELATION2 == 'L'");
	ds_insure2.filter("STR_RELATION2 == 'N'");

	// 동적으로 조직콤보 갯수가 변경될때
// 	div_search.exOrg_dept.SetComboCnt = fv_deptLevel;	// 콤보갯수변경
// 	div_search.exOrg_dept.SetDeptCode = fv_deptCode;	// 소속상위코드
// 	div_search.exOrg_dept.exFn_compoClear();			// 조직콤포넌트 초기화
// 	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	fv_fspName = "ContractContinueRatePer";
	
	fv_targetDs = ds_list;
	fv_targetDsTxt = "ds_list";
	//fv_targetCntTxt = sta_gridListCnt1;
	fv_targetGrd = grd_list;
	
	// 기준년월(달력) 날짜 지정
	//div_search.cp_monthCal.setData(bToday);
	
// 	div_search.cbo_payNum.index = 0;
// 	div_search.rdo_priceGbn.index = 0;
// 	div_search.rdo_payGbn.index = 0;
// 	div_search.rdo_caseGbn.index = 0;
// 	
	// 동적으로 체크박스 생성
// 	fn_setChkBox("L");
// 	fn_setChkBox("N");
    
	// 리스트 화면에서 받아온 아규먼트 정보
	try {
		fv_sCdDept = pv_sCdDept; // 조직변경시..상위조직코드
	} catch(ex) {}
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
}
