
/*
 -- 월별 주차 구하기.
*/

 --  P_SyBgntWeeklyReport_주차계산 '20160601'

CREATE proc [dbo].[P_SyBgntWeeklyReport_주차계산]
 (
   @date   nvarchar(10)
 )  
AS 
SET QUOTED_IDENTIFIER ON
Set NOCOUNT on
set @date = REPLACE(@date,'-','');
set @date = SUBSTRING(@date,1,6);
declare @savedate nvarchar(10)
set @savedate = @date;
 with cte_date as 
( 
             select convert(datetime,@date + '01') date,
                    datepart(dw,convert(datetime,@date + '01')) t

             union all 

             select date + 1, 
                    datepart(dw,date + 1)
               from cte_date 
              where date + 1 < dateadd(m,1,@date + '01')

) 
select ltrim(str(datepart(wk,date)-datepart(wk,@date+'01')+1)) 주차,

       convert(char(8),date,112) 날짜,

       datename(dw,date) 요일
 into #aa  -- drop table #aa
  from cte_date 
where t > 1 and datename(dw,date)  not in ('토요일','일요일')

 if not exists (select 주차 from #aa where 주차 = 1) begin --주차 재 배열
	update #aa set 주차 = 주차-1 
 end
  if ((select count(주차) from #aa where 주차 = 1) < 5) BEGIN
	insert into #aa (주차, 날짜, 요일) values (1, Convert(char(8),  (Convert(datetime, @savedate+'01'))-DatePart(dw, @savedate+'01') + 2 ,112) , '월요일')
	insert into #aa (주차, 날짜, 요일) values (1, Convert(char(8),  (Convert(datetime, @savedate+'01'))-DatePart(dw, @savedate+'01') + 3 ,112) , '화요일')
	insert into #aa (주차, 날짜, 요일) values (1, Convert(char(8),  (Convert(datetime, @savedate+'01'))-DatePart(dw, @savedate+'01') + 4 ,112) , '수요일')
	insert into #aa (주차, 날짜, 요일) values (1, Convert(char(8),  (Convert(datetime, @savedate+'01'))-DatePart(dw, @savedate+'01') + 5 ,112) , '목요일')
 END
 if exists(select 'x' from #aa where 주차 =5) begin --5주차
   if not exists(select 'x' from #aa where 주차=5 and 요일 ='금요일') begin
    -- 5주 무시...
      delete from #aa where 주차 =5
   end
   else begin  -- 마지막이 4주차일때..
     if not exists(select 'x' from #aa where 주차=4 and 요일 ='금요일') begin
    -- 4주 무시...
      delete from #aa where 주차 =4
      end
 end
   
end

  -- 결과..
 -- select 주차, min(날짜) 주차시작일, max(날짜) 주차종료일 from #aa 
  --  group by 주차
  

   select '' CODE, '-- 전체--' DATA, '' DT_S_THISWEEK , null DT_E_THISWEEK, null DT_S_PREVWEEK, null DT_E_PREVWEEK, null DT_S_NEXTWEEK , null DT_E_NEXTWEEK,'' TodayYN
 union
	select distinct 주차  CODE, (주차+'주') DATA, 
	CONVERT(VARCHAR(10),CONVERT(DATE,MIN(날짜),112)) DT_S_THISWEEK,
	CONVERT(VARCHAR(10),CONVERT(DATE,MAX(날짜),112)) DT_E_THISWEEK,
	CONVERT(VARCHAR(10),CONVERT(DATE,DATEADD(DAY,-7,CONVERT(date, MIN(날짜))),112)) DT_S_PREVWEEK,
	CONVERT(VARCHAR(10),CONVERT(DATE,DATEADD(DAY,-7,CONVERT(date, MAX(날짜))),112)) DT_E_PREVWEEK,
	CONVERT(VARCHAR(10),CONVERT(DATE,DATEADD(DAY,+7,CONVERT(date, MIN(날짜))),112)) DT_S_NEXTWEEK,
	CONVERT(VARCHAR(10),CONVERT(DATE,DATEADD(DAY,+7,CONVERT(date, MAX(날짜))),112)) DT_E_NEXTWEEK,
	case when convert(varchar(8),getdate(),112)
	      between replace(CONVERT(VARCHAR(10),CONVERT(DATE,MIN(날짜),112)),'-','') and replace(CONVERT(VARCHAR(10),CONVERT(DATE,Max(날짜),112)),'-','')  then 
	     'T' else 'F' end as TodayYN
	from #aa
		group by 주차 order by CODE, DATA asc
