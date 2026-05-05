
/********************************************************************************
 * Name			: frameLeftMenu.xfdl
 * Title		: 탭 화면
 * Desc			: 탭 화면
 * 작성자		: 양경호
 * 작성일		: 2015.10.06
 * 변경사항	: 2016.12.27 S.H.J 열었던 탭 클릭시 left메뉴리스트에 반영 로직 추가
				  2016.02.23 S.H.J F5 던축키 자동로그인 추가
 *******************************************************************************/

include "lib::comLib.xjs"; //공통함수 호출

/*===============================================================================
 * 1. Form 관련 Script
 *=============================================================================*/
/****************************************************************************************
 * Description    	: 	Form Initialization
 * Argument			: 	obj	: Object Event has occurred
 *					: 	e	: Event Object
 * return			:
 ****************************************************************************************/
function fn_onload(obj:Form, e:LoadEventInfo)
{
  
}

//=======================================================================================
// Event
//---------------------------------------------------------------------------------------
/****************************************************************************************
 * Components	: Tab
 * Event 		: onextrabuttonclick
 * Argument		: 01.obj	: Object Event has occurred
 *				: 02.e		: Event Object
 * Description	: Current work form Close
 ****************************************************************************************/
function tab_MenuList_onextrabuttonclick(obj:Tab, e:TabMouseEventInfo)
{
	tab_MenuList.tabindex = e.index;
	var prevIndex = e.index;
	
	var strFormId;		// Close Form ID
		strFormId = tab_MenuList.tabpages[e.index].name;
	gv_workFrame.all[strFormId].form.fn_close();
	
	
	if(tab_MenuList.getTabpageCount() == 0){
		tab_MenuList.style.cursor = "default";
		
		//Go to Main
		btn_GoHome.click();
		return;
	}	
	
	var strCurrFormId;	// Focus Form Id
	try{
		strCurrFormId = tab_MenuList.tabpages[e.index].name;
	}catch(e){
		strCurrFormId = tab_MenuList.tabpages[parseInt(prevIndex)-1].name;
	}
	
	try{
		gv_workFrame.all[strCurrFormId].form.setFocus();
	}catch(e){
		
	}
}

/****************************************************************************************
 * Components	: Tab
 * Event 		: onlbuttondown
 * Argument		: 01.obj	: Object Event has occurred
 *				: 02.e		: Event Object
 * Description	: Current work form Close
 ****************************************************************************************/

function tab_MenuList_onlbuttondown(obj:Tab, e:TabMouseEventInfo)
{
	if (gv_status == "HOME")
	{
	
        if(tab_MenuList.getTabpageCount() > 0)
        {
			gv_status = "WORK";
					
			gv_VFrameSet.separatesize = "30,*,0";
			
			btn_GoHome.class = "btn_MDI_Home";
			obj.class = "tab_MDI";
		}
		//alert("1");
		//gfn_setStatusText(winKey);
	}	
}
/****************************************************************************************
 * Components	: Tab
 * Event 		: onextrabuttonclick
 * Argument		: 01.obj	: Object Event has occurred
 *				: 02.e		: Event Object
 * Description	: Current work form Close
 ****************************************************************************************/
function tab_MenuList_onlbuttonup(obj:Tab, e:TabMouseEventInfo)
{
	var strFormId;	// Form Id
	try{
	    strFormId = tab_MenuList.tabpages[e.index].name;
	}catch(e){}
	
	try{
		if(e.fromreferenceobject == "[object Tab]"){
		
			gv_leftFrame.form.fn_changeLeftMenu(strFormId.substring(0,4)); //2016.12.27 해당 leftMenu 반영
			gv_workFrame.all[strFormId].form.setFocus();
			
			
		}
	}catch(e){}
	 
}

/****************************************************************************************
 * Components	: Button
 * Event 		: onclick
 * Argument		: 01.obj	: Object Event has occurred
 *				: 02.e		: Event Object
 * Description	: Go Main
 ****************************************************************************************/
function btn_GoHome_onclick(obj:Button,  e:ClickEventInfo)
{
	
	if(gv_status == "WORK"){
		gv_status = "HOME";
				
        gv_VFrameSet.separatesize = "30,0,*";
        
       
        gv_homeFrame.form.setFocus();
       
       // obj.class = "btn_MDI_HomeS";
        
        tab_MenuList.class = "tab_MDI_S";

	}
	
	if(gv_statusLeft == "SHOW") gfn_leftShowHide();
	
	 gv_homeFrame.form.reload();
}

