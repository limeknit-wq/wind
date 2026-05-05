/********************************************************************************
 * Name			: WCInsuranceS.xfdl
 * Title		: 산재보험 신청 관리 
 * Desc			: 산재보험 신청관리
 * 작성자		: 김진영
 * 작성일		: 2019 10 24
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
 var fv_deptLevel = 5;
 var fv_deptCode  = '0000000000'; // 회사전체..코드
 
 
 //==== 행 추가 수정시 제어하기 위한 변수
 var bMainUpdate = false; 
 var bDetailUpdate = false;
  
  // 조직변수 1~10개 생성...   
  var fv_deptCode01 = '';
  var fv_deptCode02 = '';
  var fv_deptCode03 = '';
  var fv_deptCode04 = '';
  var fv_deptCode05 = '';
  var fv_deptCode06 = '';
  var fv_deptCode07 = '';
  var fv_deptCode08 = '';
  var fv_deptCode09 = '';
  var fv_deptCode10 = '';
  // 로그인 사원정보 가져오기
var fv_CD_DEPT     = comSys.getUserInfo('지점');
var fv_NM_DEPT     = comSys.getUserInfo('지점명');
var fv_NO_EMP       = gv_userId;        // comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME   = gv_userName;        // comSys.getUserInfo("NM_KORNAME");
var fv_CD_AUTHORITY = comSys.getUserInfo("직책코드");
var fv_NM_JOBRES   = comSys.getUserInfo("직책");
var fv_OrgAuthCode  = comSys.getUserInfo('조직권한코드');
	// 날짜 변수 셋팅
	today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
  
  var fv_fileDownloadPath = '';
  var gv_IsGridCheckAll = 0; // 그리드 전체 체크
  var gv_DB = 'MegaNet';
  var FV_DOCU_ROOT = application.services["FSPService"].url; //첨부파일경로
  var sDocuNum = "" // 첨부파일변수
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
	         {code:"IS10", dsName:"ds_IS10",  selecttype:"A",targetObj:div_search.cbo_jobres}
	        ,{code:"HU258", dsName:"ds_HU258", selecttype:"A",targetObj:div_search.cbo_sgbn}
 			,{code:"HU272", dsName:"ds_HU272",targetObj:Combo00} 					//처리상태 일괄변경
 			,{code:"HU272", dsName:"ds_HU272_3",selecttype:"S",targetObj:div_search.cbo_sgbn00}	//처리상태 조회조건
 			//입직
 			,{code:"HU258", dsName:"ds_HU258_1",targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"신청구분", edit: false}
 			,{code:"HU258", dsName:"ds_HU258_1",targetObj:Tab00.tabpage1.exGrid01, bindcolumn:"신청구분", edit: false}
 			,{code:"HU272", dsName:"ds_HU272_1",targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"진행상태", edit: false} 
 			,{code:"HU272", dsName:"ds_HU272_2",targetObj:Tab00.tabpage1.exGrid01, bindcolumn:"진행상태", edit: false} 
 			
 			//이직
 			,{code:"HU258", dsName:"ds_HU258_2",targetObj:Tab00.tabpage2.exGrid00, bindcolumn:"신청구분", edit: false}
 			,{code:"HU258", dsName:"ds_HU258_2",targetObj:Tab00.tabpage2.exGrid01, bindcolumn:"신청구분", edit: false}
 			,{code:"HU272", dsName:"ds_HU272_2",targetObj:Tab00.tabpage2.exGrid00, bindcolumn:"진행상태", edit: false} 
 			
 			//관리자업로드
 			,{code:"HU257", dsName:"ds_HU257",targetObj:Tab00.tabpage3.exGrid00, bindcolumn:"신청구분", edit: false} //산재구분
 			
 			//적용제외
 			,{code:"HU272", dsName:"ds_HU272_4",targetObj:Tab00.tabpage4.exGrid00, bindcolumn:"진행상태", edit: false} 
 			,{code:"HU258", dsName:"ds_HU258_4",targetObj:Tab00.tabpage4.exGrid00, bindcolumn:"신청구분", edit: false}
 			,{code:"HU202", dsName:"ds_HU202",targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"재직구분", edit: false}
 			,{code:"HU202", dsName:"ds_HU202_2",targetObj:Tab00.tabpage2.exGrid00, bindcolumn:"재직구분", edit: false}

		];
		
	
		 
	//공통코드 가져오기
	gfn_comCode(param);
	
	Tab00.tabpage4.Calendar00.value = today;
	
	//gfn_comCode_STR_RELATION(param2);
	
	//동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드 	
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
	
	div_search.cp_periodCal_btn00.setData([thisMonthFirstDate, today]);
	
	//밸리데이션 설정
	Tab00.tabpage1.exGrid00.valid = "신청구분|required^사원코드|required^입직_이직일자|required";
	Tab00.tabpage2.exGrid00.valid = "신청구분|required^사원코드|required^입직_이직일자|required";
	
	// 상위권한자만 사원검색 허용
	if(parseInt(fv_OrgAuthCode) < 99){
		div_search.btn_schSawon.enable = true;
		div_search.btn_initSawon.enable = true;
		div_search.edt_sawon_nm.enable = true;
		
	} else {
		div_search.btn_schSawon.enable = false;
		div_search.btn_initSawon.enable = false;
		div_search.edt_sawon_nm.enable = false;
	}
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 사용자정보 조회
 */ 
