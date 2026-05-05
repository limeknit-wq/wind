/********************************************************************************
 * Name			: OrgRegPgm.xfdl
 * Title		: 조직등록 관리 
 * Desc			: 조직등록, 이동.
 * 작성자		: IC,KIM
 * 작성일		: 2016.1.18
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
 var fv_deptLevel = 3;
 var fv_deptCode  = '0000000001'; // 회사전체..코드
 var fv_sDate;
 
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
  
  
  var gv_IsGridCheckAll = 0; // 그리드 전체 체크
  
// 오늘날짜 셋팅
var today = Base.date.getDate();
var thisYear = today.substring(0,4);
var thisMonth = today.substring(5,6);
  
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
	        {code:"SY24" ,dsName:"ds_SY24", targetObj:TabMain.tabpage2.exGrid00,bindcolumn:"지급항목_은행코드", edit:false}
	        ,{code:"SY56" ,dsName:"ds_SY56", targetObj:TabMain.tabpage2.exGrid00,bindcolumn:"지급항목_코드", edit:false}
	        ,{code:"SY56" ,dsName:"ds_SY56", targetObj:TabMain.tabpage2.exGrid02,bindcolumn:"지급항목", edit:false} //tabpage2
	        
	        ,{code:"SY56" ,dsName:"ds_SY56", targetObj:TabMain.tabpage3.exGrid00,bindcolumn:"지급항목", edit:false} //tabpage3
		];
	//공통코드 가져오기
	gfn_comCode(param);	
	
	
	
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
    
	switch (TabMain.tabindex) {
		case 0 : 
			var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
			if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
			
			ds_input.clearData();
			
			var nRow = ds_input.addRow();
			TabMain.tabpage1.div_search.cp_yearCal00.getData();
			ds_input.setColumn(nRow, "조회기준년",TabMain.tabpage1.div_search.cp_yearCal00.getData());
			ds_input.setColumn(nRow, "점포코드",sCd_Dept);

			fsp_clear();
			fsp_addSearch("10.metlife/insaorg:StoreCostManagement_s", false);
			// connect the server 
			fsp_callService(
				""
				,""
				,"ds_input=ds_input"    // inDs
				,"ds_tab1_list=ds_output"	// outDs
				,""	// args 
				,"fn_afterSearch"
				,true
				);
				
		break;
		
		case 1 :
		
			var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
			if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
			ds_input.clearData();
			var nRow = ds_input.addRow();
			ds_input.setColumn(nRow, "점포코드",sCd_Dept);
			
			fsp_clear();
			fsp_addSearch("10.metlife/insaorg:StoreCostManagement_tab2_s", false);
			// connect the server 
			fsp_callService(
				""
				,""
				,"ds_input=ds_input"    // inDs
				,"ds_tab2_master=ds_output"	// outDs
				,""	// args 
				,"fn_afterSearch"
				,true
				);
			
		break;
		
		case 2 :
			var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
			if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
			
			ds_input.clearData();
			var nRow = ds_input.addRow();
			var sMonth = TabMain.tabpage3.div_search.cp_monthCal00.getData();
			
			ds_input.setColumn(nRow, "점포코드", sCd_Dept);
			ds_input.setColumn(nRow, "집행년월", sMonth);	
			
			fsp_clear();
			fsp_addSearch("10.metlife/insaorg:StoreCostManagement_Tab3_list_s", false);
			// connect the server 
			fsp_callService(
				""
				,""
				,"ds_input=ds_input"    // inDs
				,"ds_tab3_list=ds_output"	// outDs
				,""	// args 
				,"fn_afterSearch"
				,true
				);
			
		break;
	}
	
	
}

function fn_save()
{
	
	switch (TabMain.tabindex){
		case 0 : 
			comSys.showMsg("본 탭에서는 조회만 가능합니다.","I");
			return;
		break;
		
		case 1 :
		
			if(comSys.showMsg( "변경된 내용을 저장하시겠습니까?","Q")){
			
				//저장할(변경또는 추가) 데이터가 없으면 취소
				if(!comSys.isDsUpdateChk(ds_tab2_list)){
					comSys.showMsg("I0010","I");
					return;
				}
				
				for(var i = 0; i < ds_tab2_list.getRowCount(); i++){
					var sMonth		= comSys.transNullToEmpty(ds_tab2_list.getColumn(i,"집행년월"));

					if (Base.isEmpty(sMonth)) {
						comSys.showMsg(i+1 +"번째 데이터의 집행년월을 입력해주세요.", "E");
						return;
					}
				}
				
				fsp_clear();
				fsp_addSave(
					"10.metlife/insaorg:StoreCostManagement_Tab2_list_iu"	// insert
					, "10.metlife/insaorg:StoreCostManagement_Tab2_list_iu"	// update
					, "10.metlife/insaorg:StoreCostManagement_Tab2_list_d"	// delete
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
					,"ds_input=ds_tab2_list:U"	// inDs
					,""	// outDs
					,""	// args 
					,"fn_afterSaveL"
					,false
				);
			}//if문 끝
			
			
		break;
		
		case 2 : 
			comSys.showMsg("본 탭에서는 조회만 가능합니다.","I");
			return;
		break;
	
	}
	
	
    
}


function fn_excel() {
	var sGrid;							// 그리드명
	var sSheetName	= "Sheet1";			// 시트명
  
	switch (TabMain.tabindex) {
		case 0 :
			var sFileName	= "점포비용관리";	// 파일명
			
			if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
				comSys.exportExcel2(TabMain.tabpage1.exGrid00, sFileName, sSheetName);   
			}

		break;
	
	
		case 1 :
// 			var sFileName	= "누적제재점수";	// 파일명
// 			
// 			if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
// 				comSys.exportExcel2(Tab00.tabpage2.exGrid00, sFileName, sSheetName); 
// 			}
			comSys.ExportMultSheet("점포비용입력", "TabMain.tabpage2.exGrid00::점포비용집행여부::점포비용집행여부,TabMain.tabpage2.exGrid02::지급항목별금액::지급항목별금액"); //Sheet1 여러개일 때
		break;
		case 2 :
			var sFileName	= "날짜별점포비용";	// 파일명
			
			if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
				comSys.exportExcel2(TabMain.tabpage3.exGrid00, sFileName, sSheetName);   
			}
		break;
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
	switch (TabMain.tabindex) {
		case 0 :
			TabMain.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab1_list);
		break;
		
		case 2 :
			TabMain.tabpage3.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab3_list);
		break;
	
	}
	//grd_tree.setTreeStatus(0,true);
	
}

function fn_afterSearchD(ErrorCode, ErrorMsg) 
{

}

/**
 * 저장 콜백  
 */
