-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.10
-- Description:	보험사전산신청 리스트

-- EXEC P_InsureComputerSystemReq_보험사전산_조회 '0000000001','','20120101','20151231'

-- select * from 점포_보험사전산신청
-- =============================================
CREATE PROCEDURE [dbo].[P_InsureComputerSystemReq_보험사전산_조회]
@MOD			AS NVARCHAR(1)
,@점포코드		AS NVARCHAR(10)
,@요청형태		AS NVARCHAR(1)
,@시작일자		AS NVARCHAR(8)
,@종료일자		AS NVARCHAR(8)

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @MOD = 'S' -- 신청현황 조회
		SELECT	IC.일련번호
				, IC.점포코드
				, cd.점포명
				, IC.요청형태
				, IC.요청담당자
				, IC.보험사
				, CONVERT(NVARCHAR(8), IC.등록일자, 112) AS 신청일

				, IC.승인여부	AS 승인여부

				, IC.요청담당자전화번호
				, IC.기본주소
				, IC.변경후주소
				
				, IC.피씨
				, IC.프린터
				, IC.회선

				, IC.이전장비
				, IC.교체반납재설치사유
				, IC.요청일
				
				, IC.보험사수신인
				, IC.보험사_비고
				, IC.비고

		FROM	점포_보험사전산신청						IC	
				INNER JOIN	F_ORG_TopDown(@점포코드)	CD	ON	IC.점포코드 = CD.점포코드

		WHERE	IC.요청형태 LIKE @요청형태 +'%'
		AND		CONVERT(NVARCHAR(8),IC.등록일자,112)	BETWEEN @시작일자 AND @종료일자

	ELSE
		SELECT	주소
		FROM	점포마스터
		WHERE	점포코드 = @점포코드
		

END

