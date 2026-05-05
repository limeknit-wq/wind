/********************************************************************************
 * Name			: JoinWorkSearch.xfdl
 * Title		: JointWork 조회
 * Desc			: JointWork 조회
 * 작성자		: Y.H.Y
 * 작성일		: 2019.04.01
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
  
  //조회년월
  var scheduledDate = '';
  
  //선택한 점포코드
  var sCd_Dept = '';
  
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
	
	
	//상세 grid 최근 4개월 년도월 날짜데이터 설정
	fn_setMonth();
  
	//fn_search();
	
	exGrid00.position.height = 726;
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
     //fn_search();
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 사용자정보 조회
 */ 
function fn_search()
{ 
    //조회전 grid DS 비우기
    ds_list.deleteAll();
    ds_detail.deleteAll();
    
    fn_setMonth();
    
	sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.

	scheduledDate = div_search.cp_monthCal01.getData(); //기준년월
	var firstDate = Base.date.getFirstDate(scheduledDate).toString();	
	
	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "조회년월첫일", firstDate);
	

	//메인 조회
	ds_list.deleteAll();
    fsp_clear();
		fsp_addSearch("10.metlife/insaorg:JointWorkSearch_01_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_list=ds_output"	// outDs
			,""						// args 
			,"fn_afterSearch"//
			,true
// 			,""
// 			,""
// 			,"JointWorkSearch_01_s"
		);

	
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {


if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid01, "","Sheet1",false);   
   }

}

/**
 * 엑셀(전체) 다운로드 호출
 */
function fn_excelALL() {
	if(ds_list.getRowCount() == 0){
		comSys.showMsg(" 조회 후 엑셀(전체) 다운로드 사용이 가능합니다.", "E");
		return;
	}
	
	

if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
	var deptCode = sCd_Dept; //전체
	var searchDate = div_search.cp_monthCal01.getData();//조회년월
	var mentorCode = "";
	
	//상세 조회

    fsp_clear();
	fsp_addSearch("10.metlife/insaorg:JointWorkSearch_02_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_detail_Excel=ds_output"	// outDs
		,"점포코드="+deptCode+" 조회년월="+searchDate+" 멘토사번="+mentorCode	// args 
		,"fn_afterDetailSearchExcel"//
		,true
		,""
		,""
		,"JointWorkSearch_02_s"
	);


       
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
	 ds_list.rowposition = -1;
}

/**
 * 상세조회 콜백
 */
function fn_afterDetailSearch(ErrorCode, ErrorMsg) 
{
	 sta_gridDetailListCnt.text = comSys.getGridRowCntText(ds_detail);
}  

/**
 * 엑셀(전체) 조회 콜백
 */
