

/******************************************************
-- 작성일	:	2019.05.10
-- 작성자	:	B.S.H
-- 설명		:	예외처리 지급 화면 조회용

-- 변경이력	: 
-- 참고사항	: 
     1.기타지급/공제 : RAW_기타공제_엑셀     -> Pay_지급수수료_예외처리_지급공제(구분명 = '기타공제')
	 2.기타지급/공제 : RAW_조서상선지급_엑셀 -> Pay_지급수수료_예외처리_지급공제(구분명 = '조서상선지급(생보)/(손보)')

	 3.구분명 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS330'

-- Drop Proc P_지급수수료_예외처리_지급공제_저장

-- EXEC P_지급수수료_예외처리_지급공제_저장 '201904','기타공제','ADMIN'
*******************************************************/
 CREATE proc [dbo].[P_Pay_예외처리_지급조회]
   @구분        varchar(1) = '', --C:칼럼,S:데이터조회
   @업적년월    varchar(6)='',
   @점포코드    varchar(10)='',
   @항목구분    varchar(1) ='',
   @재직여부    varchar(10)='',
   @직책        varchar(10)='',
   @사원코드    varchar(10)='',
   @지급대상만  varchar(1) = 'F'

   as
     set nocount on;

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
	set @재직여부 = isnull(@재직여부,'')
	set @직책     = isnull(@직책 ,'')
	set @사원코드 = isnull(@사원코드,'')

	if (@구분 = 'C') begin
	        select 수당항목명 as 항목필드
              from Pay_예외처리_지급_마스터v a  
            where 업적년월 =  @업적년월
			  and 항목구분 = @항목구분
			  --and a.수당항목명 NOT IN ('지급수수료','기타세전수수료','기타세후수수료','세후경비(경리)')
            ORDER BY 항목구분 , 지급일자, 항목코드   
			 
	end
	
	if(@구분 = 'S') begin
	     
		    if not Exists( select 1 from Pay_예외처리_지급_마스터v a where 업적년월 = @업적년월 and 항목구분 like @항목구분+'%')
			  BEGIN
						SET @MSG = ' 예외처리 항목정의가 되어 있지 않습니다 !  항목정의 후 다시 조회하세요 !';

						RAISERROR(@MSG,16,-1)
						RETURN
			 END


		 DECLARE BB CURSOR FOR
		    select 수당항목명+' numeric(18,0) default 0' AS 항목, 수당항목명 as 항목필드, 항목코드
             from Pay_예외처리_지급_마스터v a  
            where 업적년월 = @업적년월 
			  and 항목구분 like @항목구분+'%' 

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
							           + ' update a set Column'+convert(varchar(2),@i)+'= isnull(b.금액,0) '
		                               +'  from #tmp_예외처리 a '
									   +'  inner join Pay_예외처리_지급 b on a.사원코드 = b.사원코드 and b.항목코드 ='+convert(varchar(6),@항목코드)
									   +'  and b.업적년월='+@업적년월 
									   
                            
							if(@합계쿼리 = '')
							   set @합계쿼리 = ' Column0 <> 0 '
							else 
							   set @합계쿼리 = @합계쿼리 + ' OR Column'+convert(varchar(2),@i) +' <> 0 '  -- 지급대상만 체크시 합계가 <> 0 인 사람만 가져오기...

                            set @i = @i+1

						  FETCH BB INTO  @필드_공제항목명 ,@항목_필드, @항목코드
					   end
       	     
		   CLOSE BB;
		   deallocate BB;  
          
		  if @지급대상만 = 'T'
		     set @합계쿼리 = '('+@합계쿼리+')'
          else
		     set @합계쿼리 = '1=1'

          set @쿼리2 =
		       ' create table #tmp_예외처리(사원코드 varchar(15),'+ @쿼리 +')' 
               + ' insert into #tmp_예외처리(사원코드) '
 		       + ' select hu.사원코드 '
		       + ' from 사원마스터_시점별V hu  '
		       + ' inner join F_ORG_TopDown('''+@점포코드+''') DT ON hu.직상점포코드 = DT.점포코드 '
			   + ' where '+@업적년월+' between hu.시작년월 and hu.종료년월 '
			   + '   and hu.사원코드 not in (''130002'',''130001'',''ADMIN'') '
			   + '   and hu.재직여부 like '''+@재직여부+'%''' 
			   + '   and hu.직책코드 like '''+@직책+'%''' 
			   +'    and hu.사원코드 like '''+@사원코드+'%''' 		   
			  
			    
				--select * from 사원마스터_시점별V

           -- 최종 조회용..쿼리
           set @쿼리3 = 
		         ' select hu.본부명 본부, hu.지사명 지사, hu.지점명 지점,hu.사원명+'' (''+hu.직책+'',''+hu.재직여부+'')'' as 사원명 ,  '
			   + '        a.* from #tmp_예외처리 a '
			   + ' inner join 사원마스터_시점별V hu(nolock) on a.사원코드 = hu.사원코드 and '+@업적년월+' between hu.시작년월 and hu.종료년월  '
			   +'  left outer join 점포마스터 c on hu.직상점포 = c.점포코드 '
			   +'  where '+@합계쿼리 
			   +'  order by c.순서3 '
 
			
			  print @쿼리3  
  	   exec (@쿼리2+@계산쿼리+@쿼리3)  


    end

		    