function fn_afterSave(ErrorCode, ErrorMsg,trId) 
{
 
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
    }
    else if (trId != 'addThisMonth')
    {
		//fn_search();
		var leaseNum = ds_tab2_master.getColumn(ds_tab2_master.rowposition, "임대료_일련번호")
		fn_searchList(leaseNum);
    } 
    if (trId == 'addThisMonth'){
    
		comSys.showMsg(thisYear+"년 " + thisMonth+"월 점포비용 집행데이터가 생성되었습니다.","A"); 
		fn_search();
    }
    
}
function fn_afterSaveL(ErrorCode, ErrorMsg) 
{
	 if(ErrorCode < 0)
    {
		comSys.showMsg("E0002","E",["저장"]); 
    }
    else
    {
        comSys.showMsg("I0004","I");
		var leaseNum = ds_tab2_master.getColumn(ds_tab2_master.rowposition, "임대료_일련번호")
		fn_searchList(leaseNum);
    }
	
}
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal()
{   
   switch (TabMain.tabindex) {
		case 0 :
			var aData = TabMain.tabpage1.div_search.exOrg_dept.getData();
			var sDeptCd = "";

		break;
		
		case 1 :
			var aData = TabMain.tabpage2.div_search.exOrg_dept1.getData();
			var sDeptCd = "";
		break;
	
		case 2 :
			var aData = TabMain.tabpage3.div_search.exOrg_dept2.getData();
			var sDeptCd = "";
				
		break;
		
	}
   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   return sDeptCd;
 }
 



 /**
 * 변경전 팀원 조회
 */
