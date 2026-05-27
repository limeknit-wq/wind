-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.04
-- Description:	본부별 업무추진비

-- exec [P_BusinessTaskForceCostPgm_본부별업무추진비] '0','S2','0000000001','201507','201607'
-- select * from 점포_본부별업무추진비
-- =============================================
CREATE PROCEDURE [dbo].[P_BusinessTaskForceCostPgm_본부별업무추진비]
@TABINDEX		AS NVARCHAR(1)
,@GUBUN			AS NVARCHAR(2)
, @점포코드		AS NVARCHAR(10)
, @시작년월		AS NVARCHAR(6)
, @종료년월		AS NVARCHAR(6)


AS
BEGIN
	
	SET NOCOUNT ON;

	IF @TABINDEX = '0'	-- 본사업무추진비
	BEGIN
		IF @GUBUN = 'S2' -- 누적조회
			BEGIN
				SELECT	A.일련번호
				,		A.업적년월
				,		A.점포코드
				,		A.출금일자

				,		A.총수수료
				,		A.정산기준총수수료율
				,		A.정산기준총수수료
				,		A.공제후_업무추진대상액
				,		A.업무추진비비례_비율
				,		A.업무추진비비례_세전
				,		A.세금
				,		A.업무추진비비례_세후
				,		A.업무추진비_기본
				,		A.업무추진비_송금액

				,		A.계좌
				,		A.은행
				,		A.예금주

			 FROM	점포_본부별업무추진비 A
						INNER JOIN F_ORG_TopDown(@점포코드) B ON A.점포코드 = B.점포코드
				
				WHERE	A.업적년월 BETWEEN @시작년월 AND @종료년월
				;

			END
		ELSE
			BEGIN
				SELECT	A.일련번호
				,		A.업적년월
				,		A.점포코드
				,		A.출금일자

				,		A.총수수료
				,		A.정산기준총수수료율
				,		A.정산기준총수수료
				,		A.공제후_업무추진대상액
				,		A.업무추진비비례_비율
				,		A.업무추진비비례_세전
				,		A.세금
				,		A.업무추진비비례_세후
				,		A.업무추진비_기본
				,		A.업무추진비_송금액

				,		A.계좌
				,		A.은행
				,		A.예금주

				FROM	점포_본부별업무추진비 A
						INNER JOIN F_ORG_TopDown(@점포코드) B ON A.점포코드 = B.점포코드

				WHERE	A.업적년월 = @종료년월


			END
	END

	ELSE IF @TABINDEX = '1' 	-- 본부별 설정(계좌)
	BEGIN
			SELECT	일련번호
			,		점포코드
			,		사원코드
			,		업무추진비_기본
			,		계좌
			,		은행
			,		예금주
			,		(case when 기본경비계산여부 = 'T' then 1 else 0 end) AS 기본경비계산여부
			
	 FROM	점포_본부별업무추진비_계정
			
			ORDER BY 점포코드
		
	END
END

