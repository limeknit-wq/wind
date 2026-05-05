/********************************************************************************
 * Name			: PayStandardSetPgm_B_3.xfdl
 * Title		: 지급기준 환경설정(본사) - 미유지 환수율
 * Desc			: 지급기준 환경설정(본사) - 미유지 환수율
 * 작성자		: S.H.J
 * 작성일		: 2016.3.18
 * 변경사항	:  
 
 
자료생성 어떻게 할건지...
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_deptLevel = 1;
 var fv_sAuth = comSys.getUserInfo("CD_AUTHORITY");
 var fv_deptCode  = "0000000001"; // 회사전체..코드
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	//밸리데이션 설정	
	//div_search_B3.exOrg_dept_B3.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	//공통코드 설정
	var param = [ 	        
 	        {code:"IS01", dsName:"ds_IS01",  selecttype:"A",targetObj:div_search_B3.cbo_Insure}
 	        ,{code:"IS01", dsName:"ds_IS01_1", targetObj:exGrid00,bindcolumn:"ISRCORPCD",edit:"false"}
 	        ,{code:"IS22", dsName:"ds_IS22" ,targetObj:exGrid00 ,bindcolumn:"BOJONG_CODE",edit:"false"}
		];
	
	//공통코드 가져오기
	gfn_comCode(param);
	
	// 기본적으로 현재년월 셋팅.//////////////////////
    //div_search_B3.cp_monthCal00.setData(gv_LastMonth);  //전월
    /////////////////////////////////////////////////
    	
	fn_dept();
	
// 	// 조회,저장 버튼 툴팁 설정	///////////////////////////
// 	div_search_B3.btn_search.tooltiptext = "조회(F2)";//2019.06.14 김정기 주석처리
// 	div_search_B3.btn_save.tooltiptext = "저장(F9)";
// 	////////////////////////////////////////////////////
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
	//var sDeptCd = fn_ogranLastVal();
	var sDeptCd = fv_deptCode; //  "0000000001"; // 회사전체..코드
	
    var sDate = div_search_B3.cp_monthCal00.getData(); 	
	var sIScd = comSys.transNullToEmpty(div_search_B3.cbo_Insure.value); 
	//var sFilter = comSys.transNullToEmpty(div_search.edt_filter.value);  
	
     ds_input.setColumn(0,"gbn","B3");
     ds_input.setColumn(0,"CD_DEPT",sDeptCd);
     ds_input.setColumn(0,"ISRCORPCD",sIScd);
     ds_input.setColumn(0,"YYMM",sDate);
    // ds_input.setColumn(0,"GB_FILTER",sFilter);
     
	fsp_clear();
	fsp_addSearch("10.metlife/pay:PayStandardSetPgm_s", false);
  
	//connect server
	fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_list=ds_output"	// outDs
			,""
			,"fn_afterSearch"
			,true   //isErrorNotCall
		);
}

/**
 * 저장 호출
 */
function fn_save()
{	
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");
        return;
    }
    
    //밸리데이션 체크   
    if(!comValid.isValid(exGrid00)) return;
   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"10.metlife/pay:PayStandardSetPgm_iu"	// insert
			, "10.metlife/pay:PayStandardSetPgm_iu"	// update
			, "10.metlife/pay:PayStandardSetPgm_d"	// delete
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
			,"gbn=B3"	// args 
			,"fn_afterSave"
			,false
		);
	}
}

/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	
    var dISR = div_search_B3.cbo_Insure.value;
    
    if (dISR == '')
    {
		alert("등록할 보험사를 선택하세요");
        return;
    }
    
    //지점선택필수
  	//var aData = fn_ogranLastVal();
  	var aData = fv_deptCode; //  "0000000001"; // 회사전체..코드
  	
