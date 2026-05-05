/********************************************************************************
 * Name			: PersonnelChange.xfdl
 * Title		: 전출입신청관리
 * Desc			: 
 * 작성자		: 김진영
 * 작성일		: 2020-12-30
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
 var fv_deptLevel = 3;
 var fv_deptCode  = '0000000000'; // 회사전체..코드
 
//  //==== 행 추가 수정시 제어하기 위한 변수
//  var bMainUpdate = false; 
//  var bDetailUpdate = false;
//     
//  var gv_IsGridCheckAll = 0; // 그리드 전체 체크
 
 // 날짜 변수 설정
 var today, firstDate;
 var bToday, bFirstDate, bLastDate;
 var aToday;

 // 날짜 변수 셋팅
 today = Base.date.getDate();
 var thisMonthFirstDate = Base.date.getFirstDate(today);
 // 승인용변수
 var oStateValue;
 var nStateValue;
 //로그인정보
 var loginCD = gds_userInfo.getColumn(0,"NO_EMP");		//로그인사원코드
 var loginNM = gds_userInfo.getColumn(0,"NM_KORNAME"); //로그인사원명
 
 var FV_DOCU_ROOT = application.services["FSPService"].url; //첨부파일경로
var FV_EMP_ORG_LEVEL = application.gds_userInfo.getColumn(0,"조직권한코드");
 /*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	//Tab00.tabpage1.exGrid00.setRealColSize(26,0);//위임월 잠시 숨김
	
	//밸리데이션 설정
	Tab00.tabpage1.exGrid00.valid = "수금이관여부|required^사원명|required^신청일자|required^신청구분|required^변경구분|required^변경후_채널명|required^퇴직일자|required";
	
	//권한조회(직책)
	fn_jobPosition();

	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	div_search.cp_periodCal.setData([thisMonthFirstDate, today]);
	
	//공통코드 설정
	var param = [
	         {code:"HU129", dsName:"ds_HU129"	, selecttype:"A",targetObj:div_search.Div01.Combo02} //변경구분
	        ,{code:"HU255", dsName:"ds_HU130"	, selecttype:"A",targetObj:div_search.Combo01} //승인상태
	        ,{code:"HU129", dsName:"ds_HU129_2"	, targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"변경구분",edit:false}  
	        ,{code:"HU255", dsName:"ds_HU255_2"	, targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"진행상태",edit:false}
	        ,{code:"HU256", dsName:"ds_HU256"	, targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"이동구분",edit:false}
	        ,{code:"HU285", dsName:"ds_HU285"	, targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"수금이관여부",edit:false}
	        ,{code:"HU285", dsName:"ds_HU285_2"	, targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"수금이관여부",edit:false}
	        ,{code:"HU285", dsName:"ds_HU285_3"	, targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"수금이관여부",edit:false}
	        
	        //변경후
	        ,{code:"HU255", dsName:"ds_HU255_2"	, targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"진행상태",edit:false} 
	        ,{code:"HU255", dsName:"ds_HU255_3"	, targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"진행상태",edit:false}
	        
	        //엑셀
	        ,{code:"HU255", dsName:"ds_HU255_4"	, targetObj:Tab00.tabpage2.exGrid01,bindcolumn:"진행상태",edit:false} 
	        ,{code:"HU255", dsName:"ds_HU255_5"	, targetObj:Tab00.tabpage3.exGrid01,bindcolumn:"진행상태",edit:false}
	        ,{code:"HU285", dsName:"ds_HU285"	, targetObj:Tab00.tabpage1.exGrid01,bindcolumn:"수금이관여부",edit:false}
	        ,{code:"HU285", dsName:"ds_HU285_2"	, targetObj:Tab00.tabpage2.exGrid01,bindcolumn:"수금이관여부",edit:false}
	        ,{code:"HU285", dsName:"ds_HU285_3"	, targetObj:Tab00.tabpage3.exGrid01,bindcolumn:"수금이관여부",edit:false}
	        
	        //기타
			,{code:"HU259", dsName:"ds_HU259", targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"변경사유",edit:false} //변경사유
			,{code:"HU259", dsName:"ds_HU259_2", targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"변경사유",edit:false} //변경사유
			,{code:"HU259", dsName:"ds_HU259_3", targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"변경사유",edit:false} //변경사유
		];
		 
	//공통코드 가져오기
	gfn_comCode(param);	
	
	// 권한, 조직권한 가져오기.
	fnc_getComboData();
	// 상위권한자만 사원검색 허용
	if(parseInt(FV_EMP_ORG_LEVEL) < 99){
        div_search.btn_FPsc.enable = true;
        div_search.btn_reset.enable = true;
        div_search.edt_FPnm.enable = true;
        
	}else{
        div_search.btn_FPsc.enable = false;
        div_search.btn_reset.enable = false;
        div_search.edt_FPnm.enable = false;
	}	
	div_search.edt_FPnm.enable = true;

// 	//그리드 버튼 또는 기능 SetCellProperty 설정
// // 	fn_gridSetCellProperty("F"	, "Body" , 2, "edittype"	 ,	"",	"none"		,"combo");		//승인상태
// // 	fn_gridSetCellProperty("F"	, "Body" , 9, "displaytype",	"",	"normal"	,"button");		//사원팝업찾기
// // 	fn_gridSetCellProperty("F"	, "Body" , 9, "edittype"	 ,	"",	"none"		,"button");		//사원팝업찾기
// 	fn_gridSetCellProperty("F"	, "Body" ,17, "edittype"	 ,	"",	"none"		,"combo");		//변경구분
// 	fn_gridSetCellProperty("F"	, "Body" ,18, "edittype"	 ,	"",	"none"		,"combo");		//직책
// 	fn_gridSetCellProperty("F"	, "Body" ,30, "edittype"	 ,	"",	"none"		,"text");		//비고
// 	fn_gridSetCellProperty("F"	, "Body" ,22, "displaytype",	"",	"normal"	,"button");		//조직찾기
// 	fn_gridSetCellProperty("F"	, "Body" ,22, "edittype"	 ,	"",	"none"		,"button");		//조직찾기
// // 	fn_gridSetCellProperty("F"	, "Body" ,24, "displaytype",	"",	"normal"	,"button");		//멘토팝업찾기
// // 	fn_gridSetCellProperty("F"	, "Body" ,24, "edittype"	 ,	"",	"none"		,"button");		//멘토팝업찾기
// // 	fn_gridSetCellProperty("F"	, "Body" ,25, "displaytype",	"",	"normal"	,"date");		//위임월
// // 	fn_gridSetCellProperty("F"	, "Body" ,25, "edittype"	 ,	"",	"none"		,"date");		//위윔월
// // 	exGrid00.setCellProperty("body",25, "mask", "yyyy-MM");
// 	fn_gridSetCellProperty("F"	, "Body" ,28, "displaytype",	"",	"normal"	,"button");		//첨부
// 	fn_gridSetCellProperty("F"	, "Body" ,28, "edittype"	 ,	"",	"none"		,"button");		//첨부
// 	fn_gridSetCellProperty("T"	, "Body" ,28, "text"	 	 ,	"",	""			,"첨부");		//첨부
// 	fn_gridSetCellProperty("F"	, "Body" ,29, "displaytype",	"",	"normal"	,"button");		//삭제
// 	fn_gridSetCellProperty("F"	, "Body" ,29, "edittype"	 ,	"",	"none"		,"button");		//삭제
// 	fn_gridSetCellProperty("T"	, "Body" ,29, "text"	 	 ,	"",	""			,"삭제");		//삭제
// 	
// 	fn_gridSetCellProperty2();
	ds_HU255_2.filter("CD_CODE == '01' || CD_CODE == '02'");
	ds_HU255_3.filter("CD_CODE <> '02'");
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
 *  조회 
 */ 