function fn_search()
{ 
    
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var sDateGbn = div_search.Combo00.value;
	var sDate = div_search.cp_periodCal_btn00.getData()[0];
	var eDate = div_search.cp_periodCal_btn00.getData()[1];
// 	var sDate2 = div_search.cp_periodCal_btn01.getData()[0];
// 	var eDate2 = div_search.cp_periodCal_btn01.getData()[1];
	var sFP_CD = comSys.transNullToEmpty(div_search.edt_sawon_cd.value);
	var sGbn = div_search.cbo_sgbn.value;
	var sState = div_search.cbo_sgbn00.value;
	
	ds_input.clearData();
	var nRow = ds_input.addRow();
	
	if (Tab00.tabindex == 0){
		var ds = 'ds_list';
		var sGbn2 = '01';
	} else if (Tab00.tabindex == 1){
		var ds = 'ds_list2';
		var sGbn2 = '02';
	} else if (Tab00.tabindex == 2){
		var ds = 'ds_list3';
		var sGbn2 = '03'; 
		var sTit = div_search.edt_tit.value;
		ds_input.setColumn(nRow, "제목", sTit);
	} else if (Tab00.tabindex == 3){
		var ds = 'ds_list4';
		var sGbn2 = '04';
		var sDateGbn = '04';
	}
	//trace(sDateGbn)
	ds_input.setColumn(nRow, "신청구분", sGbn);
	ds_input.setColumn(nRow, "일자구분", sDateGbn);
	ds_input.setColumn(nRow, "조회시작일", sDate);
	ds_input.setColumn(nRow, "조회종료일", eDate);
	ds_input.setColumn(nRow, "점포코드", sCd_Dept);
	ds_input.setColumn(nRow, "사원코드", sFP_CD);
	ds_input.setColumn(nRow, "산재구분", sGbn2);
	ds_input.setColumn(nRow, "처리상태", sState);
	
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:WCInsuranceS_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"    // inDs
		,ds+"=ds_output"	// outDs
		,""	// args 
		,"fn_afterSearch"
		,true
		);
  
}

