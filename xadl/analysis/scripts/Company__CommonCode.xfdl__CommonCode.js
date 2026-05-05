/********************************************************************************
 * Name			: BasicCode.xfdl
 * Title		: 코드 등록
 * Desc			: 코드 등록
 * 작성자		: 손혜진
 * 작성일		: 2016.1.29
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 
 //==== 행 추가 수정시 제어하기 위한 변수
 var bMainUpdate = false; 
 var bDetailUpdate = false;
 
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
	grd_list.valid = "CL_CODE|required^NM_CODE|required^NUM_RELATION1|required^NUM_RELATION2|required";
	grd_detail.valid = "CD_CODE|required^NM_CODE|required^NUM_RELATION1|required^NUM_RELATION2|required";
}
	
	

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회 호출
 */
function fn_search()
{
	
	var CAT,gbnCode,gbnName, gbnCDName;
		CAT = comSys.transNullToEmpty(div_search.cbo_sysGbn.value);
		gbnCode = comSys.transNullToEmpty(div_search.edt_gbnCode.value);
		gbnName = comSys.transNullToEmpty(div_search.edt_gbnName.value);
		gbnCDName = comSys.transNullToEmpty(div_search.edt_gbnCDName.value);
	
	
	
	
	
	if(!Base.isEmpty(gbnCDName)){ // 분류코드, 코드명으로 상세정보만 조회하기
	
	
	
	ds_list.deleteAll();
	ds_detail.deleteAll(); 
	
	ds_input.setColumn(0,"MOD","SDT");
	ds_input.setColumn(0,"CL_CODE",gbnCode);
	ds_input.setColumn(0,"NM_CODE",gbnCDName);
	
	
	fsp_clear();
	fsp_addSearch("company:CommonCode_01_s", false); 
	// connect the server 
			fsp_callService(
							 ""
							,""
							,"ds_input=ds_input"	// inDs
							,"ds_detail=ds_output"	// outDs
							,""//"MOD=DT CL_CODE="+gbnCode+" NM_CODE="+gbnCDName	// args 
							,"fn_afterSearch" //---- 콜백
							,true);	
	
	}else{ //시스템분류, 분류코드, 분류명으로 분류 조회
	
		ds_input.setColumn(0,"MOD","M");
		ds_input.setColumn(0,"CAT",CAT);
		ds_input.setColumn(0,"CL_CODE",gbnCode);
		ds_input.setColumn(0,"NM_CODE",gbnName);
	
		fsp_clear();
		fsp_addSearch("company:CommonCode_01_s", false); 
		// connect the server 
	
			fsp_callService(
							 ""
							,""
							,"ds_input=ds_input"	// inDs
							,"ds_list=ds_output"	// outDs
							,""//"MOD=M CAT="+CAT+" CL_CODE="+gbnCode+" NM_CODE="+gbnName	// args 
							,"fn_afterSearch" //---- 콜백
							,true);			
							}
}


/**
 * 저장 호출
 */
function fn_save()
{	
   
    var sProcGbn = "";
    var sDsGbn = "";
    
    //==== 데이터셋 구분해주기
    if(comSys.isDsUpdateChk(ds_list))
    {	
        sProcGbn = "main";
        sDsGbn	= "M";
        
         if(!comValid.isValid(grd_list)) return;

        
    }
	else if(comSys.isDsUpdateChk(ds_detail))
	{	
		sProcGbn = "detail";
		sDsGbn	= "DT";
		
		if(!comValid.isValid(grd_detail)) return;
		
	}
   
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(Base.isEmpty(sProcGbn))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    
    //밸리데이션 체크

  
  
   
    
    var sInds = (sProcGbn == "main") ? "ds_input=ds_list:U" : "ds_input=ds_detail:U";    //== 데이터셋 구분해서 넣기
   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fn_btn_enable();
		
		fsp_clear();
		fsp_addSave(
			"company:CommonCode_01_i"	// insert
			, "company:CommonCode_01_u"	// update
			, "company:CommonCode_01_d"	// delete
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
			,sInds 	// inDs
			,""	// outDs
			,"gbn="+sDsGbn	// args 
			,"fn_afterSave"
			,false
		);
		
		 
		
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
								// ----------------- 그리드위 조회건수 표시
	sta_gridListCnt00.text = comSys.getGridRowCntText(ds_detail);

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
        
        bMainUpdate = false; 
		bDetailUpdate = false;
			
      
    }
    

}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
// 행 추가, 삭제 버튼 사용가능하게 해주기
function fn_btn_enable()
{	
	
    if(comSys.isDsUpdateChk(ds_list))
    {
        btn_03.enable = true;
		btn_04.enable = true;
        
    }
    
	if(comSys.isDsUpdateChk(ds_detail))
	{	
		btn_01.enable = true;
		btn_02.enable = true;
	}
}



function fn_enterSearch(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13){
		fn_search();
	}
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/