function fn_search()
{ 
	
// 	Tab00.tabpage1.exGrid00.clear();
// 	Tab00.tabpage2.exGrid00.clear();
// 	Tab00.tabpage3.exGrid00.clear();
	

	if (Tab00.tabindex == 0){
		var ds = "ds_list";
		var moveGbn = 'P1'
	}
	if (Tab00.tabindex == 1){
		var ds = "ds_list2";
		var moveGbn = 'P2'
	}
	if (Tab00.tabindex == 2){
		var ds = "ds_list3";
		var moveGbn = 'P3'
	}

	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	
	if (sCd_Dept == "" && gv_orgAuthCode=="00") {
		sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	}// end of if
	
	//var	nRow			= ds_input.addRow();
	var nSDate			= div_search.cp_periodCal.getData()[0]; //신청기간시작
	var nEDate			= div_search.cp_periodCal.getData()[1]; //신청기간종료
	var approvalStatus 	= comSys.transNullToEmpty(div_search.Combo01.value); //승인상태
	var sawonCd			= comSys.transNullToEmpty(div_search.edt_FPcd.value); //사원코드
	var sawonNm			= comSys.transNullToEmpty(div_search.edt_FPnm.value); //사원명
	var appDate			= comSys.transNullToEmpty(div_search.Div00.Calendar00.value); // 적용일자
	var ssGbn			= comSys.transNullToEmpty(div_search.rdo_org.value); // 소속기준
	
	ds_input.clearData();
	var nRow = ds_input.addRow();
	
	ds_input.setColumn(nRow, "구분"	 , moveGbn);
	ds_input.setColumn(nRow, "점포코드"	 , sCd_Dept);
	ds_input.setColumn(nRow, "사원코드"	 , sawonCd);
	ds_input.setColumn(nRow, "진행상태"	 , approvalStatus);
	ds_input.setColumn(nRow, "조회시작일"	 , nSDate);
	ds_input.setColumn(nRow, "조회종료일"	 , nEDate);
	ds_input.setColumn(nRow, "소속기준"	 , ssGbn);
 	
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:PersonnelChange_s2", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,ds+"=ds_output"	// outDs
		,""
		,"fn_afterSearch"
		,true
	);
}