/**
* 저장
**/ 
function fn_save(obj:Button,  e:ClickEventInfo)
{
	if (Tab00.tabindex == 0){
	
		var ds = "ds_list";
	
		//저장할(변경또는 추가) 데이터가 없으면 취소
		if(!comSys.isDsUpdateChk(ds_list))
		{
			comSys.showMsg("I0010","I");
			return;
		}
		if(!comValid.isValid(Tab00.tabpage1.exGrid00)) return;
		
	}
	
	else if (Tab00.tabindex == 1){
	
		var ds = "ds_list2";
	
		if(!comSys.isDsUpdateChk(ds_list2))
		{
			comSys.showMsg("I0010","I");
			return;
		}
		//if(!comValid.isValid(Tab00.tabpage2.exGrid00)) return;
	
	}
	else if (Tab00.tabindex == 2){ //관리자업로드
	
		var ds = "ds_list3";
	
		if(!comSys.isDsUpdateChk(ds_list3))
		{
			comSys.showMsg("I0010","I");
			return;
		}
		if(!comValid.isValid(Tab00.tabpage3.exGrid00)) return;
	
	}
	else if (Tab00.tabindex == 3){ //적용제외
		var ds = "ds_list4";
	
		if(!comSys.isDsUpdateChk(ds_list4))
		{
			comSys.showMsg("I0010","I");
			return;
		}
		if(!comValid.isValid(Tab00.tabpage4.exGrid00)) return;
	
	}
	//저장하시겠습니까 질의
	if(comSys.showMsg("C0001","Q"))
	{
		fsp_clear();
		fsp_addSave(
			  "10.metlife/insaorg:WCInsuranceS_iu"	// insert
			, "10.metlife/insaorg:WCInsuranceS_iu"	// update
			, "10.metlife/insaorg:WCInsuranceS_d"	// delete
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
			,"ds_input="+ds+":U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}
    
    //밸리데이션 체크
   
//    if (Base.isEmpty(ds_list.getColumn(0,"사원코드"))){	
// 	    alert("대상사원정보가 없는 데이터가 있습니다. 조직정보에서 대상사원을 선택해야합니다.");
// 	    return;
// 	}
  
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) 
{
	 //grd_tree.setTreeStatus(0,true);
	if (Tab00.tabindex == 0){
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	
	}
	else {
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_list2);
	
	}
	 
}

function fn_afterSearch2(ErrorCode, ErrorMsg) 
{

   if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["생성"]); 
    }
    else
    {
        comSys.showMsg("독립FP 자격평가 대상자 데이터가 생성되었습니다.");
        fn_search();  
    }
    
	 //grd_tree.setTreeStatus(0,true);
	// sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	// fn_applyDate();
 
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
    
   
   if(sDeptCd == "") {
		sDeptCd = gv_DeptQueryCode;
	}
   return sDeptCd;
 }
 


 // 사원찾기 / 초기화
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			div_search.edt_sawon_cd.value = rtn[0];
			div_search.edt_sawon_nm.value = rtn[1];
			//nDataset.setColumn(0, nSawonCD, rtn[0]);
			//nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    } else if(nActType == "G") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(nRow, "사업단명",		rtn[46]);
			nDataset.setColumn(nRow, "본부명",		rtn[6]);
			nDataset.setColumn(nRow, "지점명",		rtn[8]);
			nDataset.setColumn(nRow, "센터명",		rtn[10]);
			nDataset.setColumn(nRow, "팀명",		rtn[12]);
			nDataset.setColumn(nRow, "사원코드",	rtn[0]);
			nDataset.setColumn(nRow, "주민번호",	rtn[18]);
			nDataset.setColumn(nRow, "사원명",		rtn[1]);
			if(nDataset == ds_list){
				nDataset.setColumn(nRow, "입직_이직일자",rtn[19]);
			}
			else if (nDataset == ds_list2) {
				nDataset.setColumn(nRow, "입직_이직일자",rtn[20]);
			}
			
		}
    } else {
		div_search.edt_sawon_cd.value = "";
		div_search.edt_sawon_nm.value = "";
    }   
}
 
 /**
 * 전체 체크
 */
function gf_SetGridCheckAll(obj:Grid, e:GridClickEventInfo)
{
	var dsObj = eval(obj.binddataset);
	
	var v_Colid = obj.getCellProperty("body", e.col, "text").replace("bind:", "");
	
	gv_IsGridCheckAll = (gv_IsGridCheckAll ? 0 : 1);
	
	obj.setCellProperty( "Head", e.col, "expr", gv_IsGridCheckAll);

	dsObj.enableevent = false;
	
	for (var i=0; i<dsObj.getRowCount(); i++) {
		dsObj.setColumn(i, v_Colid, gv_IsGridCheckAll);
	}
	
	if(e.col == 0 && gv_IsGridCheckAll==0){
		for (var i=0; i<dsObj.getRowCount(); i++) {
		dsObj.setColumn(i, "선택", "0");
		}
	}
	
	if(e.col == 0 && gv_IsGridCheckAll == 1){
		for (var i=0; i<dsObj.getRowCount(); i++) {
				dsObj.setColumn(i, "선택", "1");
		}
	}
		
	dsObj.enableevent = true;
		
		
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/


 /**
 * 조직명 선택시 변경전 팀원 조회
 */
 
 function grd_tree_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var sCdDept = ds_tree.getColumn(e.row, "점포코드");  // GET 조직코드 
	var sLvl  = ds_tree.getColumn(e.row, "레벨");  // 레벨...
	//trace(sLvl);
	if(e.clickitem != "treebutton")
    {
        if(obj.isTreeLeafRow(e.row))
        {
			// if(sLvl==6 || ){ 
			   fn_GetOrgDept(sCdDept);
            // }
            // else {
            //      ds_list.enableevent=false; 
            //      ds_list.clearData()
            //      ds_list.enableevent=true;                
            // }
		}
		else
		{
		    
		    var nTreeRow = obj.getTreeRow(e.row);		    
		    var bStatus = (obj.getTreeStatus(nTreeRow)) ? false : true;
	        obj.setTreeStatus(nTreeRow,bStatus);
	        if(sLvl==4 || sLvl==5){   
			 fn_GetOrgDept(sCdDept);
            }
			else {
                  ds_list.enableevent=false; 
                  ds_list.clearData()
                  ds_list.enableevent=true;                
             }	
		}
	}
	
	
}


