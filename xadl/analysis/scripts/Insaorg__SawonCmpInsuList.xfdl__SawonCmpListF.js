

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
//include "lib::lib_Date.xjs";
//include "lib::Lib_GaSupport.xjs";
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 3;  // 조직갯수...
var fv_deptCode  = '0000000000'; // 회사전체..코드

var gPATH_PAY	= "DataURL::Jsp/Pay/";
var gPATH_ORG	= "DataURL::Jsp/Organization/";
var gPATH_COMM	= "DataURL::Jsp/Common/";
var gPATH_CNTR	= "DataURL::Jsp/Contract/";
var gPATH_RISK	= "DataURL::Jsp/Risk/";
var gPATH_CAR	= "DataURL::Jsp/Car/";

// 글로벌 데이터셋을 로컬 데이터셋에 넣어준다...====================
//ds_gds_UserInfo.copyData(gds_UserInfo);

var gv_sawon_level = gv_orgAuthCode;
var gv_EmpCode     = gv_userId
var gv_EmpName     = gv_userName;
//==================================================================
// // 검색시 사용할 조직값.
//  var gv_bonbu_code1= gv_bonbu_code;
//  var gv_jisa_code1 = gv_jisa_code;
//  var gv_jijum_code1= gv_jijum_code;
//  var gv_team_code1 = gv_team_code;
var today = Base.date.getDate(); 
var sday = Base.date.getFirstDate(today);

//var sday  = gfn_sday();
 
var fv_allCheck = "0";

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
// 화면 온로드 이벤트
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	var param = [
			{code:"IS01", dsName:"ds_IS01", 	selecttype:"A", targetObj:div_search.cbo_YN00}	// 보험사코드
			,{code:"HU240", dsName:"ds_HU240", 	selecttype:"A", targetObj:div_search.cbo_YN01}	// 오류코드
	];
		
	//공통코드 가져오기
	gfn_comCode(param);	

	// 조회 조건 날짜 셋팅	
	div_search.cp_periodCal.setData([sday, today]);
	
	// 조직정보   
    div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	Div00.visible=false;
	Div00.position.left = 40;
	Div00.position.top  = 94;	
	Div00.position.width = 860;
	Div00.position.height = 754;	
	//Div00.url = "Organization::SawonF.xfdl";	 

	div_search.edt_SawonNm.setFocus();
 
// 	gf_fnc_getOrg(); // 조직셋팅 
//    
// 	if (gv_sawon_level == '전체') {
// 		cb_Bonbu.index=0;
// 		cb_Jisa.index =0;	
// 		cb_Jijum.index=0;
// 		cb_Team.index =0;
// 	}  
// 	if (gv_sawon_level == '사업단' || gv_sawon_level == '사업단스텝') {
// 		cb_Jisa.index = 0;	
// 		cb_Jijum.index= 0;
// 		cb_Team.index = 0;
// 	} 
// 	if (gv_sawon_level == '본부' || gv_sawon_level == '본부스텝') {
// 		cb_Jijum.index= 0;
// 		cb_Team.index = 0;
// 	}   
// 	if (gv_sawon_level == '지점' || gv_sawon_level == '지점스텝') { 
// 		cb_Team.index = 0;
// 	}   
// 	
// 	if(gv_sawon_level == '개인') {
//     
// 		sawonName.value = gv_EmpName;
// 		sawonCode.value = gv_EmpCode;
// 		sawonName.enable=false;
// 		Edit00.enable=false; 
// 		btn_new00.enable=false;
// 		cb_Bonbu.enable=false;
// 		cb_Jisa.enable=false;
// 		cb_Jijum.enable=false;
// 		cb_Team.enable=false;
// 	}	

}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 function fn_search(obj:Button,  e:ClickEventInfo)
{
     var CodeGbn=comSys.transNullToEmpty(div_search.Radio00.value);
     if (CodeGbn =='Y' && comSys.transNullToEmpty(div_search.edt_SawonNm.value)!="" 
			&& comSys.transNullToEmpty(div_search.edt_SawonCd.value)==""){
        alert("      없는 사원입니다!");
        return false;
     }
     fn_getdata(CodeGbn);
}