/**
 *  저장
 */
function fn_save() {

	if (Tab00.tabindex == 0){
		var ds = ds_list;
		var dsName= "ds_list";
		var grid = Tab00.tabpage1.exGrid00;
		var dGbn = '신청'
	}
	else if (Tab00.tabindex == 1){
		var ds = ds_list2;
		var dsName= "ds_list2";
		var grid = Tab00.tabpage2.exGrid00;
		var dGbn = '승인1'
	}
	else if (Tab00.tabindex == 2){
		var ds = ds_list3;
		var dsName = "ds_list3";
		var grid = Tab00.tabpage3.exGrid00;
		var dGbn = '승인2'
	}
	
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds)) {
		comSys.showMsg("I0010", "I");
        return;
    }//end of if
	
	// 밸리데이션 체크
	if(!comValid.isValid(grid)) return;

    // 저장하시겠습니까 질의
    if(comSys.showMsg("C0001", "Q")) {
		fsp_clear();
		fsp_addSave(
			"10.metlife/insaorg:PersonnelChange_iu"		// insert
			, "10.metlife/insaorg:PersonnelChange_iu"	// update
			, "10.metlife/insaorg:PersonnelChange_d"	// delete
			, ""							// flag column 명
			, ""							// key sql id
			, 0								// key 증가 값
			, "" 
			, 0 
			, "N"							// 실행타입
		);
		// 서버 호출
		
		fsp_callService(
			""
			, ""
			, "ds_input="+dsName+":U"			// inDs
			, ""							// outDs
			, "저장구분="+dGbn	// args
			, "fn_afterSave"
			, false
		);
	}//end of if : 저장하시겠습니까?
}

/**
* 조직조회 팝업
*/
function fnc_searchOrg() {
	
	if(comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "사원코드")) != ''){
		alert("사원추가후 전입소속 변경이 불가합니다. 행삭제 후 재등록해주세요.");
		return;
	}	
	//var positionGbn = comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition,"변경후_직책"));
	var oArgs = {pv_sCdDept:fv_sCdDept};  
	
	var rtn = comSys.openPopup("Insaorg::OrgList_p01.xfdl", "OrgList_p01", oArgs);

	if(!Base.isEmpty(rtn)) {
	
		if(rtn[0] == '0000000000'){
			alert("선택된 조직이 없습니다.");
			return;
		}
	//	ds_list.setColumn(ds_list.rowposition, "변경후_채널",	 rtn[2]);
		ds_list.setColumn(ds_list.rowposition, "변경후_채널명",	 rtn[12]);
	//	ds_list.setColumn(ds_list.rowposition, "변경후_본부",	 rtn[3]);
		ds_list.setColumn(ds_list.rowposition, "변경후_본부명",	 rtn[13]);
	//	ds_ list.setColumn(ds_list.rowposition, "변경후_지사",	 rtn[4]);
		ds_list.setColumn(ds_list.rowposition, "변경후_지점명",	 rtn[14]);
		ds_list.setColumn(ds_list.rowposition, "변경후_센터명",	 rtn[15]);
		ds_list.setColumn(ds_list.rowposition, "변경후_팀명",	 rtn[16]);
		ds_list.setColumn(ds_list.rowposition, "직상점포코드_이동",	 rtn[0]);
// 		if(ds_list.getColumn(ds_list.rowposition, "변경전_채널명") == rtn[12]){
// 			ds_list.setColumn(ds_list.rowposition, "이동구분", '01');
// 		} else {
// 			
// 			ds_list.setColumn(ds_list.rowposition, "이동구분", '02');
// 		}

	}
}

/**
* 권한조회(직책)
*/
function fn_jobPosition() {
  
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:jobPosition_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_jobPosition=ds_output"	// outDs
		,""
		,""
		,true
	);
}

// 권한, 조직권한 가져오기.
function fnc_getComboData(){

    fsp_clear();
	fsp_addSearch("insaorg:AuthChange_01_s", false); 
	fsp_addSearch("insaorg:AuthChange_02_s", false);  
	// connect the server 
	
	fsp_callService("",""
					,""	// inDs
					,"ds_syAuth=ds_output"	// 권한 콤보
					 +" ds_orgAuth=ds_output2" // 조직권한 콤보  
					,"구분=s1 구분2=s2"	// args  
					,"fn_afterGetComboData" //---- 콜백
					,true);
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) 
{
// 	// 로딩 커서 실행
// 	this.setWaitCursor(true, true);
// 	
	switch(Tab00.tabindex){
	case "0":
		var ds = ds_list;
		break;
	case "1":
		
		var ds = ds_list2;
		break;
	case "2":
		
		var ds = ds_list3;
		break;
	}
	sta_gridListCnt.text = comSys.getGridRowCntText(ds);
/*	ds_list.rowposition=-1;*/
// 	// 로딩 커서 종료
// 	this.setWaitCursor(false, true);
}

