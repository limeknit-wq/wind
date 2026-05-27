-- =============================================
-- Create Author:	BSPARK
-- Create date:		2018.01.17
-- Description:	보종매칭
--				계약일자, 상품명, 보험료 추가	
-- exec P_FPInComeCalcDataPgm_보종매칭_환산 '201802','0000000017','ISR000','ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_FPInComeCalcDataPgm_보종매칭_환산](
	@업적년월			varchar(6)  = ''
	, @점포코드			varchar(10)	= ''
	, @보험사코드		varchar(6)	= ''
	, @등록사원코드		varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	-------------------------------------- ERROR CHECK (START) ---------------------------------
   if @점포코드 NOT IN ('0000000008','0000000017','0000000023','0000001465')
   begin
		Raiserror('해당 점포는 사용할 수 없습니다...',16, 1, '', '', '')
		return
   end

	IF EXISTS( SELECT '1' 
			   FROM PAY_증권번호별_환산기초 A
					inner join F_ORG_TopDown(@점포코드) B on A.직상점포코드 = B.점포코드
			   WHERE A.업적년월 = @업적년월 
			   AND A.마감여부 = 'Y')
	begin
		Raiserror('해당 점포는 이미 마감되었습니다.',16, 1, '', '', '')
		return
	end

   --	09061007	150410002
   -- 임머시기 XXX
   if @등록사원코드 <> 'ADMIN'
   begin
		declare @n본부			varchar(10) = ''
		,		@n지사			varchar(10) = ''
		,		@n본부_등록사원 varchar(10) = ''
		,		@n지사_등록사원 varchar(10) = ''
		
		select @n본부 = 본부
		, @n지사 = isnull(지사,'')
		from 점포마스터V (nolock)
		where 점포코드 = @점포코드
		

		select @n본부_등록사원 = 본부, @n지사_등록사원 = isnull(지사,'')
		from 사원마스터_시점별V (nolock)
		where @업적년월 between 시작년월 and 종료년월
		and 사원코드 = @등록사원코드

		if @n본부 <> @n본부_등록사원
		begin
			Raiserror('오류가 발생했습니다.',16, 1, '', '', '')
			return
		end
   end
   -------------------------------------- ERROR CHECK (END) ---------------------------------

	--상품보종마스터
	--계약마스터
	--Pay_증권번호별_환산기초
	DECLARE @항목코드 varchar(10) = ''
	/***********************************************************************************
                         임시테이블 생성 (시작)
	 ***********************************************************************************/
	CREATE TABLE #보험사코드(
	 항목코드       VARCHAR(10)
	)

	CREATE TABLE #계약마스터(
		보험사코드	VARCHAR(10)
		, 증권번호	VARCHAR(50)
		, 보종코드	VARCHAR(10)
		, 계약일자  VARCHAR(20)
		, 상품명	VARCHAR(100)
		, 원보험료  NUMERIC(18,0)
	)
	/***********************************************************************************
							 임시테이블 생성 (끝)
	 ***********************************************************************************/

	 IF @보험사코드 = 'ISR000'
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT CD_CODE AS 항목코드
			FROM SY_HRCODE (nolock)
			WHERE CD_CODE <> '*'
			AND CL_CODE = 'IS01' 
			AND STR_RELATION2 IN ('L','N')
			AND YN_USE = 'T'

			INSERT INTO #계약마스터(보험사코드, 증권번호, 보종코드,계약일자,상품명,원보험료)
			SELECT 보험사코드, 증권번호, isnull(보종코드,''),계약일자,상품명,원보험료
			FROM 계약마스터V (nolock)

		  END
	  ELSE IF @보험사코드 = 'ISR100'
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT CD_CODE AS 항목코드
			FROM SY_HRCODE (nolock) 
			WHERE CD_CODE <> '*'
			AND CL_CODE = 'IS01' 
			AND STR_RELATION2 IN ('L')
			AND YN_USE = 'T'

			INSERT INTO #계약마스터(보험사코드, 증권번호, 보종코드,계약일자,상품명,원보험료)
			SELECT 보험사코드, 증권번호, isnull(보종코드,''),계약일자,상품명,원보험료
			FROM 계약마스터V (nolock)
			WHERE LEFT(보험사코드, 4) = 'ISR1'
		  END
	  ELSE IF @보험사코드 = 'ISR200'
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT CD_CODE AS 항목코드
			FROM SY_HRCODE  (nolock)
			WHERE CD_CODE <> '*'
			AND CL_CODE = 'IS01' 
			AND STR_RELATION2 IN ('N')
			AND YN_USE = 'T'

			INSERT INTO #계약마스터(보험사코드, 증권번호, 보종코드,계약일자,상품명,원보험료)
			SELECT 보험사코드, 증권번호, isnull(보종코드,''),계약일자,상품명,원보험료
			FROM 계약마스터V (nolock)
			WHERE LEFT(보험사코드, 4) = 'ISR2'
		  END
	  ELSE
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT @보험사코드 AS 항목코드

			INSERT INTO #계약마스터(보험사코드, 증권번호, 보종코드,계약일자,상품명,원보험료)
			SELECT 보험사코드, 증권번호, isnull(보종코드,''),계약일자,상품명,원보험료
			FROM 계약마스터V (nolock)
			WHERE 보험사코드 = @보험사코드
		  END

	UPDATE A
	SET 증권번호 = REPLACE(증권번호, '-','')
	FROM #계약마스터 A

	select 보험사코드, 증권번호, 보종코드, 계약일자, 상품명, 원보험료
	into #계약마스터2
	from #계약마스터

	--2. 증권번호 앞 '0' 제거
	WHILE 1=1 
	BEGIN
		UPDATE A 
		SET A.증권번호 = SUBSTRING(A.증권번호, 2, 50)
		FROM #계약마스터2 A
		WHERE 증권번호 LIKE '0%'
    
		IF @@ROWCOUNT = 0  BREAK;
	END

	delete a
	from #계약마스터2 a
	inner join #계약마스터 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호

	DECLARE AA CURSOR FOR  
	
	  SELECT 항목코드
	  FROM #보험사코드
	      
	OPEN AA;

	FETCH NEXT FROM AA INTO  @항목코드
	     
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		--PRINT '1';
		--PRINT getdate();
		UPDATE A
		SET A.보종코드 = E.보종코드
		,	A.수정자	= @등록사원코드
		,	A.수정일자  = getdate()
		FROM Pay_증권번호별_환산기초 A (NOLOCK)
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) D ON A.직상점포코드 = D.점포코드
			INNER JOIN #계약마스터 E (NOLOCK) ON A.증권번호 = E.증권번호 AND A.보험사코드 = E.보험사코드 AND E.보종코드 <> ''
		WHERE A.업적년월   = @업적년월
		AND   A.보험사코드 = @항목코드

		--PRINT '2';
		--PRINT getdate();
		-- 계약일자 업데이트
		UPDATE A
		SET A.계약일자 = E.계약일자
		,	A.수정자	= @등록사원코드
		,	A.수정일자  = getdate()
		FROM Pay_증권번호별_환산기초 A (NOLOCK)
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) D ON A.직상점포코드 = D.점포코드
			INNER JOIN #계약마스터 E (NOLOCK) ON A.증권번호 = E.증권번호 AND A.보험사코드 = E.보험사코드 AND ISDATE(E.계약일자) = 1
		WHERE A.업적년월   = @업적년월
		AND   A.보험사코드 = @항목코드
		AND  ISDATE(ISNULL(A.계약일자, '0')) = 0

		--PRINT '3';
		--PRINT getdate();
		-- 상품명 업데이트
		UPDATE A
		SET A.상품명 = E.상품명
		,	A.수정자	= @등록사원코드
		,	A.수정일자  = getdate()
		FROM Pay_증권번호별_환산기초 A (NOLOCK)
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) D ON A.직상점포코드 = D.점포코드
			INNER JOIN #계약마스터 E (NOLOCK) ON A.증권번호 = E.증권번호 AND A.보험사코드 = E.보험사코드 --AND ISNULL(E.상품명, '') <> ''
		WHERE A.업적년월   = @업적년월
		AND   A.보험사코드 = @항목코드
		AND  ISNULL(A.상품명, '') = ''

		--PRINT '4';
		--PRINT getdate();
		-- 보험료 업데이트
		UPDATE A
		SET A.보험료 = E.원보험료
		,	A.수정자	= @등록사원코드
		,	A.수정일자  = getdate()
		FROM Pay_증권번호별_환산기초 A (NOLOCK)
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) D ON A.직상점포코드 = D.점포코드
			INNER JOIN #계약마스터 E (NOLOCK) ON A.증권번호 = E.증권번호 AND A.보험사코드 = E.보험사코드 --AND ISNULL(E.원보험료, 0) <> 0
		WHERE A.업적년월   = @업적년월
		AND   A.보험사코드 = @항목코드
		AND  ISNULL(A.보험료, 0) = 0


		--PRINT '5';
		--PRINT getdate();
		UPDATE A
		SET A.보종코드 = E.보종코드
		,	A.수정자	= @등록사원코드
		,	A.수정일자  = getdate()
		FROM Pay_증권번호별_환산기초 A (NOLOCK)
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) D ON A.직상점포코드 = D.점포코드
			INNER JOIN #계약마스터2 E ON A.증권번호 = E.증권번호 AND A.보험사코드 = E.보험사코드 and E.보종코드 <> ''
		WHERE A.업적년월   = @업적년월
		AND   A.보험사코드 = @항목코드

		--PRINT '6';
		--PRINT getdate();
		-- 계약일자 업데이트
		UPDATE A
		SET A.계약일자 = E.계약일자
		,	A.수정자	= @등록사원코드
		,	A.수정일자  = getdate()
		FROM Pay_증권번호별_환산기초 A (NOLOCK)
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) D ON A.직상점포코드 = D.점포코드
			INNER JOIN #계약마스터2 E  ON A.증권번호 = E.증권번호 AND A.보험사코드 = E.보험사코드 AND ISDATE(E.계약일자) = 1
		WHERE A.업적년월   = @업적년월
		AND   A.보험사코드 = @항목코드
		AND  ISDATE(ISNULL(A.계약일자, '0')) = 0

		--PRINT '7';
		--PRINT getdate();
		-- 상품명 업데이트
		UPDATE A
		SET A.상품명 = E.상품명
		,	A.수정자	= @등록사원코드
		,	A.수정일자  = getdate()
		FROM Pay_증권번호별_환산기초 A (NOLOCK)
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) D ON A.직상점포코드 = D.점포코드
			INNER JOIN #계약마스터2 E  ON A.증권번호 = E.증권번호 AND A.보험사코드 = E.보험사코드 --AND ISNULL(E.상품명, '') <> ''
		WHERE A.업적년월   = @업적년월
		AND   A.보험사코드 = @항목코드
		AND  ISNULL(A.상품명, '') = ''

		--PRINT '8';
		--PRINT getdate();
		-- 보험료 업데이트
		UPDATE A
		SET A.보험료 = E.원보험료
		,	A.수정자	= @등록사원코드
		,	A.수정일자  = getdate()
		FROM Pay_증권번호별_환산기초 A (NOLOCK)
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) D ON A.직상점포코드 = D.점포코드
			INNER JOIN #계약마스터2 E  ON A.증권번호 = E.증권번호 AND A.보험사코드 = E.보험사코드 --AND ISNULL(E.원보험료, 0) <> 0
		WHERE A.업적년월   = @업적년월
		AND   A.보험사코드 = @항목코드
		AND  ISNULL(A.보험료, 0) = 0

		--PRINT '9';
		--PRINT getdate();
		-- 계약마스터에 없는 건은 상품보종마스터의 상품명으로 매칭해서 보종코드 업데이트
		update	a
		set		보종코드		= p2.보종코드
		,		A.수정자	= @등록사원코드
		,		A.수정일자  = getdate()
		from	Pay_증권번호별_환산기초 as a (nolock)

				inner join 상품보종마스터 as p2 (nolock)
							on a.보험사코드 = p2.보험사코드
							and p2.상품명 = a.상품명

				left outer  JOIN #계약마스터 F (NOLOCK) ON A.증권번호 = F.증권번호 
													   AND A.보험사코드 = F.보험사코드 

		where	a.보험사코드	= @항목코드
		and		ISNULL(p2.보종코드,'') <> ''
		--and		E.증권번호 is null
		and		F.증권번호 is null
		and     isnull(p2.보종코드,'없음') <> '없음'

		--PRINT '10';
		--PRINT getdate();
		-- 계약마스터에 없는 건은 상품보종마스터의 상품명으로 매칭해서 보종코드 업데이트
		update	a
		set		보종코드		= p2.보종코드
		,		A.수정자	= @등록사원코드
		,		A.수정일자  = getdate()
		from	Pay_증권번호별_환산기초 as a (nolock)

				inner join 상품보종마스터 as p2 (nolock)
							on a.보험사코드 = p2.보험사코드
							and p2.상품명 = a.상품명

				left outer  JOIN #계약마스터2 F (NOLOCK) ON A.증권번호 = F.증권번호 
													   AND A.보험사코드 = F.보험사코드 

		where	a.보험사코드	= @항목코드
		and		ISNULL(p2.보종코드,'') <> ''
		--and		E.증권번호 is null
		and		F.증권번호 is null
		and     isnull(p2.보종코드,'없음') <> '없음'
	

	FETCH NEXT FROM AA INTO @항목코드

	END
	     
	CLOSE AA;
	DEALLOCATE AA;

	DROP TABLE #계약마스터;
	DROP TABLE #계약마스터2;
END

