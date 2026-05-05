/********************************************************************************
 * Name			: PayStandardSetPgm_D_3.xfdl
 * Title		: 지급기준 환경설정(본사) - 월별 K율
 * Desc			: 지급기준 환경설정(본사) - 월별 K율
 * 작성자		: S.H.J
 * 작성일		: 2016.3.18
 * 변경사항	:  
 
 행추가 어떻게 할건지...
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sAuth = comSys.getUserInfo("CD_AUTHORITY");
 
 var fv_sCdDept = "";
 var fv_deptLevel = 1;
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
	
	//공통코드 설정
	/*
	var param = [ 	        
 	        {code:"IS01", dsName:"ds_IS01",  selecttype:"A",targetObj:div_search_D3.cbo_Insure}
 	        ,{code:"IS01", dsName:"ds_IS01_1", targetObj:exGrid00 ,bindcolumn:"보험사코드",edit:"false"}
 	        ,{code:"IS22", dsName:"ds_IS22" ,targetObj:exGrid00 ,bindcolumn:"보종코드",edit:"false"}
		];		
	
	//공통코드 가져오기
	gfn_comCode(param);
	*/
	
	fn_getDuty();  //직책코드 조회
	
	// 기본적으로 현재년월 셋팅.//////////////////////
    //div_search_D3.cp_monthCal00.setData(gv_LastMonth);  //전월
    /////////////////////////////////////////////////
    
    //fn_setControlDisplay(); //2019.06.14 김정기 주석처리
    
    /*
    //Excel2받기 권한설정
	 if (div_search_D3.btn_excel.visible == true){
	     div_search_D3.Button00.visible = true;
	 }
	 else {
	     div_search_D3.Button00.visible = false;
	 }
	*/
	div_search_D3.cbo_CommissionGbn.index = 0;		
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
	var sDate = div_search_D3.cp_monthCal00.getData();
	var sComcd  = comSys.transNullToEmpty(div_search_D3.cbo_CommissionGbn.value); 	
	var sDutycd = comSys.transNullToEmpty(div_search_D3.cbo_DutyGbn.value); 	
	
	//var sDeptCd = fn_ogranLastVal();
    var sDeptCd = fv_deptCode; //  "0000000001"; // 회사전체..코드

	ds_input.setColumn(0,"gbn","F4");
	ds_input.setColumn(0,"CD_DEPT",sDeptCd);
    ds_input.setColumn(0,"수수료코드",sComcd);   //수수료구분
    ds_input.setColumn(0,"지급구분",sDutycd);    //직책구분
	ds_input.setColumn(0,"YYMM",sDate);
		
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
    var Chk_ComCD = "";
    var Chk_DutyCD = "";
        
     //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");        
        return;
    }
    
    //밸리데이션 체크   
    if(!comValid.isValid(exGrid00)) return;
   
    for (var i = 0; i < ds_list.rowcount; i++)
    {
		Chk_ComCD  = ds_list.getColumn(i,"수수료코드");
		Chk_DutyCD = ds_list.getColumn(i,"직책코드");
				
		if (Chk_ComCD == "" || Chk_DutyCD == "") {
		   comSys.showMsg("[수수료종류 / 직책구분]을 선택하지 않았습니다. 선택하십시오.","I"); 
		   return;
		}
    }
      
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
			, 0	    // key 증가 값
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
			,"gbn=F4"	// args 
			,"fn_afterSave"
			,false
		);
	}
}