/**
 * 저장 콜백  
 */
function fn_afterSave(ErrorCode, ErrorMsg, trId)
{
	if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]); 
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

// 요청서류 파일 삭제 처리 콜백
function fn_callback_fileDel2(strSvcId, ErrorCode, ErrorMsg) {
	var nRow = ds_list.rowposition;

	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "E", [ErrorMsg]);
	} else {
		ds_list.setColumn(ds_list.rowposition, "첨부파일명",'');
		ds_list.setColumn(ds_list.rowposition, "첨부파일경로",'');
		fsp_clear();
		fsp_addSave(
			""		// insert
			, "10.metlife/insaorg:PersonnelChange_iu"	// update
			, ""	// delete
			, ""							// flag column 명
			, ""							// key sql id
			, 0								// key 증가 값
			, "" 
			, 0 
			, "N"							// 실행타입
		);
		// 서버 호출
		
		fsp_callService(
			""
			, ""
			, "ds_input=ds_list:U"			// inDs
			, ""							// outDs
			, "저장구분=FileDel"	// args
			, ""
			, false
		);
		comSys.showMsg("첨부파일이 삭제 되었습니다.", "I");
	}
}

/**
 * 조회 콜백
 */
function fn_afterGetComboData(ErrorCode, ErrorMsg) 
{
// 	ds_syAuth.filter("구분1 == 'T'");
// 	ds_syAuth.updateSortGroup("S:+구분1_순서");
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

/**
* 사원찾기 / 초기화
*/
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM, nChangeGbn) {
	var oArgs = {pv_sGbn:'퇴직'};  
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		if(!Base.isEmpty(rtn)) {
// 			nDataset.setColumn(0, nSawonCD, rtn[0]);
// 			nDataset.setColumn(0, nSawonNM, rtn[1]);
			div_search.edt_FPcd.value= rtn[0];
			div_search.edt_FPnm.value= rtn[1];
		}//end of if
		
    } else if(nActType == "G") {
    
		if(comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "직상점포코드_이동")) == ''){
			alert("전입할 소속을 먼저 선택하세요.");
			return;
		}	
		rtn = comSys.openPopup("Insaorg::PersonnelSawonList_p01.xfdl", "PersonnelSawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
		
		if (nChangeGbn == "변경전") {
			if(!Base.isEmpty(rtn)) {
				//nDataset.setColumn(nRow, "변경전_채널",			rtn[45]);
				nDataset.setColumn(nRow, "변경전_채널명",		rtn[42]);
			//	nDataset.setColumn(nRow, "변경전_본부",			rtn[5]);
				nDataset.setColumn(nRow, "변경전_본부명",		rtn[6]);
			//	nDataset.setColumn(nRow, "변경전_지사",			rtn[9]);
				nDataset.setColumn(nRow, "변경전_지사명",		rtn[10]);
				nDataset.setColumn(nRow, "직급",		rtn[30]);
				nDataset.setColumn(nRow, "사원코드",			rtn[0]);
				nDataset.setColumn(nRow, "사원명",				rtn[1]);
				nDataset.setColumn(nRow, "위촉일자",			rtn[26]);
				nDataset.setColumn(nRow, "재직구분",		rtn[22]);
				nDataset.setColumn(nRow, "직상점포코드_현재",		rtn[25]);
				nDataset.setColumn(nRow, "퇴직일자",		rtn[20]);
				nDataset.setColumn(nRow, "계약유무",		rtn[47]);
				
				var afterChaNm = ds_list.getColumn(ds_list.rowposition,"변경후_채널명");
				if (afterChaNm == rtn[42]){
					var afterNm = "동일";
				} else {
					var afterNm = "상이";
				}
				var sMonthT = rtn[45]; 
				var sDayT = rtn[46]; 
				//trace(sMonthT);
				if (sDayT > 180 || afterNm == "동일"){
					comSys.showMsg("퇴직 후 ["+sMonthT+"개월 / "+sDayT+"일]이 지난 사원으로\n\n"+
					"사업단승인 대상자입니다.\n\n"+
					"□ 변경 전후 사업단 : "+afterNm, "I");
					nDataset.setColumn(nRow, "이동구분", '01');
				} else if (sDayT <= 180 && afterNm == "상이") {
// 					comSys.showMsg("퇴직 후 ["+sMonthT+"개월 / "+sDayT+"일]이 지난 사원으로\n\n"+
// 					"본사승인 대상자입니다.\n\n"+
// 					"□ 변경 전후 사업단 : "+afterNm, "I");
					nDataset.setColumn(nRow, "이동구분", '02');
				}
			//	nDataset.setColumn(nRow, "점포및직책변경일자",	rtn[43]);

			}//end of if : rtn
		
			
		} else { //변경후
			
			if(!Base.isEmpty(rtn)) {
				nDataset.setColumn(nRow, "변경후_본부",		rtn[5]);
				nDataset.setColumn(nRow, "변경후_본부명",	rtn[6]);
				nDataset.setColumn(nRow, "변경후_지점",		rtn[9]);
				nDataset.setColumn(nRow, "변경후_지점명",	rtn[10]);
				nDataset.setColumn(nRow, "변경후_팀",		rtn[11]);
				nDataset.setColumn(nRow, "변경후_팀명",		rtn[12]);
				nDataset.setColumn(nRow, "직상점포코드_이동",	rtn[25]);
			}//end of if : rtn
			
		}// end of if : nChangeGbn
		
    } else {
// 		nDataset.setColumn(0, nSawonCD, "");
// 		nDataset.setColumn(0, nSawonNM, "");
		div_search.edt_FPcd.value= "";
		div_search.edt_FPnm.value= "";
    }// end of if ~ else : nActType
}

