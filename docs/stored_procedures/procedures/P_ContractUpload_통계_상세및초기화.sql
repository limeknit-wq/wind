-- =============================================
-- Author:		 
-- Create date: 2020.01.08
-- Description:	계약업로드 통계 상세 조회 및 초기화 
  
--   P_ContractUpload_통계_상세및초기화 's','20200109','신계약','0','Y','ISR207'
-- 구분=d 작업일자=20200417 업로드구분=보유계약 접수상태=0 계약반영여부=N 보험사코드=ISR103

-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_통계_상세및초기화]( 
     @구분          varchar(1)  = 's' 
	,@작업일자	    VARCHAR(8)	= '' 
	,@업로드구분	VARCHAR(20)	= ''   --  보유계약, 신계약 , 보유
	,@접수상태      varchar(20) = ''   -- 접수 / 정산
	,@계약반영여부  varchar(1)  = ''   -- Y/N
	,@보험사코드	VARCHAR(10)	= '' 
)
AS
BEGIN
 

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	 
	declare @신계약여부 varchar(1)=''

	 IF @접수상태 = '0' SELECT @접수상태 = '접수'
	 IF @접수상태 = '1' SELECT @접수상태 = '정산'

     if @업로드구분 = '신계약'   set @신계약여부 ='Y'
	 if @업로드구분 = '보유'     set @신계약여부 ='N'  -- 과거계약

	 set @계약반영여부 = isnull(@계약반영여부,'')

	if @구분 = 's'  -- 상세조회 ------------------------------------------------
	begin
	
	     if @업로드구분 = '보유계약' begin

		    SELECT	A.작업일자, DBO.UFN_GET_NMCODE('IS01', A.보험사코드) AS 보험사명, @업로드구분 as 업로드구분, '' 신계약여부, A.계약반영여부,
			        A.증권번호, A.상품명, A.계약일자,A.보험료, A.계약자명,A.주피보험자 as 주피보험자명,
					A.계약상태_원수사 as 계약상태,
			        A.최종납입월도 as 납입월도, A.최종납입일자 as 납입일자, A.납입회차 ,
			        A.수금인사용인코드 as 수금사용인코드, 수금인사원코드 as 수금사원코드, b.사원명 as 수금_사원명, b.사업단명 as 수금_사업단명, b.본부명 as 수금_본부명, b.지점명 as 수금_지점명 
 		      FROM 계약_장기보유계약업로드 AS A(nolock)
              left outer join 사원마스터v b(nolock) on a.수금인사원코드 = b.사원코드 
		    where 작업일자     = @작업일자
		      AND 보험사코드   = @보험사코드
			  and 계약반영여부 = @계약반영여부 
			  --order by 보험사코드, 계약일자

		 end
		 else begin
		 
			 
			SELECT	작업일자 , b.보험사명, @업로드구분 as 업로드구분, A.신계약여부, isnull(A.계약반영여부,'') 계약반영여부 ,
			        A.증권번호, b.상품명, b.계약일자, b.원보험료 as 보험료, b.계약자명, b.주피보험자명,
					b.계약상태명 as 계약상태, 
					b.최종납입월도 as 납입월도, b.최종납입일 as 납입일자, b.최종납입회차 as 납입회차 ,
			        b.수금사용인코드, b.수금사원코드,  b.수금_사원명, b.수금_사업단명, b.수금_본부명, b.수금_지점명 
			FROM	신계약마스터_업로드 AS A(nolock)
			 left outer join 계약마스터v b(nolock) on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
			 WHERE	A.작업일자     = @작업일자
			   and  A.보험사코드   = @보험사코드
			   and  A.신계약여부   = @신계약여부
			   and  A.계약반영여부 = @계약반영여부 
			   AND	A.접수상태     = @접수상태 
			  -- order by  b.계약일자 
		 
		 end	
	end
	
	if @구분 = 'c'   -- 원수사 미매칭 계약건...
	begin
	 

		SELECT	@작업일자 as 작업일자 , A.보험사명, @업로드구분 as 업로드구분, '' 신계약여부, B.계약반영여부 ,
			    A.증권번호, A.상품명, A.계약일자, A.원보험료 as 보험료, A.계약자명, A.주피보험자명,
				A.계약상태명 as 계약상태, 
				A.최종납입월도 as 납입월도, A.최종납입일 as 납입일자, A.최종납입회차 as 납입회차 ,
			    A.수금사용인코드, A.수금사원코드,  A.수금_사원명, A.수금_사업단명, A.수금_본부명, A.수금_지점명 
		FROM	계약마스터2v  AS A(nolock) 
		 left outer join 계약_장기보유계약업로드 B(nolock) on A.보험사코드 = B.보험사코드 and A.증권번호 = B.증권번호  and  B.작업일자 = @작업일자
		where B.증권번호 is null  
		  and A.보험사코드 = @보험사코드
		   

	end
	 

	if @구분 = 'd'  -- 초기화. -------------------------------------------------
	begin
	-- 구분=d 작업일자=20200417 업로드구분=보유계약 접수상태=0 계약반영여부=N 보험사코드=ISR103

	     -- drop table #tmp_삭제계약 
		 create table #tmp_삭제계약( 보험사코드 varchar(10), 증권번호 varchar(50) ,계약이관구분 varchar(10))
	    
	     if @업로드구분 = '보유계약' begin
		   
		   insert into #tmp_삭제계약 
	       select 보험사코드, 증권번호 ,계약이관구분
		     from 계약_장기보유계약업로드(nolock)
		    where 작업일자     =  @작업일자
		      AND 보험사코드   =  @보험사코드
			  and isnull(계약반영여부,'') =  @계약반영여부 
			  --and 계약이관구분 = '0' -- 신규로 반영된것만...삭제하자....초기화...

         end

		 if @업로드구분 in ('보유','신계약') begin  -- 신계약은 업로드 할때마다,  당월거 삭제하고, 들어가기 때문에 별도 삭제 없음. (과거추가건만...) 

		     insert into #tmp_삭제계약 
		     select 보험사코드, 증권번호 ,'' 계약이관구분			   
			  from 신계약마스터_업로드 A(nolock)
			   where A.작업일자    = @작업일자
			   and  A.보험사코드   = @보험사코드
			   and  A.신계약여부   = @신계약여부  -- Y:신계약, N:보유
			   and  isnull(A.계약반영여부,'') = isnull(@계약반영여부,'') 
			   AND	A.접수상태     = @접수상태 
		 end
		  
			  
		 -- index 생성
		 CREATE NONCLUSTERED INDEX idx_#tmp_삭제계약_01 on #tmp_삭제계약 (보험사코드,증권번호)
			    
			  -- 1.계약마스터 삭제
			  delete b 
			    from #tmp_삭제계약 a
			    inner join 계약마스터 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호  
              where a.계약이관구분 = '0'  -- 신규로 반영된것만...삭제하자....초기화...

              -- 1.1 신계약 삭제. => 신계약업로드시만...
			  if @업로드구분 in ('보유','신계약') begin
			   delete b 
			    from #tmp_삭제계약 a
			    inner join 신계약마스터 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 and 접수상태 like @접수상태+'%' --= '접수'
              end

			  -- 2.계약상태 삭제 
				  delete b -- select b.*
					from #tmp_삭제계약 a
					inner join 계약상태이력 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
				  where a.계약이관구분 = '0'  -- 신규로 반영된것만...삭제하자....초기화...
				 
				  -- 3.계약마스터_피보험자 삭제
				  delete b -- select b.*
					from #tmp_삭제계약 a
					inner join 계약마스터_피보험자 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
				   where a.계약이관구분 = '0'  -- 신규로 반영된것만...삭제하자....초기화..
             
			  -- 수금관련 자료삭제...
			  if @업로드구분 in ('보유계약') begin
                if exists(select 'x'  from 계약_장기보유계약업로드(nolock)  where 작업일자 = @작업일자 AND 보험사코드 = @보험사코드 and 수금반영여부 ='Y')
				begin
				  delete b -- select b.*
			        from #tmp_삭제계약 a
			           inner join 계약_수금업로드 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 and b.수금반영일자 = @작업일자

                   delete b -- select b.*
			        from #tmp_삭제계약 a
			           inner join 계약_수금마스터 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 and b.수금반영일자 = @작업일자					    
				end
			  end
			  -- 4.계약_수금마스터 삭제
			  /* delete b -- select b.*
			    from #tmp_삭제계약 a
			    inner join 계약_수금마스터 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
			 */
			  -- 5.수수료공유자 삭제
			  /*delete b -- select b.*
			    from #tmp_삭제계약 a
			    inner join 수수료공유자 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
				*/ 

			 if @업로드구분 in ('보유','신계약') begin
			 -- 6.신계약마스터_업로드 삭제
			  delete b -- select b.*
			    from #tmp_삭제계약 a
			    inner join 신계약마스터_업로드 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
				       and b.작업일자 = @작업일자  and b.접수상태 like @접수상태+'%' and  b.신계약여부   = @신계약여부
				
			 end

			 if @업로드구분 = '보유계약' begin
			  -- 6.계약_장기보유계약업로드 삭제
			  delete b -- select b.*
			    from #tmp_삭제계약 a
			    inner join 계약_장기보유계약업로드 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 and b.작업일자 =  @작업일자 
			  end  
	end  
	 

	 if @구분 = 'e'  -- 초기화. => 보유계약 미매칭건.... -------------------------------------------------
	begin

		RAISERROR('점검중입니다.',16, 1, '', '', '')
		RETURN

	     -- drop table #tmp_삭제계약 
		 create table #tmp_삭제계약2( 보험사코드 varchar(10), 증권번호 varchar(50) )
	    /* 
		insert into #tmp_삭제계약2(보험사코드, 증권번호) 
		SELECT	A.보험사코드, A.증권번호 
		FROM	계약마스터  AS A(nolock) 
		 left outer join 계약_장기보유계약업로드 B(nolock) on A.보험사코드 = B.보험사코드 and A.증권번호 = B.증권번호  and  B.작업일자 = @작업일자
		where B.증권번호 is null  
		  and A.보험사코드 = @보험사코드
		*/

		/*
		-- 2021.03.29 업로드파일에 계약마스터에 있으나, 장기보유계약업로드 작업일자 기준에 없을수도 있으므로.. 변경
		INSERT INTO #TMP_삭제계약2(보험사코드, 증권번호) 
		SELECT	A.보험사코드, A.증권번호 
		FROM	계약_장기보유계약업로드  AS A(NOLOCK) 
		LEFT OUTER JOIN 
				계약마스터 B(NOLOCK) 
		ON		A.보험사코드 = B.보험사코드 
		AND		A.증권번호 = B.증권번호 
		WHERE	A.작업일자 = @작업일자
		AND		A.보험사코드 = @보험사코드
		AND		B.증권번호 IS NULL  
		*/
			  
		 -- index 생성
		 CREATE NONCLUSTERED INDEX idx_#tmp_삭제계약_02 on #tmp_삭제계약2 (보험사코드,증권번호)
			    
			  -- 1.계약마스터 삭제
			  delete b 
			    from #tmp_삭제계약2 a
			    inner join 계약마스터 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 

			  -- 2.계약상태 삭제
			  delete b -- select b.*
			    from #tmp_삭제계약2 a
			    inner join 계약상태이력 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호

              -- 3.계약마스터_피보험자 삭제
			  delete b -- select b.*
			    from #tmp_삭제계약2 a
			    inner join 계약마스터_피보험자 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호

			  -- 4.계약_수금마스터 삭제
			  delete b -- select b.*
			    from #tmp_삭제계약2 a
			    inner join 계약_수금마스터 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
			 
			 /* 2021.03.29 주석처리 사업단 데이터 같이 씀..
			  -- 5.수수료공유자 삭제
			  delete b -- select b.*
			    from #tmp_삭제계약2 a
			    inner join 수수료공유자 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
			*/	 
	end  

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