function exGrid00_onheadclick(obj:Grid, e:GridClickEventInfo)
{
	if (e.col == 0) {
		gf_SetGridCheckAll(obj, e);
	}
}


/**
 * 저장 콜백  
 */
function fn_afterSave(ErrorCode, ErrorMsg, TrId) 
{
 
 
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
    }
    else
    {
		comSys.showMsg("I0004","I",["저장"]); 
        fn_search();  
    }
}

// 팝업열기

function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}
//사원찾기 초기화
function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}


function fn_excel(obj:Button,  e:ClickEventInfo)
{
	var sGrid;							// 그리드명
	var sSheetName	= "Sheet1";			// 시트명
  
	if(Tab00.tabindex == 0){
		var sFileName	= "산재보험_입직";	// 파일명
		if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
			comSys.exportExcel2(Tab00.tabpage1.exGrid01, sFileName, sSheetName);  
		}
	}
	if(Tab00.tabindex == 1){
		var sFileName	= "산재보험_이직";	// 파일명
		if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
			comSys.exportExcel2(Tab00.tabpage2.exGrid01, sFileName, sSheetName);  
		}
	}
	
	if(Tab00.tabindex == 3){
		var sFileName	= "산재보험_적용제외";	// 파일명
		if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
			comSys.exportExcel2(Tab00.tabpage4.exGrid01, sFileName, sSheetName);  
		}
	}
}

/**
* 행추가 행삭제
**/
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	if (Tab00.tabindex == 0){
		var nRow = ds_list.addRow();
		ds_list.setColumn(nRow, "진행상태", "02");
		ds_list.setColumn(nRow, "산재구분", "01"); //입직
		//ds_list.setColumn(nRow, "신청일자", today); 
	}
	else if (Tab00.tabindex == 1){
		
		var nRow = ds_list2.addRow();
		ds_list2.setColumn(nRow, "진행상태", "02");
		ds_list2.setColumn(nRow, "산재구분", "02"); //이직
		ds_list2.setColumn(nRow, "신청구분", "01"); //이직
		//ds_list2.setColumn(nRow, "신청일자", today); 
	}
	
	else if (Tab00.tabindex == 2){
		
		var nRow = ds_list3.addRow();
		ds_list3.setColumn(nRow, "산재구분", "03"); //업로드
	}
	else if (Tab00.tabindex == 3){
		
	
		//ds_list2.setColumn(nRow, "신청일자", today); 
	}
	
}
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	if (Tab00.tabindex == 0){
		var ds = ds_list;
		var sState = ds.getColumn(ds.rowposition, "진행상태");
	}
	else if (Tab00.tabindex == 1){
		var ds = ds_list2;
		var sState = ds.getColumn(ds.rowposition, "진행상태");
	}
	else if (Tab00.tabindex == 2){
		var ds = ds_list3;
	}
	
	if (sState == '01' || sState == '02' || Base.isEmpty(sState)){
		if(comSys.showMsg("삭제후 저장된 건은 복구가 불가능합니다. 삭제하시겠습니까?", "Q")){
			
			ds.deleteRow(ds.rowposition);
		}
	} else {
		comSys.showMsg("승인된 건은 삭제가 불가능합니다.", "E")
	}
}


