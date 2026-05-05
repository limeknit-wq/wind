/********************************************************************************
 * Name			: InsureCommunicationNetwork.xfdl
 * Title		: 원수사 점포코드/원수사 담당자
 * Desc			: 원수사 점포코드/원수사 담당자
 * 작성자		: S.H.J
 * 작성일		: 2016.06.10
 * 변경사항	:  
	
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_deptLevel = 3;

var fv_orgAuthCode = gv_orgAuthCode;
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
					{code:"IS01", dsName:"ds_IS01", selecttype:"A", targetObj:div_search.cbo_insure}
 
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
 
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	// 그리드,점포리스트 콤보 셋팅가져오기
    fnc_getDept(); 
    
    ds_IS01.updateSortGroup("S:+NO_SORT");	
    
    fn_ExcelData();
    
    //보험사코드
    fn_InsureSearch();
    
    //Excel2 다운 권한설정
    if (fv_btnYN_excel =='T'){
		div_search.Button00.visible = true;
	}
	else {
		div_search.Button00.visible = false;
	}
 
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{

}

/**
 * 보험사 코드 불러오기
 */
function fn_InsureSearch(){
	fsp_clear();
	fsp_addSearch("common:Insure_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_insureCD=ds_output"	// outDs
		,"MOD=A"// args 
		,""
		,true
		);
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
 /**
 * 조회
 */
function fn_search()
{
	var sDeptCd = fn_ogranLastVal();
	var	sInsure = comSys.transNullToEmpty(div_search.cbo_insure.value);
	
	ds_input.setColumn(0,"점포코드",sDeptCd);
	ds_input.setColumn(0,"보험사코드",sInsure);
	

		fsp_clear();
		fsp_addSearch("insaorg:InsureCommunicationNetwork_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_list=ds_output"	// outDs
			,""// args 
			,"fn_afterSearch"
			,true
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
			"insaorg:InsureCommunicationNetwork_u"	// insert
			, "insaorg:InsureCommunicationNetwork_u"	// update
			, ""	// delete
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


 /**
 * 출력
 */

function fn_print()
{
this. print(false);
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {


if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, "","Sheet1",false);   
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

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
	
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
       // div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
        fn_search();
    }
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
 
/**
 * Excel Upload 함수
 */ 
function fnc_exUpload(upObj:Dataset) {
	
	upObj.clearData();
	upObj.deleteAll();

	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
    
    if(upObj.rowcount > 0) {
		ds_list.updatecontrol = false;
		//fv_saveBtn.enable = true;
		fn_excelMatching();
	}
    
    this.setWaitCursor(false, true);
    
}


/**
 * 엑셀 콜백
 */
function fn_excelMatching()
{	
	var sInsure ="";
	
	for (var i=0; i<ds_list.getRowCount(); i++) {
	
	 sInsure = comSys.transNullToEmpty(ds_list.getColumn(i,"보험사코드"));
		
		if(!Base.isEmpty(sInsure)){

			ds_list.setRowType(i,Dataset.ROWTYPE_INSERT);
			
			ds_insureInfo.filter( "보험사명 == '" + ds_list.getColumn(i,"보험사코드") + "'" );
			
			ds_list.setColumn(i,"보험사코드",ds_insureInfo.getColumn(0,"보험사코드"));
                   
		}
	}
	
	ds_list.updatecontrol = true;
 
}



/**
 * 엑셀 매칭 데이터
 */ 
function fn_ExcelData(){
	
 
	fsp_clear();
	fsp_addSearch("insaorg:InsureCommunicationNetwork_excel", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_insureInfo=ds_output2"	// outDs
		,""// args 
		,""
		,true   //isErrorNotCall
 
	);
	
	
}

// 그리드,점포리스트 콤보 셋팅가져오기


function fnc_getDept(){
	
	
	var today = Base.date.getDate();
	
	ds_inputExcel.setColumn(0, "점포코드", '0000000001');
	ds_inputExcel.setColumn(0, "직할여부", '');
	ds_inputExcel.setColumn(0, "지역", '');
	ds_inputExcel.setColumn(0, "주소", '');
	ds_inputExcel.setColumn(0, "기준년월",  today.substring(0,6));
	ds_inputExcel.setColumn(0, "점포명", '');
   
	fsp_clear();
	fsp_addSearch("insaorg:InsureCommunicationNetwork_s2", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_inputExcel"    // inDs
		,"ds_DeptList=ds_output"	// outDs
		,""	// args 
		,""
		,true
		);
	
 
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 엑셀 업로드
 */

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	
	fnc_exUpload(ds_list);
}

/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(Grid00, "보험사담당자_양식", "Sheet1", false);
}

/**
 * 그리드 보험사 콤보 선택시 제어
 */
function exGrid00_ondropdown(obj:Grid, e:GridEditEventInfo)
{
	if(e.col == 4){
		ds_insureCD.filter("YN_USE == 'T'");
	}
}

function exGrid00_oncloseup(obj:Grid, e:GridEditEventInfo)
{
	if(e.col == 4){
		ds_insureCD.filter("");
	}
}

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrid00;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}