// 파일 사이즈 체크
function fn_getFileSize(nSize) {
    nSize = parseInt(nSize);  

    var sVal	= 0;
    var sType	= "";
    
    if(nSize > 0) {
		if(nSize > (1 * 1024 * 1024)) {
			sVal = Math.round((nSize / 1024) / 1024, 2);
			sType = "MB";
		} else {
			sVal = Math.round((nSize / 1024), 2);
			sType = "KB";
		}
    }
   
    return sVal + "|" + sType;
}

/**
 * 그리드 setCellProperty 설정
 * @uniqueness	{string} 특이사항
 * @strBand 	{string} 설정하고자 하는 셀의 영역입니다.'Head'/'Body'/'Summ'('Summary')를 지정합니다.
 * @nCellIdx	{number} 설정하고자 하는 셀의 인덱스입니다.
 * @strPropID	{string} 설정하고자 하는 셀의 속성명입니다.
 * @varValue	{string} 설정할 속성값입니다.
 * @type		{string} none OR normal
 * @component	{string} button,combo 등등....
 */
//
function fn_gridSetCellProperty(uniqueness,strBand,nCellIdx,strPropID,varValue,type,component){

// 	if (uniqueness == "F") {
// 		Tab00.tabpage1.exGrid00.setCellProperty( strBand
// 								  , nCellIdx
// 								  , strPropID
// 								  , "expr:"
// 								   +"(comSys.transNullToEmpty(승인자사번) != '' || getRowType(currow) != Dataset.ROWTYPE_INSERT) ? '"+type+"' : '"+component+"'");
// 	} else {
// 		Tab00.tabpage1.exGrid00.setCellProperty( strBand
// 								  , nCellIdx
// 								  , strPropID
// 								  , "expr:"
// 								   +"(comSys.transNullToEmpty(승인자사번) != '' || getRowType(currow) != Dataset.ROWTYPE_INSERT) ? '' : '"+component+"'");
// 	}
}	