function fn_afterDetailSearchExcel(ErrorCode, ErrorMsg) 
{
	comSys.exportExcel2(exGrid02, "","Sheet1",false);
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

function fn_save(obj:Button,  e:ClickEventInfo)
{

}

/**
 * 저장 콜백  
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
 
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
    }

}


// //상세 조회
// function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
// {
// 	ds_detail_input.setColumn(0,"점포코드",ds_list.getColumn(ds_list.rowposition, "지점"));
// 	ds_detail_input.setColumn(0,"조회년월",scheduledDate);
// 	ds_detail_input.setColumn(0,"멘토사번",ds_list.getColumn(ds_list.rowposition, "멘토사번"));
// 	
// 	//상세 조회
// 
//     fsp_clear();
// 		fsp_addSearch("10.metlife/insaorg:JointWorkSearch_02_s", false);
// 		// connect the server 
// 		fsp_callService(
// 			""
// 			,""
// 			,"ds_input=ds_detail_input"	// inDs
// 			,"ds_detail=ds_output"	// outDs
// 			,""						// args 
// 			,"fn_afterDetailSearch"//
// 			,true
// 			,""
// 			,""
// 			,"JointWorkSearch_02_s"
// 		);
// }

//상세 GRID 셀클릭시 상세팝업 조회
function exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	if((obj.getCellPos() >= 4 && obj.getCellPos() <= 23) && obj.getCellPos() != 8 && obj.getCellPos() != 13 && obj.getCellPos() != 18 && obj.getCellPos() != 23) {
		
		var menteeCode 	= ds_detail.getColumn(ds_detail.rowposition, "멘티사원코드");
		var jwGbn;
		var searchDateYYYYMM;
		var jijumName	= ds_detail.getColumn(ds_detail.rowposition, "지점명");
		
		//상세grid head의 기준년월 4개월 텍스트 가져오기
		var searchDateYYYYMM1 = exGrid01.getCellText(-1,4).replace("-","");
		var searchDateYYYYMM2 = exGrid01.getCellText(-1,5).replace("-","");
		var searchDateYYYYMM3 = exGrid01.getCellText(-1,6).replace("-","");
		var searchDateYYYYMM4 = exGrid01.getCellText(-1,7).replace("-","");
		
		if(obj.getCellPos() == 4){					//기준년월 jw1
			searchDateYYYYMM = searchDateYYYYMM1;
			jwGbn = "01";
		}else if(obj.getCellPos() == 5){			//기준년월 jw2
			searchDateYYYYMM = searchDateYYYYMM1;
			jwGbn = "02";
		}else if(obj.getCellPos() == 6){			//기준년월 RP
			searchDateYYYYMM = searchDateYYYYMM1;
			jwGbn = "03";
		}else if(obj.getCellPos() == 7){			//기준년월 SP
			searchDateYYYYMM = searchDateYYYYMM1;
			jwGbn = "04";
		}else if(obj.getCellPos() == 9){			//기준년월 1개월전 jw1
			searchDateYYYYMM = searchDateYYYYMM2;
			jwGbn = "01";
		}else if(obj.getCellPos() == 10){			//기준년월 1개월전 jw2
			searchDateYYYYMM = searchDateYYYYMM2;
			jwGbn = "02";
		}else if(obj.getCellPos() == 11){			//기준년월 1개월전 RP
			searchDateYYYYMM = searchDateYYYYMM2;
			jwGbn = "03";
		}else if(obj.getCellPos() == 12){			//기준년월 1개월전 SP
			searchDateYYYYMM = searchDateYYYYMM2;
			jwGbn = "04";
		}else if(obj.getCellPos() == 14){			//기준년월 2개월전 jw1
			searchDateYYYYMM = searchDateYYYYMM3;
			jwGbn = "01";
		}else if(obj.getCellPos() == 15){			//기준년월 2개월전 jw2
			searchDateYYYYMM = searchDateYYYYMM3;
			jwGbn = "02";
		}else if(obj.getCellPos() == 16){			//기준년월 2개월전 RP
			searchDateYYYYMM = searchDateYYYYMM3;
			jwGbn = "03";
		}else if(obj.getCellPos() == 17){			//기준년월 2개월전 SP
			searchDateYYYYMM = searchDateYYYYMM3;
			jwGbn = "04";
		}else if(obj.getCellPos() == 19){			//기준년월 3개월전 jw1
			searchDateYYYYMM = searchDateYYYYMM4;
			jwGbn = "01";
		}else if(obj.getCellPos() == 20){			//기준년월 3개월전 jw2
			searchDateYYYYMM = searchDateYYYYMM4;
			jwGbn = "02";
		}else if(obj.getCellPos() == 21){			//기준년월 3개월전 RP
			searchDateYYYYMM = searchDateYYYYMM4;
			jwGbn = "03";
		}else if(obj.getCellPos() == 22){			//기준년월 3개월전 SP
			searchDateYYYYMM = searchDateYYYYMM4;
			jwGbn = "04";
		}
		
		var oArgs = {
			pv_menteeCode			: menteeCode
			,pv_jwGbn				: jwGbn
			,pv_searchDateYYYYMM	: searchDateYYYYMM
			,pv_jijumName			: jijumName
		};
		
		var rtn = comSys.openPopup("Insaorg::JointWorkSearch_p01.xfdl", "JointWorkSearch_p01", oArgs);
	}else{
		return;
	}
	
	
	
}

/**
 * 검색 월을 통한 상세 GRID의 최근 4개월 월 설정
 */
function fn_setMonth() {
	var searchDate = div_search.cp_monthCal01.getData(); //기준년월
	var firstDate = Base.date.getFirstDate(searchDate).toString();	
	
	var today			= firstDate;													// 오늘날짜
	var bToday			= Base.date.addMonth(today, -1);								// 1개월 전
	var bToday2			= Base.date.addMonth(today, -2);								// 2개월 전
	var bToday3			= Base.date.addMonth(today, -3);								// 3개월 전
	
	var substr_todayYYYY 	= today.substring(0,4);
	var substr_todayMM 		= today.substring(4,6);
	var substr_bTodayYYYY 	= bToday.substring(0,4);
	var substr_bTodayMM 	= bToday.substring(4,6);
	var substr_bToday2YYYY 	= bToday2.substring(0,4);
	var substr_bToday2MM 	= bToday2.substring(4,6);
	var substr_bToday3YYYY 	= bToday3.substring(0,4);
	var substr_bToday3MM 	= bToday3.substring(4,6);
	
	var result_today 	= substr_todayYYYY + '-' + substr_todayMM;
	var result_bToday 	= substr_bTodayYYYY + '-' + substr_bTodayMM;
	var result_bToday2 	= substr_bToday2YYYY + '-' + substr_bToday2MM;
	var result_bToday3 	= substr_bToday3YYYY + '-' + substr_bToday3MM;
	
	exGrid01.setCellProperty( "Head", 4, "text", result_today);
	exGrid01.setCellProperty( "Head", 5, "text", result_bToday);
	exGrid01.setCellProperty( "Head", 6, "text", result_bToday2);
	exGrid01.setCellProperty( "Head", 7, "text", result_bToday3);
	
	exGrid02.setCellProperty( "Head", 4, "text", result_today);
	exGrid02.setCellProperty( "Head", 5, "text", result_bToday);
	exGrid02.setCellProperty( "Head", 6, "text", result_bToday2);
	exGrid02.setCellProperty( "Head", 7, "text", result_bToday3);
}


function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	ds_detail_input.setColumn(0,"점포코드",ds_list.getColumn(ds_list.rowposition, "지점"));
	ds_detail_input.setColumn(0,"조회년월",scheduledDate);
	ds_detail_input.setColumn(0,"멘토사번",ds_list.getColumn(ds_list.rowposition, "멘토사번"));
	
	//상세 조회

    fsp_clear();
		fsp_addSearch("10.metlife/insaorg:JointWorkSearch_02_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_detail_input"	// inDs
			,"ds_detail=ds_output"	// outDs
			,""						// args 
			,"fn_afterDetailSearch"//
			,true
			,""
			,""
			,"JointWorkSearch_02_s"
		);
}