function fn_getdata(CodeGbn){
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
		
	var workMnS	= div_search.cp_periodCal.getData()[0];  // 조회시작일자
	var workMnE	= div_search.cp_periodCal.getData()[1]; // 조회종료일자
		
	var insuCode = comSys.transNullToEmpty(div_search.cbo_YN00.value);	//보험사코드
	var jeGbn    = comSys.transNullToEmpty(div_search.cbo_YN02.value); // 재직구분. 
    var sawonCD  = comSys.transNullToEmpty(div_search.edt_SawonCd.value); //사원코드
    var userCD	 = comSys.transNullToEmpty(div_search.edt_dbName.value);;//사용인코드
	var errCode   = comSys.transNullToEmpty(div_search.cbo_YN01.value); // 오류코드
		if(errCode == '00000') errCode="";

	ds_input.setColumn(0,"구분",CodeGbn);
	ds_input.setColumn(0,"점포코드",sCd_Dept);
	ds_input.setColumn(0,"보험사코드",insuCode);
	ds_input.setColumn(0,"사원코드",sawonCD);
	ds_input.setColumn(0,"사용인코드",userCD);
	ds_input.setColumn(0,"오류코드",errCode);
	ds_input.setColumn(0,"작업일자",workMnS);
	ds_input.setColumn(0,"작업종료일자",workMnE);
	ds_input.setColumn(0,"재직구분",jeGbn);

	fsp_clear();
	fsp_addSearch("insaorg:SawonCmplnsuList_s", false);
	
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_insuSawon=ds_output"	// outDs
		,""// args 
		,"fn_afterSearch"
		,true
		);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
    if(!comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
        return;
    }
    
    comSys.exportExcel2(Grid00, "","Sheet1",false);
}
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg)
{	
	sta_gridListCnt.text = comSys.getGridRowCntText(Grid00);
}

function fn_callback(strSvcId, nErrorCode, strErrorMsg )
{ 
	if( strSvcId == "insaCode" )
	{    
		if( nErrorCode < 0 ) {
			alert("     저장 실패 : " + strErrorMsg);
            }
		else {
		    alert("     저장 완료!!! (" + strErrorMsg+" 건처리)" ); 
		     var CodeGbn=comSys.transNullToEmpty(div_search.Radio00.value);     
             fn_getdata(CodeGbn);
          
       }    
	}
	if( strSvcId == "errCode" )
	{    
		if( nErrorCode < 0 ) {
			alert("     저장 실패 : " + strErrorMsg);			
            //this.div_upExcel.div_progBar.visible=false; 
            }
		else {
		    alert("     저장처리 완료!!!  " ); 
		     var CodeGbn=comSys.transNullToEmpty(div_search.Radio00.value);      
             fn_getdata(CodeGbn);
          
       }    
	}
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
 
// function fn_org(){
//   ds_Bonbu.url = "DataURL::Jsp/Common/Select_ComboBox.jsp?Gbn=03&cmpNam="+gv_DB;
//   ds_Bonbu.load(true, false);	
// 
//   ds_Jisa.url = "DataURL::Jsp/Common/Select_ComboBox.jsp?Gbn=04&cmpNam="+gv_DB; 
//   ds_Jisa.load(true, false);	
// 
//   ds_Jijum.url = "DataURL::Jsp/Common/Select_ComboBox.jsp?Gbn=05&cmpNam="+gv_DB;
//   ds_Jijum.load(true, false);	
// 
//   ds_Team.url = "DataURL::Jsp/Common/Select_ComboBox.jsp?Gbn=06&cmpNam="+gv_DB;
//   ds_Team.load(true, false);	
// 
//   cb_Bonbu00.index = 0;
//   cb_Jisa00.index  = 0;    
//   cb_Jijum00.index = 0;
//   cb_Team00.index  = 0;
// }



/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function ds_Bonbu_onload(obj:Dataset, e:DSLoadEventInfo)
{
    if (gv_sawon_level == '전체') {
        cb_Bonbu.index=0; 
	    
    }
}

function fn_JisaOnLoad(obj:Dataset, e:DSLoadEventInfo)
{
     if (gv_sawon_level == '전체') { 
        cb_Jisa.index  = 0;   
     }   
}

function fn_JijumOnLoad(obj:Dataset, e:DSLoadEventInfo)
{
     if (gv_sawon_level == '전체') { 
         cb_Jijum.index = 0;
     }   
}
 
 function ds_Team_onload(obj:Dataset, e:DSLoadEventInfo)
{
     if (gv_sawon_level == '전체') { 
	  cb_Team.index  = 0;
	  }
}

function fn_BonbuOnChanged(obj:Combo, e:ItemChangeEventInfo)
{
    cb_Jisa.init;
	cb_Jijum.init;
	cb_Team.init;

	ds_Jisa.url = "DataURL::Jsp/Common/Select_ComboBox.jsp?Gbn=07&Gbn1="+cb_Bonbu.value+"&cmpNam="+gv_DB; 
	ds_Jisa.load(true, false);
	
	cb_Jijum.index=0;
	cb_Team.index=0;
}

function fn_JisaOnChanged(obj:Combo, e:ItemChangeEventInfo)
{
	cb_Jijum.init;
	cb_Team.init;  
  
	ds_Jijum.url = "DataURL::Jsp/Common/Select_ComboBox.jsp?Gbn=08&Gbn1="+cb_Bonbu.value+"&Gbn2="+cb_Jisa.value+"&cmpNam="+gv_DB;
	ds_Jijum.load(true, false);		
}

function fn_JijumOnChanged(obj:Combo, e:ItemChangeEventInfo)
{
	ds_Team.url = "DataURL::Jsp/Common/Select_ComboBox.jsp?Gbn=09&Gbn1="+cb_Bonbu.value+"&Gbn2="+cb_Jisa.value+"&Gbn3="+cb_Jijum.value+"&cmpNam="+gv_DB;
	ds_Team.load(true, false);		
}




//=====================================================
// 문자열 str에서 숫자만 남기고 모든 문자를 제거.
function trimAllChar(str)
{
  var i=0;
  var dst="";
  var dst_Minus = "";
  
  if(str.substr(0,1) == "-") dst_Minus="-";
   
  for (i=0;i<str.length;i++)
  {
    if ( str.charAt(i)>='0' && str.charAt(i)<='9')
      dst+=str.charAt(i);
  }

  return dst_Minus+dst;
} 


function Div01_Grid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	 sawonCode.value = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'사원코드');
	 sawonName.value = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'사원명');
	 str_org.text    = ds_sawonInfo.getColumn(ds_sawonInfo.rowposition,'조직도');
	 Div01.visible=false;
	 fn_Select_SawonCmpList();
}

