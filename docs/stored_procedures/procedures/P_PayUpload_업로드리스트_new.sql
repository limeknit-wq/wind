
-- P_PayUpload_업로드리스트_new '201604','RAW_동부화재_비례소득','N'
CREATE proc [dbo].[P_PayUpload_업로드리스트_new]
@업적년월   nvarchar(10)='' ,
@테이블명   nvarchar(50)='' ,
@매칭여부   nvarchar(1) = 'Y'
as 
  set nocount on

 /*
select b.지사명,b.지점명,b.팀명,a.사원번호계약관리자 계약사원코드,c.사원명 계약사원명,
       a.* 
  from RAW_동부화재_일반 a 
    left outer join 사원점포변경이력_전체V b on a.소속사코드 = b.점포코드 and a.사원번호계약관리자 = b.사원코드 
	             and convert(varchar(6),dateadd(m,-1,'201510'+'01'),112) between b.시작년월 and b.종료년월  
    left outer join 사원마스터 c on a.사원번호계약관리자 = c.사원코드
 where a.업적년월 = '201602' 
   and isnull(a.사원번호계약관리자,'') = ''
 order by b.지사 
 
  select * from RAW_동부화재_일반 where 업적년월 = '201602' 
*/



-- 호출할 테이블의 필드명 셋팅  
 -- drop table  #tmp_fname 
 
   SELECT 'a.'+A.COLUMN_NAME fname, 
       CASE WHEN A.DATA_TYPE IN ('NVARCHAR', 'VARCHAR', 'char', 'nchar')                    THEN ' '''' as '+A.COLUMN_NAME						
 			WHEN A.DATA_TYPE IN ('int','smallint','bigint', 'float', 'decimal', 'numeric')  THEN 
			           case when A.COLUMN_NAME in ('일련번호','회차') then ' '''' as '+A.COLUMN_NAME	else --'sum( case when isnull(a.'+A.COLUMN_NAME+',0) in (0,'''') then 0 else a.'+A.COLUMN_NAME+' end) as '+A.COLUMN_NAME end
					                        'sum(isnull(a.'+A.COLUMN_NAME+',0)) as '+A.COLUMN_NAME end
		    END as sum_fname
    into #tmp_fname		          
    FROM INFORMATION_SCHEMA.COLUMNS A
   WHERE A.TABLE_NAME = @테이블명 -- 'RAW_동부화재_일반'
     AND A.COLUMN_NAME NOT IN ('등록일자','수정일자','수정자')
   
 --  select * from #tmp_fname


declare @본문       varchar(5000)='', 
        @본문2      varchar(5000)='',
		@sum_본문   varchar(5000)='', 
        @sum_본문2  varchar(5000)='',

        @쿼리       varchar(5000)='',
		@sum_쿼리   varchar(5000)='',
        @필드명     varchar(100)='',
		@sum_필드명 varchar(100)='',
		@순서       varchar(100) =''

--declare @테이블명 varchar(50)='RAW_동부화재_일반', @업적년월 varchar(6)='201510',@매칭여부 varchar(1)='N'

DECLARE AA CURSOR FOR  
	  
	  select fname,sum_fname from #tmp_fname
	      
OPEN AA;
	     		  
FETCH AA INTO  @필드명, @sum_필드명;
	     
while @@fetch_status <> -1
begin
   if @쿼리 = '' 
      set @쿼리 = @필드명;
   else 
      set @쿼리 = @쿼리 +','+ @필드명;

   if @sum_쿼리 = '' 
      set @sum_쿼리 = @sum_필드명;
   else   
      set @sum_쿼리 = @sum_쿼리 +','+ @sum_필드명;

   FETCH AA INTO  @필드명, @sum_필드명;
	     
end
	     
CLOSE AA;
deallocate AA;  

 --select @쿼리 	
 
-- select * from Pay_신한생명 where 업적년월 ='201601'

 	
 -- 리스트 쿼리 
 set @본문 =
     'select b.지사명,b.지점명,b.팀명,a.계약관리자 계약사원코드,c.사원명 계약사원명,'+@쿼리+' from '+ @테이블명 + ' a '+
     ' left outer join 사원점포변경이력_전체V b on a.점포코드 = b.점포코드 and a.계약관리자 = b.사원코드 '+
	 '            and '+@업적년월+' between b.시작년월 and b.종료년월  '+
    ' left outer join 사원마스터 c on a.계약관리자 = c.사원코드 '    
 
if (@매칭여부 = 'N')  --  매칭안된것
   set @본문2 = ' where a.업적년월 = '+@업적년월+'  and isnull(a.계약관리자,'''') = '''' '-- order by b.지사 asc,b.지점 asc'
else 
   set @본문2 = ' where a.업적년월 = '+@업적년월 -- +' order by b.지사 asc,b.지점 asc'
  
--set @순서 =	'' --'order by b.지사 asc,b.지점 asc '

--//// sum 쿼리

 set @sum_본문 =
     'select '''' 지사명, '''' 지점명, '''' 팀명,'''' 계약사원코드,'''' 계약사원명,'+@sum_쿼리+' from '+ @테이블명 + ' a '+
     ' left outer join 사원점포변경이력_전체V b on a.점포코드 = b.점포코드 and a.계약관리자 = b.사원코드 '+
	 '            and '+@업적년월+' between b.시작년월 and b.종료년월  '+
    ' left outer join 사원마스터 c on a.계약관리자 = c.사원코드 '    
 
if (@매칭여부 = 'N')  --  매칭안된것
   set @sum_본문2 = ' where a.업적년월 = '+@업적년월+'  and isnull(a.계약관리자,'''') = '''' '-- order by b.지사 asc,b.지점 asc'
else 
   set @sum_본문2 = ' where a.업적년월 = '+@업적년월--+' order by b.지사 asc,b.지점 asc'


 exec( @sum_본문+@sum_본문2 +' union all '+@본문+@본문2)
    
