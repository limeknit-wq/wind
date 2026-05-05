// /********************************************************************************
//  * Name			: NonOperator.xfdl
//  * Title			: 비가동자
//  * Desc			: 비가동자 
//  * 작성자		: 박지영
//  * 작성일		: 2020.01.29
//  * 변경사항	:  
//  *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드
var fv_oac = gv_orgAuthCode;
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
			 {code:"RM200", dsName:"ds_RM200", 	selecttype:"A", targetObj:div_search.cbo_YN01}	// 진행상태
			 
			 ,{code:"RM200", dsName:"ds_RM200_1",targetObj:exGrid00, bindcolumn:"진행상태" ,edit:false}
			 ,{code:"RM200", dsName:"ds_RM200_2",targetObj:exGrid01, bindcolumn:"진행상태" ,edit:false}
			 
			 ,{code:"HU288", dsName:"ds_HU288_1",selecttype:"A", targetObj:div_search.cbo_YN02}
			 ,{code:"HU288", dsName:"ds_HU288_2",selecttype:"A", targetObj:div_search.cbo_YN04} //6개월비가동결정
			 ,{code:"HU288", dsName:"ds_HU288_3",targetObj:exGrid00, bindcolumn:"비가동_3개월결정" ,edit:false}
			 ,{code:"HU288", dsName:"ds_HU288_4",targetObj:exGrid00, bindcolumn:"비가동_6개월결정" ,edit:false}
			 ,{code:"HU288", dsName:"ds_HU288_3",targetObj:exGrid01, bindcolumn:"비가동_3개월결정" ,edit:false}
			 ,{code:"HU288", dsName:"ds_HU288_4",targetObj:exGrid01, bindcolumn:"비가동_6개월결정" ,edit:false}
			 
		];
		
	
	// 공통코드 가져오기
	gfn_comCode(param);
	
	ds_RM200.insertRow(0);
	ds_RM200.setColumn(0,"NM_CODE",'- 본사승인제외 -');
	ds_RM200.setColumn(0,"CD_CODE",'99');
	div_search.cbo_YN01.index = 0;
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	var bToday = Base.date.addMonth(today, -2);
	
	
	//최종추출년월
	fn_genDate();
	
	if (gv_orgAuthCode == "04"){ //지점
		ds_RM200_1.filter("CD_CODE == '01' || CD_CODE == '02'"); //지점처리, 사업단처리
 	} else if (gv_orgAuthCode == "01"){ //사업단
		ds_RM200_1.filter("CD_CODE == '02' || CD_CODE == '03'"); //사업단처리, 본사검토
 	} 	
	
}  

 /**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	var nRow = ds_HU288_1.addRow();
	ds_HU288_1.setColumn(nRow,"CD_CODE",'NONE');
	ds_HU288_1.setColumn(nRow,"NM_CODE",'미제출');
	var nRow2 = ds_HU288_2.addRow();
	ds_HU288_2.setColumn(nRow,"CD_CODE",'NONE');
	ds_HU288_2.setColumn(nRow,"NM_CODE",'미제출');
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
/**
 * 조회
 */
function fn_search()
{	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var sDateStand = div_search.cp_monthCal02.getData(); //기준일
	var state = comSys.transNullToEmpty(div_search.cbo_YN01.value); //진행상태
	var sawonCD = comSys.transNullToEmpty(div_search.edt_SawonCd.value); //관련임직원
	var sInsaResOK = comSys.transNullToEmpty(div_search.cbo_YN00.value); //인사유의자 선정여부
	var sHeacho = comSys.transNullToEmpty(div_search.cbo_YN06.value); //해촉의견 (6개월)
	var sExplanatory = comSys.transNullToEmpty(div_search.cbo_YN03.value); //사유등록(3개월)
	var s3Con = comSys.transNullToEmpty(div_search.cbo_YN02.value); //비가동결정 (3개월)
	var s6Con = comSys.transNullToEmpty(div_search.cbo_YN04.value); //비가동결정 (6개월)
 
	
	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "기준년월", sDateStand);
	ds_input.setColumn(0, "진행상태", state);
	ds_input.setColumn(0, "관련사원코드", sawonCD);
	ds_input.setColumn(0, "인사유의자여부", sInsaResOK);
	ds_input.setColumn(0, "비가동_6개월의견", sHeacho);
	ds_input.setColumn(0, "비가동_3개월결정", s3Con);
	ds_input.setColumn(0, "비가동_6개월결정", s6Con);
	ds_input.setColumn(0, "사유등록", sExplanatory);
		
	fsp_clear();

	fsp_addSearch("risk:NonOperator_s", false); 
	
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""  // args 
		,"fn_afterSearch"
		,true
		);
}


/**
 * 저장 호출
 */
