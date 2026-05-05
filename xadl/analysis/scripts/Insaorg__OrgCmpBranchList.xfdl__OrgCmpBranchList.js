/********************************************************************************
 * Name			: SocietyRegistedBranchList.xfdl
 * Title		: 직무담당연락망
 * Desc			: 직무담당연락망
 * 작성자		: 박지영
 * 작성일		: 2020.03.02
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
// 	if(gv_orgAuthCode == '00'){
// 		//exGrid00.deleteContentsCol(4); //개인정보유출관련 핸드폰번호 본사직원만 보이게
// 	}

	
	//밸리데이션 설정
	Tab00.tabpage1.exGrid00.valid = "사업단명|required^성명|required";    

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
 * 조회
 */
function fn_search()
{ 
	var TabGbn = Tab00.tabindex;
	
	var sCd_Dept = fn_ogranLastVal(); // 사업단코드
		if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var Gbn   	= comSys.transNullToEmpty(div_search.cbo_cdZone.value);
	var Gbnmsg  = comSys.transNullToEmpty(div_search.edt_JumpoNm.value);
	var jijum	= comSys.transNullToEmpty(div_search.edt_JumpoNm00.value);
	
	
	ds_input.setColumn(0, "구분", Gbn);
	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "구분내용", Gbnmsg);
	ds_input.setColumn(0, "지점명", jijum);
	
	switch(TabGbn) {
		case "0" :
			
			fsp_clear();
			fsp_addSearch("insaorg:OrgCmpPgm_s", false);
			// connect the server 
			fsp_callService(
				""
				,""
				,"ds_input=ds_input"    // inDs
				,"ds_list=ds_output"	// outDs
				,""	// args 
				,"fn_afterSearch"
				,true
				);
			break;
	 	
		case "1" : 
			sCd_Dept = aData = div_search.exOrg_dept.getData(); // 사업단코드
			ds_input.setColumn(0, "점포코드", sCd_Dept[0].code);
			
			fsp_clear();
			fsp_addSearch("insaorg:OrgCmpPgm_s1", false);
			// connect the server 
			fsp_callService(
				""
				,""
				,"ds_input=ds_input"    // inDs
				,"ds_list_tab=ds_output"	// outDs
				,""	// args 
				,"fn_afterSearch2"
				,true
				);
			break;		 
	}	
}


/**
 * 저장 호출
 */
function fn_save()
{	
	var TabGbn = Tab00.tabindex;
	
	switch(TabGbn) {
		case "0":
			//저장할(변경또는 추가) 데이터가 없으면 취소
			if(!comSys.isDsUpdateChk(ds_list)){
				comSys.showMsg("I0010","I");
				return;
			}
			
			//밸리데이션 체크
			if(!comValid.isValid(Tab00.tabpage1.exGrid00)) return;
		   
			//저장하시겠습니까 질의
			if(comSys.showMsg("C0001","Q"))
			{
				fsp_clear();
				fsp_addSave(
					  "insaorg:OrgCmpPgm_i"	// insert
					, "insaorg:OrgCmpPgm_u"	// update
					, "insaorg:OrgCmpPgm_d"	// delete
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
			break;
		case "1":
			//저장할(변경또는 추가) 데이터가 없으면 취소
			if(!comSys.isDsUpdateChk(ds_list_tab)){
				comSys.showMsg("I0010","I");
				return;
			}
			
			//밸리데이션 체크
			if(!comValid.isValid(Tab00.tabpage2.exGrid00)) return;
		   
			//저장하시겠습니까 질의
			if(comSys.showMsg("C0001","Q"))
			{
				fsp_clear();
				fsp_addSave(
					  "insaorg:OrgCmpPgm_i1"	// insert
					, "insaorg:OrgCmpPgm_u1"	// update
					, "insaorg:OrgCmpPgm_d1"	// delete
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
					,"ds_input=ds_list_tab:U"	// inDs
					,""	// outDs
					,""	// args 
					,"fn_afterSave"
					,false
				);
			}
			break;
	}
}


/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	
	var nRow = ds_list.addRow();
}

function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{	
	var nRow = ds_list_tab.addRow();
	
	ds_list_tab.setColumn(nRow, "회계", '0');
	ds_list_tab.setColumn(nRow, "인사", '0');
	ds_list_tab.setColumn(nRow, "수수료", '0');
	ds_list_tab.setColumn(nRow, "계약", '0');
	ds_list_tab.setColumn(nRow, "민원", '0');
	ds_list_tab.setColumn(nRow, "준법", '0');
}


/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
}

function btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list_tab.enableevent = false;
	ds_list_tab.deleteRow(ds_list_tab.rowposition);
	ds_list_tab.enableevent = true;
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
	Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	ds_list.rowposition=-1;
}