//=======================================================================================
// Common Function
//---------------------------------------------------------------------------------------
/****************************************************************************************
 * Description    	: 	Search
 * Argument			: 	01.obj	: Object Event has occurred
 *					: 	02.e	: Event Object
 * return			:
 ****************************************************************************************/
function fn_search(obj:Button,  e:ClickEventInfo)
{
	
}

/****************************************************************************************
 * Description    	: 	Dataset Reset
 * Argument			: 	01.obj	: Object Event has occurred
 *					: 	02.e	: Event Object
 * return			:
 ****************************************************************************************/
function fn_reset(obj:Button,  e:ClickEventInfo)
{
	
}

/****************************************************************************************
 * Description    	: 	Dataset Add Row
 * Argument			: 	01.obj	: Object Event has occurred
 *					: 	02.e	: Event Object
 * return			:
 ****************************************************************************************/
function fn_add(obj:Button,  e:ClickEventInfo)
{
	
}

/****************************************************************************************
 * Description    	: 	Dataset Save
 * Argument			: 	01.obj	: Object Event has occurred
 *					: 	02.e	: Event Object
 * return			:
 ****************************************************************************************/
function fn_save(obj:Button,  e:ClickEventInfo)
{
	
}

/****************************************************************************************
 * Description    	: 	Dataset Delete Row
 * Argument			: 	01.obj	: Object Event has occurred
 *					: 	02.e	: Event Object
 * return			:
 ****************************************************************************************/
function fn_delete(obj:Button,  e:ClickEventInfo)
{
	
}

/****************************************************************************************
 * Description    	: 	Export Grid to excel
 * Argument			: 	01.obj	: Object Event has occurred
 *					: 	02.e	: Event Object
 * return			:
 ****************************************************************************************/
function fn_excel(obj:Button,  e:ClickEventInfo)
{
	
}

//=======================================================================================
// Transaction CallBack
//---------------------------------------------------------------------------------------

//=======================================================================================
// User Function
//---------------------------------------------------------------------------------------
/****************************************************************************************
 * Description    	: 	MDI Tab Create
 * Argument			: 	01.strFormID	: Work Form Id
 *					: 	02.strMenuName	: Menu name
 * return			:	none
 ****************************************************************************************/
function fn_addTab(strFormID, strMenuName)
{
	if(gv_workFrame.all.length){
		strMenuName = (Base.string.getLength(strMenuName) > 14) ? strMenuName.slice(0, 7) + ".." : strMenuName;
		tab_MenuList.insertTabpage(strFormID, -1, "", strMenuName);
	}
 
	
	if(tab_MenuList.getTabpageCount() > 0)
	{
		btn_GoHome.class = "btn_MDI_Home";
		tab_MenuList.class = "tab_MDI";	
	    tab_MenuList.style.cursor = "hand";
	}
	else
	{
	     tab_MenuList.style.cursor = "arrow";
	}
	
}

/****************************************************************************************
 * Description    	: 	MDI Tab delete
 * Argument			: 	01.strFormID	: Work Form Id
 * return			:	none
 ****************************************************************************************/
function fn_deleteTab(strFormID)
{
	var arrPages; // TabPage Array
		arrPages = tab_MenuList.tabpages;
	
	for (var i = 0 ; i < arrPages.length; i++)
	{
		if (tab_MenuList.tabpages[i].name == strFormID) {
			tab_MenuList.removeTabpage(i);
			break;
		}
	}
	
	gfn_DelGblDSMenu(strFormID);
}

/****************************************************************************************
 * Description    	: 	Activate MDI Tab
 * Argument			: 	01.strFormID	: Work Form Id
 * return			:	none
 ****************************************************************************************/
function fn_selectTab(strFormID)
{
	var arrPages; // TabPage Array
	arrPages = tab_MenuList.tabpages;
	
	for (var i = 0 ; i < arrPages.length; i++)
	{
		if (tab_MenuList.tabpages[i].name == strFormID) {
			tab_MenuList.tabindex = i;
			var objPage	= gv_workFrame.all[strFormID];
				objPage.form.setFocus();
			break;
		}
	}
	 
	
}

/****************************************************************************************
 * Description    	: 	MDI form arrange
 * Argument			: 	01.obj	: Object Event has occurred
 *					: 	02.e	: Event Object
 * return			:	none
 ****************************************************************************************/
