/********************************************************************************
 * Name			: MainInsuranceProductsPgm.xfdl
 * Title		: 원수사별주력상품등록 
 * Desc			: 원수사별주력상품등록 
 * 작성자		: S.H.J
 * 작성일		: 2016.09.27
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_viewMode; // 팝업창 뜰때 뷰모드 설정
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
 
	
	if(pv_menuId == "MN220204" || pv_menuId == "MN020310"){ // 원수사별 주력상품 등록
	
		//밸리데이션 설정
		div_detail.edt_cdProgram.valid = "required";
		div_detail.edt_nmProgram.valid = "required";
		div_detail.cbo_cdProgramGbn.valid = "required";
		div_detail.mae_noDisplay.valid = "required";
		div_detail.edt_noLevel.valid = "required,max:4";
		
		//팝업창 뷰모드 설정
		fv_viewMode = false;
		
		//공통코드 설정
		var param = [
		
		
				 {code:"IS137", dsName:"ds_IS137",targetObj:grd_list,bindcolumn:"폴더구분",edit:"false"}
				 ,{code:"IS137", dsName:"ds_IS137_1",targetObj:div_detail.cbo_cdProgramGbn}
				  
			];
			
		//공통코드 가져오기
		gfn_comCode(param);	
		
		grd_list.deleteContentsCol(1);
		grd_list.deleteContentsCol(1);
	}	
	else if(pv_menuId == "MN220205" || pv_menuId == "MN020311"){ // 원수사별 주력상품 목록 
		
		fv_viewMode = true;
		grd_list.position2 = "absolute l:1 r:1 t:80 b:1";
		Div00.visible = false;
		div_detail.visible = false;
		grd_list.deleteContentsCol(3);
		grd_list.deleteContentsCol(3);
		grd_list.deleteContentsCol(3);
		grd_list.deleteContentsCol(3);
		grd_list.deleteContentsCol(3);
		grd_list.deleteContentsCol(3);
		div_search.sta_cdParentSearch.text = "원수사별 주력상품 목록"; 
		div_search.edt_ItemNM.visible = false;
		
		fn_dataSearch("L");  
		
		
	}

	
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	fn_dataSearch("L");   
}
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 리스트 조회 
 */
function fn_search()
{
	fn_dataSearch("L");   
}

/**
 * 조회
 */
function fn_dataSearch(sMOD)
{
	var sDsGbn = "";
	var sNM_Item = "";
   
   switch(sMOD){
	case "F":
		sDsGbn = "ds_cdParent=ds_output_MIP_1";
		break;
	case "L":
		sDsGbn = "ds_list=ds_output_MIP_1";
		sNM_Item = comSys.transNullToEmpty(div_search.edt_ItemNM.value);
		break;
   }
	
	ds_input.setColumn(0,"상품명",sNM_Item);
	ds_input.setColumn(0,"상품분류코드","");
	
	fsp_clear();
	fsp_addSearch("community:MainInsuranceProductsPgm_s", false);
	
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input_MIP=ds_input"	// inDs
		,sDsGbn	// outDs
		,"MOD="+sMOD+" 파일조회여부=F"  	// args 
		,"fn_afterSearch"
		,true
		,false
		,false
		,true
	);    
}

/**
 * 저장 호출
 */
function fn_save()
{
    //데이터셋의 데이터가 없으면 취소
    if(ds_list.rowcount == 0) return;
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    //밸리데이션 체크
    if(!comValid.isValid(div_detail)) return;
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"community:MainInsuranceProductsPgm_i"	// insert
			, "community:MainInsuranceProductsPgm_u"	// update
			, "community:MainInsuranceProductsPgm_d"	// delete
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
			,"ds_input_MIP=ds_list:U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}
}

/**
 * 행삽입
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_list.rowcount == 0) return;
	
	if(!comValid.isValid(div_detail)) return;
	
	var nRow = ds_list.rowposition+1;
	var noLevel = ds_list.getColumn(ds_list.rowposition,"트리레벨");
	ds_list.insertRow(nRow);
	ds_list.setColumn(nRow,"트리레벨",noLevel);
	ds_list.setColumn(nRow,"사용유무","0");
	//ds_list.setColumn(nRow,"REG_NOEMP",gv_userId);
	
	ds_list.rowposition = nRow;
	
}

/**
 * 행추가
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
    //if(ds_list.rowcount == 0) return;
	
	if(!comValid.isValid(div_detail)) return;
	
	var nRow = ds_list.addRow();
	
	ds_list.rowposition = nRow;	
}

/**
 * 행삭제
 */
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	
    if(ds_list.rowcount == 0) return;
 
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
	
	
	
}