function fn_GetOrgDept(sCdDept){

	var sJobres = comSys.transNullToEmpty(div_search.cbo_jobres.value);;
	var sRetire = comSys.transNullToEmpty(div_search.cbo_retire.value);;
	var sDate = div_search.cp_monthCal00.getData();
	
	ds_input00.setColumn(0,"CD_DEPT",sCdDept);
	ds_input00.setColumn(0,"CD_JOBRES",sJobres);
	ds_input00.setColumn(0,"YN_RETIRE",sRetire);
   	ds_input00.setColumn(0,"업적년월",sDate);
   	
    fsp_clear();
	fsp_addSearch("insaorg:OrgMove_emp_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input00"	// inDs
		,"ds_list=ds_output"	// outDs
		,""//"CD_DEPT="+sCdDept+" CD_JOBRES="+sJobres+" YN_RETIRE="+sRetire
		,"fn_afterSearch" // 데이터셋 후처리..
		,true
	);     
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

function fn_detail_save(){
	if(!comSys.isDsUpdateChk(ds_tab2_detail)){
		comSys.showMsg("I0010","I");
		return;
	}
	
	for(i = 0; i < ds_tab2_detail.rowcount; i++){
		if(ds_tab2_detail.getColumn(i, "지급금액") == ''){
			ds_tab2_detail.setColumn(i, "지급금액", null)
		}
		
	}
		
	if(comSys.showMsg( "변경된 내용을 저장하시겠습니까?","Q")){
	
		fsp_clear();
		fsp_addSave(
			"10.metlife/insaorg:StoreCostManagement_Tab2_list_iu"	// insert
			, "10.metlife/insaorg:StoreCostManagement_Tab2_list_iu"	// update
			, "10.metlife/insaorg:StoreCostManagement_Tab2_list_d"	// delete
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
			,"ds_input=ds_tab2_detail:U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}					

}

//이번달 데이터 일괄추가
function fn_addThisMonth() {
	
// 	TabMain.tabpage2.div_search.exOrg_dept1.exFn_compoClear();
// 	fn_search();
	
	ds_input.clearData();
	var nRow = ds_input.addRow();
	ds_input.setColumn(nRow, "집행년월", today.substring(0,6) );
	
	fsp_clear();
	fsp_addSave(
	"10.metlife/insaorg:StoreCostManagement_Tab2_list_a"	// insert
	, "10.metlife/insaorg:StoreCostManagement_Tab2_list_a"	// update
	, "10.metlife/insaorg:StoreCostManagement_Tab2_list_a"	// delete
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
	,"ds_input=ds_input:U"	// inDs
	,""	// outDs
	,""	// args 
	,"fn_afterSave"
	,false
	,false
	,false
	,"addThisMonth"
	);
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/


 /**
 * 조직명 선택시 변경전 팀원 조회
 */
 
 function grd_tree_oncellclick(obj:Grid, e:GridClickEventInfo)
{
  //fnc_getList();
}

function fnc_getList(){
    var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
    if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
    
	var sSEQ = ds_master.getColumn(ds_master.rowposition, "신청일련번호");  // GET 조직코드 
	//var sDate   = ds_master.getColumn(ds_master.rowposition, "신청년월");  //  
	//var sEmpNo  = ds_master.getColumn(ds_master.rowposition, "등록사원코드");  //
	//trace(sLvl);
	  
	 
    fsp_clear();
	fsp_addSearch("insaorg:OrgMove_master_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_list=ds_output"	// outDs
		,"GBN=S 신청일련번호="+sSEQ +" 점포코드="+sCd_Dept  //+" CD_JOBRES="+sJobres+" YN_RETIRE="+sRetire
		,"fn_afterSearch" // 데이터셋 후처리..
		,true
	);     
    
	
	
}


function exGrid00_onheadclick(obj:Grid, e:GridClickEventInfo)
{
	if (e.col == 0) {
		gf_SetGridCheckAll(obj, e);
	}
} 

/**
* 저장용 데이터셋
**/ 
function ds_tab2_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo)
{	

}

function ds_master_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
      var sConfirm = ds_master.getColumn(ds_master.rowposition,"지사장승인여부");
      if (sConfirm == 'T') btn_01.enable=false;
      else btn_01.enable=true;
      
	  fnc_getList();
}


function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrid00;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}



/**
* 데이터 추가
**/
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	switch (TabMain.tabindex) {
		case 0 : 
			
			alert("비용조회");
		
		break;
		
		case 1 :
			
			if (Base.isEmpty(ds_tab2_master.getColumn(ds_tab2_master.rowposition, "임대료_일련번호"))){
				comSys.showMsg("집행 대상 지점을 선택하지 않았습니다. 조회 버튼을 눌러 집행 가능한 지점을 선택해주세요.","E")
				return;
			}
			if (ds_tab2_master.getColumn(ds_tab2_master.rowposition, "지급항목여부") == 'N'){
				comSys.showMsg("집행대상 지점의 지급항목 정보가 점포임차관리 화면에서 등록되지 않았습니다."+
				"\n등록 후 집행관련 정보를 입력하실 수 있습니다. ","E")
				return;
			}
			var nRow = ds_tab2_list.addRow();
			
			var sMonth = ds_tab2_list.getColumn(nRow - 1, "집행년월");
			
			var leaseNum = ds_tab2_master.getColumn(ds_tab2_master.rowposition, "임대료_일련번호");
			var storeCd = ds_tab2_master.getColumn(ds_tab2_master.rowposition, "점포코드");
			var bonbuNm = ds_tab2_master.getColumn(ds_tab2_master.rowposition, "본부명");
			var mJijumNm = ds_tab2_master.getColumn(ds_tab2_master.rowposition, "대표지점명");
			var sJijimNm = ds_tab2_master.getColumn(ds_tab2_master.rowposition, "쉐어링지점명");
			var buildNm = ds_tab2_master.getColumn(ds_tab2_master.rowposition, "건물명");
			
			ds_tab2_list.setColumn(nRow, "임대료_일련번호", leaseNum);
			ds_tab2_list.setColumn(nRow, "대표점포코드", storeCd)
			ds_tab2_list.setColumn(nRow, "본부명", bonbuNm);
			ds_tab2_list.setColumn(nRow, "대표지점명", mJijumNm);
			ds_tab2_list.setColumn(nRow, "쉐어링지점명",  sJijimNm);
			ds_tab2_list.setColumn(nRow, "건물명",  buildNm);
			
			btn_01.enable = false;
		break;
	}
}
// 행삭제
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_tab2_list.getRowType(ds_tab2_list.rowposition) == Dataset.ROWTYPE_INSERT){
	
		btn_01.enable = true;
		
	}
	
	ds_tab2_list.deleteRow(ds_tab2_list.rowposition);
	
}
/**
* 마스터 셀 클릭시 상세조회(입력화면)
**/
function ds_tab2_master_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{	
	
	var leaseNum = obj.getColumn(obj.rowposition, "임대료_일련번호");
	fn_searchList(leaseNum);
	
}
function fn_searchList(ln){
	ds_tab2_detail.clearData();
	ds_tab2_delete.clearData();
	ds_input.clearData();
	
	var nRow = ds_input.addRow();
	ds_input.setColumn(nRow, "임대료_일련번호", ln);
	
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:StoreCostManagement_Tab2_list_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"    // inDs
		,"ds_tab2_list=ds_output"	// outDs
		,""	// args 
		,"fn_afterSearch"
		,true
		);
	
	btn_01.enable = true;
}
/**
* list 셀 클릭시 금액별 상세조회 (입력화면)
**/
function ds_tab2_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{

	var leaseNum = obj.getColumn(obj.rowposition, "임대료_일련번호");
	var sMonth = obj.getColumn(obj.rowposition, "집행년월");
	
	fn_searchDetail(leaseNum,sMonth );
}

