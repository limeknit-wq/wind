/********************************************************************************
 * Name			: CloseMasterPgm.xfdl
 * Title		: 마감관리
 * Desc			: 마감관리 
 * 작성자		: S.H.J
 * 작성일		: 2016.09.30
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
 
	Tab00.removeTabpage(0);
	
	Tab00.insertTabpage('CloseMasterPgm_All',-1,'Company::CloseMasterPgm_All.xfdl','통합마감관리');
	
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
function exGrid99_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var M_NM = ds_menu02.getColumn(e.row,"m_nm");
	var M_UI = ds_menu02.getColumn(e.row,"m_ui");
	var M_UIID = ds_menu02.getColumn(e.row,"m_uiID");
	
	//오메가지점 박은정총무
	//if ( gv_userId == '213918' && M_NM == '모집/성과/계약관리') {
	//	M_UI = 'Pay::PayStandardSetPgm_B_1.xfdl';
	//	M_UIID = 'PayStandardSetPgm_B_1';
	//}
	
	// 대분류 선택시
	if(Base.isEmpty(M_UI)){
		return;	
	}
			
	// 이미 해당 tabpage가 존재할 때
	for(var i = 0; i <Tab00.components.length; i++)
	{
		if(Tab00.components[i].name == M_UIID)
		{
			Tab00.tabindex = i;
			return;
		}
	}
	
	Tab00.insertTabpage(M_UIID,-1,M_UI,M_NM);
}

function Tab00_onextrabuttonclick(obj:Tab, e:TabMouseEventInfo)
{
	Tab00.removeTabpage(e.index);
}