//그리드 setCellProperty 설정 특이케이스
function fn_gridSetCellProperty2(){

// 	/******승인상태 버튼 시작******///(특이케이스라 따로 뺴놈)
// 	Tab00.tabpage1.exGrid00.setCellProperty( "Body"
// 							  , 31
// 							  , "edittype"
// 							  , "expr:"
// 							   +"(gv_orgAuthCode == '00') ?"
// 							   +"(("
// 							   +"(승인상태 == '02' && getRowType(currow) == Dataset.ROWTYPE_NORMAL)"
// 							   +"||"
// 							   +"(comSys.transNullToEmpty(승인자사번) != '')"
// 							   +"||"
// 							   +"(getRowType(currow) == Dataset.ROWTYPE_INSERT)) ? 'none' : 'combo') : 'none'");
// 	/******승인상태 버튼 시작******/
// 	
// 	/******사원찾기 버튼 시작******///(특이케이스라 따로 뺴놈)
// 	Tab00.tabpage1.exGrid00.setCellProperty( "Body"
// 							  , 9
// 							  , "displaytype"
// 							  , "expr:"
// 							   +"(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'button' : 'normal'");
// 							   
// 	Tab00.tabpage1.exGrid00.setCellProperty( "Body"
// 							  , 9
// 							  , "edittype"
// 							  , "expr:"
// 							   +"(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'button' : 'none'");
// 							   
// 	/******사원찾기 버튼 끝******///
// // 	
// // 	/******조직찾기 버튼 시작******///(특이케이스라 따로 뺴놈)
// // 	exGrid00.setCellProperty( "Body"
// // 							  , 25
// // 							  , "displaytype"
// // 							  , "expr:"
// // 							   +"(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'button' : 'normal'");
// // 							   
// // 	exGrid00.setCellProperty( "Body"
// // 							  , 25
// // 							  , "edittype"
// // 							  , "expr:"
// // 							   +"(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'button' : 'none'");
// // 							   
// // 	/******조직찾기 버튼 끝******///
// // 	
// 	/******멘토찾기 버튼 시작******///(특이케이스라 따로 뺴놈)
// 	Tab00.tabpage1.exGrid00.setCellProperty( "Body"
// 							  , 25
// 							  , "displaytype"
// 							  , "expr:"
// 							   +"(승인상태 != '02')"
// 							   +"&&"
// 							   +"(comSys.transNullToEmpty(변경후_팀) != '')"
// 							   +"&&"
// 							   +"(comSys.transNullToEmpty(변경후_팀명) != '일반')"
// 							   +"&&"
// 							   +"(comSys.transNullToEmpty(변경후_팀명) != '독립')"
// 							   +"||"
// 							   +"(getRowType(currow) == Dataset.ROWTYPE_INSERT) ? 'button' : 'normal'");
// 							  // +"(승인상태 != '02') && (comSys.transNullToEmpty(변경후_팀) == '') ? 'button' : 'normal'");
// 							   
// 	Tab00.tabpage1.exGrid00.setCellProperty( "Body"
// 							  , 25
// 							  , "edittype"
// 							  , "expr:"
// 							   +"(승인상태 != '02')"
// 							   +"&&"
// 							   +"(comSys.transNullToEmpty(변경후_팀) != '')"
// 							   +"&&"
// 							   +"(comSys.transNullToEmpty(변경후_팀명) != '일반')"
// 							   +"&&"
// 							   +"(comSys.transNullToEmpty(변경후_팀명) != '독립')"
// 							   +"||"
// 							   +"(getRowType(currow)  == Dataset.ROWTYPE_INSERT) ? 'button' : 'none'");
// 							   
// 	/******멘토찾기 버튼 끝******///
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
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	aFirstDate = Base.date.getFirstDate(aToday);								// 1개월 후 첫째날
	aLastDate = aToday.substring(0, 6) + Base.date.getLastDayOfMonth(aToday);	// 1개월 후의 마지막날

	// 기본값 셋팅
	var nRow = ds_list.addRow();
	ds_list.setColumn(nRow, "신청일자", today);
// 	ds_list.setColumn(nRow, "적용일자", aFirstDate);
	
// 	ds_list.setColumn(nRow, "신청자사번", loginCD);
// 	ds_list.setColumn(nRow, "신청자사번명", loginNM);
	ds_list.setColumn(nRow, "진행상태", "01"); //승인상태 "신청" 셋팅
	
}

//신청일자 변경되면 적용일자 위임월 셋팅
function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
// 	var RowType = ds_list.getRowType();
// 	trace(RowType)
		
	if (e.columnid == "신청일자") {
		// 날짜 변수 셋팅
		var Row = ds_list.rowposition;
		today = ds_list.getColumn(Row,"신청일자");										
		bToday = Base.date.addMonth(today, -1);										// 1개월 전
		aToday = Base.date.addMonth(today, 1);										// 1개월 후
		firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
		
		bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
		bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
		
		aFirstDate = Base.date.getFirstDate(aToday);								// 1개월 후 첫째날
		aLastDate = aToday.substring(0, 6) + Base.date.getLastDayOfMonth(aToday);	// 1개월 후의 마지막날
		
		//ds_list.setColumn(Row, "적용일자", aFirstDate);
	}// end of if
	
	
	if (e.columnid == "진행상태") { //승인 및 보류처리시..
		//oStateValue = e.oldvalue;
		nStateValue = e.newvalue;
		nStateGbn = obj.getColumn(obj.rowposition, "이동구분"); //  01 사업단 02 본사
		nApplyGbn = obj.getColumn(obj.rowposition, "신청구분"); //01 영업사원, 02 임직원..
		nSDate = obj.getColumn(obj.rowposition, "사업단승인일자"); //
		var sNewOrgCd = obj.getColumn(obj.rowposition, "직상점포코드_이동");
		
		//trace("nStateGbn : "+ nStateGbn + " nStateValue: " +  nStateValue);
		
		if(nStateValue == '02'){ // 사업단승인
			if(comSys.showMsg("사업단 승인을 하시겠습니까?", "Q")) {
				obj.setColumn(obj.rowposition, "사업단승인일자", today);
				obj.setColumn(obj.rowposition, "사업단승인사원명", gv_userName);
				obj.setColumn(obj.rowposition, "사업단승인사원코드", gv_userId);
				fn_state(sNewOrgCd,obj.name);
			} 
		} else if(nStateValue == '03'){
			
// 			if(Base.isEmpty(nSDate)){
// 				comSys.showMsg("사업단 승인이 필요합니다.", "E")
// 				return false;
// 			} 
			if(comSys.showMsg("본사 승인을 하시겠습니까?", "Q")) {
				obj.setColumn(obj.rowposition, "본사승인일자", today);
				obj.setColumn(obj.rowposition, "본사승인사원명", gv_userName);
				obj.setColumn(obj.rowposition, "본사승인사원코드", gv_userId);
				fn_state(sNewOrgCd,obj.name);
				
			}
		}
	}// end of if
}

