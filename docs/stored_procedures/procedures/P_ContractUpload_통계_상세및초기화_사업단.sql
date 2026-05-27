-- =============================================
-- Author:		 
-- Create date: 2020.01.14
-- Description:	계약업로드 통계 상세 조회 및 초기화 
  
--   P_ContractUpload_통계_상세및초기화 's','20200109','신계약','0','Y','ISR207'
--   P_ContractUpload_통계_상세및초기화_사업단 's',N'20200114',NULL,NULL,NULL,N'ISR110'

--   P_ContractUpload_통계_상세및초기화_사업단 N's',N'20200210',NULL,NULL,N'N',N'ISR201'

-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_통계_상세및초기화_사업단]( 
     @구분          varchar(1)  = 's' 
	,@작업일자	    VARCHAR(8)	= '' 
	,@업로드구분	VARCHAR(20)	= ''   -- 과거계약, 보유계약, 신계약 
	,@접수상태      varchar(20) = ''   -- 접수 / 정산
	,@계약반영여부  varchar(1)  = ''   -- Y/N
	,@보험사코드	VARCHAR(10)	= ''
	,@상세조회구분	VARCHAR(1)	= ''   -- A : 대상건수 , B : 처리건수
)
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	 
	declare @신계약여부 varchar(1)=''

	 IF @접수상태 = '0' SELECT @접수상태 = '접수'
	 IF @접수상태 = '1' SELECT @접수상태 = '정산'

     if @업로드구분 = '신계약'   set @신계약여부 ='Y'
	 if @업로드구분 = '과거계약' set @신계약여부 ='N'

	if @구분 = 's'  -- 상세조회 ------------------------------------------------
	begin
		SELECT	  A.사업단
				, A.작업일자
				, A.제휴사
				, A.증권번호
				, A.모집사원코드
				, E.사원명 AS 모집사원명
				, A.수금사원코드
				, B.사원명 AS 수금사원명
				, A.계약자
				, A.계약자_생년월일
				, A.계약자_휴대폰
				, A.피보험자
				, A.피보험자_생년월일
				, A.피보험자_휴대폰
				, A.상품명
				, A.계약일자
				, A.보험시작일자
				, A.보험종료일자
				, A.납입보험료
				, A.환산보험료
				, A.수금방법
				, A.이체일자
				, A.납입방법
				, A.납입기간_년납
				, A.납입기간_세납
				, A.계약상태
				, A.계약존재여부
				, A.계약반영여부
				, C.사용인코드 AS 수금사용인코드
		INTO	#결과
		FROM	계약마스터_GA_신계약업로드 AS A(nolock)
		--LEFT OUTER JOIN
		--		계약마스터_GA AS D (NOLOCK)
		--ON		A.제휴사 = D.제휴사
		--AND		A.증권번호 = D.증권번호
		LEFT OUTER JOIN
				사원_사용인코드  AS C(NOLOCK) 
		ON		A.제휴사 = C.보험사코드
		AND		A.수금사원코드 = c.사원코드
		AND		CONVERT(VARCHAR(8),GETDATE(),112) BETWEEN 위촉일자 AND 해촉일자
		LEFT OUTER JOIN 사원마스터V AS B(NOLOCK) ON A.수금사원코드 = B.사원코드 
		LEFT OUTER JOIN 사원마스터V AS E(NOLOCK) ON A.모집사원코드 = E.사원코드
		WHERE	A.작업일자 = @작업일자
		AND		A.제휴사   = @보험사코드

		IF @상세조회구분 = 'A' -- 처리건수
		BEGIN

			SELECT * 
			FROM #결과
			WHERE 계약반영여부 = 'Y'

		END ELSE -- 대상건수
		BEGIN

			SELECT * 
			FROM #결과
			WHERE 계약존재여부 = 'Y'

		END
		  
	END
	
	--if @구분 = 'c'   -- 원수사 미매칭 계약건...
	--begin
	-- 
	--
	--	SELECT	@작업일자 as 작업일자 , A.보험사명, @업로드구분 as 업로드구분, '' 신계약여부, B.계약반영여부 ,
	--		    A.증권번호, A.상품명, A.계약일자, A.원보험료 as 보험료, A.계약자명, A.주피보험자명,
	--		    A.수금사용인코드, A.수금사원코드,  A.수금_사원명, A.수금_사업단명, A.수금_본부명, A.수금_지점명 
	--	FROM	계약마스터2v  AS A(nolock) 
	--	 left outer join 계약_장기보유계약업로드 B(nolock) on A.보험사코드 = B.보험사코드 and A.증권번호 = B.증권번호  and  B.작업일자 = @작업일자
	--	where B.증권번호 is null  
	--	  and A.보험사코드 = @보험사코드
	--	   
	--
	--end

	if @구분 = 'd'  -- 초기화. -------------------------------------------------
	begin
	--   P_ContractUpload_통계_상세및초기화_사업단 N'd',N'20200115',NULL,NULL,NULL,N'ISR203'
	     -- drop table #tmp_삭제계약 
		 create table #tmp_삭제계약( 보험사코드 varchar(10), 증권번호 varchar(50) )
	    
		   insert into #tmp_삭제계약 
	       select 제휴사 AS 보험사코드, 증권번호
		     from 계약마스터_GA_신계약업로드
		    where 작업일자     = @작업일자
		      AND 제휴사	   = @보험사코드
			  --and 계약반영여부 = @계약반영여부 

		 -- index 생성
		 CREATE NONCLUSTERED INDEX idx_#tmp_삭제계약_01 on #tmp_삭제계약 (보험사코드,증권번호)
			    
		 -- 1.계약마스터 삭제
		 delete b 
		   from #tmp_삭제계약 a
		   inner join 계약마스터_GA b on a.보험사코드 = b.제휴사 and a.증권번호 = b.증권번호 
		 
		 -- 2.계약상태 삭제
		 delete b -- select b.*
		   from #tmp_삭제계약 a
		   inner join 계약상태이력_GA b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
		 
         ---- 3.계약마스터_피보험자 삭제
		 --delete b -- select b.*
		 --  from #tmp_삭제계약 a
		 --  inner join 계약마스터_피보험자 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
		 --
		 ---- 4.계약_수금마스터 삭제
		 --delete b -- select b.*
		 --  from #tmp_삭제계약 a
		 --  inner join 계약_수금마스터 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
		 --
		 ---- 5.수수료공유자 삭제
		 --delete b -- select b.*
		 --  from #tmp_삭제계약 a
		 --  inner join 수수료공유자 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
		 
		 
		 
		 -- 6.신계약마스터_업로드 삭제
		 delete b -- select b.*
		 from	#tmp_삭제계약 a
		 inner join 계약마스터_GA_신계약업로드 b on a.보험사코드 = b.제휴사 and a.증권번호 = b.증권번호 and b.작업일자 = @작업일자 

	end  
	 

	-- if @구분 = 'e'  -- 초기화. => 보유계약 미매칭건.... -------------------------------------------------
	--begin
	--
	--     -- drop table #tmp_삭제계약 
	--	 create table #tmp_삭제계약2( 보험사코드 varchar(10), 증권번호 varchar(50) )
	--     
	--	insert into #tmp_삭제계약2(보험사코드, 증권번호) 
	--	SELECT	A.보험사코드, A.증권번호 
	--	FROM	계약마스터  AS A(nolock) 
	--	 left outer join 계약_장기보유계약업로드 B(nolock) on A.보험사코드 = B.보험사코드 and A.증권번호 = B.증권번호  and  B.작업일자 = @작업일자
	--	where B.증권번호 is null  
	--	  and A.보험사코드 = @보험사코드
	--
	--		  
	--	 -- index 생성
	--	 CREATE NONCLUSTERED INDEX idx_#tmp_삭제계약_02 on #tmp_삭제계약2 (보험사코드,증권번호)
	--		    
	--		  -- 1.계약마스터 삭제
	--		  delete b 
	--		    from #tmp_삭제계약2 a
	--		    inner join 계약마스터 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
	--
	--		  -- 2.계약상태 삭제
	--		  delete b -- select b.*
	--		    from #tmp_삭제계약2 a
	--		    inner join 계약상태이력 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
	--
    --          -- 3.계약마스터_피보험자 삭제
	--		  delete b -- select b.*
	--		    from #tmp_삭제계약2 a
	--		    inner join 계약마스터_피보험자 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
	--
	--		  -- 4.계약_수금마스터 삭제
	--		  delete b -- select b.*
	--		    from #tmp_삭제계약2 a
	--		    inner join 계약_수금마스터 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
	--		 
	--		  -- 5.수수료공유자 삭제
	--		  delete b -- select b.*
	--		    from #tmp_삭제계약2 a
	--		    inner join 수수료공유자 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
	--			 
	--end  

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

