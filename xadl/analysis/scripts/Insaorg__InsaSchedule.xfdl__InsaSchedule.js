/********************************************************************************
 * Name			: SY_MySchedule.xfdl
 * Title		: 일정관리
 * Desc			: 일정관리
 * 작성자		: JY.CH
 * 작성일		:  
 * 변경사항	:  2016.11.02 S.H.J final_settoday() 일단위 0값 추가
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/ 
 
 include "lib::comLib.xjs"; //공통함수 호출
 include "lib::CustomCommonLib.xjs"; //공통함수 호출
 function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	//공휴일을 찾아다가 데이터셋에 넣는다.
	HolyDay();	
	
	DrawCalendar();
	//fn_today();  // 출근도장..
	fn_search();
	final_settoday();  
}


function final_settoday()
{
	var day = ds_month.getColumn(0,'day').toString();
	// 20170126 s
	var month = (ds_month.getColumn(0, 'month')+1).toString();
	
	day = (day < 10 ? '0'+day : day);
	month = (month < 10 ? '0'+month : month);

	ds_today.setColumn(0,'today',ds_month.getColumn(0,'year').toString()+month+day);
	
}
function date_time(year,month,day,week)
{
	var days = new Date(year +"-"+(month+1)+"-"+day+" 00:00:00.0");
	return days;
}
function HolyDay(year)
{
	if (year == undefined)
	{
		var year = new Date();
		year = year.getFullYear();
	}
	/* 20170125 s 조회방식 변경
	var holydays = GetHolidays(year);
	for(var i=0;i<holydays.length;i++)
	{
		var row = ds_holyday.addRow();
		ds_holyday.setColumn(row,'date',holydays[i].substr(0,8));
		ds_holyday.setColumn(row,'str',holydays[i].substr(8));
	}
	*/
	ds_year.setColumn(0,"연도",year);
	
	fsp_clear();
	fsp_addSearch("mypage:HolidayInfo_s", false);
	fsp_callService(
		""
		,""
		,"ds_input=ds_year"	// inDs
		,"ds_holyday=ds_output"	// outDs
		,""	// args 
		,"" // callback
		,true
	);
}

function DrawCalendar()
{
	var i, row=0;
	if (ds_month.rowcount < 1) // 데이터셋에 저장된 날짜가 없으면 오늘 날짜로 넣어둔다.
	{
		var date = new Date();
		row = ds_month.addRow();
		ds_month.setColumn(row,'year',date.getFullYear()); //올해의 년도
		ds_month.setColumn(row,'month',date.getMonth()); // 이번달
		ds_month.setColumn(row,'day',date.getDate()); // 이번의 일
		ds_month.setColumn(row,'week',date.getDay()); // 요일 0:일요일 ~ 6:토요일
	}
	
	calendar.setCellProperty("Head",1,"text", ds_month.getColumn(0,'year') + "년 " + (ds_month.getColumn(0,'month')+1) + "월");
	var FirstDate = date_time(ds_month.getColumn(row,'year'), ds_month.getColumn(row,'month')   ,1,0); //이번달 첫째날을 구한다.
	var LastDate  = date_time(ds_month.getColumn(row,'year'),(ds_month.getColumn(row,'month')+1),1,0); //다음달 첫째날
	var StartDay = FirstDate.getDay(); //이번달 첫째날의 요일 / 이곳에 1일 값이 들어간다.
	LastDate.addDate(-1); // 다음달 에서 하루를 뺀다. 그러면 이번달 마지막날을 가져온다.
	row = ds_calendar.addRow();
	for(i=1;i<=LastDate.getDate();i++)
	{
		if (i == ds_month.getColumn(0,"day"))
		{ // 현재 날짜로 포커스 처리 준비를 위한 데이터셋
			ds_month.setColumn(0,"row",row);
			ds_month.setColumn(0,"col",StartDay);
		}
		ds_calendar.setColumn(row,"day"+StartDay,i);

		StartDay = (StartDay+1) % 7;
		if (StartDay % 7 == 0 && i != LastDate.getDate()) {
			row = ds_calendar.addRow();
		}
	}

	var year = ds_month.getColumn(0,'year'); //올해의 년도
	var month = ds_month.getColumn(0,'month') +1; // 이번달
	month = (month < 10 ? '0'+month : month);
	var fulldate = year+''+month+'01';
	//if (ds_Schedule.rowcount == 0) ds_Schedule.addRow();
	ds_input.setColumn(0,'조회날짜',fulldate);

	//포커스 이동
	ds_calendar.selectRow(ds_month.getColumn(0,"row"));
	calendar.setCellPos(ds_month.getColumn(0,"col"));
	
}
function fn_onheadclick(obj:Grid, e:GridClickEventInfo)
{
	var ID = e.cell;
	if (ID == 0 || ID == 2)
	{
		if (ID == 0) // 0 = 이전달 보기
		{
			ds_month.setColumn(0,'month',ds_month.getColumn(0,'month')-1);
			if(ds_month.getColumn(0,'month') <= -1) {
				ds_month.setColumn(0,'year',ds_month.getColumn(0,'year')-1);
				ds_month.setColumn(0,'month',11);
				ds_holyday.clearData();
				HolyDay(ds_month.getColumn(0,'year'));
			}
		}
		else // 0 = 다음달 보기
		{
			ds_month.setColumn(0,'month',ds_month.getColumn(0,'month')+1);
			if(ds_month.getColumn(0,'month') > 11) {
				ds_month.setColumn(0,'year',ds_month.getColumn(0,'year')+1);
				ds_month.setColumn(0,'month',0);
				ds_holyday.clearData();
				HolyDay(ds_month.getColumn(0,'year'));
			}
		}
		calendar.setCellProperty("Head",1,"text", ds_month.getColumn(0,'year') + "년 " + (ds_month.getColumn(0,'month')+1) + "월");
		ds_calendar.clearData();
		DrawCalendar();
		//fn_today(ds_month.getColumn(0,'year'),(ds_month.getColumn(0,'month')+1));
		//HolyDay();
		fn_search();

	}
}

