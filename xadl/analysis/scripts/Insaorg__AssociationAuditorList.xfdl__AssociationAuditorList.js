/********************************************************************************
 * Name			: AssociationAuditorList.xfdl
 * Title		: 협회심사신청리스트
 * Desc			: 
 * 작성자		: 김정기
 * 작성일		: 2019.02.19
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
 var fv_deptLevel = 3;
 var fv_deptCode  = '0000000001'; // 회사전체..코드
 
 //==== 행 추가 수정시 제어하기 위한 변수
 var bMainUpdate = false; 
 var bDetailUpdate = false;
    
 var gv_IsGridCheckAll = 0; // 그리드 전체 체크
 
 // 날짜 변수 설정
 var today, firstDate;
 var bToday, bFirstDate, bLastDate;
 var aToday;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal.setData([thisMonthFirstDate, today]);

// 	//공통코드 설정
// 	var param = [
// 	         {code:"HU127", dsName:"ds_HU127",  selecttype:"A",targetObj:div_search.Combo00} //활동상태구분
//  	        ,{code:"HU122" ,dsName:"ds_HU122_2",  targetObj:exGrid00,bindcolumn:"승인상태",edit:"false"}  
// 		];
// 		 
// 	//공통코드 가져오기
// 	gfn_comCode(param);	
	
	// 밸리데이션 설정
	exGrid00.valid = "사원명|required^신청일자|required^활동상태구분|required";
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
 *  조회 
 */ 
function fn_search()
{ 
	exGrid00.clear();
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var standDate = div_search.cp_monthCal00.getData(); //기준년월
	var sAll = div_search.CheckBox00.value;
    var sGbn = div_search.Combo00.value;


	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "기준년월", standDate);
	ds_input.setColumn(0, "전체여부", sAll);
	ds_input.setColumn(0, "재직구분", sGbn);
  
	ds_list.enableevent=false;
	ds_list.clearData();
	ds_list.enableevent=true;
  
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:AssociationAuditorList_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""
		,"fn_afterSearch"
		,true
	);
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) 
{
	// 로딩 커서 실행
	this.setWaitCursor(true, true);
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	// 로딩 커서 종료
	this.setWaitCursor(false, true);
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
// 엑셀 다운로드 호출
function fn_excel() {
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(exGrid00, "", "Sheet1", false);
	}
}
