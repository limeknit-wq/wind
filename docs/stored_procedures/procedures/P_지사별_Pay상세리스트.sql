
-- 제휴사 상세 리스트  -------------------------------------------------------------------
-- 2014.04.27
-- 제휴사 급여 리스트...( 수수료 항목별..)
-- exec P_지사별_Pay상세리스트 '롯데손보','0000003','00000','00000','20150131','초회' 


CREATE proc [dbo].[P_지사별_Pay상세리스트]   
 @테이블명	   varchar(100)='',
 @본부코드     varchar(10) ='',
 @지사코드     varchar(10) ='',
 @지점코드     varchar(10)    ='',
 @업적년월     varchar(10) ='',
 @초회유지구분 varchar(10) = ''
as 
SET NOCOUNT ON;  
declare @Pay_테이블명 varchar(50),
        @회차_본문 varchar(100)   

select @Pay_테이블명 = 'Pay_'+@테이블명

 -- drop table #tmp_rst
    select distinct 수령사원코드 as 사원코드,수령사원명 사원명,지사코드,지사명,지점코드,지점명,증권번호,ISNULL(수금사원,'') AS 수금사원
       into #tmp_rst 
      from Pay_증권번호별수수료v 
         where 업적년월 = @업적년월
           and (본부코드 like @본부코드+'%' and 본부코드 <> '')
           and 지사코드 like @지사코드+'%' 
           and 지점코드 like @지점코드+'%'
           and 제휴사명 = @테이블명 -- '라이나생명'  
            
   declare @본문 varchar(max), @파라메터 varchar(2000), @필드명 varchar(1000) 

    -- drop table  #tmp_pay  drop table #tmp
if @초회유지구분 = '초회' begin
   select @본문 = ' select a.사원명,a.지사명,a.지점명, b.* '+  
                  ' from #tmp_rst a,'+ @Pay_테이블명 + ' b'+
                  ' where a.증권번호 = b.증권번호  '+
				  '  and left(replace(replace(b.계약일자,''/'',''''),''-'',''''),6) = '+left(@업적년월,6) +  -- @회차_본문+
				  '  and a.수금사원 = ISNULL(b.수금사원,'''') '+
                  '  and b.업적년월 = ' +@업적년월 
   end
   else
    begin
	   select @본문 = ' select a.사원명,a.지사명,a.지점명, b.* '+  
                  ' from #tmp_rst a,'+ @Pay_테이블명 + ' b'+
                  ' where a.증권번호 = b.증권번호  '+
				  '  and left(replace(replace(b.계약일자,''/'',''''),''-'',''''),6) <> '+left(@업적년월,6) +  -- @회차_본문+
				  '  and a.수금사원 = ISNULL(b.수금사원,'''') '+
                  '  and b.업적년월 = ' +@업적년월 
	end


    Exec(@본문);    
    --select (@본문);
	 