//승인
function fn_state(sNewOrgCd,ds){
	fsp_clear();
	fsp_addSave(
		"10.metlife/insaorg:PersonnelChange_state_u"		// insert
		, "10.metlife/insaorg:PersonnelChange_state_u"	// update
		, ""	// delete
		, ""							// flag column 명
		, ""							// key sql id
		, 0								// key 증가 값
		, "" 
		, 0 
		, "N"							// 실행타입
	);
	// 서버 호출
	
	fsp_callService(
		""
		, ""
		, "ds_input2="+ds+":U"			// inDs
		, ""							// outDs
		, "직상점포코드="+sNewOrgCd	// args
		, "fn_afterSave"
		, false
	);
}

// 행삭제
function btn_02_onclick(obj:Button,  e:ClickEventInfo) {
	
	var approvalStatus = ds_list.getColumn(ds_list.rowposition,"진행상태");
	
	if(approvalStatus == "02" || approvalStatus == "03") {
		comSys.showMsg("승인 된 사원은 삭제불가능합니다.", "W");
		return;
	}// end of if
	
// 	var nFileNM = ds_list.getColumn(ds_list.rowposition, "요청서류명");
// 		
// 	if(!Base.isEmpty(nFileNM)) {
// 		if(comSys.showMsg("요청서류가 존재합니다. 삭제하시겠습니까?\n※ 삭제 후에는 복구가 불가능합니다.(삭제후 저장 필수!!!)", "Q")) {
// 			transaction("fileDel"
// 				, FV_DOCU_ROOT+"fileDelete.jsp?PATH=/MetLife/Insa/ChangeRole&FILE=" + nFileNM
// 				, ""
// 				, "out_ds=output"
// 				, "in_var2=2"
// 				, "fn_callback_fileDel2"
// 				, true
// 				, 0
// 				, false);
// 		} else {
// 			return;
// 		}
// 	}
	
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

// 그리드 사번찾기 버튼 클릭 시
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	
	
	var nRow 	 = ds_list.rowposition;
	var nRowtype = ds_list.getRowType(nRow);
	var sGetData = comSys.transNullToEmpty(ds_list.getColumn(nRow,"진행상태"));
//	var job 	 = comSys.transNullToEmpty(ds_list.getColumn(nRow,"변경후_직책"));
	var bonbuNM	 = comSys.transNullToEmpty(ds_list.getColumn(nRow,"변경후_본부명"));
	
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	if (Base.isEmpty(tooltip)){
		return;
	}
	
	if(tooltip == "사원찾기" && nRowtype == Dataset.ROWTYPE_INSERT ) {
		
		fn_schSawon("G", ds_list, "", "", "변경전");
	}
	if(tooltip == "지점찾기" && nRowtype == Dataset.ROWTYPE_INSERT ) {
// 		if (job == "") {
// 			comSys.showMsg("변경후 직책을 먼저 선택해주세요.", "I");
// 			return;
// 		}
		fnc_searchOrg(); // 조직찾기
	}
	
	if(tooltip == "파일첨부" /*&& nRowtype == Dataset.ROWTYPE_INSERT */) {
		var objFileList	= PdfFileDialog.open("File Upload", FileDialog.MULTILOAD, "%MYDOCUMENT%");
		var filePath	= "";
		var fileName	= "";
		
		// 파일 첨부를 취소한 경우
		if(Base.isEmpty(objFileList)) {
			return;
		}
		trace(objFileList.length);
		
		for(var i = 0; i < objFileList.length; i++) {
			filePath	= objFileList[i].fullpath;
			fileName	= objFileList[i].filename;
			
			// 파일 용량 체크를 위해 읽기
			var vObj	= new VirtualFile(filePath, VirtualFile.openRead | VirtualFile.openBinary);
			var objArr	= fn_getFileSize(vObj.getFileSize()).split("|");
			
			//trace(objArr[0] + " " + objArr[1]);
			
			if(objArr[1] == "MB" && parseFloat(objArr[0]) > 101) {
				comSys.showMsg("요청서류 파일은 10MB를 넘을 수 없습니다.", "I");
				return;
			} else {
				if(!Base.isEmpty(fileName)) {
					var vFile_up = new VirtualFile(filePath, VirtualFile.openBinary);
				
					try {
						if(vFile_up) {
							// 직책변경 관련
							var rtn = HttpObject01.upload(FV_DOCU_ROOT+"FILE/fileUpload.jsp?PATH=FILE/Insa/PersonnelChange&FILE=" + fileName, FileDialog.LOAD, vFile_up, true);
							comSys.showMsg("첨부파일을 올린 후 '저장'을 꼭 하시기 바랍니다.", "I")
						}
					} catch(ex) {
						trace("요청서류 파일 업로드 오류");
					}
				}
			}
			
			break;
		}
	}
	if(tooltip == "파일삭제" ) {
		var nFileNM = ds_list.getColumn(nRow, "첨부파일명");
		trace(nFileNM)
		if(!Base.isEmpty(nFileNM)) {
			if(comSys.showMsg("요청서류를 삭제하시겠습니까?\n삭제 후에는 복구가 불가능합니다.", "Q")) {
				transaction("fileDel"
					, FV_DOCU_ROOT+"FILE/fileDelete.jsp?PATH=FILE/Insa/PersonnelChange&FILE=" + nFileNM
					, ""
					, "out_ds=output"
					, "in_var2=2"
					, "fn_callback_fileDel2"
					, true
					, 0
					, false);
			}
		} else {
			comSys.showMsg("삭제할 파일이 없습니다.", "I");
		}
	}

	
	
	
}

