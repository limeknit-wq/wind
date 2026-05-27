-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.08
-- Description:	리조트(콘도)예약 신청 조회

-- EXEC P_ResortReservationPgm_리조트예약_조회 '0000000001','201606','201606','','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_ResortReservationPgm_리조트예약_조회]
@점포코드		AS NVARCHAR(10)
,@시작월		AS NVARCHAR(6)
,@종료월		AS NVARCHAR(6)
,@콘도명		AS NVARCHAR(10)
,@진행상황		AS NVARCHAR(10)
,@신청인		AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;
	
	SELECT	RR.일련번호	
			, RR.예약신청일
			
			, HM.본부명
			, HM.지사명
			, HM.지점명

			, RR.사원코드
			, HM.사원명
			, HM.직책
			, RR.연락처
			, RR.콘도명
			, RR.평수
			, RR.객실수
			, RR.예약희망1_시작일
			, RR.예약희망1_종료일
			, RR.몇박
			, RR.몇일
			, RR.항공권예약여부
			, RR.진행상황
			, RR.예약취소요청
			, RR.비고

	FROM	사원_리조트예약신청	RR
			INNER JOIN	사원마스터V					HM	ON RR.사원코드 = HM.사원코드
			INNER JOIN	F_ORG_TopDown(@점포코드)	CD	ON HM.점포코드 = CD.점포코드

	WHERE	RR.사원코드 LIKE @신청인 +'%'
	AND		RR.콘도명	LIKE @콘도명 +'%'
	AND		RR.예약신청일 BETWEEN @시작월+'01' AND @종료월+'31'
	AND		RR.진행상황 LIKE @진행상황 +'%'

	ORDER BY RR.예약신청일 DESC

END

