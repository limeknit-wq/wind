-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.30
-- Description:	가상계좌수금현황 저장

-- 교보생명 빼고 
-- =============================================
CREATE PROCEDURE [dbo].[P_HypotheticalAccIncomeList_가상계좌수금현황_저장]
@MOD					AS NVARCHAR(2)
, @업적년월				AS NVARCHAR(6)
, @보험사코드			AS NVARCHAR(10)
, @증권번호				AS NVARCHAR(20)
, @일련번호				AS BIGINT
, @수금설계사코드		AS NVARCHAR(20)
, @수금사원코드			AS NVARCHAR(10)
, @보험사지점명			AS NVARCHAR(50)
, @보험사수금설계사명	AS NVARCHAR(50)
, @계약자명				AS NVARCHAR(100)
, @계약일				AS NVARCHAR(8)
, @월납보험료			AS NUMERIC(18, 0)
, @최종납입월도			AS NVARCHAR(6)
, @전산등록납입방법		AS NVARCHAR(10)
, @실제납입방법			AS NVARCHAR(10)
, @입금자명				AS NVARCHAR(100)
, @입금일				AS NVARCHAR(8)
, @등록사원코드			AS NVARCHAR(10)
 
, @시작년월				AS NVARCHAR(6)
, @종료년월				AS NVARCHAR(6)

 
AS
BEGIN
	 
	SET NOCOUNT ON;
	

	IF @MOD  = 'IU'
	BEGIN
	
		IF NOT EXISTS	(
				SELECT	1
				FROM	리스크_가상계좌수금현황
				WHERE	업적년월		= @업적년월
				AND		보험사코드		= @보험사코드
				AND		증권번호		= @증권번호
				AND		일련번호		= @일련번호
			)

			INSERT INTO 리스크_가상계좌수금현황
						(업적년월
						, 보험사코드
						, 증권번호
						, 수금설계사코드
						, 수금사원코드
						, 보험사지점명
						, 보험사수금설계사명
						, 계약자명
						, 계약일
						, 월납보험료
						, 최종납입월도
						, 전산등록납입방법
						, 실제납입방법
						, 입금자명
						, 입금일
						, 등록사원코드
						, 등록일자
						, 수정사원코드
						, 수정일자
						)
			VALUES		(@업적년월
						, @보험사코드
						, @증권번호
						, @수금설계사코드
						, @수금사원코드
						, @보험사지점명
						, @보험사수금설계사명
						, @계약자명
						, @계약일
						, @월납보험료
						, @최종납입월도
						, @전산등록납입방법
						, @실제납입방법
						, @입금자명
						, @입금일
						, @등록사원코드
						, GETDATE()
						, @등록사원코드
						, GETDATE()
						)
		ELSE 
			UPDATE	리스크_가상계좌수금현황
			SET		  수금설계사코드		= @수금설계사코드
					, 수금사원코드			= @수금사원코드
					, 보험사지점명			= @보험사지점명
					, 보험사수금설계사명	= @보험사수금설계사명
					, 계약자명				= @계약자명
					, 계약일				= @계약일
					, 월납보험료			= @월납보험료
					, 최종납입월도			= @최종납입월도
					, 전산등록납입방법		= @전산등록납입방법
					, 실제납입방법			= @실제납입방법
					, 입금자명				= @입금자명
					, 입금일				= @입금일
					, 수정사원코드			= @등록사원코드
					, 수정일자				= GETDATE()

			WHERE	업적년월				= @업적년월
			AND		보험사코드				= @보험사코드
			AND		증권번호				= @증권번호
			AND		일련번호				= @일련번호
	END

	ELSE IF @MOD = 'D'
	BEGIN
		DELETE FROM 리스크_가상계좌수금현황
		WHERE	업적년월		= @업적년월
		AND		보험사코드		= @보험사코드
		AND		증권번호		= @증권번호
		AND		일련번호		= @일련번호
	END

	ELSE IF @MOD = 'ED' -- 엑셀업로드시 기등록건 삭제
	BEGIN
		DELETE FROM 리스크_가상계좌수금현황
		WHERE	업적년월		BETWEEN @시작년월 AND @종료년월
		AND		보험사코드		= @보험사코드
	END
		
END