/**
 * 지급율 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{   
    var sDate = div_search_D3.cp_monthCal00.getData();
    var sComCD = comSys.transNullToEmpty(div_search_D3.cbo_CommissionGbn.value);
    var sComNM = comSys.transNullToEmpty(div_search_D3.cbo_CommissionGbn.text);

    var sDutyCD = comSys.transNullToEmpty(div_search_D3.cbo_DutyGbn.value);
    var sDutyNM = comSys.transNullToEmpty(div_search_D3.cbo_DutyGbn.text);
        
    //var sDeptCd = fn_ogranLastVal();    
    var sDeptCd = fv_deptCode; //  "0000000001"; // 회사전체..코드
    var nRow;
    
    /*
    var aData = div_search_D3.exOrg_dept.getData(); //본부값
	
	//본부선택필수
	if (Base.isEmpty(aData[1].code)){
		//alert("등록할 지점을 선택하세요");
		//return;
		
		trace('bonbu : '+aData[1].code);
	}
    */
        
    if (sComCD == '' || sComCD == 'A')
    {
		alert("등록할 [수수료종류]를 선택하세요");
        return;
    }
    if (sDutyCD == '' || sDutyCD == 'A')
    {
		alert("등록할 [직책구분]을 선택하세요");
        return;
    }    
        
    //MFS GA : 기본값 fv_deptCode  = "0000000001"; // 회사전체..코드
	nRow = ds_list.addRow(); 
	ds_list.setColumn(nRow,"일련번호","");	
	ds_list.setColumn(nRow,"점포코드",fv_deptCode);   //Default Value
	ds_list.setColumn(nRow,"적용년월시작",sDate);
	ds_list.setColumn(nRow,"적용년월종료","999912");
	ds_list.setColumn(nRow,"수수료코드",sComCD);  //수수료코드
	ds_list.setColumn(nRow,"직책코드",sDutyCD);  //직책코드
	ds_list.setColumn(nRow,"업적구간시작",0);
	ds_list.setColumn(nRow,"업적구간종료",0);
	ds_list.setColumn(nRow,"지급율",0.00);	    
	ds_list.setColumn(nRow,"본부명","메트라이프 금융서비스(주)");  //Default Value	
	ds_list.setColumn(nRow,"수수료명",sComNM);
	ds_list.setColumn(nRow,"직책명",sDutyNM);
	
	ds_list.rowposition = nRow;  
}


/**
 * 지급율 행삭제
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
	
	ds_list.setColumn(nRow,"일련번호","");
	ds_list.setColumn(nRow,"변경여부","T");	
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {

if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, "","Sheet1",false);   
   }

}

/**
 * 자료생성
 */
/*
//해당 화면에서 사용하지 않음. 
function fn_Batch() {

	var sDate = div_search_D3.cp_monthCal00.getData();
		
	fsp_clear();
	fsp_addSingle("pay:PayStandardSetPgm_Batch", "", 0, "", "B");
		
	// 서버 호출 
	fsp_callService(
		""
		,""
		,""	//ds_input=ds_input:U"	// inDs
		,""	// outDs
		,"MOD=F4 DT_REORG="+sDate+ " NO_REGIST="+gv_userId // args 
		,"fn_afterSave"
		,false
	);
}
*/

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	
	//var aData = div_search_D3.exOrg_dept_D3.getData();
	var aData = fv_deptCode; //  "0000000001"; // 회사전체..코드
	
	/*
	if(Base.isEmpty(aData[0].code) && ds_list.rowcount == 0)
	{
			//저장하시겠습니까 질의
		if(comSys.showMsg("자료가 존재하지 않습니다. \n\n 새로 생성하시겠습니까?","Q"))
		{	
			fn_Batch();
		}
	}
	*/
}

function fn_afterSearch_Duty(ErrorCode, ErrorMsg)
{	
	div_search_D3.cbo_DutyGbn.index = 0;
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
 * 직책코드 가져오기
 * 독립(00032),일반(00027),CM(00030),Mentee(00025),Mentor(00023),MP(00021)
 */
function fn_getDuty(){

    fsp_clear();
	fsp_addSearch("10.metlife/pay:PayStandardSetPgm_Duty_s", false);
	
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_Duty=ds_output" // outDs
		,""	// args 
		,"fn_afterSearch_Duty"
		,true
	);   	 
}

/**
 * 선택된 조직 최종값
 */
 function fn_ogranLastVal()
{
   //var aData = div_search_D3.exOrg_dept_D3.getData();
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
 
// //화면 컨트롤 표시권한 설정//2019.06.14 김정기 주석처리
// function fn_setControlDisplay()
// {
// 	//trace(gv_userId);
// 	// 관리자만 수정 가능
// 	if (gv_userId == 'ADMIN' || gv_userId == 'admin')
// 	{
// 		btn_add.visible = true;
// 		btn_del.visible = true;
// 		btn_copy.visible = true;
// 		div_search_D3.btn_save.visible = true;
// 		div_search_D3.btn_search.position2 = "absolute r:93px w:42px t:9px h:23px";		
// 	}
// 	else 
// 	{
// 		btn_add.visible = false;
// 		btn_del.visible = false;
// 		btn_copy.visible = false;
// 		div_search_D3.btn_save.visible = false;
// 		div_search_D3.btn_search.position2 = "absolute r:48px w:42px t:9px h:23px";
// 	}
// }

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/


function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrid00;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}