/**
 * 행복사
 */
function btn_04_onclick(obj:Button,  e:ClickEventInfo)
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
	
	// 20170309 s 행복사 시 값을 수정할 수 있도록 한다.
	div_detail.edt_cdProgram.enable = true;
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg, TrId) 
{
	if(TrId == "L"){
		Div00.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
		//상위코드 조회
		fn_dataSearch("F");
    }
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
    if(ErrorCode < 0)
    {
        comSys.showMsg("E0002","W",["저장"]);
    }
    else
    {
        comSys.showMsg("I0004","I");
        fn_search("L");
    }
}



/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if(obj.value=='1'){
	   grd_list.treeinitstatus= "expand,all"; 
	} // 접기
	else {
	   grd_list.treeinitstatus= "collapse,all";
	   grd_list.setTreeStatus(0,true);
	}
}
/**
* ENTER키로 조회
*/
function div_search_edt_ItemNM_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13){
		fn_search();
	}
}

/**
* 주력상품 등록
*/
function fn_openDetailpop()
{
    if(!comValid.isValid(div_detail)) return;
    
	var sCD_Item = ds_list.getColumn(ds_list.rowposition,"상품분류코드");
  	var sNM_Item = ds_list.getColumn(ds_list.rowposition,"상품분류명");
  	var sYN = "F";
  	
  	if(ds_list.getRowType(ds_list.rowposition) == Dataset.ROWTYPE_INSERT)
	{
		sYN = "T";
	}
  	

  	ds_copy.copyRow(0,ds_list,ds_list.rowposition);
  	
//   	var sOption = "";
//   	switch(pv_menuId){
// 		case "MN020304":
// 			sOption = "resizable=true"; 
// 			break;
// 		case "MN020305":
// 			sOption = "autosize=false,width=1200,height=838,resizable=true"; 
// 			break;
//   	}

	var oArgs = {pv_CdItem: sCD_Item,
				 pv_DataSet: ds_copy,
				 pv_viewMode: fv_viewMode
	             };  
	             
	             
	
	 
    var rtn = comSys.openPopup("Community::MainInsuranceProductsPgm_p01.xfdl", "MainInsuranceProductsPgm_p01", oArgs, "autosize=false,width=1200,height=838,resizable=true");	
       
 }
 
/**
* 주력상품 등록버튼
*/
function div_detail_btn_reg_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_openDetailpop();
}

/**
* 주력상품 클릭시..
*/
function grd_list_oncellclick(obj:Grid, e:GridClickEventInfo)
{	
  
	if(ds_list.rowcount == 0){ 
		div_detail.btn_reg.visible = false;			
	}else{
		div_detail.btn_reg.visible = true;
	}
	
	if(pv_menuId == "MN220204" || pv_menuId == "MN020310"){   // MN020304
		var sGbn = ds_list.getColumn(ds_list.rowposition,"폴더구분");		
		
		switch(sGbn){
			case "G":
				div_detail.btn_reg.visible = true;
				break;
			case "F":
				div_detail.btn_reg.visible = false;
				break;
		}
 
		if(ds_list.getRowType(ds_list.rowposition) == Dataset.ROWTYPE_INSERT)
		{
			div_detail.edt_cdProgram.enable = true;
		}
		else
		{
			div_detail.edt_cdProgram.enable = false;
		}
				
	}
 
	if(e.clickitem != "treebutton")
    {
        if(obj.isTreeLeafRow(e.row))
        {	
			if(pv_menuId == "MN220205" || pv_menuId == "MN020311"){
				fn_openDetailpop();
			}
			
		}
		else
		{
		    var nTreeRow = obj.getTreeRow(e.row);
		    
		    var bStatus = (obj.getTreeStatus(nTreeRow)) ? false : true;

	        obj.setTreeStatus(nTreeRow,bStatus);
 
		}
	}
	
}	