//  	
// 	if (!Base.isEmpty(aData[0].code)&&Base.isEmpty(aData[2].code))
//        {
//             alert("등록할 지점을 선택하세요");
//             return;
//         }
    
	var nRow;
	nRow = ds_list.addRow();	
	
	if(Base.isEmpty(aData))
	{
		ds_list.setColumn(nRow,"CD_DEPT","0000000001");
	}
	
	if(!Base.isEmpty(aData))
	{
		ds_list.setColumn(nRow,"CD_DEPT",aData);
	}
	
	ds_list.setColumn(nRow,"ISRCORPCD", div_search_B3.cbo_Insure.value);

	ds_list.setColumn(nRow,"RATE01",0);
	ds_list.setColumn(nRow,"RATE02",0);
	ds_list.setColumn(nRow,"RATE03",0);
	ds_list.setColumn(nRow,"RATE04",0);
	ds_list.setColumn(nRow,"RATE05",0);
	ds_list.setColumn(nRow,"RATE06",0);
	ds_list.setColumn(nRow,"RATE07",0);
	ds_list.setColumn(nRow,"RATE08",0);
	ds_list.setColumn(nRow,"RATE09",0);
	ds_list.setColumn(nRow,"RATE10",0);
	ds_list.setColumn(nRow,"RATE11",0);
	ds_list.setColumn(nRow,"RATE12",0);
	ds_list.setColumn(nRow,"RATE13",0);
	ds_list.setColumn(nRow,"RATE14",0);
	ds_list.setColumn(nRow,"RATE15",0);
	ds_list.setColumn(nRow,"RATE16",0);
	ds_list.setColumn(nRow,"RATE17",0);
	ds_list.setColumn(nRow,"RATE18",0);
	ds_list.setColumn(nRow,"RATE19",0);
	ds_list.setColumn(nRow,"RATE20",0);
	ds_list.setColumn(nRow,"RATE21",0);
	ds_list.setColumn(nRow,"RATE22",0);
	ds_list.setColumn(nRow,"RATE23",0);
	ds_list.setColumn(nRow,"RATE24",0);
	ds_list.setColumn(nRow,"RATE25",0);
	ds_list.setColumn(nRow,"RATE26",0);
	ds_list.setColumn(nRow,"RATE27",0);
	ds_list.setColumn(nRow,"RATE28",0);
	ds_list.setColumn(nRow,"RATE29",0);
	ds_list.setColumn(nRow,"RATE30",0);
	ds_list.setColumn(nRow,"RATE31",0);
	ds_list.setColumn(nRow,"RATE32",0);
	ds_list.setColumn(nRow,"RATE33",0);
	ds_list.setColumn(nRow,"RATE34",0);
	ds_list.setColumn(nRow,"RATE35",0);
	ds_list.setColumn(nRow,"RATE36",0);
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

/**
 * 행복사
 */
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	
	if (ds_list.rowcount == 0)
        {
            alert("복사할 행이 없습니다.")
            return;
        }	
    var rRow = ds_list.rowposition;  // 현재위치  
	var nRow = rRow + 1;		     // 복사할위치
	ds_list.insertRow(nRow);	
	ds_list.copyRow(nRow,ds_list,rRow);     
	ds_list.rowposition = nRow;   
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, "","Sheet1",false);   
   }
}

function fn_dept()
{
	fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_All", false);
	
	// connect the server 
	fsp_callService(
		""
		,""
		,""   					// inDs
		,"ds_dept=ds_output1"	// outDs
		,"사용여부=Y"			// args 
		,"fn_afterSearch1"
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
	sta_gridListCnt00.text = comSys.getGridRowCntText(ds_list);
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

function fn_afterSearch1(ErrorCode, ErrorMsg)
{
		//trace();
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

/**
 * 선택된 조직 최종값
 */
 function fn_ogranLastVal()
{
   //var aData = div_search_B3.exOrg_dept_B3.getData();
   var aData = fv_deptCode; //  "0000000001"; // 회사전체..코드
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
 
 
//펑션키 F2, F9
function fn_onkeydown(obj:Form, e:KeyEventInfo)
{
	//trace(e.keycode);
	
	if (e.keycode == '120' && div_search_B3.btn_save.visible == true ){				//F9
		fn_save();
	}
	else if (e.keycode == '113' && div_search_B3.btn_search.visible == true ){		//F2
		fn_search();
	}
}

