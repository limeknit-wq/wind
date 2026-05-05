/********************************************************************************
 * Name			: DocumentRnS.xfdl
 * Title		: 문서&우편물 수발현황 내역
 * Desc			: 문서&우편물 수발현황 내역
 * 작성자		: 손혜진
 * 작성일		: 2016.02.03
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sDate;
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
	grd_list.valid = "CD_BRANCH|required^RCV_DATE|required^DOC_CONTENT|required";
	
    div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
 
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
 //조회
function fn_search()
{
	 var sDeptCd = fn_ogranLastVal();
	 
	 
	 ds_input.setColumn(0,"점포코드",sDeptCd); // CD_DEPT 담기
	 ds_input.setColumn(0,"FROM_DATE",div_search.cp_periodCal00.getData()[0]); // FROM_DATE 담기
	 ds_input.setColumn(0,"TO_DATE",div_search.cp_periodCal00.getData()[1]); // TO_DATE 담기
	
	fsp_clear();
	fsp_addSearch("insaorg:DocumentRnS_01_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""	// args 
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
   
   if(!comValid.isValid(grd_list)) return;


   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"insaorg:DocumentRnS_01_iu"	// insert
			, "insaorg:DocumentRnS_01_iu"	// update
			, "insaorg:DocumentRnS_01_d"	// delete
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
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	
	//지점선택필수
	var aData = div_search.exOrg_dept.getData();
	if (Base.isEmpty(aData[2].code))
       {
            alert("등록할 지점을 선택하세요");
            return;
        }
	
        
    // 오늘날짜 가져오기
	var dt = Base.date.strToDate();
	fv_sDate = Base.date.getMaskFormatString(dt, "yyyyMMdd");
	
	//기본값 셋팅
	var nRow = ds_list.addRow();
	ds_list.setColumn(nRow,"CD_BRANCH",aData[2].code);
	ds_list.setColumn(nRow,"점포명",aData[2].data);
	//ds_list.setColumn(nRow,"NM_DEPT",aData[2].data);
	ds_list.setColumn(nRow,"RCV_DATE",fv_sDate);
	
	
}

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_list.rowcount == 0) return;
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;

}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {


if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(grd_list, "","Sheet1",false);   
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

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
        div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
        fn_search();
        
    }
}


// 그리드,점포리스트 콤보 셋팅가져오기
function fnc_getDept(){
	
	var today = Base.date.getDate();
	
	ds_inputExcel.setColumn(0, "점포코드", '0000000001');
	ds_inputExcel.setColumn(0, "직할여부", '');
	ds_inputExcel.setColumn(0, "지역", '');
	ds_inputExcel.setColumn(0, "주소", '');
	ds_inputExcel.setColumn(0, "기준년월",  today.substring(0,6));
   
	fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_Status", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_inputExcel"    // inDs
		,"ds_DeptList=ds_output"	// outDs
		,""	// args 
		,"fn_afterDept"
		,true
		);	
		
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
 
 
 // Excel Upload 함수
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
		fn_afterExcel();
		
	}
    
    this.setWaitCursor(false, true);
    
}

function fn_afterExcel(){

	var sDate = "";

	for (var i=0; i<ds_list.getRowCount(); i++) {
		
		sDate = ds_list.getColumn(i,"RCV_DATE");
		if(!Base.isEmpty(sDate)){
			ds_list.setRowType(i,Dataset.ROWTYPE_INSERT);
		}
	}
	
	ds_list.updatecontrol = true;
}

function fn_afterDept(){
	
	comSys.exportExcel2(Grid00, "문서우편물 수발현황_양식", "Sheet1", false);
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
	fnc_getDept();
}