function fn_searchDetail(ln, sm){
	ds_input.clearData();
	var nRow = ds_input.addRow();
	ds_input.setColumn(nRow, "임대료_일련번호", ln);
	ds_input.setColumn(nRow, "집행년월", sm);
	
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:StoreCostManagement_Tab2_detail_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"    // inDs
		,"ds_tab2_detail=ds_output"	// outDs
		,""	// args 
		,"fn_afterSearchD"
		,true
		);
	

}
/**
* 버튼 안보이게
**/ 
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{

	switch (TabMain.tabindex) {
		case 0 : 
			
			btn_01.visible = false;
			btn_del.visible = false;
		break;
		
		case 1 :
			
			btn_01.visible = true;
			btn_del.visible = true;
		break;
		
		case 2 :
			
			btn_01.visible = false;
			btn_del.visible = false;
		break;
	}
	
}

/**
* 비용 - 집행년월 변경전
**/
function ds_tab2_list_cancolumnchange(obj:Dataset, e:DSColChangeEventInfo)
{
	if(e.columnid == '집행년월'){
		for(var i=0; i<obj.rowcount; i++) {
			var sMonth = obj.getColumn(i, '집행년월');
			if(e.newvalue == sMonth){
				comSys.showMsg("동일한 집행년월의 데이터가 존재합니다.","E");
				return false;
			}
		} //for문
	}//집행년월if
}
/**
* 지급항목저장
**/ 
function Tab00_tabpage2_btn_subSave_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_detail_save();
}

function btn_making_onclick(obj:Button,  e:ClickEventInfo)
{
		
	if(comSys.showMsg(thisYear+"년 " + thisMonth+"월 점포비용 데이터를 일괄 생성합니까?","Q")){
		fn_addThisMonth();
	}
}
