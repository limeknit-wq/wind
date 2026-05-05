/********************************************************************************
 * Name			: FPSuretyInsuranceSearch.xfdl
 * Title		: 재정보증이력조회
 * Desc			: 재정보증이력조회
 * 작성자		: 김진영
 * 작성일		: 2020.04.22
 * 변경사항	: 
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 

 var fv_deptCode  = '0000000000'; // 회사전체..코드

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
			  {code:"IS86", dsName:"ds_IS86",selecttype:"A",targetObj:div_search.cbo_type}
			 ,{code:"IS85", dsName:"ds_IS85",selecttype:"A",targetObj:div_search.cbo_type00}
			 ,{code:"IS87", dsName:"ds_IS87",selecttype:"A",targetObj:div_search.cbo_type01} 		 
		];

		 
		
	//공통코드 가져오기
	gfn_comCode(param);	

	
	// 	// 상위권한자만 사원검색 허용
	if (gv_orgAuthCode == "99"){
       
        div_search.btn_schSawon.enable = false;
        div_search.btn_initSawon.enable = false;
        div_search.edt_sawon_nm.enable = false;
        div_search.edt_sawon_cd.value = gv_userId;
		div_search.edt_sawon_nm.value = gv_userName;
	}

 	
}  
 
 /**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
//	ds_IS85_2.filter("STR_RELATION4 == '서울보증'");

}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
/**
 * 조회
 */
function fn_search()
{

	var sOutds;
	ds_input.clearData();
	var nRow = ds_input.addRow();

	var inType = comSys.transNullToEmpty(div_search.cbo_type00.value); // 가입방식
	var insuType = comSys.transNullToEmpty(div_search.cbo_type01.value); // 보험상태
	var sTarget = comSys.transNullToEmpty(div_search.cp_monthCal_btn01.getData()); // 갱신대상
	var sTGbn = comSys.transNullToEmpty(div_search.chk_gbn.value); //갱신대상사용여부...
	var sSGbn = comSys.transNullToEmpty(div_search.chk_gbn2.value); //갱신대상사용여부...
	var sSawonCd = comSys.transNullToEmpty(div_search.edt_sawon_cd.value); //청구기준년월
	
	var sCd_Dept =  fn_ogranLastVal(); // 선택한 최종조직코드
    if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.

	ds_input.setColumn(nRow,"점포코드",sCd_Dept); 
	ds_input.setColumn(nRow,"갱신대상",sTarget);
	ds_input.setColumn(nRow,"갱신대상사용여부",sTGbn);
	ds_input.setColumn(nRow,"보험상태",insuType); 
	ds_input.setColumn(nRow,"사원코드",sSawonCd);
	ds_input.setColumn(nRow,"보증이력미존재여부",sSGbn);
	ds_input.setColumn(nRow,"가입방식",inType); 
	 
	fsp_clear();
	fsp_addSearch("insaorg:FPSuretyInsurance_03_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output" // outDs
		,""//+" NO_EMP="+empNo+" DOC_TYPE="+gbnType	// args 
		,"fn_afterSearch"
		,true
		);
}


/**
 * 적립금 한도금액 수정
 */
function fn_save()
{	
	
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_list))
	{
		comSys.showMsg("I0010","I"); 
		return;
	}	
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("적립금 한도를 수정하시겠습니까?","Q"))
    {
		
		fsp_clear();
		fsp_addSave(
			  ""	// insert
			, "10.metlife/insaorg:FPSuretyInsurance_IU3"	// update
			, "" // delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입 //프로시저는 N:normal
		);
		// 서버 호출 
		
		
		fsp_callService(
			""
			,""
			,"ds_input=ds_list:U"	// inDs
			,""	// outDs
			,""	//"TABINDEX="+fv_TabGbn	// args 
			,"fn_afterSave"
			,false
		);
	}
}

/**
 * 출력
 */
function fn_print(obj:Button,  e:ClickEventInfo)
{
	this. print(false);
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {

	if(!comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) return;
	
	comSys.exportExcel2(exGrid00, "","Sheet1",false);   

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
        fn_search();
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

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	
	if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
		var formTitle = form.titletext;
		gfn_excel_down_csv(formTitle,ds_list);
	}
}

function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}

/**
 * 사원찾기 / 초기화
 */
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {

			div_search.edt_sawon_cd.value = rtn[0];
			div_search.edt_sawon_nm.value = rtn[1];
		}
    } else {
		div_search.edt_sawon_cd.value = "";
		div_search.edt_sawon_nm.value = "";
    }
}

function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip		= obj.tooltiptext;
	
	if (ckeycode == 13) {
// 		trace("sCd_Dept =="+sCd_Dept);
// 		trace("e.fromreferenceobject.text == "+e.fromreferenceobject.text);
// 		trace("obj == "+obj.name);
// 		trace("this == "+this.name);
// 		trace("Tab00.tabindex == "+Tab00.tabindex);
// 		trace("tooltip == "+tooltip);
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