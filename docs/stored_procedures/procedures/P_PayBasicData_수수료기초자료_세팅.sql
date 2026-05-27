-- =============================================
-- Author:		김진영
-- Create date: 2019/07/19
-- Description: mirae 구전산의 P_제휴사기초자료_세팅.

-- exec P_PayBasicData_수수료기초자료_세팅 '201910'
-- =============================================
create PROCEDURE [dbo].[P_PayBasicData_수수료기초자료_세팅]
	 @업적년월	varchar(6) =''
	,@등록자	varchar(15) = ''
AS
BEGIN
	
	SET NOCOUNT ON;

	declare  @본문 varchar(max)
			,@테이블명 varchar(100) 
			,@필드명 varchar(1000)
			,@최종결과 varchar(1000)
			,@업적년월삭제 varchar(1000)

	DECLARE Main CURSOR FOR

	select a.name
	  from sysobjects a
	 where type = 'U'
	   and a.name like '%_기초자료%'

	OPEN Main;

	FETCH Main INTO @테이블명;

	while @@fetch_status <> -1
	begin
			set @본문 = ''
			-- 테이블의 필드리스트
			DECLARE AA CURSOR FOR 
                select  a.name+', '
			    from    sys.columns as a
                inner join
                        sysobjects as b
			    on      a.object_id = b.id
                and     a.name <> '등록일자'
			    and     b.name = @테이블명
			      
			OPEN AA;
			     		  
			FETCH AA INTO  @필드명;
			     
			while @@fetch_status <> -1
			begin

			   select @본문 = @본문 + @필드명;
			   FETCH AA INTO  @필드명;
			     
			end
			     
			CLOSE AA;
			deallocate AA;  	   
			select @본문 = left(@본문, LEN(@본문)-1)

			--select @최종결과 = 'Insert '+@테이블명+' ('+@본문 +') '+
			--				   'select '+@업적년월+replace(@본문,'업적년월','')+' from '+@테이블명+
			--				   ' where 업적년월 = '+convert(varchar(6),dateadd(MONTH,-1,left(@업적년월+'01',8)),112)+
			--				   ' and not exists(select * from '+@테이블명+' where 업적년월 = '+@업적년월+')'

			--SELECT @업적년월삭제 = 'DELETE A FROM '+@테이블명+' WHERE 업적년월 = '+@업적년월 ;

			select @최종결과 = ''
			+       'Insert '+@테이블명+' ('+@본문 +') '
			+       ' select '+@업적년월+replace(@본문,'업적년월','')
			+		','+@등록자+REPLACE(@본문,'등록자','')
			+       ' from   '+@테이블명
			+       ' where 업적년월 = (select max(업적년월) from '+@테이블명+' where 업적년월 < '+@업적년월+' ) ';

			--select @업적년월삭제+@최종결과
			exec(@최종결과)

			FETCH Main INTO @테이블명;

	end		

	CLOSE Main;
	deallocate Main;  	   

	---- 테이블 
	insert Pay_손해보험_기준율
		   (업적년월, 보험사, 수수료명, 구분코드, 기준실적)
	select @업적년월, 보험사, 수수료명, 구분코드, 기준실적 
	  from Pay_손해보험_기준율 a
	 where 업적년월 = left(convert(varchar(10),dateadd(month, -1, @업적년월+'01'),112),6)
	   and not exists (select * from Pay_손해보험_기준율 
						where 업적년월 = @업적년월 --마감일자 컬럼이라서 임시로 LEFT 적용
						  and 보험사   = a.보험사
						  and 수수료명 = a.수수료명
						  and 구분코드 = a.구분코드)

   
   
END