// 첨부파일 파일 서버에 업로드 후 체크
function HttpObject01_onload(obj:HttpObject, e:HttpObjLoadEventInfo) {
	if(e.errorcode == 200) { // 업로드 완료
		var nRow = ds_list.rowposition;
		
		ds_list.setColumn(nRow,	"첨부파일명"	,	e.errormsg);
		ds_list.setColumn(nRow,	"첨부파일경로"	,	FV_DOCU_ROOT+"Insa/PersonnelChange/" + e.errormsg);
	} else {
		comSys.showMsg("첨부 파일 등록이 실패되었습니다.\n" + e.errormsg, "I");
	}
}

// 엑셀 다운로드 호출
function fn_excel() {

	if (Tab00.tabindex == 0){
		var ds = 'ds_list';
		var sGrid = Tab00.tabpage1.exGrid01;
	} else if (Tab00.tabindex == 1){
		var ds = 'ds_list2';
		var sGrid = Tab00.tabpage2.exGrid01;
	} else if (Tab00.tabindex == 2){
		var ds = 'ds_list3';
		var sGrid = Tab00.tabpage3.exGrid01; 
	} 
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(sGrid, "", "Sheet1", false);
	}// end of if
}

// 파일명 더블 클릭 시
function exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	switch(Tab00.tabindex){
	case "0":
		var ds = ds_list;
		break;
	case "1":
		
		var ds = ds_list2;
		break;
	case "2":
		
		var ds = ds_list3;
		break;
	}
	  
	var nRow = ds.rowposition;
	var nFileNM = comSys.transNullToEmpty(ds.getColumn(nRow, "첨부파일명"));
	
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	if (Base.isEmpty(tooltip)){
		return;
	}
	
	if(tooltip == "첨부파일확인" && nFileNM != "" ) {
		system.execBrowser(FV_DOCU_ROOT+"FILE/Insa/PersonnelChange/" + nFileNM);	
	}
}

function div_search_btn_reset00_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.Div00.Calendar00.value = "";
}

function div_search_Combo99_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	var today = Base.date.getDate();
	
	if (obj.value == "A") { //신청일자
		div_search.cp_periodCal.visible = true;
		div_search.Div00.visible = false;
		div_search.Div01.position2 = "absolute l:431 w:210 t:36 h:21";//변경구분
		div_search.cp_periodCal.position2 = "absolute l:111 w:321 t:36 h:21";//신청일자
	} else { //적용일자
		div_search.Div00.Calendar00.value = today;
		div_search.Div00.visible = true;
		div_search.cp_periodCal.visible = false;
		div_search.Div01.position2 = "absolute l:230 w:210 t:36 h:21"; //변경구분
		div_search.Div00.position2 = "absolute l:96 w:135 t:36 h:21"; // 적용일자
	}
}

function fn_differentMonth(date1,date2)
{
	var beforeDate =  date1;
	var joinDayDate = new Date(beforeDate.substring(0, 4), beforeDate.substring(4, 6)-1, beforeDate.substring(6, 8));
	var newDate =  date2;
	var joinDate2 = new Date( newDate.substring(0, 4),  newDate.substring(4, 6)-1,  newDate.substring(6, 8));


	var years = joinDate2.getFullYear() - joinDayDate.getFullYear();
	var months = joinDate2.getMonth() - joinDayDate.getMonth();
	var days = joinDate2.getDate() - joinDayDate.getDate();

	var differentMonth = years * 12 + months + (days >= 0 ? 0 : -1);

	return (differentMonth+1);
}

function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	if (e.postindex <> 0){
		btn_01.enable = false;
		btn_02.enable = false;
	} else {
		btn_01.enable = true;
		btn_02.enable = true;
	}
	
}
function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip		= obj.tooltiptext;
	
	if (ckeycode == 13) {
// 		trace("sCd_Dept =="+sCd_Dept);
// 		trace("e.fromreferenceobject.text == "+e.fromreferenceobject.text);
// 		trace("obj == "+obj.name);
// 		trace("this == "+this.name);
// 		trace("Tab00.tabindex == "+Tab00.tabindex);
// 		trace("tooltip == "+tooltip);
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
					div_search.edt_FPcd.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
					div_search.edt_FPnm.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
					fn_search();
				}
				return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
			}
		});
	}

}