function Div01_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	close();
}

function btn_new00_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_SawonNm.value='';
	div_search.edt_SawonCd.value='';
	div_search.str_org.value='';
	div_search.edt_dbName.value='';
	
}

function ds_SawonList_onload(obj:Dataset, e:DSLoadEventInfo)
{
  if(obj.rowcount>0) {
    sawonName.setFocus();
	sawonName.autoselect=true;
	
  }	
}

function btn_dwnExcel00_onclick(obj:Button,  e:ClickEventInfo)
{
	gfn_excel_down_csv("사용인코드",ds_insuSawon);
}
// 엑셀다운로드 1 => CSV 형태..
function gfn_excel_down_csv(jeName,dsNam){
	//ExportItem 삭제 방법1
	var sheetName = jeName;  
    var fileName = sheetName+".csv";
	var fd = new FileDialog();

	//*---------------------------------------------------------------------------------
 	// 저장일 경우 파일 선택창을 오픈한다 (START)
 	//*---------------------------------------------------------------------------------  
     var virtualFile = fd.open("파일저장", FileDialog.SAVE, "%MYDOCUMENT%", fileName);
     var fileName = virtualFile.fullpath;     
     
	var vfile = new VirtualFile(fileName, VirtualFile.openWrite | VirtualFile.openText);
	vfile.write(dsNam.saveCSV());
	vfile.close();
}


///★ 행클릭 하면 팝업
// function Grid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
// {
// 	var saCode = comSys.transNullToEmpty(ds_insuSawon.getColumn(ds_insuSawon.rowposition,'사원코드'));
// 	
// 	var bonbu = ds_insuSawon.getColumn(ds_insuSawon.rowposition,'사업단코드');
// 	var jisa  = ds_insuSawon.getColumn(ds_insuSawon.rowposition,'본부코드');
// 	var jijum = ds_insuSawon.getColumn(ds_insuSawon.rowposition,'지점코드');
// 	var team  = ds_insuSawon.getColumn(ds_insuSawon.rowposition,'팀코드');
// 	
// 	if (saCode!=''){ 
// 	Div00.fnc_alert(saCode,bonbu,jisa,jijum,team);
// 	Div00.visible=true;
// 	}
// }

function fnc_popUPSawonInfo(sEmpCode){
	var oArgs = {pv_sEmpCode:sEmpCode};    
    var rtn = comSys.openPopup("Insaorg::SawonRegMain.xfdl", "sawonView_login", oArgs);	
}
function Grid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var sEmpCode = ds_insuSawon.getColumn(ds_insuSawon.rowposition,"사원코드");
	fnc_popUPSawonInfo(sEmpCode); // 팝업...
}




function Div00_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	Div00.visible=false;
}
function fnc_close(){
  
  Div00.visible=false;

}
function ds_ErrCode_onload(obj:Dataset, e:DSLoadEventInfo)
{
	div_search.cbo_YN01.index = 0;
}

function Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
   if(obj.value != 'K')
	div_search.cbo_YN01.index=0;
}

function fn_ExcellDown(obj:Button,  e:ClickEventInfo)
{ 
	gfn_excel_down_form("사원별보험코드현황",Grid00)
}