/**
 * grd_list 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	//if(ds_list.rowcount == 0) return;
	if(!comValid.isValid(grd_list)) return;
	
	var nRow = ds_list.addRow();
	ds_list.setColumn(nRow,"CD_CODE","*");
	ds_list.setColumn(nRow,"NUM_RELATION1","0");
	ds_list.setColumn(nRow,"NUM_RELATION2","0");
	bMainUpdate = true;
	
	// 상세정보 행추가, 삭제 제어
	btn_03.enable = false;
	btn_04.enable = false;

}

/**
 * grd_detail 행추가
 */
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{	
	//if(ds_detail.rowcount == 0) return;
	if(!comValid.isValid(grd_detail)) return;

	var nRow = ds_detail.addRow();
	ds_detail.setColumn(nRow,"CL_CODE",ds_list.getColumn(ds_list.rowposition,"CL_CODE"));
	ds_detail.setColumn(nRow,"NUM_RELATION1",0);
	ds_detail.setColumn(nRow,"NUM_RELATION2",0);
	
	
	bDetailUpdate = true;
	
	// 분류 행추가, 삭제 제어
	btn_01.enable = false;
	btn_02.enable = false;
}

/**
 * 상세조회하기
 */
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
   
    if(obj.getRowType(e.row) == Dataset.ROWTYPE_INSERT) return;
    
	var nRow = ds_list.getColumn(ds_list.rowposition,"CL_CODE");
	
	ds_input.setColumn(0,"MOD","DT");
	ds_input.setColumn(0,"CL_CODE",nRow);
	ds_input.setColumn(0,"NM_CODE","");
	
    
	fsp_clear();
	fsp_addSearch("company:CommonCode_01_s", false);  // fsp_addSearch는 주로 조회할때 사용
	// connect the server 
	
			fsp_callService("",""
							,"ds_input=ds_input"	// inDs
							,"ds_detail=ds_output"	// outDs
							,""//"MOD=DT CL_CODE="+nRow	// args 
							,"fn_afterSearch" //---- 콜백
							,true);	
}

/**
 * 분류 행 삭제하기
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_list.rowcount == 0) return;
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;

	// 상세 행추가, 삭제 제어
	btn_03.enable = true;
	btn_04.enable = true;
	
	
	bMainUpdate = false; 

	
	

}

/**
 * 상세 행 삭제하기
 */
function btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_detail.rowcount == 0) return;
	ds_detail.enableevent = false;
	ds_detail.deleteRow(ds_detail.rowposition);
	ds_detail.enableevent = true;
	
	// 분류 행추가, 삭제 제어
	btn_01.enable = true;
	btn_02.enable = true;
	
	bDetailUpdate = false;

}





/**
 * 상세 행 추가or 수정시 제어
 */
function ds_list_canrowposchange(obj:Dataset, e:DSRowPosChangeEventInfo)
{	
	var gbnCDName = comSys.transNullToEmpty(div_search.edt_gbnCDName.value);
	if(Base.isEmpty(gbnCDName)&&comSys.isDsUpdateChk(ds_detail)==true){ 
		alert("        수정중 상세로 이동 불가 ");
		return false;
	}
	
}

/**
 * 메인 행 추가 or 수정시 제어
 */
function ds_detail_canrowposchange(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	var gbnCDName = comSys.transNullToEmpty(div_search.edt_gbnCDName.value);
	if(Base.isEmpty(gbnCDName)&&comSys.isDsUpdateChk(ds_list)==true){ 
		alert("        수정중 분류로 이동 불가 ");
		return false;
	}
	
}



/**
 * 코드명으로 검색할 시 분류명 입력 제어
 */
function div_search_edt_gbnCDName_oneditclick(obj:Edit,  e:EditClickEventInfo)
{
	div_search.edt_gbnCode.value = "";
	div_search.edt_gbnName.value = "";
	div_search.edt_gbnName.enable = false;
	div_search.edt_gbnCode.enable = false;
	
}

function div_search_edt_gbnCDName_onkillfocus(obj:Edit, e:KillFocusEventInfo)
{
	div_search.edt_gbnName.enable = true;
	div_search.edt_gbnCode.enable = true;
}


/**
 * 분류명으로 검색할 시 코드명 입력 제어
 */

function div_search_edt_gbnName_oneditclick(obj:Edit,  e:EditClickEventInfo)
{
	div_search.edt_gbnCDName.value = "";
	div_search.edt_gbnCDName.enable = false;
	
}

function div_search_edt_gbnName_onkillfocus(obj:Edit, e:KillFocusEventInfo)
{
	div_search.edt_gbnCDName.enable = true;
}

function div_search_edt_gbnCode_oneditclick(obj:Edit,  e:EditClickEventInfo)
{
	div_search.edt_gbnCDName.value = "";
}

/**
 * 시스템분류 선택시 상세정보 초기화
 */
function div_search_cbo_sysGbn_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	ds_detail.deleteAll();
}


// 분류 데이터 변경 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

// 상세정보 데이터 변경 시
function ds_detail_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt00.text = comSys.getGridRowCntText(obj);
}