function div_set(obj)
{
	var row, col;
	var width = this.position.width-2;
	var height =this.position.height -2 - 83;
	width /= 7;
	height /= ds_calendar.rowcount;
	for (row = 1;row <= 31; row++)
	{
		var Div = eval('Day'+row);
		Div.visible = false;
	}
	for (row = 0;row < ds_calendar.rowcount; row++)
	{
		for(col = 0; col<7; col++)
		{
			if (ds_calendar.getColumn(row,"day"+col))
			{
				var Div = eval('Day'+ds_calendar.getColumn(row,"day"+col));
				Div.position2.left = col*width+1;
				Div.position2.top = row*height+1+83;
				Div.position2.width = width-1;
				Div.position2.height = height-1 -5;
				Div.visible = true;
				Div.style.border.width = 0;
				if (obj != 'onsize')
				{
					Div.url = null;
					Div.url = "Insaorg::InsaSchedule_Grid.xfdl";
				}
			}
		}
	}
}
function fn_onsize(obj:Form, e:SizeEventInfo)
{
	//div_PositionReset();
	div_set('onsize');
}
function fn_day()
{
 div_set();
 //test();
  
}
function fn_new()
{

}

function fn_today(inputYear, inputMonth)
{
	if (inputYear && inputMonth)
	{
		if (inputMonth < 10) inputMonth = '0'+inputMonth;
		var dt = inputYear.toString()+inputMonth.toString()+'01';
	}
	else
	{
		var today = new Date();
		var temp = '';
		var tFulldate;
		temp += today;
		var dt = Base.date.strToDate(today);
	}
		
	
	tFulldate = Base.date.getMaskFormatString(dt, "yyyyMMdd");
	ds_login.clearData();
	ds_login.addRow();
	ds_login.setColumn(0,"사원번호",gv_userId);
	ds_login.setColumn(0,"출석일자",tFulldate);
	ds_login.addColumn("MOD","int");
	ds_login.setColumn(0,"MOD",1);
	//trace(tFulldate);
	
	fsp_clear();
	fsp_addSearch("community:Sy_MySchedule_Login_s", false);
	fsp_callService(
		""
		,""
		,"ds_login=ds_login"	// inDs
		,"ds_login=ds_login"	// outDs
		,""	// args 
		,""
		,true
	);
}

// FSP 일정표 가져오기
function fn_search()
{
	//ds_Schedule.setColumn(0,'사원번호',gv_userId);
	//trace("사원번호="+gv_userId+' ; '+ds_Schedule.getColumn(0,'사원번호'));
	fsp_clear();
	fsp_addSearch("community:P_SY_Schedule_s1", false);  //글정보 조회
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_Schedule=ds_output"	// outDs
		,""	// args 
		,"fn_day"
		,true
	);
}

function fn_print(obj:Button,  e:ClickEventInfo)
{
	calendar.print(false);
	//this. print(false);
}
