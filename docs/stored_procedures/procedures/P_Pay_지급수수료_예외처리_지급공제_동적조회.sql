

/******************************************************
-- 작성일	:	2019.05.10
-- 작성자	:	B.S.H
-- 설명		:	예외처리 지급 화면 조회용

-- 변경이력	: 
-- 참고사항	: 
     1.기타지급/공제 : RAW_기타공제_엑셀     -> Pay_지급수수료_예외처리_지급공제(구분명 = '기타공제')
	 2.기타지급/공제 : RAW_조서상선지급_엑셀 -> Pay_지급수수료_예외처리_지급공제(구분명 = '조서상선지급(생보)/(손보)')

	 3.구분명 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS330'

-- Drop Proc Pay_지급수수료_예외처리_지급공제_동적조회

-- EXEC P_Pay_지급수수료_예외처리_지급공제_동적조회 'S','201904','0000000001','10001',''
*******************************************************/
 CREATE proc [dbo].[P_Pay_지급수수료_예외처리_지급공제_동적조회]
   @구분        varchar(1) = '', --C:칼럼,S:데이터조회
   @업적년월    varchar(6) = '',
   @점포코드    varchar(10) ='',
   @항목구분    varchar(10) ='',  --10001(기타공제),10002(조서상선지급(생보)),10003(조서상선지급(손보))   
   @사원코드    varchar(10) = ''
AS
     SET NOCOUNT ON;

	 declare @필드_공제항목명 nvarchar(50),
	         @항목_필드 nvarchar(50)='', 
	  	     @항목코드 int,
		     @쿼리 nvarchar(max)=''  , 
			 @쿼리2 nvarchar(max)=''  , 
			 @쿼리3 nvarchar(max)=''  , 
			 @계산쿼리 nvarchar(max)='',
			 @합계쿼리 nvarchar(max)='',
			 @i  int = 0,
			 @MSG   varchar(500) =''
	
	set @항목구분 = isnull(@항목구분,'')
	set @사원코드 = isnull(@사원코드,'')

	if (@구분 = 'C') 
	begin
	        select 수당항목명 as 항목필드
              from Pay_예외처리_지급_마스터v a  
            where 업적년월 = @업적년월
			  and 항목구분 = @항목구분
			  --and a.수당항목명 NOT IN ('지급수수료','기타세전수수료','기타세후수수료','세후경비(경리)')
            ORDER BY 항목구분 , 지급일자, 항목코드   
			 
	end
	
	else if(@구분 = 'S') 
	begin
		    if not Exists( select 1 from Pay_예외처리_지급_마스터v a where 업적년월 = @업적년월 and 항목구분 = @항목구분)
			  BEGIN
					SET @MSG = ' 예외처리 항목정의가 되어 있지 않습니다 !  항목정의 후 다시 조회하세요 !';

					RAISERROR(@MSG,16,-1)
					RETURN
			 END


		 DECLARE BB CURSOR FOR
		    select '['+수당항목명+'] numeric(18,0) default 0' AS 항목, '['+수당항목명+']' as 항목필드, 항목코드
             from Pay_예외처리_지급_마스터v a  
            where 업적년월 = @업적년월 
			  and 항목구분 = @항목구분

            ORDER BY 항목구분 , 지급일자 ,항목코드 

				 OPEN BB; 
				   FETCH BB INTO  @필드_공제항목명 ,@항목_필드 ,@항목코드
       	     
					   while @@fetch_status <> -1
					   begin           
				           
						   if (@쿼리 = '' ) 
				            set @쿼리 =  ' Column0 numeric(18,0)  '  --@필드_공제항목명 							
                           else 
						    set @쿼리 =  @쿼리 +', Column'+convert(varchar(2),@i) + ' numeric(18,0)  '  --  @필드_공제항목명 

							set @계산쿼리 = @계산쿼리
							           + ' update a set Column'+convert(varchar(2),@i)+'= isnull(b.지급공제액,0) '
		                               +'  from #tmp_예외처리 a '
									   +'  inner join Pay_지급수수료_예외처리_지급공제 b (NOLOCK) on a.사원코드 = b.사원코드 and b.항목코드 ='+convert(varchar(6),@항목코드)
									   +'  and b.지급년월 = '''+@업적년월+''' '
									   +'  and b.구분코드 = '''+@항목구분+''' '
                            
							/*
							if(@합계쿼리 = '')
							   set @합계쿼리 = ' Column0 <> 0 '
							else 
							   set @합계쿼리 = @합계쿼리 + ' OR Column'+convert(varchar(2),@i) +' <> 0 '  -- 지급대상만 체크시 합계가 <> 0 인 사람만 가져오기...
                            */

                            set @i = @i+1

						  FETCH BB INTO  @필드_공제항목명 ,@항목_필드, @항목코드
					   end
       	     
		   CLOSE BB;
		   deallocate BB;  
          
		  /*
		  if @지급대상만 = 'T'
		     set @합계쿼리 = '('+@합계쿼리+')'
          else
		     set @합계쿼리 = '1=1'
            */

          --대상자 저장
          set @쿼리2 =
		       ' create table #tmp_예외처리(사원코드 varchar(15),'+ @쿼리 +')' 
               + ' insert into #tmp_예외처리(사원코드) '
 		       + ' select DISTINCT A.사원코드 '
		       + '  from Pay_지급수수료_예외처리_지급공제 A (NOLOCK)  '
			   + ' where A.지급년월 = '''+@업적년월+''' '
			   + '   and A.구분코드 = '''+@항목구분+''' '
			   + '   and A.사원코드 not in (''130002'',''130001'',''ADMIN'') '

            if @사원코드 <> ''
			   set @쿼리2 = @쿼리2 +  '    and A.사원코드 = '''+@사원코드+''' ' 		   
			  
			    

           -- 최종 조회용..쿼리
           set @쿼리3 = 
		         ' select   '
			   + '        A.*,B.사원명 from #tmp_예외처리 A '
			   +'  left outer join 사원마스터 B on A.사원코드 = B.사원코드 '
			   --+'  where '+@합계쿼리 
			   +'  order by A.사원코드 '

			
		--print @쿼리3  
  	   exec (@쿼리2+@계산쿼리+@쿼리3);  


    end

		    