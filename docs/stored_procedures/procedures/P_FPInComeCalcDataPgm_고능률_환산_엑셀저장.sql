-- =============================================
-- Author:		정경윤
-- Create date: 2018.04.02
-- Description:	FC수수료정산자료(본사) > 엑셀탭 고능률 저장 
-- =============================================
CREATE PROCEDURE [dbo].[P_FPInComeCalcDataPgm_고능률_환산_엑셀저장]
	@구분			VARCHAR(1)   = 'I',
	@업적년월		VARCHAR(6)	 = '',
	@점포코드		VARCHAR(10)	 = '', 
	@사원코드		VARCHAR(15)  = '', 
	@정산성적		NUMERIC(18,0)= 0,
	@고능률수수료	NUMERIC(18,0)= 0 ,
	@등록사원		VARCHAR(15)  = ''
AS
BEGIN
	SET NOCOUNT ON;

	--	09061007	150410002
   -- 임머시기 XXX
   if @등록사원 <> 'ADMIN'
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
		and 사원코드 = @등록사원

		if @n본부 <> @n본부_등록사원
		begin
			Raiserror('오류가 발생했습니다.',16, 1, '', '', '')
			return
		end
   end
   -------------------------------------- ERROR CHECK (END) ---------------------------------

	IF @구분 = 'I'
	BEGIN
		--1.기존자료 삭제
		IF ISNULL(@사원코드,'') <> ''
		BEGIN
			DELETE	A
			FROM	Pay_고능률_환산 A
			WHERE	A.업적년월 = @업적년월 
			AND		A.사원코드 = @사원코드 

			--2.엑셀데이터 INSERT
			INSERT INTO Pay_고능률_환산(
						업적년월, 사원코드, 정산성적, 고능률수수료, 등록사원코드
			) VALUES	(@업적년월, @사원코드, @정산성적, @고능률수수료, @등록사원)
		END

	END -- END OF @구분 :I

	IF @구분 = 'S'
	BEGIN 
		SELECT	A.업적년월, A.사원코드, B.사원명, A.정산성적 ,A.고능률수수료, CASE WHEN ISNULL(A.사원코드,'') = '' THEN '사원코드없음' ELSE '' END 비고
		FROM	Pay_고능률_환산 AS A (NOLOCK)
		LEFT OUTER JOIN 
				사원마스터 AS B (NOLOCK)
		ON		A.사원코드 = B.사원코드 
		WHERE	A.업적년월 = @업적년월
	END 
END