/**
* 파일업로드함수
**/
function fileUp(tooltip){
	var objFileList	= PdfFileDialog.open("File Upload", FileDialog.MULTILOAD, "%MYDOCUMENT%");
	var filePath	= "";
	var fileName	= "";
	if (tooltip == "파일첨부1"){
		sDocuNum = '1';
	}
	if (tooltip == "파일첨부2"){
		sDocuNum = '2';
	}
	if (tooltip == "파일첨부3"){
		sDocuNum = '3';
	}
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
						var rtn = HttpObject00.upload(FV_DOCU_ROOT+"FILE/fileUpload.jsp?PATH=FILE/Insa/WCInsuranceS&FILE=" + fileName, FileDialog.LOAD, vFile_up, true);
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

/**
* 셀클릭
*/

function Tab00_tabpage1_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	if (Base.isEmpty(tooltip)){
		return;
	}
	
	if(tooltip == "사원찾기" && ds_list.getRowType(ds_list.rowposition) == 2 ) {
		fn_schSawon("G", ds_list, "사원코드", "사원명");
	}
	
}

function Tab00_tabpage2_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var nRow 	 = ds_list3.rowposition;
	var nRowtype = ds_list3.getRowType(nRow);
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	if (Base.isEmpty(tooltip)){
		return;
	}
	if(tooltip == "사원찾기" && ds_list2.getRowType(ds_list2.rowposition) == 2 ) {
		fn_schSawon("G", ds_list2, "사원코드", "사원명");
	}
	
	if(tooltip == "파일첨부1" || tooltip == "파일첨부2" || tooltip == "파일첨부3" /*&& nRowtype == Dataset.ROWTYPE_INSERT*/ ) {
		fileUp(tooltip);
	}
	if(tooltip == "파일삭제1" || tooltip == "파일삭제2" || tooltip == "파일삭제3" ) {
		var nFileNM = ds_list3.getColumn(nRow, "파일명"+tooltip.substring(4,5));
		//trace(nFileNM)
		if(!Base.isEmpty(nFileNM)) {
			if(comSys.showMsg("요청서류를 삭제하시겠습니까?\n삭제 후에는 복구가 불가능합니다.", "Q")) {
				
				ds_list3.setColumn(ds_list3.rowposition, "파일명"+tooltip.substring(4,5),'');
				ds_list3.setColumn(ds_list3.rowposition, "파일경로"+tooltip.substring(4,5),'');
				transaction("fileDel"
					, FV_DOCU_ROOT+"FILE/fileDelete.jsp?PATH=FILE/Insa/WCInsuranceS&FILE=" + nFileNM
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
	
	if(tooltip == "첨부파일확인" && nFileNM != "" ) {
		system.execBrowser(FV_DOCU_ROOT+"FILE/Insa/WCInsuranceS/" + nFileNM);	
	}
}
// 첨부파일 파일 서버에 업로드 후 체크
function HttpObject00_onload(obj:HttpObject, e:HttpObjLoadEventInfo)
{
	if(e.errorcode == 200) { // 업로드 완료
		var nRow = ds_list3.rowposition;
		//trace(sDocuNum)
 		ds_list3.setColumn(nRow,	"파일명"+sDocuNum	,	e.errormsg);
 		ds_list3.setColumn(nRow,	"파일경로"+sDocuNum	,	FV_DOCU_ROOT+"Insa/WCInsuranceS/" + e.errormsg);
	} else {
		comSys.showMsg("첨부 파일 등록이 실패되었습니다.\n" + e.errormsg, "I");
	}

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
* 파일삭제 콜백
**/
function fn_callback_fileDel2(strSvcId, ErrorCode, ErrorMsg) {
	var nRow = ds_list.rowposition;

	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "E", [ErrorMsg]);
	} else {
		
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
* 처리상태 일괄반영
**/
function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var sData  = Combo00.value; //변경할 상태값
	var sText  = '처리상태'; //텍스트
	if(Tab00.tabindex == 0){
		var ds = ds_list;
	}
	else if(Tab00.tabindex == 1){
		var ds = ds_list2;
	}
	else if(Tab00.tabindex == 3){
		var ds = ds_list4;
		var sData  = Combo01.value; //변경할 상태값2
		var sText  = '적용/적용제외'; //텍스트
	}
	
	if (ds.rowcount == 0){
        comSys.showMsg("조회된 데이터가 없습니다.","E",["오류"]);
        return false;
    }
    
    var choice_count = 0;
    for(var i = 0; i < ds.getRowCount(); i++){
		if(ds.getColumn(i,"CHK") == "1"){	
			choice_count++;
		}
    }
    if(choice_count == 0){
		comSys.showMsg(sText+"를 반영할 데이터를 선택하십시오.","E",["오류"]);
		return false;
    }
    if(Tab00.tabindex <> 3){
		for (var i=0; i<ds.getRowCount(); i++) {
			if(ds.getColumn(i,"CHK") == "1"){
				ds.setColumn(i, "진행상태", sData);
			}  
		}
	}
	if(Tab00.tabindex == 3 ){
		if(obj.name <> 'btn_fax'){
			for (var i=0; i<ds.getRowCount(); i++) {
				if(ds.getColumn(i,"CHK") == "1"){
					ds.setColumn(i, "적용제외", sData);
				
				}  
			}
		}
		
		if(obj.name == 'btn_fax'){ 
			for (var i=0; i<ds.getRowCount(); i++) {
				if(ds.getColumn(i,"CHK") == "1"){
					var sData  = Tab00.tabpage4.Calendar00.value;//변경할 상태값
					ds.setColumn(i, "팩스발송일자", sData);
				}  
			}
		}
		
	} 
	
	comSys.showMsg(choice_count+"건의 처리상태가 변경되었습니다. 저장해야 완전히 반영됩니다.","I");
}

/**
* 승인시.. 
**/ 
function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	
	if(e.columnid == '진행상태' && e.newvalue <> '01'  && e.newvalue <> '02'){
		fn_OK(obj, e.columnid,e.row);
		  
	} 
	
	if (e.columnid == '진행상태' && (e.newvalue == '01' || e.newvalue == '02')){
		obj.setColumn(e.row, "처리대상월", null);
		//obj.setColumn(e.row, "신청일자", null);
		obj.setColumn(e.row, "본사처리일자", null);
	}
	
	if(e.columnid == '본사처리일자' && !Base.isEmpty(e.newvalue)){
		fn_OK(obj, e.columnid, e.row);
		
	} else if (e.columnid == '본사처리일자' && Base.isEmpty(e.newvalue)){
		
		obj.setColumn(e.row, "처리대상월", null);
	}
}

function fn_OK(ds, colId, nRow){

	
	if (colId == '진행상태'){
		ds.setColumn(nRow, "본사처리일자", today);
		var sDate = ds.getColumn(nRow, "본사처리일자");
		var sMonth = sDate.substring(0,6);
		ds.setColumn(nRow, "처리대상월", sMonth);
		//ds.setColumn(nRow, "신청일자", sDate);
	}
	if (colId == '본사처리일자'){
		var sDate = ds.getColumn(nRow, "본사처리일자");
		if(Base.isEmpty(sDate)){
			var sMonth = null;
		}
		else {
			var sMonth = sDate.substring(0,6);
		}
		ds.setColumn(nRow, "처리대상월", sMonth);
	}
}


function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	if (e.postindex == 2){
		div_search.Combo00.value = '02';
		div_search.Combo00.enable = false;
		div_search.sta_tit.visible = true;
		div_search.edt_tit.visible = true;
		Combo00.visible = false; // 체크항목일괄변경
	} else {
		div_search.Combo00.enable = true;
		div_search.sta_tit.visible = false;
		div_search.edt_tit.visible = false;
	}
	
	if (e.postindex == 3){
		div_search.Combo00.value = '03';
		div_search.Combo00.enable = false;
		//div_search.Combo00.visible = false;
		//div_search.sta_date4.visible = true;
		//Combo01.visible = true;
		Combo00.visible = false; // 체크항목일괄변경
	} else {
		
		div_search.sta_date4.visible = false;
		div_search.Combo00.visible = true;
		Combo00.visible = true;
		Combo01.visible = false;
	
	}
}

function div_search_edt_sawon_nm_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip    = obj.tooltiptext;
	
	if (ckeycode == 13) {
	//     trace("sCd_Dept =="+sCd_Dept);
	//     trace("e.fromreferenceobject.text == "+e.fromreferenceobject.text);
	//     trace("obj == "+obj.name);
	//     trace("this == "+this.name);
	//     trace("Tab00.tabindex == "+Tab00.tabindex);
	//     trace("tooltip == "+tooltip);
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
		  div_search.edt_sawon_cd.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
		  div_search.edt_sawon_nm.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
		}
		return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
	  }
	});
	}
}