function fn_arrange(obj:Button,  e:ClickEventInfo)
{
    if (gv_status == "HOME") return;
    
	switch(obj.name)
	{
		case "btn_Cascade":
			if(gds_openMenu.getRowCount() == 0){
				return false;
			}
			
			fn_ShowTitlebarTogle(obj.name);
			gv_workFrame.arrange("cascade");
			break;	
		case "btn_Vertical":
			if(gds_openMenu.getRowCount() == 0){
				return false;
			}
			
			fn_ShowTitlebarTogle(obj.name);
			gv_workFrame.arrange("vertical");
			break;
		case "btn_Max":
			if(gds_openMenu.getRowCount() == 0){
				return false;
			}
			
			fn_ShowTitlebarTogle(obj.name);
			break;
		case "btn_CloseAll":
			if(gds_openMenu.getRowCount() == 0){
				return false;
			}
			
			if(comSys.showMsg("C0022","Q"))
			{
			    fn_tabCloseAll();
			}
			
			break;
	}
}

/****************************************************************************************
 * Description    	: 	All MDI form close
 * Argument			: 	none
 * return			:	none
 ****************************************************************************************/
function fn_tabCloseAll()
{
	var strFormID;
	var nTotalRow;
	    
	nTotalRow= gds_openMenu.getRowCount();
	
	
	for(var i = nTotalRow - 1; i >= 0; i--)
	{
		strFormID = gds_openMenu.getColumn(i, "WINID");
		gv_workFrame.all[strFormID].form.fn_close();
		
		gds_openMenu.deleteRow(i);
		sleep(100);
		
// 		if(gv_workFrame.all[strFormID].form.fn_Close() == false){
// 			fn_ActiveTab(strFormID);
// 			return false;
// 		}else{
// 			gds_openMenu.deleteRow(i);
// 			sleep(100);
// 		}
	}
	
	btn_GoHome_onclick();
	
	return true;
}

/****************************************************************************************
 * Description    	: 	All MDI form close
 * Argument			: 	none
 * return			:	none
 ****************************************************************************************/
function fn_ShowTitlebarTogle(strBtnNm)
{
	var openFrameCnt = gv_workFrame.all.length;
	
	for(var i=0; i<openFrameCnt; i++)
	{
		if(strBtnNm == "btn_Max")
		{
			gv_workFrame.all[i].showtitlebar=false;
			gv_workFrame.all[i].openstatus = "maximize";
			gv_workFrame.all[i].style.border = "";  
		}
		else
		{
			gv_workFrame.all[i].showtitlebar=true;
			gv_workFrame.all[i].openstatus = "normal";
			gv_workFrame.all[i].style.border = "1 solid #444444";    
		}
	}
}

/*-----------------------------------------------------------------------
 * 설명    : 메뉴리스트 선택
 *-----------------------------------------------------------------------*/
function pdv_openpage_grd_OpenPage_oncellclick(obj:Grid, e:GridClickEventInfo)
{
    var sMenuCd = gds_openMenu.getColumn(e.row,"CD_PROGRAM");
	this.pdv_openpage.closePopup(sMenuCd);
}


function btn_mdiList_onclick(obj:Button,  e:ClickEventInfo)
{
	//trace("btn_openpageShow_onclick - 현재 열려있는 메뉴리스트 조회");
	var openCnt = gds_openMenu.getRowCount();
	if(openCnt < 1) return;

	var ret;
	//var nX = system.clientToScreenX(obj, 0); 					// Popup Button의 화면상의 X좌표 얻어오기
	var nX = system.clientToScreenX(tab_MenuList, obj.position.right - 242); 					// Popup Button의 화면상의 X좌표 얻어오기
	var nY = system.clientToScreenY(obj, obj.position.height);	// Popup Button의 화면상의 Y좌표 얻어오기
	

	ret = pdv_openpage.trackPopup(nX,nY);

	// OpenPage에서 선택한 메뉴로 이동한다.
	if(ret != undefined)
	{
	
		gfn_openMenu(ret);
	}	
}

function btn_showHide_onclick(obj:Button,  e:ClickEventInfo)
{
	gfn_leftShowHide();
}

/**
* 새로고침 이벤트
**/
function frameTab_onlbuttondown(obj:Form, e:MouseEventInfo)
{
	if(e.keycode == '116'){ //F5 전체 새로고침
		
		//afn_loginProcess();
		if(comSys.showMsg("자동 재로그인 됩니다. 진행하시겠습니까?\n\n※재로그인시 작업중인 화면이 모두 닫힙니다. 확인 후 진행하세요.","Q"))
		{
			afn_formRefresh(gv_userId);
		}
// 		if(gv_status == "WORK"){ //화면별 새로고침 
// 			obj.parent.reload();
// 		}
		
	}
}
