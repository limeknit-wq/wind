-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.05
-- Description:	선지급등록 및 상환등록 조회

-- exec P_LoanMasterPgm_선지급_조회 'M','0000000001','',null

-- select * from 지사공제_선지급등록
-- select * from 지사공제_선지급상환등록_이자

-- DROP PROCEDURE P_LoanMasterPgm_선지급_조회
-- =============================================
CREATE PROCEDURE [dbo].[P_LoanMasterPgm_선지급_조회]
@MOD			AS NVARCHAR(2)
,@CD_DEPT		AS NVARCHAR(10)
,@상태			AS NVARCHAR(10)
,@관리번호		AS NVARCHAR(10)
,@시작일자		AS NVARCHAR(8)
,@종료일자		AS NVARCHAR(8)
AS
BEGIN
	
	SET NOCOUNT ON;


	IF @MOD = 'M'
		BEGIN
			SELECT	a.관리번호, a.점포코드, c.지사명, a.차입기준일, a.차입원금, a.차입이율, a.상환잔액, a.최종상환일, a.상태, a.비고
			
			FROM	지사공제_선지급등록 a	INNER JOIN  F_ORG_TopDown_현시점(@CD_DEPT) b	ON a.점포코드 = b.점포코드
											LEFT OUTER JOIN	점포마스터V			c	ON a.점포코드 = c.점포코드 	
												
			WHERE	a.상태 LIKE @상태+'%'
			
			order by len(a.관리번호), a.관리번호 desc
		END

	IF @MOD = 'DT'
		BEGIN
			SELECT	  b.관리번호, b.일련번호, b.점포코드, c.지점명, a.차입원금, b.차입상환일, b.상환
						, b.이자		 -- 이자 = b.상환*a.차입이율%/365*(a.최종상환일~b.차입상환일 일수)		 
						, b.상환잔액	-- a.차입원금 - b.상환
						, b.금월공제액  --  SUM(ISNULL(CAST(@상환 AS INT), 0) + ISNULL(CAST(@이자 AS INT), 0))  -- b.금월공제계 = b.상환+b.이자 
						, b.상태
						, b.비고  
			
			FROM		지사공제_선지급상환등록_이자 b	INNER JOIN 지사공제_선지급등록	a		ON b.관리번호 = a.관리번호
														LEFT OUTER JOIN	점포마스터V		c		ON b.점포코드 = c.점포코드 
			
			WHERE		a.관리번호 = @관리번호
			AND			b.차입상환일 between @시작일자 and @종료일자

			ORDER BY	b.차입상환일
		--	GROUP BY	b.관리번호, b.일련번호,  b.점포코드, c.지사명, a.차입원금, b.차입상환일, b.상환, b.이자, b.상환잔액, b.금월공제액, b.상태, b.비고
		END
END