function fn_afterSearch2(ErrorCode, ErrorMsg)
{	 
	Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list_tab);
	ds_list_tab.rowposition=-1;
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
function fn_ogranLastVal(){
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      sDeptCd = gv_DeptCode;  /// 회사전체...
   }
   return sDeptCd;
}
  
 /**
 * 주소찾기 팝업
 */
function fn_addressPop()
{
    var oArgs = {};
    var sAddPost;
    var sAddress;
    var nRow = ds_list.rowposition;
    
    var rtn = comSys.openPopup("com::comAddrPopup.xfdl", "popup1", oArgs);
    
    if(!Base.isEmpty(rtn)) {
		sAddPost = rtn.zipNo;
		sAddress = rtn.roadAddrPart1;
	    sAddress_detail = rtn.addrDetail +' '+rtn.roadAddrPart2;
	    
		ds_list.setColumn(nRow, "우편번호", sAddPost);
		ds_list.setColumn(nRow, "주소", sAddress);
		ds_list.setColumn(nRow, "상세주소", sAddress_detail);
	}
}

/**
* 사원찾기 / 초기화
*/
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
   if(nActType == "G") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
		
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(nRow, "담당사원코드", rtn[0]);
			nDataset.setColumn(nRow, "성명"	, 	  rtn[1]);
			nDataset.setColumn(nRow, "사업단명", rtn[46]);
			nDataset.setColumn(nRow, "본부명",   rtn[6]);
			nDataset.setColumn(nRow, "지점명",	  rtn[10]);
			//nDataset.setColumn(nRow, "휴대폰",	  rtn[17]);
			nDataset.setColumn(nRow, "전화번호",  rtn[66]);
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function fn_excel(obj:Button,  e:ClickEventInfo)
{
	var TabGbn = Tab00.tabindex;
	switch(TabGbn) {
		case "0" :
			if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
			  comSys.exportExcel2(Tab00.tabpage1.exGrid01, "","Sheet1",false);   
			}
			break;
		case "1" :
			if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
			  comSys.exportExcel2(Tab00.tabpage2.exGrid01, "","Sheet1",false);   
			}  
			break;
	}
}


function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var nRow		= ds_list.rowposition;
	var tooltip		= obj.getCellProperty("body",e.col,"tooltiptext");
	
	if (/*tooltip == "주소"*/ e.col == 9) {
		fn_addressPop();
		return;
	}
	
	if (Base.isEmpty(tooltip)){
		return;
	}
	
	if (tooltip == "검색") {
		var oArgs = "";
		var rtn = comSys.openPopup("Insaorg::OrgList_p01.xfdl", "OrgList_p01", oArgs);
		
		if (!(Base.isEmpty(rtn))){
			ds_list.setColumn(nRow, "사업단명", rtn[12]);
			ds_list.setColumn(nRow, "본부명", rtn[13]);
			ds_list.setColumn(nRow, "지점명", rtn[14]);
			ds_list.setColumn(nRow, "센터팀", rtn[15]);
			
			ds_list.setColumn(nRow, "점포코드", rtn[0]);
		}
		
		
	}	
}

function exGrid00_tab_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var nRow		= ds_list.rowposition;
	var tooltip		= obj.getCellProperty("body",e.col,"tooltiptext");
	
	if (tooltip == "사원") {
		fn_schSawon("G", ds_list_tab, "", "");
	}
}

// function Tab00_onchange(obj:Tab, e:TabIndexChangeEventInfo)
// {	
// 	if(gv_orgAuthCode != '00' && Tab00.tabindex=="0"){
// 		return false;
// 	}
// }

function div_search_edt_JumpoNm_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if( e.keycode ==13 ){
		fn_search();
	}
}

function div_search_edt_JumpoNm00_onkeyup(obj:Edit, e:KeyEventInfo)
{
	if( e.keycode == 13 ){
		fn_search();
	}
}


function fn_copyPaste_onkeydown(obj:exGrid, e:KeyEventInfo)
{
	if( e.ctrlKey && e.keycode == 67 ){
		//gfn_CopyToClipboard(obj,"100");
		var v_clip = "";

		for (var i=obj.selectstartrow; i<=obj.selectendrow; i++) {
			v_clip += obj.getCellValue(i,obj.currentcell) + " ";
	
			if (i < obj.selectendrow) {
				v_clip += "\r\n";
			}
		}
		
		v_clip += "\r\n";
		system.clearClipboard();
		system.setClipboard("CF_TEXT",v_clip); 
	}
	else if( e.ctrlKey && e.keycode == 86 ){
		//gfn_CopyToClipboard(obj,"200");
	}
}
function Tab00_tabpage2_Static00_onclick(obj:Static,  e:ClickEventInfo)
{
	
}