// 엑셀다운로드 2 => 셋팅된 폼으로 
function gfn_excel_down_form(jeName,gridNam){
	//ExportItem 삭제 방법1
	var nCnt = ExportObject00.clear();

	ExportObject00.exporttype = ExportTypes.EXCEL;
	
	var sheetName = jeName;
	//var sheetName = "테스트";
	
	var fileName = jeName+".xlsx";
	
	ExportObject00.activepagename = sheetName;	
	ExportObject00.exportfilename = fileName;
	
	ExportObject00.exportopenmode = "overwrite";
	var ret = ExportObject00.addExportItem(ExportItemTypes.GRID,  gridNam, sheetName+"!A1" );
	ExportObject00.exporteventtype = "itemrecord";
	ExportObject00.exportuitype = "exportprogress";
	ExportObject00.exportmessageprocess = "%d 항목을 출력중입니다. %d/%d";

	ExportObject00.export();
}
 

//사용인코드 인사반영
function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var nCnt = ds_insuSawon.getCaseCount("CHK == '1'");
	 
	if(nCnt == 0) {
		alert(" 선택된 리스트가 없습니다. !");
		return;
	} 
	
	ds_insuSawon00.enableevent = false;
	ds_insuSawon00.clearData();
	ds_insuSawon00.enableevent = true; 

	comSys.dsFilter(ds_insuSawon,ds_insuSawon00,"CHK == '1'");  // 체크된것만 처리하기위해...
	
	var nCnt_YN = ds_insuSawon00.getCaseCount("사용인코드반영여부 == 'Y' || 처리상태=='비매칭' ");  // 이미 사용인코드가 반영된것여부 체크
	 	
	if(nCnt_YN > 0) {
	    
	    var nCnt_errCode_004 = ds_insuSawon00.getCaseCount("오류코드 != '004' ")
	    
	    if(nCnt_errCode_004 > 0 ){
		   alert("  비매칭이거나(기반영) 및 해촉일자반영건이 안닌건이 있습니다. !");
		   return;
		}
		
		//alert("  비매칭이거나 해촉일자반영건이 안닌건이 있습니다. !");
		//return;c
	}
	
	//alert("  ...사용인코드 반영 작업중....");
	//return;
	 if(confirm("     선택한 사용인코드를 인사정보에 반영 하시겠습니까?", "Question", "question") ) { 
				 
		// 사용인코드 등록...
	    var TrUrl = "DataURL::Jsp/Contract/save_ConExcel.jsp?"+
					 "gbn=89&cnt=0&regSawonCode="  +gv_EmpCode+ 
					 "&cmpNam="    +gv_DB;
         transaction("insaCode",
	               TrUrl,
	               "input=ds_insuSawon00:A", "out_ds=output", "in_var2=2", "fn_callback", true, 0, false );
	 
	  }             
	
}


//오류건 매칭처리
function Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	var errCode = div_search.cbo_YN01.value; 
	if (errCode == ''){
	   alert("   오류코드를 선택하세요! ");
	   return;
	}
	 var workMn   = comSys.transNullToEmpty(div_search.cp_periodCal.getData()[0]);
       workMnV   = workMn.toFormatString("%Y%m");
       
	
	if(confirm("     해당 오류건을 매칭처리 하시겠습니까?", "Question", "question") ) {
      // 사용인코드 등록...
	    var TrUrl = "DataURL::Jsp/Contract/save_ConExcel.jsp?"+
					 "gbn=90&cnt=0&errCode="+errCode+"&wrkDate="+workMnV+"&regSawonCode="+gv_EmpCode+ 
					 "&cmpNam="    +gv_DB;
         transaction("errCode",
	               TrUrl,
	               "input=ds_insuSawon00:A", "out_ds=output", "in_var2=2", "fn_callback", true, 0, false );
		
     }
	   
}


function div_search_edt_nmKorname01_onkeydown(obj:Edit, e:KeyEventInfo)
{
	
	if (e.keycode == 13)	//n == 13 & curFrame == "childframe"
	{
		var n = e.keycode;
		var nameComp = obj;
		
		var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
		if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
  
		gfn_getListPopEmp({
            jumpoCode:sCd_Dept // 점포코드
            ,empName:comSys.transNullToEmpty(obj.value) // 사원명(선택입력)
            ,empCode:"" // 사원코드(선택입력)
            ,posObj:obj // 팝업이 출력될 기준 위치를 설정할 컴퍼넌트
            ,formObj:this // 팝업이 생성될 Form
            // ,width: 300 // 팝업크기 - 가로(선택입력)
            // ,height: 200 // 팝업크기 - 세로(선택입력)
            ,callbackFn:function(ds){ // 콜백함수, 파라미터로 사원정보 데이터셋 리턴
                if(comSys.transNullToEmpty(ds.getColumn(0,"사원코드")) != ""){
                    nameComp.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
                    div_search.edt_SawonCd.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
                    div_search.str_org.value = comSys.transNullToEmpty(ds.getColumn(0,"소속조직명"))
                    fn_search();
                }
                
                return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
            }
        });
	} else{}
}

