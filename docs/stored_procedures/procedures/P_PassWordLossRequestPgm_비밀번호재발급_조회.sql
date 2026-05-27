-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.07
-- Description:	기념일 조회

-- EXEC P_PassWordLossRequestPgm_비밀번호재발급_조회 '0000000001','','','20151101','20160607'
-- SELECT * FROM 사원_비밀번호재발급
-- DROP PROCEDURE P_PassWordLossRequestPgm_비밀번호재발급신청_조회
-- =============================================
CREATE PROCEDURE [dbo].[P_PassWordLossRequestPgm_비밀번호재발급_조회]
@점포코드		AS NVARCHAR(10)
,@사원코드		AS NVARCHAR(10)
,@시작일자		AS NVARCHAR(8)
,@종료일자		AS NVARCHAR(8)
,@본사승인      as varchar(1)
AS
BEGIN
	
	SET NOCOUNT ON;

	SELECT	PL.일련번호
			, PL.신청일자
			, PL.본사승인
			, CONVERT(CHAR(8),PL.등록일자, 108)	AS 신청시간
			, PL.신청자_사원코드
			, HM.사원명				AS 신청자_사원명
			
			, PL.분실자_사원코드
			, PL.분실자_사원명
			, PL.분실자_점포코드
			, CD.지점명				AS 분실자_지점명

			, PL.분실자_재직여부
			, HM2.직책코드			AS 분실자_직책
			, PL.회신연락처
			--, PL.회신이메일
			, PL.처리상태
			, PL.처리사원코드
			, PL.처리일자
			, PL.처리거부사유
			, PL.문자발송여부

			, PL.신청자_점포코드
			, HM.본부명				AS 신청자_본부명
			, HM.지사명				AS 신청자_지사명
			, HM.지점명				AS 신청자_지점명
			, HM.팀명				AS 신청자_팀명

	FROM	사원_비밀번호재발급					PL
			INNER JOIN F_ORG_TopDown(@점포코드) CD	ON PL.분실자_점포코드 = CD.점포코드
			INNER JOIN 사원마스터V				HM	ON PL.신청자_사원코드 = HM.사원코드
			INNER JOIN 사원마스터				HM2	ON PL.분실자_사원코드 = HM2.사원코드

	WHERE	PL.신청일자			BETWEEN @시작일자 AND @종료일자	
	AND		PL.신청자_사원코드	LIKE @사원코드 +'%'
	and     PL.본사승인 like @본사승인 + '%'
	ORDER BY PL.일련번호 DESC

END

