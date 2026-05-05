/********************************************************************************
 * Name			: ProductCompareExplain.xfdl
 * Title		: 보험상품 비교,설명 확인서
 * Desc			: 보험상품 비교,설명 확인서 
 * 작성자		: 서정배
 * 작성일		: 2017.03.27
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
	
	// 공통코드 설정
	var param = [
	   {code:"IS01", 	dsName:"ds_wonsusa", selecttype:"S"}
		//,{code:"HU115",	dsName:"ds_status1",	selecttype:"A"		,targetObj:div_search.cbo_status}			// 상태
	];
	
	// 공통코드 가져오기
	gfn_comCode(param);
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal00.setData([thisMonthFirstDate, today]);
	
	// 팀장 아래는 본인것만 조회 되도록 픽스
	switch(gv_AuthCode){
		case "00001":
		case "00002":
		case "00003":
		case "00004":
		case "00005":
		case "00006":
		case "00007":
		case "00008":
		case "00009":
		case "00021":
		case "00022":
		case "00023":
		case "00025":
		case "00027":
		case "00030":
		case "02001":
		case "02003":
		case "04001":
		case "04004":
		case "04007":
		case "05001":
		case "05004":
		case "05007":
			break;
		default:
			div_search.edt_FPemp.value = gv_userId;
			div_search.edt_FPnm.value = gv_userName;
			div_search.btn_recruitFP.enable = false;
			div_search.btn_reset.enable = false;
			ds_input.setColumn(0, "사원코드", gv_userId);
			break;
	}
}  
 
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
/**
 * 조회
 */
function fn_search()
{
	var sCd_Dept =  fn_ogranLastVal(); // 선택한 최종조직코드
	var sDate_S = div_search.cp_periodCal00.getData()[0]; //시작년월
	var sDate_E = div_search.cp_periodCal00.getData()[1]; //종료년월
	var sFPemp = comSys.transNullToEmpty(div_search.edt_FPemp.value);
	var sPrintNo = comSys.transNullToEmpty(div_search.edt_PrintNo.value);
	
	
	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "시작일자", sDate_S);
	ds_input.setColumn(0, "종료일자", sDate_E);
	ds_input.setColumn(0, "사원코드", sFPemp);
	ds_input.setColumn(0, "출력번호", sPrintNo);
	
	trace(sCd_Dept);
	trace(sDate_S);
	trace(sDate_E);
	trace(sFPemp);
	trace(sPrintNo);
	
	fsp_clear();
	fsp_addCSVSearch("contract:ProductCompareExplain_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output" // outDs
		,""// args 
		,"fn_afterSearch"
		,true
		);
}
 
/**
 * 출력
 */
function fn_print(obj:Button,  e:ClickEventInfo)
{
	//this.print(false);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() 
{
 	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel2(Grid00, "","Sheet1",false);   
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
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
 * 선택된 조직 최종값
 */
 function fn_ogranLastVal()
{
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      sDeptCd = '0000000001';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 
 
 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
// 20170327 s 신규
function fn_new(obj:Button,  e:ClickEventInfo)
{
	var sFPemp = div_search.edt_FPemp.value;
	var sFPnm = div_search.edt_FPnm.value;
		
	var oArgs = {pv_sIdx:null, pv_sFPemp:sFPemp, pv_sFPnm:sFPnm};
	
	var rtn = comSys.openPopup("Contract::ProductCompareExplain_p01.xfdl", "ProductCompareExplain_p01", oArgs);
}

function fnc_grd_btn_click(obj:Button,  e:ClickEventInfo)
{
	// 사원검색
	var oArgs = "";
 
    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	
    

	if(!Base.isEmpty(rtn))
	{
		div_search.edt_FPemp.value = rtn[0];
		div_search.edt_FPnm.value = rtn[1];
	} 
}

function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_FPemp.value = "";
	div_search.edt_FPnm.value = "";
}

function Grid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	// 20170329 s e.col이 13보다 작은 부분을 선택했을때만 팝업창을 띄워준다.
	if(e.col < 13){
		var sIdx  = ds_list.getColumn(e.row, "IDX");
		var sRegNoEmp = ds_list.getColumn(e.row, "신청사원코드");
		
		// 본사지원 또는 작성자 본인
		// 20170405 S 지사에서도 열수있도록 요청(박종규 부장님)
		//if(gv_orgAuthCode == "00" || gv_userId == sRegNoEmp){
			var oArgs = {pv_sIdx:sIdx, pv_sFPemp:null, pv_sFPnm:null};

			var rtn = comSys.openPopup("Contract::ProductCompareExplain_p01.xfdl", "ProductCompareExplain_p01", oArgs);
		//}
	}
}

function fn_save(obj:Button,  e:ClickEventInfo)
{
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)){
        comSys.showMsg("I0010","I");
        
        return;
    }
    
	if(comSys.showMsg("C0001","Q"))
	{	
		if(comSys.isDsUpdateChk(ds_list))
		{
			fsp_clear();
			fsp_addSave(
				"contract:ProductCompareExplain_iu"	// insert 
				, "contract:ProductCompareExplain_iu"	// update
				, "contract:ProductCompareExplain_d"	// delete
				, ""								// flag column 명
				, ""								// key sql id
				, 0									// key 증가 값
				, "" 
				, 0 
				, "N"								// 실행타입
			);
				
			// 서버 호출 
			fsp_callService(
				""
				,""
				,"ds_input=ds_list:U"	// inDs
				,""						// outDs
				,""				// args 
				,"fn_afterSave"
				,false
			);
		}
	}
}

function fn_afterSave(ErrorCode, ErrorMsg)
{
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        //trace("SAVE User ErrorMsg="+ErrorMsg);
    }
     else
    {
        comSys.showMsg("I0004","I",["저장"]);
    }
}