function fn_save() {

	
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)){
        comSys.showMsg("I0010","I");
        return;
    }
    
	// 저장 확인 메세지
	if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			""	 // insert
			, "risk:NonOperator_u" // update
			, "" // delete 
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
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}
}
function fn_save_approval(gbn) {
	
    //trace(gbn)
	// 저장 확인 메세지
	fsp_clear();
	fsp_addSave(
		"risk:NonOperator_a"	 // insert
		, "risk:NonOperator_a" // update
		, "" // delete 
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
		,"ds_input=ds_list_copy:A"	// inDs
		,""	// outDs
		,"승인구분="+gbn	// args 
		,"fn_afterSave2"
		,false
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
 * 출력
 */

function fn_print()
{
	this. print(false);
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
function fn_afterGenDate(ErrorCode,ErrorMsg)
{
	var lastMonth = ds_genDate.getColumn(0,"최종추출년월");
	
	if(!Base.isEmpty(lastMonth)){
		div_search.cp_monthCal02.setData(lastMonth);
	}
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

//종신다건 추출 콜백
function fn_afterSearch2(ErrorCode, ErrorMsg) 
{
   if(ErrorCode <> 0 ){
        comSys.showMsg("E0002","E",["생성"]); 
   } else {
		comSys.showMsg("비가동자가 추출되었습니다.", "A");
		fn_genDate();
        fn_search();  
   } 
}

function fn_afterSave2(ErrorCode, ErrorMsg) 
{
	
    ds_list_copy.clearData();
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
			nDataset.setColumn(0, nSawonCD, rtn[0]);
			nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}


//최종생성년월 가져오기
function fn_genDate(){
	fsp_clear();
	fsp_addSearch("risk:NonOperator_list_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_genDate=ds_output"	// outDs
		, "" //arg
		, "fn_afterGenDate"
		, true
	);
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

// 사원 찾기
function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "관련사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "관련사원코드", "사원명");
}

 /**
 * 사번찾기 팝업띄우기 
 */
function fnc_grd_btn_click(){
	ds_info.setColumn(0,"사원코드","");
	ds_info.setColumn(0,"사원명","");
	fn_sawonSearch(ds_info);
}

//추출버튼
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var scheduledDate = div_search.cp_monthCal02.getData(); //기준년월
	var YY = scheduledDate.substring(0,4);
	var MM = scheduledDate.substring(4,6);
	
	if(comSys.showMsg("기준년월 : "+YY+"년 "+MM+"월로 비가동자를 추출하시겠습니까?"
						 +"\n\n※주의 : 확인 선택 시 "+YY+"년 "+MM+"월을 기준으로 데이터 삭제 후 재생성됩니다.", "Q")){
		var sDate = div_search.cp_monthCal02.getData();
		ds_input.clearData();
		var nRow = ds_input.addRow();
		
		ds_input.setColumn(nRow, "기준년월", sDate);
	  
		fsp_clear();
		fsp_addSearch("risk:NonOperator_m", false); 
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"    // inDs
			,"ds_list=ds_output"	// outDs
			,""	// args 
			,"fn_afterSearch2"
			,true
		); 		 
	}
}

/**
* 최종생성년월
**/ 
function ds_genDate_onvaluechanged(obj:Dataset,  e:DSColChangeEventInfo)
{	
	var YYMM = ds_genDate.getColumn(0,"최종추출년월");
	if(!Base.isEmpty(YYMM)){
		var YY = YYMM.substring(0,4);
		var MM = YYMM.substring(4,6);
		
		div_search.sta_FP03.text = "최종추출년월 : "+YY+"년 "+MM+"월";
	}
}

function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	if (ds_list.rowcount == 0){
        comSys.showMsg("조회된 데이터가 없습니다.","E",["오류"]);
        return false;
    }
    
    var choice_count = 0;
    for(var i = 0; i < ds_list.getRowCount(); i++){
		if(ds_list.getColumn(i,"CHK") == "1"){	
			choice_count++;
		}
    }
    if(choice_count == 0){
		comSys.showMsg("처리상태를 반영할 데이터를 선택하십시오.","E",["오류"]);
		return false;
    }
      
      
	if(obj.name == 'btn_02')	//사업단 승인
	{
		for(var i=0; i<ds_list.getRowCount(); i++) {
			if(ds_list.getColumn(i,"CHK") == "1"){
				if(ds_list.getColumn(i, "진행상태") != '02'){ //02 = 사업단처리
					comSys.showMsg("진행상태가 사업단 처리가 아닙니다.","E",["오류"]);
					return false;
				}
			}
		}
		var ApprGbn = '01' // 승인구분 : 사업단
		
	} else {	//본사승인
	
		for(var i=0; i<ds_list.getRowCount(); i++) {
			if(ds_list.getColumn(i,"CHK") == "1"){
				if(ds_list.getColumn(i, "진행상태") != '03'){ //03 = 본사검토
					comSys.showMsg("진행상태가 본사검토가 아닙니다.","E",["오류"]);
					return false;
				}
			}
		}
		
		var ApprGbn = '02' // 승인구분 : 본사
	}

	for(var i=0; i<ds_list.getRowCount(); i++) {
		if(ds_list.getColumn(i,"CHK") == "1"){
			var cRow = ds_list_copy.addRow();
			ds_list_copy.copyRow(cRow, ds_list,i);
		}
	}
    
	if(comSys.showMsg(choice_count+"건을 승인하시겠습니까?","Q")){
		fn_save_approval(ApprGbn);
	}
}


function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{	
// 	var nRow = ds_list.rowposition;
// 	if(e.columnid == '비가동_3개월사유' || e.columnid == '비가동_6개월의견'){
// 		ds_list.setColumn(nRow, "진행상태", '02');
//     }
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

function exGrid00_ondropdown(obj:Grid, e:GridEditEventInfo)
{
	if(e.col == 1){ //진행상태 col
		if (gv_orgAuthCode == "01"){ //사업단
			ds_RM200_1.filter("CD_CODE == '01'  || CD_CODE == '02'"); //사업단처리, 본사검토
		}
	}
	
}

function exGrid00_oncloseup(obj:Grid, e:GridEditEventInfo)
{
	if(e.col == 1){ //진행상태 col
		if (gv_orgAuthCode == "01"){ //사업단
			ds_RM200_1.filter(""); //사업단처리, 본사검토
		}
	}
}